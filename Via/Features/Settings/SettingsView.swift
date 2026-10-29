//
//  SettingsView.swift
//  Lain_Via_Catholic_App_Design_2026
//
//  Settings: everything a reader can configure, grouped by what it touches.
//  The panes are described once in `SettingsPane` (Domain/Settings.swift).
//

import SwiftUI

struct SettingsView: View {
    @Bindable var environment: AppEnvironment
    let onEnterMassMode: () -> Void

    @Environment(\.dismiss) private var dismiss
    @State private var query = ""

    var body: some View {
        NavigationStack {
            List {
                if query.trimmingCharacters(in: .whitespaces).isEmpty {
                    Section {
                        statusCard
                            .listRowInsets(EdgeInsets())
                            .listRowBackground(Color.clear)
                    }
                    ForEach(SettingsSection.allCases) { section in
                        Section(section.title) {
                            ForEach(section.panes) { pane in
                                paneLink(pane)
                            }
                        }
                    }
                } else {
                    let results = SettingsPane.search(query)
                    if results.isEmpty {
                        ContentUnavailableView.search(text: query)
                    } else {
                        ForEach(results) { pane in
                            paneLink(pane)
                        }
                    }
                }
            }
            .searchable(text: $query, prompt: "Search settings")
            .navigationTitle("Settings")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .confirmationAction) {
                    Button("Done") { dismiss() }
                }
            }
        }
        .environment(environment)
    }

    // MARK: - Status

    private var statusCard: some View {
        let profile = (try? environment.accountStore.profile()) ?? nil
        let isQuiet = (try? environment.parishStore.isQuietModeEnabled()) ?? false
        let preferences = (try? environment.parishStore.reflectionPreferences()) ?? .default
        let parish = (try? environment.parishStore.activeParish(at: Date())) ?? nil
        let day = environment.liturgicalCalendar.day(for: Date())

        return VStack(alignment: .leading, spacing: ViaSpacing.medium) {
            NavigationLink {
                AccountSettingsView(environment: environment)
            } label: {
                HStack(spacing: ViaSpacing.medium) {
                    if let profile {
                        ProfileAvatar(profile: profile, size: 52)
                    } else {
                        ViaIcon(variant: .standard)
                            .frame(width: 52, height: 52)
                            .clipShape(Circle())
                    }
                    VStack(alignment: .leading, spacing: 2) {
                        Text(profile.map { "Peace be with you, \($0.displayName.split(separator: " ").first.map(String.init) ?? $0.displayName)" } ?? "Peace be with you")
                            .font(.system(.title3, design: .serif))
                            .foregroundStyle(ViaColors.onEmphasisSurface)
                        Text(day.map { "\($0.season.title) · \($0.color.title)" } ?? "Via")
                            .font(.caption.weight(.semibold))
                            .foregroundStyle(ViaColors.onEmphasisSurface.opacity(0.8))
                    }
                    Spacer()
                    Image(systemName: "chevron.right")
                        .font(.footnote.weight(.semibold))
                        .foregroundStyle(ViaColors.onEmphasisSurface.opacity(0.6))
                }
            }
            .buttonStyle(.plain)

            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: ViaSpacing.small) {
                    statusChip(isQuiet ? "Quiet Mode on" : "Quiet Mode off", symbol: "speaker.slash")
                    statusChip(preferences.recordsVirtuePoints ? "Virtue Points on" : "Virtue Points off", symbol: "leaf")
                    statusChip(parish?.name ?? "No home parish", symbol: "building.2")
                    statusChip(environment.transfersSolemnitiesToSunday ? "Sunday transfers" : "Universal calendar", symbol: "calendar")
                }
            }
        }
        .padding(ViaSpacing.large)
        .background(ViaColors.emphasisSurface, in: RoundedRectangle(cornerRadius: ViaRadius.xLarge, style: .continuous))
        .overlay(alignment: .topTrailing) {
            LatinCross(thickness: 0.3, transomPosition: 0.33)
                .fill(ViaColors.brass.opacity(0.5))
                .frame(width: 12, height: 18)
                .padding(ViaSpacing.medium)
                .accessibilityHidden(true)
        }
    }

    private func statusChip(_ text: String, symbol: String) -> some View {
        Label(text, systemImage: symbol)
            .font(.caption.weight(.semibold))
            .foregroundStyle(ViaColors.onEmphasisSurface)
            .padding(.horizontal, ViaSpacing.medium)
            .padding(.vertical, ViaSpacing.xSmall + 2)
            .background(ViaColors.onEmphasisSurface.opacity(0.14), in: Capsule())
    }

    // MARK: - Panes

    private func paneLink(_ pane: SettingsPane) -> some View {
        NavigationLink {
            destination(for: pane)
        } label: {
            HStack(spacing: ViaSpacing.medium) {
                Image(systemName: pane.symbolName)
                    .foregroundStyle(ViaColors.onAccent)
                    .frame(width: 30, height: 30)
                    .background(tint(for: pane), in: RoundedRectangle(cornerRadius: 7))
                VStack(alignment: .leading, spacing: 2) {
                    Text(pane.title)
                    Text(pane.subtitle).font(.caption).foregroundStyle(.secondary)
                }
            }
        }
    }

    private func tint(for pane: SettingsPane) -> Color {
        switch pane {
        case .account: ViaColors.accent
        case .practice: FormationTheme.virtue.tint
        case .worship: FormationTheme.prayer.tint
        case .calendar: FormationTheme.scripture.tint
        case .parish: FormationTheme.mission.tint
        case .privacy: ViaColors.success
        case .about: ViaColors.mutedInk
        }
    }

    @ViewBuilder
    private func destination(for pane: SettingsPane) -> some View {
        switch pane {
        case .account: AccountSettingsView(environment: environment)
        case .practice: PracticeSettingsView(environment: environment)
        case .worship: WorshipSettingsView(environment: environment, onEnterMassMode: onEnterMassMode)
        case .calendar: CalendarSettingsView(environment: environment)
        case .parish: ParishSettingsView(environment: environment)
        case .privacy: PrivacySettingsView(environment: environment)
        case .about: AboutSettingsView()
        }
    }
}

