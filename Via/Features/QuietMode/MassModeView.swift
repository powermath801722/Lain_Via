//
//  MassModeView.swift
//  Lain_Via_Catholic_App_Design_2026
//
//  Quiet Mode and Mass Mode are separate experiences that share a visual style:
//  the season's own background, dark and dimmed for church, in the reader's
//  ink, and one info sheet (`MassModeInfo`) that explains them both.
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
    @Environment(\.dynamicTypeSize) private var dynamicTypeSize

    @State private var isWritingReflection = false
    @State private var reflection = ""
    @State private var isShowingPrayer = false

    private var day: LiturgicalDay? { environment.liturgicalCalendar.day(for: Date()) }

    var body: some View {
        ZStack {
            // The season's own page, as everywhere in Via — its wash, today's
            // feast halo, and its drawing — in its dark form: violet in Advent
            // and Lent, sage in Ordinary Time, red on Pentecost.
            ViaScreenBackground()
            // Then dimmed toward the foot of the screen, where the words and
            // buttons sit, so it stays calm enough for a church and the text
            // never competes with the drawing.
            LinearGradient(
                colors: [.black.opacity(0.1), .black.opacity(0.45)],
                startPoint: .top,
                endPoint: .bottom
            )
            .ignoresSafeArea()
            .accessibilityHidden(true)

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
        // Dark whatever the reader's appearance (see `viaDisplayPreferences`),
        // and resolved dark here too, so the season's colors take their
        // night form on this page.
        .environment(\.colorScheme, .dark)
        .preferredColorScheme(.dark)
        .sheet(isPresented: $isWritingReflection) {
            reflectionSheet
                // Dark, like the page it rises over.
                .viaDisplayPreferences(appliesAppearance: false)
        }
    }

    /// Everything on the page, centered when it fits on one screen.
    private var page: some View {
        VStack(spacing: ViaSpacing.large) {
            if !isShowingPrayer { Spacer() }

            VStack(spacing: ViaSpacing.medium) {
                LatinCross()
                    .fill(ViaColors.accent)
                    .frame(width: 34, height: 72)
                    .accessibilityHidden(true)

                Text("Mass Mode")
                    .font(.system(.title2, design: .serif))
                    .foregroundStyle(.primary)

                Text("Via will stay out of the way.")
                    .font(.subheadline)
                    .multilineTextAlignment(.center)
                    .fixedSize(horizontal: false, vertical: true)
                    .foregroundStyle(.secondary)

                if let day {
                    HStack(spacing: ViaSpacing.small) {
                        Circle()
                            .fill(LiturgicalTheme.resolve(day.color).vestment)
                            .frame(width: 8, height: 8)
                            .accessibilityHidden(true)
                        Text(day.title)
                            .font(.system(.footnote, design: .serif))
                            .foregroundStyle(.primary)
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
                        .foregroundStyle(ViaColors.accent)
                        .multilineTextAlignment(.center)
                        .fixedSize(horizontal: false, vertical: true)
                }
                .buttonStyle(.plain)

                if isShowingPrayer {
                    // The whole prayer, every line; the page scrolls
                    // around it at large text sizes.
                    VStack(spacing: ViaSpacing.medium) {
                            Text(prayer.title)
                                .font(.system(.title3, design: .serif).weight(.semibold))
                                .foregroundStyle(ViaColors.accent)
                            Text(prayer.text)
                                .font(.system(.body, design: .serif))
                                .foregroundStyle(.primary)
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
                        .foregroundStyle(ViaColors.onAccent)
                }
                .buttonStyle(.glassProminent)
                .buttonBorderShape(.capsule)
                .controlSize(.large)
                .tint(ViaColors.accent)

                Button { dismiss() } label: {
                    Text("Leave without a reflection")
                        .multilineTextAlignment(.center)
                        .fixedSize(horizontal: false, vertical: true)
                }
                .font(.subheadline)
                .foregroundStyle(.secondary)
                .buttonStyle(.plain)
            }
        }
        .padding(ViaSpacing.large)
        .frame(maxWidth: ViaLayout.readingWidth)
    }

    /// What Mass Mode holds back, hidden while the prayer is open.
    private var suppressionNotes: some View {
        VStack(spacing: ViaSpacing.medium) {
            VStack(alignment: .leading, spacing: ViaSpacing.small) {
                suppressionRow("No donation prompts")
                suppressionRow("No points, streaks, or badges")
                suppressionRow("No promotional notifications from Via")
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            .padding(dynamicTypeSize.isAccessibilitySize ? ViaSpacing.medium : ViaSpacing.standard)
            // A dark card washed with the season's accent, so it belongs to
            // the page around it in every season — the emphasis surface is
            // ivory in Christmas and Easter Time — with the reader's ink on top.
            .background {
                RoundedRectangle(cornerRadius: ViaRadius.large)
                    .fill(ViaColors.surface.opacity(0.8))
                    .overlay {
                        RoundedRectangle(cornerRadius: ViaRadius.large)
                            .fill(ViaColors.accent.opacity(0.1))
                    }
            }
            .overlay {
                RoundedRectangle(cornerRadius: ViaRadius.large)
                    .strokeBorder(ViaColors.accent.opacity(0.3), lineWidth: 1)
            }

            // An honest limit, in a line; the rest is in the info sheet.
            ViaInfoLine(
                "Your device’s notifications and Focus are unchanged.",
                label: "About Mass Mode",
                title: "About Mass Mode",
                identifier: "massMode.info"
            ) {
                MassModeInfo()
            }
        }
    }

    /// A checkmark and what is held back. At the largest text sizes the mark
    /// sits above the words, so "notifications" keeps the card's full width
    /// instead of breaking mid-word beside it.
    @ViewBuilder
    private func suppressionRow(_ text: LocalizedStringResource) -> some View {
        Group {
            if dynamicTypeSize.isAccessibilitySize {
                VStack(alignment: .leading, spacing: ViaSpacing.xSmall) {
                    Image(systemName: "checkmark")
                        .foregroundStyle(ViaColors.accent)
                        .accessibilityHidden(true)
                    Text(text)
                }
            } else {
                Label {
                    Text(text)
                } icon: {
                    Image(systemName: "checkmark")
                        .foregroundStyle(ViaColors.accent)
                }
            }
        }
        .font(.subheadline)
        .foregroundStyle(.primary)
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
                    ViaInfoLine("Optional, and visible only to you.", label: "About reflections", title: "About your reflection") {
                        ViaInfoSection("Where it goes", symbol: "book.closed",
                            "A saved reflection goes to your private journal in Practice.")
                        ViaInfoSection("Who can read it", symbol: "lock",
                            "Only you. Via doesn’t send reflections to a parish, to another person, or to an AI service.")
                        ViaInfoWhy(.innerLifeIsYours, "What you carry away from Mass is yours alone.")
                    }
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

/// What Mass Mode and Quiet Mode do and don't do — shared by Mass Mode and
/// the Quiet Mode & Mass Mode settings.
struct MassModeInfo: View {
    var body: some View {
        ViaInfoSection("Mass Mode", symbol: "moon.stars",
            "A still, dark page for the length of Mass: no donation prompts, no points, streaks, or badges, and no promotional notifications from Via.",
            "End it afterward to write a private reflection, or leave without one.")
        ViaInfoSection("Quiet Mode", symbol: "speaker.slash",
            "Hides appeals and offers throughout Via — the funding request on Home and the offer of plans in Learn — until you turn it off.")
        ViaInfoSection("An honest limit", symbol: "bell.slash",
            "Both silence only Via’s own prompts. They don’t change your device’s notifications or your Focus settings; use a Focus to silence your iPhone.")
        ViaInfoSection("Never automatic", symbol: "location.slash",
            "Via never turns either on by location. Where you are is no proof that you are at Mass, and guessing would collect sensitive data for no good reason.")
        ViaInfoWhy(.sacramentsAreProtected, "At Mass the app should disappear. Nothing in Via competes with the liturgy, and Via never records that you were there.")
    }
}
