//
//  PracticeView.swift
//  Lain_Via_Catholic_App_Design_2026
//
//  A personal rule of life. Completion is reversible and carries no spiritual
//  scorekeeping.
//

import SwiftUI

struct PracticeView: View {
    let environment: AppEnvironment

    @Environment(\.viaReduceMotion) private var reduceMotion
    @Environment(\.dynamicTypeSize) private var dynamicTypeSize

    @State private var isAddingPractice = false
    @State private var newTitle = ""
    @State private var newDetail = ""
    @State private var newCategory: PracticeCategory = .prayer

    private var today: Date { Date() }

    private var practices: [DailyPractice] {
        (try? environment.practiceEngine.dailyPractices(on: today)) ?? []
    }

    private var preferences: ReflectionPreferences {
        (try? environment.parishStore.reflectionPreferences()) ?? .default
    }

    var body: some View {
        List {
            Section {
                summaryHeader
                    .listRowInsets(EdgeInsets(top: ViaSpacing.standard, leading: ViaSpacing.standard, bottom: ViaSpacing.standard, trailing: ViaSpacing.standard))
            } footer: {
                Text("A missed day costs you nothing.")
            }

            Section("Today") {
                ForEach(practices) { practice in
                    PracticeRow(practice: practice) {
                        toggle(practice)
                    }
                    .swipeActions(edge: .trailing) {
                        Button("Remove", systemImage: "archivebox", role: .destructive) {
                            archive(practice)
                        }
                    }
                }

                if practices.isEmpty {
                    Text("Your rule of life is empty. Add a practice to begin.")
                        .viaSupporting()
                }
            }

            Section("This week") {
                weekStrip
                    .listRowInsets(EdgeInsets(top: ViaSpacing.medium, leading: ViaSpacing.standard, bottom: ViaSpacing.medium, trailing: ViaSpacing.standard))
            }

            Section {
                ImpactSnapshotCard(environment: environment)
                    // The card draws its own chevron, and spans the row.
                    .navigationLinkIndicatorVisibility(.hidden)
                    .listRowInsets(EdgeInsets())
                    .listRowBackground(Color.clear)
            }

            // Every prayer opens with its full text, so the reader can pray
            // along from here without searching for the words.
            Section {
                NavigationLink {
                    RosaryView(theme: .prayer)
                } label: {
                    innerLifeRow("The Rosary", detail: .verbatim(RosaryMysterySet.suggested(for: today).title + " today"), symbol: "circle.dotted", tint: FormationTheme.prayer.tint)
                }
                ForEach(GuidedPrayer.allCases) { guide in
                    NavigationLink {
                        GuidedPrayerView(guide: guide, theme: guide == .lectio ? .scripture : .prayer)
                    } label: {
                        innerLifeRow(.init(stringLiteral: guide.title), detail: .init(stringLiteral: guide.subtitle), symbol: guide.symbolName, tint: FormationTheme.prayer.tint)
                    }
                }
                NavigationLink {
                    PrayerLibraryView()
                } label: {
                    innerLifeRow("All prayers", detail: "The Our Father, Hail Mary, Angelus, and more", symbol: "books.vertical", tint: FormationTheme.prayer.tint)
                }
                NavigationLink {
                    PrayerTimesView()
                } label: {
                    innerLifeRow("Prayer reminders", detail: "Gentle reminders, when you choose", symbol: "list.bullet.circle", tint: FormationTheme.prayer.tint)
                }
            } header: {
                Text("Pray")
            }

            Section {
                NavigationLink {
                    JournalView(environment: environment)
                } label: {
                    innerLifeRow("Journal", detail: .verbatim(journalDetail), symbol: "book.closed", tint: FormationTheme.virtue.tint)
                }
                NavigationLink {
                    IntentionsView(environment: environment)
                } label: {
                    innerLifeRow("Prayer intentions", detail: .verbatim(intentionsDetail), symbol: "hands.and.sparkles", tint: FormationTheme.charity.tint)
                }
                NavigationLink {
                    PracticeSuggestionsView()
                } label: {
                    innerLifeRow("Suggestions from Learn", detail: "Practices from the study pages and the saints", symbol: "lightbulb", tint: ViaColors.brass)
                }
            } header: {
                Text("Your inner life")
            } footer: {
                Text("Only you can see these.")
            }

            // Points appear only if the user asked for them (Charter, Principle 1).
            if preferences.recordsVirtuePoints {
                Section {
                    LabeledContent("Recorded today") {
                        Text("\(virtuePoints)").monospacedDigit()
                    }
                } header: {
                    Text("Virtue Points")
                } footer: {
                    // A point total is never shown without what it does not mean.
                    ViaInfoLine("They don’t measure holiness, grace, or God’s favor.", label: "About Virtue Points", title: "About Virtue Points") {
                        VirtuePointsInfo()
                    }
                }
            }
        }
        .viaListBackground()
        // A gentle confirmation when a practice is recorded.
        .viaHaptic(.success, trigger: practices.count(where: \.isCompleted)) { old, new in new > old }
        .navigationTitle("Practice")
        .toolbar {
            ToolbarItem(placement: .topBarTrailing) {
                ViaInfoButton("About Practice", title: "About your rule of life") {
                    ViaInfoSection("Your rule of life", symbol: "checkmark.circle",
                        "The practices you chose, each day. Tap one to record it; tap again to undo.",
                        "Swipe a practice to remove it. Add more with the plus button or from Suggestions from Learn.")
                    ViaInfoSection("No scorekeeping", symbol: "heart",
                        "A missed day costs you nothing. Recording is a help to memory, not a measure of holiness.")
                    ViaInfoSection("Private", symbol: "lock",
                        "Your practices, journal, and intentions stay on this device. Only you can see them.")
                    ViaInfoWhy(.graceIsNotAScore, "A rule of life is a help to prayer, not a test. The parish drawing never changes because of what you do privately.")
                }
            }
            ToolbarItem(placement: .primaryAction) {
                Button("Add practice", systemImage: "plus") {
                    isAddingPractice = true
                }
            }
        }
        .sheet(isPresented: $isAddingPractice) {
            addPracticeSheet
                .viaDisplayPreferences()
        }
    }

