//
//  SaintViews.swift
//  Lain_Via_Catholic_App_Design_2026
//
//  The Cloud of Witnesses: a narrative library, not a collection. Each saint
//  page moves from story to virtue to a practice for today to a reflection.
//

import SwiftUI

extension SaintGroup {
    /// Reuses the Formation palettes so the library feels of a piece with Learn.
    var theme: FormationTheme {
        switch self {
        case .holyFamily: .sacramentalLife
        case .apostles: .mission
        case .martyrs: .charity
        case .doctors: .scripture
        case .founders: .virtue
        case .angels: .prayer
        }
    }
}

// MARK: - Library

struct CloudOfWitnessesView: View {
    @Environment(AppEnvironment.self) private var appEnvironment: AppEnvironment?
    @State private var query = ""

    private var today: LiturgicalDay? {
        (appEnvironment?.liturgicalCalendar ?? LiturgicalCalendar()).day(for: Date())
    }

    var body: some View {
        FormationPage(title: "Cloud of Witnesses") {
            if query.trimmingCharacters(in: .whitespaces).isEmpty {
                libraryContent
            } else {
                searchResults
            }
        }
        .searchable(text: $query, placement: .navigationBarDrawer(displayMode: .always), prompt: "Search saints, virtues, or patronage")
    }

    @ViewBuilder
    private var libraryContent: some View {
        VStack(alignment: .leading, spacing: ViaSpacing.small) {
            Text("Hebrews 12:1").viaEyebrow()
            Text("A great cloud of witnesses")
                .viaDisplay()
            Text(SaintLibrary.introduction).viaSupporting()
        }

        if let witness = SaintLibrary.witness(for: today, date: Date()) {
            let isFeast = today.map { day in
                (day.celebrations + day.optionalMemorials).contains { witness.celebrationIDs.contains($0.id) }
            } ?? false
            NavigationLink {
                SaintDetailView(saint: witness)
            } label: {
                SaintHeroCard(saint: witness, eyebrow: isFeast ? "Today’s feast" : "A witness for today")
            }
            .buttonStyle(.plain)
        }

        upcomingStrip

        ForEach(SaintGroup.allCases) { group in
            let saints = SaintLibrary.profiles(in: group)
            if !saints.isEmpty {
                StudyBlock(eyebrow: group.subtitle, title: group.title, tint: group.theme.tint) {
                    VStack(spacing: ViaSpacing.small) {
                        ForEach(saints) { saint in
                            NavigationLink {
                                SaintDetailView(saint: saint)
                            } label: {
                                SaintRow(saint: saint)
                            }
                            .buttonStyle(.plain)
                        }
                    }
                }
            }
        }

        Text("Stories are study notes awaiting review. Where a detail rests on legend rather than history, the story says so.")
            .viaDisclosure()
        CitationLabel(text: SaintLibrary.citation)
    }

    @ViewBuilder
    private var upcomingStrip: some View {
        let upcoming = SaintLibrary.upcoming(from: Date(), days: 45)
        if !upcoming.isEmpty {
            VStack(alignment: .leading, spacing: ViaSpacing.medium) {
                Text("Coming feasts").font(.title3.weight(.semibold))
                ScrollView(.horizontal, showsIndicators: false) {
                    LazyHStack(spacing: ViaSpacing.medium) {
                        ForEach(upcoming, id: \.saint.id) { entry in
                            NavigationLink {
                                SaintDetailView(saint: entry.saint)
                            } label: {
                                upcomingCard(entry.saint, date: entry.date)
                            }
                            .buttonStyle(.plain)
                        }
                    }
                }
                .scrollClipDisabled()
            }
        }
    }

    private func upcomingCard(_ saint: SaintProfile, date: Date) -> some View {
        let theme = saint.group.theme
        return VStack(alignment: .leading, spacing: ViaSpacing.xSmall) {
            Text(date.formatted(.dateTime.month(.abbreviated).day()))
                .font(.caption.weight(.bold))
                .foregroundStyle(theme.tint)
            Text(saint.name)
                .font(.system(.subheadline, design: .serif).weight(.semibold))
                .lineLimit(2)
                .multilineTextAlignment(.leading)
                .foregroundStyle(.primary)
            Text(saint.epithet)
                .font(.caption)
                .foregroundStyle(.secondary)
                .lineLimit(2)
            Spacer(minLength: 0)
        }
        .padding(ViaSpacing.medium)
        .frame(width: 160, height: 120, alignment: .topLeading)
        .background(ViaColors.surface, in: RoundedRectangle(cornerRadius: ViaRadius.medium))
        .overlay {
            RoundedRectangle(cornerRadius: ViaRadius.medium).strokeBorder(ViaColors.hairline, lineWidth: 1)
        }
        .overlay(alignment: .top) {
            Capsule().fill(theme.tint).frame(height: 3).padding(.horizontal, ViaSpacing.medium)
        }
    }

