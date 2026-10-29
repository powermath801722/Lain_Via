//
//  FormationComponents.swift
//  Lain_Via_Catholic_App_Design_2026
//
//  The shared visual language of the Formation screens: one palette per theme,
//  a hero header, sourced study blocks, self-review cards, and source lists.
//

import SwiftUI
import UIKit

// MARK: - Themes

/// The six Formation themes, in their suggested — never required — order.
enum FormationTheme: Int, CaseIterable, Identifiable, Hashable {
    case prayer = 1
    case scripture
    case virtue
    case sacramentalLife
    case charity
    case mission

    var id: Int { rawValue }

    var number: String { String(format: "%02d", rawValue) }

    var title: String {
        switch self {
        case .prayer: "Prayer"
        case .scripture: "Scripture"
        case .virtue: "Virtue"
        case .sacramentalLife: "Sacramental life"
        case .charity: "Charity"
        case .mission: "Mission"
        }
    }

    var subtitle: String {
        switch self {
        case .prayer: "Learning to attend"
        case .scripture: "Encountering the Word"
        case .virtue: "Forming habits of the good"
        case .sacramentalLife: "Understanding the Church’s sacraments"
        case .charity: "Responding to the needs of others"
        case .mission: "Living the faith in the world"
        }
    }

    var latinName: String {
        switch self {
        case .prayer: "Oratio"
        case .scripture: "Verbum Dei"
        case .virtue: "Virtus"
        case .sacramentalLife: "Sacramenta"
        case .charity: "Caritas"
        case .mission: "Missio"
        }
    }

    var symbol: String {
        switch self {
        case .prayer: "hands.and.sparkles"
        case .scripture: "text.book.closed"
        case .virtue: "leaf"
        case .sacramentalLife: "drop"
        case .charity: "heart"
        case .mission: "figure.walk"
        }
    }

    /// A short inventory of what the theme contains, counted from the data.
    var highlights: [String] {
        switch self {
        case .prayer:
            ["\(PrayerLibrary.all.count) prayers", "Rosary", "Examen", "Lectio"]
        case .scripture:
            ["73 books", "4 senses", "16-day plan"]
        case .virtue:
            ["\(VirtueCatalog.all.count) virtues", "12 fruits", "8 Beatitudes"]
        case .sacramentalLife:
            ["7 sacraments", "Confession guide"]
        case .charity:
            ["14 works of mercy", "\(CharityStudy.themes.count) social themes", "\(OrganizationDirectory.organizations(in: .charity).count) organizations"]
        case .mission:
            ["\(MissionStudy.patrons.count) patrons", "\(OrganizationDirectory.organizations(in: .mission).count) organizations"]
        }
    }

    /// Accent for symbols and rules on ordinary surfaces. Lightens in the dark.
    var tint: Color {
        switch self {
        case .prayer: Self.dynamic(light: (84, 57, 108), dark: (178, 152, 200))
        case .scripture: Self.dynamic(light: (128, 96, 36), dark: (214, 180, 112))
        case .virtue: Self.dynamic(light: (35, 61, 49), dark: (138, 178, 152))
        case .sacramentalLife: Self.dynamic(light: (34, 70, 118), dark: (140, 172, 214))
        case .charity: Self.dynamic(light: (140, 40, 38), dark: (216, 126, 120))
        case .mission: Self.dynamic(light: (150, 84, 50), dark: (222, 160, 120))
        }
    }

    /// Fixed, deep colors for the hero. White text sits on these in either
    /// appearance, so they do not change with the color scheme.
    var heroColors: [Color] {
        switch self {
        case .prayer: [Self.rgb(84, 57, 108), Self.rgb(40, 27, 56)]
        case .scripture: [Self.rgb(128, 96, 36), Self.rgb(66, 48, 16)]
        case .virtue: [Self.rgb(35, 61, 49), Self.rgb(16, 30, 24)]
        case .sacramentalLife: [Self.rgb(34, 70, 118), Self.rgb(16, 34, 64)]
        case .charity: [Self.rgb(140, 40, 38), Self.rgb(72, 18, 18)]
        case .mission: [Self.rgb(150, 84, 50), Self.rgb(78, 40, 20)]
        }
    }

