//
//  OrganizationDirectoryView.swift
//  Lain_Via_Catholic_App_Design_2026
//
//  A searchable, filterable directory of real Catholic organizations, shared by
//  Formation 05 (Charity) and 06 (Mission). Via has no partnership with any of
//  them; every screen says so.
//

import SwiftUI

struct OrganizationDirectoryView: View {
    let area: CatholicOrganization.Area
    let theme: FormationTheme

    @State private var query = OrganizationQuery()

    private var organizations: [CatholicOrganization] {
        OrganizationDirectory.organizations(in: area)
    }

    private var results: [CatholicOrganization] {
        OrganizationDirectory.search(query, in: organizations)
    }

    /// Only offer filters that match at least one organization in this area.
    private var focusOptions: [OutreachFocus] {
        OutreachFocus.allCases.filter { focus in organizations.contains { $0.focus.contains(focus) } }
    }

    var body: some View {
        FormationPage(title: "Organizations") {
            FormationDetailHeader(
                theme: theme,
                eyebrow: "\(theme.number) · \(theme.title)",
                title: area == .charity ? "Catholic charities" : "Catholic missions",
                subtitle: "\(organizations.count) organizations, described from their own public materials.",
                symbol: area == .charity ? "building.2" : "globe.americas"
            )

            filters

            Text(OrganizationDirectory.disclosure).viaDisclosure()

            if results.isEmpty {
                ContentUnavailableView(
                    "No organizations match",
                    systemImage: "line.3.horizontal.decrease.circle",
                    description: Text("Try removing a filter or a search word.")
                )
            } else {
                Text("\(results.count) of \(organizations.count)")
                    .viaEyebrow()
                VStack(spacing: ViaSpacing.small) {
                    ForEach(results) { organization in
                        NavigationLink {
                            OrganizationDetailView(organization: organization, theme: theme)
                        } label: {
                            OrganizationRow(organization: organization, tint: theme.tint)
                        }
                        .buttonStyle(.plain)
                    }
                }
            }
        }
        .searchable(text: $query.text, prompt: "Search by name, place, or work")
    }

    private var filters: some View {
        ScrollView(.horizontal, showsIndicators: false) {
            HStack(spacing: ViaSpacing.small) {
                Menu {
                    Picker("Focus", selection: $query.focus) {
                        Text("Any focus").tag(OutreachFocus?.none)
                        ForEach(focusOptions) { focus in
                            Label(focus.title, systemImage: focus.symbolName).tag(Optional(focus))
                        }
                    }
                } label: {
                    FormationChip(
                        text: query.focus?.title ?? "Focus",
                        symbol: query.focus?.symbolName ?? "line.3.horizontal.decrease",
                        tint: theme.tint,
                        isSelected: query.focus != nil
                    )
                }

                Menu {
                    Picker("Region", selection: $query.region) {
                        Text("Anywhere").tag(OutreachRegion?.none)
                        ForEach(OutreachRegion.allCases) { region in
                            Text(region.title).tag(Optional(region))
                        }
                    }
                } label: {
                    FormationChip(
                        text: query.region?.title ?? "Region",
                        symbol: "globe",
                        tint: theme.tint,
                        isSelected: query.region != nil
                    )
                }

                Menu {
                    Picker("Take part", selection: $query.engagement) {
                        Text("Any way").tag(Engagement?.none)
                        ForEach(Engagement.allCases) { engagement in
                            Label(engagement.title, systemImage: engagement.symbolName).tag(Optional(engagement))
                        }
                    }
                } label: {
                    FormationChip(
                        text: query.engagement?.title ?? "Take part",
                        symbol: query.engagement?.symbolName ?? "hand.raised",
                        tint: theme.tint,
                        isSelected: query.engagement != nil
                    )
                }

                if !query.isEmpty {
                    Button {
                        query = OrganizationQuery()
                    } label: {
                        FormationChip(text: "Clear", symbol: "xmark", tint: ViaColors.mutedInk)
                    }
                    .buttonStyle(.plain)
                }
            }
        }
        .scrollClipDisabled()
    }
}

/// A summary row for one organization.
struct OrganizationRow: View {
    let organization: CatholicOrganization
    let tint: Color

