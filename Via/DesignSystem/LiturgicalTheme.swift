//
//  LiturgicalTheme.swift
//  Lain_Via_Catholic_App_Design_2026
//
//  The interface takes its accent from the liturgical color of the day.
//
//  The restraint that matters here: the *season* tints the app, it does not
//  repaint it. Backgrounds and body text stay in the Quiet Architecture palette so
//  the app remains legible and recognizably itself in Lent and at Easter alike.
//  Only accents, the emphasis surface, and the seasonal rule change.
//

import SwiftUI
import UIKit

/// A resolved palette for one liturgical color.
nonisolated struct LiturgicalTheme: Equatable, Sendable {
    let color: LiturgicalColor

    /// The accent for tints, filled controls, and the tab bar.
    let accent: Color
    /// Text and symbols drawn on `accent`.
    let onAccent: Color
    /// The deep editorial block used for the daily invitation.
    let emphasisSurface: Color
    /// Text drawn on `emphasisSurface`.
    let onEmphasisSurface: Color
    /// A quiet wash for seasonal banners, safe behind body text.
    let wash: Color

    static func resolve(_ color: LiturgicalColor) -> LiturgicalTheme {
        switch color {
        case .green:
            LiturgicalTheme(
                color: color,
                accent: dynamic(light: rgb(35, 61, 49), dark: rgb(138, 178, 152)),
                onAccent: dynamic(light: rgb(250, 249, 244), dark: rgb(16, 22, 20)),
                emphasisSurface: dynamic(light: rgb(35, 61, 49), dark: rgb(30, 48, 40)),
                onEmphasisSurface: dynamic(light: rgb(250, 249, 244), dark: rgb(236, 238, 232)),
                wash: dynamic(light: rgb(234, 240, 232), dark: rgb(28, 40, 34))
            )
        case .violet:
            LiturgicalTheme(
                color: color,
                accent: dynamic(light: rgb(84, 57, 108), dark: rgb(178, 152, 200)),
                onAccent: dynamic(light: rgb(250, 249, 244), dark: rgb(22, 16, 28)),
                emphasisSurface: dynamic(light: rgb(60, 42, 78), dark: rgb(44, 32, 58)),
                onEmphasisSurface: dynamic(light: rgb(243, 238, 248), dark: rgb(234, 228, 240)),
                wash: dynamic(light: rgb(238, 232, 243), dark: rgb(38, 30, 48))
            )
        case .white:
            // White vestments are rendered with the brass accent: pure white gives
            // nothing to tint a control with.
            LiturgicalTheme(
                color: color,
                accent: dynamic(light: rgb(150, 116, 48), dark: rgb(214, 180, 112)),
                onAccent: dynamic(light: rgb(255, 253, 247), dark: rgb(28, 22, 10)),
                emphasisSurface: dynamic(light: rgb(94, 72, 30), dark: rgb(60, 47, 22)),
                onEmphasisSurface: dynamic(light: rgb(253, 248, 236), dark: rgb(246, 238, 220)),
                wash: dynamic(light: rgb(248, 242, 227), dark: rgb(44, 36, 22))
            )
        case .red:
            LiturgicalTheme(
                color: color,
                accent: dynamic(light: rgb(140, 40, 38), dark: rgb(216, 126, 120)),
                onAccent: dynamic(light: rgb(253, 246, 245), dark: rgb(26, 12, 12)),
                emphasisSurface: dynamic(light: rgb(106, 30, 29), dark: rgb(74, 26, 25)),
                onEmphasisSurface: dynamic(light: rgb(252, 240, 238), dark: rgb(245, 228, 226)),
                wash: dynamic(light: rgb(247, 232, 230), dark: rgb(48, 24, 23))
            )
        case .rose:
            LiturgicalTheme(
                color: color,
                accent: dynamic(light: rgb(165, 86, 106), dark: rgb(226, 158, 176)),
                onAccent: dynamic(light: rgb(255, 250, 251), dark: rgb(30, 14, 18)),
                emphasisSurface: dynamic(light: rgb(126, 64, 82), dark: rgb(88, 46, 58)),
                onEmphasisSurface: dynamic(light: rgb(253, 243, 245), dark: rgb(248, 234, 238)),
                wash: dynamic(light: rgb(250, 237, 240), dark: rgb(52, 30, 37))
            )
        case .gold:
            LiturgicalTheme(
                color: color,
                accent: dynamic(light: rgb(140, 104, 28), dark: rgb(222, 184, 96)),
                onAccent: dynamic(light: rgb(255, 252, 243), dark: rgb(30, 23, 6)),
                emphasisSurface: dynamic(light: rgb(102, 76, 20), dark: rgb(68, 51, 16)),
                onEmphasisSurface: dynamic(light: rgb(254, 248, 232), dark: rgb(249, 240, 216)),
                wash: dynamic(light: rgb(251, 243, 222), dark: rgb(50, 39, 16))
            )
        case .black:
            LiturgicalTheme(
                color: color,
                accent: dynamic(light: rgb(48, 48, 48), dark: rgb(190, 190, 190)),
                onAccent: dynamic(light: rgb(250, 250, 250), dark: rgb(16, 16, 16)),
                emphasisSurface: dynamic(light: rgb(34, 34, 34), dark: rgb(26, 26, 26)),
                onEmphasisSurface: dynamic(light: rgb(242, 242, 242), dark: rgb(232, 232, 232)),
                wash: dynamic(light: rgb(236, 236, 236), dark: rgb(34, 34, 34))
            )
        }
    }

    /// The neutral theme, used before a day has resolved.
    static let fallback = resolve(.green)

    // MARK: Construction

    private static func rgb(_ r: Double, _ g: Double, _ b: Double) -> UIColor {
        UIColor(red: r / 255, green: g / 255, blue: b / 255, alpha: 1)
    }

    private static func dynamic(light: UIColor, dark: UIColor) -> Color {
        Color(
            uiColor: UIColor { traits in
                traits.userInterfaceStyle == .dark ? dark : light
            }
        )
    }
}

