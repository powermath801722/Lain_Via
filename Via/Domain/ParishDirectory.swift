//
//  ParishDirectory.swift
//  Lain_Via_Catholic_App_Design_2026
//
//  The rules behind worldwide parish search, kept free of MapKit so they can be
//  tested.
//
//  Via does not ship a hand-made list of parishes. A list typed into the app
//  would be incomplete, out of date the day it shipped, and — worst of all —
//  plausible-looking text that nobody checked. Search instead asks Apple Maps
//  for real places, in the local language, and shows exactly what came back,
//  labelled with where it came from.
//

import CryptoKit
import Foundation

/// The kind of place a reader is searching within.
///
/// The scope changes how the place is described and how widely the search
/// spreads around it, so that "Bavaria" and "a village near Cork" both work.
nonisolated enum ParishSearchScope: String, CaseIterable, Identifiable, Sendable {
    case area
    case village
    case town
    case city
    case region

    var id: String { rawValue }

    var title: String {
        switch self {
        case .area: "Area"
        case .village: "Village"
        case .town: "Town"
        case .city: "City"
        case .region: "Region"
        }
    }

    var prompt: String {
        switch self {
        case .area: "Neighborhood, postcode, or landmark"
        case .village: "Village name, e.g. Knock, Ireland"
        case .town: "Town name, e.g. Assisi"
        case .city: "City, e.g. Manila or Chicago"
        case .region: "State, province, or region, e.g. Bavaria"
        }
    }

    /// Search radius around the place, in meters.
    ///
    /// Apple Maps treats the region as a hint, so these are deliberately
    /// generous: a village search should still find the parish in the next one.
    var radiusMeters: Double {
        switch self {
        case .area: 4_000
        case .village: 12_000
        case .town: 15_000
        case .city: 25_000
        case .region: 150_000
        }
    }
}

/// Builds the search phrases sent to Apple Maps for a country.
///
/// Searching only in English misses most of the Catholic world, where a parish
/// is listed as an iglesia, église, chiesa, Kirche, igreja, or kościół.
nonisolated enum ParishQueryTerms {

    static let base = ["Catholic church", "Catholic parish"]

    /// Local-language phrases keyed by ISO 3166-1 alpha-2 country code.
    static let local: [String: [String]] = {
        let spanish = ["iglesia católica", "parroquia"]
        let french = ["église catholique", "paroisse"]
        let portuguese = ["igreja católica", "paróquia"]
        let german = ["katholische Kirche", "Pfarrei"]
        let italian = ["chiesa cattolica", "parrocchia"]

        var table: [String: [String]] = [:]
        for code in ["ES", "MX", "AR", "CO", "PE", "CL", "VE", "EC", "GT", "CU", "BO", "DO", "HN", "PY", "SV", "NI", "CR", "PA", "UY", "PR", "GQ"] {
            table[code] = spanish
        }
        for code in ["FR", "BE", "LU", "MC", "CI", "SN", "CM", "CD", "CG", "BJ", "TG", "BF", "ML", "NE", "GA", "MG", "HT", "BI", "RW"] {
            table[code] = french
        }
        for code in ["BR", "PT", "AO", "MZ", "CV", "GW", "ST", "TL"] {
            table[code] = portuguese
        }
        for code in ["DE", "AT", "LI"] {
            table[code] = german
        }
        table["CH"] = german + french + italian
        table["IT"] = italian
        table["SM"] = italian
        table["VA"] = italian
        table["PL"] = ["kościół katolicki", "parafia"]
        table["NL"] = ["katholieke kerk", "parochie"]
        table["HR"] = ["katolička crkva", "župa"]
        table["SI"] = ["katoliška cerkev", "župnija"]
        table["SK"] = ["katolícky kostol", "farnosť"]
        table["CZ"] = ["katolický kostel", "farnost"]
        table["HU"] = ["katolikus templom", "plébánia"]
        table["LT"] = ["katalikų bažnyčia", "parapija"]
        table["MT"] = ["knisja Kattolika", "parroċċa"]
        table["PH"] = ["simbahan", "parish"]
        table["KR"] = ["성당"]
        table["JP"] = ["カトリック教会"]
        table["VN"] = ["nhà thờ công giáo"]
        table["ID"] = ["gereja katolik"]
        table["CN"] = ["天主教堂"]
        table["TW"] = ["天主堂"]
        table["IN"] = ["Catholic church", "church"]
        return table
    }()

    /// The phrases to try for a country, base first, without duplicates.
    static func terms(forCountryCode code: String?) -> [String] {
        let extra = code.flatMap { local[$0.uppercased()] } ?? []
        var seen = Set<String>()
        return (base + extra).filter { seen.insert($0.lowercased()).inserted }
    }
}

