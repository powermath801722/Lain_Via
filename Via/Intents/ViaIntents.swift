//
//  ViaIntents.swift
//  Lain_Via_Catholic_App_Design_2026
//
//  Siri, Shortcuts, Spotlight, and the Action button: record a practice, hear
//  today's place in the Church's year, find confession times, pray the
//  Angelus, start Mass Mode, and open the Library.
//
//  The intents reach the store through `ViaLauncher`, registered in
//  `App.init()` so a cold launch from Siri finds it. Type names, entity
//  identifiers, and phrases are a public contract once shipped: add new ones,
//  never rename or remove these.
//

import AppIntents
import Foundation

// MARK: - Errors

nonisolated enum ViaIntentError: Error, CustomLocalizedStringResourceConvertible {
    case storeUnavailable
    case practiceNotFound
    case noParish

    var localizedStringResource: LocalizedStringResource {
        switch self {
        case .storeUnavailable: "Via couldn’t open your data. Open Via to fix it."
        case .practiceNotFound: "That practice is no longer in your rule of life."
        case .noParish: "You haven’t chosen a home parish yet. Choose one in Via’s Parish tab."
        }
    }
}

// MARK: - Practices

/// One practice in the reader's rule of life.
nonisolated struct PracticeEntity: AppEntity {
    static let typeDisplayRepresentation: TypeDisplayRepresentation = "Practice"
    static let defaultQuery = PracticeQuery()

    /// The habit's own identifier, stable across launches.
    let id: UUID
    let title: String

    var displayRepresentation: DisplayRepresentation {
        DisplayRepresentation(title: "\(title)")
    }
}

struct PracticeQuery: EntityQuery {
    @Dependency private var launcher: ViaLauncher

    func entities(for identifiers: [UUID]) async throws -> [PracticeEntity] {
        let wanted = Set(identifiers)
        return try await practices().filter { wanted.contains($0.id) }
    }

    func suggestedEntities() async throws -> [PracticeEntity] {
        try await practices()
    }

    private func practices() async throws -> [PracticeEntity] {
        try await MainActor.run {
            guard let environment = launcher.environment else { throw ViaIntentError.storeUnavailable }
            let habits = (try? environment.practiceEngine.habits()) ?? []
            return habits.map { PracticeEntity(id: $0.id, title: $0.title) }
        }
    }
}

struct RecordPracticeIntent: AppIntent {
    static let title: LocalizedStringResource = "Record a Practice"
    static let description = IntentDescription("Records one practice from your rule of life for today. Recording it twice changes nothing.")
    static var supportedModes: IntentModes { .background }

    @Parameter(title: "Practice")
    var practice: PracticeEntity

    @Dependency private var launcher: ViaLauncher

    static var parameterSummary: some ParameterSummary {
        Summary("Record \(\.$practice) for today")
    }

    func perform() async throws -> some IntentResult & ProvidesDialog {
        let practiceID = practice.id
        let title = try await MainActor.run {
            guard let environment = launcher.environment else { throw ViaIntentError.storeUnavailable }
            guard let habit = try? environment.practiceEngine.habits().first(where: { $0.id == practiceID }) else {
                throw ViaIntentError.practiceNotFound
            }
            // Idempotent: a retried intent finds today's record and leaves it.
            _ = try environment.practiceEngine.recordPractice(habitID: practiceID, on: Date())
            ViaWidgetSnapshot.publish(from: environment)
            return habit.title
        }
        return .result(dialog: "Recorded \(title) for today.")
    }
}

// MARK: - The Church's year

struct TodayInTheChurchIntent: AppIntent {
    static let title: LocalizedStringResource = "Today in the Church’s Year"
    static let description = IntentDescription("Tells you today’s liturgical day, season, and color.")
    static var supportedModes: IntentModes { .background }

    @Dependency private var launcher: ViaLauncher

    func perform() async throws -> some IntentResult & ProvidesDialog {
        let summary = await MainActor.run { () -> (title: String, season: String, color: String)? in
            let calendar = launcher.environment?.liturgicalCalendar ?? LiturgicalCalendar(options: .universal)
            guard let day = calendar.day(for: Date()) else { return nil }
            let title = day.primaryCelebration?.title ?? day.title
            return (title, day.season.title, day.color.title.lowercased())
        }
        guard let summary else {
            return .result(dialog: "Via couldn’t work out today’s liturgical day.")
        }
        return .result(dialog: "Today is \(summary.title), in \(summary.season). The color is \(summary.color).")
    }
}

// MARK: - Confession

struct ConfessionTimesIntent: AppIntent {
    static let title: LocalizedStringResource = "Confession Times at My Parish"
    static let description = IntentDescription("Reads the confession times Via has for the parish you’re at — your home parish, or the one you’re visiting.")
    static var supportedModes: IntentModes { .background }

    @Dependency private var launcher: ViaLauncher

    func perform() async throws -> some IntentResult & ProvidesDialog {
        let answer = try await MainActor.run { () -> (parish: String, times: [String]) in
            guard let environment = launcher.environment else { throw ViaIntentError.storeUnavailable }
            guard let parish = (try? environment.parishStore.activeParish(at: Date())) ?? nil else {
                throw ViaIntentError.noParish
            }
            let times = (SampleContent.schedules[parish.id] ?? [])
                .filter { $0.kind == .confession }
                .map { "\($0.dayDescription), \($0.timeDescription)" }
            return (parish.name, times)
        }
        guard !answer.times.isEmpty else {
            return .result(dialog: "Via doesn’t have confession times for \(answer.parish) yet. The parish website or bulletin will have them.")
        }
        let times = answer.times.formatted(.list(type: .and))
        return .result(dialog: "Confession at \(answer.parish): \(times).")
    }
}

// MARK: - Prayer and Mass

