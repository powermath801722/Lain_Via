//
//  JournalViews.swift
//  Lain_Via_Catholic_App_Design_2026
//
//  The private journal, prayer intentions, and suggestions drawn from
//  Formation. Everything here stays on the device (Charter, Principle 5).
//

import SwiftUI

// MARK: - Journal

struct JournalView: View {
    let environment: AppEnvironment

    @State private var isWriting = false
    @State private var draft = ""

    private var reflections: [Reflection] {
        (try? environment.practiceEngine.reflections()) ?? []
    }

    var body: some View {
        List {
            Section {
                HStack(spacing: ViaSpacing.medium) {
                    Image(systemName: "lock.fill")
                        .font(.title3)
                        .foregroundStyle(ViaColors.success)
                    Text("Your journal is visible only to you. Via never sends it to a parish, another person, or an AI service.")
                        .viaSupporting()
                }
            }

            if reflections.isEmpty {
                Section {
                    ContentUnavailableView(
                        "No reflections yet",
                        systemImage: "book.closed",
                        description: Text("Write after Mass, after the Examen, or from a saint’s page in Learn.")
                    )
                }
            } else {
                ForEach(groupedByMonth, id: \.title) { group in
                    Section(group.title) {
                        ForEach(group.entries) { entry in
                            VStack(alignment: .leading, spacing: ViaSpacing.xSmall) {
                                Text(entry.createdAt.formatted(.dateTime.weekday(.wide).day().hour().minute()))
                                    .font(.caption.weight(.semibold))
                                    .foregroundStyle(ViaColors.mutedInk)
                                Text(entry.body)
                                    .font(.system(.body, design: .serif))
                                    .fixedSize(horizontal: false, vertical: true)
                                    .textSelection(.enabled)
                            }
                            .padding(.vertical, ViaSpacing.xSmall)
                            .swipeActions {
                                Button("Delete", systemImage: "trash", role: .destructive) {
                                    environment.perform {
                                        try environment.practiceEngine.deleteReflection(entry.id)
                                    }
                                }
                            }
                        }
                    }
                }
            }
        }
        .navigationTitle("Journal")
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            ToolbarItem(placement: .primaryAction) {
                Button("Write", systemImage: "square.and.pencil") { isWriting = true }
            }
        }
        .sheet(isPresented: $isWriting) {
            NavigationStack {
                Form {
                    Section {
                        TextField("What do you want to remember?", text: $draft, axis: .vertical)
                            .lineLimit(6...16)
                    } footer: {
                        Text("Saved on this device only.")
                    }
                }
                .navigationTitle("New reflection")
                .navigationBarTitleDisplayMode(.inline)
                .toolbar {
                    ToolbarItem(placement: .cancellationAction) {
                        Button("Cancel") { closeSheet() }
                    }
                    ToolbarItem(placement: .confirmationAction) {
                        Button("Save") {
                            environment.perform {
                                try environment.practiceEngine.saveReflection(draft, on: Date())
                            }
                            closeSheet()
                        }
                        .disabled(draft.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty)
                    }
                }
            }
            .presentationDetents([.medium, .large])
        }
    }

    private var groupedByMonth: [(title: String, entries: [Reflection])] {
        var order: [String] = []
        var groups: [String: [Reflection]] = [:]
        for entry in reflections {
            let key = entry.createdAt.formatted(.dateTime.month(.wide).year())
            if groups[key] == nil { order.append(key) }
            groups[key, default: []].append(entry)
        }
        return order.map { ($0, groups[$0] ?? []) }
    }

    private func closeSheet() {
        draft = ""
        isWriting = false
    }
}

// MARK: - Intentions

struct IntentionsView: View {
    let environment: AppEnvironment

    @State private var draft = ""
    @FocusState private var isAdding: Bool

    private var intentions: [PrayerIntention] {
        (try? environment.practiceEngine.intentions()) ?? []
    }