// MARK: - Practice and reflection

struct PracticeSettingsView: View {
    let environment: AppEnvironment

    private var preferences: ReflectionPreferences {
        (try? environment.parishStore.reflectionPreferences()) ?? .default
    }

    var body: some View {
        List {
            Section {
                Toggle("Record Virtue Points", isOn: binding(\.recordsVirtuePoints))
                    .tint(ViaColors.accent)
                if preferences.recordsVirtuePoints {
                    Toggle("Show streaks", isOn: binding(\.showsStreaks))
                        .tint(ViaColors.accent)
                }
            } header: {
                Text("Reflection")
            } footer: {
                Text("""
                    Off by default. With them on, chosen practices and completed prayer \
                    or study each record one point — never more for one than another, \
                    and never for sacraments, Mass, or giving. \(VirtuePointPolicy.disclosure)
                    """)
            }

            Section("See your practice") {
                NavigationLink {
                    ImpactView(environment: environment)
                } label: {
                    Label("Your Impact", systemImage: "chart.bar.doc.horizontal")
                }
                NavigationLink {
                    PracticeSuggestionsView()
                } label: {
                    Label("Suggestions from Learn", systemImage: "lightbulb")
                }
                NavigationLink {
                    JournalView(environment: environment)
                } label: {
                    Label("Journal", systemImage: "book.closed")
                }
            }

            Section {
                Text("A missed day costs nothing. Via never sends catch-up prompts, and never treats a streak as a measure of faith.")
                    .viaDisclosure()
            }
        }
        .navigationTitle("Practice and reflection")
        .navigationBarTitleDisplayMode(.inline)
    }

