//
//  SampleContent.swift
//  Lain_Via_Catholic_App_Design_2026
//
//  Illustrative fixtures for the local prototype.
//
//  None of this is connected to a real parish, organization, or payment processor.
//  Replace with a repository backed by the authenticated API before any of it is
//  presented as real.
//

import Foundation

nonisolated enum SampleContent {

    // MARK: - Parishes

    /// Deterministic identifiers, so the seeded home parish survives a relaunch.
    static let saintBrigidID = UUID(uuidString: "A1B2C3D4-0000-4000-8000-000000000001")!
    static let holyRedeemerID = UUID(uuidString: "A1B2C3D4-0000-4000-8000-000000000002")!
    static let saintMonicaID = UUID(uuidString: "A1B2C3D4-0000-4000-8000-000000000003")!

    static let parishes: [ParishReference] = [
        ParishReference(
            id: saintBrigidID,
            name: "Saint Brigid of Kildare",
            dioceseName: "Sample Diocese",
            city: "Riverbend",
            region: "Illustrative",
            verification: .parishConfirmed,
            updatedAt: Date(timeIntervalSince1970: 1_760_000_000)
        ),
        ParishReference(
            id: holyRedeemerID,
            name: "Holy Redeemer",
            dioceseName: "Sample Diocese",
            city: "Marchfield",
            region: "Illustrative",
            verification: .platformReviewed,
            updatedAt: Date(timeIntervalSince1970: 1_759_000_000)
        ),
        ParishReference(
            id: saintMonicaID,
            name: "Saint Monica",
            dioceseName: "Sample Diocese",
            city: "Eastport",
            region: "Illustrative",
            verification: .unverified,
            updatedAt: Date(timeIntervalSince1970: 1_758_000_000)
        )
    ]

    static let schedules: [UUID: [LiturgicalSchedule]] = [
        saintBrigidID: [
            LiturgicalSchedule(
                kind: .mass,
                dayDescription: "Sunday",
                timeDescription: "8:00 AM, 10:30 AM, 5:00 PM",
                timeZoneIdentifier: "America/New_York",
                verification: .parishConfirmed,
                sourceNote: "Published by the parish office"
            ),
            LiturgicalSchedule(
                kind: .confession,
                dayDescription: "Saturday",
                timeDescription: "3:30 PM – 4:30 PM",
                timeZoneIdentifier: "America/New_York",
                verification: .parishConfirmed,
                sourceNote: "Published by the parish office"
            )
        ],
        holyRedeemerID: [
            LiturgicalSchedule(
                kind: .mass,
                dayDescription: "Sunday",
                timeDescription: "9:00 AM, 11:00 AM",
                timeZoneIdentifier: "America/New_York",
                verification: .unverified,
                sourceNote: "Submitted by a parishioner and not yet confirmed"
            )
        ],
        saintMonicaID: []
    ]

    // MARK: - Parish activity

    /// Community facts, which is the only thing allowed to change the illustration.
    static let activity = ParishActivity(
        eventInProgress: false,
        volunteerEventScheduled: true,
        pantryHasOpenNeed: true,
        requestRecentlyFulfilled: false
    )

    // MARK: - Funding

    private static let organizationID = UUID(
        uuidString: "B1B2C3D4-0000-4000-8000-000000000001"
    )!

    static let fundingRequests: [FundingRequest] = [
        FundingRequest(
            id: UUID(uuidString: "C1B2C3D4-0000-4000-8000-000000000001")!,
            organizationID: organizationID,
            organizationName: "Saint Brigid of Kildare (illustrative)",
            parishID: saintBrigidID,
            title: "Youth retreat supplies",
            summary: """
                Illustrative request for retreat materials, meals, and activity \
                supplies for thirty young people.
                """,
            goalCents: 30_000,
            raisedCents: 21_500,
            currencyCode: "USD",
            status: .funding,
            verification: .platformReviewed,
            approvedAt: Date(timeIntervalSince1970: 1_759_500_000),
            expiresAt: nil,
            publicBeneficiaryDescription: "Parish Youth Ministry",
            feeBasisPoints: 200,
            feeDisposition: .deductedFromDonation,
            isTaxDeductible: nil,
            surplusPolicy: """
                Any amount above the goal would be directed to the parish youth \
                ministry's general fund.
                """
        ),
        FundingRequest(
            id: UUID(uuidString: "C1B2C3D4-0000-4000-8000-000000000002")!,
            organizationID: organizationID,
            organizationName: "Saint Brigid of Kildare (illustrative)",
            parishID: saintBrigidID,
            title: "Food pantry restock",
            summary: """
                Illustrative request to restock the parish pantry's shelf-stable \
                goods for the coming month.
                """,
            goalCents: 120_000,
            raisedCents: 48_000,
            currencyCode: "USD",
            status: .funding,
            verification: .parishConfirmed,
            approvedAt: Date(timeIntervalSince1970: 1_759_900_000),
            expiresAt: nil,
            // Names, medical details, and photographs of recipients are
            // deliberately absent (Charter, Principle 3).
            publicBeneficiaryDescription: "Parish Family Assistance Fund",
            feeBasisPoints: 100,
            feeDisposition: .addedToPayment,
            isTaxDeductible: nil,
            surplusPolicy: """
                Any amount above the goal would carry forward to next month's \
                pantry order.
                """
        )
    ]

    /// The one request Home features.
    ///
    /// Chosen by transparent criteria — the open, parish-confirmed request closest
    /// to its goal — rather than by whichever one is most emotionally effective.
    static var featuredFundingRequest: FundingRequest? {
        fundingRequests
            .filter { $0.status.acceptsDonations && $0.verification >= .parishConfirmed }
            .max { $0.progress < $1.progress }
            ?? fundingRequests.first { $0.status.acceptsDonations }
    }

    static let featuredRequestCriteria = """
        Shown because it is open for donations and confirmed by the parish. \
        Requests are never ordered by how urgent they can be made to sound.
        """

    // MARK: - Formation

    static let formationItems: [FormationItem] = [
        FormationItem(
            id: "formation.interior-life",
            title: "The Interior Life",
            summary: """
                Six sessions on prayer, attention, virtue, sacrifice, charity, and \
                perseverance, with source notes and guided reflection.
                """,
            attribution: "Via Formation",
            languageCode: "en",
            audience: "Adults",
            reviewerName: "Pending theological review",
            reviewedAt: nil,
            contentVersion: 1,
            reviewState: .underReview,
            sources: [
                SourceReference(
                    work: "Catechism of the Catholic Church",
                    locator: "2558–2565"
                )
            ],
            corrections: [],
            nextReviewDue: nil,
            requiresSubscription: true
        ),
        FormationItem(
            id: "formation.what-is-prayer",
            title: "What prayer is",
            summary: """
                A short introduction to prayer as the raising of the mind and heart \
                to God.
                """,
            attribution: "Via Formation",
            languageCode: "en",
            audience: "All readers",
            reviewerName: "Sample Reviewer",
            reviewedAt: Date(timeIntervalSince1970: 1_757_000_000),
            contentVersion: 2,
            reviewState: .published,
            sources: [
                SourceReference(
                    work: "Catechism of the Catholic Church",
                    locator: "2559",
                    url: URL(string: "https://www.vatican.va/archive/ENG0015/__P8H.HTM")
                )
            ],
            corrections: [],
            nextReviewDue: Date(timeIntervalSince1970: 1_820_000_000),
            requiresSubscription: false
        )
    ]

    /// Formation items the app is permitted to show a reader right now.
    static var presentableFormationItems: [FormationItem] {
        formationItems.filter(\.isPresentable)
    }

    /// Items held back, so the prototype shows the pipeline doing its job rather
    /// than hiding it.
    static var itemsAwaitingReview: [FormationItem] {
        formationItems.filter { !$0.isPresentable }
    }
}
