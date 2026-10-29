//
//  LiturgicalCalendarView.swift
//  Lain_Via_Catholic_App_Design_2026
//
//  The Church's year: today in its color, the week ahead, coming feasts, the
//  principal dates of this liturgical year, and what the seasons and colors mean.
//

import SwiftUI

struct LiturgicalCalendarView: View {
    @Bindable var environment: AppEnvironment

    @State private var selectedOffset = 0

    private var calendar: LiturgicalCalendar { environment.liturgicalCalendar }
    private var week: [LiturgicalDay] { calendar.days(from: Date(), count: 14) }
    private var selectedDay: LiturgicalDay? {
        week.indices.contains(selectedOffset) ? week[selectedOffset] : week.first
    }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: ViaSpacing.xLarge) {
                if let today = week.first {
                    LiturgicalDayHero(day: today)
                }
                weekStrip
                if let selectedDay {
                    dayDetail(selectedDay)
                }
                upcomingBlock
                keyDatesBlock
                seasonsBlock
                colorsBlock
                optionsBlock
            }
            .padding(ViaSpacing.large)
            .viaPage()
        }
        .background(ViaColors.background.ignoresSafeArea())
        .navigationTitle("Liturgical calendar")
        .navigationBarTitleDisplayMode(.inline)
    }

    // MARK: - Week

    private var weekStrip: some View {
        VStack(alignment: .leading, spacing: ViaSpacing.medium) {
            Text("The next two weeks").font(.title3.weight(.semibold))
            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: ViaSpacing.small) {
                    ForEach(Array(week.enumerated()), id: \.offset) { offset, day in
                        Button {
                            selectedOffset = offset
                        } label: {
                            dayChip(day, isSelected: offset == selectedOffset)
                        }
                        .buttonStyle(.plain)
                        .accessibilityLabel("\(day.date.formatted(.dateTime.weekday(.wide).month().day())), \(day.title)")
                        .accessibilityAddTraits(offset == selectedOffset ? .isSelected : [])
                    }
                }
            }
            .scrollClipDisabled()
        }
    }

    private func dayChip(_ day: LiturgicalDay, isSelected: Bool) -> some View {
        let theme = LiturgicalTheme.resolve(day.color)
        return VStack(spacing: ViaSpacing.xSmall) {
            Text(day.date.formatted(.dateTime.weekday(.abbreviated)))
                .font(.caption.weight(.semibold))
                .textCase(.uppercase)
            Text(day.date.formatted(.dateTime.day()))
                .font(.system(.title3, design: .serif).weight(.semibold))
                .monospacedDigit()
            Circle()
                .fill(theme.accent)
                .frame(width: 8, height: 8)
                .overlay { Circle().strokeBorder(ViaColors.hairline, lineWidth: day.color == .white ? 1 : 0) }
            if day.rank >= .memorial, day.rank != .sunday {
                Image(systemName: day.rank >= .feast ? "star.fill" : "star")
                    .font(.system(size: 8))
            } else {
                Color.clear.frame(height: 8)
            }
        }
        .foregroundStyle(isSelected ? theme.onEmphasisSurface : .primary)
        .frame(width: 54, height: 92)
        .background(
            isSelected ? AnyShapeStyle(theme.emphasisSurface) : AnyShapeStyle(ViaColors.surface),
            in: RoundedRectangle(cornerRadius: ViaRadius.medium)
        )
        .overlay {
            RoundedRectangle(cornerRadius: ViaRadius.medium)
                .strokeBorder(isSelected ? Color.clear : ViaColors.hairline, lineWidth: 1)
        }
    }

    private func dayDetail(_ day: LiturgicalDay) -> some View {
        let theme = LiturgicalTheme.resolve(day.color)
        return VStack(alignment: .leading, spacing: ViaSpacing.medium) {
            Text(day.date.formatted(.dateTime.weekday(.wide).month(.wide).day()))
                .viaEyebrow()
            Text(day.title)
                .font(.system(.title2, design: .serif))
                .fixedSize(horizontal: false, vertical: true)
            HStack(spacing: ViaSpacing.small) {
                FormationChip(text: day.rank.title, tint: theme.accent)
                FormationChip(text: day.color.title, symbol: "circle.fill", tint: theme.accent)
                FormationChip(text: day.season.title, tint: theme.accent)
            }

            ForEach(day.celebrations) { celebration in
                celebrationLink(celebration, date: day.date)
            }

            if !day.optionalMemorials.isEmpty {
                Text("Optional memorials").viaEyebrow()
                ForEach(day.optionalMemorials) { celebration in
                    celebrationLink(celebration, date: day.date)
                }
            }

            if let observance = day.universalPenitentialObservance.title,
               let explanation = day.universalPenitentialObservance.explanation {
                VStack(alignment: .leading, spacing: ViaSpacing.xSmall) {
                    Label(observance, systemImage: "circle.lefthalf.filled")
                        .font(.subheadline.weight(.semibold))
                        .foregroundStyle(theme.accent)
                    Text(explanation).viaSupporting()
                    Text(FastingGuidance.disclosure).viaDisclosure()
                }
                .padding(ViaSpacing.medium)
                .background(theme.wash, in: RoundedRectangle(cornerRadius: ViaRadius.small))
            }
        }
        .padding(ViaSpacing.standard)
        .background(ViaColors.surface, in: RoundedRectangle(cornerRadius: ViaRadius.large))
        .overlay {
            RoundedRectangle(cornerRadius: ViaRadius.large).strokeBorder(ViaColors.hairline, lineWidth: 1)
        }
    }

    private func celebrationLink(_ celebration: Celebration, date: Date) -> some View {
        NavigationLink {
            CelebrationDetailView(celebration: celebration, date: date)
        } label: {
            CelebrationRow(celebration: celebration, date: nil)
        }
        .buttonStyle(.plain)
    }

    // MARK: - Upcoming

    private var upcomingBlock: some View {
        let upcoming = SanctoralCalendar.upcoming(
            from: Date(),
            days: 40,
            minimumRank: .memorial,
            options: environment.calendarOptions
        )

        return StudyBlock(eyebrow: "Forty days", title: "Coming celebrations", tint: ViaColors.brass) {
            if upcoming.isEmpty {
                Text("No memorials, feasts, or solemnities in the coming weeks.").viaSupporting()
            } else {
                VStack(spacing: ViaSpacing.small) {
                    ForEach(upcoming, id: \.celebration.id) { entry in
                        NavigationLink {
                            CelebrationDetailView(celebration: entry.celebration, date: entry.day.date)
                        } label: {
                            CelebrationRow(celebration: entry.celebration, date: entry.day.date)
                        }
                        .buttonStyle(.plain)
                    }
                }
            }
        }
    }

    // MARK: - Year

    private var keyDatesBlock: some View {
        let today = Calendar.current.startOfDay(for: Date())

        return StudyBlock(eyebrow: "This liturgical year", title: "Principal dates", tint: ViaColors.brass) {
            if let year = calendar.year(containing: Date()) {
                let previousAdvent = LiturgicalYear(civilYear: year.civilYear - 1, options: environment.calendarOptions)?.adventStart
                let dates: [(String, Date?, LiturgicalColor)] = [
                    ("First Sunday of Advent", previousAdvent, .violet),
                    ("Gaudete Sunday", LiturgicalYear(civilYear: year.civilYear - 1, options: environment.calendarOptions)?.gaudeteSunday, .rose),
                    ("Christmas", LiturgicalYear(civilYear: year.civilYear - 1, options: environment.calendarOptions)?.christmas, .white),
                    ("Epiphany", year.epiphany, .white),
                    ("Baptism of the Lord", year.baptismOfTheLord, .white),
                    ("Ash Wednesday", year.ashWednesday, .violet),
                    ("Laetare Sunday", year.laetareSunday, .rose),
                    ("Palm Sunday", year.palmSunday, .red),
                    ("Holy Thursday", year.holyThursday, .white),
                    ("Good Friday", year.goodFriday, .red),
                    ("Easter Sunday", year.easter, .white),
                    ("Divine Mercy Sunday", year.divineMercySunday, .white),
                    ("Ascension", year.ascension, .white),
                    ("Pentecost", year.pentecost, .red),
                    ("Most Holy Trinity", year.trinitySunday, .white),
                    ("Corpus Christi", year.corpusChristi, .white),
                    ("Sacred Heart", year.sacredHeart, .white),
                    ("Christ the King", year.christTheKing, .white),
                    ("Next First Sunday of Advent", year.adventStart, .violet)
                ]

                VStack(spacing: 0) {
                    ForEach(Array(dates.enumerated()), id: \.offset) { offset, entry in
                        if let date = entry.1 {
                            let isPast = date < today
                            HStack(spacing: ViaSpacing.medium) {
                                Circle()
                                    .fill(LiturgicalTheme.resolve(entry.2).accent)
                                    .frame(width: 10, height: 10)
                                Text(entry.0)
                                    .font(.subheadline.weight(isPast ? .regular : .semibold))
                                Spacer()
                                Text(date.formatted(.dateTime.month(.abbreviated).day().year()))
                                    .font(.subheadline)
                                    .monospacedDigit()
                                    .foregroundStyle(.secondary)
                            }
                            .opacity(isPast ? 0.5 : 1)
                            .padding(.vertical, ViaSpacing.small)
                            .accessibilityElement(children: .combine)
                            .accessibilityValue(isPast ? "Past" : "Upcoming")
                            if offset < dates.count - 1 { Divider() }
                        }
                    }
                }
                .padding(.horizontal, ViaSpacing.standard)
                .background(ViaColors.surface, in: RoundedRectangle(cornerRadius: ViaRadius.medium))
                .overlay {
                    RoundedRectangle(cornerRadius: ViaRadius.medium).strokeBorder(ViaColors.hairline, lineWidth: 1)
                }

                Text("Every movable date is computed from Easter, which falls on the first Sunday after the first full moon on or after the spring equinox, by the Church’s reckoning.")
                    .viaSupporting()
            }
        }
    }

    private var seasonsBlock: some View {
        StudyBlock(eyebrow: "The shape of the year", title: "The seasons", tint: ViaColors.brass) {
            VStack(spacing: ViaSpacing.small) {
                ForEach(LiturgicalSeason.allCases, id: \.self) { season in
                    let theme = LiturgicalTheme.resolve(season.defaultColor)
                    let isCurrent = week.first?.season == season
                    HStack(alignment: .top, spacing: ViaSpacing.medium) {
                        RoundedRectangle(cornerRadius: 3)
                            .fill(theme.accent)
                            .frame(width: 6)
                        VStack(alignment: .leading, spacing: 2) {
                            HStack {
                                Text(season.title).font(.subheadline.weight(.semibold))
                                if isCurrent {
                                    FormationChip(text: "Now", tint: theme.accent, isSelected: true)
                                }
                            }
                            Text(season.character)
                                .font(.footnote)
                                .foregroundStyle(.secondary)
                                .fixedSize(horizontal: false, vertical: true)
                        }
                        Spacer(minLength: 0)
                    }
                    .padding(ViaSpacing.medium)
                    .background(isCurrent ? theme.wash : ViaColors.surface, in: RoundedRectangle(cornerRadius: ViaRadius.small))
                    .accessibilityElement(children: .combine)
                }
            }
        }
    }

    private var colorsBlock: some View {
        StudyBlock(eyebrow: "Vestments", title: "What the colors mean", tint: ViaColors.brass) {
            LazyVGrid(columns: [GridItem(.flexible(), spacing: ViaSpacing.small), GridItem(.flexible(), spacing: ViaSpacing.small)], spacing: ViaSpacing.small) {
                ForEach(LiturgicalColor.allCases, id: \.self) { color in
                    let theme = LiturgicalTheme.resolve(color)
                    VStack(alignment: .leading, spacing: ViaSpacing.xSmall) {
                        HStack(spacing: ViaSpacing.small) {
                            Circle()
                                .fill(theme.accent)
                                .frame(width: 16, height: 16)
                                .overlay { Circle().strokeBorder(ViaColors.hairline, lineWidth: 1) }
                            Text(color.title).font(.subheadline.weight(.semibold))
                        }
                        Text(color.meaning)
                            .font(.footnote)
                            .foregroundStyle(.secondary)
                            .fixedSize(horizontal: false, vertical: true)
                        Spacer(minLength: 0)
                    }
                    .padding(ViaSpacing.medium)
                    .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topLeading)
                    .background(theme.wash, in: RoundedRectangle(cornerRadius: ViaRadius.small))
                    .accessibilityElement(children: .combine)
                }
            }
        }
    }

    private var optionsBlock: some View {
        StudyBlock(eyebrow: "Your bishops’ conference", title: "Calendar settings", tint: ViaColors.brass) {
            Toggle(isOn: $environment.transfersSolemnitiesToSunday) {
                VStack(alignment: .leading, spacing: 2) {
                    Text("Move Epiphany, Ascension, and Corpus Christi to Sunday")
                        .font(.subheadline.weight(.semibold))
                    Text("As in most of the United States. Check your diocese.")
                        .font(.footnote)
                        .foregroundStyle(.secondary)
                }
            }
            .tint(ViaColors.accent)
            .padding(ViaSpacing.medium)
            .background(ViaColors.surface, in: RoundedRectangle(cornerRadius: ViaRadius.medium))

            Text("This calendar holds the universal solemnities, feasts, and better-known memorials. It does not include diocesan or national propers, and every entry is awaiting review.")
                .viaDisclosure()
        }
    }
}