    // MARK: - Summary

    private var summaryHeader: some View {
        let done = practices.count(where: \.isCompleted)
        let total = practices.count
        let fraction = total == 0 ? 0 : Double(done) / Double(total)
        let categories = Dictionary(grouping: practices, by: \.habit.category)

        // The ring above the words at accessibility sizes, so the date and
        // title have the full width instead of breaking mid-word.
        let layout = dynamicTypeSize.isAccessibilitySize
            ? AnyLayout(VStackLayout(alignment: .leading, spacing: ViaSpacing.standard))
            : AnyLayout(HStackLayout(alignment: .center, spacing: ViaSpacing.large))
        return layout {
            ZStack {
                Circle().stroke(ViaColors.accent.opacity(0.15), lineWidth: 9)
                Circle()
                    .trim(from: 0, to: fraction)
                    .stroke(ViaColors.accent, style: StrokeStyle(lineWidth: 9, lineCap: .round))
                    .rotationEffect(.degrees(-90))
                VStack(spacing: 0) {
                    Text("\(done)")
                        .font(.system(.title, design: .serif).weight(.semibold))
                        .monospacedDigit()
                    Text("of \(total)")
                        .font(.caption)
                        .foregroundStyle(.secondary)
                }
                // Capped to fit inside the ring; VoiceOver reads it in full.
                .dynamicTypeSize(...DynamicTypeSize.xxLarge)
            }
            .frame(width: 86, height: 86)
            .accessibilityElement(children: .ignore)
            .accessibilityLabel("\(done) of \(total) practices recorded today")

            VStack(alignment: .leading, spacing: ViaSpacing.small) {
                Text(today.formatted(.dateTime.weekday(.wide).month(.wide).day()))
                    .viaEyebrow()
                Text(done == total && total > 0 ? "Everything you chose, recorded." : "Your rule of life today")
                    .font(.system(.headline, design: .serif))
                    .fixedSize(horizontal: false, vertical: true)
                // A summary, so it reads as text — not chips that look tappable.
                Text(PracticeCategory.allCases
                    .filter { categories[$0] != nil }
                    .map { category in
                        let items = categories[category] ?? []
                        return "\(category.title) \(items.count(where: \.isCompleted))/\(items.count)"
                    }
                    .joined(separator: " · "))
                    .font(.footnote)
                    .foregroundStyle(.secondary)
                    .fixedSize(horizontal: false, vertical: true)
                if preferences.effectivelyShowsStreaks, streak > 0 {
                    Label("\(streak)-day rhythm", systemImage: "calendar.badge.checkmark")
                        .font(.footnote.weight(.semibold))
                        .foregroundStyle(ViaColors.success)
                }
            }
        }
    }

    private var history: [PracticeDaySummary] {
        (try? environment.practiceEngine.history(days: 7, endingOn: today)) ?? []
    }

    private var streak: Int {
        (try? environment.practiceEngine.currentStreak(endingOn: today)) ?? 0
    }