    private static func rgb(_ r: Double, _ g: Double, _ b: Double) -> Color {
        Color(red: r / 255, green: g / 255, blue: b / 255)
    }

    private static func dynamic(
        light: (Double, Double, Double),
        dark: (Double, Double, Double)
    ) -> Color {
        Color(
            uiColor: UIColor { traits in
                let value = traits.userInterfaceStyle == .dark ? dark : light
                return UIColor(red: value.0 / 255, green: value.1 / 255, blue: value.2 / 255, alpha: 1)
            }
        )
    }
}

// MARK: - Page scaffold

/// The scrolling page every Formation screen sits on.
struct FormationPage<Content: View>: View {
    let title: String
    @ViewBuilder var content: Content

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: ViaSpacing.xLarge) {
                content
            }
            .padding(.horizontal, ViaSpacing.large)
            .padding(.vertical, ViaSpacing.standard)
            .viaPage()
        }
        .background(ViaColors.background.ignoresSafeArea())
        .navigationTitle(title)
        .navigationBarTitleDisplayMode(.inline)
    }
}

// MARK: - Hero

/// The deep, colored masthead at the top of each theme.
struct FormationHero: View {
    let theme: FormationTheme
    var title: String?
    var tagline: String?
    var eyebrow: String?

    var body: some View {
        ZStack(alignment: .bottomLeading) {
            LinearGradient(
                colors: theme.heroColors,
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            )

            // Architectural ornament: an arched window and the theme's symbol,
            // drawn faintly so they never compete with the text.
            GeometryReader { proxy in
                ArchedOpening()
                    .strokeBorder(.white.opacity(0.14), lineWidth: 1.5)
                    .frame(width: 112, height: 168)
                    .position(x: proxy.size.width - 70, y: proxy.size.height * 0.46)

                ArchedOpening()
                    .fill(.white.opacity(0.05))
                    .frame(width: 84, height: 132)
                    .position(x: proxy.size.width - 70, y: proxy.size.height * 0.5)

                Image(systemName: theme.symbol)
                    .font(.system(size: 40, weight: .light))
                    .foregroundStyle(.white.opacity(0.55))
                    .position(x: proxy.size.width - 70, y: proxy.size.height * 0.5)
            }
            .accessibilityHidden(true)

            VStack(alignment: .leading, spacing: ViaSpacing.small) {
                HStack(spacing: ViaSpacing.small) {
                    Text(theme.number)
                        .font(.caption.weight(.bold))
                        .monospacedDigit()
                        .padding(.horizontal, ViaSpacing.small)
                        .padding(.vertical, 2)
                        .background(.white.opacity(0.18), in: Capsule())
                    Text(eyebrow ?? theme.latinName)
                        .font(.caption.weight(.semibold))
                        .tracking(1.4)
                        .textCase(.uppercase)
                        .opacity(0.85)
                }

                Text(title ?? theme.title)
                    .font(.system(.largeTitle, design: .serif))
                    .fixedSize(horizontal: false, vertical: true)

                Text(tagline ?? theme.subtitle)
                    .font(.subheadline)
                    .opacity(0.9)
                    .fixedSize(horizontal: false, vertical: true)
                    .padding(.trailing, 110)
            }
            .foregroundStyle(.white)
            .padding(ViaSpacing.large)
        }
        .frame(minHeight: 210)
        .clipShape(RoundedRectangle(cornerRadius: ViaRadius.xLarge, style: .continuous))
        .accessibilityElement(children: .combine)
    }
}

/// A compact hero for detail pages beneath a theme.
struct FormationDetailHeader: View {
    let theme: FormationTheme
    let eyebrow: String
    let title: String
    var subtitle: String?
    var symbol: String?