// MARK: - Shared pieces

/// Today's liturgical day in its own color.
struct LiturgicalDayHero: View {
    let day: LiturgicalDay

    var body: some View {
        let theme = LiturgicalTheme.resolve(day.color)

        VStack(alignment: .leading, spacing: ViaSpacing.small) {
            HStack {
                Text(seasonLine)
                    .font(.caption.weight(.semibold))
                    .tracking(1.2)
                    .textCase(.uppercase)
                    .opacity(0.85)
                Spacer()
                LatinCross(thickness: 0.3, transomPosition: 0.33)
                    .fill(ViaColors.brass)
                    .frame(width: 14, height: 22)
                    .accessibilityHidden(true)
            }
            Text(day.title)
                .font(.system(.title, design: .serif))
                .fixedSize(horizontal: false, vertical: true)
            if day.rank >= .memorial, day.rank != .sunday {
                Text(day.rank.title)
                    .font(.subheadline.weight(.semibold))
                    .opacity(0.9)
            }
            Text("\(day.color.title) — \(day.color.meaning)")
                .font(.footnote)
                .opacity(0.85)
                .fixedSize(horizontal: false, vertical: true)
            Text(day.season.character)
                .font(.system(.subheadline, design: .serif).italic())
                .opacity(0.9)
                .padding(.top, ViaSpacing.xSmall)
        }
        .foregroundStyle(theme.onEmphasisSurface)
        .padding(ViaSpacing.large)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(theme.emphasisSurface, in: RoundedRectangle(cornerRadius: ViaRadius.xLarge, style: .continuous))
        .overlay(alignment: .bottomTrailing) {
            ArchedOpening()
                .strokeBorder(theme.onEmphasisSurface.opacity(0.12), lineWidth: 1.5)
                .frame(width: 70, height: 104)
                .padding(ViaSpacing.medium)
                .accessibilityHidden(true)
        }
        .accessibilityElement(children: .combine)
    }

