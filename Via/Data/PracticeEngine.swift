//
//  PracticeEngine.swift
//  Lain_Via_Catholic_App_Design_2026
//
//  The persistent practice engine. Recording is idempotent per practice per day.
//

import Foundation
import SwiftData

nonisolated enum PracticeEngineError: Error, Equatable {
    case unknownHabit(UUID)
    case saveFailed(String)
}

/// Reads and writes the user's rule of life and their practice records.
///
/// Views call this type; they never touch `ModelContext` directly, and they never
/// compute Virtue Points themselves.
@Observable
final class PracticeEngine {
    /// Incremented on every successful write.
    ///
    /// SwiftData changes made through a `ModelContext` do not themselves
    /// invalidate a SwiftUI view — only `@Query` observes the store directly.
    /// Every read here touches `revision`, which registers the read with the
    /// Observation framework, so a later write re-renders whatever displayed it.
    private(set) var revision: Int = 0

    private let context: ModelContext
    private let calendar: Calendar

    init(context: ModelContext, calendar: Calendar = .current) {
        self.context = context
        self.calendar = calendar
    }

    // MARK: - Rule of life

    /// Installs a starting rule of life the first time the app runs.
    ///
    /// These are suggestions the user can edit or remove, not obligations.
    func seedDefaultRuleOfLifeIfEmpty() throws(PracticeEngineError) {
        let existing = try fetch(FetchDescriptor<StoredHabit>())
        guard existing.isEmpty else { return }

        let defaults: [(String, String, PracticeCategory)] = [
            ("Morning prayer", "A few quiet minutes", .prayer),
            ("Read Scripture", "Today's chosen passage", .scripture),
            ("Pray a decade of the Rosary", "At your own pace", .prayer),
            ("An act of charity", "One concrete act of love", .charity),
            ("Evening reflection", "Review the day in prayer", .prayer)
        ]

        for (index, entry) in defaults.enumerated() {
            context.insert(
                StoredHabit(
                    title: entry.0,
                    detail: entry.1,
                    category: entry.2,
                    sortIndex: index
                )
            )
        }
        try save()
    }

    /// The user's active practices, in their chosen order.
    ///
    /// A rule of life is a handful of rows, so this fetches them all and filters
    /// and sorts in Swift rather than pushing a predicate and a multi-key sort
    /// into the store. That keeps pending inserts visible and behaves predictably.
    func habits() throws(PracticeEngineError) -> [Habit] {
        var descriptor = FetchDescriptor<StoredHabit>()
        descriptor.includePendingChanges = true

        return try fetch(descriptor)
            .filter { !$0.isArchived }
            .sorted {
                $0.sortIndex == $1.sortIndex
                    ? $0.createdAt < $1.createdAt
                    : $0.sortIndex < $1.sortIndex
            }
            .map(\.asHabit)
    }

    func addHabit(
        title: String,
        detail: String,
        category: PracticeCategory
    ) throws(PracticeEngineError) {
        let count = try fetch(FetchDescriptor<StoredHabit>()).count
        context.insert(
            StoredHabit(
                title: title,
                detail: detail,
                category: category,
                sortIndex: count
            )
        )
        try save()
    }

    /// Archives rather than deletes, so past records keep their meaning.
    func archiveHabit(_ habitID: UUID) throws(PracticeEngineError) {
        guard let stored = try storedHabit(habitID) else {
            throw .unknownHabit(habitID)
        }
        stored.isArchived = true
        try save()
    }

    // MARK: - Daily state

    /// Every active practice paired with its record for the given day.
    func dailyPractices(on date: Date) throws(PracticeEngineError) -> [DailyPractice] {
        let dayKey = PracticeDay.key(for: date, in: calendar)
        let recordsByHabit = try records(forDayKey: dayKey)
            .reduce(into: [UUID: PracticeRecord]()) { result, entry in
                result[entry.habitID] = entry.asRecord
            }

        return try habits().map { habit in
            DailyPractice(habit: habit, record: recordsByHabit[habit.id])
        }
    }

    func completedCount(on date: Date) throws(PracticeEngineError) -> Int {
        try dailyPractices(on: date).count(where: \.isCompleted)
    }

