//
//  CharityMission.swift
//  Lain_Via_Catholic_App_Design_2026
//
//  Study notes for Formation 05 (Charity) and 06 (Mission), and a directory of
//  Catholic organizations a reader can search.
//
//  The directory lists real organizations with their own published web
//  addresses. Via has no partnership with any of them and has not verified their
//  programs, so each entry says so. Via does not invent "projects": a reader is
//  sent to the organization's own site for its current work, and the nearby
//  search uses live Apple Maps results rather than fixtures.
//

import Foundation

// MARK: - Catholic social teaching

/// A theme of Catholic social teaching.
nonisolated struct SocialTeachingTheme: Identifiable, Hashable, Sendable {
    let id: String
    let title: String
    let summary: String
    let explanation: [String]
    let inPractice: [String]
    let citations: [String]
    let symbolName: String
}

/// A work of mercy (CCC 2447).
nonisolated struct WorkOfMercy: Identifiable, Hashable, Sendable {
    enum Kind: String, Sendable { case corporal, spiritual }

    let kind: Kind
    let title: String
    let example: String
    let scripture: String?

    var id: String { kind.rawValue + title }
}

nonisolated enum CharityStudy {

    static let introduction = [
        "Charity is the theological virtue by which we love God above all things and our neighbor as ourselves for the love of God. It is not first a program but a Person: “God is love, and whoever remains in love remains in God and God in him.”",
        "For the Church, charity is not a kind of welfare activity which could equally well be left to others, but is a part of her nature, an indispensable expression of her very being. Benedict XVI names three inseparable responsibilities of the Church: proclaiming the Word of God, celebrating the sacraments, and exercising the ministry of charity.",
        "The Church’s love for the poor is part of her constant tradition. It extends not only to material poverty but also to the many forms of cultural and religious poverty. Christian charity is personal — it looks the other in the face — and it is also social, seeking to change the conditions that cause suffering."
    ]

    static let introductionCitation = "CCC 1822, 2443–2449 · 1 John 4:16 · Deus Caritas Est 22, 25"

    static let worksOfMercy: [WorkOfMercy] = [
        WorkOfMercy(kind: .corporal, title: "Feed the hungry", example: "Volunteer at a parish pantry or bring a meal to a family in need.", scripture: "Matthew 25:35"),
        WorkOfMercy(kind: .corporal, title: "Give drink to the thirsty", example: "Support clean-water work; offer water to workers on a hot day.", scripture: "Matthew 25:35"),
        WorkOfMercy(kind: .corporal, title: "Clothe the naked", example: "Donate good-quality clothing, not only what you no longer want.", scripture: "Matthew 25:36"),
        WorkOfMercy(kind: .corporal, title: "Shelter the homeless", example: "Serve at a shelter; support housing ministries and refugee resettlement.", scripture: "Matthew 25:35"),
        WorkOfMercy(kind: .corporal, title: "Visit the sick", example: "Visit a homebound parishioner; call a friend in the hospital.", scripture: "Matthew 25:36"),
        WorkOfMercy(kind: .corporal, title: "Visit the imprisoned", example: "Pray for prisoners and their families; support prison ministry.", scripture: "Matthew 25:36"),
        WorkOfMercy(kind: .corporal, title: "Bury the dead", example: "Attend funerals; support grieving families in the weeks after.", scripture: "Tobit 1:17"),
        WorkOfMercy(kind: .spiritual, title: "Instruct the ignorant", example: "Teach religious education; share what you have learned, humbly.", scripture: nil),
        WorkOfMercy(kind: .spiritual, title: "Counsel the doubtful", example: "Listen patiently to someone struggling with faith.", scripture: nil),
        WorkOfMercy(kind: .spiritual, title: "Admonish sinners", example: "Speak a hard truth privately, gently, and only out of love.", scripture: "Matthew 18:15"),
        WorkOfMercy(kind: .spiritual, title: "Bear wrongs patiently", example: "Let a slight pass without retaliation.", scripture: "Colossians 3:13"),
        WorkOfMercy(kind: .spiritual, title: "Forgive offenses willingly", example: "Forgive before the other person asks.", scripture: "Matthew 6:14"),
        WorkOfMercy(kind: .spiritual, title: "Comfort the afflicted", example: "Sit with someone who is grieving; send a note.", scripture: "2 Corinthians 1:3–4"),
        WorkOfMercy(kind: .spiritual, title: "Pray for the living and the dead", example: "Keep a list of intentions; offer a Mass for someone who has died.", scripture: "2 Maccabees 12:46")
    ]

    static let worksCitation = "CCC 2447"

    static let themes: [SocialTeachingTheme] = [
        SocialTeachingTheme(
            id: "cst.dignity",
            title: "Life and dignity of the human person",
            summary: "Every human life is sacred, from conception to natural death.",
            explanation: [
                "The dignity of the human person is rooted in his creation in the image and likeness of God. Every other principle of social teaching rests on this one.",
                "Human life must be respected and protected absolutely from the moment of conception. The Church’s concern for life embraces the unborn, the sick, the elderly, the disabled, and every person whose dignity is threatened."
            ],
            inPractice: ["Support pregnancy help and parenting resources", "Accompany the dying and their families", "Refuse speech that dehumanizes anyone"],
            citations: ["CCC 1700–1715", "CCC 2258–2283", "Compendium 105–114"],
            symbolName: "person"
        ),
        SocialTeachingTheme(
            id: "cst.community",
            title: "Call to family, community, and participation",
            summary: "The person is social; the family is the first cell of society.",
            explanation: [
                "The human person needs life in society. The family is the original cell of social life, and it deserves the support of the whole community.",
                "People have a right and a duty to participate in society, seeking together the common good — the sum of social conditions which allow people to reach their fulfillment more fully and more easily."
            ],
            inPractice: ["Protect family time", "Take part in parish and civic life", "Vote and engage public questions conscientiously"],
            citations: ["CCC 1878–1885", "CCC 1905–1912", "CCC 2207–2213"],
            symbolName: "person.3"
        ),
        SocialTeachingTheme(
            id: "cst.rights",
            title: "Rights and responsibilities",
            summary: "Every person has rights that flow from dignity — and duties to others.",
            explanation: [
                "Respect for the human person entails respect for the rights that flow from his dignity as a creature. These rights are prior to society and must be recognized by it.",
                "Rights carry corresponding duties: to one another, to families, and to the larger society."
            ],
            inPractice: ["Defend religious freedom for all", "Advocate for basic needs: food, shelter, health care", "Meet your own obligations faithfully"],
            citations: ["CCC 1929–1933", "CCC 2104–2109", "Compendium 152–159"],
            symbolName: "scale.3d"
        ),
        SocialTeachingTheme(
            id: "cst.poor",
            title: "Option for the poor and vulnerable",
            summary: "The needs of the poor come first in how we judge a society.",
            explanation: [
                "Those who are oppressed by poverty are the object of a preferential love on the part of the Church, which since her origin has never ceased to work for their relief, defense, and liberation.",
                "Love for the poor is incompatible with immoderate love of riches or their selfish use. Giving to the poor is a witness to fraternal charity and also a work of justice pleasing to God."
            ],
            inPractice: ["Serve directly, not only from a distance", "Ask how a decision affects the poorest", "Give regularly and privately"],
            citations: ["CCC 2443–2449", "Compendium 182–184", "Evangelii Gaudium 198"],
            symbolName: "hand.raised"
        ),
        SocialTeachingTheme(
            id: "cst.work",
            title: "Dignity of work and rights of workers",
            summary: "Work is for the person, not the person for work.",
            explanation: [
                "Human work proceeds directly from persons created in the image of God and called to prolong the work of creation. Work is for man, not man for work.",
                "A just wage is the legitimate fruit of work. Refusing or withholding it can be a grave injustice. Workers have the right to safe conditions and to form associations."
            ],
            inPractice: ["Pay employees and contractors justly and on time", "Treat service workers with respect", "Offer your own work to God"],
            citations: ["CCC 2427–2436", "Compendium 255–322"],
            symbolName: "hammer"
        ),
        SocialTeachingTheme(
            id: "cst.solidarity",
            title: "Solidarity",
            summary: "We are one human family, whatever our differences.",
            explanation: [
                "Solidarity is a firm and persevering determination to commit oneself to the common good, because we are all really responsible for all.",
                "It is expressed in the just distribution of goods and in efforts for peace among nations."
            ],
            inPractice: ["Pray for places of conflict by name", "Support international relief", "Welcome migrants and refugees"],
            citations: ["CCC 1939–1942", "Compendium 192–196"],
            symbolName: "globe"
        ),
        SocialTeachingTheme(
            id: "cst.creation",
            title: "Care for God’s creation",
            summary: "The goods of the earth are a gift held in trust for every generation.",
            explanation: [
                "The seventh commandment enjoins respect for the integrity of creation. Dominion over creation is not absolute; it is limited by concern for the quality of life of one’s neighbor, including generations to come.",
                "Pope Francis calls for an integral ecology in which care for the earth and care for the poor are inseparable."
            ],
            inPractice: ["Waste less, especially food", "Choose simplicity in consumption", "Support communities harmed by environmental damage"],
            citations: ["CCC 2415–2418", "Laudato Si’ 137–162"],
            symbolName: "leaf"
        )
    ]

    static let principles: [StudySection] = [
        StudySection(
            title: "The common good",
            paragraphs: ["The sum total of social conditions which allow people, either as groups or as individuals, to reach their fulfillment more fully and more easily. It consists of respect for the person, social well-being and development, and peace."],
            citation: "CCC 1905–1912"
        ),
        StudySection(
            title: "Subsidiarity",
            paragraphs: ["A community of a higher order should not interfere in the internal life of a community of a lower order, depriving the latter of its functions, but rather support it in case of need. What families and local communities can do well, they should be helped to do."],
            citation: "CCC 1883–1885"
        ),
        StudySection(
            title: "Universal destination of goods",
            paragraphs: ["The goods of creation are destined for the whole human race. The right to private property does not abolish this; the owner is a steward who should make them fruitful and share their benefits."],
            citation: "CCC 2402–2406"
        )
    ]

    static let cards: [StudyCard] = [
        StudyCard(question: "What are the three inseparable responsibilities of the Church, according to Deus Caritas Est?", answer: "Proclaiming the Word of God, celebrating the sacraments, and exercising the ministry of charity.", citation: "Deus Caritas Est 25"),
        StudyCard(question: "How many works of mercy are there?", answer: "Fourteen: seven corporal and seven spiritual.", citation: "CCC 2447"),
        StudyCard(question: "What is subsidiarity?", answer: "Higher communities should support, not absorb, the functions of lower ones such as families and local groups.", citation: "CCC 1883"),
        StudyCard(question: "What is the common good?", answer: "The social conditions that allow people to reach their fulfillment more fully and more easily.", citation: "CCC 1906")
    ]

    static let sources: [StudySource] = [.catechism, .deusCaritasEst, .socialCompendium, .caritasInVeritate, .laudatoSi, .fratelliTutti]
}

