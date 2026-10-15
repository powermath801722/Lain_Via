//
//  FormationView.swift
//  Lain_Via_Catholic_App_Design_2026
//
//  Formation as a map of related ideas, not a locked course grid.
//

import SwiftUI

struct FormationView: View {

    /// Suggested thematic relationships, not a mandatory or exhaustive
    /// theological sequence. A reader may start anywhere.
    private struct Theme: Identifiable {
        let id: Int
        let title: String
        let subtitle: String
        let symbol: String
    }

    private let themes: [Theme] = [
        Theme(id: 1, title: "Prayer", subtitle: "Learning to attend", symbol: "hands.and.sparkles"),
        Theme(id: 2, title: "Scripture", subtitle: "Encountering the Word", symbol: "text.book.closed"),
        Theme(id: 3, title: "Virtue", subtitle: "Forming habits of the good", symbol: "leaf"),
        Theme(id: 4, title: "Sacramental life", subtitle: "Understanding the Church's sacraments", symbol: "drop"),
        Theme(id: 5, title: "Charity", subtitle: "Responding to the needs of others", symbol: "heart"),
        Theme(id: 6, title: "Mission", subtitle: "Living the faith in the world", symbol: "figure.walk")
    ]

    var body: some View {
        List {
            Section {
                Text("""
                    Formation is an invitation to understand and live the faith more \
                    deeply. It is not a measure of spiritual status, and nothing here \
                    is unlocked by completing something else.
                    """)
                .viaSupporting()
            }

            Section("Explore") {
                ForEach(themes) { theme in
                    HStack(alignment: .top, spacing: ViaSpacing.medium) {
                        Text(String(format: "%02d", theme.id))
                            .font(.caption.weight(.semibold))
                            .monospacedDigit()
                            .foregroundStyle(ViaColors.brass)
                            .accessibilityHidden(true)

                        VStack(alignment: .leading, spacing: ViaSpacing.xSmall) {
                            Label(theme.title, systemImage: theme.symbol)
                                .font(.body.weight(.medium))
                            Text(theme.subtitle)
                                .font(.subheadline)
                                .foregroundStyle(.secondary)
                        }
                    }
                    .accessibilityElement(children: .combine)
                }
            }

            Section {
                NavigationLink {
                    SacramentalLifeView()
                } label: {
                    ViaPlaceholderRow(
                        title: "Sacramental life",
                        systemImage: "drop",
                        detail: "Education, preparation, and parish resources."
                    )
                }
            }

            readingSection
            pipelineSection
            premiumSection
        }
        .navigationTitle("Formation")
    }

    // MARK: - Sections

    @ViewBuilder
    private var readingSection: some View {
        let items = SampleContent.presentableFormationItems

        Section("Reading") {
            if items.isEmpty {
                Text("No reviewed material is available yet.")
                    .viaSupporting()
            } else {
                ForEach(items) { item in
                    VStack(alignment: .leading, spacing: ViaSpacing.xSmall) {
                        Text(item.title).font(.body.weight(.medium))
                        Text(item.summary)
                            .font(.subheadline)
                            .foregroundStyle(.secondary)
                            .fixedSize(horizontal: false, vertical: true)

                        // A source line accompanies every published item.
                        Text(item.citationLine).viaDisclosure()

                        if let reviewer = item.reviewerName, let reviewedAt = item.reviewedAt {
                            Text(
                                "Reviewed by \(reviewer) · \(reviewedAt.formatted(date: .abbreviated, time: .omitted)) · v\(item.contentVersion)"
                            )
                            .font(.caption)
                            .foregroundStyle(.secondary)
                        }
                    }
                    .padding(.vertical, ViaSpacing.xSmall)
                }
            }
        }
    }

    @ViewBuilder
    private var pipelineSection: some View {
        let pending = SampleContent.itemsAwaitingReview

        if !pending.isEmpty {
            Section {
                ForEach(pending) { item in
                    VStack(alignment: .leading, spacing: ViaSpacing.xSmall) {
                        Text(item.title).font(.body.weight(.medium))
                        Label(
                            "Awaiting review",
                            systemImage: "clock.badge.questionmark"
                        )
                        .font(.caption.weight(.medium))
                        .foregroundStyle(ViaColors.warning)
                    }
                    .padding(.vertical, ViaSpacing.xSmall)
                }
            } header: {
                Text("Not yet published")
            } footer: {
                Text("""
                    Material stays here until a qualified reviewer has approved it. \
                    Unreviewed text is never presented as Catholic teaching.
                    """)
            }
        }
    }

    private var premiumSection: some View {
        Section {
            ViaPlaceholderRow(
                title: "Via Formation",
                systemImage: "graduationcap",
                detail: """
                    Long-form audio reflections, guided retreats, and structured \
                    courses with references.
                    """
            )

            Text("""
                A subscription would add depth of educational material. It never \
                gates prayer, the sacraments, parish information, or giving.
                """)
            .viaDisclosure()
        } header: {
            Text("Premium formation")
        } footer: {
            Text("""
                Pricing is not configured in this build. Real prices and billing \
                periods must come from StoreKit, and access must be determined by a \
                verified entitlement rather than a local flag.
                """)
        }
    }
}

/// The seven sacraments, as education and preparation — never as achievements.
struct SacramentalLifeView: View {
    var body: some View {
        List {
            Section {
                Text("""
                    Via can help you understand and prepare for the sacraments, and \
                    find them at a parish. Via does not administer, verify, or record \
                    the reception of any sacrament.
                    """)
                .viaSupporting()
            }

            Section("The seven sacraments") {
                ForEach(Sacrament.allCases) { sacrament in
                    NavigationLink(sacrament.title) {
                        SacramentDetailView(sacrament: sacrament)
                    }
                }
            }
        }
        .navigationTitle("Sacramental life")
        .navigationBarTitleDisplayMode(.inline)
    }
}

struct SacramentDetailView: View {
    let sacrament: Sacrament

    var body: some View {
        List {
            Section("Understand") {
                Text("""
                    What the sacrament is, its place in Catholic life, and the \
                    Church's teaching. Content for this section is pending \
                    theological review.
                    """)
                .viaSupporting()
            }

            Section("Prepare") {
                ViaPlaceholderRow(
                    title: "Private preparation",
                    systemImage: "lock",
                    detail: """
                        An optional examination of conscience and approved \
                        preparation resources. Entries stay on your device.
                        """
                )
            }

            Section("Find") {
                ViaPlaceholderRow(
                    title: "Parish schedules and contact",
                    systemImage: "mappin.and.ellipse",
                    detail: "Published by the parish. See the Parish tab."
                )
            }

            Section {
                ViaPlaceholderRow(
                    title: "Private reflection",
                    systemImage: "square.and.pencil",
                    detail: "A note to yourself, visible only to you."
                )
            } header: {
                Text("Reflect")
            } footer: {
                Text("""
                    A reflection is your own journal entry. It is not a verified \
                    record, and Via makes no claim about whether a sacrament was \
                    received or about anyone's disposition to receive it.
                    """)
            }
        }
        .navigationTitle(sacrament.title)
        .navigationBarTitleDisplayMode(.inline)
    }
}