    private var seasonLine: String {
        if let week = day.weekOfSeason {
            return "\(day.season.title) · Week \(week)"
        }
        return day.season.title
    }
}

/// One celebration, with its rank and color.
struct CelebrationRow: View {
    let celebration: Celebration
    let date: Date?

    var body: some View {
        let theme = LiturgicalTheme.resolve(celebration.color)
        let hasSaint = !SaintLibrary.profiles(forCelebrationID: celebration.id).isEmpty

        HStack(alignment: .top, spacing: ViaSpacing.medium) {
            if let date {
                VStack(spacing: 0) {
                    Text(date.formatted(.dateTime.month(.abbreviated)))
                        .font(.caption2.weight(.bold))
                        .textCase(.uppercase)
                    Text(date.formatted(.dateTime.day()))
                        .font(.system(.title3, design: .serif).weight(.semibold))
                }
                .foregroundStyle(theme.onEmphasisSurface)
                .frame(width: 46, height: 50)
                .background(theme.emphasisSurface, in: RoundedRectangle(cornerRadius: ViaRadius.small - 2))
            } else {
                Circle()
                    .fill(theme.accent)
                    .frame(width: 12, height: 12)
                    .padding(.top, 4)
            }
            VStack(alignment: .leading, spacing: 2) {
                Text(celebration.displayTitle)
                    .font(.subheadline.weight(.semibold))
                    .foregroundStyle(.primary)
                    .multilineTextAlignment(.leading)
                Text(celebration.rank.title)
                    .font(.caption.weight(.semibold))
                    .foregroundStyle(theme.accent)
                Text(celebration.summary)
                    .font(.footnote)
                    .foregroundStyle(.secondary)
                    .lineLimit(2)
                    .multilineTextAlignment(.leading)
            }
            Spacer(minLength: 0)
            if hasSaint {
                Image(systemName: "person.crop.circle")
                    .foregroundStyle(ViaColors.brass)
                    .accessibilityLabel("Has a saint story")
            }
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
    }
}

/// A single celebration, linked to the saints it remembers.
struct CelebrationDetailView: View {
    let celebration: Celebration
    let date: Date

