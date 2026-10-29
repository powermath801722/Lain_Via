//
//  LiturgicalOccasion.swift
//  Lain_Via_Catholic_App_Design_2026
//
//  Decides which color themes the whole app on a given day.
//
//  The liturgical year is first of all a sequence of seasons: Advent, Christmas
//  Time, Ordinary Time, Lent, the Sacred Paschal Triduum, and Easter Time.
//  Christmas and Easter are seasons, not single holidays — Christmas runs from
//  the Nativity to the Baptism of the Lord, and Easter is fifty days, from
//  Easter Sunday to Pentecost — so the app wears white for the whole of each.
//
//  Through the seasons, the app wears the season's color, and a memorial does
//  not repaint everything for a day. Principal days are the exception: on the
//  days of the Triduum, on Palm Sunday, Pentecost, All Souls, the two rose
//  Sundays, and every solemnity and Feast of the Lord, the whole app takes that
//  day's own color.
//

import Foundation

/// A named point in the liturgical year that themes the app: a season, a day of
/// the Triduum, or a principal day within a season.
nonisolated enum LiturgicalOccasion: String, CaseIterable, Identifiable, Hashable, Sendable {
    // Seasons
    case advent
    case christmasSeason
    case ordinaryTime
    case lent
    case easterSeason

    // The Sacred Paschal Triduum
    case holyThursday
    case goodFriday
    case holySaturday

    // Principal days within a season
    case gaudeteSunday
    case christmasDay
    case ashWednesday
    case laetareSunday
    case palmSunday
    case easterSunday
    case pentecost
    case allSouls
    /// Any other solemnity or Feast of the Lord: Epiphany, Ascension, the
    /// Assumption, Christ the King, Saints Peter and Paul, and so on.
    case solemnity

    /// How the occasions are grouped when they are listed.
    enum Group: String, CaseIterable, Identifiable, Sendable {
        case season
        case paschalTriduum
        case principalDay

        var id: String { rawValue }

        var title: String {
            switch self {
            case .season: "Seasons"
            case .paschalTriduum: "The Sacred Paschal Triduum"
            case .principalDay: "Principal days within the seasons"
            }
        }

        var occasions: [LiturgicalOccasion] {
            LiturgicalOccasion.allCases.filter { $0.group == self }
        }
    }

    var id: String { rawValue }

    var group: Group {
        switch self {
        case .advent, .christmasSeason, .ordinaryTime, .lent, .easterSeason: .season
        case .holyThursday, .goodFriday, .holySaturday: .paschalTriduum
        default: .principalDay
        }
    }

    var title: String {
        switch self {
        case .advent: "Advent"
        case .christmasSeason: "Christmas Time"
        case .ordinaryTime: "Ordinary Time"
        case .lent: "Lent"
        case .easterSeason: "Easter Time"
        case .holyThursday: "Holy Thursday"
        case .goodFriday: "Good Friday"
        case .holySaturday: "Holy Saturday"
        case .gaudeteSunday: "Gaudete Sunday"
        case .christmasDay: "The Nativity of the Lord"
        case .ashWednesday: "Ash Wednesday"
        case .laetareSunday: "Laetare Sunday"
        case .palmSunday: "Palm Sunday"
        case .easterSunday: "Easter Sunday"
        case .pentecost: "Pentecost"
        case .allSouls: "All Souls"
        case .solemnity: "A solemnity"
        }
    }

    /// Where the occasion falls in the year, in a line.
    var span: String {
        switch self {
        case .advent: "Four Sundays of watchful waiting before Christmas"
        case .christmasSeason: "The season from the Nativity to the Baptism of the Lord"
        case .ordinaryTime: "The weeks after the Baptism of the Lord, and after Pentecost"
        case .lent: "Forty days, from Ash Wednesday to the Mass of the Lord’s Supper"
        case .easterSeason: "The fifty days, from Easter Sunday to Pentecost"
        case .holyThursday: "The Mass of the Lord’s Supper opens the Triduum"
        case .goodFriday: "The Passion of the Lord"
        case .holySaturday: "The Lord rests in the tomb until the Easter Vigil"
        case .gaudeteSunday: "The Third Sunday of Advent"
        case .christmasDay: "December 25, opening Christmas Time"
        case .ashWednesday: "The first day of Lent"
        case .laetareSunday: "The Fourth Sunday of Lent"
        case .palmSunday: "Opens Holy Week"
        case .easterSunday: "The first day of Easter Time"
        case .pentecost: "Closes Easter Time"
        case .allSouls: "November 2"
        case .solemnity: "Epiphany, Ascension, the Assumption, Christ the King…"
        }
    }

    /// The color the app is themed in for this occasion, as the calendar assigns
    /// it. A generic solemnity is shown in white, its most common color; on a
    /// real day the solemnity's own color is used (red for Peter and Paul).
    var color: LiturgicalColor {
        switch self {
        case .advent, .ashWednesday, .lent, .holySaturday, .allSouls: .violet
        case .gaudeteSunday, .laetareSunday: .rose
        case .christmasDay, .christmasSeason, .holyThursday, .easterSunday, .easterSeason, .solemnity: .white
        case .ordinaryTime: .green
        case .palmSunday, .goodFriday, .pentecost: .red
        }
    }

    /// Whether this occasion's own color overrides its season's theme. Seasons
    /// set the theme; Triduum days and principal days take their own.
    var isPrincipalDay: Bool { group != .season }

    /// Celebration identifiers from the calendar, mapped to their occasion.
    /// These identifiers are stable by contract (see `Celebration.id`).
    private static let byCelebrationID: [String: LiturgicalOccasion] = [
        "lent.ashWednesday": .ashWednesday,
        "holyWeek.palmSunday": .palmSunday,
        "triduum.holyThursday": .holyThursday,
        "triduum.goodFriday": .goodFriday,
        "triduum.holySaturday": .holySaturday,
        "easter.sunday": .easterSunday,
        "easter.pentecost": .pentecost,
        "sanctoral.allSouls": .allSouls,
        "sanctoral.nativity": .christmasDay
    ]

    /// The occasion a calendar day belongs to.
    static func occasion(for day: LiturgicalDay) -> LiturgicalOccasion {
        if let id = day.primaryCelebration?.id, let named = byCelebrationID[id] {
            return named
        }
        if day.color == .rose {
            return day.season == .lent ? .laetareSunday : .gaudeteSunday
        }
        if day.rank >= .feastOfTheLord {
            return .solemnity
        }
        return switch day.season {
        case .advent: .advent
        case .christmas: .christmasSeason
        case .ordinaryTime: .ordinaryTime
        case .lent: .lent
        // Every Triduum day is named above; this only guards the type.
        case .paschalTriduum: .holyThursday
        case .easter: .easterSeason
        }
    }
}

extension LiturgicalDay {
    /// The occasion this day belongs to.
    nonisolated var occasion: LiturgicalOccasion { .occasion(for: self) }

    /// The color that themes the whole app today: the day's own color on a
    /// Triduum or principal day, otherwise the season's.
    nonisolated var themeColor: LiturgicalColor {
        occasion.isPrincipalDay ? color : season.defaultColor
    }
}