// MARK: - Mission

nonisolated enum MissionStudy {

    static let introduction = [
        "“Go, therefore, and make disciples of all nations, baptizing them in the name of the Father, and of the Son, and of the Holy Spirit, teaching them to observe all that I have commanded you.” The Church is missionary by her very nature: she was sent by Christ to be the universal sacrament of salvation.",
        "Mission is not reserved to priests and religious working far away. Every baptized person is a missionary disciple. Lay people fulfill their prophetic mission by evangelization — the proclamation of Christ by word and the testimony of life — in the ordinary circumstances of the world.",
        "St. Paul VI wrote that evangelizing is the grace and vocation proper to the Church, her deepest identity: she exists in order to evangelize. Modern people listen more willingly to witnesses than to teachers, and if they listen to teachers, it is because they are witnesses."
    ]

    static let introductionCitation = "Matthew 28:19–20 · CCC 849–856, 905 · Evangelii Nuntiandi 14, 41 · Evangelii Gaudium 120"

    static let dimensions: [StudySection] = [
        StudySection(
            title: "Witness of life",
            paragraphs: ["The first means of evangelization is the witness of an authentically Christian life. Before anything is said, a life given to God and neighbor raises the question: why do they live like this?"],
            bullets: ["Integrity at work", "Joy that does not depend on circumstances", "Visible care for the poor"],
            citation: "Evangelii Nuntiandi 21, 41"
        ),
        StudySection(
            title: "Proclamation",
            paragraphs: ["Witness alone is not enough. There is no true evangelization if the name, the teaching, the life, the promises, the kingdom, and the mystery of Jesus of Nazareth are not proclaimed."],
            bullets: ["Being ready to give a reason for your hope", "Inviting someone to Mass or to a parish event", "Sharing what faith has meant to you, simply"],
            citation: "Evangelii Nuntiandi 22 · 1 Peter 3:15"
        ),
        StudySection(
            title: "Mission ad gentes",
            paragraphs: ["The Church also sends missionaries to peoples and places where Christ is not yet known or where the Church is not yet rooted. This specific mission remains always valid and urgent."],
            bullets: ["Supporting mission dioceses", "Praying for missionaries by name", "Considering a period of lay mission service"],
            citation: "Ad Gentes 6 · Redemptoris Missio 31–40"
        ),
        StudySection(
            title: "Mission at home",
            paragraphs: ["Whole groups of the baptized have lost a living sense of the faith. Pope Francis calls for a Church “going forth” — a missionary option capable of transforming customs, schedules, and structures for the evangelization of today’s world."],
            bullets: ["Welcoming those returning to the Church", "Accompanying newcomers through OCIA", "Visiting the lapsed with love, not pressure"],
            citation: "Evangelii Gaudium 20–27 · Redemptoris Missio 33"
        )
    ]

    static let cards: [StudyCard] = [
        StudyCard(question: "Why is the Church “missionary by her very nature”?", answer: "Because she was sent by Christ to all nations, as the universal sacrament of salvation.", citation: "CCC 849 · Ad Gentes 2"),
        StudyCard(question: "What did Paul VI say modern people listen to more willingly?", answer: "Witnesses rather than teachers — and teachers because they are witnesses.", citation: "Evangelii Nuntiandi 41"),
        StudyCard(question: "What does Pope Francis call every baptized person?", answer: "A missionary disciple.", citation: "Evangelii Gaudium 120"),
        StudyCard(question: "When is World Mission Sunday?", answer: "The second-to-last Sunday of October, each year.", citation: "Pontifical Mission Societies")
    ]

    static let sources: [StudySource] = [.catechism, .adGentes, .evangeliiNuntiandi, .redemptorisMissio, .evangeliiGaudium]

    /// World Mission Sunday: the second-to-last Sunday of October.
    static func worldMissionSunday(year: Int, calendar: Calendar = .liturgical) -> Date? {
        guard
            let november = calendar.date(from: DateComponents(year: year, month: 11, day: 1)),
            let lastDayOfOctober = calendar.date(byAdding: .day, value: -1, to: november),
            let lastSunday = calendar.previousOrSame(weekday: .sunday, onOrBefore: lastDayOfOctober)
        else { return nil }
        return calendar.date(byAdding: .day, value: -7, to: lastSunday)
    }

    /// The next World Mission Sunday on or after a date.
    static func nextWorldMissionSunday(after date: Date, calendar: Calendar = .liturgical) -> Date? {
        let year = calendar.component(.year, from: date)
        let today = calendar.startOfDay(for: date)
        if let thisYear = worldMissionSunday(year: year, calendar: calendar), thisYear >= today {
            return thisYear
        }
        return worldMissionSunday(year: year + 1, calendar: calendar)
    }
}