    private func binding(_ keyPath: WritableKeyPath<ReflectionPreferences, Bool>) -> Binding<Bool> {
        Binding(
            get: { preferences[keyPath: keyPath] },
            set: { value in
                var updated = preferences
                updated[keyPath: keyPath] = value
                environment.perform { try environment.parishStore.setReflectionPreferences(updated) }
            }
        )
    }
}

// MARK: - Worship

struct WorshipSettingsView: View {
    let environment: AppEnvironment
    let onEnterMassMode: () -> Void

    private var isQuiet: Bool {
        (try? environment.parishStore.isQuietModeEnabled()) ?? false
    }

    var body: some View {
        List {
            Section {
                Button {
                    onEnterMassMode()
                } label: {
                    Label("Enter Mass Mode", systemImage: "moon.stars")
                }
            } footer: {
                Text("A minimal screen for the duration of Mass: no prompts, no points, no promotions. Via never turns it on by itself.")
            }

            Section {
                Toggle(isOn: Binding(
                    get: { isQuiet },
                    set: { enabled in
                        environment.perform { try environment.parishStore.setQuietModeEnabled(enabled) }
                    }
                )) {
                    Label("Quiet Mode", systemImage: "speaker.slash")
                }
                .tint(ViaColors.accent)
            } header: {
                Text("A quieter Via")
            } footer: {
                Text("""
                    Removes promotional content and funding appeals from Home and \
                    hides premium formation. Use it for prayer, retreat, or any time \
                    you want less from the app.
                    """)
            }

            Section {
                Text("""
                    Via never turns Quiet Mode or Mass Mode on by itself, and never \
                    uses your location to guess whether you are at Mass.
                    """)
                .viaDisclosure()
            }
        }
        .navigationTitle("Mass Mode and Quiet Mode")
        .navigationBarTitleDisplayMode(.inline)
    }
}

// MARK: - Calendar

struct CalendarSettingsView: View {
    @Bindable var environment: AppEnvironment

    var body: some View {
        List {
            Section {
                Toggle(isOn: $environment.transfersSolemnitiesToSunday) {
                    VStack(alignment: .leading, spacing: 2) {
                        Text("Move solemnities to Sunday")
                        Text("Epiphany, Ascension, and Corpus Christi")
                            .font(.caption)
                            .foregroundStyle(.secondary)
                    }
                }
                .tint(ViaColors.accent)
            } header: {
                Text("Your bishops’ conference")
            } footer: {
                Text("As in most of the United States. Via never guesses this from your device’s region — check your diocese.")
            }

            Section("Explore") {
                NavigationLink {
                    LiturgicalCalendarView(environment: environment)
                } label: {
                    Label("Liturgical calendar", systemImage: "calendar")
                }
                NavigationLink {
                    CloudOfWitnessesView()
                } label: {
                    Label("Cloud of Witnesses", systemImage: "person.3.sequence")
                }
            }
        }
        .navigationTitle("Liturgical calendar")
        .navigationBarTitleDisplayMode(.inline)
    }
}

// MARK: - Parish

struct ParishSettingsView: View {
    let environment: AppEnvironment

    @State private var isChoosingContext = false

    private var context: ActiveParishContext {
        (try? environment.parishStore.activeContext(at: Date())) ?? .none
    }

    private var parish: ParishReference? {
        (try? environment.parishStore.activeParish(at: Date())) ?? nil
    }

    var body: some View {
        List {
            Section {
                LabeledContent("Showing", value: parish?.name ?? "No parish chosen")
                switch context {
                case .visiting(_, let visit):
                    LabeledContent("Visit ends", value: visit.endsAt.formatted(date: .abbreviated, time: .shortened))
                    Button("Return to my home parish") {
                        environment.perform { try environment.parishStore.endVisit() }
                    }
                case .home:
                    LabeledContent("Context", value: "Home parish")
                case .none:
                    EmptyView()
                }
                Button("Change parish context") { isChoosingContext = true }
            } header: {
                Text("Current context")
            } footer: {
                Text("This changes what Via shows you. It is not a record of membership, and no parish is told.")
            }

            Section("Find") {
                NavigationLink {
                    ParishSearchView(environment: environment)
                } label: {
                    Label("Search for a parish worldwide", systemImage: "globe.europe.africa")
                }
            }
        }
        .navigationTitle("Parish")
        .navigationBarTitleDisplayMode(.inline)
        .sheet(isPresented: $isChoosingContext) {
            ParishContextSheet(environment: environment)
        }
    }
}

