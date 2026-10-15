//
//  ParishContextSheet.swift
//  Lain_Via_Catholic_App_Design_2026
//
//  Choosing a context: home parish, a temporary visit, or exploration.
//
//  Changing the active context is a browsing change. It is never presented as
//  joining or leaving a parish.
//

import SwiftUI

struct ParishContextSheet: View {
    let environment: AppEnvironment

    @Environment(\.dismiss) private var dismiss

    @State private var intent: ContextIntent = .visit
    @State private var selectedParishID: UUID?
    @State private var duration: VisitDuration = .week
    @State private var usesCustomRange = false
    @State private var customEnd = Date().addingTimeInterval(7 * 86_400)

    private enum ContextIntent: String, CaseIterable, Identifiable {
        case home
        case visit
        case explore

        var id: String { rawValue }

        var title: String {
            switch self {
            case .home: "Home parish"
            case .visit: "Temporary visit"
            case .explore: "Explore"
            }
        }

        var explanation: String {
            switch self {
            case .home:
                "The parish you belong to. Via shows its events and needs by default."
            case .visit:
                "Browse another parish for a set period. Your home parish is unchanged and the visit ends on its own."
            case .explore:
                "Look at a parish without changing anything at all."
            }
        }
    }

    private var parishes: [ParishReference] {
        (try? environment.parishStore.cachedParishes()) ?? []
    }

    private var homeParishID: UUID? {
        (try? environment.parishStore.parishContext())?.homeParishID
    }

    var body: some View {
        NavigationStack {
            Form {
                Section {
                    Picker("Context", selection: $intent) {
                        ForEach(ContextIntent.allCases) { option in
                            Text(option.title).tag(option)
                        }
                    }
                    .pickerStyle(.segmented)

                    Text(intent.explanation)
                        .viaSupporting()
                }

                Section("Choose a place") {
                    ForEach(parishes) { parish in
                        parishRow(parish)
                    }
                }

                if intent == .visit {
                    visitLengthSection
                }

                Section {
                    Text("""
                        This changes what Via shows you. It is not a record of parish \
                        membership, and Via does not tell a parish that you selected it.
                        """)
                    .viaDisclosure()
                }
            }
            .navigationTitle("Parish context")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") { dismiss() }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button("Confirm") { confirm() }
                        .disabled(!canConfirm)
                }
            }
        }
        .presentationDetents([.large])
    }

    // MARK: - Rows

    private func parishRow(_ parish: ParishReference) -> some View {
        Button {
            selectedParishID = parish.id
        } label: {
            HStack(alignment: .top, spacing: ViaSpacing.medium) {
                Image(
                    systemName: selectedParishID == parish.id
                        ? "largecircle.fill.circle"
                        : "circle"
                )
                .foregroundStyle(
                    selectedParishID == parish.id ? ViaColors.accent : ViaColors.mutedInk
                )
                .accessibilityHidden(true)

                VStack(alignment: .leading, spacing: ViaSpacing.xSmall) {
                    Text(parish.name)
                        .font(.body.weight(.medium))
                        .foregroundStyle(.primary)

                    Text(parish.locationDescription)
                        .font(.subheadline)
                        .foregroundStyle(.secondary)

                    VerificationBadge(level: parish.verification)

                    if parish.id == homeParishID {
                        Label("Your home parish", systemImage: "house")
                            .font(.caption.weight(.medium))
                            .foregroundStyle(ViaColors.success)
                    }
                }

                Spacer(minLength: 0)
            }
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .accessibilityAddTraits(selectedParishID == parish.id ? [.isSelected] : [])
    }

    private var visitLengthSection: some View {
        Section("How long") {
            Picker("Length", selection: $duration) {
                ForEach(VisitDuration.allCases) { option in
                    Text(option.title).tag(option)
                }
            }
            .pickerStyle(.segmented)
            .disabled(usesCustomRange)

            Toggle("Choose an end date", isOn: $usesCustomRange)
                .tint(ViaColors.accent)

            if usesCustomRange {
                DatePicker(
                    "Ends",
                    selection: $customEnd,
                    in: Date()...,
                    displayedComponents: [.date]
                )
            }

            Text("You can return to your home parish at any time.")
                .viaSupporting()
        }
    }

    // MARK: - Actions

    private var canConfirm: Bool {
        guard let selectedParishID else { return false }
        return switch intent {
        // Visiting your own home parish is meaningless, so it is not offered.
        case .visit: selectedParishID != homeParishID
        case .home, .explore: true
        }
    }

    private func confirm() {
        guard let selectedParishID else { return }

        switch intent {
        case .home:
            environment.perform {
                try environment.parishStore.setHomeParish(selectedParishID)
            }

        case .visit:
            let start = Date()
            environment.perform {
                if usesCustomRange {
                    try environment.parishStore.beginVisit(
                        to: selectedParishID,
                        from: start,
                        // Run to the end of the chosen day, not to this moment on it.
                        until: endOfDay(for: customEnd)
                    )
                } else {
                    try environment.parishStore.beginVisit(
                        to: selectedParishID,
                        duration: duration,
                        startingAt: start
                    )
                }
            }

        case .explore:
            // Exploration changes nothing that is stored, by design.
            break
        }

        dismiss()
    }

    private func endOfDay(for date: Date) -> Date {
        let calendar = Calendar.current
        let startOfNextDay = calendar.date(
            byAdding: .day,
            value: 1,
            to: calendar.startOfDay(for: date)
        )
        return startOfNextDay ?? date
    }
}
