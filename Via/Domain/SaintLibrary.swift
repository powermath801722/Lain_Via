//
//  SaintLibrary.swift
//  Lain_Via_Catholic_App_Design_2026
//
//  The Cloud of Witnesses: a narrative library of the saints in the calendar.
//
//  Not a collection to complete. Each saint is a story that ends in something
//  to do today and a question to bring to prayer — witness → virtue → practice
//  → reflection. Nothing is unlocked, counted, or collected.
//
//  Every profile is a study note (see `StudyNotes`) awaiting review. Prayers are
//  labelled honestly: a saint's own words, a prayer traditionally attributed to
//  them, a prayer from the Church's tradition, or a short prayer of intercession
//  written for Via. Quotations carry their source.
//

import Foundation

/// How the library groups its witnesses.
nonisolated enum SaintGroup: String, CaseIterable, Identifiable, Sendable {
    case holyFamily
    case apostles
    case martyrs
    case doctors
    case founders
    case angels

    var id: String { rawValue }

    var title: String {
        switch self {
        case .holyFamily: "Mary and Joseph"
        case .apostles: "Apostles and Gospel witnesses"
        case .martyrs: "Martyrs"
        case .doctors: "Doctors of the Church"
        case .founders: "Founders, monks, and pastors"
        case .angels: "The holy angels"
        }
    }

    var subtitle: String {
        switch self {
        case .holyFamily: "The first to receive Christ"
        case .apostles: "Those who walked with him and told of it"
        case .martyrs: "Witness unto blood"
        case .doctors: "Teachers whose writing the Church holds up"
        case .founders: "Those who shaped a way of life for others"
        case .angels: "Messengers and guardians"
        }
    }

    var symbolName: String {
        switch self {
        case .holyFamily: "house"
        case .apostles: "figure.walk"
        case .martyrs: "flame"
        case .doctors: "book.closed"
        case .founders: "building.columns"
        case .angels: "wind"
        }
    }
}

/// A work a saint left behind: a book, a rule, a foundation, a deed.
nonisolated struct SaintWork: Hashable, Sendable {
    let title: String
    let note: String
}

/// Words a saint said or wrote, with where they come from.
nonisolated struct SaintQuote: Hashable, Sendable {
    let text: String
    let source: String
}

/// A prayer offered on a saint's page, labelled with its provenance.
nonisolated struct SaintPrayer: Hashable, Sendable {
    enum Provenance: String, Sendable {
        /// Written or spoken by the saint.
        case ownWords
        /// Long attributed to the saint; authorship is not certain.
        case attributed
        /// A prayer of the Church's tradition associated with this saint.
        case tradition
        /// A short prayer of intercession written for Via.
        case writtenForVia

        var label: String {
            switch self {
            case .ownWords: "In the saint’s own words"
            case .attributed: "Traditionally attributed"
            case .tradition: "From the Church’s tradition"
            case .writtenForVia: "A prayer of intercession, written for Via"
            }
        }
    }

    let title: String
    let text: String
    let provenance: Provenance
    /// A prayer in `PrayerLibrary` to open in full instead, where there is one.
    var libraryPrayerID: String?
}

/// One witness, fully told.
nonisolated struct SaintProfile: Identifiable, Hashable, Sendable {
    /// Stable identifier. Never reuse or rename.
    let id: String
    let name: String
    /// The one phrase that opens the story, e.g. "The Little Way".
    let epithet: String
    let lifespan: String
    let place: String
    let group: SaintGroup
    /// Every calendar celebration that remembers this person.
    let celebrationIDs: [String]
    let story: [String]
    /// The ordinary habits of their life with God.
    let habits: [String]
    /// Identifiers in `VirtueCatalog`.
    let virtueIDs: [String]
    let keyWorks: [SaintWork]
    let quote: SaintQuote?
    let prayer: SaintPrayer
    let practice: SuggestedPractice
    let reflection: String
    let patronage: [String]
    let symbolName: String

    /// Roughly how long the story takes to read, at an unhurried pace.
    var readingMinutes: Int {
        let words = story.joined(separator: " ").split(whereSeparator: \.isWhitespace).count
        return max(1, Int((Double(words) / 180).rounded(.up)))
    }

    var virtues: [Virtue] { virtueIDs.compactMap(VirtueCatalog.virtue(id:)) }

    /// The first fixed date in the calendar that remembers this saint.
    var feast: FixedCelebration? {
        SanctoralCalendar.fixedCelebrations.first { celebrationIDs.contains($0.celebration.id) }
    }

    var feastLabel: String? {
        guard let feast,
              let date = Calendar.current.date(from: DateComponents(year: 2001, month: feast.month, day: feast.day))
        else { return nil }
        return date.formatted(.dateTime.month(.wide).day())
    }
}

