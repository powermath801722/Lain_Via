//
//  SanctoralCalendar.swift
//  Lain_Via_Catholic_App_Design_2026
//
//  Celebrations of the General Roman Calendar: the fixed sanctoral cycle plus the
//  movable celebrations that hang off Easter.
//
//  This is a substantial but deliberately incomplete selection — the solemnities,
//  feasts, and the better-known memorials. It is not the full Martyrologium
//  Romanum, and it carries no diocesan or national propers. Every entry needs
//  review against an authoritative calendar before release (Charter, Principle 4).
//

import Foundation

/// A single celebration of the calendar.
nonisolated struct Celebration: Identifiable, Equatable, Sendable {
    /// Stable identifier. Never reuse or renumber — these are persisted.
    let id: String
    let title: String
    /// A shorter form for tight spaces. Falls back to `title`.
    let shortTitle: String?
    let rank: LiturgicalRank
    let color: LiturgicalColor
    /// One or two sentences on who this is and why the Church remembers them.
    let summary: String
    /// What this person or mystery is invoked for.
    let patronage: [String]
    /// The virtue the Church holds up in this witness.
    let virtue: String?

    var displayTitle: String { shortTitle ?? title }

    init(
        id: String,
        title: String,
        shortTitle: String? = nil,
        rank: LiturgicalRank,
        color: LiturgicalColor,
        summary: String,
        patronage: [String] = [],
        virtue: String? = nil
    ) {
        self.id = id
        self.title = title
        self.shortTitle = shortTitle
        self.rank = rank
        self.color = color
        self.summary = summary
        self.patronage = patronage
        self.virtue = virtue
    }
}

/// A celebration fixed to a calendar date.
nonisolated struct FixedCelebration: Identifiable, Equatable, Sendable {
    let month: Int
    let day: Int
    let celebration: Celebration

    var id: String { celebration.id }
}

