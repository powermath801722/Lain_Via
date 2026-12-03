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
    @Environment(\.viaReduceMotion) private var reduceMotion

    @State private var isWritingReflection = false
    @State private var reflection = ""
    @State private var isShowingPrayer = false

    private var day: LiturgicalDay? { environment.liturgicalCalendar.day(for: Date()) }

    var body: some View {
        ZStack {
            // The season's own page, as everywhere in Via, in its darkest
            // form: violet in Advent and Lent, sage in Ordinary Time — still
            // dim enough for a church.
            ViaScreenBackground()

            // The page scrolls when large text needs more than a screen; the
            // spacers still center it on a screen when it fits.
            GeometryReader { proxy in
                ScrollView {
                    page
                        .frame(maxWidth: .infinity, minHeight: proxy.size.height)
                }
                .scrollBounceBehavior(.basedOnSize)
            }
        }
        .preferredColorScheme(.dark)
        .sheet(isPresented: $isWritingReflection) {
            reflectionSheet
        }
    }

    /// Everything on the page, centered when it fits on one screen.
    private var page: some View {
        VStack(spacing: ViaSpacing.large) {
            if !isShowingPrayer { Spacer() }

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
                    .multilineTextAlignment(.center)
                    .fixedSize(horizontal: false, vertical: true)
                    .foregroundStyle(ViaColors.limestone.opacity(0.75))

                if let day {
                    HStack(spacing: ViaSpacing.small) {
                        Circle()
                            .fill(LiturgicalTheme.resolve(day.color).accent)
                            .frame(width: 8, height: 8)
                        Text(day.title)
                            .font(.system(.footnote, design: .serif))
                            .foregroundStyle(ViaColors.limestone.opacity(0.85))
                            .multilineTextAlignment(.center)
                            .fixedSize(horizontal: false, vertical: true)
                    }
                    .padding(.top, ViaSpacing.small)
                }
            }
            .accessibilityElement(children: .combine)

            if let prayer = PrayerLibrary.prayer(id: "prayer.anima-christi") {
                Button {
                    viaAnimated(reduceMotion: reduceMotion, duration: ViaMotion.quietModeEntry) { isShowingPrayer.toggle() }
                } label: {
                    Label(isShowingPrayer ? "Hide prayer" : "A prayer after Communion", systemImage: "hands.and.sparkles")
                        .font(.footnote.weight(.semibold))
                        .foregroundStyle(ViaColors.brass)
                }
                .buttonStyle(.plain)

                if isShowingPrayer {
                    // The whole prayer, every line; the page scrolls
                    // around it at large text sizes.
                    VStack(spacing: ViaSpacing.medium) {
                            Text(prayer.title)
                                .font(.system(.title3, design: .serif).weight(.semibold))
                                .foregroundStyle(ViaColors.brass)
                            Text(prayer.text)
                                .font(.system(.body, design: .serif))
                                .foregroundStyle(ViaColors.limestone)
                                .multilineTextAlignment(.center)
                                .lineSpacing(4)
                                .fixedSize(horizontal: false, vertical: true)
                    }
                    .frame(maxWidth: .infinity)
                    .transition(.opacity)
                }
            }

            if !isShowingPrayer {
                Spacer()
                suppressionNotes
            }

            VStack(spacing: ViaSpacing.medium) {
                // The whole capsule is the button; before, only the words
                // inside the gold bar answered a tap.
                Button {
                    isWritingReflection = true
                } label: {
                    Text("End Mass Mode")
                        .font(.body.weight(.semibold))
                        .multilineTextAlignment(.center)
                        .fixedSize(horizontal: false, vertical: true)
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, ViaSpacing.xSmall)
                        .foregroundStyle(ViaColors.ink)
                }
                .buttonStyle(.glassProminent)
                .buttonBorderShape(.capsule)
                .controlSize(.large)
                .tint(ViaColors.brass)

                Button { dismiss() } label: {
                    Text("Leave without a reflection")
                        .multilineTextAlignment(.center)
                        .fixedSize(horizontal: false, vertical: true)
                }
                .font(.subheadline)
                .foregroundStyle(ViaColors.limestone.opacity(0.8))
                .buttonStyle(.plain)
            }
        }
        .padding(ViaSpacing.large)
        .frame(maxWidth: ViaLayout.readingWidth)
    }

    /// What Mass Mode holds back, hidden while the prayer is open.
    private var suppressionNotes: some View {
        VStack(spacing: ViaSpacing.large) {
            VStack(alignment: .leading, spacing: ViaSpacing.small) {
                suppressionRow("No donation prompts")
                suppressionRow("No points, streaks, or badges")
                suppressionRow("No promotional notifications from Via")
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            .padding(ViaSpacing.standard)
            // Neutral, so the limestone text reads on every season's page.
            .background(
                ViaColors.surface.opacity(0.8),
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
        }
    }

    private func suppressionRow(_ text: LocalizedStringResource) -> some View {
        Label(text, systemImage: "checkmark")
            .font(.subheadline)
            .foregroundStyle(ViaColors.limestone)
            .fixedSize(horizontal: false, vertical: true)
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