    /// Virtue Points recorded on a day.
    ///
    /// Delegates every decision to `VirtuePointPolicy`, which is the only authority
    /// on eligibility (Charter, Principle 1).
    func virtuePoints(on date: Date) throws(PracticeEngineError) -> Int {
        let dayKey = PracticeDay.key(for: date, in: calendar)
        let kinds = try records(forDayKey: dayKey)
            .map { PracticeEventKind.chosenPractice($0.category) }
        return VirtuePointPolicy.points(for: kinds)
    }

    // MARK: - Recording

    /// Records a practice as completed for a day.
    ///
    /// Idempotent: calling this repeatedly for the same practice and day returns the
    /// record that already exists instead of inserting a second event. A double tap
    /// or a retried request therefore cannot inflate a count.
    @discardableResult
    func recordPractice(
        habitID: UUID,
        on date: Date
    ) throws(PracticeEngineError) -> PracticeRecord {
        guard let habit = try storedHabit(habitID) else {
            throw .unknownHabit(habitID)
        }

        let dayKey = PracticeDay.key(for: date, in: calendar)
        if let existing = try entry(habitID: habitID, dayKey: dayKey) {
            return existing.asRecord
        }

        let entry = StoredPracticeEntry(
            habitID: habitID,
            dayKey: dayKey,
            recordedAt: date,
            category: habit.category
        )
        context.insert(entry)
        try save()
        return entry.asRecord
    }

    /// Removes a day's record for a practice. Safe to call when nothing is recorded.
    func undoPractice(
        habitID: UUID,
        on date: Date
    ) throws(PracticeEngineError) {
        let dayKey = PracticeDay.key(for: date, in: calendar)
        guard let existing = try entry(habitID: habitID, dayKey: dayKey) else { return }
        context.delete(existing)
        try save()
    }

    /// Flips a practice between recorded and not recorded.
    @discardableResult
    func togglePractice(
        habitID: UUID,
        on date: Date
    ) throws(PracticeEngineError) -> Bool {
        let dayKey = PracticeDay.key(for: date, in: calendar)
        if try entry(habitID: habitID, dayKey: dayKey) != nil {
            try undoPractice(habitID: habitID, on: date)
            return false
        }
        try recordPractice(habitID: habitID, on: date)
        return true
    }

    // MARK: - Reflections

    /// Saves a private reflection. Never leaves the device's own store.
    func saveReflection(_ body: String, on date: Date) throws(PracticeEngineError) {
        let trimmed = body.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmed.isEmpty else { return }
        context.insert(
            StoredReflection(
                dayKey: PracticeDay.key(for: date, in: calendar),
                createdAt: date,
                body: trimmed
            )
        )
        try save()
    }

    // MARK: - Private

    private func storedHabit(_ habitID: UUID) throws(PracticeEngineError) -> StoredHabit? {
        var descriptor = FetchDescriptor<StoredHabit>(
            predicate: #Predicate { $0.habitID == habitID }
        )
        descriptor.fetchLimit = 1
        descriptor.includePendingChanges = true
        return try fetch(descriptor).first
    }

    private func entry(
        habitID: UUID,
        dayKey: Int
    ) throws(PracticeEngineError) -> StoredPracticeEntry? {
        var descriptor = FetchDescriptor<StoredPracticeEntry>(
            predicate: #Predicate { $0.habitID == habitID && $0.dayKey == dayKey }
        )
        descriptor.fetchLimit = 1
        // Pending inserts must be visible, or two taps in the same run loop turn
        // could each decide that nothing is recorded yet.
        descriptor.includePendingChanges = true
        return try fetch(descriptor).first
    }

    private func records(
        forDayKey dayKey: Int
    ) throws(PracticeEngineError) -> [StoredPracticeEntry] {
        var descriptor = FetchDescriptor<StoredPracticeEntry>(
            predicate: #Predicate { $0.dayKey == dayKey }
        )
        descriptor.includePendingChanges = true
        return try fetch(descriptor)
    }

    private func fetch<T: PersistentModel>(
        _ descriptor: FetchDescriptor<T>
    ) throws(PracticeEngineError) -> [T] {
        // Registers this read with the Observation framework. See `revision`.
        _ = revision

        do {
            return try context.fetch(descriptor)
        } catch {
            throw .saveFailed(error.localizedDescription)
        }
    }

    private func save() throws(PracticeEngineError) {
        do {
            try context.save()
        } catch {
            throw .saveFailed(error.localizedDescription)
        }
        revision += 1
    }
}