// MARK: - Privacy and data

struct PrivacySettingsView: View {
    let environment: AppEnvironment

    @State private var isConfirmingDelete = false
    @State private var exportText: String?

    var body: some View {
        List {
            Section("What stays on this device") {
                ForEach([
                    ("checkmark.circle", "Your rule of life and practice records"),
                    ("book.closed", "Your journal and saint reflections"),
                    ("hands.and.sparkles", "Your prayer intentions"),
                    ("gift", "Gifts, service, and works of mercy you record"),
                    ("person.crop.circle", "Your profile, if you made one")
                ], id: \.1) { item in
                    Label(item.1, systemImage: item.0)
                }
            }

            Section {
                if let exportText {
                    ShareLink(item: exportText, subject: Text("My Via data"), preview: SharePreview("My Via data")) {
                        Label("Share export", systemImage: "square.and.arrow.up")
                    }
                    Text("\(exportText.count.formatted()) characters of JSON, ready to save or share.")
                        .font(.caption)
                        .foregroundStyle(.secondary)
                } else {
                    Button("Export my data", systemImage: "doc.text") {
                        environment.perform { exportText = try environment.accountStore.exportJSON() }
                    }
                }
                Button("Delete all my data", systemImage: "trash", role: .destructive) {
                    isConfirmingDelete = true
                }
            } header: {
                Text("Your data")
            } footer: {
                Text("Export and deletion are never behind a subscription. Nothing is uploaded.")
            }

            Section {
                Text("""
                    Via does not share your prayer notes, reflections, intentions, or \
                    giving with your parish, does not include them in analytics, and \
                    does not send them to an AI service.
                    """)
                .viaDisclosure()
            } header: {
                Text("Privacy")
            }
        }
        .navigationTitle("Privacy and your data")
        .navigationBarTitleDisplayMode(.inline)
        .confirmationDialog(
            "Delete everything Via has stored?",
            isPresented: $isConfirmingDelete,
            titleVisibility: .visible
        ) {
            Button("Delete all my data", role: .destructive) {
                environment.deleteAllDataAndReset()
                exportText = nil
            }
        } message: {
            Text("Your practices, records, journal, intentions, contributions, profile, and parish choices will be removed from this device. This cannot be undone.")
        }
    }
}

// MARK: - About

struct AboutSettingsView: View {
    private var appVersion: String {
        let info = Bundle.main.infoDictionary
        let version = info?["CFBundleShortVersionString"] as? String ?? "1.0"
        let build = info?["CFBundleVersion"] as? String ?? "1"
        return "\(version) (\(build))"
    }

    private var allSources: [StudySource] {
        var seen = Set<String>()
        return (VirtueCatalog.sources + Sacrament.sources + PrayerStudy.sources + ScriptureStudy.sources
                + CharityStudy.sources + MissionStudy.sources + SaintLibrary.sources)
            .filter { seen.insert($0.id).inserted }
    }

    var body: some View {
        List {
            Section {
                ViaLockup(size: 48).padding(.vertical, ViaSpacing.small)
                LabeledContent("Version", value: appVersion)
            }

            Section {
                NavigationLink {
                    CharterView()
                } label: {
                    Label("Why Via works the way it does", systemImage: "text.book.closed")
                }
            }

            Section("Primary sources") {
                ForEach(allSources) { source in
                    if let url = source.url {
                        Link(destination: url) {
                            VStack(alignment: .leading, spacing: 2) {
                                Text(source.title)
                                Text(source.detail).font(.caption).foregroundStyle(.secondary)
                            }
                        }
                    }
                }
            }
        }
        .navigationTitle("About Via")
        .navigationBarTitleDisplayMode(.inline)
    }
}