    @ViewBuilder
    private var searchResults: some View {
        let results = SaintLibrary.search(query)
        if results.isEmpty {
            ContentUnavailableView.search(text: query)
        } else {
            VStack(spacing: ViaSpacing.small) {
                ForEach(results) { saint in
                    NavigationLink {
                        SaintDetailView(saint: saint)
                    } label: {
                        SaintRow(saint: saint)
                    }
                    .buttonStyle(.plain)
                }
            }
        }
    }
}

/// The large editorial card for one saint.
struct SaintHeroCard: View {
    let saint: SaintProfile
    var eyebrow: String = "A witness"

    var body: some View {
        let theme = saint.group.theme

        VStack(alignment: .leading, spacing: ViaSpacing.medium) {
            HStack(alignment: .top) {
                Text(eyebrow)
                    .font(.caption.weight(.semibold))
                    .tracking(1.2)
                    .textCase(.uppercase)
                    .opacity(0.85)
                Spacer()
                Image(systemName: saint.symbolName)
                    .font(.title2)
                    .opacity(0.8)
            }
            Spacer(minLength: ViaSpacing.large)
            Text(saint.name)
                .font(.system(.title, design: .serif))
                .fixedSize(horizontal: false, vertical: true)
            Text("“\(saint.epithet)”")
                .font(.system(.title3, design: .serif).italic())
                .opacity(0.9)
            HStack(spacing: ViaSpacing.medium) {
                Label("Read · \(saint.readingMinutes) min", systemImage: "book")
                Label("Practice", systemImage: "leaf")
                Label("Reflect", systemImage: "square.and.pencil")
            }
            .font(.caption.weight(.semibold))
            .opacity(0.9)
        }
        .foregroundStyle(.white)
        .padding(ViaSpacing.large)
        .frame(maxWidth: .infinity, minHeight: 230, alignment: .leading)
        .background(
            LinearGradient(colors: theme.heroColors, startPoint: .topLeading, endPoint: .bottomTrailing),
            in: RoundedRectangle(cornerRadius: ViaRadius.xLarge, style: .continuous)
        )
        .overlay(alignment: .topTrailing) {
            ArchedOpening()
                .strokeBorder(.white.opacity(0.12), lineWidth: 1.5)
                .frame(width: 90, height: 140)
                .padding(ViaSpacing.large)
                .accessibilityHidden(true)
        }
        .clipShape(RoundedRectangle(cornerRadius: ViaRadius.xLarge, style: .continuous))
        .accessibilityElement(children: .combine)
    }
}

/// A compact row for one saint.
struct SaintRow: View {
    let saint: SaintProfile

