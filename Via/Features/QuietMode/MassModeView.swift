//
//  MassModeView.swift
//  Lain_Via_Catholic_App_Design_2026
//
//  Quiet Mode and Mass Mode are separate experiences that share a visual style.
//
//  Neither is ever activated by location. Location is not reliable evidence that
//  someone is at Mass, and inferring it would collect sensitive data for no good
//  reason.
//

import SwiftUI

/// A minimal interface for the duration of Mass.
///
/// It suppresses prompts. It does not administer, replace, or record the reception
/// of the Eucharist, and it makes no claim about confession or disposition.
struct MassModeView: View {
    let environment: AppEnvironment

    @Environment(\.dismiss) private var dismiss

    @State private var isWritingReflection = false
    @State private var reflection = ""

    var body: some View {
        ZStack {
            ViaColors.ink.ignoresSafeArea()

            VStack(spacing: ViaSpacing.large) {
                Spacer()

                VStack(spacing: ViaSpacing.medium) {
                    LatinCross()
                        .fill(ViaColors.brass)
                        .frame(width: 34, height: 72)
                        .accessibilityHidden(true)

                    Text("Mass Mode")
                        .font(.system(.title2, design: .serif))
                        .foregroundStyle(ViaColors.limestone)

                    Text("Via will stay out of the way.")
                        .font(.subheadline)
                        .foregroundStyle(ViaColors.limestone.opacity(0.75))
                }
                .accessibilityElement(children: .combine)

                Spacer()

                VStack(alignment: .leading, spacing: ViaSpacing.small) {
                    suppressionRow("No donation prompts")
                    suppressionRow("No points, streaks, or badges")
                    suppressionRow("No promotional notifications from Via")
                }
                .frame(maxWidth: .infinity, alignment: .leading)
                .padding(ViaSpacing.large)
                .background(
                    ViaColors.forest.opacity(0.5),
                    in: RoundedRectangle(cornerRadius: ViaRadius.large)
                )

                // An honest limit: an in-app toggle cannot silence the system.
                Text("""
                    This silences Via's own prompts for this session. It does not \
                    change your device's notifications or your Focus settings.
                    """)
                .font(.footnote)
                .foregroundStyle(ViaColors.limestone.opacity(0.7))
                .fixedSize(horizontal: false, vertical: true)

                VStack(spacing: ViaSpacing.medium) {
                    Button("End Mass Mode") {
                        isWritingReflection = true
                    }
                    .font(.body.weight(.semibold))
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, ViaSpacing.standard)
                    .background(
                        ViaColors.brass,
                        in: RoundedRectangle(cornerRadius: ViaRadius.small)
                    )
                    .foregroundStyle(ViaColors.ink)

                    Button("Leave without a reflection") { dismiss() }
                        .font(.subheadline)
                        .foregroundStyle(ViaColors.limestone.opacity(0.8))
                }
                .buttonStyle(.plain)
            }
            .padding(ViaSpacing.large)
            .frame(maxWidth: ViaLayout.readingWidth)
        }
        .preferredColorScheme(.dark)
        .sheet(isPresented: $isWritingReflection) {
            reflectionSheet
        }
    }

    private func suppressionRow(_ text: String) -> some View {
        Label(text, systemImage: "checkmark")
            .font(.subheadline)
            .foregroundStyle(ViaColors.limestone)
    }

    private var reflectionSheet: some View {
        NavigationStack {
            Form {
                Section {
                    TextField(
                        "Anything you want to remember",
                        text: $reflection,
                        axis: .vertical
                    )
                    .lineLimit(4...12)
                } header: {
                    Text("A private reflection")
                } footer: {
                    Text("""
                        Optional, and visible only to you. Via does not send \
                        reflections to a parish, to another person, or to an AI \
                        service.
                        """)
                }
            }
            .navigationTitle("Afterward")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Skip") { finish(saving: false) }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button("Save") { finish(saving: true) }
                        .disabled(
                            reflection.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
                        )
                }
            }
        }
        .presentationDetents([.medium])
    }

    private func finish(saving: Bool) {
        if saving {
            environment.perform {
                try environment.practiceEngine.saveReflection(reflection, on: Date())
            }
        }
        reflection = ""
        isWritingReflection = false
        dismiss()
    }
}

/// Settings for the distraction-reduced interface used outside Mass.
struct QuietModeSettingsView: View {
    let environment: AppEnvironment

    private var isEnabled: Bool {
        (try? environment.parishStore.isQuietModeEnabled()) ?? false
    }

    var body: some View {
        List {
            Section {
                Toggle(
                    "Quiet Mode",
                    isOn: Binding(
                        get: { isEnabled },
                        set: { enabled in
                            environment.perform {
                                try environment.parishStore.setQuietModeEnabled(enabled)
                            }
                        }
                    )
                )
                .tint(ViaColors.accent)
            } header: {
                Text("A quieter Via")
            } footer: {
                Text("""
                    Quiet Mode removes promotional content, celebration animations, \
                    and attention-seeking badges. Use it for prayer, retreat, or any \
                    time you want less from the app.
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
        .navigationTitle("Quiet Mode")
        .navigationBarTitleDisplayMode(.inline)
    }
}
