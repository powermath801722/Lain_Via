//
//  FormationView.swift
//  Lain_Via_Catholic_App_Design_2026
//
//  Formation as a map of related ideas, not a locked course grid. Each of the
//  six themes opens its own study screen; a reader may start anywhere.
//

import SwiftUI

struct FormationView: View {

    private var today: Date { Date() }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: ViaSpacing.xLarge) {
                masthead
                todayCarousel
                exploreGrid
                guidesSection
                FormationOrnament()
                readingSection
                pipelineSection
                premiumSection
            }
            .padding(ViaSpacing.large)
            .viaPage()
        }
        .background(ViaColors.background.ignoresSafeArea())
        .navigationTitle("Formation")
        .navigationBarTitleDisplayMode(.inline)
    }

    // MARK: - Masthead

    private var masthead: some View {
        VStack(alignment: .leading, spacing: ViaSpacing.small) {
            Text("Formation · \(today.formatted(.dateTime.weekday(.wide).month(.wide).day()))")
                .viaEyebrow()
            Text("Learn the faith, at your own pace.")
                .viaDisplay()
            Text("""
                Formation is an invitation to understand and live the faith more \
                deeply. It is not a measure of spiritual status, and nothing here \
                is unlocked by completing something else.
                """)
            .viaSupporting()
        }
    }

    // MARK: - Today

    private var todayCarousel: some View {
        let mysteries = RosaryMysterySet.suggested(for: today)
        let hour = Calendar.current.component(.hour, from: today)
        let moment = PrayerStudy.rhythm.first { $0.isCurrent(hour: hour) }

        return VStack(alignment: .leading, spacing: ViaSpacing.medium) {
            Text("Today").font(.title3.weight(.semibold))

            ScrollView(.horizontal, showsIndicators: false) {
                LazyHStack(spacing: ViaSpacing.medium) {
                    if let moment {
                        NavigationLink {
                            if let guide = moment.guide {
                                GuidedPrayerView(guide: guide, theme: .prayer)
                            } else if let id = moment.prayerID, let prayer = PrayerLibrary.prayer(id: id) {
                                PrayerDetailView(prayer: prayer)
                            } else {
                                PrayerFormationView()
                            }
                        } label: {
                            todayCard(theme: .prayer, eyebrow: "Pray now · \(moment.time)", title: moment.title, detail: moment.detail, symbol: moment.symbolName)
                        }
                        .buttonStyle(.plain)
                    }

                    NavigationLink {
                        RosaryView(theme: .prayer)
                    } label: {
                        todayCard(theme: .prayer, eyebrow: "Rosary · \(mysteries.traditionalDays)", title: mysteries.title, detail: mysteries.mysteries.map(\.title).prefix(2).joined(separator: " · ") + " …", symbol: mysteries.symbolName)
                    }
                    .buttonStyle(.plain)

                    if let virtue = VirtueCatalog.virtue(for: today) {
                        NavigationLink {
                            VirtueDetailView(virtue: virtue)
                        } label: {
                            todayCard(theme: .virtue, eyebrow: "Virtue of the day", title: virtue.name, detail: virtue.definition, symbol: virtue.family.symbolName)
                        }
                        .buttonStyle(.plain)
                    }

                    if let sunday = MissionStudy.nextWorldMissionSunday(after: today) {
                        NavigationLink {
                            MissionFormationView()
                        } label: {
                            todayCard(theme: .mission, eyebrow: "World Mission Sunday", title: sunday.formatted(.dateTime.month(.wide).day()), detail: "The whole Church prays and gives for the missions.", symbol: "globe.americas")
                        }
                        .buttonStyle(.plain)
                    }
                }
                .scrollTargetLayout()
            }
            .scrollTargetBehavior(.viewAligned)
            .scrollClipDisabled()
        }
    }

    private func todayCard(theme: FormationTheme, eyebrow: String, title: String, detail: String, symbol: String) -> some View {
        VStack(alignment: .leading, spacing: ViaSpacing.small) {
            HStack {
                Image(systemName: symbol)
                    .font(.title3)
                Spacer()
                Text(theme.number)
                    .font(.caption.weight(.bold))
                    .monospacedDigit()
                    .opacity(0.7)
            }
            Spacer(minLength: ViaSpacing.small)
            Text(eyebrow)
                .font(.caption.weight(.semibold))
                .tracking(1)
                .textCase(.uppercase)
                .opacity(0.8)
                .lineLimit(1)
            Text(title)
                .font(.system(.title2, design: .serif))
                .lineLimit(2)
                .fixedSize(horizontal: false, vertical: true)
            Text(detail)
                .font(.footnote)
                .opacity(0.85)
                .lineLimit(2)
        }
        .foregroundStyle(.white)
        .padding(ViaSpacing.standard)
        .frame(width: 250, height: 190, alignment: .topLeading)
        .background(
            LinearGradient(colors: theme.heroColors, startPoint: .topLeading, endPoint: .bottomTrailing),
            in: RoundedRectangle(cornerRadius: ViaRadius.large, style: .continuous)
        )
        .overlay(alignment: .bottomTrailing) {
            ArchedOpening()
                .strokeBorder(.white.opacity(0.12), lineWidth: 1.5)
                .frame(width: 60, height: 90)
                .offset(x: 14, y: 24)
                .clipped()
                .accessibilityHidden(true)
        }
        .clipShape(RoundedRectangle(cornerRadius: ViaRadius.large, style: .continuous))
        .accessibilityElement(children: .combine)
    }

    // MARK: - Explore

    private var exploreGrid: some View {
        VStack(alignment: .leading, spacing: ViaSpacing.medium) {
            HStack(alignment: .firstTextBaseline) {
                Text("Explore").font(.title3.weight(.semibold))
                Spacer()
                Text("Start anywhere").font(.subheadline).foregroundStyle(.secondary)
            }

            LazyVGrid(
                columns: [GridItem(.flexible(), spacing: ViaSpacing.medium), GridItem(.flexible(), spacing: ViaSpacing.medium)],
                spacing: ViaSpacing.medium
            ) {
                ForEach(FormationTheme.allCases) { theme in
                    NavigationLink {
                        FormationThemeDestination(theme: theme)
                    } label: {
                        FormationThemeTile(theme: theme)
                    }
                    .buttonStyle(.plain)
                }
            }
        }
    }

    // MARK: - Guides

    private var guidesSection: some View {
        VStack(alignment: .leading, spacing: ViaSpacing.medium) {
            Text("Guides").font(.title3.weight(.semibold))

            VStack(spacing: ViaSpacing.small) {
                NavigationLink {
                    RosaryView(theme: .prayer)
                } label: {
                    FormationLinkRow(title: "The Holy Rosary", detail: "Mysteries for each day and a guided bead counter", symbol: "circle.dotted", tint: FormationTheme.prayer.tint)
                }
                .buttonStyle(.plain)

                ForEach(GuidedPrayer.allCases) { guide in
                    NavigationLink {
                        GuidedPrayerView(guide: guide, theme: guide == .lectio ? .scripture : .prayer)
                    } label: {
                        FormationLinkRow(
                            title: guide.title,
                            detail: guide.subtitle,
                            symbol: guide.symbolName,
                            tint: (guide == .lectio ? FormationTheme.scripture : .prayer).tint
                        )
                    }
                    .buttonStyle(.plain)
                }

                NavigationLink {
                    ConfessionGuideView()
                } label: {
                    FormationLinkRow(title: "Confession guide", detail: "The rite and an examination of conscience", symbol: "arrow.uturn.backward.circle", tint: FormationTheme.sacramentalLife.tint)
                }
                .buttonStyle(.plain)

                NavigationLink {
                    PrayerLibraryView()
                } label: {
                    FormationLinkRow(title: "Prayer library", detail: "Traditional prayers of the Church", symbol: "books.vertical", tint: FormationTheme.prayer.tint, trailing: "\(PrayerLibrary.all.count)")
                }
                .buttonStyle(.plain)

                NavigationLink {
                    OrganizationDirectoryView(area: .charity, theme: .charity)
                } label: {
                    FormationLinkRow(title: "Catholic charities", detail: "Search by focus, region, and how to help", symbol: "building.2", tint: FormationTheme.charity.tint, trailing: "\(OrganizationDirectory.organizations(in: .charity).count)")
                }
                .buttonStyle(.plain)

                NavigationLink {
                    OrganizationDirectoryView(area: .mission, theme: .mission)
                } label: {
                    FormationLinkRow(title: "Mission organizations", detail: "Lay mission, evangelization, mission dioceses", symbol: "globe.americas", tint: FormationTheme.mission.tint, trailing: "\(OrganizationDirectory.organizations(in: .mission).count)")
                }
                .buttonStyle(.plain)
            }
        }
    }

    // MARK: - Reading

    @ViewBuilder
    private var readingSection: some View {
        let items = SampleContent.presentableFormationItems

        VStack(alignment: .leading, spacing: ViaSpacing.medium) {
            Text("Reviewed reading").font(.title3.weight(.semibold))

            if items.isEmpty {
                Text("No reviewed material is available yet.")
                    .viaSupporting()
            } else {
                ForEach(items) { item in
                    ViaCard(padding: ViaSpacing.standard) {
                        Label("Published", systemImage: "checkmark.seal.fill")
                            .font(.caption.weight(.semibold))
                            .foregroundStyle(ViaColors.success)
                        Text(item.title).font(.system(.title3, design: .serif))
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
                }
            }
        }
    }

    @ViewBuilder
    private var pipelineSection: some View {
        let pending = SampleContent.itemsAwaitingReview

        if !pending.isEmpty {
            VStack(alignment: .leading, spacing: ViaSpacing.medium) {
                Text("Not yet published").font(.title3.weight(.semibold))

                VStack(spacing: ViaSpacing.small) {
                    ForEach(pending) { item in
                        HStack(alignment: .top, spacing: ViaSpacing.medium) {
                            Image(systemName: "clock.badge.questionmark")
                                .foregroundStyle(ViaColors.warning)
                                .accessibilityHidden(true)
                            VStack(alignment: .leading, spacing: ViaSpacing.xSmall) {
                                Text(item.title).font(.body.weight(.medium))
                                Text("Awaiting review")
                                    .font(.caption.weight(.medium))
                                    .foregroundStyle(ViaColors.warning)
                            }
                            Spacer(minLength: 0)
                        }
                        .padding(ViaSpacing.medium)
                        .background(ViaColors.warning.opacity(0.06), in: RoundedRectangle(cornerRadius: ViaRadius.small))
                        .accessibilityElement(children: .combine)
                    }
                }

                Text("""
                    Material stays here until a qualified reviewer has approved it. \
                    Unreviewed text is never presented as Catholic teaching.
                    """)
                .viaSupporting()
            }
        }
    }

    private var premiumSection: some View {
        VStack(alignment: .leading, spacing: ViaSpacing.medium) {
            Text("Premium formation").font(.title3.weight(.semibold))

            ViaCard(padding: ViaSpacing.standard) {
                HStack(spacing: ViaSpacing.medium) {
                    Image(systemName: "graduationcap")
                        .font(.title2)
                        .foregroundStyle(ViaColors.brass)
                        .accessibilityHidden(true)
                    VStack(alignment: .leading, spacing: 2) {
                        Text("Via Formation").font(.system(.title3, design: .serif))
                        Text("Long-form audio reflections, guided retreats, and structured courses with references.")
                            .font(.footnote)
                            .foregroundStyle(.secondary)
                            .fixedSize(horizontal: false, vertical: true)
                    }
                }

                Text("""
                    A subscription would add depth of educational material. It never \
                    gates prayer, the sacraments, parish information, or giving.
                    """)
                .viaDisclosure()
            }

            Text("""
                Pricing is not configured in this build. Real prices and billing \
                periods must come from StoreKit, and access must be determined by a \
                verified entitlement rather than a local flag.
                """)
            .viaSupporting()
        }
    }
}