// MARK: - Organization directory

/// What an organization works on.
nonisolated enum OutreachFocus: String, CaseIterable, Identifiable, Sendable {
    case hunger
    case relief
    case refugees
    case health
    case education
    case persecutedChurch
    case life
    case elderly
    case homeVisits
    case evangelization
    case missionService
    case parishSupport

    var id: String { rawValue }

    var title: String {
        switch self {
        case .hunger: "Hunger"
        case .relief: "Disaster relief"
        case .refugees: "Refugees & migrants"
        case .health: "Health care"
        case .education: "Education"
        case .persecutedChurch: "Persecuted Church"
        case .life: "Life & pregnancy"
        case .elderly: "Elderly care"
        case .homeVisits: "Home visits"
        case .evangelization: "Evangelization"
        case .missionService: "Lay mission service"
        case .parishSupport: "Mission dioceses"
        }
    }

    var symbolName: String {
        switch self {
        case .hunger: "fork.knife"
        case .relief: "house.lodge"
        case .refugees: "figure.walk.motion"
        case .health: "cross.case"
        case .education: "graduationcap"
        case .persecutedChurch: "shield"
        case .life: "heart.circle"
        case .elderly: "figure.and.child.holdinghands"
        case .homeVisits: "door.left.hand.open"
        case .evangelization: "megaphone"
        case .missionService: "airplane.departure"
        case .parishSupport: "building.columns"
        }
    }
}