// MARK: - Environment

private nonisolated struct LiturgicalThemeKey: EnvironmentKey {
    static let defaultValue = LiturgicalTheme.fallback
}

private nonisolated struct LiturgicalDayKey: EnvironmentKey {
    static let defaultValue: LiturgicalDay? = nil
}

extension EnvironmentValues {
    /// The palette for today's liturgical color.
    ///
    /// `nonisolated` so that `nonisolated` views can form a key path to it: the
    /// default actor isolation would otherwise put these on the main actor.
    nonisolated var liturgicalTheme: LiturgicalTheme {
        get { self[LiturgicalThemeKey.self] }
        set { self[LiturgicalThemeKey.self] = newValue }
    }

    /// Today's resolved liturgical day, where one could be computed.
    nonisolated var liturgicalDay: LiturgicalDay? {
        get { self[LiturgicalDayKey.self] }
        set { self[LiturgicalDayKey.self] = newValue }
    }
}

extension View {
    /// Publishes a day and its palette to the view tree.
    func liturgicalEnvironment(_ day: LiturgicalDay?) -> some View {
        environment(\.liturgicalDay, day)
            .environment(
                \.liturgicalTheme,
                day.map { LiturgicalTheme.resolve($0.color) } ?? .fallback
            )
    }
}

// MARK: - Seasonal rule

/// A thin seasonal rule, drawn under a masthead.
///
/// The one piece of pure decoration that changes with the season, and it is two
/// points tall — the season is meant to be felt, not shouted.
nonisolated struct SeasonalRule: View {
    @Environment(\.liturgicalTheme) private var theme

    var body: some View {
        Rectangle()
            .fill(
                LinearGradient(
                    colors: [theme.accent, theme.accent.opacity(0)],
                    startPoint: .leading,
                    endPoint: .trailing
                )
            )
            .frame(height: 2)
            .accessibilityHidden(true)
    }
}

/// A compact banner naming the day, its season, and its color.
nonisolated struct LiturgicalDayBanner: View {
    let day: LiturgicalDay
    var showsColorMeaning: Bool = false

    @Environment(\.liturgicalTheme) private var theme

    var body: some View {
        VStack(alignment: .leading, spacing: ViaSpacing.small) {
            HStack(spacing: ViaSpacing.small) {
                Circle()
                    .fill(theme.accent)
                    .frame(width: 10, height: 10)
                    .accessibilityHidden(true)

                Text(seasonLine)
                    .viaEyebrow()
            }

            Text(day.title)
                .font(.system(.title3, design: .serif))
                .fixedSize(horizontal: false, vertical: true)

            if day.rank >= .feast {
                Text(day.rank.title)
                    .font(.caption.weight(.semibold))
                    .foregroundStyle(theme.accent)
            }

            if showsColorMeaning {
                Text("\(day.color.title) — \(day.color.meaning)")
                    .viaSupporting()
            }

            if let observance = day.universalPenitentialObservance.title,
               let explanation = day.universalPenitentialObservance.explanation {
                VStack(alignment: .leading, spacing: ViaSpacing.xSmall) {
                    Label(observance, systemImage: "circle.lefthalf.filled")
                        .font(.footnote.weight(.semibold))
                        .foregroundStyle(theme.accent)
                    Text(explanation).viaDisclosure()
                }
                .padding(.top, ViaSpacing.xSmall)
            }
        }
        .padding(ViaSpacing.standard)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(theme.wash, in: RoundedRectangle(cornerRadius: ViaRadius.medium))
        .accessibilityElement(children: .combine)
    }

    private var seasonLine: String {
        if let week = day.weekOfSeason, day.season == .ordinaryTime {
            return "\(day.season.title) · Week \(week)"
        }
        if let week = day.weekOfSeason {
            return "\(day.season.title) · Week \(week)"
        }
        return day.season.title
    }
}
