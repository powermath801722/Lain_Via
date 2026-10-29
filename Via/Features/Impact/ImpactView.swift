//
//  ImpactView.swift
//  Lain_Via_Catholic_App_Design_2026
//
//  "Your Impact" — what you chose to practice and support, over a period.
//  Never a leaderboard, never a measure of holiness.
//

import SwiftUI

struct ImpactView: View {
    let environment: AppEnvironment

    @State private var period: ImpactPeriod = .month
    @State private var recordingKind: ContributionKind?

    private var preferences: ReflectionPreferences {
        (try? environment.parishStore.reflectionPreferences()) ?? .default
    }

    private var summary: ImpactSummary? {
        try? environment.practiceEngine.impact(
            for: period,
            at: Date(),
            includesVirtuePoints: preferences.recordsVirtuePoints,
            liturgical: environment.liturgicalCalendar
        )
    }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: ViaSpacing.xLarge) {
                header

                Picker("Period", selection: $period) {
                    ForEach(ImpactPeriod.allCases) { Text($0.shortTitle).tag($0) }
                }
                .pickerStyle(.segmented)

                if let summary {
                    lensCard(summary)
                    statsShelf(summary)
                    if !summary.byCategory.isEmpty { categoryBlock(summary) }
                    recordBlock(summary)
                    if !summary.formationSessions.isEmpty { formationBlock(summary) }
                    secretCard
                }

                Text(ImpactSummary.disclosure).viaDisclosure()
            }
            .padding(ViaSpacing.large)
            .viaPage()
        }
        .background(ViaColors.background.ignoresSafeArea())
        .navigationTitle("Your Impact")
        .navigationBarTitleDisplayMode(.inline)
        .sheet(item: $recordingKind) { kind in
            RecordContributionSheet(environment: environment, kind: kind)
        }
    }

    // MARK: - Header

    private var header: some View {
        VStack(alignment: .leading, spacing: ViaSpacing.small) {
            Text("Your Impact · \(period.title)").viaEyebrow()
            Text("What you chose to practice and support.")
                .viaDisplay()
            if let summary {
                Text(rangeText(summary.interval))
                    .viaSupporting()
            }
        }
    }

    private func rangeText(_ interval: DateInterval) -> String {
        let end = Calendar.current.date(byAdding: .day, value: -1, to: interval.end) ?? interval.end
        let style = Date.FormatStyle.dateTime.month(.abbreviated).day()
        let season = period == .season ? (environment.liturgicalCalendar.day(for: Date())?.season.title).map { "\($0) · " } ?? "" : ""
        return "\(season)\(interval.start.formatted(style)) – \(end.formatted(style))"
    }

    // MARK: - The parish, seen as yours

    private func lensCard(_ summary: ImpactSummary) -> some View {
        VStack(alignment: .leading, spacing: ViaSpacing.medium) {
            ParishIllustration(
                liturgicalDay: environment.liturgicalCalendar.day(for: Date()),
                participation: summary.participation
            )
            .frame(height: 210)
            .clipShape(RoundedRectangle(cornerRadius: ViaRadius.xLarge, style: .continuous))

            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: ViaSpacing.small) {
                    legend("Church windows", "practices", "window.vertical.closed")
                    legend("Hall", "service", "clock")
                    legend("Formation house", "prayer and study", "book")
                    legend("Baskets", "gifts", "basket")
                    legend("Courtyard", "works of mercy", "figure.stand")
                    legend("Candles", "intentions", "flame")
                }
            }
            .scrollClipDisabled()

            Text("A different way to see your period — not a building you level up. The Parish tab always shows what the community is actually doing.")
                .viaSupporting()
        }
    }

    private func legend(_ title: String, _ detail: String, _ symbol: String) -> some View {
        HStack(spacing: ViaSpacing.xSmall) {
            Image(systemName: symbol).font(.caption)
            Text("\(title) · \(detail)").font(.caption.weight(.medium))
        }
        .padding(.horizontal, ViaSpacing.small)
        .padding(.vertical, ViaSpacing.xSmall)
        .background(ViaColors.hairline.opacity(0.5), in: Capsule())
    }

    // MARK: - Totals

    private func statsShelf(_ summary: ImpactSummary) -> some View {
        var tiles: [(String, String, String, Color)] = [
            ("\(summary.practicesRecorded)", "practices recorded", "checkmark.circle", ViaColors.accent),
            ("\(summary.activeDays)", "days with a practice", "calendar", ViaColors.accent),
            ("\(summary.formationSessions.count)", "prayer and study sessions", "book", FormationTheme.scripture.tint),
            ("\(summary.worksOfMercy)", "works of mercy", "heart", FormationTheme.charity.tint),
            (hoursText(summary.serviceMinutes), "given in service", "clock", FormationTheme.virtue.tint),
            (summary.giftTotal.map { MoneyFormatter.string(cents: $0.cents, currencyCode: $0.currencyCode) } ?? "—", "directed to needs", "gift", FormationTheme.mission.tint),
            ("\(summary.reflectionsWritten)", "reflections written", "square.and.pencil", FormationTheme.prayer.tint),
            ("\(summary.intentionsAnswered)", "intentions with thanks given", "hands.and.sparkles", FormationTheme.charity.tint)
        ]
        if let points = summary.virtuePoints {
            tiles.insert(("\(points)", "Virtue Points recorded", "leaf", ViaColors.brass), at: 0)
        }

        return VStack(alignment: .leading, spacing: ViaSpacing.medium) {
            Text(period.title.uppercased()).viaEyebrow()
            HorizontalShelf {
                ForEach(tiles, id: \.1) { tile in
                    ImpactTile(value: tile.0, label: tile.1, symbol: tile.2, tint: tile.3)
                }
            }
            if summary.virtuePoints != nil {
                Text(VirtuePointPolicy.disclosure).viaDisclosure()
            } else {
                Text("Virtue Points are off. Turn them on in Settings if you would like them counted here.")
                    .viaSupporting()
            }
        }
    }

    private func hoursText(_ minutes: Int) -> String {
        guard minutes > 0 else { return "0 h" }
        let hours = Double(minutes) / 60
        return hours.formatted(.number.precision(.fractionLength(0...1))) + " h"
    }

    private func categoryBlock(_ summary: ImpactSummary) -> some View {
        let maxCount = summary.byCategory.values.max() ?? 1

        return StudyBlock(eyebrow: "Where your practice went", title: "By kind of practice", tint: ViaColors.accent) {
            VStack(spacing: ViaSpacing.small) {
                ForEach(PracticeCategory.allCases.filter { summary.byCategory[$0] != nil }) { category in
                    let count = summary.byCategory[category] ?? 0
                    HStack(spacing: ViaSpacing.medium) {
                        Label(category.title, systemImage: category.symbolName)
                            .font(.subheadline)
                            .frame(width: 130, alignment: .leading)
                        GeometryReader { proxy in
                            Capsule()
                                .fill(ViaColors.accent.opacity(0.75))
                                .frame(width: max(6, proxy.size.width * CGFloat(count) / CGFloat(maxCount)))
                        }
                        .frame(height: 10)
                        Text("\(count)")
                            .font(.subheadline.weight(.semibold))
                            .monospacedDigit()
                            .frame(width: 30, alignment: .trailing)
                    }
                    .accessibilityElement(children: .combine)
                }
            }
        }
    }

    // MARK: - Record

    private func recordBlock(_ summary: ImpactSummary) -> some View {
        StudyBlock(eyebrow: "Your private ledger", title: "Record what you gave", tint: FormationTheme.charity.tint) {
            HStack(spacing: ViaSpacing.small) {
                ForEach(ContributionKind.allCases) { kind in
                    Button {
                        recordingKind = kind
                    } label: {
                        VStack(spacing: ViaSpacing.xSmall) {
                            Image(systemName: kind.symbolName).font(.title3)
                            Text(kind.title)
                                .font(.caption.weight(.semibold))
                                .multilineTextAlignment(.center)
                        }
                        .frame(maxWidth: .infinity, minHeight: 70)
                        .foregroundStyle(FormationTheme.charity.tint)
                        .background(FormationTheme.charity.tint.opacity(0.08), in: RoundedRectangle(cornerRadius: ViaRadius.medium))
                    }
                    .buttonStyle(.plain)
                }
            }

            if summary.contributions.isEmpty {
                Text("Nothing recorded \(period.title.lowercased()). Gifts made outside Via, time at the pantry, a visit to someone ill — note them here if you would like to see them.")
                    .viaSupporting()
            } else {
                VStack(spacing: ViaSpacing.small) {
                    ForEach(summary.contributions) { contribution in
                        contributionRow(contribution)
                    }
                }
            }

            NavigationLink {
                CharityFormationView()
            } label: {
                FormationLinkRow(title: "The works of mercy", detail: "Fourteen ways to serve, corporal and spiritual", symbol: "heart", tint: FormationTheme.charity.tint)
            }
            .buttonStyle(.plain)
        }
    }

    private func contributionRow(_ contribution: Contribution) -> some View {
        HStack(alignment: .top, spacing: ViaSpacing.medium) {
            Image(systemName: contribution.kind.symbolName)
                .foregroundStyle(FormationTheme.charity.tint)
                .frame(width: 28)
            VStack(alignment: .leading, spacing: 2) {
                Text(contribution.note.isEmpty ? contribution.kind.title : contribution.note)
                    .font(.subheadline.weight(.semibold))
                Text(detail(for: contribution))
                    .font(.caption)
                    .foregroundStyle(.secondary)
            }
            Spacer(minLength: 0)
            Menu {
                Button("Delete", systemImage: "trash", role: .destructive) {
                    environment.perform { try environment.practiceEngine.deleteContribution(contribution.id) }
                }
            } label: {
                Image(systemName: "ellipsis.circle")
                    .foregroundStyle(.secondary)
            }
            .accessibilityLabel("Options for this entry")
        }
        .padding(ViaSpacing.medium)
        .background(ViaColors.surface, in: RoundedRectangle(cornerRadius: ViaRadius.small))
        .overlay {
            RoundedRectangle(cornerRadius: ViaRadius.small).strokeBorder(ViaColors.hairline, lineWidth: 1)
        }
    }

    private func detail(for contribution: Contribution) -> String {
        let date = contribution.date.formatted(date: .abbreviated, time: .omitted)
        switch contribution.kind {
        case .service: return "\(hoursText(contribution.quantity)) · \(date)"
        case .gift: return "\(MoneyFormatter.string(cents: Int64(contribution.quantity), currencyCode: contribution.currencyCode ?? "USD")) · \(date)"
        case .workOfMercy: return date
        }
    }

    // MARK: - Formation

    private func formationBlock(_ summary: ImpactSummary) -> some View {
        StudyBlock(eyebrow: "Prayer and study", title: "Sessions completed", tint: FormationTheme.scripture.tint) {
            HorizontalShelf {
                ForEach(summary.formationSessions.prefix(12)) { session in
                    VStack(alignment: .leading, spacing: ViaSpacing.xSmall) {
                        Image(systemName: session.kind.symbolName)
                            .font(.title3)
                            .foregroundStyle(FormationTheme.scripture.tint)
                        Text(session.title)
                            .font(.subheadline.weight(.semibold))
                            .lineLimit(2)
                        Text(session.kind.title)
                            .font(.caption)
                            .foregroundStyle(.secondary)
                        Spacer(minLength: 0)
                        Text(session.completedAt.formatted(.dateTime.month(.abbreviated).day()))
                            .font(.caption2.weight(.semibold))
                            .foregroundStyle(ViaColors.mutedInk)
                    }
                    .padding(ViaSpacing.medium)
                    .frame(width: 150, height: 130, alignment: .topLeading)
                    .background(ViaColors.surface, in: RoundedRectangle(cornerRadius: ViaRadius.medium))
                    .overlay {
                        RoundedRectangle(cornerRadius: ViaRadius.medium).strokeBorder(ViaColors.hairline, lineWidth: 1)
                    }
                }
            }
            Text("Noted when you finish a Rosary or guided prayer, read a day of a plan, or save a saint reflection.")
                .viaSupporting()
        }
    }

    private var secretCard: some View {
        VStack(alignment: .leading, spacing: ViaSpacing.small) {
            Text(ImpactSummary.scripture.reference)
                .font(.caption.weight(.semibold))
                .tracking(1.2)
                .textCase(.uppercase)
                .opacity(0.85)
            Text(ImpactSummary.scripture.note)
                .font(.system(.title3, design: .serif).italic())
                .fixedSize(horizontal: false, vertical: true)
        }
        .foregroundStyle(ViaColors.onEmphasisSurface)
        .padding(ViaSpacing.large)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(ViaColors.emphasisSurface, in: RoundedRectangle(cornerRadius: ViaRadius.xLarge, style: .continuous))
    }
}

