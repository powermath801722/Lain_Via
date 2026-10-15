//
//  FoundationsStudy.swift
//  Lain_Via_Catholic_App_Design_2026
//
//  Study notes for Formation 01 (Prayer) and 02 (Scripture). See `StudyNotes`.
//

import Foundation

nonisolated enum PrayerStudy {

    static let introduction = [
        "“For me, prayer is a surge of the heart; it is a simple look turned toward heaven, it is a cry of recognition and of love, embracing both trial and joy.” So St. Thérèse of Lisieux, whom the Catechism quotes to open its treatment of prayer. St. John Damascene’s classic definition is shorter: prayer is the raising of one’s mind and heart to God, or the requesting of good things from God.",
        "Prayer begins not with us but with God. “If you knew the gift of God!” Jesus said to the woman at the well. The wonder of prayer is revealed beside the well where we come seeking water: there, Christ comes to meet every human being. He thirsts that we may thirst for him.",
        "Prayer is a covenant relationship and a communion. It is the life of the new heart, and it ought to animate us at every moment — yet we forget him who is our life and our all. That is why the Church proposes rhythms of prayer: morning and evening, grace at meals, the Liturgy of the Hours, and Sunday, centered on the Eucharist."
    ]

    static let introductionCitation = "CCC 2558–2565, 2697–2699"

    static let forms: [StudySection] = [
        StudySection(title: "Blessing and adoration", paragraphs: ["Blessing is the response of the heart to God’s gifts: because God blesses, we bless him in return. Adoration is the first attitude of the creature before the Creator — the humble acknowledgment that he is God."], citation: "CCC 2626–2628"),
        StudySection(title: "Petition", paragraphs: ["By asking, we express our relationship with God: we are creatures, sinners, and children. The first movement of petition is asking forgiveness; then we ask for the coming of the Kingdom and for what we need to welcome it."], citation: "CCC 2629–2633"),
        StudySection(title: "Intercession", paragraphs: ["Intercession is a prayer of petition that leads us to pray as Jesus did — for others, including enemies. It is characteristic of a heart attuned to God’s mercy."], citation: "CCC 2634–2636"),
        StudySection(title: "Thanksgiving", paragraphs: ["Thanksgiving characterizes the prayer of the Church which, in celebrating the Eucharist, reveals and becomes more fully what she is. Every event and need can become an offering of thanksgiving."], citation: "CCC 2637–2638"),
        StudySection(title: "Praise", paragraphs: ["Praise is the form of prayer which recognizes most immediately that God is God. It lauds God for his own sake and gives him glory, quite beyond what he does, simply because he is."], citation: "CCC 2639–2643")
    ]

    static let expressions: [StudySection] = [
        StudySection(title: "Vocal prayer", paragraphs: ["Words, spoken or interior, which give body to the prayer of the heart. The Our Father is the model. Even vocal prayer becomes interior when we are aware of the One to whom we speak."], citation: "CCC 2700–2704"),
        StudySection(title: "Meditation", paragraphs: ["A quest of the mind seeking to understand the why and how of the Christian life. Scripture, the liturgical texts, the writings of the spiritual fathers, and the great book of creation all help. Meditation engages thought, imagination, emotion, and desire."], citation: "CCC 2705–2708"),
        StudySection(title: "Contemplative prayer", paragraphs: ["“A close sharing between friends; taking time frequently to be alone with him who we know loves us,” in St. Teresa of Avila’s words. Contemplation is a gaze of faith fixed on Jesus, a silent love."], citation: "CCC 2709–2719")
    ]

    static let battle: StudySection = StudySection(
        title: "The battle of prayer",
        paragraphs: [
            "Prayer is both a gift of grace and a determined response on our part. It always presupposes effort. The common difficulties are distraction and dryness. Distraction reveals what we are attached to; the remedy is to turn back to God humbly, again and again. Dryness belongs to contemplative prayer when the heart is separated from God and has no taste for thoughts, memories, and feelings — it is the moment of sheer faith.",
            "The greatest temptation is lack of faith, and then acedia — a form of depression due to lax ascetical practice. The answer is humble, trusting perseverance."
        ],
        citation: "CCC 2725–2745"
    )

    static let cards: [StudyCard] = [
        StudyCard(question: "What is St. John Damascene’s definition of prayer?", answer: "The raising of one’s mind and heart to God, or the requesting of good things from God.", citation: "CCC 2559"),
        StudyCard(question: "Name the five forms of prayer.", answer: "Blessing and adoration, petition, intercession, thanksgiving, and praise.", citation: "CCC 2626–2643"),
        StudyCard(question: "Name the three expressions of prayer.", answer: "Vocal prayer, meditation, and contemplative prayer.", citation: "CCC 2700–2719"),
        StudyCard(question: "What are the two common difficulties in prayer?", answer: "Distraction and dryness.", citation: "CCC 2729–2731")
    ]

    static let sources: [StudySource] = [.catechism, .sacrosanctumConcilium, .rosariumVirginisMariae]
}

