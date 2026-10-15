//
//  HomeView.swift
//  Lain_Via_Catholic_App_Design_2026
//
//  Three distinct zones: today's invitation, the next few practices, and the
//  living parish. Not a long stack of identical rounded cards.
//

import SwiftUI

struct HomeView: View {
    let environment: AppEnvironment
    let onSelectPractice: () -> Void
    let onSelectParish: () -> Void
    let onSelectGive: () -> Void

    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    /// How many practices Home shows before deferring to the Practice tab.
    private let previewCount = 3

    private var today: Date { Date() }

    /// Reads use `try?` because they run during view-body evaluation, where
    /// recording an error would mutate observable state mid-update.
    private var practices: [DailyPractice] {
        (try? environment.practiceEngine.dailyPractices(on: today)) ?? []
    }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: ViaSpacing.xLarge) {
                masthead
                invitationZone
                practiceZone
                parishZone
                needZone
            }
            .padding(ViaSpacing.large)
            .viaPage()
        }
        .background(ViaColors.background.ignoresSafeArea())
        .navigationTitle("Via")
        .navigationBarTitleDisplayMode(.inline)
    }

    // MARK: - Zone 1 · Masthead

    private var masthead: some View {
        VStack(alignment: .leading, spacing: ViaSpacing.small) {
            Text("Via · \(today.formatted(.dateTime.weekday(.wide).month(.wide).day()))")
                .viaEyebrow()

            Text("Make room for what matters.")
                .viaDisplay()
        }
        .accessibilityElement(children: .combine)
    }

    // MARK: - Zone 2 · Today's invitation

    @ViewBuilder
    private var invitationZone: some View {
        // Drawn from the reviewed, bundled library — never generated at runtime,
        // so an offline launch still shows approved words (Charter, Principle 4).
        if let invitation = DailyInvitationLibrary.invitation(for: today) {
            VStack(alignment: .leading, spacing: ViaSpacing.medium) {
                Text("Today's invitation")
                    .viaEyebrow()
                    .foregroundStyle(ViaColors.onEmphasisSurface.opacity(0.75))

                Text(invitation.headline)
                    .font(.system(.title, design: .serif))
                    .fixedSize(horizontal: false, vertical: true)

                Text(invitation.body)
                    .viaBody()

                Text(invitation.scriptureReference)
                    .font(.subheadline.weight(.medium))
            }
            .foregroundStyle(ViaColors.onEmphasisSurface)
            .padding(ViaSpacing.large)
            .frame(maxWidth: .infinity, alignment: .leading)
            .background(
                ViaColors.emphasisSurface,
                in: RoundedRectangle(cornerRadius: ViaRadius.xLarge)
            )
            .accessibilityElement(children: .combine)
        }
    }

    // MARK: - Zone 3 · The next few practices

    private var practiceZone: some View {
        VStack(alignment: .leading, spacing: ViaSpacing.medium) {
            HStack(alignment: .firstTextBaseline) {
                Text("Your practices")
                    .font(.title3.weight(.semibold))
                Spacer()
                Text("\(practices.count(where: \.isCompleted)) of \(practices.count)")
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
                    .monospacedDigit()
            }

            ForEach(practices.prefix(previewCount)) { practice in
                PracticeRow(practice: practice) {
                    toggle(practice)
                }
                .padding(.horizontal, ViaSpacing.standard)
                .padding(.vertical, ViaSpacing.small)
                .background(
                    ViaColors.surface,
                    in: RoundedRectangle(cornerRadius: ViaRadius.small)
                )
            }

            if practices.count > previewCount {
                Text("\(practices.count - previewCount) more in Practice")
                    .viaSupporting()
            }

            ViaPrimaryButton(
                title: "View today's practices",
                systemImage: "arrow.right",
                action: onSelectPractice
            )
        }
    }

    // MARK: - Zone 4 · The living parish

    private var parishZone: some View {
        VStack(alignment: .leading, spacing: ViaSpacing.medium) {
            ViaSectionLabel(text: "Your parish")

            // The illustration is a navigation surface, not decoration.
            Button(action: onSelectParish) {
                VStack(alignment: .leading, spacing: ViaSpacing.medium) {
                    ParishIllustration(activity: SampleContent.activity)
                        .frame(height: 190)
                        .clipShape(RoundedRectangle(cornerRadius: ViaRadius.large))

                    VStack(alignment: .leading, spacing: ViaSpacing.xSmall) {
                        Text(parishName)
                            .font(.title3.weight(.semibold))
                            .foregroundStyle(.primary)
                            .fixedSize(horizontal: false, vertical: true)

                        Text("Events, service opportunities, and local needs.")
                            .font(.subheadline)
                            .foregroundStyle(.secondary)
                            .fixedSize(horizontal: false, vertical: true)
                    }
                }
                .contentShape(Rectangle())
            }
            .buttonStyle(.plain)
            .accessibilityElement(children: .combine)
            .accessibilityAddTraits(.isButton)
            .accessibilityHint("Opens the parish tab")

            if isVisiting {
                Label("You are visiting another parish", systemImage: "suitcase.rolling")
                    .font(.footnote.weight(.medium))
                    .foregroundStyle(ViaColors.warning)
            }
        }
    }

    // MARK: - Zone 5 · One concrete need

    @ViewBuilder
    private var needZone: some View {
        if let request = SampleContent.featuredFundingRequest {
            VStack(alignment: .leading, spacing: ViaSpacing.medium) {
                ViaSectionLabel(text: "One concrete need")

                FundingCard(request: request, onOpenDetails: onSelectGive)

                Text(SampleContent.featuredRequestCriteria)
                    .viaDisclosure()
            }
        }
    }

    // MARK: - Helpers

    private var activeContext: ActiveParishContext {
        (try? environment.parishStore.activeContext(at: today)) ?? .none
    }

    private var isVisiting: Bool { activeContext.isVisit }

    private var parishName: String {
        let parish = (try? environment.parishStore.activeParish(at: today)) ?? nil
        return parish?.name ?? "Life around the parish"
    }

    /// Records or undoes a practice, then saves. A personal practice deliberately
    /// does *not* change the parish illustration (Charter, Principle 1).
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
}