/// Decides whether a map listing is likely to be a Catholic church.
///
/// Apple Maps has no "Catholic" category, so a text search can return other
/// churches. Listings that name another denomination are removed; everything
/// else is kept and labelled as unconfirmed, because "Saint Mary" alone cannot
/// tell us. This is a filter, not a verification.
nonisolated enum CatholicListingFilter {

    /// Words that identify a listing as belonging to another denomination.
    static let otherDenominations: [String] = [
        "baptist", "methodist", "lutheran", "presbyterian", "episcopal",
        "anglican", "church of england", "mormon", "latter-day", "latter day",
        "kingdom hall", "jehovah", "adventist", "pentecostal", "assembly of god",
        "assemblies of god", "nazarene", "church of christ", "evangelical",
        "unitarian", "congregational", "mennonite", "reformed", "apostolic church",
        "non-denominational", "nondenominational", "bible church", "quaker",
        "salvation army", "christian science", "foursquare", "vineyard",
        "seventh-day", "brethren", "moravian", "calvary chapel", "uniting church",
        "evangelisch", "protestant", "iglesia evangélica", "église évangélique",
        "église protestante", "chiesa valdese", "orthodox", "coptic", "armenian apostolic",
        "synagogue", "mosque", "mandir", "temple of"
    ]

    /// Words that, alongside "orthodox" or "coptic", show an Eastern Catholic church.
    static let catholicMarkers: [String] = [
        "catholic", "católica", "catolica", "catholique", "cattolica", "katholisch",
        "katholische", "katolick", "katolik", "katholieke", "parroquia", "paroisse",
        "parrocchia", "paróquia", "pfarr", "basilica", "basílica", "cathedral",
        "catedral", "cathédrale", "duomo", "shrine", "santuario", "sanctuaire"
    ]

    enum Likelihood: String, Sendable {
        /// The listing names itself Catholic, or is a parish, basilica, or cathedral.
        case namedCatholic
        /// Could be Catholic; the name does not say.
        case unconfirmed
        /// Names another denomination or religion. Not shown.
        case excluded
    }

    static func likelihood(name: String) -> Likelihood {
        let lowered = " " + name.lowercased() + " "
        let hasCatholicMarker = catholicMarkers.contains { lowered.contains($0) }

        if otherDenominations.contains(where: { lowered.contains($0) }) {
            // "Ukrainian Catholic", "Coptic Catholic", "Syro-Malabar Catholic" are
            // Catholic churches whose names include an excluded word.
            return lowered.contains("catholic") || lowered.contains("católica") || lowered.contains("catholique")
                ? .namedCatholic
                : .excluded
        }
        return hasCatholicMarker ? .namedCatholic : .unconfirmed
    }
}

/// A stable identity for a map listing.
///
/// A parish found twice must get the same `UUID`, or caching it twice would
/// create two home-parish candidates for one building. The identifier is derived
/// from Apple Maps' own place identifier where there is one, and otherwise from
/// the name and a coordinate rounded to about eleven meters.
nonisolated enum ParishIdentity {

    static func uuid(mapsIdentifier: String?, name: String, latitude: Double, longitude: Double) -> UUID {
        let seed: String
        if let mapsIdentifier, !mapsIdentifier.isEmpty {
            seed = "maps:" + mapsIdentifier
        } else {
            let lat = (latitude * 10_000).rounded() / 10_000
            let lon = (longitude * 10_000).rounded() / 10_000
            seed = "place:\(name.lowercased())|\(lat)|\(lon)"
        }
        return uuid(from: seed)
    }

    /// A name-based UUID (version 5 layout) from SHA-256 of a seed.
    static func uuid(from seed: String) -> UUID {
        let digest = SHA256.hash(data: Data(("via.parish." + seed).utf8))
        var bytes = Array(digest.prefix(16))
        bytes[6] = (bytes[6] & 0x0F) | 0x50   // version 5
        bytes[8] = (bytes[8] & 0x3F) | 0x80   // RFC 4122 variant
        return UUID(uuid: (
            bytes[0], bytes[1], bytes[2], bytes[3], bytes[4], bytes[5], bytes[6], bytes[7],
            bytes[8], bytes[9], bytes[10], bytes[11], bytes[12], bytes[13], bytes[14], bytes[15]
        ))
    }
}

/// One live search result.
nonisolated struct ParishSearchResult: Identifiable, Hashable, Sendable {
    let reference: ParishReference
    let likelihood: CatholicListingFilter.Likelihood
    /// Distance from the searched place, where known.
    let distanceMeters: Double?

    var id: UUID { reference.id }
}

/// Official directories a reader can use alongside Via's search.
nonisolated enum ParishDirectoryLinks {

    struct Link: Identifiable, Hashable, Sendable {
        let title: String
        let detail: String
        let url: URL

        var id: String { url.absoluteString }
    }

    static let all: [Link] = [
        Link(
            title: "MassTimes.org",
            detail: "A long-running international directory of Mass and confession times.",
            url: URL(string: "https://masstimes.org") ?? URL(filePath: "/")
        ),
        Link(
            title: "GCatholic",
            detail: "Dioceses, churches, and clergy worldwide, organized by country.",
            url: URL(string: "https://gcatholic.org") ?? URL(filePath: "/")
        ),
        Link(
            title: "Catholic-Hierarchy",
            detail: "Every diocese in the world and its bishops.",
            url: URL(string: "https://www.catholic-hierarchy.org") ?? URL(filePath: "/")
        ),
        Link(
            title: "USCCB — Bishops and Dioceses",
            detail: "The United States Conference of Catholic Bishops.",
            url: URL(string: "https://www.usccb.org") ?? URL(filePath: "/")
        )
    ]

    /// Never reproduced in Via, always linked.
    static let announcementsNote = """
        Bulletins, announcements, and Mass times belong to each parish and change \
        every week. Via opens the parish’s own website rather than copying them, \
        so what you read is always the parish’s current word.
        """
}
