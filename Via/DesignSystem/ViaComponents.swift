//
//  ViaComponents.swift
//  Lain_Via_Catholic_App_Design_2026
//

import SwiftUI

/// A raised editorial surface.
struct ViaCard<Content: View>: View {
    var padding: CGFloat = ViaSpacing.large
    @ViewBuilder var content: Content

    var body: some View {
        VStack(alignment: .leading, spacing: ViaSpacing.medium) {
            content
        }
        .padding(padding)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(ViaColors.surface, in: RoundedRectangle(cornerRadius: ViaRadius.large))
        .overlay {
            RoundedRectangle(cornerRadius: ViaRadius.large)
                .strokeBorder(ViaColors.hairline, lineWidth: 1)
        }
    }
}

/// The filled action button.
struct ViaPrimaryButton: View {
    let title: String
    var systemImage: String?
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            HStack(spacing: ViaSpacing.small) {
                Text(title)
                if let systemImage {
                    Image(systemName: systemImage)
                }
            }
            .font(.body.weight(.semibold))
            .frame(maxWidth: .infinity)
            .padding(.vertical, ViaSpacing.standard)
            .padding(.horizontal, ViaSpacing.large)
            .background(ViaColors.accent, in: RoundedRectangle(cornerRadius: ViaRadius.small))
            .foregroundStyle(ViaColors.onAccent)
            .contentShape(RoundedRectangle(cornerRadius: ViaRadius.small))
        }
        .buttonStyle(.plain)
    }
}

/// A tracked eyebrow label above a section.
struct ViaSectionLabel: View {
    let text: String

    var body: some View {
        Text(text).viaEyebrow()
    }
}

/// Renders a verification level honestly: the label the level is entitled to, plus
/// what it actually means (Charter, "Money").
struct VerificationBadge: View {
    let level: VerificationLevel
    var showsExplanation: Bool = false

    var body: some View {
        VStack(alignment: .leading, spacing: ViaSpacing.xSmall) {
            Label(level.displayLabel, systemImage: level.symbolName)
                .font(.footnote.weight(.medium))
                .foregroundStyle(tint)

            if showsExplanation {
                Text(level.explanation).viaDisclosure()
            }
        }
        .accessibilityElement(children: .combine)
    }

    private var tint: Color {
        switch level {
        case .unverified: ViaColors.warning
        case .platformReviewed: ViaColors.mutedInk
        case .parishConfirmed, .dioceseConfirmed: ViaColors.success
        }
    }
}

/// One line of the user's rule of life.
///
/// The completed state is carried by a filled symbol, a text label, and a color —
/// never by color alone.
struct PracticeRow: View {
    let practice: DailyPractice
    let onToggle: () -> Void

    var body: some View {
        Button(action: onToggle) {
            HStack(alignment: .top, spacing: ViaSpacing.medium) {
                Image(
                    systemName: practice.isCompleted
                        ? "checkmark.circle.fill"
                        : "circle"
                )
                .font(.title3)
                .foregroundStyle(
                    practice.isCompleted ? ViaColors.success : ViaColors.mutedInk
                )
                .accessibilityHidden(true)

                VStack(alignment: .leading, spacing: ViaSpacing.xSmall) {
                    Text(practice.habit.title)
                        .font(.body.weight(.medium))
                        .foregroundStyle(.primary)
                        .fixedSize(horizontal: false, vertical: true)

                    Text(practice.habit.detail)
                        .font(.subheadline)
                        .foregroundStyle(.secondary)
                        .fixedSize(horizontal: false, vertical: true)
                }

                Spacer(minLength: 0)

                if practice.isCompleted {
                    Text("Recorded")
                        .font(.caption.weight(.medium))
                        .foregroundStyle(ViaColors.success)
                }
            }
            .padding(.vertical, ViaSpacing.xSmall)
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .accessibilityLabel(practice.habit.title)
        .accessibilityValue(practice.isCompleted ? "Recorded" : "Not recorded")
        .accessibilityHint(
            practice.isCompleted
                ? "Removes today's record for this practice"
                : "Records this practice for today"
        )
    }
}

/// A funding request summary.
struct FundingCard: View {
    let request: FundingRequest
    var onOpenDetails: (() -> Void)?

    var body: some View {
        ViaCard {
            HStack(alignment: .firstTextBaseline) {
                ViaSectionLabel(text: "Parish need")
                Spacer()
                Text(request.status.title)
                    .font(.caption.weight(.medium))
                    .foregroundStyle(.secondary)
            }

            Text(request.title).viaHeadline()

            Text(request.summary)
                .font(.subheadline)
                .foregroundStyle(.secondary)
                .fixedSize(horizontal: false, vertical: true)

            Text(request.publicBeneficiaryDescription)
                .font(.subheadline.weight(.medium))
                .fixedSize(horizontal: false, vertical: true)

            VStack(alignment: .leading, spacing: ViaSpacing.small) {
                HStack(alignment: .firstTextBaseline, spacing: ViaSpacing.small) {
                    Text(
                        MoneyFormatter.string(
                            cents: request.raisedCents,
                            currencyCode: request.currencyCode
                        )
                    )
                    .font(.title2.weight(.semibold))

                    Text(
                        "of \(MoneyFormatter.string(cents: request.goalCents, currencyCode: request.currencyCode))"
                    )
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
                }

                ProgressView(value: request.progress)
                    .tint(ViaColors.accent)

                Text(
                    "\(MoneyFormatter.string(cents: request.remainingCents, currencyCode: request.currencyCode)) remaining"
                )
                .font(.subheadline.weight(.medium))
            }
            .accessibilityElement(children: .combine)

            VerificationBadge(level: request.verification)

            if let onOpenDetails {
                Button("View funding breakdown", action: onOpenDetails)
                    .font(.body.weight(.semibold))
                    .tint(ViaColors.accent)
            }
        }
    }
}

/// A row that names a destination without pretending to be a finished feature.
struct ViaPlaceholderRow: View {
    let title: String
    let systemImage: String
    var detail: String?

    var body: some View {
        VStack(alignment: .leading, spacing: ViaSpacing.xSmall) {
            Label(title, systemImage: systemImage)
            if let detail {
                Text(detail)
                    .font(.footnote)
                    .foregroundStyle(.secondary)
                    .fixedSize(horizontal: false, vertical: true)
            }
        }
        .accessibilityElement(children: .combine)
    }
}

/// Applies the page background and reading-width cap used by every scrolling screen.
struct ViaPageBackground: ViewModifier {
    func body(content: Content) -> some View {
        content
            .frame(maxWidth: ViaLayout.readingWidth)
            .frame(maxWidth: .infinity)
            .background(ViaColors.background)
    }
}

extension View {
    func viaPage() -> some View {
        modifier(ViaPageBackground())
    }
}
