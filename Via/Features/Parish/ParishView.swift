//
//  ParishView.swift
//  Lain_Via_Catholic_App_Design_2026
//
//  Home parish, temporary visits, and exploration — a real context, not a Boolean.
//

import SwiftUI

struct ParishView: View {
    let environment: AppEnvironment

    @State private var isChoosingContext = false

    private var today: Date { Date() }

    private var activeContext: ActiveParishContext {
        (try? environment.parishStore.activeContext(at: today)) ?? .none
    }

    private var activeParish: ParishReference? {
        (try? environment.parishStore.activeParish(at: today)) ?? nil
    }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: ViaSpacing.large) {
                header
                illustration
                contextCard
                scheduleCard
                participationCard
            }
            .padding(ViaSpacing.large)
            .viaPage()
        }
        .background(ViaColors.background.ignoresSafeArea())
        .navigationTitle("Parish")
        .sheet(isPresented: $isChoosingContext) {
            ParishContextSheet(environment: environment)
        }
    }

    // MARK: - Sections

    private var header: some View {
        VStack(alignment: .leading, spacing: ViaSpacing.small) {
            ViaSectionLabel(text: "The living parish")
            Text("A place to belong, serve, and give.")
                .viaDisplay()
        }
        .accessibilityElement(children: .combine)
    }

    private var illustration: some View {
        ParishIllustration(activity: SampleContent.activity)
            .frame(height: 250)
            .clipShape(RoundedRectangle(cornerRadius: ViaRadius.xLarge))
    }

    private var contextCard: some View {
        ViaCard {
            ViaSectionLabel(text: "Your parish context")

            Text(activeParish?.name ?? "No parish chosen")
                .viaHeadline()

            if let activeParish {
                Text(activeParish.locationDescription)
                    .font(.subheadline)
                    .foregroundStyle(.secondary)

                if let diocese = activeParish.dioceseName {
                    Text(diocese)
                        .font(.subheadline)
                        .foregroundStyle(.secondary)
                }

                VerificationBadge(level: activeParish.verification, showsExplanation: true)
            }

            switch activeContext {
            case .visiting(_, let visit):
                let remaining = visit.daysRemaining(at: today)
                Label(
                    remaining == 1
                        ? "Visiting · 1 day left"
                        : "Visiting · \(remaining) days left",
                    systemImage: "suitcase.rolling"
                )
                .font(.footnote.weight(.semibold))
                .foregroundStyle(ViaColors.warning)

                Text("""
                    Your home parish is unchanged. This visit ends on \
                    \(visit.endsAt.formatted(date: .abbreviated, time: .shortened)).
                    """)
                .viaDisclosure()

                Button("Return to my home parish") {
                    environment.perform { try environment.parishStore.endVisit() }
                }
                .font(.body.weight(.semibold))
                .tint(ViaColors.accent)

            case .home:
                Label("Home parish", systemImage: "house")
                    .font(.footnote.weight(.semibold))
                    .foregroundStyle(ViaColors.success)

            case .none:
                Text("Choose a home parish to see its events and needs.")
                    .viaSupporting()
            }

            Button("Change parish context") {
                isChoosingContext = true
            }
            .font(.body.weight(.semibold))
            .tint(ViaColors.accent)
        }
    }

    @ViewBuilder
    private var scheduleCard: some View {
        if let parishID = activeContext.parishID,
           let schedules = SampleContent.schedules[parishID],
           !schedules.isEmpty {
            ViaCard {
                ViaSectionLabel(text: "Liturgical schedule")

                ForEach(schedules) { schedule in
                    VStack(alignment: .leading, spacing: ViaSpacing.xSmall) {
                        Text(schedule.kind.title)
                            .font(.body.weight(.semibold))

                        Text("\(schedule.dayDescription) · \(schedule.timeDescription)")
                            .font(.subheadline)
                            .fixedSize(horizontal: false, vertical: true)

                        // Always shown: a traveller reading a schedule needs to know
                        // which clock it is on.
                        Text(timeZoneDescription(schedule.timeZoneIdentifier))
                            .viaSupporting()

                        VerificationBadge(
                            level: schedule.verification,
                            showsExplanation: schedule.verification < .parishConfirmed
                        )
                    }
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .accessibilityElement(children: .combine)

                    if schedule.id != schedules.last?.id {
                        Divider()
                    }
                }

                Text("Confirm times with the parish before you travel.")
                    .viaDisclosure()
            }
        } else if activeContext.parishID != nil {
            ViaCard {
                ViaSectionLabel(text: "Liturgical schedule")
                Text("This parish has not published a schedule to Via.")
                    .viaSupporting()
            }
        }
    }

    private var participationCard: some View {
        ViaCard {
            ViaSectionLabel(text: "Participation")

            ViaPlaceholderRow(
                title: "Events and liturgical schedules",
                systemImage: "calendar",
                detail: "Prototype: parish event data is not connected yet."
            )
            ViaPlaceholderRow(
                title: "Volunteer opportunities",
                systemImage: "person.2",
                detail: "Prototype: requires an authenticated parish API."
            )
            ViaPlaceholderRow(
                title: "Verified funding requests",
                systemImage: "checkmark.shield",
                detail: "See the Give tab for an illustrative request."
            )
        }
    }

    private func timeZoneDescription(_ identifier: String) -> String {
        guard let zone = TimeZone(identifier: identifier) else {
            return "Times shown in the parish's local time"
        }
        let name = zone.localizedName(for: .generic, locale: .current) ?? identifier
        return zone == .current
            ? "\(name) · your current time zone"
            : "\(name) · not your current time zone"
    }
}