/// One figure on the Impact shelf.
struct ImpactTile: View {
    let value: String
    let label: String
    let symbol: String
    let tint: Color

    var body: some View {
        VStack(alignment: .leading, spacing: ViaSpacing.xSmall) {
            Image(systemName: symbol)
                .font(.headline)
                .foregroundStyle(tint)
            Spacer(minLength: 0)
            Text(value)
                .font(.system(.title, design: .serif).weight(.semibold))
                .monospacedDigit()
                .lineLimit(1)
                .minimumScaleFactor(0.6)
            Text(label)
                .font(.caption)
                .foregroundStyle(.secondary)
                .lineLimit(2)
                .fixedSize(horizontal: false, vertical: true)
        }
        .padding(ViaSpacing.medium)
        .frame(width: 128, height: 128, alignment: .topLeading)
        .background(ViaColors.surface, in: RoundedRectangle(cornerRadius: ViaRadius.medium))
        .overlay {
            RoundedRectangle(cornerRadius: ViaRadius.medium).strokeBorder(ViaColors.hairline, lineWidth: 1)
        }
        .accessibilityElement(children: .combine)
    }
}

/// A compact month-at-a-glance card that opens Impact.
struct ImpactSnapshotCard: View {
    let environment: AppEnvironment

    var body: some View {
        let preferences = (try? environment.parishStore.reflectionPreferences()) ?? .default
        let summary = try? environment.practiceEngine.impact(
            for: .month,
            at: Date(),
            includesVirtuePoints: preferences.recordsVirtuePoints,
            liturgical: environment.liturgicalCalendar
        )

        NavigationLink {
            ImpactView(environment: environment)
        } label: {
            VStack(alignment: .leading, spacing: ViaSpacing.medium) {
                HStack {
                    Text("Your Impact · this month").viaEyebrow()
                    Spacer()
                    Image(systemName: "chevron.right")
                        .font(.footnote.weight(.semibold))
                        .foregroundStyle(.tertiary)
                }
                HStack(spacing: ViaSpacing.large) {
                    snapshotFigure("\(summary?.practicesRecorded ?? 0)", "practices")
                    snapshotFigure("\(summary?.formationSessions.count ?? 0)", "sessions")
                    snapshotFigure("\(summary?.worksOfMercy ?? 0)", "mercies")
                    if let points = summary?.virtuePoints {
                        snapshotFigure("\(points)", "points")
                    }
                }
                Text("Not a score — a picture of what you chose.")
                    .font(.caption)
                    .foregroundStyle(.secondary)
            }
            .padding(ViaSpacing.standard)
            .background(ViaColors.surface, in: RoundedRectangle(cornerRadius: ViaRadius.large))
            .overlay {
                RoundedRectangle(cornerRadius: ViaRadius.large).strokeBorder(ViaColors.hairline, lineWidth: 1)
            }
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
    }

    private func snapshotFigure(_ value: String, _ label: String) -> some View {
        VStack(alignment: .leading, spacing: 0) {
            Text(value)
                .font(.system(.title2, design: .serif).weight(.semibold))
                .monospacedDigit()
                .foregroundStyle(.primary)
            Text(label).font(.caption).foregroundStyle(.secondary)
        }
        .accessibilityElement(children: .combine)
    }
}

// MARK: - Recording

private struct RecordContributionSheet: View {
    let environment: AppEnvironment
    let kind: ContributionKind

