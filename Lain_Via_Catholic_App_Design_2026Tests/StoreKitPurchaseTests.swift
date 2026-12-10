//
//  StoreKitPurchaseTests.swift
//  Lain_Via_Catholic_App_Design_2026Tests
//
//  Real StoreKit, without the App Store: `SKTestSession` runs `Via.storekit`
//  (bundled into this test target only), so products load with their prices
//  and a purchase produces a verified transaction that `MembershipStore` reads.
//
//  Serialized, and every test starts and ends with no transactions, because
//  a test session's purchases are shared by the whole process.
//

import Foundation
import StoreKit
import StoreKitTest
import Testing
@testable import Via

@MainActor
@Suite("StoreKit purchases", .serialized)
struct StoreKitPurchaseTests {

    private func makeSession() throws -> SKTestSession {
        let session = try SKTestSession(configurationFileNamed: "Via")
        session.disableDialogs = true
        // Not `resetToDefaultState()`: it detaches the session from
        // Via.storekit, and StoreKit then returns no products at all.
        session.clearTransactions()
        return session
    }

    @Test func everyPlanLoadsWithItsPrice() async throws {
        let session = try makeSession()
        defer { session.clearTransactions() }

        let store = MembershipStore()
        await store.load()

        #expect(store.products.count == MembershipProduct.allCases.count)
        #expect(store.product(for: .familyAnnual)?.price == Decimal(string: "59.99"))
        #expect(store.product(for: .extendedFamilyAnnual)?.price == Decimal(string: "99.99"))
        #expect(store.product(for: .familyPlusAnnual)?.price == Decimal(string: "119.99"))
        #expect(store.product(for: .extendedFamilyPlusAnnual)?.price == Decimal(string: "199.99"))
        // Every yearly plan opens with a free week.
        for product in MembershipProduct.allCases where product.isAnnual {
            let offer = store.product(for: product)?.subscription?.introductoryOffer
            #expect(offer?.paymentMode == .freeTrial, "\(product.rawValue)")
        }
    }

    @Test func aPurchaseChangesThePlan() async throws {
        let session = try makeSession()
        defer { session.clearTransactions() }

        let store = MembershipStore()
        await store.load()
        #expect(store.currentTier == .free)

        _ = try await session.buyProduct(identifier: MembershipProduct.familyPlusAnnual.rawValue)
        await store.refreshEntitlements()

        #expect(store.currentTier == .familyPlus)
        #expect(store.currentProductID == MembershipProduct.familyPlusAnnual.rawValue)
    }

    @Test func aRefundTakesThePlanAway() async throws {
        let session = try makeSession()
        defer { session.clearTransactions() }

        let store = MembershipStore()
        _ = try await session.buyProduct(identifier: MembershipProduct.formationMonthly.rawValue)
        // A test-session purchase also reaches `currentEntitlements` a moment
        // later, so wait for it the same way as for the refund below.
        try await waitForTier(.formation, in: store)
        #expect(store.currentTier == .formation)

        let transaction = try #require(session.allTransactions().first)
        try session.refundTransaction(identifier: transaction.identifier)

        // A refund reaches StoreKit asynchronously — in the app it arrives
        // through `Transaction.updates` — so give it up to five seconds.
        try await waitForTier(.free, in: store)
        #expect(store.currentTier == .free)
    }

    /// Refreshes entitlements every 100 ms, for up to five seconds, until the
    /// store reaches `tier`.
    private func waitForTier(_ tier: MembershipTier, in store: MembershipStore) async throws {
        await store.refreshEntitlements()
        for _ in 0..<50 where store.currentTier != tier {
            try await Task.sleep(for: .milliseconds(100))
            await store.refreshEntitlements()
        }
    }
}
