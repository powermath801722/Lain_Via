//
//  ParishIllustration.swift
//  Lain_Via_Catholic_App_Design_2026
//
//  The signature illustration: five recognizable landmarks of a parish.
//
//  Its states reflect *real community activity only*. Nothing here grows, brightens,
//  or levels up because the user accumulated Virtue Points — that would imply a
//  causal relationship between private prayer and a town's progression
//  (Charter, Principle 1).
//

import SwiftUI

/// What is actually happening around the parish right now.
///
/// Every field corresponds to a verifiable community fact, not to personal activity.
nonisolated struct ParishActivity: Equatable, Sendable {
    /// A parish event is under way, so the hall windows are lit.
    var eventInProgress: Bool = false
    /// A volunteer event has been scheduled.
    var volunteerEventScheduled: Bool = false
    /// The food pantry has an open need.
    var pantryHasOpenNeed: Bool = false
    /// A funding request reached its goal recently.
    var requestRecentlyFulfilled: Bool = false

    static let quiet = ParishActivity()

    var isQuiet: Bool { self == .quiet }

    /// Describes the scene for VoiceOver. Built from state, so the spoken
    /// description never contradicts what a sighted reader sees.
    var accessibilityDescription: String {
        var phrases = [
            "An illustration of a parish: the church and bell tower, the parish hall, a formation building, a courtyard, and a garden."
        ]
        if eventInProgress {
            phrases.append("The parish hall is lit — an event is under way.")
        }
        if volunteerEventScheduled {
            phrases.append("A volunteer event is scheduled.")
        }
        if pantryHasOpenNeed {
            phrases.append("The food pantry has an open need.")
        }
        if requestRecentlyFulfilled {
            phrases.append("A funding request was recently fulfilled.")
        }
        if isQuiet {
            phrases.append("Nothing is scheduled at the moment.")
        }
        return phrases.joined(separator: " ")
    }
}

/// An off-axis architectural composition of the parish.
///
/// Drawn procedurally so the starter app ships with original artwork rather than a
/// placeholder. Replace with commissioned vector artwork in `Assets.xcassets` when
/// it is ready; the state interface stays the same.
struct ParishIllustration: View {
    var activity: ParishActivity = .quiet

    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    var body: some View {
        GeometryReader { proxy in
            let size = proxy.size

            ZStack(alignment: .topLeading) {
                sky
                ground(size)
                formationBuilding(size)
                parishHall(size)
                church(size)
                courtyard(size)
                garden(size)
                markers(size)
            }
            .frame(width: size.width, height: size.height)
            .clipped()
        }
        .animation(
            reduceMotion ? nil : .easeInOut(duration: ViaMotion.parishStateChange),
            value: activity
        )
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(activity.accessibilityDescription)
    }

    // MARK: - Scene

    private var sky: some View {
        LinearGradient(
            colors: [ViaColors.Illustration.skyTop, ViaColors.Illustration.skyBottom],
            startPoint: .topLeading,
            endPoint: .bottomTrailing
        )
    }

    private func ground(_ size: CGSize) -> some View {
        GroundPlane(horizon: 0.64)
            .fill(ViaColors.Illustration.ground)
            .frame(width: size.width, height: size.height)
    }

    /// Landmark 1 — the church, the visual anchor. Placed left of center and
    /// slightly high, so the composition reads as a drawing rather than a dashboard.
    private func church(_ size: CGSize) -> some View {
        ZStack(alignment: .topLeading) {
            // Nave.
            Rectangle()
                .fill(ViaColors.Illustration.stone)
                .frame(width: size.width * 0.26, height: size.height * 0.30)
                .overlay(alignment: .center) {
                    ArchedOpening()
                        .fill(ViaColors.Illustration.timber.opacity(0.75))
                        .frame(width: size.width * 0.05, height: size.height * 0.15)
                        .offset(y: size.height * 0.07)
                }
                .position(x: size.width * 0.33, y: size.height * 0.55)

            // Nave roof.
            Triangle()
                .fill(ViaColors.Illustration.roof)
                .frame(width: size.width * 0.29, height: size.height * 0.12)
                .position(x: size.width * 0.33, y: size.height * 0.34)

            // Bell tower.
            Rectangle()
                .fill(ViaColors.Illustration.stone)
                .frame(width: size.width * 0.10, height: size.height * 0.44)
                .overlay(alignment: .top) {
                    ArchedOpening()
                        .fill(ViaColors.Illustration.timber.opacity(0.6))
                        .frame(width: size.width * 0.04, height: size.height * 0.07)
                        .offset(y: size.height * 0.05)
                }
                .position(x: size.width * 0.17, y: size.height * 0.48)

            // Spire.
            Triangle()
                .fill(ViaColors.Illustration.roof)
                .frame(width: size.width * 0.13, height: size.height * 0.14)
                .position(x: size.width * 0.17, y: size.height * 0.19)

            LatinCross()
                .fill(ViaColors.brass)
                .frame(width: size.width * 0.035, height: size.height * 0.08)
                .position(x: size.width * 0.17, y: size.height * 0.08)
        }
    }