    var body: some View {
        HStack(alignment: .top, spacing: ViaSpacing.standard) {
            ZStack {
                ArchedOpening()
                    .fill(
                        LinearGradient(
                            colors: theme.heroColors,
                            startPoint: .top,
                            endPoint: .bottom
                        )
                    )
                Image(systemName: symbol ?? theme.symbol)
                    .font(.title2)
                    .foregroundStyle(.white)
                    .offset(y: 6)
            }
            .frame(width: 56, height: 76)
            .accessibilityHidden(true)

            VStack(alignment: .leading, spacing: ViaSpacing.xSmall) {
                Text(eyebrow).viaEyebrow()
                Text(title)
                    .font(.system(.title, design: .serif))
                    .fixedSize(horizontal: false, vertical: true)
                if let subtitle {
                    Text(subtitle)
                        .font(.subheadline)
                        .foregroundStyle(.secondary)
                        .fixedSize(horizontal: false, vertical: true)
                }
            }
        }
        .accessibilityElement(children: .combine)
    }
}

// MARK: - Review status

/// The status line shown on every study screen (Charter, Principle 4).
struct StudyStatusNote: View {
    var body: some View {
        HStack(alignment: .top, spacing: ViaSpacing.medium) {
            Image(systemName: StudyNotes.mayBePresentedAsTeaching ? "checkmark.seal" : "clock.badge.questionmark")
                .font(.title3)
                .foregroundStyle(ViaColors.warning)
                .accessibilityHidden(true)

            VStack(alignment: .leading, spacing: ViaSpacing.xSmall) {
                Text(StudyNotes.statusTitle)
                    .font(.footnote.weight(.semibold))
                    .foregroundStyle(ViaColors.warning)
                Text(StudyNotes.disclosure)
                    .viaDisclosure()
            }
        }
        .padding(ViaSpacing.standard)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(ViaColors.warning.opacity(0.07), in: RoundedRectangle(cornerRadius: ViaRadius.medium))
        .overlay {
            RoundedRectangle(cornerRadius: ViaRadius.medium)
                .strokeBorder(ViaColors.warning.opacity(0.25), lineWidth: 1)
        }
        .accessibilityElement(children: .combine)
    }
}

// MARK: - Blocks

/// A titled block of study content with a short tinted rule.
struct StudyBlock<Content: View>: View {
    var eyebrow: String?
    let title: String
    var tint: Color = ViaColors.accent
    @ViewBuilder var content: Content

    var body: some View {
        VStack(alignment: .leading, spacing: ViaSpacing.standard) {
            VStack(alignment: .leading, spacing: ViaSpacing.xSmall) {
                if let eyebrow {
                    Text(eyebrow).viaEyebrow()
                }
                Text(title)
                    .font(.system(.title2, design: .serif))
                    .fixedSize(horizontal: false, vertical: true)
                    .accessibilityAddTraits(.isHeader)
                Capsule()
                    .fill(tint)
                    .frame(width: 32, height: 3)
                    .padding(.top, 2)
                    .accessibilityHidden(true)
            }
            content
        }
    }
}

/// Paragraphs with an optional citation beneath them.
struct StudyParagraphs: View {
    let paragraphs: [String]
    var citation: String?

    var body: some View {
        VStack(alignment: .leading, spacing: ViaSpacing.medium) {
            ForEach(Array(paragraphs.enumerated()), id: \.offset) { _, paragraph in
                Text(paragraph).viaBody()
            }
            if let citation {
                CitationLabel(text: citation)
            }
        }
    }
}

/// A source locator, e.g. "CCC 1803 · Philippians 4:8".
struct CitationLabel: View {
    let text: String

    var body: some View {
        Label(text, systemImage: "book.closed")
            .font(.footnote.weight(.medium))
            .foregroundStyle(ViaColors.mutedInk)
            .padding(.horizontal, ViaSpacing.medium)
            .padding(.vertical, ViaSpacing.xSmall + 2)
            .background(ViaColors.hairline.opacity(0.45), in: Capsule())
            .fixedSize(horizontal: false, vertical: true)
            .accessibilityLabel("Source: \(text)")
    }
}

/// A list with tinted markers.
struct StudyBulletList: View {
    let items: [String]
    var tint: Color = ViaColors.accent
    var symbol: String = "circle.fill"
    var symbolScale: Font = .system(size: 6)