nonisolated enum ScriptureStudy {

    static let introduction = [
        "In Sacred Scripture, the Church constantly finds her nourishment and her strength, for she welcomes it not as a human word, “but as what it really is, the word of God.” Through all the words of Scripture, God speaks only one single Word, his one Utterance in whom he expresses himself completely: Jesus Christ.",
        "God is the author of Sacred Scripture, and he chose human authors who made full use of their own faculties and powers. The books of Scripture firmly, faithfully, and without error teach that truth which God, for the sake of our salvation, wished to see confided to them.",
        "Scripture is read within the living Tradition of the whole Church and with attention to the unity of the whole of Scripture. Sacred Tradition and Sacred Scripture together form a single sacred deposit of the Word of God, entrusted to the Church."
    ]

    static let introductionCitation = "CCC 101–141 · Dei Verbum 9–13, 21–25"

    static let canon: StudySection = StudySection(
        title: "The canon",
        paragraphs: [
            "The Catholic Bible contains seventy-three books: forty-six in the Old Testament and twenty-seven in the New. The Old Testament includes seven books — Tobit, Judith, 1 and 2 Maccabees, Wisdom, Sirach, and Baruch — together with parts of Esther and Daniel, which some Protestant Bibles place separately or omit.",
            "The four Gospels occupy a central place, because Christ Jesus is their center. The Old Testament is indispensable: its books are divinely inspired and retain a permanent value."
        ],
        bullets: [
            "Pentateuch — Genesis to Deuteronomy",
            "Historical books — Joshua to 2 Maccabees",
            "Wisdom books — Job, Psalms, Proverbs, Ecclesiastes, Song of Songs, Wisdom, Sirach",
            "Prophets — Isaiah to Malachi",
            "Gospels — Matthew, Mark, Luke, John",
            "Acts of the Apostles",
            "Letters — Romans to Jude",
            "Revelation"
        ],
        citation: "CCC 120–130"
    )

    static let senses: [StudySection] = [
        StudySection(title: "The literal sense", paragraphs: ["The meaning conveyed by the words of Scripture and discovered by sound interpretation. All other senses are founded on it."], citation: "CCC 116"),
        StudySection(title: "The allegorical sense", paragraphs: ["We can acquire a more profound understanding of events by recognizing their significance in Christ: the crossing of the Red Sea is a sign of Christ’s victory and of Christian Baptism."], citation: "CCC 117"),
        StudySection(title: "The moral sense", paragraphs: ["The events reported in Scripture ought to lead us to act justly. They were written “for our instruction.”"], citation: "CCC 117"),
        StudySection(title: "The anagogical sense", paragraphs: ["We can view realities and events in terms of their eternal significance, leading us toward our true homeland: the Church on earth is a sign of the heavenly Jerusalem."], citation: "CCC 117")
    ]

    static let howToRead: [String] = [
        "Begin with a Gospel — Mark is the shortest; Luke is the most narrative.",
        "Pray to the Holy Spirit before reading.",
        "Read the Sunday readings ahead of Mass during the week.",
        "Use a Catholic edition with notes, such as the NABRE, RSV-2CE, or Jerusalem Bible.",
        "Read small passages slowly rather than long ones quickly.",
        "Ask what the text meant, then what it means for you today."
    ]

    static let cards: [StudyCard] = [
        StudyCard(question: "How many books are in the Catholic Bible?", answer: "Seventy-three: forty-six in the Old Testament and twenty-seven in the New.", citation: "CCC 120"),
        StudyCard(question: "Name the four senses of Scripture.", answer: "Literal, allegorical, moral, and anagogical.", citation: "CCC 115–118"),
        StudyCard(question: "Who is the author of Sacred Scripture?", answer: "God, who inspired human authors to write as true authors.", citation: "CCC 105–106"),
        StudyCard(question: "What forms the single sacred deposit of the Word of God?", answer: "Sacred Tradition and Sacred Scripture together.", citation: "CCC 97 · Dei Verbum 10")
    ]

    static let sources: [StudySource] = [.bible, .catechism, .deiVerbum]
}
