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
///
/// Personal plans (Formation through Extended Family Plus) are one App Store
/// subscription group, ranked by price so the highest verified one wins. Each
/// household plan comes in two versions: with Via Formation, or with the
/// complete Via Formation Plus library ("Plus"). Organization
/// plans (Education, Parishes, Dioceses, Archdioceses) are agreements with an
/// institution, arranged with Via's team rather than bought in the App Store.
nonisolated enum MembershipTier: String, CaseIterable, Identifiable, Codable, Sendable, Comparable {
    case free
    case formation
    case formationPlus
    case family
    case familyPlus
    case extendedFamily
    case extendedFamilyPlus
    case education
    case parish
    case diocese
    case archdiocese

    var id: String { rawValue }

    private var rank: Int {
        switch self {
        case .free: 0
        // Personal plans, by annual price: $39.99, $59.99, $79.99, $99.99,
        // $119.99, $199.99.
        case .formation: 1
        case .family: 2
        case .formationPlus: 3
        case .extendedFamily: 4
        case .familyPlus: 5
        case .extendedFamilyPlus: 6
        case .education: 7
        case .parish: 8
        case .diocese: 9
        case .archdiocese: 10
        }
    }

    static func < (lhs: Self, rhs: Self) -> Bool { lhs.rank < rhs.rank }

    /// Plans for a person or a household.
    /// In the order Plans shows them: each household plan beside its Plus.
    static let personal: [MembershipTier] = [
        .free, .formation, .formationPlus, .family, .familyPlus, .extendedFamily, .extendedFamilyPlus
    ]

    /// Plans for a school, parish, diocese, or archdiocese.
    static let organizations: [MembershipTier] = [.education, .parish, .diocese, .archdiocese]

    var title: String {
        switch self {
        case .free: String(localized: "Free")
        case .formation: String(localized: "Via Formation")
        case .formationPlus: String(localized: "Via Formation Plus")
        case .family: String(localized: "Via Family")
        case .familyPlus: String(localized: "Via Family Plus")
        case .extendedFamily: String(localized: "Via Extended Family")
        case .extendedFamilyPlus: String(localized: "Via Extended Family Plus")
        case .education: String(localized: "Via Education")
        case .parish: String(localized: "Via for Parishes")
        case .diocese: String(localized: "Via for Dioceses")
        case .archdiocese: String(localized: "Via for Archdioceses")
        }
    }

    var tagline: String {
        switch self {
        case .free: String(localized: "Everything you need to pray, practice, and find your parish.")
        case .formation: String(localized: "Deeper study: courses, seasonal retreats, and reading plans.")
        case .formationPlus: String(localized: "The complete library, with the Catechism in a year and preparation guides.")
        case .family: String(localized: "Via Formation for up to six people through Family Sharing.")
        case .familyPlus: String(localized: "Via Formation Plus for up to six people through Family Sharing.")
        case .extendedFamily: String(localized: "Via Formation for grandparents, godparents, and cousins — up to twelve people across households.")
        case .extendedFamilyPlus: String(localized: "Via Formation Plus for up to twelve people across households.")
        case .education: String(localized: "For Catholic schools, religious education, and sacramental preparation programs.")
        case .parish: String(localized: "Tools for parish staff to publish and verify their own information.")
        case .diocese: String(localized: "Every parish in a diocese, verified and supported from one place.")
        case .archdiocese: String(localized: "An archdiocese and the suffragan dioceses of its province.")
        }
    }

    var symbolName: String {
        switch self {
        case .free: "house"
        case .formation: "graduationcap"
        case .formationPlus: "books.vertical"
        case .family: "person.3"
        case .familyPlus: "person.3.fill"
        case .extendedFamily: "person.3.sequence"
        case .extendedFamilyPlus: "person.3.sequence.fill"
        case .education: "studentdesk"
        case .parish: "building.columns"
        case .diocese: "building.2.crop.circle"
        case .archdiocese: "map"
        }
    }

    /// What this tier adds over the one below it.
    var features: [String] {
        switch self {
        case .free:
            [
                String(localized: "Daily rule of life, history, and optional streaks"),
                String(localized: "Prayer library, guided Rosary, Examen, and Lectio Divina"),
                String(localized: "Private journal and prayer intentions"),
                String(localized: "Liturgical calendar and saint of the day"),
                String(localized: "Worldwide parish search and temporary visits"),
                String(localized: "Study notes on virtues, sacraments, charity, and mission"),
                String(localized: "Mass Mode and Quiet Mode"),
                String(localized: "With an account: a patron saint, greeted on their feast, and saved prayers"),
                String(localized: "Prepare for Sunday: the coming Sunday’s readings, prayed ahead")
            ]
        case .formation:
            [
                String(localized: "Reading plans: the Gospels in 90 days and the New Testament in a year"),
                String(localized: "Courses: The Interior Life (6 sessions) and The Mass, part by part (5 sessions)"),
                String(localized: "Seasonal retreats for Advent (4 weeks) and Lent (6 weeks)"),
                String(localized: "Everything works offline")
            ]
        case .formationPlus:
            [
                String(localized: "Everything in Via Formation"),
                String(localized: "The Catechism in a year, about eight paragraphs a day"),
                String(localized: "Preparing for spiritual direction: a five-step guide"),
                String(localized: "Preparing for a general confession: a four-step guide"),
                String(localized: "New courses and retreats first, as they are added")
            ]
        case .family:
            [
                String(localized: "Everything in Via Formation"),
                String(localized: "Shared with up to six people through Family Sharing"),
                String(localized: "Faith at home: eight weeks of Bible stories for children"),
                String(localized: "For teens: Who do you say I am? — six weeks with Jesus in the Gospels"),
                String(localized: "Separate, private journals for each person")
            ]
        case .familyPlus:
            [
                String(localized: "Everything in Via Family"),
                String(localized: "Everything in Via Formation Plus, for each of the six: the spiritual direction and general confession guides"),
                String(localized: "The children’s and teens’ tracks, plus every course and retreat"),
                String(localized: "Live study cohorts for parents, and separate ones for teens")
            ]
        case .extendedFamily:
            [
                String(localized: "Everything in Via Family"),
                String(localized: "Up to twelve people, in more than one household, by invitation"),
                String(localized: "Every course, retreat, and family track, for each of the twelve"),
                String(localized: "Godparent tracks that accompany a godchild through the year"),
                String(localized: "A shared family calendar of baptism days, name days, and anniversaries"),
                String(localized: "Shared intentions that each person chooses to add — never anyone’s journal")
            ]
        case .extendedFamilyPlus:
            [
                String(localized: "Everything in Via Extended Family"),
                String(localized: "Everything in Via Formation Plus, for each of the twelve: the spiritual direction and general confession guides"),
                String(localized: "Live study cohorts for parents, godparents, and teens")
            ]
        case .education:
            [
                String(localized: "Classroom and cohort licenses for students and catechists"),
                String(localized: "Every course, retreat, guide, and family track, for every student and catechist"),
                String(localized: "Curricula for First Communion, Confirmation, and RCIA/OCIA"),
                String(localized: "Catechist dashboards that show progress through lessons, never prayer or journals"),
                String(localized: "Lesson plans aligned to diocesan standards"),
                String(localized: "Managed through Apple School Manager")
            ]
        case .parish:
            [
                String(localized: "Publish and update Mass and confession times"),
                String(localized: "Parish-confirmed verification for your listing"),
                String(localized: "Post events, volunteer needs, and bulletins"),
                String(localized: "Submit funding requests for review"),
                String(localized: "Via Formation Plus for parish staff and ministry leaders: every course, retreat, guide, and family track")
            ]
        case .diocese:
            [
                String(localized: "Everything in Via for Parishes, for every parish in the diocese"),
                String(localized: "Every course, retreat, guide, and family track, for every parish’s staff and families"),
                String(localized: "Diocese-confirmed verification for every parish listing"),
                String(localized: "Diocesan news, events, and appeals in one place"),
                String(localized: "Via Education for diocesan schools and religious education"),
                String(localized: "A dedicated support contact and onboarding for parish staff")
            ]
        case .archdiocese:
            [
                String(localized: "Everything in Via for Dioceses, for the archdiocese"),
                String(localized: "Every course, retreat, guide, and family track, across the province"),
                String(localized: "Coordinated listings across the suffragan dioceses of the province"),
                String(localized: "Province-wide calendars, events, and pastoral letters"),
                String(localized: "Review of formation content by the archdiocese’s own theologians"),
                String(localized: "Priority support and a named account team")
            ]
        }
    }

    /// What this tier will add once it is written and reviewed — shown as
    /// "Coming", never as available.
    var comingFeatures: [String] {
        switch self {
        case .formation:
            [String(localized: "Church history: from the Apostles to today, the twenty-one councils, how doctrine developed, and how the Church is governed")]
        case .formationPlus:
            [String(localized: "The archives: reading plans through the Church Fathers, the councils’ documents, and the encyclicals pope by pope, with a full timeline"),
             String(localized: "Live, small-group study led by trained catechists")]
        default:
            []
        }
    }

    /// Whether this tier is bought in the App Store.
    ///
    /// Organization tiers are agreements with an institution, set up with Via's
    /// team rather than purchased by an individual.
    var isPurchasable: Bool { MembershipProduct.allCases.contains { $0.tier == self } }

    var isOrganization: Bool { Self.organizations.contains(self) }

    /// Sold in the App Store but not yet open for purchase. Twelve people
    /// across households is beyond Family Sharing's six, so these plans wait
    /// for Via accounts and invitations, which need a server.
    var isComingSoon: Bool {
        switch self {
        case .extendedFamily, .extendedFamilyPlus: true
        default: false
        }
    }

    /// The App Store products that buy this tier; empty for organizations.
    var products: [MembershipProduct] { MembershipProduct.products(for: self) }
}

