//
//  FastingViews.swift
//  Lain_Via_Catholic_App_Design_2026
//
//  Fasting and abstinence as the reader's bishops' conference asks it:
//  today, the days ahead, the norms with their sources, the fast before
//  Communion, and who is excused. Nothing is recorded or counted.
//

import SwiftUI

extension PenanceAge {
    /// Where the reader's optional age band is kept, on this device only.
    static let storageKey = "practice.fasting.age"
}

/// Fasting and abstinence, for the conference whose calendar Via follows.
struct FastingView: View {
    let conference: PenanceConference
    let liturgicalCalendar: LiturgicalCalendar
    var today: Date = .now

    @AppStorage(PenanceAge.storageKey) private var ageRaw = PenanceAge.unspecified.rawValue

    private let tint = FormationTheme.virtue.tint

    private var age: PenanceAge { PenanceAge(rawValue: ageRaw) ?? .unspecified }

    private var todayDay: PenanceDay {
        FastingRules.day(for: today, conference: conference, liturgicalCalendar: liturgicalCalendar)
    }

    private var comingDays: [PenanceDay] {
        guard let tomorrow = Calendar.liturgical.date(byAdding: .day, value: 1, to: today) else { return [] }
        return FastingRules.upcoming(from: tomorrow, days: 21, conference: conference, liturgicalCalendar: liturgicalCalendar)
    }

    var body: some View {
        List {
            Section {
                FastingTodaySummary(day: todayDay, age: age, tint: tint)
                    .padding(.vertical, ViaSpacing.small)
            } header: {
                Text(today.formatted(.dateTime.weekday(.wide).month(.wide).day()))
            }

            Section {
                Picker("Your age", selection: $ageRaw) {
                    ForEach(PenanceAge.allCases) { band in
                        Text(band.title).tag(band.rawValue)
                    }
                }
                .pickerStyle(.menu)
                .accessibilityIdentifier("fasting.age")
            } footer: {
                Text("Optional. It stays on this device and only adds a line for you above.")
            }

            Section {
                if comingDays.isEmpty {
                    Text("Nothing is asked in the next three weeks.")
                        .viaSupporting()
                }
                ForEach(comingDays) { day in
                    VStack(alignment: .leading, spacing: 2) {
                        Text(day.date.formatted(.dateTime.weekday(.wide).month(.abbreviated).day()))
                            .font(.footnote)
                            .foregroundStyle(.secondary)
                        Text(day.title ?? "")
                            .font(.body.weight(.medium))
                            .fixedSize(horizontal: false, vertical: true)
                    }
                    .accessibilityElement(children: .combine)
                }
            } header: {
                Text("The next three weeks")
            }

            Section {
                ForEach(conference.rules, id: \.self) { rule in
                    Label {
                        Text(rule).fixedSize(horizontal: false, vertical: true)
                    } icon: {
                        Image(systemName: "circle.fill")
                            .font(.system(size: 6))
                            .foregroundStyle(tint)
                    }
                }
                if let source = conference.source {
                    Link(destination: source.url) {
                        Label(source.title, systemImage: "safari")
                    }
                }
                if let source = conference.secondarySource {
                    Link(destination: source.url) {
                        Label(source.title, systemImage: "safari")
                    }
                }
            } header: {
                Text(conference.name)
            } footer: {
                if conference.isCheckedAgainstConference {
                    Text("Checked against what the conference publishes. Via follows your calendar’s conference, set in Settings.")
                } else {
                    Text("Your bishops’ conference may add details — ask your parish. Via shows the universal law until it has checked your conference’s norms.")
                }
            }

            Section {
                ForEach(FastingRules.eucharisticFast, id: \.self) { line in
                    Text(line).fixedSize(horizontal: false, vertical: true)
                }
                CitationLabel(text: FastingRules.eucharisticFastCitation)
            } header: {
                Text("The fast before Communion")
            }

            Section {
                ForEach(FastingRules.exemptions, id: \.self) { line in
                    Text(line).fixedSize(horizontal: false, vertical: true)
                }
                CitationLabel(text: FastingRules.citation)
            } header: {
                Text("If you can’t")
            } footer: {
                Text("Via describes the Church’s discipline. It isn’t medical advice. Speak with your pastor or a doctor about your own situation.")
            }
        }
        .viaListBackground()
        .navigationTitle("Fasting and abstinence")
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            ToolbarItem(placement: .topBarTrailing) {
                ViaInfoButton("About fasting and abstinence", title: "About fasting and abstinence") {
                    ViaInfoSection("What the words mean", symbol: "fork.knife",
                        "Abstinence means no meat. Fasting means eating less: one full meal, and two smaller meals that together aren’t equal to it.")
                    ViaInfoSection("Why the Church asks it", symbol: "heart",
                        "Fasting, prayer, and almsgiving turn the heart back to God and open it to others. Penance is an offering, not a test.")
                    ViaInfoSection("Whose rules", symbol: "building.columns",
                        "The universal law sets the days and ages (canons 1249–1253). Each bishops’ conference fills in the details. Via shows the conference of the calendar you follow.")
                    ViaInfoSection("Private", symbol: "lock",
                        "Via never records whether you fasted. Your age, if you give it, stays on this device.")
                    ViaInfoWhy(.graceIsNotAScore, "Fasting is an offering to God, so Via never records it, counts it, or mentions a day you missed.")
                }
            }
        }
    }
}

/// Today's fasting status: the headline, what it asks, and the reader's own
/// line when they've given their age.
struct FastingTodaySummary: View {
    let day: PenanceDay
    let age: PenanceAge
    var tint: Color = FormationTheme.virtue.tint

    var body: some View {
        VStack(alignment: .leading, spacing: ViaSpacing.small) {
            HStack(alignment: .firstTextBaseline, spacing: ViaSpacing.small) {
                SacredMark(.cross, size: 18, relativeTo: .headline)
                    .foregroundStyle(tint)
                Text(day.todayHeadline ?? String(localized: "No fast or abstinence today"))
                    .font(.system(.headline, design: .serif))
                    .fixedSize(horizontal: false, vertical: true)
            }
            if let detail = day.detail {
                Text(detail)
                    .fixedSize(horizontal: false, vertical: true)
            } else if day.occasion == .weekdayOfLent {
                Text("Lent is a season of penance. Nothing more is required today.")
                    .fixedSize(horizontal: false, vertical: true)
            }
            if let note = day.personalNote(for: age) {
                Text(note)
                    .font(.callout.weight(.semibold))
                    .foregroundStyle(tint)
                    .fixedSize(horizontal: false, vertical: true)
            }
        }
        .accessibilityElement(children: .combine)
    }
}