    var body: some View {
        let open = intentions.filter { !$0.isAnswered }
        let answered = intentions.filter(\.isAnswered)

        List {
            Section {
                HStack {
                    TextField("Pray for…", text: $draft)
                        .focused($isAdding)
                        .submitLabel(.done)
                        .onSubmit(add)
                    Button("Add", systemImage: "plus.circle.fill", action: add)
                        .labelStyle(.iconOnly)
                        .font(.title2)
                        .tint(FormationTheme.charity.tint)
                        .disabled(draft.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty)
                }
            } footer: {
                Text("A private list of people and needs you are praying for.")
            }

            Section(open.isEmpty ? "Praying for" : "Praying for · \(open.count)") {
                if open.isEmpty {
                    Text("Nothing here yet. Add a person or a need above.").viaSupporting()
                }
                ForEach(open) { intention in
                    row(intention)
                }
            }

            if !answered.isEmpty {
                Section("Giving thanks · \(answered.count)") {
                    ForEach(answered) { intention in
                        row(intention)
                    }
                }
            }

            if let prayer = PrayerLibrary.prayer(id: "prayer.memorare") {
                Section("A prayer of intercession") {
                    NavigationLink {
                        PrayerDetailView(prayer: prayer)
                    } label: {
                        Label(prayer.title, systemImage: "star")
                    }
                }
            }
        }
        .navigationTitle("Intentions")
        .navigationBarTitleDisplayMode(.inline)
    }

    private func row(_ intention: PrayerIntention) -> some View {
        Button {
            environment.perform { try environment.practiceEngine.toggleAnswered(intention.id) }
        } label: {
            HStack(alignment: .top, spacing: ViaSpacing.medium) {
                Image(systemName: intention.isAnswered ? "heart.circle.fill" : "circle")
                    .font(.title3)
                    .foregroundStyle(intention.isAnswered ? FormationTheme.charity.tint : ViaColors.mutedInk)
                VStack(alignment: .leading, spacing: 2) {
                    Text(intention.text)
                        .foregroundStyle(.primary)
                        .strikethrough(false)
                        .fixedSize(horizontal: false, vertical: true)
                    Text(intention.answeredAt.map { "Thanks given \($0.formatted(date: .abbreviated, time: .omitted))" }
                         ?? "Since \(intention.createdAt.formatted(date: .abbreviated, time: .omitted))")
                        .font(.caption)
                        .foregroundStyle(.secondary)
                }
            }
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .accessibilityValue(intention.isAnswered ? "Marked as answered" : "Open")
        .accessibilityHint(intention.isAnswered ? "Reopens this intention" : "Marks this intention as answered, to give thanks")
        .swipeActions {
            Button("Delete", systemImage: "trash", role: .destructive) {
                environment.perform { try environment.practiceEngine.deleteIntention(intention.id) }
            }
        }
    }

    private func add() {
        environment.perform { try environment.practiceEngine.addIntention(draft) }
        draft = ""
    }
}

// MARK: - Suggestions

/// Every suggested practice in the app, gathered from Formation and the saints.
struct PracticeSuggestionsView: View {
    var body: some View {
        FormationPage(title: "Suggestions") {
            VStack(alignment: .leading, spacing: ViaSpacing.small) {
                Text("From Learn").viaEyebrow()
                Text("Practices to try").viaDisplay()
                Text("Gathered from the study pages and the lives of the saints. Add what fits; skip what does not.")
                    .viaSupporting()
            }

            ForEach(sections, id: \.title) { section in
                StudyBlock(eyebrow: section.eyebrow, title: section.title, tint: section.tint) {
                    SuggestedPracticeList(practices: section.practices, tint: section.tint)
                }
            }
        }
    }

    private struct SuggestionSection {
        let eyebrow: String
        let title: String
        let tint: Color
        let practices: [SuggestedPractice]
    }

    private var sections: [SuggestionSection] {
        [
            SuggestionSection(eyebrow: "01", title: "Prayer", tint: FormationTheme.prayer.tint, practices: PrayerStudy.practices),
            SuggestionSection(eyebrow: "02", title: "Scripture", tint: FormationTheme.scripture.tint, practices: ScriptureStudy.practices),
            SuggestionSection(eyebrow: "03", title: "Virtue", tint: FormationTheme.virtue.tint, practices: VirtueCatalog.all.compactMap(\.practice)),
            SuggestionSection(eyebrow: "05", title: "Charity", tint: FormationTheme.charity.tint, practices: CharityStudy.practices),
            SuggestionSection(eyebrow: "06", title: "Mission", tint: FormationTheme.mission.tint, practices: MissionStudy.practices),
            SuggestionSection(eyebrow: "Cloud of Witnesses", title: "From the saints", tint: ViaColors.brass, practices: SaintLibrary.all.map(\.practice))
        ]
    }
}