    var body: some View {
        let theme = LiturgicalTheme.resolve(celebration.color)
        let saints = SaintLibrary.profiles(forCelebrationID: celebration.id)

        ScrollView {
            VStack(alignment: .leading, spacing: ViaSpacing.large) {
                VStack(alignment: .leading, spacing: ViaSpacing.small) {
                    Text(date.formatted(.dateTime.weekday(.wide).month(.wide).day()))
                        .font(.caption.weight(.semibold))
                        .tracking(1.2)
                        .textCase(.uppercase)
                        .opacity(0.85)
                    Text(celebration.title)
                        .font(.system(.title, design: .serif))
                        .fixedSize(horizontal: false, vertical: true)
                    Text("\(celebration.rank.title) · \(celebration.color.title)")
                        .font(.subheadline.weight(.semibold))
                        .opacity(0.9)
                }
                .foregroundStyle(theme.onEmphasisSurface)
                .padding(ViaSpacing.large)
                .frame(maxWidth: .infinity, alignment: .leading)
                .background(theme.emphasisSurface, in: RoundedRectangle(cornerRadius: ViaRadius.xLarge, style: .continuous))

                Text(celebration.summary).viaBody()

                if let virtue = celebration.virtue {
                    Label("Held up today: \(virtue)", systemImage: "leaf")
                        .font(.subheadline.weight(.semibold))
                        .foregroundStyle(theme.accent)
                }

                if !celebration.patronage.isEmpty {
                    StudyBlock(eyebrow: "Invoked for", title: "Patronage", tint: theme.accent) {
                        FlowLayout(spacing: ViaSpacing.small) {
                            ForEach(celebration.patronage, id: \.self) { item in
                                FormationChip(text: item, tint: theme.accent)
                            }
                        }
                    }
                }

                if !saints.isEmpty {
                    StudyBlock(eyebrow: "Cloud of Witnesses", title: "Read the story", tint: theme.accent) {
                        ForEach(saints) { saint in
                            NavigationLink {
                                SaintDetailView(saint: saint)
                            } label: {
                                SaintHeroCard(saint: saint, eyebrow: "Witness · practice · reflect")
                            }
                            .buttonStyle(.plain)
                        }
                    }
                }

                Text(celebration.color.meaning).viaDisclosure()
            }
            .padding(ViaSpacing.large)
            .viaPage()
        }
        .background(ViaColors.background.ignoresSafeArea())
        .navigationTitle(celebration.displayTitle)
        .navigationBarTitleDisplayMode(.inline)
    }
}