    @Environment(\.dismiss) private var dismiss
    @State private var minutes = 60
    @State private var amount: Decimal = 20
    @State private var mercy = CharityStudy.worksOfMercy.first?.title ?? ""
    @State private var note = ""
    @State private var date = Date()

    var body: some View {
        NavigationStack {
            Form {
                switch kind {
                case .service:
                    Section("How long") {
                        Stepper(value: $minutes, in: 15...1_440, step: 15) {
                            LabeledContent("Time", value: Duration.seconds(minutes * 60).formatted(.units(allowed: [.hours, .minutes], width: .abbreviated)))
                        }
                    }
                case .gift:
                    Section("How much") {
                        TextField("Amount", value: $amount, format: .currency(code: "USD"))
                            .keyboardType(.decimalPad)
                    }
                case .workOfMercy:
                    Section("Which work") {
                        Picker("Work of mercy", selection: $mercy) {
                            ForEach(CharityStudy.worksOfMercy) { work in
                                Text(work.title).tag(work.title)
                            }
                        }
                        .pickerStyle(.navigationLink)
                    }
                }

                Section {
                    TextField(kind == .workOfMercy ? "A word to remember it by (optional)" : "Where or for whom (optional)", text: $note)
                    DatePicker("When", selection: $date, in: ...Date(), displayedComponents: .date)
                } footer: {
                    Text("Private to you. Via does not verify, share, or reward this — it only helps you see your own giving.")
                }
            }
            .navigationTitle(kind.title)
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) { Button("Cancel") { dismiss() } }
                ToolbarItem(placement: .confirmationAction) {
                    Button("Save") { save() }
                }
            }
        }
        .presentationDetents([.medium, .large])
    }

    private func save() {
        let quantity: Int
        var label = note
        switch kind {
        case .service:
            quantity = minutes
        case .gift:
            quantity = NSDecimalNumber(decimal: amount * 100).intValue
        case .workOfMercy:
            quantity = 1
            label = note.isEmpty ? mercy : "\(mercy) — \(note)"
        }
        environment.perform {
            try environment.practiceEngine.addContribution(kind, quantity: quantity, currencyCode: "USD", note: label, on: date)
        }
        dismiss()
    }
}
