//
//  CourseLibraryTests.swift
//  Lain_Via_Catholic_App_Design_2026Tests
//
//  The study content of the plans: which plan includes which course, that
//  every session's passages open in their sources, and that Sunday
//  preparation always lands on a Sunday.
//

import Foundation
import Testing
@testable import Via

@Suite("Courses and retreats")
struct CourseLibraryTests {

    @Test func everyPlanIncludesItsContent() {
        for tier in MembershipTier.allCases {
            for course in CourseLibrary.all {
                let expected: Bool = switch course.library {
                case .formation: tier != .free
                case .formationPlus: [.formationPlus, .familyPlus, .extendedFamilyPlus, .education, .parish, .diocese, .archdiocese].contains(tier)
                case .family: [.family, .familyPlus, .extendedFamily, .extendedFamilyPlus, .education, .parish, .diocese, .archdiocese].contains(tier)
                }
                #expect(tier.includes(course) == expected, "\(tier) and \(course.title)")
            }
        }
    }

    /// Every paid plan has some course content, and the free plan has none —
    /// its share is Sunday preparation, which is never gated.
    @Test func everyPaidPlanHasCourses() {
        for tier in MembershipTier.allCases {
            let count = CourseLibrary.all.count { tier.includes($0) }
            if tier == .free {
                #expect(count == 0)
            } else {
                #expect(count > 0, "\(tier) includes no courses")
            }
        }
    }

    @Test func everyPassageOpensInItsSource() {
        for course in CourseLibrary.all {
            #expect(!course.sessions.isEmpty, "\(course.title) has no sessions")
            for session in course.sessions {
                #expect(CitationLabel.url(for: session.scripture) != nil, "\(course.title): \(session.scripture) has no link")
                #expect(CitationLabel.url(for: session.catechism) != nil, "\(course.title): \(session.catechism) has no link")
                #expect(!session.questions.isEmpty, "\(course.title): \(session.title) has no questions")
            }
        }
    }

    @Test func idsAreUnique() {
        let ids = CourseLibrary.all.map(\.id)
        #expect(Set(ids).count == ids.count)
        for course in CourseLibrary.all {
            let titles = course.sessions.map(\.title)
            #expect(Set(titles).count == titles.count, "\(course.title) repeats a session title")
        }
    }

    @Test func sundayPreparationLandsOnASunday() throws {
        let calendar = Calendar(identifier: .gregorian)
        for day in 1...14 {
            let date = try #require(calendar.date(from: DateComponents(year: 2026, month: 11, day: day)))
            let sunday = SundayPreparation.nextSunday(after: date, calendar: calendar)
            #expect(calendar.component(.weekday, from: sunday) == 1)
            #expect(sunday >= calendar.startOfDay(for: date))
            #expect(calendar.dateComponents([.day], from: calendar.startOfDay(for: date), to: sunday).day ?? 99 < 7)
        }
        let readings = SundayPreparation.readingsURL(for: try #require(calendar.date(from: DateComponents(year: 2026, month: 11, day: 22))))
        #expect(readings?.absoluteString == "https://bible.usccb.org/bible/readings/112226.cfm")
    }
}
