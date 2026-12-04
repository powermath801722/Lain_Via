//
//  LiturgicalColorsView.swift
//  Lain_Via_Catholic_App_Design_2026
//
//  The colors of the liturgical year: why today wears its color, what each of
//  the Missal's six colors signifies and when it is worn, how a saint's day
//  takes its color, and the signs drawn behind each season.
//
//  Reached from Learn and from the calendar's "What the colors mean".
//

import SwiftUI

struct LiturgicalColorsView: View {
    @Environment(\.liturgicalDay) private var today
    @Environment(\.liturgicalOccasionOverride) private var previewedOccasion

    var body: some View {
        FormationPage(title: "Liturgical colors") {
            VStack(alignment: .leading, spacing: ViaSpacing.xSmall) {
                Text("Why the colors change")
                    .font(.system(.title2, design: .serif))
                    .fixedSize(horizontal: false, vertical: true)
                Text("The color of the priest’s vestments tells the faithful, before a word is spoken, what the Church is celebrating and how — in waiting, in sorrow, or in joy.")
                    .viaSupporting()
            }

            StudyStatusNote()

            if let today {
                todayBlock(today)
            }

            ForEach(LiturgicalColorGuide.colors) { note in
                colorCard(note)
            }

            StudyBlock(eyebrow: "Festive vestments", title: "Gold and silver", tint: ViaColors.brass) {
                Text(LiturgicalColorGuide.festiveVestments).viaSupporting()
            }

            StudyBlock(eyebrow: "Saints’ days", title: "How a saint’s day takes its color", tint: ViaColors.brass) {
                StudyBulletList(items: LiturgicalColorGuide.saintsRules, tint: ViaColors.brass)
            }

            StudyBlock(eyebrow: "A common question", title: "Is blue a liturgical color?", tint: ViaColors.brass) {
                Text(LiturgicalColorGuide.aboutBlue).viaSupporting()
            }

            StudyBlock(eyebrow: "Read the sources", title: "Where this comes from", tint: ViaColors.brass) {
                StudySourcesList(sources: LiturgicalColorGuide.sources, tint: ViaColors.brass)
            }
        }
        .toolbar {
            ToolbarItem(placement: .topBarTrailing) {
                ViaInfoButton("About the drawings", title: "What the background shows") {
                    ViaInfoSection("Signs of the seasons", symbol: "paintbrush") {
                        ViaInfoList(items: LiturgicalOccasion.allCases.map { .verbatim("\($0.title): \($0.artworkDescription)") })
                    }
                    ViaInfoSection("Turning them off", symbol: "eye.slash",
                        "Settings › Liturgical calendar › Appearance › Seasonal drawings.")
                }
            }
        }
    }

    private func todayBlock(_ day: LiturgicalDay) -> some View {
        let theme = LiturgicalTheme.resolve(day.color)
        return VStack(alignment: .leading, spacing: ViaSpacing.small) {
            Text(previewedOccasion == nil ? "Today" : "Today, outside the preview").viaEyebrow()
            Text(LiturgicalColorGuide.name(of: day.color))
                .font(.system(.title2, design: .serif))
            Text(LiturgicalColorGuide.reason(for: day))
                .font(.body)
                .fixedSize(horizontal: false, vertical: true)
            Text(day.occasion.artworkDescription)
                .font(.footnote)
                .opacity(0.85)
                .fixedSize(horizontal: false, vertical: true)
        }
        .foregroundStyle(theme.onEmphasisSurface)
        .padding(ViaSpacing.large)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(theme.emphasisSurface, in: RoundedRectangle(cornerRadius: ViaRadius.xLarge, style: .continuous))
        .accessibilityElement(children: .combine)
    }

    private func colorCard(_ note: LiturgicalColorNote) -> some View {
        let theme = LiturgicalTheme.resolve(note.color)
        return VStack(alignment: .leading, spacing: ViaSpacing.medium) {
            HStack(spacing: ViaSpacing.medium) {
                // The vestment as it looks in church — ivory, not grey, for white.
                RoundedRectangle(cornerRadius: 8, style: .continuous)
                    .fill(theme.vestment)
                    .frame(width: 44, height: 44)
                    .overlay {
                        RoundedRectangle(cornerRadius: 8, style: .continuous)
                            .strokeBorder(LiturgicalTheme.haloGold, lineWidth: theme.vestmentNeedsOutline ? 1 : 0)
                    }
                    .accessibilityHidden(true)
                VStack(alignment: .leading, spacing: 2) {
                    Text(note.name).font(.system(.title3, design: .serif))
                    Text(note.signifies).font(.subheadline).foregroundStyle(.secondary)
                        .fixedSize(horizontal: false, vertical: true)
                }
            }
            VStack(alignment: .leading, spacing: ViaSpacing.xSmall) {
                Text("Worn").font(.caption.weight(.semibold)).foregroundStyle(.secondary)
                StudyBulletList(items: note.worn, tint: theme.accent)
            }
            Text(note.why)
                .viaSupporting()
        }
        .padding(ViaSpacing.large)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(ViaColors.surface, in: RoundedRectangle(cornerRadius: ViaRadius.xLarge, style: .continuous))
        .overlay {
            RoundedRectangle(cornerRadius: ViaRadius.xLarge, style: .continuous)
                .strokeBorder(ViaColors.hairline, lineWidth: 1)
        }
        .accessibilityElement(children: .combine)
    }
}

#Preview {
    NavigationStack { LiturgicalColorsView() }
}