    /// Landmark 2 — the parish hall. Its windows light when an event is under way.
    private func parishHall(_ size: CGSize) -> some View {
        let windowColor = activity.eventInProgress
            ? ViaColors.Illustration.litWindow
            : ViaColors.Illustration.timber.opacity(0.45)

        return ZStack(alignment: .topLeading) {
            Rectangle()
                .fill(ViaColors.Illustration.hall)
                .frame(width: size.width * 0.22, height: size.height * 0.22)
                .overlay(alignment: .center) {
                    HStack(spacing: size.width * 0.018) {
                        ForEach(0..<3, id: \.self) { _ in
                            Rectangle()
                                .fill(windowColor)
                                .frame(
                                    width: size.width * 0.035,
                                    height: size.height * 0.07
                                )
                        }
                    }
                    .offset(y: -size.height * 0.01)
                }
                .position(x: size.width * 0.56, y: size.height * 0.61)

            Rectangle()
                .fill(ViaColors.Illustration.timber)
                .frame(width: size.width * 0.24, height: size.height * 0.022)
                .position(x: size.width * 0.56, y: size.height * 0.49)
        }
    }

    /// Landmark 3 — the learning and formation space.
    private func formationBuilding(_ size: CGSize) -> some View {
        ZStack(alignment: .topLeading) {
            Rectangle()
                .fill(ViaColors.Illustration.stone)
                .frame(width: size.width * 0.15, height: size.height * 0.17)
                .overlay(alignment: .center) {
                    Rectangle()
                        .fill(
                            activity.volunteerEventScheduled
                                ? ViaColors.Illustration.litWindow
                                : ViaColors.Illustration.timber.opacity(0.4)
                        )
                        .frame(width: size.width * 0.05, height: size.height * 0.055)
                }
                .position(x: size.width * 0.80, y: size.height * 0.60)

            Triangle()
                .fill(ViaColors.Illustration.roof.opacity(0.9))
                .frame(width: size.width * 0.17, height: size.height * 0.08)
                .position(x: size.width * 0.80, y: size.height * 0.48)
        }
    }

    /// Landmark 4 — the garden and food pantry, in the foreground at the right.
    ///
    /// Drawn after the buildings so the planting stands in front of them, which is
    /// what gives the composition its depth.
    private func garden(_ size: CGSize) -> some View {
        ZStack(alignment: .topLeading) {
            // Planting rows, receding toward the right edge.
            ForEach(0..<4, id: \.self) { index in
                let offset = CGFloat(index)
                Capsule()
                    .fill(ViaColors.Illustration.groundShadow)
                    .frame(width: size.width * 0.17, height: size.height * 0.015)
                    .position(
                        x: size.width * (0.80 + offset * 0.02),
                        y: size.height * (0.80 + offset * 0.055)
                    )
            }

            // Orchard.
            ForEach(0..<3, id: \.self) { index in
                let offset = CGFloat(index)
                Circle()
                    .fill(ViaColors.Illustration.foliage.opacity(0.92))
                    .frame(width: size.width * 0.08)
                    .overlay(alignment: .bottom) {
                        Rectangle()
                            .fill(ViaColors.Illustration.timber)
                            .frame(width: size.width * 0.013, height: size.height * 0.055)
                            .offset(y: size.height * 0.045)
                    }
                    .position(
                        x: size.width * (0.64 + offset * 0.10),
                        y: size.height * (index % 2 == 0 ? 0.80 : 0.76)
                    )
            }
        }
    }

    /// Landmark 5 — the courtyard where people gather after Mass.
    ///
    /// Sits between the church and the hall, where a forecourt actually would.
    private func courtyard(_ size: CGSize) -> some View {
        Ellipse()
            .fill(ViaColors.Illustration.stone.opacity(0.7))
            .frame(width: size.width * 0.30, height: size.height * 0.11)
            .overlay {
                Ellipse()
                    .strokeBorder(
                        ViaColors.Illustration.timber.opacity(0.28),
                        lineWidth: 1
                    )
            }
            .position(x: size.width * 0.37, y: size.height * 0.83)
    }

    /// State markers for community facts. Each carries a symbol as well as a color,
    /// so the meaning does not depend on color alone.
    private func markers(_ size: CGSize) -> some View {
        ZStack(alignment: .topLeading) {
            if activity.pantryHasOpenNeed {
                marker(
                    systemImage: "basket",
                    tint: ViaColors.warning,
                    size: size
                )
                .position(x: size.width * 0.74, y: size.height * 0.67)
            }

            if activity.requestRecentlyFulfilled {
                marker(
                    systemImage: "checkmark.seal.fill",
                    tint: ViaColors.success,
                    size: size
                )
                .position(x: size.width * 0.33, y: size.height * 0.40)
            }

            if activity.volunteerEventScheduled {
                marker(
                    systemImage: "person.2.fill",
                    tint: ViaColors.forest,
                    size: size
                )
                .position(x: size.width * 0.88, y: size.height * 0.50)
            }
        }
    }

    private func marker(
        systemImage: String,
        tint: Color,
        size: CGSize
    ) -> some View {
        Image(systemName: systemImage)
            .font(.system(size: max(10, size.height * 0.07)))
            .foregroundStyle(.white)
            .padding(size.height * 0.03)
            .background(tint, in: Circle())
            .overlay {
                Circle().strokeBorder(.white.opacity(0.85), lineWidth: 1.5)
            }
    }
}

#Preview("Quiet parish") {
    ParishIllustration()
        .frame(height: 220)
        .clipShape(RoundedRectangle(cornerRadius: ViaRadius.large))
        .padding()
}

#Preview("Active parish") {
    ParishIllustration(
        activity: ParishActivity(
            eventInProgress: true,
            volunteerEventScheduled: true,
            pantryHasOpenNeed: true,
            requestRecentlyFulfilled: true
        )
    )
    .frame(height: 220)
    .clipShape(RoundedRectangle(cornerRadius: ViaRadius.large))
    .padding()
}
