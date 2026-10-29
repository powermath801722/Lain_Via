//
//  Settings.swift
//  Lain_Via_Catholic_App_Design_2026
//
//  The map of everything a reader can configure, in one place, so the Settings
//  screen, its search, and any deep link agree on what exists.
//
//  Where each value is stored:
//  - Reflection preferences and Quiet Mode: `StoredUserSettings` (SwiftData).
//  - Parish context: `StoredUserSettings`, through `ParishContextStore`.
//  - Profile: `StoredAccount`, through `AccountStore`.
//  - Calendar transfers: `UserDefaults`, through `AppEnvironment`.
//

import Foundation

/// One area of Settings.
nonisolated enum SettingsPane: String, CaseIterable, Identifiable, Hashable, Sendable {
    case account
    case practice
    case worship
    case calendar
    case parish
    case privacy
    case about

    var id: String { rawValue }

    var title: String {
        switch self {
        case .account: "Account"
        case .practice: "Practice and reflection"
        case .worship: "Mass Mode and Quiet Mode"
        case .calendar: "Liturgical calendar"
        case .parish: "Parish"
        case .privacy: "Privacy and your data"
        case .about: "About Via"
        }
    }

    var subtitle: String {
        switch self {
        case .account: "Profile, sign-in, and plans"
        case .practice: "Virtue Points, streaks, and Impact"
        case .worship: "Fewer interruptions during prayer"
        case .calendar: "Sunday transfers for your conference"
        case .parish: "Home parish, visits, and search"
        case .privacy: "Export or delete everything"
        case .about: "Charter, version, and sources"
        }
    }

    var symbolName: String {
        switch self {
        case .account: "person.crop.circle"
        case .practice: "checkmark.circle"
        case .worship: "moon.stars"
        case .calendar: "calendar"
        case .parish: "building.2"
        case .privacy: "lock.shield"
        case .about: "info.circle"
        }
    }

    /// Words a reader might search for.
    var keywords: [String] {
        switch self {
        case .account: ["profile", "name", "email", "sign in", "subscription", "membership", "plan", "formation"]
        case .practice: ["virtue points", "points", "streak", "impact", "rule of life", "suggestions"]
        case .worship: ["mass", "quiet", "silence", "notifications", "focus"]
        case .calendar: ["epiphany", "ascension", "corpus christi", "sunday", "feast", "saints"]
        case .parish: ["home parish", "visit", "travel", "search", "directory"]
        case .privacy: ["export", "delete", "data", "privacy", "journal"]
        case .about: ["charter", "version", "principles"]
        }
    }

    /// How the index groups panes.
    var section: SettingsSection {
        switch self {
        case .account: .you
        case .practice, .worship, .calendar: .life
        case .parish: .community
        case .privacy, .about: .trust
        }
    }

    static func search(_ query: String) -> [SettingsPane] {
        let needle = query.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !needle.isEmpty else { return allCases }
        return allCases.filter { pane in
            ([pane.title, pane.subtitle] + pane.keywords).joined(separator: " ")
                .range(of: needle, options: [.caseInsensitive, .diacriticInsensitive]) != nil
        }
    }
}

nonisolated enum SettingsSection: String, CaseIterable, Identifiable, Sendable {
    case you
    case life
    case community
    case trust

    var id: String { rawValue }

    var title: String {
        switch self {
        case .you: "You"
        case .life: "Prayer and practice"
        case .community: "Community"
        case .trust: "Trust"
        }
    }

    var panes: [SettingsPane] { SettingsPane.allCases.filter { $0.section == self } }
}