    var body: some View {
        VStack(alignment: .leading, spacing: ViaSpacing.small) {
            ForEach(items, id: \.self) { item in
                HStack(alignment: .firstTextBaseline, spacing: ViaSpacing.medium) {
                    Image(systemName: symbol)
                        .font(symbolScale)
                        .foregroundStyle(tint)
                        .accessibilityHidden(true)
                    Text(item).viaBody()
                }
            }
        }
    }
}

/// A raised card that expands to show a `StudySection`.
struct ExpandableStudySection: View {
    let section: StudySection
    var tint: Color = ViaColors.accent
    var index: Int?
    @State var isExpanded: Bool = false

    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            Button {
                viaAnimated(reduceMotion: reduceMotion) { isExpanded.toggle() }
            } label: {
                HStack(alignment: .firstTextBaseline, spacing: ViaSpacing.medium) {
                    if let index {
                        Text(String(format: "%02d", index))
                            .font(.caption.weight(.bold))
                            .monospacedDigit()
                            .foregroundStyle(tint)
                    }
                    Text(section.title)
                        .font(.body.weight(.semibold))
                        .multilineTextAlignment(.leading)
                        .fixedSize(horizontal: false, vertical: true)
                    Spacer(minLength: ViaSpacing.small)
                    Image(systemName: "chevron.down")
                        .font(.footnote.weight(.semibold))
                        .foregroundStyle(.secondary)
                        .rotationEffect(.degrees(isExpanded ? 180 : 0))
                        .accessibilityHidden(true)
                }
                .padding(ViaSpacing.standard)
                .contentShape(Rectangle())
            }
            .buttonStyle(.plain)
            .accessibilityValue(isExpanded ? "Expanded" : "Collapsed")

            if isExpanded {
                VStack(alignment: .leading, spacing: ViaSpacing.medium) {
                    ForEach(Array(section.paragraphs.enumerated()), id: \.offset) { _, paragraph in
                        Text(paragraph).viaBody()
                    }
                    if !section.bullets.isEmpty {
                        StudyBulletList(items: section.bullets, tint: tint)
                    }
                    if let citation = section.citation {
                        CitationLabel(text: citation)
                    }
                }
                .padding([.horizontal, .bottom], ViaSpacing.standard)
                .transition(.opacity)
            }
        }
        .background(ViaColors.surface, in: RoundedRectangle(cornerRadius: ViaRadius.medium))
        .overlay(alignment: .leading) {
            UnevenRoundedRectangle(topLeadingRadius: ViaRadius.medium, bottomLeadingRadius: ViaRadius.medium)
                .fill(tint)
                .frame(width: 4)
                .accessibilityHidden(true)
        }
        .overlay {
            RoundedRectangle(cornerRadius: ViaRadius.medium)
                .strokeBorder(ViaColors.hairline, lineWidth: 1)
        }
    }
}

/// A vertical timeline of numbered steps.
struct NumberedSteps: View {
    let steps: [StudySection]
    var tint: Color = ViaColors.accent

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            ForEach(Array(steps.enumerated()), id: \.element.id) { offset, step in
                HStack(alignment: .top, spacing: ViaSpacing.standard) {
                    VStack(spacing: 0) {
                        Text("\(offset + 1)")
                            .font(.subheadline.weight(.bold))
                            .monospacedDigit()
                            .foregroundStyle(.white)
                            .frame(width: 30, height: 30)
                            .background(tint, in: Circle())
                        if offset < steps.count - 1 {
                            Rectangle()
                                .fill(tint.opacity(0.3))
                                .frame(width: 2)
                                .frame(maxHeight: .infinity)
                        }
                    }
                    .accessibilityHidden(true)

                    VStack(alignment: .leading, spacing: ViaSpacing.xSmall) {
                        Text(step.title)
                            .font(.body.weight(.semibold))
                            .fixedSize(horizontal: false, vertical: true)
                        ForEach(Array(step.paragraphs.enumerated()), id: \.offset) { _, paragraph in
                            Text(paragraph)
                                .font(.subheadline)
                                .foregroundStyle(.secondary)
                                .fixedSize(horizontal: false, vertical: true)
                        }
                        if !step.bullets.isEmpty {
                            StudyBulletList(items: step.bullets, tint: tint)
                        }
                    }
                    .padding(.bottom, ViaSpacing.large)
                    .accessibilityElement(children: .combine)
                    .accessibilityLabel("Step \(offset + 1). \(step.title)")
                }
            }
        }
    }
}

