//
//  AccountStore.swift
//  Lain_Via_Catholic_App_Design_2026
//
//  The local profile, and the reader's control over their own data: export
//  everything, or delete everything. Both are things a subscription may never
//  gate (`MembershipPolicy.neverGated`).
//

import Foundation
import SwiftData

nonisolated enum AccountStoreError: Error, Equatable {
    case invalid(AccountValidationError)
    case saveFailed(String)
}

@Observable
final class AccountStore {
    /// See `PracticeEngine.revision`.
    private(set) var revision: Int = 0

    private let context: ModelContext

    init(context: ModelContext) {
        self.context = context
    }

    // MARK: - Profile

    func profile() throws(AccountStoreError) -> AccountProfile? {
        try storedAccount()?.profile
    }

    /// Creates or updates the local profile. Validates before writing anything.
    func saveProfile(name: String, email: String) throws(AccountStoreError) {
        let validName: String
        let validEmail: String?
        do {
            validName = try AccountValidation.validatedName(name)
            let trimmed = email.trimmingCharacters(in: .whitespacesAndNewlines)
            validEmail = trimmed.isEmpty ? nil : try AccountValidation.validatedEmail(trimmed)
        } catch {
            throw .invalid(error)
        }

        if let existing = try storedAccount() {
            existing.displayName = validName
            existing.email = validEmail
        } else {
            context.insert(
                StoredAccount(
                    displayName: validName,
                    email: validEmail,
                    method: .email,
                    appleUserID: nil,
                    createdAt: Date()
                )
            )
        }
        try save()
    }

    /// Removes the profile only. Practices, journal, and intentions stay.
    func removeProfile() throws(AccountStoreError) {
        if let existing = try storedAccount() {
            context.delete(existing)
            try save()
        }
    }

    // MARK: - Your data

    /// Everything Via has stored on this device, as readable JSON.
    func exportJSON(at date: Date = Date()) throws(AccountStoreError) -> String {
        let iso = ISO8601DateFormatter()

        let habits = try fetch(FetchDescriptor<StoredHabit>()).map {
            ["title": $0.title, "detail": $0.detail, "category": $0.categoryRaw,
             "archived": $0.isArchived ? "yes" : "no", "created": iso.string(from: $0.createdAt)]
        }
        let records = try fetch(FetchDescriptor<StoredPracticeEntry>()).map {
            ["day": String($0.dayKey), "category": $0.categoryRaw, "recorded": iso.string(from: $0.recordedAt)]
        }
        let reflections = try fetch(FetchDescriptor<StoredReflection>()).map {
            ["written": iso.string(from: $0.createdAt), "text": $0.body]
        }
        let intentions = try fetch(FetchDescriptor<StoredIntention>()).map {
            ["text": $0.text, "created": iso.string(from: $0.createdAt),
             "answered": $0.answeredAt.map(iso.string(from:)) ?? ""]
        }
        let parishes = try fetch(FetchDescriptor<StoredParish>()).map {
            ["name": $0.name, "city": $0.city, "source": $0.sourceRaw]
        }
        let account = try storedAccount().map {
            ["name": $0.displayName, "email": $0.email ?? ""]
        } ?? [:]

        let document: [String: Any] = [
            "exportedAt": iso.string(from: date),
            "app": "Via",
            "profile": account,
            "practices": habits,
            "practiceRecords": records,
            "reflections": reflections,
            "intentions": intentions,
            "cachedParishes": parishes
        ]

        do {
            let data = try JSONSerialization.data(withJSONObject: document, options: [.prettyPrinted, .sortedKeys])
            return String(decoding: data, as: UTF8.self)
        } catch {
            throw .saveFailed(error.localizedDescription)
        }
    }

    /// Deletes every model Via stores. The caller re-seeds a fresh start.
    func deleteAllData() throws(AccountStoreError) {
        do {
            try context.delete(model: StoredHabit.self)
            try context.delete(model: StoredPracticeEntry.self)
            try context.delete(model: StoredReflection.self)
            try context.delete(model: StoredIntention.self)
            try context.delete(model: StoredAccount.self)
            try context.delete(model: StoredUserSettings.self)
            try context.delete(model: StoredParish.self)
        } catch {
            throw .saveFailed(error.localizedDescription)
        }
        try save()
    }

    // MARK: - Private

    private func storedAccount() throws(AccountStoreError) -> StoredAccount? {
        var descriptor = FetchDescriptor<StoredAccount>(
            predicate: #Predicate { $0.isSingleton == true }
        )
        descriptor.fetchLimit = 1
        descriptor.includePendingChanges = true
        return try fetch(descriptor).first
    }

    private func fetch<T: PersistentModel>(
        _ descriptor: FetchDescriptor<T>
    ) throws(AccountStoreError) -> [T] {
        _ = revision
        do {
            return try context.fetch(descriptor)
        } catch {
            throw .saveFailed(error.localizedDescription)
        }
    }

    private func save() throws(AccountStoreError) {
        do {
            try context.save()
        } catch {
            throw .saveFailed(error.localizedDescription)
        }
        revision += 1
    }
}