    var body: some View {
        let theme = saint.group.theme

        HStack(spacing: ViaSpacing.medium) {
            ZStack {
                ArchedOpening()
                    .fill(LinearGradient(colors: theme.heroColors, startPoint: .top, endPoint: .bottom))
                Image(systemName: saint.symbolName)
                    .font(.subheadline.weight(.medium))
                    .foregroundStyle(.white)
                    .offset(y: 4)
            }
            .frame(width: 40, height: 54)
            .accessibilityHidden(true)

            VStack(alignment: .leading, spacing: 2) {
                Text(saint.name)
                    .font(.body.weight(.semibold))
                    .foregroundStyle(.primary)
                    .multilineTextAlignment(.leading)
                Text(saint.epithet)
                    .font(.system(.footnote, design: .serif).italic())
                    .foregroundStyle(.secondary)
                    .multilineTextAlignment(.leading)
                HStack(spacing: ViaSpacing.small) {
                    if let feast = saint.feastLabel {
                        Label(feast, systemImage: "calendar")
                    }
                    Text("\(saint.readingMinutes) min")
                }
                .font(.caption.weight(.semibold))
                .foregroundStyle(theme.tint)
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

// MARK: - Saint page

/// Witness → habits → virtue → works → prayer → practice → reflection.
struct SaintDetailView: View {
    let saint: SaintProfile

    @Environment(AppEnvironment.self) private var appEnvironment: AppEnvironment?
    @State private var reflection = ""
    @State private var savedReflection = false
    @FocusState private var isReflecting: Bool

    private var theme: FormationTheme { saint.group.theme }

    var body: some View {
        FormationPage(title: saint.name) {
            SaintHeroCard(saint: saint, eyebrow: [saint.lifespan, saint.feastLabel].compactMap { $0 }.joined(separator: " · "))

            stepsBar

            StudyBlock(eyebrow: "1 · His or her witness", title: "The story", tint: theme.tint) {
                Label(saint.place, systemImage: "mappin.and.ellipse")
                    .font(.subheadline.weight(.medium))
                    .foregroundStyle(.secondary)
                StudyParagraphs(paragraphs: saint.story)
            }

            if let quote = saint.quote {
                VStack(alignment: .leading, spacing: ViaSpacing.small) {
                    Image(systemName: "quote.opening")
                        .font(.title2)
                        .foregroundStyle(theme.tint.opacity(0.6))
                        .accessibilityHidden(true)
                    Text(quote.text)
                        .font(.system(.title3, design: .serif).italic())
                        .fixedSize(horizontal: false, vertical: true)
                    Text("— \(quote.source)")
                        .font(.footnote.weight(.medium))
                        .foregroundStyle(ViaColors.mutedInk)
                }
                .padding(ViaSpacing.large)
                .frame(maxWidth: .infinity, alignment: .leading)
                .background(theme.tint.opacity(0.07), in: RoundedRectangle(cornerRadius: ViaRadius.large))
                .accessibilityElement(children: .combine)
            }

            StudyBlock(eyebrow: "2 · A rule of life", title: "Habits", tint: theme.tint) {
                StudyBulletList(items: saint.habits, tint: theme.tint, symbol: "sparkle", symbolScale: .caption)
            }

            if !saint.virtues.isEmpty {
                StudyBlock(eyebrow: "3 · The virtue", title: "What this life teaches", tint: theme.tint) {
                    VStack(spacing: ViaSpacing.small) {
                        ForEach(saint.virtues) { virtue in
                            VirtueLink(virtue: virtue)
                        }
                    }
                }
            }

            StudyBlock(eyebrow: "4 · What remains", title: "Key works", tint: theme.tint) {
                VStack(spacing: ViaSpacing.small) {
                    ForEach(saint.keyWorks, id: \.title) { work in
                        HStack(alignment: .top, spacing: ViaSpacing.medium) {
                            Image(systemName: "seal")
                                .foregroundStyle(ViaColors.brass)
                                .accessibilityHidden(true)
                            VStack(alignment: .leading, spacing: 2) {
                                Text(work.title).font(.subheadline.weight(.semibold))
                                Text(work.note)
                                    .font(.footnote)
                                    .foregroundStyle(.secondary)
                                    .fixedSize(horizontal: false, vertical: true)
                            }
                            Spacer(minLength: 0)
                        }
                        .padding(ViaSpacing.medium)
                        .background(ViaColors.surface, in: RoundedRectangle(cornerRadius: ViaRadius.small))
                        .overlay {
                            RoundedRectangle(cornerRadius: ViaRadius.small).strokeBorder(ViaColors.hairline, lineWidth: 1)
                        }
                        .accessibilityElement(children: .combine)
                    }
                }
            }

            prayerCard

            StudyBlock(eyebrow: "6 · Today’s practice", title: saint.practice.title, tint: theme.tint) {
                SuggestedPracticeList(practices: [saint.practice], tint: theme.tint)
            }

            reflectBlock

            if !saint.patronage.isEmpty {
                StudyBlock(eyebrow: "Invoked for", title: "Patronage", tint: theme.tint) {
                    FlowLayout(spacing: ViaSpacing.small) {
                        ForEach(saint.patronage, id: \.self) { item in
                            FormationChip(text: item, tint: theme.tint)
                        }
                    }
                }
            }

            StudyStatusNote()
        }
    }

    private var stepsBar: some View {
        HStack(spacing: 0) {
            ForEach(Array(["Witness", "Virtue", "Practice", "Reflect"].enumerated()), id: \.offset) { offset, step in
                VStack(spacing: ViaSpacing.xSmall) {
                    Text("\(offset + 1)")
                        .font(.caption.weight(.bold))
                        .foregroundStyle(.white)
                        .frame(width: 24, height: 24)
                        .background(theme.tint, in: Circle())
                    Text(step).font(.caption2.weight(.semibold)).foregroundStyle(.secondary)
                }
                .frame(maxWidth: .infinity)
                if offset < 3 {
                    Rectangle().fill(theme.tint.opacity(0.3)).frame(height: 2).frame(maxWidth: 30).offset(y: -8)
                }
            }
        }
        .accessibilityElement(children: .ignore)
        .accessibilityLabel("Witness, virtue, practice, reflect")
    }

    private var prayerCard: some View {
        VStack(alignment: .leading, spacing: ViaSpacing.medium) {
            Text("5 · Pray")
                .font(.caption.weight(.semibold))
                .tracking(1.2)
                .textCase(.uppercase)
                .opacity(0.85)
            Text(saint.prayer.title)
                .font(.system(.title2, design: .serif))
            Text(saint.prayer.text)
                .font(.system(.body, design: .serif))
                .lineSpacing(5)
                .fixedSize(horizontal: false, vertical: true)
            Label(saint.prayer.provenance.label, systemImage: "info.circle")
                .font(.footnote.weight(.medium))
                .opacity(0.85)
            if let id = saint.prayer.libraryPrayerID, let prayer = PrayerLibrary.prayer(id: id) {
                NavigationLink {
                    PrayerDetailView(prayer: prayer)
                } label: {
                    Label("Open the full prayer", systemImage: "arrow.right")
                        .font(.subheadline.weight(.semibold))
                        .padding(.horizontal, ViaSpacing.medium)
                        .padding(.vertical, ViaSpacing.small)
                        .background(.white.opacity(0.18), in: Capsule())
                }
                .buttonStyle(.plain)
            }
        }
        .foregroundStyle(.white)
        .padding(ViaSpacing.large)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(
            LinearGradient(colors: theme.heroColors, startPoint: .topLeading, endPoint: .bottomTrailing),
            in: RoundedRectangle(cornerRadius: ViaRadius.xLarge, style: .continuous)
        )
    }

    private var reflectBlock: some View {
        StudyBlock(eyebrow: "7 · Reflect", title: "Bring it to prayer", tint: theme.tint) {
            Text(saint.reflection)
                .font(.system(.title3, design: .serif))
                .foregroundStyle(theme.tint)
                .fixedSize(horizontal: false, vertical: true)

            if appEnvironment != nil {
                if savedReflection {
                    Label("Saved to your private journal in Practice", systemImage: "checkmark.circle.fill")
                        .font(.subheadline.weight(.semibold))
                        .foregroundStyle(ViaColors.success)
                } else {
                    TextField("Write a few words, if you like", text: $reflection, axis: .vertical)
                        .lineLimit(3...8)
                        .focused($isReflecting)
                        .padding(ViaSpacing.medium)
                        .background(ViaColors.surface, in: RoundedRectangle(cornerRadius: ViaRadius.small))
                        .overlay {
                            RoundedRectangle(cornerRadius: ViaRadius.small).strokeBorder(ViaColors.hairline, lineWidth: 1)
                        }

                    Button {
                        saveReflection()
                    } label: {
                        Label("Save to my journal", systemImage: "square.and.pencil")
                            .font(.body.weight(.semibold))
                            .frame(maxWidth: .infinity)
                            .padding(.vertical, ViaSpacing.medium)
                    }
                    .buttonStyle(.borderedProminent)
                    .tint(theme.tint)
                    .disabled(reflection.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty)
                }
            }

            Text("Visible only to you. Never shared with a parish or sent to an AI service.")
                .viaDisclosure()
        }
    }

    private func saveReflection() {
        guard let appEnvironment else { return }
        let body = "\(saint.name) — \(saint.reflection)\n\n\(reflection)"
        appEnvironment.perform {
            try appEnvironment.practiceEngine.saveReflection(body, on: Date())
            savedReflection = true
            isReflecting = false
        }
    }
}