/// A large figure with a label, for the at-a-glance strips.
struct StatTile: View {
    let value: String
    let label: String
    var tint: Color = ViaColors.accent

    var body: some View {
        VStack(alignment: .leading, spacing: ViaSpacing.xSmall) {
            Text(value)
                .font(.system(.title, design: .serif).weight(.semibold))
                .foregroundStyle(tint)
                .monospacedDigit()
            Text(label)
                .font(.caption.weight(.medium))
                .foregroundStyle(.secondary)
                .fixedSize(horizontal: false, vertical: true)
        }
        .padding(ViaSpacing.standard)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(ViaColors.surface, in: RoundedRectangle(cornerRadius: ViaRadius.medium))
        .overlay {
            RoundedRectangle(cornerRadius: ViaRadius.medium)
                .strokeBorder(ViaColors.hairline, lineWidth: 1)
        }
        .accessibilityElement(children: .combine)
    }
}

/// A quiet ornament between major parts of a page.
struct FormationOrnament: View {
    var tint: Color = ViaColors.brass

    var body: some View {
        HStack(spacing: ViaSpacing.medium) {
            Rectangle().fill(ViaColors.hairline).frame(height: 1)
            LatinCross(thickness: 0.3, transomPosition: 0.33)
                .fill(tint)
                .frame(width: 9, height: 14)
            Rectangle().fill(ViaColors.hairline).frame(height: 1)
        }
        .accessibilityHidden(true)
    }
}

// MARK: - Chips

/// A rounded tag.
struct FormationChip: View {
    let text: String
    var symbol: String?
    var tint: Color = ViaColors.accent
    var isSelected: Bool = false

    var body: some View {
        HStack(spacing: ViaSpacing.xSmall) {
            if let symbol {
                Image(systemName: symbol).font(.caption)
            }
            Text(text).font(.footnote.weight(.medium))
        }
        .padding(.horizontal, ViaSpacing.medium)
        .padding(.vertical, ViaSpacing.small - 2)
        .foregroundStyle(isSelected ? Color.white : tint)
        .background(isSelected ? tint : tint.opacity(0.1), in: Capsule())
        .overlay {
            Capsule().strokeBorder(tint.opacity(isSelected ? 0 : 0.25), lineWidth: 1)
        }
    }
}

/// Lays out children left to right, wrapping onto new lines.
struct FlowLayout: Layout {
    var spacing: CGFloat = ViaSpacing.small

    func sizeThatFits(proposal: ProposedViewSize, subviews: Subviews, cache: inout ()) -> CGSize {
        let rows = arrange(proposal: proposal, subviews: subviews)
        let width = rows.map(\.width).max() ?? 0
        let height = rows.map(\.height).reduce(0, +) + spacing * CGFloat(max(rows.count - 1, 0))
        return CGSize(width: proposal.width ?? width, height: height)
    }

    func placeSubviews(in bounds: CGRect, proposal: ProposedViewSize, subviews: Subviews, cache: inout ()) {
        var y = bounds.minY
        for row in arrange(proposal: proposal, subviews: subviews) {
            var x = bounds.minX
            for index in row.indices {
                let size = subviews[index].sizeThatFits(.unspecified)
                subviews[index].place(at: CGPoint(x: x, y: y), proposal: ProposedViewSize(size))
                x += size.width + spacing
            }
            y += row.height + spacing
        }
    }

    private struct Row {
        var indices: [Int] = []
        var width: CGFloat = 0
        var height: CGFloat = 0
    }

