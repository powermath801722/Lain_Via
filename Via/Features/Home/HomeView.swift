//
//  HomeView.swift
//  Lain_Via_Catholic_App_Design_2026
//
//  Three distinct zones: today's invitation, the next few practices, and the
//  living parish. Not a long stack of identical rounded cards.
//

import SwiftUI

struct HomeView: View {
    let environment: AppEnvironment
    let onSelectPractice: () -> Void
    let onSelectParish: () -> Void
    let onSelectGive: () -> Void

    @Environment(\.viaReduceMotion) private var reduceMotion

    private var liturgicalDay: LiturgicalDay? {
        environment.liturgicalCalendar.day(for: today)
    }

    /// Quiet Mode removes promotional content, including funding appeals.
    private var isQuiet: Bool {
        environment.isQuietModeEnabled
    }

    private var preferences: ReflectionPreferences {
        (try? environment.parishStore.reflectionPreferences()) ?? .default
    }

    /// How many practices Home shows before deferring to the Practice tab.
    private let previewCount = 3

    private var today: Date { Date() }

    /// Reads use `try?` because they run during view-body evaluation, where
    /// recording an error would mutate observable state mid-update.
    private var practices: [DailyPractice] {
        (try? environment.practiceEngine.dailyPractices(on: today)) ?? []
    }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: ViaSpacing.xLarge) {
                masthead
                if let profile = (try? environment.accountStore.profile()) ?? nil,
                   let patron = environment.memberStore.patronFeastToday(today) {
                    PatronFeastCard(saint: patron, name: profile.displayName.split(separator: " ").first.map(String.init))
                }
                todayShelf
                prayTodayZone
                practiceZone
                parishZone
                if !isQuiet {
                    needZone
                }
            }
            .padding(ViaSpacing.large)
            .viaPage()
        }
        .viaScreenBackground()
        .navigationTitle("Via")
        .navigationBarTitleDisplayMode(.inline)
    }

    // MARK: - Zone 1 · Masthead

    private var masthead: some View {
        VStack(alignment: .leading, spacing: ViaSpacing.small) {
            Text(today.formatted(.dateTime.weekday(.wide).month(.wide).day()))
                .viaEyebrow()

            Text(greeting)
                .viaDisplay()

            // Today's celebration in its own color, over the season's theme.
            if let liturgicalDay, liturgicalDay.hasFeastColor {
                FeastMarker(day: liturgicalDay)
                    .padding(.top, ViaSpacing.xSmall)
            }
        }
        .accessibilityElement(children: .combine)
    }

    // MARK: - Today, side by side

    /// The day in the Church, today's invitation, and a witness, stacked full
    /// width so the page only scrolls one way.
    private var todayShelf: some View {
        VStack(alignment: .leading, spacing: ViaSpacing.medium) {
            ViaSectionLabel(text: "Today")
            VStack(spacing: ViaSpacing.medium) {
                if let liturgicalDay {
                    LiturgicalDayHero(day: liturgicalDay)
                }

                if let invitation = DailyInvitationLibrary.invitation(for: today) {
                    NavigationLink {
                        GuidedPrayerView(
                            guide: .lectio,
                            theme: .scripture,
                            reading: invitation.passageText.map {
                                ScriptureReading(reference: invitation.scriptureReference, text: $0)
                            }
                        )
                    } label: {
                        invitationCard(invitation)
                    }
                    .buttonStyle(.plain)
                    .accessibilityHint("Pray with this verse using Lectio Divina")
                }

                if let saint = SaintLibrary.witness(for: liturgicalDay, date: today) {
                    NavigationLink {
                        SaintDetailView(saint: saint)
                    } label: {
                        SaintHeroCard(saint: saint, eyebrow: "A witness for today")
                            .frame(maxWidth: .infinity, minHeight: 220)
                    }
                    .buttonStyle(.plain)
                }
            }
        }
    }

    private func invitationCard(_ invitation: DailyInvitation) -> some View {
        VStack(alignment: .leading, spacing: ViaSpacing.medium) {
            // The eyebrow's weight, in the card's own ink: the shared muted
            // gray is for pages and fell to low contrast on the deep block.
            Text("Today's invitation")
                .font(.subheadline.weight(.semibold))
                .foregroundStyle(ViaColors.onEmphasisSurface.opacity(0.85))
            Text(invitation.headline)
                .font(.system(.title, design: .serif))
                .fixedSize(horizontal: false, vertical: true)
            Text(invitation.body)
                .viaBody()
            Spacer(minLength: 0)
            HStack {
                Text(invitation.scriptureReference)
                    .font(.subheadline.weight(.medium))
                Spacer()
                Label("Pray with it", systemImage: "text.book.closed")
                    .font(.caption.weight(.semibold))
                    .opacity(0.85)
            }
        }
        .foregroundStyle(ViaColors.onEmphasisSurface)
        .padding(ViaSpacing.large)
        .frame(maxWidth: .infinity, alignment: .topLeading)
        .background(ViaColors.emphasisSurface, in: RoundedRectangle(cornerRadius: ViaRadius.xLarge))
        .accessibilityElement(children: .combine)
    }

    // MARK: - Pray today

    /// The prayer of this hour, and the Church's readings for today's Mass,
    /// each one tap away.
    private var prayTodayZone: some View {
        let hour = Calendar.current.component(.hour, from: today)
        let moment = PrayerStudy.rhythm.first { $0.isCurrent(hour: hour) }

        return VStack(alignment: .leading, spacing: ViaSpacing.medium) {
            ViaSectionLabel(text: "Pray today")

            if let moment {
                NavigationLink {
                    if let guide = moment.guide {
                        GuidedPrayerView(guide: guide, theme: .prayer)
                    } else if let id = moment.prayerID, let prayer = PrayerLibrary.prayer(id: id) {
                        PrayerDetailView(prayer: prayer)
                    } else {
                        PrayerFormationView()
                    }
                } label: {
                    FormationLinkRow(
                        title: .verbatim(moment.title),
                        detail: .verbatim(moment.detail),
                        symbol: moment.symbolName,
                        tint: FormationTheme.prayer.tint
                    )
                }
                .buttonStyle(.plain)
                .accessibilityIdentifier("home.prayNow")
            }

            if let url = Self.massReadingsURL(for: today) {
                Link(destination: url) {
                    FormationLinkRow(
                        title: "Today’s Mass readings",
                        detail: "The readings for today, from the USCCB",
                        symbol: "book.pages",
                        tint: FormationTheme.scripture.tint
                    )
                }
                .buttonStyle(.plain)
                .accessibilityIdentifier("home.massReadings")
            }
        }
    }

    /// The USCCB's page for a day's readings, e.g. …/readings/111826.cfm.
    static func massReadingsURL(for date: Date) -> URL? {
        let parts = Calendar(identifier: .gregorian).dateComponents([.month, .day, .year], from: date)
        guard let month = parts.month, let day = parts.day, let year = parts.year else { return nil }
        let stamp = String(format: "%02d%02d%02d", month, day, year % 100)
        return URL(string: "https://bible.usccb.org/bible/readings/\(stamp).cfm")
    }

    // MARK: - Zone 3 · The next few practices

    private var practiceZone: some View {
        VStack(alignment: .leading, spacing: ViaSpacing.medium) {
            HStack(alignment: .firstTextBaseline) {
                Text("Your practices")
                    .font(.title3.weight(.semibold))
                Spacer()
                Text("\(practices.count(where: \.isCompleted)) of \(practices.count)")
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
                    .monospacedDigit()
            }

            // Shown only for readers who asked for streaks (Charter, Principle 1).
            if preferences.effectivelyShowsStreaks,
               let streak = try? environment.practiceEngine.currentStreak(endingOn: today), streak > 0 {
                Label("\(streak)-day rhythm", systemImage: "calendar.badge.checkmark")
                    .font(.footnote.weight(.semibold))
                    .foregroundStyle(ViaColors.success)
            }

            ForEach(practices.prefix(previewCount)) { practice in
                PracticeRow(practice: practice) {
                    toggle(practice)
                }
                .padding(.horizontal, ViaSpacing.standard)
                .padding(.vertical, ViaSpacing.small)
                .background(
                    ViaColors.surface,
                    in: RoundedRectangle(cornerRadius: ViaRadius.small)
                )
            }

            ViaPrimaryButton(
                title: practices.count > previewCount ? "See all \(practices.count) practices" : "Open Practice",
                systemImage: "arrow.right",
                action: onSelectPractice
            )
        }
    }

    // MARK: - Zone 4 · The living parish

    private var parishZone: some View {
        VStack(alignment: .leading, spacing: ViaSpacing.medium) {
            ViaSectionLabel(text: "Your parish")

            // The illustration is a navigation surface, not decoration.
            Button(action: onSelectParish) {
                VStack(alignment: .leading, spacing: ViaSpacing.medium) {
                    ParishIllustration(activity: SampleContent.activity(for: activeContext.parishID, at: today), liturgicalDay: liturgicalDay)
                        .frame(height: 190)
                        .clipShape(RoundedRectangle(cornerRadius: ViaRadius.large))

                    VStack(alignment: .leading, spacing: ViaSpacing.xSmall) {
                        Text(parishName)
                            .font(.title3.weight(.semibold))
                            .foregroundStyle(.primary)
                            .fixedSize(horizontal: false, vertical: true)


                    }
                }
                .contentShape(Rectangle())
            }
            .buttonStyle(.plain)
            .accessibilityElement(children: .combine)
            .accessibilityAddTraits(.isButton)
            .accessibilityHint("Opens the parish tab")

            if isVisiting {
                Label("You are visiting another parish", systemImage: "suitcase.rolling")
                    .font(.footnote.weight(.medium))
                    .foregroundStyle(ViaColors.warning)
            }

            if let parishID = activeContext.parishID,
               let event = SampleContent.events(for: parishID).first {
                NavigationLink {
                    ParishEventDetailView(event: event)
                } label: {
                    ParishEventRow(event: event)
                }
                .buttonStyle(.plain)
            }
        }
    }

    // MARK: - Zone 5 · One concrete need

    @ViewBuilder
    private var needZone: some View {
        if let request = SampleContent.featuredFundingRequest {
            VStack(alignment: .leading, spacing: ViaSpacing.medium) {
                ViaSectionLabel(text: "A need near you")

                FundingCard(request: request, onOpenDetails: onSelectGive)
            }
        }
    }

    // MARK: - Helpers

    private var activeContext: ActiveParishContext {
        (try? environment.parishStore.activeContext(at: today)) ?? .none
    }

    private var isVisiting: Bool { activeContext.isVisit }

    /// "Good morning, Jacob" — the reader's first name when they have a
    /// profile, and the time of day either way.
    private var greeting: String {
        let hour = Calendar.current.component(.hour, from: today)
        let salutation = switch hour {
        case 5..<12: String(localized: "Good morning")
        case 12..<17: String(localized: "Good afternoon")
        default: String(localized: "Good evening")
        }
        let profile = (try? environment.accountStore.profile()) ?? nil
        guard let firstName = profile?.displayName.split(separator: " ").first else {
            return salutation
        }
        return "\(salutation), \(firstName)"
    }

    private var parishName: String {
        let parish = (try? environment.parishStore.activeParish(at: today)) ?? nil
        return parish?.name ?? "Life around the parish"
    }

    /// Records or undoes a practice, then saves. A personal practice deliberately
    /// does *not* change the parish illustration (Charter, Principle 1).
    private func toggle(_ practice: DailyPractice) {
        viaAnimated(reduceMotion: reduceMotion) {
            environment.perform {
                try environment.practiceEngine.togglePractice(
                    habitID: practice.habit.id,
                    on: today
                )
            }
        }
    }
}
