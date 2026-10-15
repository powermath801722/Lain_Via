//
//  Membership.swift
//  Lain_Via_Catholic_App_Design_2026
//
//  Plans and the account profile.
//
//  What a subscription may never gate is fixed here, in one list, so that no
//  plan can quietly put prayer, the sacraments, parish information, or giving
//  behind a paywall (see FormationView's premium disclosure).
//

import Foundation

/// A tier of access.
nonisolated enum MembershipTier: String, CaseIterable, Identifiable, Codable, Sendable, Comparable {
    case free
    case formation
    case family
    case parish

    var id: String { rawValue }

    private var rank: Int {
        switch self {
        case .free: 0
        case .formation: 1
        case .family: 2
        case .parish: 3
        }
    }

    static func < (lhs: Self, rhs: Self) -> Bool { lhs.rank < rhs.rank }

    var title: String {
        switch self {
        case .free: "Via"
        case .formation: "Via Formation"
        case .family: "Via Family"
        case .parish: "Via for Parishes"
        }
    }

    var tagline: String {
        switch self {
        case .free: "Everything you need to pray, practice, and find your parish."
        case .formation: "Deeper study: courses, retreats, and audio reflections."
        case .family: "Formation for up to six people through Family Sharing."
        case .parish: "Tools for parish staff to publish and verify their own information."
        }
    }

    var symbolName: String {
        switch self {
        case .free: "house"
        case .formation: "graduationcap"
        case .family: "person.3"
        case .parish: "building.columns"
        }
    }

    /// What this tier adds over the one below it.
    var features: [String] {
        switch self {
        case .free:
            [
                "Daily rule of life, history, and optional streaks",
                "Prayer library, guided Rosary, Examen, and Lectio Divina",
                "Private journal and prayer intentions",
                "Liturgical calendar and saint of the day",
                "Worldwide parish search and temporary visits",
                "Study notes on virtues, sacraments, charity, and mission",
                "Mass Mode and Quiet Mode"
            ]
        case .formation:
            [
                "Structured multi-week courses with source notes",
                "Guided audio retreats for Advent and Lent",
                "Long-form reflections on the Sunday readings",
                "Offline downloads of reviewed formation material"
            ]
        case .family:
            [
                "Everything in Via Formation",
                "Shared with up to six people through Family Sharing",
                "Formation tracks for children and teens",
                "Separate, private journals for each person"
            ]
        case .parish:
            [
                "Publish and update Mass and confession times",
                "Parish-confirmed verification for your listing",
                "Post events, volunteer needs, and bulletins",
                "Submit funding requests for review"
            ]
        }
    }

    /// Whether this tier is bought in the App Store.
    ///
    /// The parish tier is an agreement with an organization, set up with Via's
    /// team rather than purchased by an individual.
    var isPurchasable: Bool {
        switch self {
        case .formation, .family: true
        case .free, .parish: false
        }
    }
}

/// A purchasable product, by its App Store identifier.
nonisolated enum MembershipProduct: String, CaseIterable, Identifiable, Sendable {
    case formationMonthly = "via.formation.monthly"
    case formationAnnual = "via.formation.annual"
    case familyMonthly = "via.family.monthly"
    case familyAnnual = "via.family.annual"

    var id: String { rawValue }

    var tier: MembershipTier {
        switch self {
        case .formationMonthly, .formationAnnual: .formation
        case .familyMonthly, .familyAnnual: .family
        }
    }

    var isAnnual: Bool {
        switch self {
        case .formationAnnual, .familyAnnual: true
        case .formationMonthly, .familyMonthly: false
        }
    }

    var periodLabel: String { isAnnual ? "per year" : "per month" }

    static func products(for tier: MembershipTier) -> [MembershipProduct] {
        allCases.filter { $0.tier == tier }
    }

    /// The highest tier among a set of verified product identifiers.
    static func tier(forEntitledProductIDs ids: some Sequence<String>) -> MembershipTier {
        ids.compactMap(MembershipProduct.init(rawValue:))
            .map(\.tier)
            .max() ?? .free
    }
}

nonisolated enum MembershipPolicy {

    /// Never behind a subscription, in any plan, ever.
    static let neverGated = [
        "Prayer and the prayer library",
        "Anything to do with the sacraments",
        "Parish search, schedules, and contact information",
        "Giving to a parish or charity",
        "Your own data, including export and deletion"
    ]

    static let disclosure = """
        Prices and billing periods come from the App Store and are shown before \
        you confirm. Access is determined by a verified App Store transaction, \
        never by a setting on this device. You can cancel at any time in your \
        Apple Account settings.
        """
}

// MARK: - Account

/// How a person signed in.
nonisolated enum SignInMethod: String, Codable, Sendable {
    case apple
    case email

    var title: String {
        switch self {
        case .apple: "Sign in with Apple"
        case .email: "Email"
        }
    }
}

/// The account profile shown in Account.
nonisolated struct AccountProfile: Equatable, Sendable {
    var displayName: String
    var email: String?
    var method: SignInMethod
    var createdAt: Date

    /// Up to two initials for the avatar.
    var initials: String {
        let words = displayName
            .split(whereSeparator: { $0.isWhitespace })
            .prefix(2)
        let letters = words.compactMap(\.first).map { String($0).uppercased() }
        return letters.isEmpty ? "?" : letters.joined()
    }
}

nonisolated enum AccountValidationError: Error, Equatable {
    case nameRequired
    case nameTooLong
    case invalidEmail
}

nonisolated enum AccountValidation {

    static let maximumNameLength = 60

    static func validatedName(_ raw: String) throws(AccountValidationError) -> String {
        let name = raw.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !name.isEmpty else { throw .nameRequired }
        guard name.count <= maximumNameLength else { throw .nameTooLong }
        return name
    }

    /// A deliberately modest check: one "@", a non-empty local part, and a
    /// domain with a dot that does not start or end with one. Real
    /// verification happens by sending mail, which a server must do.
    static func validatedEmail(_ raw: String) throws(AccountValidationError) -> String {
        let email = raw.trimmingCharacters(in: .whitespacesAndNewlines).lowercased()
        let parts = email.split(separator: "@", omittingEmptySubsequences: false)
        guard parts.count == 2 else { throw .invalidEmail }
        let local = parts[0]
        let domain = parts[1]
        guard !local.isEmpty,
              !email.contains(where: \.isWhitespace),
              domain.contains("."),
              !domain.hasPrefix("."),
              !domain.hasSuffix("."),
              !domain.contains("..")
        else { throw .invalidEmail }
        return email
    }
}