struct PrayAngelusIntent: AppIntent {
    static let title: LocalizedStringResource = "Pray the Angelus"
    static let description = IntentDescription("Opens the Angelus — or the Regina Caeli, which takes its place in Easter Time.")
    static var supportedModes: IntentModes { .foreground }

    @Dependency private var launcher: ViaLauncher

    func perform() async throws -> some IntentResult {
        try await MainActor.run {
            guard let environment = launcher.environment else { throw ViaIntentError.storeUnavailable }
            let isEasterTime = environment.liturgicalCalendar.day(for: Date())?.season == .easter
            environment.requestedPrayer = PrayerLibrary.prayer(id: isEasterTime ? "prayer.regina-caeli" : "prayer.angelus")
        }
        return .result()
    }
}

struct TodaysMassReadingsIntent: AppIntent {
    static let title: LocalizedStringResource = "Today’s Mass Readings"
    static let description = IntentDescription("Opens today’s Mass readings, published by the USCCB.")

    func perform() async throws -> some IntentResult & OpensIntent {
        guard let url = await HomeView.massReadingsURL(for: Date()) else {
            throw ViaIntentError.storeUnavailable
        }
        return .result(opensIntent: OpenURLIntent(url))
    }
}

struct StartMassModeIntent: AppIntent {
    static let title: LocalizedStringResource = "Start Mass Mode"
    static let description = IntentDescription("Opens Mass Mode: a minimal screen with no prompts, points, or promotions.")
    static var supportedModes: IntentModes { .foreground }

    @Dependency private var launcher: ViaLauncher

    func perform() async throws -> some IntentResult {
        try await MainActor.run {
            guard let environment = launcher.environment else { throw ViaIntentError.storeUnavailable }
            environment.isMassModePresented = true
        }
        return .result()
    }
}

// MARK: - Library

struct OpenLibraryIntent: AppIntent {
    static let title: LocalizedStringResource = "Open the Library"
    static let description = IntentDescription("Opens Via’s Library: every book and source in Via — the Bible, the Catechism, the councils, the encyclicals, the Fathers and Doctors, prayers, and saints — on one searchable page.")
    static var supportedModes: IntentModes { .foreground }

    @Dependency private var launcher: ViaLauncher

    func perform() async throws -> some IntentResult {
        try await MainActor.run {
            guard let environment = launcher.environment else { throw ViaIntentError.storeUnavailable }
            // Learn opens it, so the way back is Learn's, then Home's.
            environment.isLibraryRequested = true
            environment.requestedTab = .learn
        }
        return .result()
    }
}

// MARK: - Focus

/// Turns Quiet Mode on with a Focus the reader chooses — a "Mass" Focus, for
/// instance. The reader connects the two in Settings › Focus; Via itself never
/// decides when someone is at prayer.
struct QuietModeFocusFilter: SetFocusFilterIntent {
    static let title: LocalizedStringResource = "Via Quiet Mode"
    static let description = IntentDescription("Turns on Via’s Quiet Mode while this Focus is on: no promotions, appeals, or premium formation.")

    @Parameter(title: "Quiet Mode", default: true)
    var isQuietModeOn: Bool

    @Dependency private var launcher: ViaLauncher

    var displayRepresentation: DisplayRepresentation {
        isQuietModeOn ? "Quiet Mode on" : "Quiet Mode off"
    }

    func perform() async throws -> some IntentResult {
        let isOn = isQuietModeOn
        try await MainActor.run {
            guard let environment = launcher.environment else { throw ViaIntentError.storeUnavailable }
            environment.isQuietModeEnabled = isOn
        }
        return .result()
    }
}

// MARK: - App Shortcuts

/// Ready in Siri, Spotlight, and Shortcuts without any setup.
nonisolated struct ViaShortcuts: AppShortcutsProvider {
    static var appShortcuts: [AppShortcut] {
        AppShortcut(
            intent: RecordPracticeIntent(),
            phrases: [
                "Record a practice in \(.applicationName)",
                "Record \(\.$practice) in \(.applicationName)"
            ],
            shortTitle: "Record a Practice",
            systemImageName: "checkmark.circle"
        )
        AppShortcut(
            intent: PrayAngelusIntent(),
            phrases: [
                "Pray the Angelus with \(.applicationName)",
                "Open the Angelus in \(.applicationName)"
            ],
            shortTitle: "Pray the Angelus",
            systemImageName: "bell"
        )
        AppShortcut(
            intent: TodaysMassReadingsIntent(),
            phrases: [
                "Today’s Mass readings in \(.applicationName)",
                "Open the readings in \(.applicationName)"
            ],
            shortTitle: "Mass Readings",
            systemImageName: "book.pages"
        )
        AppShortcut(
            intent: TodayInTheChurchIntent(),
            phrases: [
                "What is today in \(.applicationName)",
                "What day of the Church’s year is it in \(.applicationName)"
            ],
            shortTitle: "Today in the Church",
            systemImageName: "calendar"
        )
        AppShortcut(
            intent: ConfessionTimesIntent(),
            phrases: [
                "When is confession in \(.applicationName)",
                "Confession times in \(.applicationName)"
            ],
            shortTitle: "Confession Times",
            systemImageName: "building.columns"
        )
        AppShortcut(
            intent: StartMassModeIntent(),
            phrases: [
                "Start Mass Mode in \(.applicationName)",
                "Turn on Mass Mode in \(.applicationName)"
            ],
            shortTitle: "Mass Mode",
            systemImageName: "moon.stars"
        )
        AppShortcut(
            intent: OpenLibraryIntent(),
            phrases: [
                "Open the Library in \(.applicationName)",
                "Find a book in \(.applicationName)"
            ],
            shortTitle: "Library",
            systemImageName: "books.vertical"
        )
    }
}
