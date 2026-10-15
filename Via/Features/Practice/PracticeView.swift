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

    @Environment(\.accessibilityReduceMotion) private var reduceMotion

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
                Text("""
                    These are practices you choose to record. Nothing here measures \
                    holiness or grace, and a missed day costs you nothing.
                    """)
                .viaSupporting()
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

            // Points appear only if the user asked for them (Charter, Principle 1).
            if preferences.recordsVirtuePoints {
                Section("Virtue Points") {
                    LabeledContent("Recorded today") {
                        Text("\(virtuePoints)").monospacedDigit()
                    }
                    Text(VirtuePointPolicy.disclosure)
                        .viaDisclosure()
                }
            }

            Section {
                Toggle(
                    "Record Virtue Points",
                    isOn: Binding(
                        get: { preferences.recordsVirtuePoints },
                        set: { enabled in
                            var updated = preferences
                            updated.recordsVirtuePoints = enabled
                            savePreferences(updated)
                        }
                    )
                )
                .tint(ViaColors.accent)

                if preferences.recordsVirtuePoints {
                    Toggle(
                        "Show streaks",
                        isOn: Binding(
                            get: { preferences.showsStreaks },
                            set: { enabled in
                                var updated = preferences
                                updated.showsStreaks = enabled
                                savePreferences(updated)
                            }
                        )
                    )
                    .tint(ViaColors.accent)
                }
            } header: {
                Text("Reflection")
            } footer: {
                Text("""
                    Points and streaks are optional. With them off, Via keeps your \
                    records without counting them.
                    """)
            }
        }
        .navigationTitle("Practice")
        .toolbar {
            ToolbarItem(placement: .primaryAction) {
                Button("Add practice", systemImage: "plus") {
                    isAddingPractice = true
                }
            }
        }
        .sheet(isPresented: $isAddingPractice) {
            addPracticeSheet
        }
    }

    // MARK: - Add

    private var addPracticeSheet: some View {
        NavigationStack {
            Form {
                Section("Practice") {
                    TextField("Title", text: $newTitle)
                    TextField("A short note to yourself", text: $newDetail, axis: .vertical)
                }

                Section("Category") {
                    Picker("Category", selection: $newCategory) {
                        ForEach(PracticeCategory.allCases) { category in
                            Label(category.title, systemImage: category.symbolName)
                                .tag(category)
                        }
                    }
                    .pickerStyle(.inline)
                    .labelsHidden()
                }

                Section {
                    Text("""
                        A rule of life is meant to be adapted. Add what you intend to \
                        live, and change it whenever it stops fitting.
                        """)
                    .viaSupporting()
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

    private func savePreferences(_ updated: ReflectionPreferences) {
        environment.perform {
            try environment.parishStore.setReflectionPreferences(updated)
        }
    }

    private func dismissSheet() {
        isAddingPractice = false
        newTitle = ""
        newDetail = ""
        newCategory = .prayer
    }
}
