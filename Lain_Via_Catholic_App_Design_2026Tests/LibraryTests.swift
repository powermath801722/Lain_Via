//
//  LibraryTests.swift
//  Lain_Via_Catholic_App_Design_2026Tests
//
//  The Library gathers what Via already has and invents nothing: every
//  shelf is there and full, every link is one Via already holds, and search
//  reaches across all of them, the saints included.
//

import Foundation
import Testing
@testable import Via

@Suite("Library")
struct LibraryTests {

    @Test func everyShelfIsThereAndNoneIsEmpty() {
        #expect(ViaLibrary.sections.map(\.kind) == LibrarySection.Kind.allCases)
        for section in ViaLibrary.sections {
            #expect(!section.items.isEmpty, "\(section.kind) is empty")
        }
    }

    @Test func shelvesHoldEveryEntryOfTheirIndex() {
        #expect(ViaLibrary.section(.doctors)?.count == DoctorsOfTheChurch.all.count)
        #expect(ViaLibrary.section(.fathers)?.count == PrimarySources.fathers.count)
        #expect(ViaLibrary.section(.councils)?.count
                == PrimarySources.councils.count + PrimarySources.vaticanII.count + PrimarySources.vaticanI.count)
        #expect(ViaLibrary.section(.encyclicals)?.count
                == PrimarySources.encyclicalIndexes.count + PrimarySources.landmarkEncyclicals.count)
        #expect(ViaLibrary.section(.courses)?.count == CourseLibrary.all.count)
        #expect(ViaLibrary.section(.readingPlans)?.count == ReadingPlan.allCases.count)
        #expect(ViaLibrary.section(.catechismTopics)?.count == CatechismStudy.topics.count)
        #expect(ViaLibrary.section(.generousLife)?.count == CatechismStudy.generousLife.count)
        #expect(ViaLibrary.section(.organizations)?.count == OrganizationDirectory.all.count)
        #expect(ViaLibrary.section(.saints)?.count == SaintIndex.rows.count)
        // The Bible, then each of its 73 books.
        #expect(ViaLibrary.section(.scripture)?.count == 74)
    }

    /// No link is new: each one is already in an index Via checked.
    @Test func everyLinkIsOneViaAlreadyHas() {
        let books = (NewTestament.books + OldTestament.salvationHistory.map(\.book)
                     + OldTestament.wisdomBooks.map(\.book) + [OldTestament.psalms])
            .compactMap { OldTestament.url($0, 1) }
        let studySources: [StudySource] = ScriptureStudy.sources + PrayerStudy.sources + VirtueCatalog.sources
            + Sacrament.sources + CharityStudy.sources + MissionStudy.sources + FaithStage.sources
            + LiturgicalColorGuide.sources + SaintLibrary.sources + CatechismStudy.sources
        let canonLawParts = CourseLibrary.all.flatMap(\.sessions).compactMap(\.source?.url)
        let known = Set(PrimarySources.allLinks + DoctorsOfTheChurch.all.compactMap(\.url)
                        + studySources.compactMap(\.url) + books + canonLawParts)

        for item in ViaLibrary.sections.flatMap(\.items) {
            if let url = item.url {
                #expect(known.contains(url), "\(item.id) links to \(url), which no index holds")
            }
        }
    }

    @Test func identifiersAreUnique() {
        let ids = ViaLibrary.sections.flatMap(\.items).map(\.id)
        #expect(Set(ids).count == ids.count)
    }

    @Test func searchReachesEveryKindOfShelf() {
        let augustine = ViaLibrary.search("augustine")
        #expect(augustine.contains { $0.kind == .doctors })
        #expect(augustine.contains { $0.kind == .fathers })
        #expect(augustine.contains { $0.kind == .saints })

        // The encyclical itself, and the course that reads it.
        let rerum = ViaLibrary.search("Rerum Novarum")
        #expect(rerum.first?.kind == .encyclicals)
        #expect(rerum.first?.items.first?.id == "enc.rerum-novarum")

        // Accents and case don't matter.
        #expect(ViaLibrary.search("LAUDATO SI").contains { $0.kind == .encyclicals })
        #expect(ViaLibrary.search("genesis").first?.kind == .scripture)

        #expect(ViaLibrary.search("zzzz-nothing").isEmpty)
        #expect(ViaLibrary.search("  ").count == ViaLibrary.sections.count)
    }

    @Test func saintResultsAreCapped() {
        let saints = ViaLibrary.search("saint").first { $0.kind == .saints }
        #expect((saints?.items.count ?? 0) <= ViaLibrary.maximumSaintResults + 2)
    }
}