    private func arrange(proposal: ProposedViewSize, subviews: Subviews) -> [Row] {
        let maxWidth = proposal.width ?? .infinity
        var rows: [Row] = [Row()]
        for index in subviews.indices {
            let size = subviews[index].sizeThatFits(.unspecified)
            let needed = rows[rows.count - 1].indices.isEmpty ? size.width : rows[rows.count - 1].width + spacing + size.width
            if needed > maxWidth, !rows[rows.count - 1].indices.isEmpty {
                rows.append(Row())
            }
            var row = rows[rows.count - 1]
            row.width = row.indices.isEmpty ? size.width : row.width + spacing + size.width
            row.height = max(row.height, size.height)
            row.indices.append(index)
            rows[rows.count - 1] = row
        }
        return rows.filter { !$0.indices.isEmpty }
    }
}

// MARK: - Self-review cards

/// A horizontal deck of question-and-answer cards. Nothing is scored or saved.
struct StudyCardDeck: View {
    let cards: [StudyCard]
    var tint: Color = ViaColors.accent

    var body: some View {
        VStack(alignment: .leading, spacing: ViaSpacing.medium) {
            ScrollView(.horizontal, showsIndicators: false) {
                LazyHStack(spacing: ViaSpacing.medium) {
                    ForEach(Array(cards.enumerated()), id: \.element.id) { offset, card in
                        FlipStudyCard(card: card, position: offset + 1, total: cards.count, tint: tint)
                            .containerRelativeFrame(.horizontal) { width, _ in width * 0.82 }
                    }
                }
                .scrollTargetLayout()
            }
            .scrollTargetBehavior(.viewAligned)
            .scrollClipDisabled()

            Text("Tap a card to reveal its answer. Nothing is scored or saved.")
                .viaSupporting()
        }
    }
}

private struct FlipStudyCard: View {
    let card: StudyCard
    let position: Int
    let total: Int
    let tint: Color

    @State private var isRevealed = false
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    var body: some View {
        Button {
            if reduceMotion {
                isRevealed.toggle()
            } else {
                withAnimation(.spring(duration: 0.45)) { isRevealed.toggle() }
            }
        } label: {
            ZStack {
                face(isAnswer: false)
                    .opacity(isRevealed ? 0 : 1)
                face(isAnswer: true)
                    .opacity(isRevealed ? 1 : 0)
                    .rotation3DEffect(.degrees(reduceMotion ? 0 : 180), axis: (x: 0, y: 1, z: 0))
            }
            .rotation3DEffect(
                .degrees(isRevealed && !reduceMotion ? 180 : 0),
                axis: (x: 0, y: 1, z: 0)
            )
        }
        .buttonStyle(.plain)
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(isRevealed ? "\(card.answer). Source: \(card.citation)" : card.question)
        .accessibilityHint(isRevealed ? "Shows the question again" : "Reveals the answer")
    }

    private func face(isAnswer: Bool) -> some View {
        VStack(alignment: .leading, spacing: ViaSpacing.medium) {
            HStack {
                Text(isAnswer ? "Answer" : "Question")
                    .font(.caption.weight(.semibold))
                    .tracking(1.2)
                    .textCase(.uppercase)
                Spacer()
                Text("\(position) / \(total)")
                    .font(.caption.weight(.medium))
                    .monospacedDigit()
            }
            .foregroundStyle(isAnswer ? Color.white.opacity(0.85) : ViaColors.mutedInk)

            Text(isAnswer ? card.answer : card.question)
                .font(.system(.title3, design: .serif))
                .fixedSize(horizontal: false, vertical: true)
                .foregroundStyle(isAnswer ? Color.white : Color.primary)

            Spacer(minLength: 0)

            if isAnswer {
                Label(card.citation, systemImage: "book.closed")
                    .font(.footnote.weight(.medium))
                    .foregroundStyle(.white.opacity(0.85))
            } else {
                Label("Tap to reveal", systemImage: "hand.tap")
                    .font(.footnote.weight(.medium))
                    .foregroundStyle(tint)
            }
        }
        .padding(ViaSpacing.large)
        .frame(maxWidth: .infinity, minHeight: 210, alignment: .topLeading)
        .background(
            isAnswer ? AnyShapeStyle(tint) : AnyShapeStyle(ViaColors.surface),
            in: RoundedRectangle(cornerRadius: ViaRadius.large, style: .continuous)
        )
        .overlay {
            RoundedRectangle(cornerRadius: ViaRadius.large, style: .continuous)
                .strokeBorder(isAnswer ? Color.clear : ViaColors.hairline, lineWidth: 1)
        }
    }
}