    private var weekStrip: some View {
        HStack(alignment: .bottom, spacing: ViaSpacing.small) {
            ForEach(history) { day in
                let isToday = Calendar.current.isDateInToday(day.date)
                VStack(spacing: ViaSpacing.xSmall) {
                    ZStack(alignment: .bottom) {
                        Capsule().fill(ViaColors.accent.opacity(0.1))
                        Capsule()
                            .fill(isToday ? ViaColors.accent : ViaColors.accent.opacity(0.55))
                            .frame(height: max(4, 60 * day.fraction))
                    }
                    .frame(width: 22, height: 60)
                    Text(day.date.formatted(.dateTime.weekday(.narrow)))
                        .font(.caption2.weight(isToday ? .bold : .regular))
                        .foregroundStyle(isToday ? .primary : .secondary)
                    Text("\(day.recordedCount)")
                        .font(.caption2)
                        .monospacedDigit()
                        .foregroundStyle(.secondary)
                }
                .frame(maxWidth: .infinity)
                .accessibilityElement(children: .ignore)
                .accessibilityLabel("\(day.date.formatted(.dateTime.weekday(.wide))): \(day.recordedCount) recorded")
            }
        }
    }

    private var journalDetail: String {
        let count = ((try? environment.practiceEngine.reflections()) ?? []).count
        return count == 0 ? "Private reflections" : "\(count) private \(count == 1 ? "reflection" : "reflections")"
    }

    private var intentionsDetail: String {
        let open = ((try? environment.practiceEngine.intentions()) ?? []).count(where: { !$0.isAnswered })
        return open == 0 ? "People and needs you pray for" : "\(open) open"
    }

    private func innerLifeRow(_ title: LocalizedStringResource, detail: LocalizedStringResource, symbol: String, tint: Color) -> some View {
        HStack(spacing: ViaSpacing.medium) {
            Image(systemName: symbol)
                .foregroundStyle(tint)
                .frame(width: 32, height: 32)
                .background(tint.opacity(0.12), in: RoundedRectangle(cornerRadius: 8))
            VStack(alignment: .leading, spacing: 2) {
                Text(title).font(.body.weight(.medium))
                Text(detail).font(.footnote).foregroundStyle(.secondary)
            }
        }
    }

    // MARK: - Add

    private var addPracticeSheet: some View {
        NavigationStack {
            Form {
                // Kind first, as a dropdown: choosing it suggests what to
                // write, and "Something else" covers anything that doesn't fit.
                Section {
                    Picker(selection: $newCategory) {
                        ForEach(PracticeCategory.allCases) { category in
                            Label(category.title, systemImage: category.symbolName)
                                .tag(category)
                        }
                    } label: {
                        // Text only: the chosen value already shows its icon.
                        Text("Kind")
                    }
                    .pickerStyle(.menu)
                    .accessibilityIdentifier("practice.new.category")
                }

                Section("Practice") {
                    TextField(newCategory.titleExample, text: $newTitle)
                    TextField("A short note to yourself (optional)", text: $newDetail, axis: .vertical)
                }
            }
            .navigationTitle("New practice")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") { dismissSheet() }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button("Add") { addPractice() }
                        .disabled(
                            newTitle.trimmingCharacters(in: .whitespaces).isEmpty
                        )
                }
            }
        }
        .presentationDetents([.medium, .large])
    }

    // MARK: - Actions

    private var virtuePoints: Int {
        (try? environment.practiceEngine.virtuePoints(on: today)) ?? 0
    }

    private func toggle(_ practice: DailyPractice) {
        viaAnimated(reduceMotion: reduceMotion) {
            environment.perform {
                try environment.practiceEngine.togglePractice(
                    habitID: practice.habit.id,
                    on: today
                )
            }
        }
    }

    private func archive(_ practice: DailyPractice) {
        viaAnimated(reduceMotion: reduceMotion) {
            environment.perform {
                try environment.practiceEngine.archiveHabit(practice.habit.id)
            }
        }
    }

    private func addPractice() {
        let title = newTitle.trimmingCharacters(in: .whitespacesAndNewlines)
        let detail = newDetail.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !title.isEmpty else { return }

        environment.perform {
            try environment.practiceEngine.addHabit(
                title: title,
                detail: detail.isEmpty ? "At your own pace" : detail,
                category: newCategory
            )
        }
        dismissSheet()
    }

    private func dismissSheet() {
        isAddingPractice = false
        newTitle = ""
        newDetail = ""
        newCategory = .prayer
    }
}
