//
//  ViaInfo.swift
//  Lain_Via_Catholic_App_Design_2026
//
//  The one way Via explains itself. A page keeps at most a line of how-it-works
//  text; the rest — how a feature works, where its content comes from, what
//  has and hasn't been reviewed, what stays private — waits behind an
//  "info.circle" button that opens a short sheet.
//
//  The sheet is set like the rubrics of a missal: the instructions printed in
//  red beside the texts. Each section's heading is a rubric in today's color,
//  and the notes hang from a thin rule of the same color, so the reader can
//  tell at a glance that this is about the app, not the faith it serves.
//  Prayers, Scripture, and the saints never go here.
//

import SwiftUI

/// An "info.circle" button that opens a `ViaInfoSheet`. Put it in the
/// toolbar, or beside a section's title with `.labelStyle(.iconOnly)`.
struct ViaInfoButton<Content: View>: View {
    /// What VoiceOver reads, e.g. "About this page" or "About giving".
    let label: LocalizedStringResource
    /// The sheet's plain title, e.g. "How giving works".
    let title: LocalizedStringResource
    /// One line under the title saying what the sheet covers.
    var summary: LocalizedStringResource?
    var identifier: String?
    @ViewBuilder let content: () -> Content

    @State private var isPresented = false
    @Environment(\.colorScheme) private var colorScheme

    init(
        _ label: LocalizedStringResource = "About this page",
        title: LocalizedStringResource,
        summary: LocalizedStringResource? = nil,
        identifier: String? = nil,
        @ViewBuilder content: @escaping () -> Content
    ) {
        self.label = label
        self.title = title
        self.summary = summary
        self.identifier = identifier
        self.content = content
    }

    var body: some View {
        Button {
            isPresented = true
        } label: {
            Label {
                Text(label)
            } icon: {
                Image(systemName: "info.circle")
            }
        }
        .accessibilityLabel(Text(label))
        .accessibilityIdentifier(identifier ?? "info.button")
        .sheet(isPresented: $isPresented) {
            ViaInfoSheet(title: title, summary: summary, content: content)
                // The reader's text size and ink, which a sheet doesn't
                // inherit; dark over a dark page, such as Mass Mode.
                .viaDisplayPreferences(appliesAppearance: colorScheme != .dark)
        }
    }
}

/// The one short line a page keeps, with the info button that holds the rest
/// beside it — for footers, disclosures, and notes under a section.
struct ViaInfoLine<Content: View>: View {
    let line: LocalizedStringResource
    let label: LocalizedStringResource
    let title: LocalizedStringResource
    var summary: LocalizedStringResource?
    var identifier: String?
    @ViewBuilder let content: () -> Content

    init(
        _ line: LocalizedStringResource,
        label: LocalizedStringResource = "About this page",
        title: LocalizedStringResource,
        summary: LocalizedStringResource? = nil,
        identifier: String? = nil,
        @ViewBuilder content: @escaping () -> Content
    ) {
        self.line = line
        self.label = label
        self.title = title
        self.summary = summary
        self.identifier = identifier
        self.content = content
    }

    var body: some View {
        HStack(alignment: .firstTextBaseline, spacing: ViaSpacing.small) {
            Text(line)
                .viaDisclosure()
                .frame(maxWidth: .infinity, alignment: .leading)
            ViaInfoButton(label, title: title, summary: summary, identifier: identifier, content: content)
                .labelStyle(.iconOnly)
                .font(.body)
                .foregroundStyle(ViaColors.accent)
                .buttonStyle(.borderless)
                // A full-size target, however small the line beside it.
                .frame(minWidth: 44, minHeight: 44)
                .contentShape(Rectangle())
        }
    }
}

/// The sheet behind every info button: a title, an optional one-line summary,
/// and short `ViaInfoSection`s. Opens at half height and can be pulled up.
struct ViaInfoSheet<Content: View>: View {
    let title: LocalizedStringResource
    var summary: LocalizedStringResource?
    @ViewBuilder let content: () -> Content