nonisolated enum SaintLibrary {

    static func profile(id: String) -> SaintProfile? {
        all.first { $0.id == id }
    }

    /// The witnesses remembered by a celebration, if any.
    static func profiles(forCelebrationID celebrationID: String) -> [SaintProfile] {
        all.filter { $0.celebrationIDs.contains(celebrationID) }
    }

    static func profiles(in group: SaintGroup) -> [SaintProfile] {
        all.filter { $0.group == group }
    }

    /// Searches names, epithets, places, patronage, and virtues.
    static func search(_ query: String) -> [SaintProfile] {
        let needle = query.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !needle.isEmpty else { return all }
        return all.filter { saint in
            let haystack = ([saint.name, saint.epithet, saint.place] + saint.patronage + saint.virtues.map(\.name))
                .joined(separator: " ")
            return haystack.range(of: needle, options: [.caseInsensitive, .diacriticInsensitive]) != nil
        }
    }

    /// A witness for a day: the saint of the day if the calendar has one,
    /// otherwise a deterministic choice so the library still offers someone.
    static func witness(for day: LiturgicalDay?, date: Date, calendar: Calendar = .current) -> SaintProfile? {
        if let day {
            for celebration in day.celebrations + day.optionalMemorials {
                if let saint = profiles(forCelebrationID: celebration.id).first { return saint }
            }
        }
        guard !all.isEmpty else { return nil }
        return all[abs(PracticeDay.key(for: date, in: calendar)) % all.count]
    }

    /// The saints remembered in the coming days, soonest first.
    static func upcoming(from date: Date, days: Int, calendar: Calendar = .current) -> [(date: Date, saint: SaintProfile)] {
        let start = calendar.startOfDay(for: date)
        var result: [(Date, SaintProfile)] = []
        for offset in 0..<days {
            guard let day = calendar.date(byAdding: .day, value: offset, to: start) else { continue }
            let month = calendar.component(.month, from: day)
            let dayOfMonth = calendar.component(.day, from: day)
            for fixed in SanctoralCalendar.fixedCelebrations where fixed.month == month && fixed.day == dayOfMonth {
                for saint in profiles(forCelebrationID: fixed.celebration.id)
                where !result.contains(where: { $0.1.id == saint.id }) {
                    result.append((day, saint))
                }
            }
        }
        return result.map { (date: $0.0, saint: $0.1) }
    }

    static let introduction = """
        The saints are not a collection to complete. They are friends who went \
        ahead of us, each showing one face of Christ. Read one life, take one \
        practice into today, and bring one question to prayer.
        """

    static let citation = "Hebrews 12:1 · CCC 828, 956–957, 2683"

    static let sources: [StudySource] = [.catechism, .bible]

    // MARK: - The library

    static let all: [SaintProfile] = holyFamily + apostles + martyrs + doctors + founders + angels

    // MARK: Mary and Joseph

    private static let holyFamily: [SaintProfile] = [
        SaintProfile(
            id: "saint.mary",
            name: "The Blessed Virgin Mary",
            epithet: "Let it be done to me",
            lifespan: "First century",
            place: "Nazareth, Bethlehem, Jerusalem",
            group: .holyFamily,
            celebrationIDs: [
                "sanctoral.maryMotherOfGod", "sanctoral.ourLadyOfLourdes", "sanctoral.annunciation",
                "sanctoral.ourLadyOfFatima", "sanctoral.visitation", "sanctoral.assumption",
                "sanctoral.nativityOfMary", "sanctoral.ourLadyOfTheRosary", "sanctoral.immaculateConception",
                "sanctoral.guadalupe", "ordinary.immaculateHeart"
            ],
            story: [
                "A young woman of Nazareth, betrothed to a carpenter named Joseph, was greeted by the angel Gabriel as “full of grace” and asked to become the mother of the Son of God. Her answer — “Behold, I am the handmaid of the Lord; may it be done to me according to your word” — is the hinge on which the Incarnation turns.",
                "She went in haste to help her cousin Elizabeth, gave birth in Bethlehem, fled with Joseph into Egypt, and searched three days for the twelve-year-old Jesus in the Temple. Scripture says twice that she “kept all these things, reflecting on them in her heart.” At Cana she told the servants, “Do whatever he tells you.” At the Cross she stood, and there her Son gave her to the beloved disciple as mother.",
                "She was with the Apostles in prayer when the Spirit came at Pentecost. The Church confesses that she was preserved from original sin from her conception, that she is truly the Mother of God, and that at the end of her earthly life she was taken up body and soul into heavenly glory. Every Marian feast, from Guadalupe to Lourdes to Fatima, is one way of saying what she said first: look at him."
            ],
            habits: [
                "Pondering events in prayer before speaking about them",
                "Going in haste to serve someone who needed help",
                "Faithfulness to the prayer of her people — the Temple, the feasts, the psalms",
                "Staying present to suffering she could not take away"
            ],
            virtueIDs: ["virtue.faith", "virtue.humility", "virtue.obedience", "virtue.charity"],
            keyWorks: [
                SaintWork(title: "The Magnificat", note: "Her song of praise in Luke 1:46–55, prayed every evening in the Liturgy of the Hours."),
                SaintWork(title: "Her yes at the Annunciation", note: "Consent freely given, by which the Word became flesh."),
                SaintWork(title: "Cana", note: "Her intercession at the wedding led to the first of Jesus’ signs.")
            ],
            quote: SaintQuote(text: "Behold, I am the handmaid of the Lord. May it be done to me according to your word.", source: "Luke 1:38"),
            prayer: SaintPrayer(title: "The Memorare", text: "Remember, O most gracious Virgin Mary, that never was it known that anyone who fled to thy protection, implored thy help, or sought thine intercession was left unaided.", provenance: .tradition, libraryPrayerID: "prayer.memorare"),
            practice: SuggestedPractice(title: "Ponder before you speak", detail: "Keep one thing in your heart today instead of reacting", category: .prayer),
            reflection: "Where is God asking for my yes today, before I understand everything?",
            patronage: ["Mothers", "The Church", "The Americas (as Our Lady of Guadalupe)"],
            symbolName: "star"
        ),
        SaintProfile(
            id: "saint.joseph",
            name: "Saint Joseph",
            epithet: "The just man who said nothing",
            lifespan: "First century",
            place: "Nazareth and Bethlehem",
            group: .holyFamily,
            celebrationIDs: ["sanctoral.joseph", "sanctoral.josephTheWorker"],
            story: [
                "Scripture records not one word spoken by Joseph. It records instead what he did. Betrothed to Mary and finding her with child, he resolved to divorce her quietly so as not to expose her to shame — and then, told in a dream that the child was of the Holy Spirit, “he did as the angel of the Lord had commanded him and took his wife into his home.”",
                "He named the child Jesus, as a father does. He led his family to Bethlehem for the census, and then by night into Egypt to escape Herod, and back again to Nazareth. He taught Jesus his trade: the people of Nazareth called Jesus “the carpenter’s son.” With Mary he searched for the boy in Jerusalem.",
                "Joseph disappears from the Gospels before Jesus’ public ministry, and tradition holds that he died in the arms of Jesus and Mary. Pope Pius IX declared him Patron of the Universal Church in 1870, and Pope Francis called him a “creatively courageous” father whose greatness lay in ordinary, hidden faithfulness."
            ],
            habits: [
                "Acting promptly on what God made clear",
                "Honest daily work with his hands",
                "Protecting those entrusted to him before himself",
                "Silence that listens"
            ],
            virtueIDs: ["virtue.obedience", "virtue.justice", "virtue.diligence", "virtue.chastity"],
            keyWorks: [
                SaintWork(title: "The flight into Egypt", note: "He rose at night and took the child and his mother to safety (Matthew 2:13–15)."),
                SaintWork(title: "Naming Jesus", note: "By giving the name, he took the child as his own in the eyes of the law."),
                SaintWork(title: "The workshop at Nazareth", note: "Where the Son of God learned a trade.")
            ],
            quote: SaintQuote(text: "When Joseph awoke, he did as the angel of the Lord had commanded him.", source: "Matthew 1:24"),
            prayer: SaintPrayer(title: "A prayer to Saint Joseph", text: "Saint Joseph, guardian of the Redeemer and spouse of the Virgin Mary, you listened in the night and rose to act. Watch over my family and my work. Teach me to do what God asks without needing to be seen, and be with me at the hour of my death. Amen.", provenance: .writtenForVia),
            practice: SuggestedPractice(title: "Do one task quietly well", detail: "Finish it fully, and tell no one", category: .service),
            reflection: "What would change if I did today’s work as though it were done in the house at Nazareth?",
            patronage: ["The Universal Church", "Fathers", "Workers", "A happy death"],
            symbolName: "hammer"
        )
    ]

    // MARK: Apostles and Gospel witnesses

    private static let apostles: [SaintProfile] = [
        SaintProfile(
            id: "saint.peter",
            name: "Saint Peter",
            epithet: "The rock who wept",
            lifespan: "d. c. 64",
            place: "Galilee, Jerusalem, Antioch, Rome",
            group: .apostles,
            celebrationIDs: ["sanctoral.chairOfPeter", "sanctoral.peterAndPaul"],
            story: [
                "Simon was a fisherman of Galilee, brought to Jesus by his brother Andrew. Jesus gave him a new name — Cephas, Peter, rock — and, after Peter confessed him as “the Christ, the Son of the living God,” promised: “on this rock I will build my Church.”",
                "Peter was impulsive and brave and frequently wrong. He stepped out of the boat onto the water and began to sink. He rebuked Jesus for speaking of the Cross. He swore he would never deny him, and then denied him three times before the cock crowed — and went out and wept bitterly. After the Resurrection, by the lakeshore, Jesus asked him three times, “Do you love me?” and three times gave him the charge: “Feed my sheep.”",
                "At Pentecost Peter preached and three thousand were baptized. He led the Church in Jerusalem, welcomed the first Gentile convert, Cornelius, and went at last to Rome. There, tradition holds, he was crucified under Nero — upside down, at his own request, judging himself unworthy to die as his Lord had."
            ],
            habits: [
                "Speaking honestly to Jesus, even clumsily",
                "Returning after failure rather than hiding",
                "Strengthening his brothers in faith",
                "Prayer at the set hours — he was going up to pray at noon when the vision of Cornelius came"
            ],
            virtueIDs: ["virtue.faith", "virtue.humility", "virtue.fortitude"],
            keyWorks: [
                SaintWork(title: "The First Letter of Peter", note: "Written to scattered Christians: “Always be ready to give an explanation… for your hope.”"),
                SaintWork(title: "The sermon at Pentecost", note: "The first proclamation of the risen Christ (Acts 2)."),
                SaintWork(title: "The welcome of Cornelius", note: "Opening the Church to the Gentiles (Acts 10).")
            ],
            quote: SaintQuote(text: "Lord, you know everything; you know that I love you.", source: "John 21:17"),
            prayer: SaintPrayer(title: "A prayer with Saint Peter", text: "Saint Peter, you sank and were caught, you denied and were forgiven, you were asked three times and three times you answered. Pray for me when I fail, that I may come back quickly, and for the Pope, your successor, that he may strengthen his brothers. Amen.", provenance: .writtenForVia),
            practice: SuggestedPractice(title: "Begin again", detail: "Name one failure to God and start over today", category: .prayer),
            reflection: "If Jesus asked me today, “Do you love me?”, what would my day so far answer?",
            patronage: ["The Pope", "Fishermen"],
            symbolName: "key"
        ),
        SaintProfile(
            id: "saint.paul",
            name: "Saint Paul",
            epithet: "Apostle to the Gentiles",
            lifespan: "d. c. 64–67",
            place: "Tarsus, Damascus, the Mediterranean, Rome",
            group: .apostles,
            celebrationIDs: ["sanctoral.conversionOfPaul", "sanctoral.peterAndPaul"],
            story: [
                "Saul of Tarsus was a Pharisee, zealous for the law, who approved of the stoning of Stephen and set out for Damascus to arrest followers of Jesus. On the road a light flashed around him and a voice asked, “Saul, Saul, why are you persecuting me?” Blinded, he was led into the city, where a disciple named Ananias laid hands on him; something like scales fell from his eyes, and he was baptized.",
                "The persecutor became the great missionary. Over three long journeys and more, Paul carried the Gospel through Asia Minor and Greece, founding communities in Philippi, Thessalonica, Corinth, and Ephesus. He was beaten, stoned, shipwrecked, imprisoned, and never stopped writing to the churches he loved.",
                "Arrested in Jerusalem, he appealed to Caesar and was taken to Rome. Tradition holds that he was beheaded there under Nero, around the same time as Peter. His letters are the oldest writings of the New Testament."
            ],
            habits: [
                "Working with his hands so as not to burden the churches",
                "Unceasing prayer for the communities he founded, by name",
                "Writing letters of encouragement and correction",
                "Boasting only of his weakness"
            ],
            virtueIDs: ["virtue.charity", "virtue.fortitude", "virtue.perseverance", "virtue.magnanimity"],
            keyWorks: [
                SaintWork(title: "The Letter to the Romans", note: "His fullest account of grace and faith."),
                SaintWork(title: "1 Corinthians 13", note: "The hymn to love: “Love is patient, love is kind.”"),
                SaintWork(title: "The missionary journeys", note: "Recorded by his companion Luke in the Acts of the Apostles.")
            ],
            quote: SaintQuote(text: "I live, no longer I, but Christ lives in me.", source: "Galatians 2:20"),
            prayer: SaintPrayer(title: "A prayer with Saint Paul", text: "Saint Paul, you were knocked from your certainty and given new sight. Pray that I may see where I have been wrong, that I may not be ashamed of the Gospel, and that the love of Christ may urge me on. Amen.", provenance: .writtenForVia),
            practice: SuggestedPractice(title: "Write one letter", detail: "Encourage someone by name, in writing", category: .charity),
            reflection: "What am I zealous for that Christ might be asking me to see differently?",
            patronage: ["Missionaries", "Writers", "Evangelists"],
            symbolName: "envelope"
        ),
        SaintProfile(
            id: "saint.andrew",
            name: "Saint Andrew",
            epithet: "We have found the Messiah",
            lifespan: "d. c. 60",
            place: "Bethsaida, Galilee, Greece",
            group: .apostles,
            celebrationIDs: ["sanctoral.andrew"],
            story: [
                "Andrew was a disciple of John the Baptist. When John pointed to Jesus and said, “Behold, the Lamb of God,” Andrew followed him and stayed with him that day. The first thing he did afterward was find his brother Simon and say, “We have found the Messiah” — and he brought him to Jesus. The Eastern Churches call him the Protoklitos, the First-Called.",
                "In the Gospels Andrew keeps bringing people to Jesus: his brother, the boy with five loaves and two fish, the Greeks who wished to see Jesus. He is never the center of a scene; he is always the one who introduces.",
                "Tradition holds that he preached around the Black Sea and in Greece and was martyred at Patras on an X-shaped cross, which is why that cross bears his name. He is patron of Scotland, Greece, and Russia, and of the Ecumenical Patriarchate of Constantinople."
            ],
            habits: [
                "Bringing others to Jesus rather than to himself",
                "Noticing small resources — five loaves — and offering them",
                "Staying with Jesus to learn where he lived"
            ],
            virtueIDs: ["virtue.charity", "virtue.humility"],
            keyWorks: [
                SaintWork(title: "Bringing Peter to Jesus", note: "John 1:40–42."),
                SaintWork(title: "The boy with the loaves", note: "He noticed what was there and brought it (John 6:8–9).")
            ],
            quote: SaintQuote(text: "We have found the Messiah.", source: "John 1:41"),
            prayer: SaintPrayer(title: "A prayer with Saint Andrew", text: "Saint Andrew, first to follow and first to bring another, pray that I may stay with Jesus long enough to know him, and then go and tell someone. Amen.", provenance: .writtenForVia),
            practice: SuggestedPractice(title: "Make one introduction", detail: "Connect someone with a person who can help them", category: .service),
            reflection: "Who has brought me to Christ, and have I ever thanked them?",
            patronage: ["Scotland", "Greece", "Fishermen"],
            symbolName: "xmark"
        ),
        SaintProfile(
            id: "saint.james",
            name: "Saint James the Greater",
            epithet: "Son of Thunder",
            lifespan: "d. 44",
            place: "Galilee and Jerusalem",
            group: .apostles,
            celebrationIDs: ["sanctoral.james"],
            story: [
                "James, son of Zebedee and brother of John, was mending nets with his father when Jesus called him, and he left the boat at once. With Peter and John he formed the inner circle that saw the raising of Jairus’ daughter, the Transfiguration, and the agony in Gethsemane.",
                "Jesus called the brothers Boanerges, “sons of thunder.” They wanted to call down fire on a Samaritan village that refused them, and their mother asked that they sit at Jesus’ right and left. Jesus asked them, “Can you drink the cup that I drink?” They said they could. James did.",
                "He was the first of the Twelve to be martyred, beheaded by Herod Agrippa I in Jerusalem around the year 44 (Acts 12:2). A strong tradition links him with Spain, and pilgrims have walked the Camino to Santiago de Compostela for more than a thousand years."
            ],
            habits: [
                "Leaving work at once when called",
                "Staying awake — or trying to — beside Jesus in prayer",
                "Learning that ambition must become service"
            ],
            virtueIDs: ["virtue.fortitude", "virtue.meekness"],
            keyWorks: [
                SaintWork(title: "Witness of the Transfiguration", note: "One of three who saw Christ’s glory on the mountain."),
                SaintWork(title: "The first apostolic martyrdom", note: "He drank the cup he had promised to drink."),
                SaintWork(title: "The Way of Saint James", note: "The pilgrimage to Compostela that bears his name.")
            ],
            quote: SaintQuote(text: "“Can you drink the cup that I drink?” They said to him, “We can.”", source: "Mark 10:38–39"),
            prayer: SaintPrayer(title: "A pilgrim’s prayer", text: "Saint James, you left your nets and walked with the Lord to the end. Pray for all who are on the road today, and turn my ambition into service. Amen.", provenance: .writtenForVia),
            practice: SuggestedPractice(title: "Walk and pray", detail: "Fifteen minutes on foot, offered as a pilgrimage", category: .prayer),
            reflection: "Where does my wish to be first need to become a wish to serve?",
            patronage: ["Pilgrims", "Spain"],
            symbolName: "figure.hiking"
        ),
        SaintProfile(
            id: "saint.johnApostle",
            name: "Saint John the Apostle",
            epithet: "The disciple whom Jesus loved",
            lifespan: "d. c. 100",
            place: "Galilee, Jerusalem, Ephesus, Patmos",
            group: .apostles,
            celebrationIDs: ["sanctoral.johnApostle"],
            story: [
                "John was the younger brother of James and, by long tradition, the “disciple whom Jesus loved” of the Fourth Gospel. At the Last Supper he reclined close to Jesus’ chest. Of the Twelve, he alone is recorded at the foot of the Cross, where Jesus entrusted his mother to him: “Behold, your mother.” And from that hour he took her into his home.",
                "On Easter morning he outran Peter to the tomb, looked in, “and saw and believed.” Later, fishing with the others, he was the first to recognize the figure on the shore: “It is the Lord.”",
                "Tradition holds that he lived long, cared for Mary, led the church at Ephesus, and was exiled to the island of Patmos. The Gospel of John, three letters, and the Book of Revelation are attributed to him. In old age, it is said, he would only repeat: “Little children, love one another.”"
            ],
            habits: [
                "Staying close — at the table, at the Cross",
                "Contemplating before explaining",
                "Caring for Mary as his own mother"
            ],
            virtueIDs: ["virtue.charity", "virtue.faith", "virtue.perseverance"],
            keyWorks: [
                SaintWork(title: "The Gospel of John", note: "“In the beginning was the Word.”"),
                SaintWork(title: "The First Letter of John", note: "“God is love.”"),
                SaintWork(title: "The Book of Revelation", note: "Attributed to John of Patmos by long tradition.")
            ],
            quote: SaintQuote(text: "God is love, and whoever remains in love remains in God and God in him.", source: "1 John 4:16"),
            prayer: SaintPrayer(title: "A prayer with Saint John", text: "Saint John, beloved disciple, you stayed when the others fled. Pray that I may rest close to the heart of Christ and stand by those who suffer. Amen.", provenance: .writtenForVia),
            practice: SuggestedPractice(title: "Stay with someone", detail: "Be present to a person who is suffering", category: .charity),
            reflection: "Do I know myself as someone Jesus loves — not only as someone who tries to love him?",
            patronage: ["Writers", "Friendship", "Theologians"],
            symbolName: "bird"
        ),
        SaintProfile(
            id: "saint.thomas",
            name: "Saint Thomas the Apostle",
            epithet: "My Lord and my God",
            lifespan: "d. c. 72",
            place: "Galilee, Jerusalem, India",
            group: .apostles,
            celebrationIDs: ["sanctoral.thomas"],
            story: [
                "Thomas, called Didymus, the Twin, is remembered for his doubt, but the Gospel first shows his courage: when Jesus decided to return to Judea, where he had nearly been stoned, Thomas said, “Let us also go to die with him.” At the Last Supper it was Thomas who asked, “Master, we do not know where you are going; how can we know the way?” — and received the answer, “I am the way and the truth and the life.”",
                "He was absent when the risen Jesus first appeared to the disciples, and refused to believe without touching the wounds. A week later Jesus came again and invited him to do just that. Thomas made the highest confession of faith in the Gospels: “My Lord and my God!”",
                "Strong tradition, kept above all by the Saint Thomas Christians of Kerala, holds that he carried the Gospel to India and was martyred near Chennai."
            ],
            habits: [
                "Asking the question others were afraid to ask",
                "Bringing doubt into the community rather than walking away",
                "Following into danger"
            ],
            virtueIDs: ["virtue.faith", "virtue.truthfulness", "virtue.fortitude"],
            keyWorks: [
                SaintWork(title: "The confession “My Lord and my God”", note: "John 20:28."),
                SaintWork(title: "The Church in India", note: "The Saint Thomas Christians trace their faith to him.")
            ],
            quote: SaintQuote(text: "My Lord and my God!", source: "John 20:28"),
            prayer: SaintPrayer(title: "A prayer in doubt", text: "Saint Thomas, you said aloud what you could not yet believe, and stayed. Pray for me in my questions, that I may bring them to the Lord and not away from him. My Lord and my God. Amen.", provenance: .writtenForVia),
            practice: SuggestedPractice(title: "Bring one question", detail: "Take a doubt to Scripture or a trusted person", category: .learning),
            reflection: "What question about faith have I been carrying alone?",
            patronage: ["India", "Architects", "Those who doubt"],
            symbolName: "hand.raised"
        ),
        SaintProfile(
            id: "saint.matthew",
            name: "Saint Matthew",
            epithet: "He got up and followed him",
            lifespan: "First century",
            place: "Capernaum",
            group: .apostles,
            celebrationIDs: ["sanctoral.matthew"],
            story: [
                "Matthew, also called Levi, collected taxes at Capernaum for the Roman-backed authorities — a trade that made him rich and despised. Jesus passed his booth and said two words: “Follow me.” And he got up and followed him.",
                "That evening Matthew gave a banquet at his house for Jesus and for many tax collectors and sinners. When the Pharisees objected, Jesus answered: “Those who are well do not need a physician, but the sick do. I did not come to call the righteous but sinners.”",
                "The first Gospel is attributed to him. It is the Gospel of the Sermon on the Mount and of the last judgment in Matthew 25. Tradition differs on where he preached and died. Caravaggio’s Calling of Saint Matthew, in Rome, captures the moment of being chosen."
            ],
            habits: [
                "Prompt response to a call",
                "Hospitality to those others avoided",
                "Careful recording of what Jesus taught"
            ],
            virtueIDs: ["virtue.obedience", "virtue.generosity", "virtue.justice"],
            keyWorks: [
                SaintWork(title: "The Gospel according to Matthew", note: "Including the Beatitudes and the Our Father."),
                SaintWork(title: "The banquet at his house", note: "Where Jesus ate with sinners (Matthew 9:10–13).")
            ],
            quote: SaintQuote(text: "Jesus said to him, “Follow me.” And he got up and followed him.", source: "Matthew 9:9"),
            prayer: SaintPrayer(title: "A prayer with Saint Matthew", text: "Saint Matthew, you left your counting-table when he called. Pray that I may hold money loosely, answer promptly, and welcome those others keep away. Amen.", provenance: .writtenForVia),
            practice: SuggestedPractice(title: "Invite someone to the table", detail: "Share a meal with someone often left out", category: .charity),
            reflection: "What would I have to get up from to follow more freely?",
            patronage: ["Accountants", "Bankers", "Tax collectors"],
            symbolName: "banknote"
        ),
        SaintProfile(
            id: "saint.mark",
            name: "Saint Mark",
            epithet: "The beginning of the Gospel",
            lifespan: "First century",
            place: "Jerusalem, Rome, Alexandria",
            group: .apostles,
            celebrationIDs: ["sanctoral.mark"],
            story: [
                "Mark is usually identified with the John Mark of Acts, whose mother’s house in Jerusalem was a gathering place for the first disciples. He set out with Paul and his cousin Barnabas on their first missionary journey but turned back partway, and Paul refused to take him the second time.",
                "The story did not end there. Years later Paul wrote from prison asking for Mark, “for he is helpful to me in the ministry,” and Peter called him “my son.” Early tradition, from Papias in the second century, says Mark wrote down Peter’s preaching in Rome — the Gospel that bears his name, the shortest and probably the earliest.",
                "Tradition makes him the founder of the Church in Alexandria and a martyr there. His relics were taken to Venice in the ninth century, and the winged lion, his symbol, became the city’s."
            ],
            habits: [
                "Faithful service in a supporting role",
                "Accepting correction and coming back",
                "Telling the story plainly and urgently"
            ],
            virtueIDs: ["virtue.perseverance", "virtue.humility", "virtue.diligence"],
            keyWorks: [
                SaintWork(title: "The Gospel according to Mark", note: "Sixteen chapters, read straight through in under two hours."),
                SaintWork(title: "The Church of Alexandria", note: "Tradition names him its first bishop.")
            ],
            quote: SaintQuote(text: "The beginning of the gospel of Jesus Christ the Son of God.", source: "Mark 1:1"),
            prayer: SaintPrayer(title: "A prayer with Saint Mark", text: "Saint Mark, you turned back once and were welcomed again. Pray for all who have failed at a first attempt, and help me to tell the Gospel simply. Amen.", provenance: .writtenForVia),
            practice: SuggestedPractice(title: "Read a chapter of Mark", detail: "Straight through, in one sitting", category: .scripture),
            reflection: "Is there someone I have written off after one failure?",
            patronage: ["Venice", "Notaries", "Egypt"],
            symbolName: "text.book.closed"
        ),
        SaintProfile(
            id: "saint.luke",
            name: "Saint Luke",
            epithet: "The beloved physician",
            lifespan: "First century",
            place: "Antioch and the journeys of Paul",
            group: .apostles,
            celebrationIDs: ["sanctoral.luke"],
            story: [
                "Luke was a Gentile, by tradition from Antioch, and Paul calls him “the beloved physician.” He travelled with Paul — the “we” passages of Acts are his — and stayed with him to the end: “Luke is the only one with me.”",
                "He is the author of the Gospel that bears his name and of its sequel, the Acts of the Apostles, together more than a quarter of the New Testament. He tells us he investigated everything carefully from the beginning. Only Luke gives us the Annunciation, the Visitation, the Magnificat, the shepherds, the Good Samaritan, the prodigal son, and the road to Emmaus.",
                "His Gospel is the Gospel of mercy, of the poor, of women, and of prayer. A later tradition says he painted the first icon of the Virgin Mary; whether or not he did, no one painted her in words as he did."
            ],
            habits: [
                "Careful investigation before writing",
                "Faithful companionship in another’s mission",
                "Attention to those on the margins"
            ],
            virtueIDs: ["virtue.mercy", "virtue.studiousness", "virtue.perseverance"],
            keyWorks: [
                SaintWork(title: "The Gospel according to Luke", note: "The parables of mercy (Luke 15)."),
                SaintWork(title: "The Acts of the Apostles", note: "From the Ascension to Paul in Rome.")
            ],
            quote: SaintQuote(text: "The Son of Man has come to seek and to save what was lost.", source: "Luke 19:10"),
            prayer: SaintPrayer(title: "A prayer with Saint Luke", text: "Saint Luke, physician and evangelist, pray for all who care for the sick, and help me to see the lost and the poor as the Lord sees them. Amen.", provenance: .writtenForVia),
            practice: SuggestedPractice(title: "Care for someone unwell", detail: "A call, a meal, or an errand", category: .charity),
            reflection: "Whom would Luke have noticed in my day that I walked past?",
            patronage: ["Physicians", "Artists", "Surgeons"],
            symbolName: "cross.case"
        ),
        SaintProfile(
            id: "saint.johnBaptist",
            name: "Saint John the Baptist",
            epithet: "He must increase",
            lifespan: "d. c. 30",
            place: "The Judean wilderness and the Jordan",
            group: .apostles,
            celebrationIDs: ["sanctoral.birthOfJohnBaptist"],
            story: [
                "John was the son of the priest Zechariah and of Elizabeth, Mary’s kinswoman, born to them in old age. He leapt in his mother’s womb when Mary, carrying Jesus, came to visit. The Church celebrates his birth as a solemnity — one of only three births it keeps, with Christ’s and Mary’s.",
                "He lived in the desert, clothed in camel’s hair, eating locusts and wild honey, and preached a baptism of repentance at the Jordan. Crowds came. When Jesus came, John tried to refuse — “I need to be baptized by you” — and then baptized him, and pointed his own disciples to him: “Behold, the Lamb of God.”",
                "He told Herod Antipas that it was unlawful to have his brother’s wife, and was imprisoned and beheaded for it. Jesus said that among those born of women no one was greater than John."
            ],
            habits: [
                "Simplicity of food and dress",
                "Pointing away from himself",
                "Speaking the truth to the powerful"
            ],
            virtueIDs: ["virtue.humility", "virtue.temperance", "virtue.truthfulness", "virtue.fortitude"],
            keyWorks: [
                SaintWork(title: "The baptism of Jesus", note: "At the Jordan, where the Spirit descended (Matthew 3)."),
                SaintWork(title: "“Behold, the Lamb of God”", note: "Words still spoken at every Mass before Communion.")
            ],
            quote: SaintQuote(text: "He must increase; I must decrease.", source: "John 3:30"),
            prayer: SaintPrayer(title: "A prayer with Saint John the Baptist", text: "Saint John, voice in the wilderness, prepare a way in me for the Lord. Help me to point to him and not to myself, and give me courage to speak the truth. Amen.", provenance: .writtenForVia),
            practice: SuggestedPractice(title: "Give the credit away", detail: "Point to someone else’s good work today", category: .charity),
            reflection: "Where do I need to decrease so that Christ can increase?",
            patronage: ["Baptism", "Prophets"],
            symbolName: "drop"
        ),
        SaintProfile(
            id: "saint.maryMagdalene",
            name: "Saint Mary Magdalene",
            epithet: "Apostle to the Apostles",
            lifespan: "First century",
            place: "Magdala, Galilee, Jerusalem",
            group: .apostles,
            celebrationIDs: ["sanctoral.maryMagdalene"],
            story: [
                "Mary of Magdala, on the Sea of Galilee, was healed by Jesus — Luke says seven demons had gone out of her — and became one of the women who followed him and provided for the disciples out of their own means.",
                "When the men fled, she stayed at the Cross. On the first day of the week she came to the tomb while it was still dark and found it empty. Weeping, she did not recognize the risen Jesus until he spoke her name: “Mary.” He sent her to tell the others, and she went and announced, “I have seen the Lord.”",
                "For that reason the early Church called her the apostle to the apostles, and in 2016 Pope Francis raised her memorial to a feast. Western tradition long identified her with the sinful woman of Luke 7 and with Mary of Bethany; the Gospels themselves do not say so."
            ],
            habits: [
                "Generous support of the mission from her own means",
                "Faithfulness when others had left",
                "Seeking the Lord even in grief"
            ],
            virtueIDs: ["virtue.charity", "virtue.perseverance", "virtue.hope"],
            keyWorks: [
                SaintWork(title: "The first witness of the Resurrection", note: "John 20:11–18."),
                SaintWork(title: "Support of the disciples", note: "Luke 8:1–3.")
            ],
            quote: SaintQuote(text: "I have seen the Lord.", source: "John 20:18"),
            prayer: SaintPrayer(title: "A prayer with Saint Mary Magdalene", text: "Saint Mary Magdalene, you stayed at the Cross and came early to the tomb. Pray that I may hear the Lord call me by name, and run to tell others. Amen.", provenance: .writtenForVia),
            practice: SuggestedPractice(title: "Stay when it is hard", detail: "Keep a commitment someone else has dropped", category: .service),
            reflection: "Have I heard the Lord speak my name, or only spoken his?",
            patronage: ["Converts", "Women", "Perfumers"],
            symbolName: "sunrise"
        )
    ]

    // MARK: Martyrs

    private static let martyrs: [SaintProfile] = [
        SaintProfile(
            id: "saint.stephen",
            name: "Saint Stephen",
            epithet: "The first martyr",
            lifespan: "d. c. 34",
            place: "Jerusalem",
            group: .martyrs,
            celebrationIDs: ["sanctoral.stephen"],
            story: [
                "When the Greek-speaking widows of the Jerusalem church were being neglected in the daily distribution of food, the Apostles chose seven men “full of the Spirit and wisdom” to serve them. Stephen was the first named — one of the Church’s first deacons.",
                "He also preached, and with such power that his opponents could not answer him. Brought before the Sanhedrin, he gave a long account of Israel’s history ending in Christ, and then, looking up, said he saw the heavens opened and the Son of Man standing at God’s right hand.",
                "They dragged him out and stoned him. A young man named Saul kept their cloaks. Stephen died praying, as Jesus had, for those who killed him: “Lord, do not hold this sin against them.” The Church keeps his feast the day after Christmas: the birth of Christ and the first birth into heaven for him."
            ],
            habits: [
                "Practical service at the tables of the poor",
                "Knowing Scripture well enough to tell its whole story",
                "Praying for enemies"
            ],
            virtueIDs: ["virtue.fortitude", "virtue.charity", "virtue.mercy"],
            keyWorks: [
                SaintWork(title: "The service of the widows", note: "Acts 6:1–6."),
                SaintWork(title: "His speech before the Sanhedrin", note: "Acts 7.")
            ],
            quote: SaintQuote(text: "Lord, do not hold this sin against them.", source: "Acts 7:60"),
            prayer: SaintPrayer(title: "A prayer with Saint Stephen", text: "Saint Stephen, deacon and martyr, you served at table and died forgiving. Pray for deacons and for all who serve the poor, and give me a heart that forgives. Amen.", provenance: .writtenForVia),
            practice: SuggestedPractice(title: "Pray for someone who hurt you", detail: "By name, and wish them good", category: .prayer),
            reflection: "Is there someone I have not yet forgiven, and could I pray for them tonight?",
            patronage: ["Deacons", "Stonemasons"],
            symbolName: "circle.hexagongrid"
        ),
        SaintProfile(
            id: "saint.holyInnocents",
            name: "The Holy Innocents",
            epithet: "Rachel weeping for her children",
            lifespan: "c. 4 BC",
            place: "Bethlehem",
            group: .martyrs,
            celebrationIDs: ["sanctoral.holyInnocents"],
            story: [
                "When the Magi did not return to tell him where the newborn king could be found, Herod ordered the killing of all the boys in and around Bethlehem two years old and under. Joseph, warned in a dream, had already taken Jesus and Mary into Egypt.",
                "Matthew sees in the massacre the fulfillment of Jeremiah’s lament: “Rachel weeping for her children, and she would not be consoled.” The children did not know Christ, and could not choose him, yet the Church has honored them as martyrs since the earliest centuries, for they died in his place.",
                "Their feast falls within the Christmas octave as a reminder that the coming of Christ did not end the world’s violence against the small. It is a day to pray for children who suffer and for parents who grieve."
            ],
            habits: [
                "The Church remembers them in her prayer every year, within Christmas joy"
            ],
            virtueIDs: ["virtue.hope", "virtue.mercy"],
            keyWorks: [
                SaintWork(title: "Their witness", note: "Matthew 2:16–18.")
            ],
            quote: SaintQuote(text: "Rachel weeping for her children, and she would not be consoled, since they were no more.", source: "Matthew 2:18"),
            prayer: SaintPrayer(title: "A prayer for children", text: "Holy Innocents, who died in the place of Christ, pray for every child who is endangered, abandoned, or unborn, and for every parent who grieves. Lord, console them. Amen.", provenance: .writtenForVia),
            practice: SuggestedPractice(title: "Protect a child", detail: "Support a family, a school, or a pregnancy center", category: .charity),
            reflection: "Which children in my world are most vulnerable, and what can I do for one of them?",
            patronage: ["Children", "Babies", "The unborn"],
            symbolName: "heart"
        ),
        SaintProfile(
            id: "saint.agnes",
            name: "Saint Agnes",
            epithet: "The lamb who would not be moved",
            lifespan: "d. c. 304",
            place: "Rome",
            group: .martyrs,
            celebrationIDs: ["sanctoral.agnes"],
            story: [
                "Agnes was a girl of perhaps twelve or thirteen, of a Roman family, during the persecution under Diocletian. Tradition says she refused the suitors who sought her because she had already given herself to Christ, and that one of them denounced her as a Christian.",
                "Threatened, mocked, and exposed, she would not offer incense to the gods. Saint Ambrose, writing within a century of her death, marveled that one too young to be a witness in court could be a witness to Christ. She was put to death, probably by the sword.",
                "Her name is in the Roman Canon of the Mass. On her feast two lambs are blessed in Rome, and their wool is woven into the pallium, the stole the Pope gives to new archbishops — so the youngest of martyrs is woven into the government of the Church."
            ],
            habits: [
                "A clear, early, and complete gift of herself to Christ",
                "Steadiness under pressure from those older and stronger"
            ],
            virtueIDs: ["virtue.chastity", "virtue.fortitude", "virtue.faith"],
            keyWorks: [
                SaintWork(title: "Her witness, praised by Saint Ambrose", note: "In his treatise On Virgins."),
                SaintWork(title: "The pallium", note: "Woven from lambs blessed on her feast.")
            ],
            quote: SaintQuote(text: "A new kind of martyrdom! Too young to be punished, yet old enough for a martyr’s crown.", source: "Saint Ambrose, On Virgins, of Agnes"),
            prayer: SaintPrayer(title: "A prayer with Saint Agnes", text: "Saint Agnes, young and unafraid, pray for every young person under pressure to give up what they love most. Make me steady in what I have promised to Christ. Amen.", provenance: .writtenForVia),
            practice: SuggestedPractice(title: "Stand firm once", detail: "Say no to one thing you know is wrong", category: .temperance),
            reflection: "What pressure am I under to give up what I know is good?",
            patronage: ["Young girls", "Purity", "Engaged couples"],
            symbolName: "hare"
        ),
        SaintProfile(
            id: "saint.cecilia",
            name: "Saint Cecilia",
            epithet: "Singing in her heart to God",
            lifespan: "d. c. 230",
            place: "Rome",
            group: .martyrs,
            celebrationIDs: ["sanctoral.cecilia"],
            story: [
                "Cecilia was a Roman martyr of the early centuries whose name is in the Roman Canon of the Mass. Much of her story comes from a fifth-century account that mixes memory with legend, but her cult is ancient and her church in Trastevere stands where her house is said to have been.",
                "According to that account, she was a noblewoman who had consecrated herself to God and was married against her will to a young man named Valerian. She told him of her vow and of the angel who guarded her, and he and his brother Tiburtius were converted and later martyred.",
                "The account says that on her wedding day, while the instruments played, Cecilia sang in her heart to God alone — which is why she became the patron of music and musicians. She was martyred for burying the Christian dead and for refusing to sacrifice to the gods."
            ],
            habits: [
                "Interior prayer amid noise and celebration",
                "Drawing others to faith by her own conviction",
                "Burying the dead — a work of mercy"
            ],
            virtueIDs: ["virtue.religion", "virtue.chastity", "virtue.fortitude"],
            keyWorks: [
                SaintWork(title: "The conversion of Valerian and Tiburtius", note: "As her early account tells it."),
                SaintWork(title: "Santa Cecilia in Trastevere", note: "The Roman basilica on the site of her house.")
            ],
            quote: nil,
            prayer: SaintPrayer(title: "A prayer with Saint Cecilia", text: "Saint Cecilia, you sang to God in your heart while the world made its own music. Pray for all who make music for the liturgy, and keep my heart turned to God in the noise. Amen.", provenance: .writtenForVia),
            practice: SuggestedPractice(title: "Pray with music", detail: "Listen to one sacred piece, attentively", category: .prayer),
            reflection: "What song is my heart singing beneath the noise of today?",
            patronage: ["Musicians", "Singers", "Composers"],
            symbolName: "music.note"
        ),
        SaintProfile(
            id: "saint.maximilianKolbe",
            name: "Saint Maximilian Kolbe",
            epithet: "A life for a life",
            lifespan: "1894–1941",
            place: "Poland, Japan, Auschwitz",
            group: .martyrs,
            celebrationIDs: ["sanctoral.maximilianKolbe"],
            story: [
                "Raymond Kolbe was born in Poland in 1894 and became a Conventual Franciscan, taking the name Maximilian. As a student in Rome he founded the Militia Immaculatae, a movement of total consecration to Christ through Mary. Back in Poland he built Niepokalanów, the City of the Immaculate — a friary of hundreds of friars that printed Catholic newspapers and magazines by the hundred thousand. He also founded a mission in Nagasaki, Japan.",
                "During the Nazi occupation the friary sheltered refugees, among them many Jews. Kolbe was arrested in February 1941 and sent to Auschwitz as prisoner 16670.",
                "That summer a prisoner escaped, and the commandant chose ten men to starve to death in reprisal. One of them, Franciszek Gajowniczek, cried out for his wife and children. Kolbe stepped forward and asked to take his place. In the starvation bunker he led the others in prayer and hymns. After two weeks he was the last alive and was killed by lethal injection on 14 August 1941. Gajowniczek survived the war and was present when John Paul II canonized Kolbe as a martyr of charity in 1982."
            ],
            habits: [
                "Consecration of every work to Christ through Mary",
                "Using the newest means — printing, radio — to spread the Gospel",
                "Hearing confessions and comforting others even in the camp"
            ],
            virtueIDs: ["virtue.charity", "virtue.fortitude", "virtue.generosity"],
            keyWorks: [
                SaintWork(title: "The Militia Immaculatae", note: "Founded in Rome in 1917."),
                SaintWork(title: "Niepokalanów", note: "The friary and press near Warsaw."),
                SaintWork(title: "The exchange at Auschwitz", note: "His life for Franciszek Gajowniczek’s.")
            ],
            quote: SaintQuote(text: "Hatred is not a creative force. Only love is creative.", source: "Attributed, from his time in Auschwitz"),
            prayer: SaintPrayer(title: "A prayer with Saint Maximilian", text: "Saint Maximilian, you stepped forward when no one else could. Pray for all who suffer in prisons and camps, and give me the courage to make one generous choice for another. Amen.", provenance: .writtenForVia),
            practice: SuggestedPractice(title: "One generous choice", detail: "Make it for someone else, and tell no one", category: .charity),
            reflection: "What made generosity difficult today, and what made it possible?",
            patronage: ["Prisoners", "Families", "Journalists", "Those struggling with addiction"],
            symbolName: "person.2.wave.2"
        )
    ]

    // MARK: Doctors of the Church

    private static let doctors: [SaintProfile] = [
        SaintProfile(
            id: "saint.basilGregory",
            name: "Saints Basil the Great and Gregory Nazianzen",
            epithet: "Friends in the truth",
            lifespan: "c. 329–379 and c. 329–390",
            place: "Cappadocia, Athens, Constantinople",
            group: .doctors,
            celebrationIDs: ["sanctoral.basilGregory"],
            story: [
                "Basil and Gregory met as students in Athens and became lifelong friends. Gregory later wrote that they knew only two streets: the one to the church and the one to their teachers. Both were drawn to monastic life and spent time together in prayer and study at Basil’s retreat in Pontus.",
                "Basil became bishop of Caesarea in Cappadocia. He organized monastic life with rules still followed in the East, defended the divinity of the Holy Spirit against the Arians, and built the Basiliad, a complex of hospital, hospice, and poorhouse outside the city — one of the first of its kind.",
                "Gregory was a poet and theologian of great delicacy who preferred solitude, yet he was made bishop of Constantinople and presided for a time at the Council of 381. His five Theological Orations earned him the title “the Theologian.” They are honored together because together they defended the faith in the Trinity that the Church confesses in the Creed."
            ],
            habits: [
                "Shared study and prayer in friendship",
                "A rule of life balancing prayer and work",
                "Direct service of the poor and the sick"
            ],
            virtueIDs: ["virtue.studiousness", "virtue.charity", "virtue.faith"],
            keyWorks: [
                SaintWork(title: "On the Holy Spirit", note: "Basil’s defense of the Spirit’s divinity."),
                SaintWork(title: "The Basiliad", note: "Basil’s hospital and poorhouse at Caesarea."),
                SaintWork(title: "The Theological Orations", note: "Gregory’s five sermons on the Trinity.")
            ],
            quote: SaintQuote(text: "The bread you store up belongs to the hungry; the coat that hangs unused in your closet belongs to the one who needs it.", source: "Attributed to Saint Basil, from his homilies on wealth"),
            prayer: SaintPrayer(title: "A prayer with Saints Basil and Gregory", text: "Saints Basil and Gregory, friends in Christ, pray for my friendships, that they may lead to God. Give me love for the truth and open hands toward the poor. Amen.", provenance: .writtenForVia),
            practice: SuggestedPractice(title: "Give from the closet", detail: "One good coat or garment to someone who needs it", category: .charity),
            reflection: "Which of my friendships helps me toward God, and have I told that friend?",
            patronage: ["Hospital administrators", "Monks", "Poets"],
            symbolName: "person.2"
        ),
        SaintProfile(
            id: "saint.augustine",
            name: "Saint Augustine of Hippo",
            epithet: "Restless until it rests in you",
            lifespan: "354–430",
            place: "Thagaste, Carthage, Milan, Hippo",
            group: .doctors,
            celebrationIDs: ["sanctoral.augustine"],
            story: [
                "Augustine was born in North Africa to a pagan father and a Christian mother, Monica, who prayed for him for years. Brilliant and ambitious, he became a teacher of rhetoric, lived for years with a woman to whom he was not married, had a son, and searched for truth through Manichaeism and philosophy.",
                "In Milan he heard the bishop Ambrose preach and began to see Scripture differently. In a garden, torn by his inability to change, he heard a child’s voice chanting “Take up and read,” opened Paul’s Letter to the Romans, and read: “Put on the Lord Jesus Christ.” He was baptized by Ambrose at the Easter Vigil of 387.",
                "He returned to Africa, formed a community, and was made bishop of Hippo, where he served for more than thirty years — preaching, judging disputes, and writing more than almost anyone in antiquity. He died as the Vandals besieged the city. His Confessions, written as a prayer to God, remain one of the great books of the world."
            ],
            habits: [
                "Praying his own life back to God in honest words",
                "Common life with his clergy",
                "Preaching daily, plainly, to ordinary people",
                "Writing as a way of seeking"
            ],
            virtueIDs: ["virtue.humility", "virtue.charity", "virtue.studiousness", "virtue.truthfulness"],
            keyWorks: [
                SaintWork(title: "The Confessions", note: "His life told as a prayer."),
                SaintWork(title: "The City of God", note: "History seen as two loves building two cities."),
                SaintWork(title: "The Rule of Saint Augustine", note: "Still followed by many religious communities.")
            ],
            quote: SaintQuote(text: "You have made us for yourself, O Lord, and our heart is restless until it rests in you.", source: "Confessions, Book I"),
            prayer: SaintPrayer(title: "Late have I loved you", text: "Late have I loved you, O Beauty ever ancient, ever new, late have I loved you! You were within me, and I was outside, and there I searched for you. You called, you shouted, and you broke through my deafness. You breathed your fragrance on me, and I drew in breath and now I pant for you. I tasted you, and now I hunger and thirst for more. You touched me, and I burned for your peace.", provenance: .ownWords),
            practice: SuggestedPractice(title: "Pray your own story", detail: "Tell God honestly about one chapter of your life", category: .prayer),
            reflection: "What is my heart restless for today, and is it the thing that can give it rest?",
            patronage: ["Theologians", "Printers", "Those seeking God"],
            symbolName: "heart.text.square"
        ),
        SaintProfile(
            id: "saint.thomasAquinas",
            name: "Saint Thomas Aquinas",
            epithet: "Nothing but you, Lord",
            lifespan: "1225–1274",
            place: "Roccasecca, Naples, Paris, Cologne",
            group: .doctors,
            celebrationIDs: ["sanctoral.thomasAquinas"],
            story: [
                "Thomas was born into a noble family near Aquino and sent as a boy to the abbey of Monte Cassino. When he chose instead to join the new Order of Preachers, his family kidnapped him and held him for about a year. He would not be moved, and they let him go.",
                "He studied under Saint Albert the Great, who, when classmates called the large, quiet Thomas “the dumb ox,” replied that his bellowing would one day be heard throughout the world. He taught in Paris and in Italy and wrote an enormous body of work, above all the Summa Theologiae, which seeks to show how faith and reason belong together.",
                "Asked by the Pope, he composed the Mass and Office for the new feast of Corpus Christi, including the hymns still sung at Benediction. Near the end of his life, after an experience at Mass, he stopped writing, saying that all he had written seemed like straw compared with what he had seen. He died on the way to the Council of Lyons."
            ],
            habits: [
                "Prayer before every period of study",
                "Resting his head against the tabernacle when a question would not yield",
                "Dictating to several secretaries at once",
                "Gentleness in disagreement — he stated opponents’ arguments at their strongest"
            ],
            virtueIDs: ["virtue.studiousness", "virtue.humility", "virtue.chastity", "virtue.prudence"],
            keyWorks: [
                SaintWork(title: "Summa Theologiae", note: "The source Via’s virtue notes cite as “ST”."),
                SaintWork(title: "Summa contra Gentiles", note: "Faith explained to those who do not share it."),
                SaintWork(title: "Pange Lingua and Tantum Ergo", note: "His Eucharistic hymns for Corpus Christi.")
            ],
            quote: SaintQuote(text: "Nothing but you, Lord.", source: "His reported reply when Christ asked what reward he desired"),
            prayer: SaintPrayer(title: "A prayer before study", text: "Grant me, O Lord my God, a mind to know you, a heart to seek you, wisdom to find you, conduct pleasing to you, faithful perseverance in waiting for you, and a hope of finally embracing you. Amen.", provenance: .attributed),
            practice: SuggestedPractice(title: "Pray before you study or work", detail: "One sentence asking for light", category: .learning),
            reflection: "What do I most want from God — his gifts, or him?",
            patronage: ["Students", "Universities", "Philosophers"],
            symbolName: "graduationcap"
        ),
        SaintProfile(
            id: "saint.catherineOfSiena",
            name: "Saint Catherine of Siena",
            epithet: "Set the world on fire",
            lifespan: "1347–1380",
            place: "Siena, Avignon, Rome",
            group: .doctors,
            celebrationIDs: ["sanctoral.catherineOfSiena"],
            story: [
                "Catherine was the twenty-fourth child of a dyer in Siena. Against her family’s wishes she refused marriage and became a lay Dominican, living at home in prayer and silence for three years before going out to nurse the sick and serve the poor during plague.",
                "She never learned to write until late, but she dictated hundreds of letters to popes, kings, mercenaries, and ordinary people, urging peace and reform. In 1376 she travelled to Avignon and urged Pope Gregory XI to return the papacy to Rome, which he did.",
                "Her Dialogue, dictated in ecstasy, is a conversation between the soul and God. She died in Rome at thirty-three, worn out by labor for the Church during the Great Schism. Paul VI declared her a Doctor of the Church in 1970, among the first women so named."
            ],
            habits: [
                "Making an “inner cell” of self-knowledge wherever she was",
                "Candid speech to the powerful, offered with love",
                "Nursing the sick no one else would touch",
                "Frequent reception of Communion at a time when that was rare"
            ],
            virtueIDs: ["virtue.charity", "virtue.truthfulness", "virtue.fortitude", "virtue.humility"],
            keyWorks: [
                SaintWork(title: "The Dialogue", note: "The soul’s conversation with God."),
                SaintWork(title: "Her letters", note: "Nearly four hundred survive."),
                SaintWork(title: "The return of the papacy to Rome", note: "1377.")
            ],
            quote: SaintQuote(text: "Be who God meant you to be and you will set fire to the world.", source: "Attributed, from her letters"),
            prayer: SaintPrayer(title: "A prayer with Saint Catherine", text: "Saint Catherine, you spoke truth to popes and nursed the dying. Pray for the Church in every time of division, and give me courage to say what is true, with love. Amen.", provenance: .writtenForVia),
            practice: SuggestedPractice(title: "Say the true thing kindly", detail: "One honest word you have been avoiding", category: .charity),
            reflection: "Where am I being asked to become more fully who God made me?",
            patronage: ["Italy", "Europe", "Nurses", "Against fire"],
            symbolName: "flame"
        ),
        SaintProfile(
            id: "saint.anthonyOfPadua",
            name: "Saint Anthony of Padua",
            epithet: "The hammer of the heretics, and the finder of what is lost",
            lifespan: "1195–1231",
            place: "Lisbon, Morocco, Italy, Padua",
            group: .doctors,
            celebrationIDs: ["sanctoral.anthonyOfPadua"],
            story: [
                "Born Fernando in Lisbon, he became an Augustinian canon and a keen student of Scripture. When the relics of five Franciscan friars martyred in Morocco were brought through Portugal, he was so moved that he joined the Franciscans, took the name Anthony, and sailed for Morocco to be a martyr himself.",
                "He fell ill and was sent home, but storms drove his ship to Sicily. He lived in obscurity in a hermitage until, at an ordination, he was told without warning to preach — and astonished everyone. Saint Francis himself asked him to teach theology to the friars.",
                "He preached across Italy and southern France with such force that crowds filled the piazzas, and he spent his last years in Padua, defending the poor against usurers. He died at thirty-six and was canonized within a year. Pius XII named him a Doctor of the Church."
            ],
            habits: [
                "Deep, memorized knowledge of Scripture",
                "Preaching to whoever would listen",
                "Defending debtors and the poor"
            ],
            virtueIDs: ["virtue.humility", "virtue.charity", "virtue.studiousness"],
            keyWorks: [
                SaintWork(title: "His Sermons", note: "Written for preachers, rich in Scripture."),
                SaintWork(title: "Saint Anthony’s Bread", note: "Alms for the poor given in his name.")
            ],
            quote: SaintQuote(text: "Actions speak louder than words; let your words teach and your actions speak.", source: "Attributed, from his sermons"),
            prayer: SaintPrayer(title: "A prayer with Saint Anthony", text: "Saint Anthony, you were hidden until you were needed, and you gave your preaching to the poor. Help me find what I have lost — above all the love I had at first — and teach me to give bread to the hungry. Amen.", provenance: .writtenForVia),
            practice: SuggestedPractice(title: "Saint Anthony’s Bread", detail: "Give alms for food to someone in need", category: .charity),
            reflection: "What have I lost — a habit of prayer, a friendship — that I could ask God to help me find?",
            patronage: ["Lost things", "The poor", "Portugal"],
            symbolName: "magnifyingglass"
        ),
        SaintProfile(
            id: "saint.thereseOfLisieux",
            name: "Saint Thérèse of Lisieux",
            epithet: "The Little Way",
            lifespan: "1873–1897",
            place: "Alençon and Lisieux, France",
            group: .doctors,
            celebrationIDs: ["sanctoral.thereseOfLisieux"],
            story: [
                "Thérèse Martin was the youngest of five surviving daughters of Louis and Zélie Martin, both now canonized. Her mother died when she was four. She was a sensitive child, given to tears, until a Christmas Eve at fourteen when, she said, Jesus changed her heart in an instant.",
                "She longed to enter the Carmel at Lisieux, where two of her sisters already were, and at fifteen, after appealing to the bishop and even to the Pope, she was admitted. There she lived nine hidden years of ordinary convent life — laundry, sacristy, community quarrels — and discovered what she called her “little way”: not great deeds, but small acts done with great love, trusting God as a child trusts a father.",
                "She died of tuberculosis at twenty-four, after a long darkness of faith. Her autobiography, Story of a Soul, became one of the most widely read spiritual books of the modern age. She was named co-patron of the missions in 1927 and a Doctor of the Church in 1997."
            ],
            habits: [
                "Offering small sacrifices no one noticed",
                "Smiling at the sister she found most difficult",
                "Praying for one particular sinner, and for missionaries by name",
                "Trusting God in darkness"
            ],
            virtueIDs: ["virtue.humility", "virtue.charity", "virtue.hope", "virtue.patience"],
            keyWorks: [
                SaintWork(title: "Story of a Soul", note: "Written under obedience; published after her death."),
                SaintWork(title: "The Little Way", note: "Holiness through small acts of love and trust.")
            ],
            quote: SaintQuote(text: "My vocation is love!", source: "Story of a Soul, Manuscript B"),
            prayer: SaintPrayer(title: "A prayer with Saint Thérèse", text: "Saint Thérèse, little flower of Jesus, you found heaven in small things done with love. Pray that I may not wait for great opportunities, but love well in the one in front of me. Amen.", provenance: .writtenForVia),
            practice: SuggestedPractice(title: "One small act of love", detail: "Do it without seeking recognition", category: .charity),
            reflection: "Which small, unseen moment today could become an act of love?",
            patronage: ["Missions", "Florists", "France", "The sick"],
            symbolName: "camera.macro"
        ),
        SaintProfile(
            id: "saint.teresaOfAvila",
            name: "Saint Teresa of Jesus (Ávila)",
            epithet: "God alone suffices",
            lifespan: "1515–1582",
            place: "Ávila and the cities of Spain",
            group: .doctors,
            celebrationIDs: ["sanctoral.teresaOfAvila"],
            story: [
                "Teresa de Ahumada entered the Carmelite Convent of the Incarnation in Ávila at twenty. For nearly two decades she lived a divided life, genuinely religious but drawn to conversation and comfort, and found prayer a struggle. In her late thirties, before an image of the wounded Christ, she was converted to a wholehearted life of prayer.",
                "She came to believe that the Carmelites needed to return to a simpler, poorer, more prayerful life. Against fierce opposition, she founded the reformed convent of Saint Joseph in Ávila in 1562 and went on to found more than a dozen others across Spain, travelling by cart over rough roads in all weathers, with humor and stubbornness. With Saint John of the Cross she extended the reform to the friars.",
                "Her books on prayer, written for her sisters, remain classics: The Way of Perfection and The Interior Castle, which describes the soul as a castle of many rooms with God at the center. In 1970 she became the first woman named a Doctor of the Church."
            ],
            habits: [
                "Mental prayer daily, which she called friendship with God",
                "Humor in hardship",
                "Writing honestly about her own failures in prayer",
                "Practical attention to her sisters’ health and rest"
            ],
            virtueIDs: ["virtue.perseverance", "virtue.magnanimity", "virtue.humility", "virtue.fortitude"],
            keyWorks: [
                SaintWork(title: "The Interior Castle", note: "The seven dwelling places of the soul."),
                SaintWork(title: "The Way of Perfection", note: "A teaching on prayer built on the Our Father."),
                SaintWork(title: "The Discalced Carmelite reform", note: "Seventeen foundations in her lifetime.")
            ],
            quote: SaintQuote(text: "Mental prayer is nothing else than a close sharing between friends; it means taking time frequently to be alone with him who we know loves us.", source: "The Book of Her Life, 8"),
            prayer: SaintPrayer(title: "Let nothing disturb you", text: "Let nothing disturb you,\nlet nothing frighten you.\nAll things pass away;\nGod never changes.\nPatience obtains all things.\nWhoever has God lacks nothing.\nGod alone suffices.", provenance: .ownWords),
            practice: SuggestedPractice(title: "Ten minutes as with a friend", detail: "Speak to Christ simply, as to someone who loves you", category: .prayer),
            reflection: "If prayer is friendship, what kind of friend have I been to God this week?",
            patronage: ["Spain", "Headache sufferers", "People in religious orders"],
            symbolName: "building.columns"
        ),
        SaintProfile(
            id: "saint.johnOfTheCross",
            name: "Saint John of the Cross",
            epithet: "The dark night",
            lifespan: "1542–1591",
            place: "Castile and Andalusia, Spain",
            group: .doctors,
            celebrationIDs: ["sanctoral.johnOfTheCross"],
            story: [
                "Juan de Yepes grew up in poverty after his father’s early death and worked in a hospital as a boy. He joined the Carmelites and was about to leave for a stricter order when he met Teresa of Ávila, who persuaded him to help her reform the friars.",
                "The reform was resisted. In 1577 friars opposed to it kidnapped John and imprisoned him in a tiny cell in Toledo for nine months, beating him regularly. In that darkness he composed some of the finest poetry in the Spanish language, including much of the Spiritual Canticle. He escaped at night by lowering himself from a window on a rope of torn blankets.",
                "He later served as prior and spiritual director, wrote commentaries on his poems — The Ascent of Mount Carmel and The Dark Night — and died after harsh treatment from a superior, forgiving him. He teaches that God can lead a soul through darkness, stripping away lesser attachments, into union with him."
            ],
            habits: [
                "Long hours of contemplative prayer, often outdoors",
                "Detachment from comforts, even spiritual ones",
                "Gentle spiritual direction of others",
                "Forgiving those who mistreated him"
            ],
            virtueIDs: ["virtue.hope", "virtue.temperance", "virtue.patience", "virtue.meekness"],
            keyWorks: [
                SaintWork(title: "The Dark Night", note: "The soul’s purification on the way to God."),
                SaintWork(title: "The Spiritual Canticle", note: "Composed largely in his Toledo prison."),
                SaintWork(title: "The Ascent of Mount Carmel", note: "On the active purification of the senses and spirit.")
            ],
            quote: SaintQuote(text: "In the evening of life, we will be judged on love alone.", source: "Sayings of Light and Love, 64"),
            prayer: SaintPrayer(title: "A prayer in darkness", text: "Saint John of the Cross, you found God in a prison cell and sang of him in the dark. Pray for all who cannot feel God’s presence, and teach me to trust the night. Amen.", provenance: .writtenForVia),
            practice: SuggestedPractice(title: "Five minutes of silence", detail: "No words, no music — simply present to God", category: .prayer),
            reflection: "What attachment, even a good one, might God be asking me to loosen?",
            patronage: ["Mystics", "Poets", "Contemplatives"],
            symbolName: "moon.stars"
        )
    ]

    // MARK: Founders, monks, and pastors

    private static let founders: [SaintProfile] = [
        SaintProfile(
            id: "saint.anthonyAbbot",
            name: "Saint Anthony the Abbot",
            epithet: "Father of monks",
            lifespan: "c. 251–356",
            place: "The Egyptian desert",
            group: .founders,
            celebrationIDs: ["sanctoral.anthonyAbbot"],
            story: [
                "Anthony was a young Egyptian Christian, orphaned at about twenty, with a younger sister to care for. In church one day he heard the Gospel: “If you wish to be perfect, go, sell what you have and give to the poor.” He took it as spoken to him. He provided for his sister, gave the rest away, and went to live alone, at first near his village and then deep in the desert.",
                "For decades he lived in prayer, fasting, and manual work, wrestling with temptation. Others came to learn from him, and colonies of hermits grew up around him. He left the desert twice: to strengthen Christians during persecution, and to support Athanasius against the Arians.",
                "He lived, it is said, to about a hundred and five. Athanasius’ Life of Anthony made his way of life known across the Christian world, and it was reading of Anthony that helped bring Augustine to conversion."
            ],
            habits: [
                "Manual work — weaving mats — alongside prayer",
                "Simple food, taken once a day",
                "Memorizing Scripture so that his memory served as his books",
                "Receiving visitors with patience and good humor"
            ],
            virtueIDs: ["virtue.temperance", "virtue.humility", "virtue.perseverance"],
            keyWorks: [
                SaintWork(title: "The first communities of desert monks", note: "The roots of Christian monasticism."),
                SaintWork(title: "The Life of Anthony", note: "Written by Saint Athanasius.")
            ],
            quote: SaintQuote(text: "I saw the snares that the enemy spreads over the world and I said, groaning, “What can get through from such snares?” Then I heard a voice saying to me, “Humility.”", source: "Sayings of the Desert Fathers"),
            prayer: SaintPrayer(title: "A prayer with Saint Anthony", text: "Saint Anthony, you heard the Gospel and did it. Pray that I may hear one word of Christ today as spoken to me, and let go of what keeps me from following. Amen.", provenance: .writtenForVia),
            practice: SuggestedPractice(title: "Give one thing away", detail: "Something you own but do not need", category: .temperance),
            reflection: "Which word of the Gospel have I heard so often that I no longer hear it as spoken to me?",
            patronage: ["Monks", "Gravediggers", "Animals"],
            symbolName: "sun.dust"
        ),
        SaintProfile(
            id: "saint.benedict",
            name: "Saint Benedict of Nursia",
            epithet: "Pray and work",
            lifespan: "c. 480–547",
            place: "Nursia, Subiaco, Monte Cassino",
            group: .founders,
            celebrationIDs: ["sanctoral.benedict"],
            story: [
                "Benedict was sent from Nursia to study in Rome, where, disgusted by the city’s corruption, he left for the hills and lived as a hermit in a cave at Subiaco. Monks nearby asked him to be their abbot; his discipline was too much for them and they tried to poison him. He left, and gradually founded a dozen small monasteries.",
                "Around 529 he went to Monte Cassino and founded the monastery where he wrote his Rule — a short, humane guide to community life built on prayer, work, study, hospitality, and stability. “Listen,” it begins.",
                "His sister Scholastica founded a community of nuns nearby. The Rule spread across Europe, and Benedictine monasteries preserved learning, farming, and the liturgy through centuries of disorder. Paul VI named him Patron of Europe in 1964."
            ],
            habits: [
                "Praying the hours of the Divine Office, day and night",
                "Daily manual work",
                "Lectio divina — slow, prayerful reading of Scripture",
                "Receiving every guest as Christ"
            ],
            virtueIDs: ["virtue.obedience", "virtue.humility", "virtue.diligence", "virtue.religion"],
            keyWorks: [
                SaintWork(title: "The Rule of Saint Benedict", note: "Still followed by Benedictines, Cistercians, and Trappists."),
                SaintWork(title: "Monte Cassino", note: "The monastery he founded around 529.")
            ],
            quote: SaintQuote(text: "Listen carefully, my child, to the master’s instructions, and attend to them with the ear of your heart.", source: "Rule of Saint Benedict, Prologue"),
            prayer: SaintPrayer(title: "A prayer for wisdom", text: "Gracious and holy Father, give us the wisdom to discover you, the intelligence to understand you, the diligence to seek you, the patience to wait for you, eyes to behold you, a heart to meditate upon you, and a life to proclaim you; through the power of the Spirit of Jesus Christ our Lord. Amen.", provenance: .attributed),
            practice: SuggestedPractice(title: "Welcome a guest as Christ", detail: "Give someone your full, unhurried attention", category: .charity),
            reflection: "What would a rule of life look like for me — not stricter, but more ordered?",
            patronage: ["Europe", "Monks", "Students", "Farmers"],
            symbolName: "bell"
        ),
        SaintProfile(
            id: "saint.dominic",
            name: "Saint Dominic",
            epithet: "To praise, to bless, to preach",
            lifespan: "1170–1221",
            place: "Castile, Languedoc, Bologna",
            group: .founders,
            celebrationIDs: ["sanctoral.dominic"],
            story: [
                "Dominic de Guzmán was a Castilian priest and canon. As a student during a famine, he sold his precious annotated books to feed the poor, saying he would not study on dead skins while living men starved.",
                "Travelling through southern France with his bishop, he met the Albigensians, whose leaders lived austerely while the Church’s representatives arrived with fine horses. Dominic concluded that the Gospel had to be preached by men who lived it: poor, on foot, and well educated. He spent years preaching there in poverty and founded a community of women converts at Prouille.",
                "In 1216 the Pope approved his Order of Preachers. Dominic sent his friars to the university cities — Paris, Bologna — so that they would study and teach. He died in Bologna. The Rosary has long been associated with him and his order."
            ],
            habits: [
                "Speaking only with God or of God, his brothers said",
                "Nights of prayer in the church, with his own distinctive gestures",
                "Study as a form of charity",
                "Walking barefoot between towns, singing"
            ],
            virtueIDs: ["virtue.charity", "virtue.studiousness", "virtue.religion"],
            keyWorks: [
                SaintWork(title: "The Order of Preachers", note: "The Dominicans, approved in 1216."),
                SaintWork(title: "The Nine Ways of Prayer", note: "Recorded by his brothers after his death.")
            ],
            quote: SaintQuote(text: "Do not weep, for I shall be more useful to you after my death, and I shall help you then more effectively than during my life.", source: "His dying words, recorded by Jordan of Saxony"),
            prayer: SaintPrayer(title: "A prayer with Saint Dominic", text: "Saint Dominic, you sold your books to feed the hungry and walked singing to preach. Pray that I may study the truth for the sake of others, and share it with joy. Amen.", provenance: .writtenForVia),
            practice: SuggestedPractice(title: "A decade of the Rosary", detail: "Prayed slowly, with the Dominicans", category: .prayer),
            reflection: "What do I know of the faith that I have never shared with anyone?",
            patronage: ["Astronomers", "Preachers", "The Dominican Republic"],
            symbolName: "star.circle"
        ),
        SaintProfile(
            id: "saint.francisOfAssisi",
            name: "Saint Francis of Assisi",
            epithet: "Lady Poverty and Brother Sun",
            lifespan: "1181/82–1226",
            place: "Assisi and Umbria",
            group: .founders,
            celebrationIDs: ["sanctoral.francisOfAssisi"],
            story: [
                "Francis was the son of a wealthy cloth merchant, a cheerful leader of Assisi’s young men, who dreamed of knighthood. After a year as a prisoner of war and a long illness, he began to change. He embraced a leper he had always found repulsive, and found the bitterness turned to sweetness.",
                "Praying in the ruined chapel of San Damiano, he heard the crucifix say, “Francis, go and repair my house.” He began by rebuilding the chapel stone by stone, selling his father’s cloth to pay for it. When his father took him to the bishop, Francis returned even his clothes and declared that from then on he would say only “Our Father who art in heaven.”",
                "Companions joined him, living in radical poverty and preaching penance and peace. Pope Innocent III approved their way of life in 1209 or 1210. With Clare he founded the Poor Clares. He went to Egypt during the Crusade to speak with the Sultan, created the first Christmas crèche at Greccio, and received the stigmata on Mount La Verna two years before his death."
            ],
            habits: [
                "Joyful poverty — owning nothing, in common or alone",
                "Praising God through creation",
                "Care for lepers and the outcast",
                "Retreats into solitude between seasons of preaching"
            ],
            virtueIDs: ["virtue.humility", "virtue.generosity", "virtue.charity", "virtue.meekness"],
            keyWorks: [
                SaintWork(title: "The Canticle of the Creatures", note: "One of the first poems in the Italian language."),
                SaintWork(title: "The Franciscan Order", note: "The Friars Minor, the Poor Clares, and the Third Order."),
                SaintWork(title: "The crèche at Greccio", note: "Christmas, 1223.")
            ],
            quote: SaintQuote(text: "Praised be you, my Lord, with all your creatures, especially Sir Brother Sun, who is the day and through whom you give us light.", source: "The Canticle of the Creatures"),
            prayer: SaintPrayer(title: "From the Canticle of the Creatures", text: "Most High, all-powerful, good Lord, yours are the praises, the glory, and the honor, and all blessing. Praised be you, my Lord, with all your creatures, especially Sir Brother Sun. Praised be you, my Lord, through Sister Moon and the stars. Praised be you, my Lord, through our Sister Mother Earth, who sustains and governs us. Praise and bless my Lord, and give him thanks, and serve him with great humility.", provenance: .ownWords),
            practice: SuggestedPractice(title: "Praise God outdoors", detail: "Ten minutes noticing creation and giving thanks", category: .prayer),
            reflection: "What do I own that owns me?",
            patronage: ["Italy", "Animals", "Ecology", "Merchants"],
            symbolName: "leaf"
        ),
        SaintProfile(
            id: "saint.ignatiusLoyola",
            name: "Saint Ignatius of Loyola",
            epithet: "For the greater glory of God",
            lifespan: "1491–1556",
            place: "Loyola, Manresa, Paris, Rome",
            group: .founders,
            celebrationIDs: ["sanctoral.ignatiusLoyola"],
            story: [
                "Íñigo López de Loyola was a Basque nobleman and soldier, vain and brave. In 1521 a cannonball shattered his leg at the siege of Pamplona. During a long convalescence he asked for romances to read; the only books in the house were a life of Christ and lives of the saints. He noticed that daydreams of glory left him empty, while thoughts of following Christ left him at peace — the beginning of what he would call the discernment of spirits.",
                "He hung up his sword before an image of Our Lady at Montserrat and spent most of a year in prayer and penance at Manresa, where he began writing down the Spiritual Exercises. Then, in his thirties, he went back to school — finally to the University of Paris, where he gathered companions including Francis Xavier and Peter Faber.",
                "In 1540 the Pope approved their Society of Jesus. Ignatius spent his last fifteen years in Rome directing it by letter as it grew to a thousand members, founding schools and sending missionaries across the world."
            ],
            habits: [
                "The daily Examen, twice a day",
                "Noticing consolation and desolation, and deciding accordingly",
                "Imaginative prayer with the Gospels",
                "Finding God in all things"
            ],
            virtueIDs: ["virtue.prudence", "virtue.obedience", "virtue.magnanimity", "virtue.humility"],
            keyWorks: [
                SaintWork(title: "The Spiritual Exercises", note: "A month-long retreat still given around the world."),
                SaintWork(title: "The Society of Jesus", note: "The Jesuits, approved in 1540."),
                SaintWork(title: "The daily Examen", note: "Via’s guided Examen follows his pattern.")
            ],
            quote: SaintQuote(text: "Ad maiorem Dei gloriam — for the greater glory of God.", source: "The motto of the Society of Jesus"),
            prayer: SaintPrayer(title: "Suscipe", text: "Take, Lord, and receive all my liberty, my memory, my understanding, and my entire will, all I have and call my own. You have given all to me. To you, Lord, I return it. Everything is yours; do with it what you will. Give me only your love and your grace; that is enough for me.", provenance: .ownWords),
            practice: SuggestedPractice(title: "Pray the Examen tonight", detail: "Five movements, ten minutes", category: .prayer),
            reflection: "When today did I feel most alive and close to God, and when least?",
            patronage: ["Soldiers", "Retreats", "The Society of Jesus"],
            symbolName: "shield"
        ),
        SaintProfile(
            id: "saint.vincentDePaul",
            name: "Saint Vincent de Paul",
            epithet: "Love is inventive",
            lifespan: "1581–1660",
            place: "Gascony and Paris",
            group: .founders,
            celebrationIDs: ["sanctoral.vincentDePaul"],
            story: [
                "Vincent was a peasant’s son who became a priest partly to escape poverty and spent his early ministry seeking a comfortable living. A turning point came in 1617, when he heard the confession of a dying peasant who had never been able to confess honestly to his own parish priest; Vincent saw how spiritually neglected the rural poor were. Soon after, in a parish near Lyon, he organized women to care for a sick family in a way that would last.",
                "From then on he gave himself to the poor. With Louise de Marillac he founded the Daughters of Charity, women who would serve the poor in their homes and the streets rather than in a cloister — “their convent the houses of the sick, their cloister the streets of the city.” He founded the Congregation of the Mission to preach to the rural poor and form good priests.",
                "He organized relief for war-ravaged provinces, cared for galley slaves and foundlings, and persuaded the wealthy of Paris to give. Two centuries later Frédéric Ozanam named his Society of St. Vincent de Paul after him."
            ],
            habits: [
                "Organizing charity so that it would last beyond the first enthusiasm",
                "Seeing Christ in the poor — “they are our masters”",
                "Patience and gentleness, learned by struggle against a quick temper"
            ],
            virtueIDs: ["virtue.charity", "virtue.mercy", "virtue.prudence", "virtue.meekness"],
            keyWorks: [
                SaintWork(title: "The Daughters of Charity", note: "Founded with Saint Louise de Marillac, 1633."),
                SaintWork(title: "The Congregation of the Mission", note: "The Vincentians, founded 1625."),
                SaintWork(title: "The Ladies of Charity", note: "Laywomen organized to serve the sick poor.")
            ],
            quote: SaintQuote(text: "Love is inventive, even to infinity.", source: "Attributed, from his conferences"),
            prayer: SaintPrayer(title: "A prayer with Saint Vincent", text: "Saint Vincent de Paul, you saw Christ in the poor and organized love so that it would last. Pray that my charity may be practical, faithful, and humble. Amen.", provenance: .writtenForVia),
            practice: SuggestedPractice(title: "Serve in person", detail: "Help at a pantry, shelter, or home visit", category: .service),
            reflection: "Is my charity something I do occasionally, or something I have organized my life around?",
            patronage: ["Charitable societies", "Hospitals", "Prisoners"],
            symbolName: "hands.sparkles"
        ),
        SaintProfile(
            id: "saint.johnBosco",
            name: "Saint John Bosco",
            epithet: "Father and teacher of the young",
            lifespan: "1815–1888",
            place: "Piedmont and Turin",
            group: .founders,
            celebrationIDs: ["sanctoral.johnBosco"],
            story: [
                "John Bosco grew up poor on a farm in Piedmont; his father died when he was two. As a boy he learned juggling and acrobatics to draw other children, and then repeated the Sunday sermon to them. He became a priest in 1841 in Turin, a city filling with boys who had come from the countryside to find work and found only streets and prisons.",
                "He gathered them on Sundays in what he called an oratory — a place of prayer, games, school, and friendship — and eventually gave them a home, workshops, and trades. His method of education rested on “reason, religion, and loving-kindness,” prevention rather than punishment.",
                "In 1859 he founded the Salesians, named for Saint Francis de Sales, and with Saint Mary Mazzarello the Salesian Sisters. At his death there were Salesian houses across Europe and South America. Salesian Missions, in Via’s mission directory, carries on his work."
            ],
            habits: [
                "Being present on the playground, not only in the chapel",
                "Cheerfulness as a duty",
                "Frequent confession and Communion, and teaching the young to love them",
                "Trust in Providence when money ran out"
            ],
            virtueIDs: ["virtue.kindness", "virtue.patience", "virtue.hope", "virtue.charity"],
            keyWorks: [
                SaintWork(title: "The Oratory of Valdocco", note: "His home and school for boys in Turin."),
                SaintWork(title: "The Salesians of Don Bosco", note: "Founded 1859."),
                SaintWork(title: "The Preventive System", note: "Education through reason, religion, and kindness.")
            ],
            quote: SaintQuote(text: "Run, jump, shout, but do not sin.", source: "Attributed, to his boys"),
            prayer: SaintPrayer(title: "A prayer with Saint John Bosco", text: "Saint John Bosco, friend of the young, pray for every child without a home or a hope. Make me cheerful, patient, and present to the young people in my life. Amen.", provenance: .writtenForVia),
            practice: SuggestedPractice(title: "Time with a young person", detail: "Play, listen, or help with homework", category: .service),
            reflection: "Which young person in my life needs my presence more than my advice?",
            patronage: ["Young people", "Apprentices", "Editors"],
            symbolName: "figure.and.child.holdinghands"
        ),
        SaintProfile(
            id: "saint.nicholas",
            name: "Saint Nicholas of Myra",
            epithet: "The secret giver",
            lifespan: "d. c. 343",
            place: "Myra, in Lycia (modern Turkey)",
            group: .founders,
            celebrationIDs: ["sanctoral.nicholas"],
            story: [
                "Nicholas was bishop of Myra in the fourth century. Few facts of his life are certain, but his cult is among the most widespread in Christendom, East and West, and the stories told of him all point the same way: toward generosity given quietly.",
                "The best known tells of a poor man with three daughters who could not afford their dowries and feared he would have to sell them. Three nights in a row, the story goes, Nicholas tossed a bag of gold through the window so that no one would know the gift was his.",
                "He is said to have suffered imprisonment under Diocletian and to have defended the faith of Nicaea. His relics were taken to Bari in Italy in 1087. From his feast, with its secret gifts, came Sinterklaas and, at length, Santa Claus."
            ],
            habits: [
                "Giving secretly",
                "Defending the innocent",
                "Pastoral care for sailors and travellers"
            ],
            virtueIDs: ["virtue.generosity", "virtue.justice", "virtue.kindness"],
            keyWorks: [
                SaintWork(title: "The three dowries", note: "The gift that made him patron of secret giving."),
                SaintWork(title: "The Basilica of Saint Nicholas, Bari", note: "Where his relics have rested since 1087.")
            ],
            quote: nil,
            prayer: SaintPrayer(title: "A prayer with Saint Nicholas", text: "Saint Nicholas, you gave in secret so that the poor might keep their dignity. Pray for children and travellers, and teach me to give without being seen. Amen.", provenance: .writtenForVia),
            practice: SuggestedPractice(title: "A secret gift", detail: "Give something no one can trace to you", category: .charity),
            reflection: "When I give, how much do I want to be thanked?",
            patronage: ["Children", "Sailors", "Russia", "Greece"],
            symbolName: "gift"
        )
    ]

    // MARK: The holy angels

    private static let angels: [SaintProfile] = [
        SaintProfile(
            id: "saint.archangels",
            name: "Saints Michael, Gabriel, and Raphael",
            epithet: "Who is like God?",
            lifespan: "Created spirits",
            place: "Before the throne of God",
            group: .angels,
            celebrationIDs: ["sanctoral.archangels"],
            story: [
                "Angels are spiritual, personal, and immortal creatures who serve God as messengers. The Church names three archangels from Scripture, and keeps them together on one feast.",
                "Michael, whose name asks “Who is like God?”, appears in Daniel as the protector of God’s people and in Revelation leading the battle against the dragon. Gabriel, “God is my strength,” brings Daniel understanding, announces to Zechariah the birth of John the Baptist, and greets Mary at the Annunciation. Raphael, “God heals,” accompanies young Tobias on his journey in the Book of Tobit, heals his father’s blindness, and reveals himself only at the end.",
                "Together they show three ways God cares for us through his angels: defense against evil, the announcement of his word, and companionship and healing on the road."
            ],
            habits: [
                "Constant adoration of God",
                "Swift obedience to his commands",
                "Service of human beings for God’s sake"
            ],
            virtueIDs: ["virtue.religion", "virtue.obedience", "virtue.fortitude"],
            keyWorks: [
                SaintWork(title: "Michael’s victory", note: "Revelation 12:7–9."),
                SaintWork(title: "Gabriel’s Annunciation", note: "Luke 1:26–38."),
                SaintWork(title: "Raphael and Tobias", note: "The Book of Tobit.")
            ],
            quote: SaintQuote(text: "I am Raphael, one of the seven angels who stand ready and enter before the glory of the Lord.", source: "Tobit 12:15"),
            prayer: SaintPrayer(title: "Prayer to Saint Michael", text: "Saint Michael the Archangel, defend us in battle. Be our protection against the wickedness and snares of the devil.", provenance: .tradition, libraryPrayerID: "prayer.st-michael"),
            practice: SuggestedPractice(title: "Pray the Saint Michael prayer", detail: "Once, for someone who is struggling", category: .prayer),
            reflection: "Where do I need God’s defense, his word, or his healing today?",
            patronage: ["Police and soldiers (Michael)", "Messengers (Gabriel)", "Travellers and the sick (Raphael)"],
            symbolName: "shield.lefthalf.filled"
        ),
        SaintProfile(
            id: "saint.guardianAngels",
            name: "The Holy Guardian Angels",
            epithet: "Beside each believer",
            lifespan: "Created spirits",
            place: "At our side",
            group: .angels,
            celebrationIDs: ["sanctoral.guardianAngels"],
            story: [
                "From its beginning until death, the Catechism teaches, human life is surrounded by the watchful care and intercession of angels. Jesus warned against despising the little ones, “for their angels in heaven always look upon the face of my heavenly Father.”",
                "Saint Basil wrote that beside each believer stands an angel as protector and shepherd leading him to life. Christian tradition has always understood this personally: each of us has a guardian.",
                "The memorial was extended to the whole Church in 1670. It is a day for gratitude for unseen help, and for the simple prayer many Catholics learned as children."
            ],
            habits: [
                "Watching over those in their care",
                "Constantly beholding the face of God"
            ],
            virtueIDs: ["virtue.gratitude", "virtue.religion"],
            keyWorks: [
                SaintWork(title: "The angels of the little ones", note: "Matthew 18:10.")
            ],
            quote: SaintQuote(text: "Beside each believer stands an angel as protector and shepherd leading him to life.", source: "Saint Basil, quoted in CCC 336"),
            prayer: SaintPrayer(title: "Prayer to one’s guardian angel", text: "Angel of God, my guardian dear, to whom God’s love commits me here, ever this day be at my side, to light and guard, to rule and guide. Amen.", provenance: .tradition, libraryPrayerID: "prayer.guardian-angel"),
            practice: SuggestedPractice(title: "Thank God for unseen help", detail: "Name one rescue you did not arrange", category: .prayer),
            reflection: "When have I been protected without knowing it at the time?",
            patronage: ["Children", "Travellers"],
            symbolName: "sparkles"
        )
    ]
}