/// Where an organization works.
nonisolated enum OutreachRegion: String, CaseIterable, Identifiable, Sendable {
    case worldwide
    case africa
    case americas
    case asia
    case europe
    case middleEast
    case oceania
    case unitedStates

    var id: String { rawValue }

    var title: String {
        switch self {
        case .worldwide: "Worldwide"
        case .africa: "Africa"
        case .americas: "The Americas"
        case .asia: "Asia"
        case .europe: "Europe"
        case .middleEast: "Middle East"
        case .oceania: "Oceania"
        case .unitedStates: "United States"
        }
    }
}

/// How a reader can take part.
nonisolated enum Engagement: String, CaseIterable, Identifiable, Sendable {
    case give
    case volunteer
    case pray
    case serveAbroad

    var id: String { rawValue }

    var title: String {
        switch self {
        case .give: "Give"
        case .volunteer: "Volunteer"
        case .pray: "Pray"
        case .serveAbroad: "Serve long-term"
        }
    }

    var symbolName: String {
        switch self {
        case .give: "gift"
        case .volunteer: "hands.sparkles"
        case .pray: "hands.and.sparkles"
        case .serveAbroad: "globe.americas"
        }
    }
}

/// A real Catholic organization, described from its own public self-description.
nonisolated struct CatholicOrganization: Identifiable, Hashable, Sendable {
    enum Area: String, Sendable { case charity, mission }

    let id: String
    let name: String
    let area: Area
    let founded: String
    let basedIn: String
    let summary: String
    let focus: [OutreachFocus]
    let regions: [OutreachRegion]
    let engagement: [Engagement]
    let website: URL

    var host: String { website.host() ?? website.absoluteString }
}