    @Environment(\.dismiss) private var dismiss
    @Environment(\.dynamicTypeSize) private var dynamicTypeSize

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: ViaSpacing.large) {
                    header
                    content()
                    FormationOrnament(tint: ViaColors.accent)
                        .padding(.top, ViaSpacing.small)
                }
                .padding(.horizontal, ViaSpacing.large)
                .padding(.vertical, ViaSpacing.standard)
                .viaPage()
            }
            .scrollBounceBehavior(.basedOnSize, axes: .horizontal)
            // The season's color, without the drawing that would sit under
            // the text, and without the page containers' sliding bar: a sheet
            // keeps its Done button in view.
            .background { ViaScreenBackground(usesToday: false, drawsArtwork: false) }
            // Named for VoiceOver and the app switcher; the bar itself shows
            // a small cross, and the serif title opens the sheet.
            .navigationTitle(Text(title))
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .principal) {
                    LatinCross(thickness: 0.3, transomPosition: 0.33)
                        .fill(ViaColors.accent)
                        .frame(width: 10, height: 15)
                        .accessibilityHidden(true)
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button("Done") { dismiss() }
                        .accessibilityIdentifier("info.done")
                }
            }
        }
        .presentationDetents([.medium, .large])
        .presentationDragIndicator(.visible)
    }
}

extension ViaInfoSheet {
    /// An arched window in today's color holding the "i", beside the title in
    /// the house serif — the same arch as the Via mark and Learn's pages.
    private var header: some View {
        // The arch beside the title's first line, however long the summary;
        // above it at the largest sizes, so the title keeps the full width.
        let layout = dynamicTypeSize.isAccessibilitySize
            ? AnyLayout(VStackLayout(alignment: .leading, spacing: ViaSpacing.small))
            : AnyLayout(HStackLayout(alignment: .top, spacing: ViaSpacing.medium))
        return layout {
            ZStack {
                ArchedOpening()
                    .fill(ViaColors.accent.gradient)
                Image(systemName: "info")
                    .font(.callout.weight(.bold))
                    .foregroundStyle(ViaColors.onAccent)
                    .offset(y: 4)
            }
            .frame(width: 30, height: 40)
            .accessibilityHidden(true)

            VStack(alignment: .leading, spacing: 2) {
                Text(title)
                    .font(.system(.title2, design: .serif))
                    .fixedSize(horizontal: false, vertical: true)
                    .accessibilityAddTraits(.isHeader)
                if let summary {
                    Text(summary)
                        .font(.subheadline)
                        .foregroundStyle(.secondary)
                        .fixedSize(horizontal: false, vertical: true)
                }
            }
        }
    }
}

/// The commitments in Via's product charter, which the info sheets name when
/// they explain why Via works the way it does.
enum CharterPrinciple: Int {
    case graceIsNotAScore = 1
    case sacramentsAreProtected
    case charityIsNotACompetition
    case teachingIsReviewed
    case innerLifeIsYours

    var title: LocalizedStringResource {
        switch self {
        case .graceIsNotAScore: "Grace is not a score"
        case .sacramentsAreProtected: "Sacraments are protected"
        case .charityIsNotACompetition: "Charity is not a competition"
        case .teachingIsReviewed: "Teaching is reviewed"
        case .innerLifeIsYours: "Your inner life is yours"
        }
    }
}

/// "Why Via does this": the closing note of an info sheet, tying what the
/// page does to the Charter commitment behind it, marked with a small cross.
struct ViaInfoWhy: View {
    let principle: CharterPrinciple
    let text: LocalizedStringResource

    init(_ principle: CharterPrinciple, _ text: LocalizedStringResource) {
        self.principle = principle
        self.text = text
    }

    var body: some View {
        VStack(alignment: .leading, spacing: ViaSpacing.small) {
            HStack(alignment: .firstTextBaseline, spacing: ViaSpacing.small) {
                LatinCross(thickness: 0.3, transomPosition: 0.33)
                    .fill(ViaColors.accent)
                    .frame(width: 9, height: 14)
                    .accessibilityHidden(true)
                Text("Why Via does this")
                    .font(.subheadline.weight(.semibold))
                    .foregroundStyle(ViaColors.accent)
                    .accessibilityAddTraits(.isHeader)
            }
            Text(text)
                .font(.system(.callout, design: .serif))
                .fixedSize(horizontal: false, vertical: true)
            Text("Charter, principle \(principle.rawValue): \(principle.title)")
                .font(.footnote)
                .foregroundStyle(ViaColors.mutedText)
                .fixedSize(horizontal: false, vertical: true)
        }
        .padding(ViaSpacing.standard)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(ViaColors.accent.opacity(0.08), in: RoundedRectangle(cornerRadius: ViaRadius.medium, style: .continuous))
        .overlay {
            RoundedRectangle(cornerRadius: ViaRadius.medium, style: .continuous)
                .strokeBorder(ViaColors.accent.opacity(0.25), lineWidth: 1)
        }
        .accessibilityElement(children: .combine)
    }
}