/// The sanctoral cycle and the movable celebrations.
nonisolated enum SanctoralCalendar {

    /// Celebrations observed on a date, unsorted.
    static func celebrations(
        on day: Date,
        year: LiturgicalYear,
        previousYear: LiturgicalYear?,
        season: LiturgicalSeason,
        in calendar: Calendar
    ) -> [Celebration] {
        var result = movable(on: day, year: year, previousYear: previousYear, in: calendar)

        let month = calendar.component(.month, from: day)
        let dayOfMonth = calendar.component(.day, from: day)

        for fixed in fixedCelebrations
        where fixed.month == month && fixed.day == dayOfMonth {
            // During the Triduum and the Easter Octave, the sanctoral cycle yields
            // entirely: nothing is celebrated but the Paschal mystery.
            if season == .paschalTriduum { continue }
            if isWithinEasterOctave(day, year: year, in: calendar),
               fixed.celebration.rank < .solemnity { continue }
            // Weekdays of Holy Week and of Advent from 17 December admit no memorials.
            if isPrivilegedWeekday(day, year: year, previousYear: previousYear, in: calendar),
               fixed.celebration.rank < .solemnity { continue }
            result.append(fixed.celebration)
        }

        return result
    }

    /// Upcoming celebrations at or above a rank, for a "what's coming" list.
    static func upcoming(
        from start: Date,
        days: Int,
        minimumRank: LiturgicalRank = .memorial,
        options: LiturgicalCalendarOptions = .universal,
        calendar: Calendar = .liturgical
    ) -> [(day: LiturgicalDay, celebration: Celebration)] {
        let liturgicalCalendar = LiturgicalCalendar(options: options, calendar: calendar)
        return liturgicalCalendar
            .days(from: start, count: days)
            .flatMap { day in
                day.celebrations
                    .filter { $0.rank >= minimumRank }
                    .map { (day: day, celebration: $0) }
            }
    }

    // MARK: - Movable celebrations

    private static func movable(
        on day: Date,
        year: LiturgicalYear,
        previousYear: LiturgicalYear?,
        in calendar: Calendar
    ) -> [Celebration] {
        var result: [Celebration] = []

        func add(_ date: Date, _ celebration: Celebration) {
            if calendar.isDate(day, inSameDayAs: date) { result.append(celebration) }
        }

        add(year.ashWednesday, Celebration(
            id: "lent.ashWednesday",
            title: "Ash Wednesday",
            rank: .feastOfTheLord,
            color: .violet,
            summary: """
                Lent begins. Ashes are a sign of repentance: "Remember that you are \
                dust, and to dust you shall return."
                """,
            virtue: "Repentance"
        ))

        add(year.palmSunday, Celebration(
            id: "holyWeek.palmSunday",
            title: "Palm Sunday of the Passion of the Lord",
            shortTitle: "Palm Sunday",
            rank: .sunday,
            color: .red,
            summary: """
                The Lord enters Jerusalem to shouts of welcome, and within the week \
                the same city will call for his death.
                """
        ))

        add(year.holyThursday, Celebration(
            id: "triduum.holyThursday",
            title: "Thursday of the Lord's Supper",
            shortTitle: "Holy Thursday",
            rank: .solemnity,
            color: .white,
            summary: """
                The institution of the Eucharist and of the priesthood, and the \
                washing of feet.
                """,
            virtue: "Service"
        ))

        add(year.goodFriday, Celebration(
            id: "triduum.goodFriday",
            title: "Friday of the Passion of the Lord",
            shortTitle: "Good Friday",
            rank: .solemnity,
            color: .red,
            summary: """
                The Church keeps vigil at the Cross. No Mass is celebrated anywhere \
                in the world today.
                """
        ))

        add(year.holySaturday, Celebration(
            id: "triduum.holySaturday",
            title: "Holy Saturday",
            rank: .solemnity,
            color: .violet,
            summary: """
                The Lord rests in the tomb. The Church waits at the sepulchre in \
                silence until the Easter Vigil.
                """
        ))

        add(year.easter, Celebration(
            id: "easter.sunday",
            title: "Easter Sunday of the Resurrection of the Lord",
            shortTitle: "Easter Sunday",
            rank: .solemnity,
            color: .white,
            summary: "The Lord is risen. This is the feast on which every other feast depends.",
            virtue: "Hope"
        ))

        add(year.divineMercySunday, Celebration(
            id: "easter.divineMercy",
            title: "Second Sunday of Easter, or of Divine Mercy",
            shortTitle: "Divine Mercy Sunday",
            rank: .sunday,
            color: .white,
            summary: "The octave day of Easter, kept as a feast of the Lord's mercy.",
            virtue: "Mercy"
        ))

        add(year.ascension, Celebration(
            id: "easter.ascension",
            title: "The Ascension of the Lord",
            rank: .solemnity,
            color: .white,
            summary: "Christ ascends, and the Church is sent to the ends of the earth."
        ))

        add(year.pentecost, Celebration(
            id: "easter.pentecost",
            title: "Pentecost Sunday",
            rank: .solemnity,
            color: .red,
            summary: "The Holy Spirit descends on the apostles, and the Church goes out to preach.",
            virtue: "Courage"
        ))

        add(year.trinitySunday, Celebration(
            id: "ordinary.trinity",
            title: "The Most Holy Trinity",
            rank: .solemnity,
            color: .white,
            summary: "One God in three Persons — the central mystery of the Christian faith."
        ))

        add(year.corpusChristi, Celebration(
            id: "ordinary.corpusChristi",
            title: "The Most Holy Body and Blood of Christ",
            shortTitle: "Corpus Christi",
            rank: .solemnity,
            color: .white,
            summary: "The Church honors the Eucharist, and in many places carries it through the streets.",
            virtue: "Adoration"
        ))

        add(year.sacredHeart, Celebration(
            id: "ordinary.sacredHeart",
            title: "The Most Sacred Heart of Jesus",
            rank: .solemnity,
            color: .white,
            summary: "The love of Christ for humanity, under the sign of his pierced heart.",
            virtue: "Love"
        ))

        add(year.immaculateHeartOfMary, Celebration(
            id: "ordinary.immaculateHeart",
            title: "The Immaculate Heart of the Blessed Virgin Mary",
            shortTitle: "Immaculate Heart of Mary",
            rank: .memorial,
            color: .white,
            summary: "The heart of the Mother of God, who kept all these things and pondered them."
        ))

        add(year.christTheKing, Celebration(
            id: "ordinary.christTheKing",
            title: "Our Lord Jesus Christ, King of the Universe",
            shortTitle: "Christ the King",
            rank: .solemnity,
            color: .white,
            summary: "The last Sunday of the liturgical year, proclaiming Christ's reign over all things."
        ))

        add(year.baptismOfTheLord, Celebration(
            id: "christmas.baptismOfTheLord",
            title: "The Baptism of the Lord",
            rank: .feastOfTheLord,
            color: .white,
            summary: "Christ is baptized in the Jordan, and Christmas Time comes to a close."
        ))

        add(year.epiphany, Celebration(
            id: "christmas.epiphany",
            title: "The Epiphany of the Lord",
            rank: .solemnity,
            color: .white,
            summary: "The Magi find the child, and the Gentiles are shown the light.",
            virtue: "Seeking"
        ))

        // Holy Family: the Sunday within the Octave of Christmas.
        if let previousYear,
           let holyFamily = holyFamily(for: previousYear, in: calendar) {
            add(holyFamily, Celebration(
                id: "christmas.holyFamily",
                title: "The Holy Family of Jesus, Mary and Joseph",
                shortTitle: "The Holy Family",
                rank: .feastOfTheLord,
                color: .white,
                summary: "The household at Nazareth, held up to every Christian family.",
                virtue: "Fidelity"
            ))
        }

        return result
    }

    /// The Sunday between Christmas and 1 January; where none falls there, 30 December.
    private static func holyFamily(
        for year: LiturgicalYear,
        in calendar: Calendar
    ) -> Date? {
        guard
            let dayAfterChristmas = calendar.date(byAdding: .day, value: 1, to: year.christmas),
            let sunday = calendar.nextOrSame(weekday: .sunday, onOrAfter: dayAfterChristmas),
            let newYear = calendar.date(
                from: DateComponents(year: year.civilYear + 1, month: 1, day: 1)
            )
        else { return nil }

        if sunday < newYear { return sunday }
        return calendar.date(from: DateComponents(year: year.civilYear, month: 12, day: 30))
    }

    private static func isWithinEasterOctave(
        _ day: Date,
        year: LiturgicalYear,
        in calendar: Calendar
    ) -> Bool {
        guard let octaveEnd = calendar.date(byAdding: .day, value: 7, to: year.easter) else {
            return false
        }
        return day >= year.easter && day <= octaveEnd
    }

    /// Weekdays that admit no memorial: Holy Week, and Advent from 17 December.
    private static func isPrivilegedWeekday(
        _ day: Date,
        year: LiturgicalYear,
        previousYear: LiturgicalYear?,
        in calendar: Calendar
    ) -> Bool {
        if day >= year.palmSunday, day < year.easter { return true }

        if let previousYear {
            let month = calendar.component(.month, from: day)
            let dayOfMonth = calendar.component(.day, from: day)
            if month == 12, dayOfMonth >= 17, day < previousYear.christmas { return true }
        }
        return false
    }

    // MARK: - The fixed sanctoral cycle

    /// Fixed celebrations, in calendar order.
    static let fixedCelebrations: [FixedCelebration] = [
        // January
        FixedCelebration(month: 1, day: 1, celebration: Celebration(
            id: "sanctoral.maryMotherOfGod",
            title: "Mary, the Holy Mother of God",
            rank: .solemnity,
            color: .white,
            summary: "The octave day of Christmas, honoring Mary's motherhood of God.",
            patronage: ["The Church", "Mothers"],
            virtue: "Humility"
        )),
        FixedCelebration(month: 1, day: 2, celebration: Celebration(
            id: "sanctoral.basilGregory",
            title: "Saints Basil the Great and Gregory Nazianzen, Bishops and Doctors",
            shortTitle: "Ss. Basil and Gregory Nazianzen",
            rank: .memorial,
            color: .white,
            summary: "Fourth-century bishops and friends who defended the divinity of Christ.",
            patronage: ["Theologians", "Friendship"],
            virtue: "Study"
        )),
        FixedCelebration(month: 1, day: 17, celebration: Celebration(
            id: "sanctoral.anthonyAbbot",
            title: "Saint Anthony, Abbot",
            rank: .memorial,
            color: .white,
            summary: "He gave away his inheritance and went into the Egyptian desert; the father of monks.",
            patronage: ["Monks", "Those tempted"],
            virtue: "Detachment"
        )),
        FixedCelebration(month: 1, day: 21, celebration: Celebration(
            id: "sanctoral.agnes",
            title: "Saint Agnes, Virgin and Martyr",
            rank: .memorial,
            color: .red,
            summary: "A Roman girl of about twelve or thirteen, killed for refusing to renounce Christ.",
            patronage: ["Young women", "Chastity"],
            virtue: "Constancy"
        )),
        FixedCelebration(month: 1, day: 25, celebration: Celebration(
            id: "sanctoral.conversionOfPaul",
            title: "The Conversion of Saint Paul the Apostle",
            rank: .feast,
            color: .white,
            summary: "Struck down on the road to Damascus, the persecutor becomes the apostle to the nations.",
            virtue: "Conversion"
        )),
        FixedCelebration(month: 1, day: 28, celebration: Celebration(
            id: "sanctoral.thomasAquinas",
            title: "Saint Thomas Aquinas, Priest and Doctor",
            rank: .memorial,
            color: .white,
            summary: """
                The Dominican who wrote the Summa Theologiae, and who near the end \
                of his life called all of it straw compared to what he had seen.
                """,
            patronage: ["Students", "Schools", "Theologians"],
            virtue: "Study"
        )),
        FixedCelebration(month: 1, day: 31, celebration: Celebration(
            id: "sanctoral.johnBosco",
            title: "Saint John Bosco, Priest",
            rank: .memorial,
            color: .white,
            summary: "He gathered the abandoned boys of Turin and taught them a trade and a faith.",
            patronage: ["Young people", "Apprentices", "Educators"],
            virtue: "Cheerfulness"
        )),

        // February
        FixedCelebration(month: 2, day: 2, celebration: Celebration(
            id: "sanctoral.presentation",
            title: "The Presentation of the Lord",
            rank: .feastOfTheLord,
            color: .white,
            summary: "Forty days after Christmas, the child is presented in the Temple and Simeon sees the light.",
            virtue: "Patience"
        )),
        FixedCelebration(month: 2, day: 11, celebration: Celebration(
            id: "sanctoral.ourLadyOfLourdes",
            title: "Our Lady of Lourdes",
            rank: .optionalMemorial,
            color: .white,
            summary: "Kept also as the World Day of the Sick.",
            patronage: ["The sick"],
            virtue: "Compassion"
        )),
        FixedCelebration(month: 2, day: 22, celebration: Celebration(
            id: "sanctoral.chairOfPeter",
            title: "The Chair of Saint Peter the Apostle",
            rank: .feast,
            color: .white,
            summary: "The teaching office entrusted to Peter and his successors."
        )),

        // March
        FixedCelebration(month: 3, day: 19, celebration: Celebration(
            id: "sanctoral.joseph",
            title: "Saint Joseph, Spouse of the Blessed Virgin Mary",
            shortTitle: "Saint Joseph",
            rank: .solemnity,
            color: .white,
            summary: """
                A carpenter who is recorded as saying nothing at all, and who did \
                everything he was asked.
                """,
            patronage: ["The universal Church", "Workers", "Fathers", "A happy death"],
            virtue: "Quiet obedience"
        )),
        FixedCelebration(month: 3, day: 25, celebration: Celebration(
            id: "sanctoral.annunciation",
            title: "The Annunciation of the Lord",
            rank: .solemnity,
            color: .white,
            summary: "Nine months before Christmas: the angel asks, and Mary says yes.",
            virtue: "Consent"
        )),

        // April
        FixedCelebration(month: 4, day: 25, celebration: Celebration(
            id: "sanctoral.mark",
            title: "Saint Mark, Evangelist",
            rank: .feast,
            color: .red,
            summary: "The shortest and most urgent of the four Gospels is his."
        )),
        FixedCelebration(month: 4, day: 29, celebration: Celebration(
            id: "sanctoral.catherineOfSiena",
            title: "Saint Catherine of Siena, Virgin and Doctor",
            rank: .memorial,
            color: .white,
            summary: """
                A laywoman who nursed plague victims, wrote to popes, and told them \
                plainly to go home to Rome.
                """,
            patronage: ["Italy", "Europe", "Nurses"],
            virtue: "Candor"
        )),

        // May
        FixedCelebration(month: 5, day: 1, celebration: Celebration(
            id: "sanctoral.josephTheWorker",
            title: "Saint Joseph the Worker",
            rank: .optionalMemorial,
            color: .white,
            summary: "Ordinary labor, offered to God.",
            patronage: ["Workers"],
            virtue: "Diligence"
        )),
        FixedCelebration(month: 5, day: 13, celebration: Celebration(
            id: "sanctoral.ourLadyOfFatima",
            title: "Our Lady of Fatima",
            rank: .optionalMemorial,
            color: .white,
            summary: "The 1917 apparitions in Portugal, with their call to prayer and penance."
        )),
        FixedCelebration(month: 5, day: 31, celebration: Celebration(
            id: "sanctoral.visitation",
            title: "The Visitation of the Blessed Virgin Mary",
            rank: .feast,
            color: .white,
            summary: "Mary goes in haste to Elizabeth, and the child leaps in the womb.",
            virtue: "Haste in charity"
        )),

        // June
        FixedCelebration(month: 6, day: 13, celebration: Celebration(
            id: "sanctoral.anthonyOfPadua",
            title: "Saint Anthony of Padua, Priest and Doctor",
            rank: .memorial,
            color: .white,
            summary: "A Franciscan preacher of such clarity that crowds came out to the fields to hear him.",
            patronage: ["Lost things", "The poor"],
            virtue: "Preaching"
        )),
        FixedCelebration(month: 6, day: 24, celebration: Celebration(
            id: "sanctoral.birthOfJohnBaptist",
            title: "The Nativity of Saint John the Baptist",
            rank: .solemnity,
            color: .white,
            summary: "The forerunner, who said he must decrease.",
            virtue: "Self-effacement"
        )),
        FixedCelebration(month: 6, day: 29, celebration: Celebration(
            id: "sanctoral.peterAndPaul",
            title: "Saints Peter and Paul, Apostles",
            rank: .solemnity,
            color: .red,
            summary: "The fisherman and the tentmaker, both martyred at Rome.",
            patronage: ["Rome", "The papacy"]
        )),

        // July
        FixedCelebration(month: 7, day: 3, celebration: Celebration(
            id: "sanctoral.thomas",
            title: "Saint Thomas, Apostle",
            rank: .feast,
            color: .red,
            summary: "He would not believe until he touched the wounds, and then said: My Lord and my God.",
            patronage: ["India", "Those who doubt"],
            virtue: "Honest doubt"
        )),
        FixedCelebration(month: 7, day: 11, celebration: Celebration(
            id: "sanctoral.benedict",
            title: "Saint Benedict, Abbot",
            rank: .memorial,
            color: .white,
            summary: """
                His Rule — moderate, humane, and precise — shaped European monastic \
                life for fifteen centuries.
                """,
            patronage: ["Europe", "Monks", "Students"],
            virtue: "Order"
        )),
        FixedCelebration(month: 7, day: 22, celebration: Celebration(
            id: "sanctoral.maryMagdalene",
            title: "Saint Mary Magdalene",
            rank: .feast,
            color: .white,
            summary: "The first witness of the Resurrection, sent to tell the apostles — apostle to the apostles.",
            patronage: ["Penitents", "Preachers"],
            virtue: "Loyalty"
        )),
        FixedCelebration(month: 7, day: 25, celebration: Celebration(
            id: "sanctoral.james",
            title: "Saint James, Apostle",
            rank: .feast,
            color: .red,
            summary: "The first apostle to be martyred; his shrine at Compostela has drawn pilgrims for a thousand years.",
            patronage: ["Spain", "Pilgrims"]
        )),
        FixedCelebration(month: 7, day: 31, celebration: Celebration(
            id: "sanctoral.ignatiusLoyola",
            title: "Saint Ignatius of Loyola, Priest",
            rank: .memorial,
            color: .white,
            summary: """
                A soldier whose leg was shattered by a cannonball; while recovering \
                he read the lives of the saints and founded the Society of Jesus.
                """,
            patronage: ["Retreats", "Soldiers"],
            virtue: "Discernment"
        )),

        // August
        FixedCelebration(month: 8, day: 6, celebration: Celebration(
            id: "sanctoral.transfiguration",
            title: "The Transfiguration of the Lord",
            rank: .feastOfTheLord,
            color: .white,
            summary: "On the mountain his face shone like the sun, and the disciples were given a glimpse."
        )),
        FixedCelebration(month: 8, day: 8, celebration: Celebration(
            id: "sanctoral.dominic",
            title: "Saint Dominic, Priest",
            rank: .memorial,
            color: .white,
            summary: "Founder of the Order of Preachers, who sold his books to feed the hungry.",
            patronage: ["Astronomers", "Preachers"],
            virtue: "Preaching"
        )),
        FixedCelebration(month: 8, day: 14, celebration: Celebration(
            id: "sanctoral.maximilianKolbe",
            title: "Saint Maximilian Kolbe, Priest and Martyr",
            rank: .memorial,
            color: .red,
            summary: """
                At Auschwitz he took the place of a condemned man who had cried out \
                for his wife and children.
                """,
            patronage: ["Prisoners", "Families"],
            virtue: "Substitution"
        )),
        FixedCelebration(month: 8, day: 15, celebration: Celebration(
            id: "sanctoral.assumption",
            title: "The Assumption of the Blessed Virgin Mary",
            rank: .solemnity,
            color: .white,
            summary: "Mary, body and soul, taken up into heaven — the pledge of what is promised to all.",
            virtue: "Hope"
        )),
        FixedCelebration(month: 8, day: 28, celebration: Celebration(
            id: "sanctoral.augustine",
            title: "Saint Augustine, Bishop and Doctor",
            rank: .memorial,
            color: .white,
            summary: """
                He resisted for years and wrote the account himself: our heart is \
                restless until it rests in you.
                """,
            patronage: ["Theologians", "Converts"],
            virtue: "Restless searching"
        )),

        // September
        FixedCelebration(month: 9, day: 8, celebration: Celebration(
            id: "sanctoral.nativityOfMary",
            title: "The Nativity of the Blessed Virgin Mary",
            rank: .feast,
            color: .white,
            summary: "The birth of the Mother of God, nine months after the Immaculate Conception."
        )),
        FixedCelebration(month: 9, day: 14, celebration: Celebration(
            id: "sanctoral.exaltationOfTheCross",
            title: "The Exaltation of the Holy Cross",
            rank: .feastOfTheLord,
            color: .red,
            summary: "The instrument of execution becomes the sign of victory."
        )),
        FixedCelebration(month: 9, day: 21, celebration: Celebration(
            id: "sanctoral.matthew",
            title: "Saint Matthew, Apostle and Evangelist",
            rank: .feast,
            color: .red,
            summary: "A tax collector at his table; Jesus said follow me, and he got up and went.",
            patronage: ["Accountants", "Bankers"],
            virtue: "Prompt response"
        )),
        FixedCelebration(month: 9, day: 27, celebration: Celebration(
            id: "sanctoral.vincentDePaul",
            title: "Saint Vincent de Paul, Priest",
            rank: .memorial,
            color: .white,
            summary: "He organized charity in France so thoroughly that his name is still on it.",
            patronage: ["Charities", "Volunteers"],
            virtue: "Practical charity"
        )),
        FixedCelebration(month: 9, day: 29, celebration: Celebration(
            id: "sanctoral.archangels",
            title: "Saints Michael, Gabriel and Raphael, Archangels",
            shortTitle: "The Holy Archangels",
            rank: .feast,
            color: .white,
            summary: "The messenger, the healer, and the one who stands in battle."
        )),

        // October
        FixedCelebration(month: 10, day: 1, celebration: Celebration(
            id: "sanctoral.thereseOfLisieux",
            title: "Saint Thérèse of the Child Jesus, Virgin and Doctor",
            shortTitle: "Saint Thérèse of Lisieux",
            rank: .memorial,
            color: .white,
            summary: """
                A Carmelite who died at twenty-four, having done nothing the world \
                would notice, and who taught the little way: small things done with \
                great love.
                """,
            patronage: ["Missions", "Florists", "The sick"],
            virtue: "The little way"
        )),
        FixedCelebration(month: 10, day: 2, celebration: Celebration(
            id: "sanctoral.guardianAngels",
            title: "The Holy Guardian Angels",
            rank: .memorial,
            color: .white,
            summary: "God's care, assigned and particular."
        )),
        FixedCelebration(month: 10, day: 4, celebration: Celebration(
            id: "sanctoral.francisOfAssisi",
            title: "Saint Francis of Assisi",
            rank: .memorial,
            color: .white,
            summary: """
                He stripped in the public square to give his father back everything, \
                and spent the rest of his life poor on purpose.
                """,
            patronage: ["Italy", "Ecology", "Animals", "Merchants"],
            virtue: "Poverty"
        )),
        FixedCelebration(month: 10, day: 7, celebration: Celebration(
            id: "sanctoral.ourLadyOfTheRosary",
            title: "Our Lady of the Rosary",
            rank: .memorial,
            color: .white,
            summary: "The Church's most widespread devotion, kept on this day since the sixteenth century.",
            virtue: "Perseverance in prayer"
        )),
        FixedCelebration(month: 10, day: 15, celebration: Celebration(
            id: "sanctoral.teresaOfAvila",
            title: "Saint Teresa of Jesus, Virgin and Doctor",
            shortTitle: "Saint Teresa of Ávila",
            rank: .memorial,
            color: .white,
            summary: """
                She reformed the Carmelites against considerable opposition and wrote \
                about prayer with unusual practicality and humor.
                """,
            patronage: ["Spain", "Those who pray"],
            virtue: "Determination"
        )),
        FixedCelebration(month: 10, day: 18, celebration: Celebration(
            id: "sanctoral.luke",
            title: "Saint Luke, Evangelist",
            rank: .feast,
            color: .red,
            summary: "A physician, and the one who preserved the Magnificat and the Good Samaritan.",
            patronage: ["Physicians", "Artists"]
        )),

        // November
        FixedCelebration(month: 11, day: 1, celebration: Celebration(
            id: "sanctoral.allSaints",
            title: "All Saints",
            rank: .solemnity,
            color: .white,
            summary: """
                The whole company of the holy, most of them unknown to anyone but God.
                """,
            virtue: "Communion"
        )),
        FixedCelebration(month: 11, day: 2, celebration: Celebration(
            id: "sanctoral.allSouls",
            title: "The Commemoration of All the Faithful Departed",
            shortTitle: "All Souls",
            rank: .feastOfTheLord,
            color: .violet,
            summary: "The Church prays for her dead.",
            virtue: "Remembrance"
        )),
        FixedCelebration(month: 11, day: 9, celebration: Celebration(
            id: "sanctoral.lateran",
            title: "The Dedication of the Lateran Basilica",
            rank: .feast,
            color: .white,
            summary: "The cathedral of Rome, and so the mother church of the whole world."
        )),
        FixedCelebration(month: 11, day: 22, celebration: Celebration(
            id: "sanctoral.cecilia",
            title: "Saint Cecilia, Virgin and Martyr",
            rank: .memorial,
            color: .red,
            summary: "A Roman martyr, remembered ever since as the patron of music.",
            patronage: ["Musicians", "Church music"],
            virtue: "Song"
        )),
        FixedCelebration(month: 11, day: 30, celebration: Celebration(
            id: "sanctoral.andrew",
            title: "Saint Andrew, Apostle",
            rank: .feast,
            color: .red,
            summary: "Peter's brother, and the one who brought him to Jesus.",
            patronage: ["Scotland", "Greece", "Fishermen"]
        )),

        // December
        FixedCelebration(month: 12, day: 6, celebration: Celebration(
            id: "sanctoral.nicholas",
            title: "Saint Nicholas, Bishop",
            rank: .optionalMemorial,
            color: .white,
            summary: "A bishop of Myra whose secret almsgiving became, eventually, Father Christmas.",
            patronage: ["Children", "Sailors"],
            virtue: "Hidden generosity"
        )),
        FixedCelebration(month: 12, day: 8, celebration: Celebration(
            id: "sanctoral.immaculateConception",
            title: "The Immaculate Conception of the Blessed Virgin Mary",
            shortTitle: "The Immaculate Conception",
            rank: .solemnity,
            color: .white,
            summary: "Mary preserved from original sin from the first instant of her conception.",
            patronage: ["The United States"],
            virtue: "Purity"
        )),
        FixedCelebration(month: 12, day: 12, celebration: Celebration(
            id: "sanctoral.guadalupe",
            title: "Our Lady of Guadalupe",
            rank: .feast,
            color: .white,
            summary: """
                She appeared to Juan Diego, an indigenous man, and spoke to him in \
                his own language. Patroness of the Americas.
                """,
            patronage: ["The Americas", "The unborn"],
            virtue: "Tenderness"
        )),
        FixedCelebration(month: 12, day: 14, celebration: Celebration(
            id: "sanctoral.johnOfTheCross",
            title: "Saint John of the Cross, Priest and Doctor",
            rank: .memorial,
            color: .white,
            summary: """
                Imprisoned by his own brethren, he wrote some of the finest poetry \
                in Spanish about the dark night of the soul.
                """,
            patronage: ["Mystics", "Poets"],
            virtue: "Endurance in darkness"
        )),
        FixedCelebration(month: 12, day: 25, celebration: Celebration(
            id: "sanctoral.nativity",
            title: "The Nativity of the Lord",
            shortTitle: "Christmas",
            rank: .solemnity,
            color: .white,
            summary: "The Word became flesh and dwelt among us.",
            virtue: "Wonder"
        )),
        FixedCelebration(month: 12, day: 26, celebration: Celebration(
            id: "sanctoral.stephen",
            title: "Saint Stephen, the First Martyr",
            rank: .feast,
            color: .red,
            summary: "Stoned while praying for those who stoned him. The day after Christmas, deliberately.",
            virtue: "Forgiveness"
        )),
        FixedCelebration(month: 12, day: 27, celebration: Celebration(
            id: "sanctoral.johnApostle",
            title: "Saint John, Apostle and Evangelist",
            rank: .feast,
            color: .white,
            summary: "The disciple whom Jesus loved, who stayed at the Cross.",
            virtue: "Abiding"
        )),
        FixedCelebration(month: 12, day: 28, celebration: Celebration(
            id: "sanctoral.holyInnocents",
            title: "The Holy Innocents, Martyrs",
            rank: .feast,
            color: .red,
            summary: "The children of Bethlehem, killed in place of the child who escaped."
        ))
    ]

    /// Every celebration in the calendar, fixed and movable, for search.
    static func allCelebrationTitles() -> [String] {
        fixedCelebrations.map(\.celebration.title).sorted()
    }
}
