//
//  Practice.swift
//  Lain_Via_Catholic_App_Design_2026
//
//  Domain model for personal practice. See CatholicProductCharter.md.
//

import Foundation

/// The categories a user-chosen practice can belong to.
///
/// There is deliberately no `sacrament` case. Sacramental life is a separate
/// feature area, not a habit category (Charter, Principle 2).
///
/// Raw values are persistence identifiers and must never change. Display text is
/// kept separate so it can be localized without migrating stored data.
nonisolated enum PracticeCategory: String, CaseIterable, Identifiable, Codable, Sendable {
    case prayer
    case scripture
    case charity
    case service
    case temperance
    case learning

    var id: String { rawValue }

    var title: String {
        switch self {
        case .prayer: "Prayer"
        case .scripture: "Scripture"
        case .charity: "Charity"
        case .service: "Service"
        case .temperance: "Temperance"
        case .learning: "Learning"
        }
    }

    var symbolName: String {
        switch self {
        case .prayer: "hands.and.sparkles"
        case .scripture: "text.book.closed"
        case .charity: "heart"
        case .service: "person.2"
        case .temperance: "leaf"
        case .learning: "book.closed"
        }
    }
}

/// The seven sacraments of the Catholic Church (CCC 1210–1666).
///
/// This type exists so that sacramental events can be *classified and refused* by
/// the points policy. It is not a progress checklist.
nonisolated enum Sacrament: String, CaseIterable, Identifiable, Codable, Sendable {
    case baptism
    case confirmation
    case eucharist
    case penance
    case anointingOfTheSick
    case holyOrders
    case matrimony

    var id: String { rawValue }

    var title: String {
        switch self {
        case .baptism: "Baptism"
        case .confirmation: "Confirmation"
        case .eucharist: "Eucharist"
        case .penance: "Penance and Reconciliation"
        case .anointingOfTheSick: "Anointing of the Sick"
        case .holyOrders: "Holy Orders"
        case .matrimony: "Matrimony"
        }
    }
}

/// A user-selected practice definition — one line of a personal rule of life.
nonisolated struct Habit: Identifiable, Equatable, Sendable {
    let id: UUID
    var title: String
    var detail: String
    var category: PracticeCategory
    /// Position within the user's rule of life. Stable across launches.
    var sortIndex: Int

    init(
        id: UUID = UUID(),
        title: String,
        detail: String,
        category: PracticeCategory,
        sortIndex: Int = 0
    ) {
        self.id = id
        self.title = title
        self.detail = detail
        self.category = category
        self.sortIndex = sortIndex
    }
}

/// A single recorded practice event.
///
/// `dayKey` is the local calendar day the practice is credited to, encoded as
/// `yyyyMMdd`. Recording is idempotent per `(habitID, dayKey)` so that a repeated
/// tap or a retried network request cannot produce two distinct events.
nonisolated struct PracticeRecord: Identifiable, Equatable, Sendable {
    let id: UUID
    let habitID: UUID
    let dayKey: Int
    let recordedAt: Date
    let category: PracticeCategory

    init(
        id: UUID = UUID(),
        habitID: UUID,
        dayKey: Int,
        recordedAt: Date,
        category: PracticeCategory
    ) {
        self.id = id
        self.habitID = habitID
        self.dayKey = dayKey
        self.recordedAt = recordedAt
        self.category = category
    }
}

/// Converts between dates and the `yyyyMMdd` day key used to credit practices.
///
/// A practice belongs to the day the user experienced, so the key is derived in an
/// explicit calendar rather than from UTC.
nonisolated enum PracticeDay {
    static func key(for date: Date, in calendar: Calendar = .current) -> Int {
        let parts = calendar.dateComponents([.year, .month, .day], from: date)
        guard let year = parts.year, let month = parts.month, let day = parts.day else {
            return 0
        }
        return year * 10_000 + month * 100 + day
    }

    /// The start of the day a key refers to, if the key is well formed.
    static func startOfDay(forKey key: Int, in calendar: Calendar = .current) -> Date? {
        let year = key / 10_000
        let month = (key / 100) % 100
        let day = key % 100
        guard (1...12).contains(month), (1...31).contains(day) else { return nil }
        return calendar.date(from: DateComponents(year: year, month: month, day: day))
    }
}

/// A pairing of a practice with its state for one particular day, for display.
nonisolated struct DailyPractice: Identifiable, Equatable, Sendable {
    let habit: Habit
    let record: PracticeRecord?

    var id: UUID { habit.id }
    var isCompleted: Bool { record != nil }
}