/// One rubric of an info sheet: a heading in today's color over a few short
/// lines, hung from a rule of the same color.
struct ViaInfoSection<Content: View>: View {
    let title: LocalizedStringResource
    var symbol: String?
    @ViewBuilder let content: Content

    init(_ title: LocalizedStringResource, symbol: String? = nil, @ViewBuilder content: () -> Content) {
        self.title = title
        self.symbol = symbol
        self.content = content()
    }

    @Environment(\.dynamicTypeSize) private var dynamicTypeSize

    var body: some View {
        HStack(alignment: .top, spacing: dynamicTypeSize.isAccessibilitySize ? ViaSpacing.small : ViaSpacing.medium) {
            Capsule()
                .fill(ViaColors.accent.opacity(0.55))
                .frame(width: 3)
                .accessibilityHidden(true)
            VStack(alignment: .leading, spacing: ViaSpacing.small) {
                heading
                    .font(.subheadline.weight(.semibold))
                    .foregroundStyle(ViaColors.accent)
                    .fixedSize(horizontal: false, vertical: true)
                    // The heading's words alone: a symbol would add its own
                    // name, such as "Love" for the heart.
                    .accessibilityElement(children: .ignore)
                    .accessibilityLabel(Text(title))
                    .accessibilityAddTraits(.isHeader)

                content
                    .font(.callout)
                    .fixedSize(horizontal: false, vertical: true)
            }
            .frame(maxWidth: .infinity, alignment: .leading)
        }
        .fixedSize(horizontal: false, vertical: true)
    }

    /// The symbol beside the heading, or above it at the largest sizes, so a
    /// word like "competition" is never broken to make room for it.
    @ViewBuilder
    private var heading: some View {
        if let symbol {
            if dynamicTypeSize.isAccessibilitySize {
                VStack(alignment: .leading, spacing: ViaSpacing.xSmall) {
                    Image(systemName: symbol).accessibilityHidden(true)
                    Text(title)
                }
            } else {
                Label {
                    Text(title)
                } icon: {
                    Image(systemName: symbol)
                }
            }
        } else {
            Text(title)
        }
    }
}

extension ViaInfoSection where Content == ViaInfoParagraphs {
    /// A rubric of plain paragraphs.
    init(_ title: LocalizedStringResource, symbol: String? = nil, _ paragraphs: LocalizedStringResource...) {
        self.init(title, symbol: symbol) { ViaInfoParagraphs(paragraphs: paragraphs) }
    }
}

/// Short paragraphs, spaced for reading.
struct ViaInfoParagraphs: View {
    let paragraphs: [LocalizedStringResource]

    var body: some View {
        VStack(alignment: .leading, spacing: ViaSpacing.small) {
            ForEach(Array(paragraphs.enumerated()), id: \.offset) { _, paragraph in
                Text(paragraph)
                    .fixedSize(horizontal: false, vertical: true)
            }
        }
    }
}

/// Items of a rubric, each on its own line behind a small mark.
struct ViaInfoList: View {
    let items: [LocalizedStringResource]

    init(_ items: LocalizedStringResource...) {
        self.items = items
    }

    init(items: [LocalizedStringResource]) {
        self.items = items
    }

    var body: some View {
        VStack(alignment: .leading, spacing: ViaSpacing.xSmall) {
            ForEach(Array(items.enumerated()), id: \.offset) { _, item in
                // A bullet set in the text's own font, so it sits on the
                // middle of the first line at every size.
                HStack(alignment: .firstTextBaseline, spacing: ViaSpacing.small) {
                    Text(verbatim: "•")
                        .fontWeight(.bold)
                        .foregroundStyle(ViaColors.accent)
                        .accessibilityHidden(true)
                    Text(item)
                        .fixedSize(horizontal: false, vertical: true)
                }
            }
        }
    }
}

#Preview("Info sheet") {
    ViaInfoSheet(title: "About this page", summary: "What the page does, in a line.") {
        ViaInfoSection("How it works", symbol: "gearshape", "A short paragraph.", "And another.")
        ViaInfoSection("Sources") {
            ViaInfoList("The Catechism", "The Roman Missal")
        }
        ViaInfoWhy(.teachingIsReviewed, "Nothing unreviewed is presented as the Church’s teaching.")
    }
}