    var body: some View {
        HStack(alignment: .top, spacing: ViaSpacing.medium) {
            OrganizationMonogram(name: organization.name, tint: tint)

            VStack(alignment: .leading, spacing: ViaSpacing.xSmall) {
                Text(organization.name)
                    .font(.body.weight(.semibold))
                    .foregroundStyle(.primary)
                    .multilineTextAlignment(.leading)
                Text("Since \(organization.founded) · \(organization.basedIn)")
                    .font(.caption)
                    .foregroundStyle(.secondary)
                    .multilineTextAlignment(.leading)
                HStack(spacing: ViaSpacing.small) {
                    ForEach(organization.focus.prefix(3)) { focus in
                        Image(systemName: focus.symbolName)
                            .font(.caption)
                            .foregroundStyle(tint)
                            .accessibilityLabel(focus.title)
                    }
                    Text(organization.focus.prefix(2).map(\.title).joined(separator: " · "))
                        .font(.caption.weight(.medium))
                        .foregroundStyle(tint)
                        .lineLimit(1)
                }
            }
            Spacer(minLength: 0)
            Image(systemName: "chevron.right")
                .font(.footnote.weight(.semibold))
                .foregroundStyle(.tertiary)
                .accessibilityHidden(true)
        }
        .padding(ViaSpacing.medium)
        .background(ViaColors.surface, in: RoundedRectangle(cornerRadius: ViaRadius.medium))
        .overlay {
            RoundedRectangle(cornerRadius: ViaRadius.medium).strokeBorder(ViaColors.hairline, lineWidth: 1)
        }
        .contentShape(Rectangle())
        .accessibilityElement(children: .combine)
    }
}

/// Initials in a tinted tile, standing in for a logo Via does not reproduce.
struct OrganizationMonogram: View {
    let name: String
    let tint: Color
    var size: CGFloat = 44

    private var initials: String {
        let words = name
            .split(whereSeparator: { $0 == " " || $0 == "—" || $0 == "-" })
            .filter { word in
                guard let first = word.first else { return false }
                return first.isUppercase
            }
        return words.prefix(2).compactMap { $0.first.map(String.init) }.joined()
    }

    var body: some View {
        Text(initials)
            .font(.system(size: size * 0.36, weight: .semibold, design: .serif))
            .foregroundStyle(tint)
            .frame(width: size, height: size)
            .background(tint.opacity(0.12), in: RoundedRectangle(cornerRadius: size * 0.27))
            .accessibilityHidden(true)
    }
}

struct OrganizationDetailView: View {
    let organization: CatholicOrganization
    let theme: FormationTheme

    var body: some View {
        FormationPage(title: organization.name) {
            HStack(alignment: .top, spacing: ViaSpacing.standard) {
                OrganizationMonogram(name: organization.name, tint: theme.tint, size: 64)
                VStack(alignment: .leading, spacing: ViaSpacing.xSmall) {
                    Text(organization.area == .charity ? "Charity" : "Mission").viaEyebrow()
                    Text(organization.name)
                        .font(.system(.title, design: .serif))
                        .fixedSize(horizontal: false, vertical: true)
                }
            }

            Text(organization.summary).viaBody()

            HStack(spacing: ViaSpacing.small) {
                StatTile(value: organization.founded, label: "Founded", tint: theme.tint)
                StatTile(value: "\(organization.regions.count)", label: organization.regions.count == 1 ? "Region" : "Regions", tint: theme.tint)
            }

            Label(organization.basedIn, systemImage: "mappin.and.ellipse")
                .font(.subheadline.weight(.medium))
                .foregroundStyle(.secondary)

            StudyBlock(eyebrow: "Its work", title: "Focus", tint: theme.tint) {
                FlowLayout(spacing: ViaSpacing.small) {
                    ForEach(organization.focus) { focus in
                        FormationChip(text: focus.title, symbol: focus.symbolName, tint: theme.tint)
                    }
                }
            }

            StudyBlock(eyebrow: "Where", title: "Regions", tint: theme.tint) {
                FlowLayout(spacing: ViaSpacing.small) {
                    ForEach(organization.regions) { region in
                        FormationChip(text: region.title, symbol: "globe", tint: theme.tint)
                    }
                }
            }

            StudyBlock(eyebrow: "How to take part", title: "Ways to help", tint: theme.tint) {
                VStack(spacing: ViaSpacing.small) {
                    ForEach(organization.engagement) { engagement in
                        Label(engagement.title, systemImage: engagement.symbolName)
                            .font(.body.weight(.medium))
                            .padding(ViaSpacing.medium)
                            .frame(maxWidth: .infinity, alignment: .leading)
                            .background(theme.tint.opacity(0.06), in: RoundedRectangle(cornerRadius: ViaRadius.small))
                    }
                }
            }

            Link(destination: organization.website) {
                Label("Visit \(organization.host)", systemImage: "safari")
                    .font(.body.weight(.semibold))
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, ViaSpacing.standard)
                    .background(theme.tint, in: RoundedRectangle(cornerRadius: ViaRadius.small))
                    .foregroundStyle(.white)
            }

            Text(OrganizationDirectory.disclosure).viaDisclosure()
        }
    }
}
