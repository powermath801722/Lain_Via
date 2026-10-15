//
//  Funding.swift
//  Lain_Via_Catholic_App_Design_2026
//
//  Funding requests. See CatholicProductCharter.md, "Money" and Principle 3.
//

import Foundation

/// The controlled lifecycle of a funding request.
///
/// Only the server may advance this. The client decodes it.
nonisolated enum FundingStatus: String, Codable, Sendable {
    case draft
    case pendingReview
    case approved
    case funding
    case funded
    case closed
    case rejected

    /// Whether a request in this state may be shown to donors at all.
    var isPubliclyVisible: Bool {
        switch self {
        case .draft, .pendingReview, .rejected: false
        case .approved, .funding, .funded, .closed: true
        }
    }

    /// Whether a request in this state may accept new donations.
    var acceptsDonations: Bool {
        switch self {
        case .approved, .funding: true
        case .draft, .pendingReview, .funded, .closed, .rejected: false
        }
    }

    var title: String {
        switch self {
        case .draft: "Draft"
        case .pendingReview: "Under review"
        case .approved: "Approved"
        case .funding: "Funding"
        case .funded: "Funded"
        case .closed: "Closed"
        case .rejected: "Not approved"
        }
    }
}

/// How the platform fee reaches the platform. These are materially different
/// arrangements and the donor must be told which one applies.
nonisolated enum PlatformFeeDisposition: String, Codable, Sendable {
    /// The donor's authorized total is split; the beneficiary receives less.
    case deductedFromDonation
    /// The donor pays the fee on top; the beneficiary receives the full amount.
    case addedToPayment

    var donorExplanation: String {
        switch self {
        case .deductedFromDonation:
            "The platform fee is deducted from your donation."
        case .addedToPayment:
            "The platform fee is added to your payment, so the full donation reaches the beneficiary."
        }
    }
}

/// A published funding request.
///
/// Every property is a `let`. The client decodes this type from the server and has
/// no code path that can increment `raisedCents` — a cancelled payment or an
/// interrupted session therefore cannot inflate a campaign balance locally
/// (Charter, Principle 3).
///
/// Incomplete for production. A production request additionally needs request
/// versioning, approval history, source documentation, payment reconciliation,
/// refund records, and payout state.
nonisolated struct FundingRequest: Identifiable, Codable, Equatable, Sendable {
    let id: UUID
    let organizationID: UUID
    let organizationName: String
    let parishID: UUID?
    let title: String
    let summary: String
    let goalCents: Int64
    let raisedCents: Int64
    let currencyCode: String
    let status: FundingStatus
    let verification: VerificationLevel
    let approvedAt: Date?
    let expiresAt: Date?
    /// A privacy-preserving description of who benefits — "Parish Family Assistance
    /// Fund", not a family's name or medical history (Charter, Principle 3).
    let publicBeneficiaryDescription: String
    let feeBasisPoints: Int64
    let feeDisposition: PlatformFeeDisposition
    /// Set only where tax deductibility is legally established for this request.
    let isTaxDeductible: Bool?
    /// The parish's or organization's own statement about surplus funds.
    let surplusPolicy: String

    var remainingCents: Int64 {
        max(0, goalCents - raisedCents)
    }

    /// Clamped to 1 so an over-funded campaign does not render a broken progress bar.
    var progress: Double {
        guard goalCents > 0 else { return 0 }
        return min(1, Double(raisedCents) / Double(goalCents))
    }

    var isFullyFunded: Bool {
        raisedCents >= goalCents
    }
}

/// Currency formatting that respects the fact that not every currency uses two
/// decimal places.
nonisolated enum MoneyFormatter {
    static func string(cents: Int64, currencyCode: String) -> String {
        let fractionDigits = Self.fractionDigits(for: currencyCode)
        let divisor = pow(10.0, Double(fractionDigits))
        let amount = Double(cents) / divisor
        return amount.formatted(
            .currency(code: currencyCode)
                .precision(.fractionLength(fractionDigits))
        )
    }

    /// Minor-unit exponent for a currency. Falls back to 2, which is correct for
    /// most currencies but must be replaced by an authoritative table before the
    /// app accepts money in currencies it has not been tested with.
    static func fractionDigits(for currencyCode: String) -> Int {
        switch currencyCode.uppercased() {
        case "JPY", "KRW", "VND", "CLP", "ISK", "UGX": 0
        case "BHD", "JOD", "KWD", "OMR", "TND": 3
        default: 2
        }
    }
}