/// A query against the organization directory.
nonisolated struct OrganizationQuery: Equatable, Sendable {
    var text: String = ""
    var focus: OutreachFocus?
    var region: OutreachRegion?
    var engagement: Engagement?

    var isEmpty: Bool {
        text.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
            && focus == nil && region == nil && engagement == nil
    }
}

nonisolated enum OrganizationDirectory {

    static let disclosure = """
        Listed so you can find them. Via has no partnership with these \
        organizations, receives nothing from them, and has not verified their \
        programs. Read each organization’s own site before giving or volunteering.
        """

    static func organizations(in area: CatholicOrganization.Area) -> [CatholicOrganization] {
        all.filter { $0.area == area }
    }

    /// Filters a set of organizations. Worldwide organizations match any region,
    /// because they work there too.
    static func search(
        _ query: OrganizationQuery,
        in organizations: [CatholicOrganization]
    ) -> [CatholicOrganization] {
        let needle = query.text.trimmingCharacters(in: .whitespacesAndNewlines)

        return organizations.filter { organization in
            if let focus = query.focus, !organization.focus.contains(focus) { return false }
            if let engagement = query.engagement, !organization.engagement.contains(engagement) { return false }
            if let region = query.region,
               !organization.regions.contains(region),
               !organization.regions.contains(.worldwide) {
                return false
            }
            guard !needle.isEmpty else { return true }

            let haystack = ([organization.name, organization.summary, organization.basedIn]
                + organization.focus.map(\.title)
                + organization.regions.map(\.title)).joined(separator: " ")
            return haystack.range(of: needle, options: [.caseInsensitive, .diacriticInsensitive]) != nil
        }
    }

    static let all: [CatholicOrganization] = charity + mission

    private static func url(_ string: String) -> URL {
        // Every literal below is a well-formed absolute URL; a malformed one is a
        // programming error that the directory tests catch.
        URL(string: string) ?? URL(filePath: "/")
    }

    private static let charity: [CatholicOrganization] = [
        CatholicOrganization(
            id: "org.crs", name: "Catholic Relief Services", area: .charity,
            founded: "1943", basedIn: "Baltimore, United States",
            summary: "The official international humanitarian agency of the Catholic community in the United States, working on emergency response, agriculture, health, water, and peacebuilding. Its Lenten program, CRS Rice Bowl, is used in many parishes.",
            focus: [.relief, .hunger, .health, .refugees, .education], regions: [.worldwide],
            engagement: [.give, .pray, .volunteer], website: url("https://www.crs.org")
        ),
        CatholicOrganization(
            id: "org.caritas", name: "Caritas Internationalis", area: .charity,
            founded: "1951", basedIn: "Vatican City",
            summary: "A confederation of more than 160 Catholic relief, development, and social service organizations working in nearly every country, coordinating responses to disasters and poverty.",
            focus: [.relief, .hunger, .refugees, .health], regions: [.worldwide],
            engagement: [.give, .pray], website: url("https://www.caritas.org")
        ),
        CatholicOrganization(
            id: "org.ccusa", name: "Catholic Charities USA", area: .charity,
            founded: "1910", basedIn: "Alexandria, Virginia, United States",
            summary: "The national office for a network of local Catholic Charities agencies providing food, housing, disaster recovery, immigration services, and family support across the United States.",
            focus: [.hunger, .relief, .refugees, .elderly], regions: [.unitedStates],
            engagement: [.give, .volunteer], website: url("https://www.catholiccharitiesusa.org")
        ),
        CatholicOrganization(
            id: "org.ssvp", name: "Society of St. Vincent de Paul", area: .charity,
            founded: "1833", basedIn: "Paris, France (international council)",
            summary: "A lay Catholic society founded by Blessed Frédéric Ozanam and companions, whose members serve the poor person to person — above all through home visits — in parish conferences around the world.",
            focus: [.homeVisits, .hunger, .elderly], regions: [.worldwide],
            engagement: [.volunteer, .give, .pray], website: url("https://www.ssvpglobal.org")
        ),
        CatholicOrganization(
            id: "org.svdpusa", name: "St. Vincent de Paul — United States", area: .charity,
            founded: "1845", basedIn: "St. Louis, United States",
            summary: "The national council of the Society in the United States, supporting parish conferences that offer home visits, food, rent and utility help, and thrift stores.",
            focus: [.homeVisits, .hunger], regions: [.unitedStates],
            engagement: [.volunteer, .give], website: url("https://www.svdpusa.org")
        ),
        CatholicOrganization(
            id: "org.acn", name: "Aid to the Church in Need", area: .charity,
            founded: "1947", basedIn: "Königstein, Germany",
            summary: "A pontifical foundation supporting Christians where they are persecuted, oppressed, or in pastoral need — funding the formation of priests and religious, chapels, Bibles, and emergency aid.",
            focus: [.persecutedChurch, .parishSupport], regions: [.worldwide, .middleEast, .africa, .asia],
            engagement: [.give, .pray], website: url("https://www.acninternational.org")
        ),
        CatholicOrganization(
            id: "org.cnewa", name: "Catholic Near East Welfare Association", area: .charity,
            founded: "1926", basedIn: "New York, United States",
            summary: "A papal agency supporting the Eastern Catholic Churches and the peoples of the Middle East, Northeast Africa, India, and Eastern Europe through pastoral and humanitarian work.",
            focus: [.persecutedChurch, .health, .education, .refugees], regions: [.middleEast, .africa, .asia, .europe],
            engagement: [.give, .pray], website: url("https://cnewa.org")
        ),
        CatholicOrganization(
            id: "org.jrs", name: "Jesuit Refugee Service", area: .charity,
            founded: "1980", basedIn: "Rome, Italy",
            summary: "Founded by Fr. Pedro Arrupe, SJ, to accompany, serve, and advocate for refugees and other forcibly displaced people, with a strong emphasis on education.",
            focus: [.refugees, .education], regions: [.worldwide],
            engagement: [.give, .volunteer, .pray], website: url("https://jrs.net")
        ),
        CatholicOrganization(
            id: "org.cmmb", name: "CMMB — Catholic Medical Mission Board", area: .charity,
            founded: "1912", basedIn: "New York, United States",
            summary: "A Catholic global health organization working on maternal and child health and community health programs, and placing medical volunteers.",
            focus: [.health], regions: [.africa, .americas],
            engagement: [.give, .serveAbroad], website: url("https://cmmb.org")
        ),
        CatholicOrganization(
            id: "org.malta", name: "Sovereign Order of Malta", area: .charity,
            founded: "c. 1048", basedIn: "Rome, Italy",
            summary: "One of the oldest institutions of Western civilization, a lay religious order devoted to the defense of the faith and assistance to the poor and the sick, with medical and humanitarian work in many countries.",
            focus: [.health, .relief, .elderly, .refugees], regions: [.worldwide],
            engagement: [.volunteer, .give], website: url("https://www.orderofmalta.int")
        ),
        CatholicOrganization(
            id: "org.santegidio", name: "Community of Sant’Egidio", area: .charity,
            founded: "1968", basedIn: "Rome, Italy",
            summary: "A lay Catholic community devoted to prayer, the poor, and peace, with friendship-based service to the elderly, homeless, migrants, and prisoners, and work for dialogue and conflict resolution.",
            focus: [.elderly, .refugees, .homeVisits], regions: [.worldwide],
            engagement: [.volunteer, .pray], website: url("https://www.santegidio.org")
        ),
        CatholicOrganization(
            id: "org.kofc", name: "Knights of Columbus", area: .charity,
            founded: "1882", basedIn: "New Haven, United States",
            summary: "A Catholic fraternal organization founded by Blessed Michael McGivney, organized in parish councils that run local charity, support families, and serve the Church.",
            focus: [.hunger, .life, .parishSupport], regions: [.americas, .europe, .asia],
            engagement: [.volunteer, .give, .pray], website: url("https://www.kofc.org")
        ),
        CatholicOrganization(
            id: "org.littlesisters", name: "Little Sisters of the Poor", area: .charity,
            founded: "1839", basedIn: "Saint-Pern, France",
            summary: "An international congregation of women religious founded by St. Jeanne Jugan, caring for the elderly poor in homes around the world.",
            focus: [.elderly], regions: [.worldwide],
            engagement: [.volunteer, .give, .pray], website: url("https://littlesistersofthepoor.org")
        ),
        CatholicOrganization(
            id: "org.sistersoflife", name: "Sisters of Life", area: .charity,
            founded: "1991", basedIn: "New York, United States",
            summary: "A religious community dedicated to the protection and enhancement of the sacredness of every human life, accompanying pregnant women in need and those suffering after abortion.",
            focus: [.life], regions: [.americas],
            engagement: [.pray, .give, .volunteer], website: url("https://sistersoflife.org")
        ),
        CatholicOrganization(
            id: "org.cafod", name: "CAFOD", area: .charity,
            founded: "1962", basedIn: "London, United Kingdom",
            summary: "The Catholic Agency for Overseas Development, the official aid agency of the Catholic Church in England and Wales, and a member of Caritas Internationalis.",
            focus: [.relief, .hunger, .health], regions: [.worldwide, .europe],
            engagement: [.give, .volunteer, .pray], website: url("https://cafod.org.uk")
        ),
        CatholicOrganization(
            id: "org.trocaire", name: "Trócaire", area: .charity,
            founded: "1973", basedIn: "Maynooth, Ireland",
            summary: "The official overseas development agency of the Catholic Church in Ireland, working on emergency response, livelihoods, and human rights.",
            focus: [.relief, .hunger], regions: [.africa, .americas, .middleEast, .asia, .europe],
            engagement: [.give, .pray], website: url("https://www.trocaire.org")
        ),
        CatholicOrganization(
            id: "org.caritasaustralia", name: "Caritas Australia", area: .charity,
            founded: "1964", basedIn: "Sydney, Australia",
            summary: "The international aid and development organization of the Catholic Church in Australia, with programs in the Pacific, Asia, and Africa.",
            focus: [.relief, .hunger, .education], regions: [.oceania, .asia, .africa],
            engagement: [.give, .pray], website: url("https://www.caritas.org.au")
        ),
        CatholicOrganization(
            id: "org.devp", name: "Development and Peace — Caritas Canada", area: .charity,
            founded: "1967", basedIn: "Montréal, Canada",
            summary: "The official international development organization of the Catholic Church in Canada, supporting partners working for justice in the Global South.",
            focus: [.relief, .hunger], regions: [.americas, .africa, .asia],
            engagement: [.give, .pray], website: url("https://www.devp.org")
        ),
        CatholicOrganization(
            id: "org.misereor", name: "Misereor", area: .charity,
            founded: "1958", basedIn: "Aachen, Germany",
            summary: "The German Catholic bishops’ organization for development cooperation, supporting projects against hunger, disease, and poverty.",
            focus: [.hunger, .health, .education], regions: [.africa, .asia, .americas],
            engagement: [.give, .pray], website: url("https://www.misereor.org")
        ),
        CatholicOrganization(
            id: "org.unbound", name: "Unbound", area: .charity,
            founded: "1981", basedIn: "Kansas City, United States",
            summary: "An international nonprofit founded by Catholic lay people, connecting sponsors with children, youth, and elders living in poverty.",
            focus: [.education, .elderly, .hunger], regions: [.africa, .americas, .asia],
            engagement: [.give, .pray], website: url("https://www.unbound.org")
        )
    ]

    private static let mission: [CatholicOrganization] = [
        CatholicOrganization(
            id: "org.missio", name: "Pontifical Mission Societies (USA)", area: .mission,
            founded: "1822", basedIn: "New York, United States",
            summary: "The Pope’s official instrument for supporting the young Churches of the missions, through the Society for the Propagation of the Faith, the Missionary Childhood Association, and the Society of St. Peter Apostle. It organizes World Mission Sunday.",
            focus: [.evangelization, .parishSupport], regions: [.worldwide],
            engagement: [.give, .pray], website: url("https://www.missio.org")
        ),
        CatholicOrganization(
            id: "org.maryknoll", name: "Maryknoll", area: .mission,
            founded: "1911", basedIn: "Ossining, New York, United States",
            summary: "The Catholic Foreign Mission Society of America, together with the Maryknoll Sisters and Maryknoll Lay Missioners, serving the poor and proclaiming the Gospel overseas.",
            focus: [.evangelization, .missionService, .health], regions: [.africa, .asia, .americas],
            engagement: [.serveAbroad, .give, .pray], website: url("https://www.maryknoll.org")
        ),
        CatholicOrganization(
            id: "org.mklm", name: "Maryknoll Lay Missioners", area: .mission,
            founded: "1975", basedIn: "Ossining, New York, United States",
            summary: "Sends Catholic lay people — single, married, and families — to serve overseas for multi-year terms among poor communities.",
            focus: [.missionService], regions: [.africa, .americas, .asia],
            engagement: [.serveAbroad, .give], website: url("https://mklm.org")
        ),
        CatholicOrganization(
            id: "org.salesian", name: "Salesian Missions", area: .mission,
            founded: "1947", basedIn: "New Rochelle, New York, United States",
            summary: "The U.S. development arm of the Salesians of Don Bosco, supporting schools, youth centers, and vocational training for young people in poverty around the world.",
            focus: [.education, .evangelization], regions: [.worldwide],
            engagement: [.give, .pray], website: url("https://www.salesianmissions.org")
        ),
        CatholicOrganization(
            id: "org.columban", name: "Missionary Society of St. Columban", area: .mission,
            founded: "1918", basedIn: "Founded in Ireland; now international",
            summary: "A society of missionary priests and lay missionaries serving in Asia, Latin America, and the Pacific, with work in interreligious dialogue and care for creation.",
            focus: [.evangelization, .missionService], regions: [.asia, .americas, .oceania],
            engagement: [.serveAbroad, .give, .pray], website: url("https://www.columban.org")
        ),
        CatholicOrganization(
            id: "org.comboni", name: "Comboni Missionaries", area: .mission,
            founded: "1867", basedIn: "Rome, Italy",
            summary: "Founded by St. Daniel Comboni with a special commitment to Africa, now serving among the poorest and most abandoned peoples on several continents.",
            focus: [.evangelization, .education, .health], regions: [.africa, .americas],
            engagement: [.serveAbroad, .pray, .give], website: url("https://www.comboni.org")
        ),
        CatholicOrganization(
            id: "org.fms", name: "Franciscan Mission Service", area: .mission,
            founded: "1990", basedIn: "Washington, D.C., United States",
            summary: "Prepares and sends lay Catholics to serve in long-term overseas mission in the Franciscan tradition, and runs a domestic service year.",
            focus: [.missionService], regions: [.americas, .unitedStates],
            engagement: [.serveAbroad, .volunteer], website: url("https://franciscanmissionservice.org")
        ),
        CatholicOrganization(
            id: "org.lmh", name: "Lay Mission-Helpers", area: .mission,
            founded: "1955", basedIn: "Los Angeles, United States",
            summary: "Trains and sends Catholic lay people — teachers, nurses, and other professionals — to serve the Church overseas for three-year terms.",
            focus: [.missionService, .education, .health], regions: [.africa, .asia],
            engagement: [.serveAbroad], website: url("https://www.laymissionhelpers.org")
        ),
        CatholicOrganization(
            id: "org.focus", name: "FOCUS", area: .mission,
            founded: "1998", basedIn: "Denver, United States",
            summary: "The Fellowship of Catholic University Students, whose missionaries share the faith with college students through Bible studies and mentoring, and lead mission trips.",
            focus: [.evangelization], regions: [.unitedStates, .europe],
            engagement: [.serveAbroad, .give, .pray], website: url("https://www.focus.org")
        ),
        CatholicOrganization(
            id: "org.net", name: "NET Ministries", area: .mission,
            founded: "1981", basedIn: "West St. Paul, Minnesota, United States",
            summary: "National Evangelization Teams of young adults who spend a year leading retreats for young people in parishes and schools.",
            focus: [.evangelization], regions: [.unitedStates],
            engagement: [.volunteer, .give], website: url("https://netusa.org")
        ),
        CatholicOrganization(
            id: "org.glenmary", name: "Glenmary Home Missioners", area: .mission,
            founded: "1939", basedIn: "Cincinnati, United States",
            summary: "A society of priests and brothers serving in rural areas of the United States where the Catholic Church is not yet well established.",
            focus: [.evangelization, .parishSupport], regions: [.unitedStates],
            engagement: [.give, .volunteer, .pray], website: url("https://www.glenmary.org")
        ),
        CatholicOrganization(
            id: "org.extension", name: "Catholic Extension", area: .mission,
            founded: "1905", basedIn: "Chicago, United States",
            summary: "Supports mission dioceses in the poorest and most remote parts of the United States, funding churches, ministry, and the formation of leaders.",
            focus: [.parishSupport, .evangelization], regions: [.unitedStates],
            engagement: [.give, .pray], website: url("https://www.catholicextension.org")
        ),
        CatholicOrganization(
            id: "org.jvc", name: "Jesuit Volunteer Corps", area: .mission,
            founded: "1956", basedIn: "Baltimore, United States",
            summary: "A year or more of full-time service with people in need, living in community with other volunteers, guided by Ignatian spirituality.",
            focus: [.missionService, .homeVisits], regions: [.unitedStates, .americas],
            engagement: [.serveAbroad, .volunteer], website: url("https://jesuitvolunteers.org")
        ),
        CatholicOrganization(
            id: "org.cvn", name: "Catholic Volunteer Network", area: .mission,
            founded: "1963", basedIn: "Takoma Park, Maryland, United States",
            summary: "A national membership organization and searchable directory of Catholic faith-based volunteer and lay mission programs, short and long term, in the U.S. and abroad.",
            focus: [.missionService], regions: [.unitedStates, .worldwide],
            engagement: [.serveAbroad, .volunteer], website: url("https://catholicvolunteernetwork.org")
        )
    ]
}