// MARK: - Sources

/// The primary sources a page was drafted from, with links where reliable.
struct StudySourcesList: View {
    let sources: [StudySource]
    var tint: Color = ViaColors.accent

    var body: some View {
        VStack(spacing: 0) {
            ForEach(Array(sources.enumerated()), id: \.element.id) { offset, source in
                Group {
                    if let url = source.url {
                        Link(destination: url) { row(source, isLink: true) }
                    } else {
                        row(source, isLink: false)
                    }
                }
                if offset < sources.count - 1 {
                    Divider().padding(.leading, 52)
                }
            }
        }
        .background(ViaColors.surface, in: RoundedRectangle(cornerRadius: ViaRadius.medium))
        .overlay {
            RoundedRectangle(cornerRadius: ViaRadius.medium)
                .strokeBorder(ViaColors.hairline, lineWidth: 1)
        }
    }

    private func row(_ source: StudySource, isLink: Bool) -> some View {
        HStack(alignment: .top, spacing: ViaSpacing.medium) {
            Image(systemName: "books.vertical")
                .foregroundStyle(tint)
                .frame(width: 24)
                .accessibilityHidden(true)
            VStack(alignment: .leading, spacing: 2) {
                Text(source.title)
                    .font(.subheadline.weight(.semibold))
                    .foregroundStyle(.primary)
                    .multilineTextAlignment(.leading)
                Text(source.detail)
                    .font(.footnote)
                    .foregroundStyle(.secondary)
                    .multilineTextAlignment(.leading)
            }
            Spacer(minLength: 0)
            if isLink {
                Image(systemName: "arrow.up.right")
                    .font(.footnote.weight(.semibold))
                    .foregroundStyle(.secondary)
                    .accessibilityHidden(true)
            }
        }
        .padding(ViaSpacing.standard)
        .contentShape(Rectangle())
    }
}

/// Scripture passages with a short orientation for each.
struct ScripturePassageList: View {
    let passages: [ScripturePassage]
    var tint: Color = ViaColors.accent

    var body: some View {
        VStack(alignment: .leading, spacing: ViaSpacing.medium) {
            ForEach(passages) { passage in
                HStack(alignment: .top, spacing: ViaSpacing.medium) {
                    Rectangle()
                        .fill(tint)
                        .frame(width: 2)
                        .accessibilityHidden(true)
                    VStack(alignment: .leading, spacing: 2) {
                        Text(passage.reference)
                            .font(.caption.weight(.bold))
                            .foregroundStyle(tint)
                        Text(passage.title)
                            .font(.body.weight(.semibold))
                        Text(passage.note)
                            .font(.subheadline)
                            .foregroundStyle(.secondary)
                            .fixedSize(horizontal: false, vertical: true)
                    }
                }
                .accessibilityElement(children: .combine)
            }
        }
    }
}

// MARK: - Rule of life

/// Practices a reader can add to their own rule of life from a study page.
///
/// Adding is always the reader's choice and is never suggested as a measure of
/// progress. Requires `AppEnvironment` in the SwiftUI environment; without it
/// the list is shown read-only.
struct SuggestedPracticeList: View {
    let practices: [SuggestedPractice]
    var tint: Color = ViaColors.accent

    @Environment(AppEnvironment.self) private var appEnvironment: AppEnvironment?
    @State private var added: Set<String> = []

    private var existingTitles: Set<String> {
        Set(((try? appEnvironment?.practiceEngine.habits()) ?? []).map(\.title))
    }