/// A purchasable product, by its App Store identifier.
///
/// Every product is in one auto-renewable subscription group, `Via Membership`
/// (see `Via.storekit`), so moving between plans is an upgrade or downgrade
/// rather than a second subscription.
nonisolated enum MembershipProduct: String, CaseIterable, Identifiable, Sendable {
    case formationMonthly = "via.formation.monthly"
    case formationAnnual = "via.formation.annual"
    case formationPlusMonthly = "via.formationplus.monthly"
    case formationPlusAnnual = "via.formationplus.annual"
    case familyMonthly = "via.family.monthly"
    case familyAnnual = "via.family.annual"
    case familyPlusMonthly = "via.familyplus.monthly"
    case familyPlusAnnual = "via.familyplus.annual"
    case extendedFamilyMonthly = "via.extendedfamily.monthly"
    case extendedFamilyAnnual = "via.extendedfamily.annual"
    case extendedFamilyPlusMonthly = "via.extendedfamilyplus.monthly"
    case extendedFamilyPlusAnnual = "via.extendedfamilyplus.annual"

    var id: String { rawValue }

    var tier: MembershipTier {
        switch self {
        case .formationMonthly, .formationAnnual: .formation
        case .formationPlusMonthly, .formationPlusAnnual: .formationPlus
        case .familyMonthly, .familyAnnual: .family
        case .familyPlusMonthly, .familyPlusAnnual: .familyPlus
        case .extendedFamilyMonthly, .extendedFamilyAnnual: .extendedFamily
        case .extendedFamilyPlusMonthly, .extendedFamilyPlusAnnual: .extendedFamilyPlus
        }
    }

    var isAnnual: Bool { rawValue.hasSuffix(".annual") }

    var periodLabel: String { isAnnual ? String(localized: "per year") : String(localized: "per month") }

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

    /// Apple's standard licensed application end-user agreement, which applies
    /// until Via publishes its own terms.
    static let termsOfUseURL = URL(string: "https://www.apple.com/legal/internet-services/itunes/dev/stdeula/")!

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
        case .apple: String(localized: "Sign in with Apple")
        case .email: String(localized: "Email")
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
    case passwordTooShort
    case passwordTooLong
    case passwordNeedsLetterAndNumber
}

nonisolated enum AccountValidation {

    static let maximumNameLength = 60
    static let minimumPasswordLength = 8
    static let maximumPasswordLength = 128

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

    /// At least eight characters with a letter and a number. Spaces are
    /// allowed, so a passphrase works.
    static func validatedPassword(_ password: String) throws(AccountValidationError) -> String {
        guard password.count >= minimumPasswordLength else { throw .passwordTooShort }
        guard password.count <= maximumPasswordLength else { throw .passwordTooLong }
        guard password.contains(where: \.isLetter), password.contains(where: \.isNumber) else {
            throw .passwordNeedsLetterAndNumber
        }
        return password
    }
}
