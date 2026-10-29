//
//  SeasonAndPrototypeTests.swift
//  Lain_Via_Catholic_App_Design_2026Tests
//
//  Which color themes the app on each occasion of the year, and the rules behind
//  prototype feedback and validation. See DesignProcess.md.
//

import Foundation
import Testing
@testable import Via

@Suite("Liturgical occasions")
struct LiturgicalOccasionTests {

    private func day(_ year: Int, _ month: Int, _ dayOfMonth: Int) throws -> LiturgicalDay {
        let gregorian = Calendar(identifier: .gregorian)
        // Noon keeps the date clear of any midnight boundary.
        let date = try #require(gregorian.date(from: DateComponents(year: year, month: month, day: dayOfMonth, hour: 12)))
        return try #require(LiturgicalCalendar().day(for: date))
    }

    @Test("Principal days theme the whole app in their own color", arguments: [
        (2026, 11, 2, LiturgicalOccasion.allSouls, LiturgicalColor.violet),
        (2026, 12, 13, .gaudeteSunday, .rose),
        (2026, 12, 25, .christmasDay, .white),
        (2027, 2, 10, .ashWednesday, .violet),
        (2027, 3, 7, .laetareSunday, .rose),
        (2027, 3, 21, .palmSunday, .red),
        (2027, 3, 25, .holyThursday, .white),
        (2027, 3, 26, .goodFriday, .red),
        (2027, 3, 27, .holySaturday, .violet),
        (2027, 3, 28, .easterSunday, .white),
        (2027, 5, 16, .pentecost, .red),
        (2027, 6, 29, .solemnity, .red)
    ])
    func principalDays(year: Int, month: Int, dayOfMonth: Int, occasion: LiturgicalOccasion, color: LiturgicalColor) throws {
        let day = try day(year, month, dayOfMonth)
        #expect(day.occasion == occasion)
        #expect(day.occasion.isPrincipalDay)
        #expect(day.themeColor == color)
    }

    @Test("A memorial keeps the season's theme but is still marked in its own color")
    func memorialKeepsSeasonTheme() throws {
        // Saint Teresa of Jesus: a white memorial in green Ordinary Time.
        let teresa = try day(2026, 10, 15)
        #expect(teresa.color == .white)
        #expect(teresa.themeColor == .green)
        #expect(teresa.hasFeastColor)
    }

    @Test("A feast inside a season keeps the season's theme")
    func feastInsideSeason() throws {
        // The Holy Innocents: red, inside the white Christmas season.
        let innocents = try day(2026, 12, 28)
        #expect(innocents.occasion == .christmasSeason)
        #expect(innocents.themeColor == .white)
        #expect(innocents.hasFeastColor)
    }

    @Test("An ordinary weekday shows no feast marker")
    func ordinaryWeekday() throws {
        let weekday = try day(2026, 10, 21)
        #expect(weekday.occasion == .ordinaryTime)
        #expect(weekday.themeColor == .green)
        #expect(!weekday.hasFeastColor)
    }

    @Test("Every occasion offered in the preview has a title and a real color")
    func everyOccasionIsDescribed() {
        for occasion in LiturgicalOccasion.allCases {
            #expect(!occasion.title.isEmpty)
            #expect(LiturgicalColor.allCases.contains(occasion.color))
        }
    }
}

@Suite("Prototype feedback")
struct PrototypeFeedbackTests {

    private func entry(_ area: PrototypeArea, completed: Bool, ease: Int, note: String = "") throws -> PrototypeFeedback {
        try PrototypeFeedbackRules.make(area: area, completedTask: completed, ease: ease, note: note, colorShown: .green)
    }

    @Test func easeMustBeOneToFive() {
        #expect(throws: PrototypeFeedbackError.easeOutOfRange) { try entry(.home, completed: true, ease: 0) }
        #expect(throws: PrototypeFeedbackError.easeOutOfRange) { try entry(.home, completed: true, ease: 6) }
        #expect(throws: Never.self) { try entry(.home, completed: true, ease: 1) }
        #expect(throws: Never.self) { try entry(.home, completed: true, ease: 5) }
    }

    @Test func notesAreTrimmedAndCapped() throws {
        #expect(try entry(.home, completed: true, ease: 3, note: "  clear  \n").note == "clear")
        let long = String(repeating: "a", count: PrototypeFeedbackRules.maximumNoteLength + 1)
        #expect(throws: PrototypeFeedbackError.noteTooLong) { try entry(.home, completed: true, ease: 3, note: long) }
    }

    @Test func summariesCoverEveryAreaEvenWithoutResponses() {
        let summaries = PrototypeValidation.summarize([])
        #expect(summaries.map(\.area) == PrototypeArea.allCases)
        #expect(summaries.allSatisfy { $0.averageEase == nil && $0.completionRate == 0 && !$0.meetsValidationBar })
    }

    @Test func validationBarNeedsEnoughGoodResponses() throws {
        let four = try (0..<4).map { _ in try entry(.practice, completed: true, ease: 5) }
        #expect(!PrototypeValidation.summarize(four)[1].meetsValidationBar, "Four responses are too few")

        let five = four + [try entry(.practice, completed: true, ease: 5)]
        #expect(PrototypeValidation.summarize(five)[1].meetsValidationBar)

        // Three of five completed unaided is 60%, under the 80% bar.
        let struggling = try (0..<3).map { _ in try entry(.give, completed: true, ease: 5) }
            + (0..<2).map { _ in try entry(.give, completed: false, ease: 5) }
        let give = try #require(PrototypeValidation.summarize(struggling).first { $0.area == .give })
        #expect(give.completionRate == 0.6)
        #expect(!give.meetsValidationBar)

        // Everyone finished, but it felt hard.
        let hard = try (0..<5).map { _ in try entry(.parish, completed: true, ease: 3) }
        #expect(!(try #require(PrototypeValidation.summarize(hard).first { $0.area == .parish })).meetsValidationBar)
    }

    @Test func csvQuotesNotesSoCommasAndQuotesSurvive() throws {
        let csv = PrototypeValidation.csv([try entry(.learn, completed: false, ease: 2, note: "Slow, and the \"Add\" button was hidden")])
        let lines = csv.split(separator: "\n")
        #expect(lines.count == 2)
        #expect(lines[0] == "recorded_at,area,completed_task,ease,color_shown,note")
        #expect(lines[1].hasSuffix(",learn,no,2,green,\"Slow, and the \"\"Add\"\" button was hidden\""))
    }

    @MainActor
    @Test func storePersistsAcrossRelaunchAndDeletes() throws {
        let suite = "via.tests.feedback.\(UUID().uuidString)"
        let defaults = try #require(UserDefaults(suiteName: suite))
        defer { defaults.removePersistentDomain(forName: suite) }

        let store = PrototypeFeedbackStore(defaults: defaults)
        store.record(try entry(.home, completed: true, ease: 4, note: "Found it"))
        #expect(PrototypeFeedbackStore(defaults: defaults).entries.map(\.note) == ["Found it"])

        store.deleteAll()
        #expect(store.entries.isEmpty)
        #expect(PrototypeFeedbackStore(defaults: defaults).entries.isEmpty)
    }
}