    var body: some View {
        let existing = existingTitles

        VStack(spacing: ViaSpacing.small) {
            ForEach(practices, id: \.title) { practice in
                let isInRule = existing.contains(practice.title) || added.contains(practice.title)

                HStack(alignment: .center, spacing: ViaSpacing.medium) {
                    Image(systemName: practice.category.symbolName)
                        .font(.body)
                        .foregroundStyle(tint)
                        .frame(width: 36, height: 36)
                        .background(tint.opacity(0.1), in: Circle())
                        .accessibilityHidden(true)

                    VStack(alignment: .leading, spacing: 2) {
                        Text(practice.title).font(.subheadline.weight(.semibold))
                        Text(practice.detail)
                            .font(.footnote)
                            .foregroundStyle(.secondary)
                            .fixedSize(horizontal: false, vertical: true)
                    }

                    Spacer(minLength: 0)

                    if appEnvironment != nil {
                        if isInRule {
                            Label("Added", systemImage: "checkmark")
                                .font(.footnote.weight(.semibold))
                                .foregroundStyle(ViaColors.success)
                        } else {
                            Button {
                                add(practice)
                            } label: {
                                Label("Add", systemImage: "plus")
                                    .font(.footnote.weight(.semibold))
                            }
                            .buttonStyle(.bordered)
                            .tint(tint)
                            .accessibilityLabel("Add \(practice.title) to my rule of life")
                        }
                    }
                }
                .padding(ViaSpacing.medium)
                .background(ViaColors.surface, in: RoundedRectangle(cornerRadius: ViaRadius.small))
                .overlay {
                    RoundedRectangle(cornerRadius: ViaRadius.small)
                        .strokeBorder(ViaColors.hairline, lineWidth: 1)
                }
            }

            Text("Added practices appear in the Practice tab. You can remove them at any time.")
                .viaSupporting()
                .frame(maxWidth: .infinity, alignment: .leading)
        }
    }

    private func add(_ practice: SuggestedPractice) {
        guard let appEnvironment else { return }
        appEnvironment.perform {
            try appEnvironment.practiceEngine.addHabit(
                title: practice.title,
                detail: practice.detail,
                category: practice.category
            )
            added.insert(practice.title)
        }
    }
}

// MARK: - Navigation rows

/// A tappable row with a tinted symbol, used for links within a theme.
struct FormationLinkRow: View {
    let title: String
    var detail: String?
    let symbol: String
    var tint: Color = ViaColors.accent
    var trailing: String?

    var body: some View {
        HStack(spacing: ViaSpacing.medium) {
            Image(systemName: symbol)
                .font(.body.weight(.medium))
                .foregroundStyle(tint)
                .frame(width: 40, height: 40)
                .background(tint.opacity(0.1), in: RoundedRectangle(cornerRadius: ViaRadius.small - 2))
                .accessibilityHidden(true)

            VStack(alignment: .leading, spacing: 2) {
                Text(title)
                    .font(.body.weight(.semibold))
                    .foregroundStyle(.primary)
                    .multilineTextAlignment(.leading)
                    .fixedSize(horizontal: false, vertical: true)
                if let detail {
                    Text(detail)
                        .font(.footnote)
                        .foregroundStyle(.secondary)
                        .multilineTextAlignment(.leading)
                        .fixedSize(horizontal: false, vertical: true)
                }
            }

            Spacer(minLength: 0)

            if let trailing {
                Text(trailing)
                    .font(.caption.weight(.semibold))
                    .foregroundStyle(tint)
            }

            Image(systemName: "chevron.right")
                .font(.footnote.weight(.semibold))
                .foregroundStyle(.tertiary)
                .accessibilityHidden(true)
        }
        .padding(ViaSpacing.medium)
        .background(ViaColors.surface, in: RoundedRectangle(cornerRadius: ViaRadius.medium))
        .overlay {
            RoundedRectangle(cornerRadius: ViaRadius.medium)
                .strokeBorder(ViaColors.hairline, lineWidth: 1)
        }
        .contentShape(Rectangle())
        .accessibilityElement(children: .combine)
    }
}