// MARK: - Theme tile

/// One of the six numbered tiles on the Formation map.
struct FormationThemeTile: View {
    let theme: FormationTheme

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            ZStack(alignment: .topLeading) {
                LinearGradient(colors: theme.heroColors, startPoint: .topLeading, endPoint: .bottomTrailing)

                ArchedOpening()
                    .strokeBorder(.white.opacity(0.15), lineWidth: 1.5)
                    .frame(width: 46, height: 66)
                    .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .bottomTrailing)
                    .offset(x: -14, y: 20)

                Image(systemName: theme.symbol)
                    .font(.title3)
                    .foregroundStyle(.white.opacity(0.9))
                    .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .bottomTrailing)
                    .padding(.trailing, 26)
                    .padding(.bottom, 10)

                VStack(alignment: .leading, spacing: 2) {
                    Text(theme.number)
                        .font(.system(.title, design: .serif).weight(.semibold))
                        .monospacedDigit()
                    Text(theme.latinName)
                        .font(.caption2.weight(.semibold))
                        .tracking(1)
                        .textCase(.uppercase)
                        .opacity(0.8)
                }
                .foregroundStyle(.white)
                .padding(ViaSpacing.medium)
            }
            .frame(height: 96)
            .clipped()
            .accessibilityHidden(true)

            VStack(alignment: .leading, spacing: ViaSpacing.xSmall) {
                Text(theme.title)
                    .font(.headline)
                    .foregroundStyle(.primary)
                    .lineLimit(1)
                    .minimumScaleFactor(0.85)
                Text(theme.subtitle)
                    .font(.caption)
                    .foregroundStyle(.secondary)
                    .lineLimit(2)
                    .fixedSize(horizontal: false, vertical: true)
                Spacer(minLength: ViaSpacing.xSmall)
                Text(theme.highlights.prefix(2).joined(separator: " · "))
                    .font(.caption2.weight(.semibold))
                    .foregroundStyle(theme.tint)
                    .lineLimit(1)
                    .minimumScaleFactor(0.8)
            }
            .padding(ViaSpacing.medium)
            .frame(maxWidth: .infinity, minHeight: 104, alignment: .topLeading)
        }
        .background(ViaColors.surface)
        .clipShape(RoundedRectangle(cornerRadius: ViaRadius.large, style: .continuous))
        .overlay {
            RoundedRectangle(cornerRadius: ViaRadius.large, style: .continuous)
                .strokeBorder(ViaColors.hairline, lineWidth: 1)
        }
        .contentShape(Rectangle())
        .accessibilityElement(children: .ignore)
        .accessibilityLabel("\(theme.number), \(theme.title). \(theme.subtitle)")
        .accessibilityHint(theme.highlights.joined(separator: ", "))
    }
}

/// Routes each Formation theme to its own study screen.
struct FormationThemeDestination: View {
    let theme: FormationTheme

    var body: some View {
        switch theme {
        case .prayer: PrayerFormationView()
        case .scripture: ScriptureFormationView()
        case .virtue: VirtueFormationView()
        case .sacramentalLife: SacramentalLifeView()
        case .charity: CharityFormationView()
        case .mission: MissionFormationView()
        }
    }
}
