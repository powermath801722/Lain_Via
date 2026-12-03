//
//  PrayerFormationView.swift
//  Lain_Via_Catholic_App_Design_2026
//
//  Formation 01 · Prayer — what the Church teaches about prayer, a daily rhythm
//  to borrow, the prayer library, the Rosary, and two guided prayers.
//

import SwiftUI

struct PrayerFormationView: View {
    private let theme = FormationTheme.prayer

    private var currentHour: Int { Calendar.current.component(.hour, from: Date()) }
    private var todaysMysteries: RosaryMysterySet { .suggested(for: Date()) }

    var body: some View {
        FormationPage(title: theme.title) {
            FormationHero(theme: theme, tagline: "The raising of the mind and heart to God")
            StudyStatusNote()

            StudyBlock(eyebrow: "What prayer is", title: "A surge of the heart", tint: theme.tint) {
                StudyParagraphs(paragraphs: PrayerStudy.introduction, citation: PrayerStudy.introductionCitation)
            }

            rhythmBlock
            guidesBlock

            FormationOrnament()

            StudyBlock(eyebrow: "Five forms", title: "How the Church prays", tint: theme.tint) {
                VStack(spacing: ViaSpacing.small) {
                    ForEach(Array(PrayerStudy.forms.enumerated()), id: \.element.id) { offset, form in
                        ExpandableStudySection(section: form, tint: theme.tint, index: offset + 1)
                    }
                }
            }

            StudyBlock(eyebrow: "Three expressions", title: "Vocal, meditative, contemplative", tint: theme.tint) {
                // Full width, one under another: these are paragraphs, too
                // long for a two-column grid without breaking words.
                VStack(spacing: ViaSpacing.medium) {
                    ForEach(Array(PrayerStudy.expressions.enumerated()), id: \.element.id) { offset, expression in
                        expressionCard(expression, symbol: ["text.bubble", "brain.head.profile", "eye"][offset % 3])
                            .frame(maxWidth: .infinity, alignment: .leading)
                    }
                }
            }

            battleCard

            StudyBlock(eyebrow: "Make it yours", title: "Add to your rule of life", tint: theme.tint) {
                SuggestedPracticeList(practices: PrayerStudy.practices, tint: theme.tint)
            }

            StudyBlock(eyebrow: "Self-review", title: "Test your understanding", tint: theme.tint) {
                StudyCardDeck(cards: PrayerStudy.cards, tint: theme.tint)
            }

            StudyBlock(eyebrow: "Go to the source", title: "Sources", tint: theme.tint) {
                StudySourcesList(sources: PrayerStudy.sources, tint: theme.tint)
                Text(PrayerLibrary.liturgicalTextsNote).viaDisclosure()
            }
        }
    }

    // MARK: - Rhythm

    private var rhythmBlock: some View {
        StudyBlock(eyebrow: "A day of prayer", title: "Pray through the day", tint: theme.tint) {
            VStack(spacing: ViaSpacing.small) {
                ForEach(PrayerStudy.rhythm) { moment in
                    NavigationLink {
                        rhythmDestination(moment)
                    } label: {
                        rhythmRow(moment, isNow: moment.isCurrent(hour: currentHour))
                    }
                    .buttonStyle(.plain)
                }
            }
            Text(PrayerStudy.rhythmNote).viaSupporting()
            CitationLabel(text: PrayerStudy.rhythmCitation)
        }
    }

    @ViewBuilder
    private func rhythmDestination(_ moment: PrayerRhythm) -> some View {
        if let guide = moment.guide {
            GuidedPrayerView(guide: guide, theme: theme)
        } else if let id = moment.prayerID, let prayer = PrayerLibrary.prayer(id: id) {
            PrayerDetailView(prayer: prayer)
        } else {
            PrayerLibraryView()
        }
    }

    private func rhythmRow(_ moment: PrayerRhythm, isNow: Bool) -> some View {
        HStack(spacing: ViaSpacing.medium) {
            Image(systemName: moment.symbolName)
                .font(.body.weight(.medium))
                .foregroundStyle(isNow ? Color.white : theme.tint)
                .frame(width: 40, height: 40)
                .background(isNow ? AnyShapeStyle(theme.tint) : AnyShapeStyle(theme.tint.opacity(0.1)), in: Circle())
                .accessibilityHidden(true)

            VStack(alignment: .leading, spacing: 2) {
                HStack(spacing: ViaSpacing.small) {
                    Text(moment.time).viaEyebrow(tracking: 1)
                    if isNow {
                        Text("Now")
                            .font(.caption2.weight(.bold))
                            .foregroundStyle(.white)
                            .padding(.horizontal, 6)
                            .padding(.vertical, 1)
                            .background(theme.tint, in: Capsule())
                    }
                }
                Text(moment.title).font(.body.weight(.semibold))
                Text(moment.detail)
                    .font(.footnote)
                    .foregroundStyle(.secondary)
                    .fixedSize(horizontal: false, vertical: true)
            }
            Spacer(minLength: 0)
            Image(systemName: "chevron.right")
                .font(.footnote.weight(.semibold))
                .foregroundStyle(.tertiary)
                .accessibilityHidden(true)
        }
        .padding(ViaSpacing.medium)
        .background(isNow ? theme.tint.opacity(0.08) : ViaColors.surface, in: RoundedRectangle(cornerRadius: ViaRadius.medium))
        .overlay {
            RoundedRectangle(cornerRadius: ViaRadius.medium)
                .strokeBorder(isNow ? theme.tint.opacity(0.4) : ViaColors.hairline, lineWidth: 1)
        }
        .contentShape(Rectangle())
        .accessibilityElement(children: .combine)
        .accessibilityValue(isNow ? "Suggested for now" : "")
    }

    // MARK: - Guides

    private var guidesBlock: some View {
        StudyBlock(eyebrow: "Pray now", title: "Guides and prayers", tint: theme.tint) {
            NavigationLink {
                RosaryView(theme: theme)
            } label: {
                FormationLinkRow(
                    title: "The Holy Rosary",
                    detail: "Today: \(todaysMysteries.title). With a guided bead counter.",
                    symbol: todaysMysteries.symbolName,
                    tint: theme.tint
                )
            }
            .buttonStyle(.plain)

            ForEach(GuidedPrayer.allCases) { guide in
                NavigationLink {
                    GuidedPrayerView(guide: guide, theme: theme)
                } label: {
                    FormationLinkRow(title: .verbatim(guide.title), detail: .verbatim(guide.subtitle), symbol: guide.symbolName, tint: theme.tint)
                }
                .buttonStyle(.plain)
            }

            NavigationLink {
                PrayerLibraryView()
            } label: {
                FormationLinkRow(
                    title: "Prayer library",
                    detail: "Traditional prayers of the Church, in five collections.",
                    symbol: "books.vertical",
                    tint: theme.tint,
                    trailing: "\(PrayerLibrary.all.count)"
                )
            }
            .buttonStyle(.plain)
        }
    }

    // MARK: - Cards

    private func expressionCard(_ section: StudySection, symbol: String) -> some View {
        HStack(alignment: .top, spacing: ViaSpacing.standard) {
            Image(systemName: symbol)
                .font(.title3)
                .foregroundStyle(theme.tint)
                .frame(width: 44, height: 44)
                .background(theme.tint.opacity(0.1), in: RoundedRectangle(cornerRadius: ViaRadius.small))
                .accessibilityHidden(true)
            VStack(alignment: .leading, spacing: ViaSpacing.small) {
                Text(section.title).font(.headline)
                StudyParagraphs(paragraphs: section.paragraphs, citation: section.citation)
            }
        }
        .padding(ViaSpacing.standard)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(ViaColors.surface, in: RoundedRectangle(cornerRadius: ViaRadius.medium))
        .overlay {
            RoundedRectangle(cornerRadius: ViaRadius.medium).strokeBorder(ViaColors.hairline, lineWidth: 1)
        }
    }

    private var battleCard: some View {
        VStack(alignment: .leading, spacing: ViaSpacing.medium) {
            Label("When prayer is hard", systemImage: "cloud.sun")
                .font(.caption.weight(.semibold))
                .textCase(nil)
                .opacity(0.85)
            Text(PrayerStudy.battle.title)
                .font(.system(.title2, design: .serif))
            ForEach(Array(PrayerStudy.battle.paragraphs.enumerated()), id: \.offset) { _, paragraph in
                Text(paragraph).viaBody()
            }
            if let citation = PrayerStudy.battle.citation {
                CitationLabel(text: citation)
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
}

// MARK: - Prayer library

struct PrayerLibraryView: View {
    @State private var query = ""
    @State private var category: PrayerCategory?

    private let tint = FormationTheme.prayer.tint

    private var results: [Prayer] {
        let matches = PrayerLibrary.search(query)
        guard let category else { return matches }
        return matches.filter { $0.category == category }
    }

    var body: some View {
        FormationPage(title: "Prayer library") {
            FormationDetailHeader(
                theme: .prayer,
                eyebrow: "Prayer",
                title: "Prayer library",
                subtitle: "Traditional English texts in long common use.",
                symbol: "books.vertical"
            )

            // Wrapped onto as many lines as it needs, never a sideways row.
            FlowLayout(spacing: ViaSpacing.small) {
                Button { category = nil } label: {
                    FormationChip(text: "All", tint: tint, isSelected: category == nil)
                }
                ForEach(PrayerCategory.allCases) { item in
                    Button { category = (category == item) ? nil : item } label: {
                        FormationChip(text: .verbatim(item.title), symbol: item.symbolName, tint: tint, isSelected: category == item)
                    }
                }
            }
            .buttonStyle(.plain)

            if results.isEmpty {
                ContentUnavailableView.search(text: query)
            } else {
                ForEach(PrayerCategory.allCases) { section in
                    let prayers = results.filter { $0.category == section }
                    if !prayers.isEmpty {
                        VStack(alignment: .leading, spacing: ViaSpacing.small) {
                            Label(section.title, systemImage: section.symbolName)
                                .font(.headline)
                                .foregroundStyle(tint)
                            ForEach(prayers) { prayer in
                                NavigationLink {
                                    PrayerDetailView(prayer: prayer)
                                } label: {
                                    prayerRow(prayer)
                                }
                                .buttonStyle(.plain)
                            }
                        }
                    }
                }
            }

            Text(PrayerLibrary.liturgicalTextsNote).viaDisclosure()
        }
        .searchable(text: $query, placement: .navigationBarDrawer(displayMode: .automatic), prompt: "Search prayers")
    }

    private func prayerRow(_ prayer: Prayer) -> some View {
        VStack(alignment: .leading, spacing: ViaSpacing.xSmall) {
            HStack {
                Text(prayer.title).font(.body.weight(.semibold)).foregroundStyle(.primary)
                Spacer()
                Image(systemName: "chevron.right")
                    .font(.footnote.weight(.semibold))
                    .foregroundStyle(.tertiary)
                    .accessibilityHidden(true)
            }
            Text(prayer.text)
                .font(.system(.footnote, design: .serif))
                .foregroundStyle(.secondary)
                .lineLimit(2)
        }
        .padding(ViaSpacing.medium)
        .background(ViaColors.surface, in: RoundedRectangle(cornerRadius: ViaRadius.small))
        .overlay {
            RoundedRectangle(cornerRadius: ViaRadius.small).strokeBorder(ViaColors.hairline, lineWidth: 1)
        }
        .contentShape(Rectangle())
    }
}

struct PrayerDetailView: View {
    let prayer: Prayer

    private let theme = FormationTheme.prayer

    @Environment(AppEnvironment.self) private var appEnvironment: AppEnvironment?

    /// Saving a prayer is for signed-in readers; praying it never is.
    private var canSave: Bool {
        appEnvironment.map { ((try? $0.accountStore.profile()) ?? nil) != nil } ?? false
    }

    var body: some View {
        FormationPage(title: prayer.title) {
            FormationDetailHeader(
                theme: theme,
                eyebrow: prayer.category.title,
                title: prayer.title,
                symbol: prayer.category.symbolName
            )

            // A guide for parents, never a limit (Learn › Age by age).
            if let stage = FaithStage.whereOftenLearned(prayerID: prayer.id) {
                Label("Often learned: \(stage.title), \(stage.ages).", systemImage: "figure.and.child.holdinghands")
                    .font(.caption)
                    .foregroundStyle(.secondary)
                    .fixedSize(horizontal: false, vertical: true)
            }

            VStack(alignment: .leading, spacing: ViaSpacing.standard) {
                Image(systemName: "quote.opening")
                    .font(.title)
                    .foregroundStyle(theme.tint.opacity(0.5))
                    .accessibilityHidden(true)
                Text(prayer.text)
                    .font(.system(.title3, design: .serif))
                    .lineSpacing(6)
                    .fixedSize(horizontal: false, vertical: true)
                    .textSelection(.enabled)
            }
            .padding(ViaSpacing.large)
            .frame(maxWidth: .infinity, alignment: .leading)
            .background(ViaColors.surface, in: RoundedRectangle(cornerRadius: ViaRadius.xLarge, style: .continuous))
            .overlay {
                RoundedRectangle(cornerRadius: ViaRadius.xLarge, style: .continuous)
                    .strokeBorder(ViaColors.hairline, lineWidth: 1)
            }

            if let note = prayer.note {
                StudyBlock(eyebrow: "About this prayer", title: "Origin and use", tint: theme.tint) {
                    Text(note).viaBody()
                }
            }

            ShareLink(item: "\(prayer.title)\n\n\(prayer.text)") {
                Label("Share this prayer", systemImage: "square.and.arrow.up")
                    .font(.body.weight(.semibold))
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, ViaSpacing.medium)
            }
            .buttonStyle(.bordered)
            .tint(theme.tint)
        }
        .toolbar {
            if canSave, let members = appEnvironment?.memberStore {
                ToolbarItem(placement: .primaryAction) {
                    Button {
                        members.toggleSaved(prayer)
                    } label: {
                        Label(members.isSaved(prayer) ? "Remove from saved prayers" : "Save this prayer",
                              systemImage: members.isSaved(prayer) ? "bookmark.fill" : "bookmark")
                    }
                    .accessibilityIdentifier("prayer.save")
                }
            }
        }
    }
}

// MARK: - Rosary

struct RosaryView: View {
    let theme: FormationTheme

    @State private var selection: RosaryMysterySet = .suggested(for: Date())

    private var suggested: RosaryMysterySet { .suggested(for: Date()) }

    var body: some View {
        FormationPage(title: "The Rosary") {
            FormationDetailHeader(
                theme: theme,
                eyebrow: "Prayer",
                title: "The Holy Rosary",
                subtitle: "Today the Church suggests the \(suggested.title).",
                symbol: "circle.dotted"
            )

            StudyParagraphs(paragraphs: [RosaryGuide.introduction], citation: RosaryGuide.introductionCitation)

            ViaChoiceChips(
                items: RosaryMysterySet.allCases,
                selection: $selection,
                value: { $0 },
                title: { $0.title.replacingOccurrences(of: " Mysteries", with: "") },
                tint: theme.tint
            )

            VStack(alignment: .leading, spacing: ViaSpacing.medium) {
                HStack {
                    Label(selection.title, systemImage: selection.symbolName)
                        .font(.headline)
                        .foregroundStyle(theme.tint)
                    Spacer()
                    if selection == suggested {
                        FormationChip(text: "Today", tint: theme.tint, isSelected: true)
                    }
                }
                Text("Traditionally prayed on \(selection.traditionalDays).")
                    .viaSupporting()

                ForEach(Array(selection.mysteries.enumerated()), id: \.element.id) { offset, mystery in
                    mysteryRow(mystery, decade: offset + 1)
                }
            }
            .padding(ViaSpacing.standard)
            .background(ViaColors.surface, in: RoundedRectangle(cornerRadius: ViaRadius.large))
            .overlay {
                RoundedRectangle(cornerRadius: ViaRadius.large).strokeBorder(ViaColors.hairline, lineWidth: 1)
            }

            NavigationLink {
                RosaryPrayerView(set: selection, theme: theme)
            } label: {
                Label("Pray the \(selection.title)", systemImage: "play.fill")
                    .font(.body.weight(.semibold))
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, ViaSpacing.standard)
                    .background(theme.tint, in: RoundedRectangle(cornerRadius: ViaRadius.small))
                    .foregroundStyle(.white)
            }
            .buttonStyle(.plain)

            StudyBlock(eyebrow: "How to pray it", title: "The shape of the Rosary", tint: theme.tint) {
                StudyBulletList(items: [
                    "Opening: Sign of the Cross, Apostles’ Creed, Our Father, three Hail Marys, Glory Be.",
                    "Each decade: announce the mystery, then an Our Father, ten Hail Marys, a Glory Be, and the Fatima Prayer.",
                    "Closing: Hail, Holy Queen, and the Sign of the Cross."
                ], tint: theme.tint)
            }
        }
    }

    private func mysteryRow(_ mystery: RosaryMystery, decade: Int) -> some View {
        HStack(alignment: .top, spacing: ViaSpacing.medium) {
            Text("\(decade)")
                .font(.system(.title3, design: .serif).weight(.semibold))
                .foregroundStyle(theme.tint)
                .frame(width: 28)
            VStack(alignment: .leading, spacing: 2) {
                Text(mystery.title).font(.body.weight(.semibold))
                Text(mystery.scripture)
                    .font(.footnote.weight(.medium))
                    .foregroundStyle(.secondary)
                Text("Fruit: \(mystery.fruit)")
                    .font(.footnote)
                    .foregroundStyle(theme.tint)
            }
        }
        .accessibilityElement(children: .combine)
    }
}

/// Prays the Rosary one step at a time, with a bead counter.
struct RosaryPrayerView: View {
    let set: RosaryMysterySet
    let theme: FormationTheme

    @State private var index = 0
    @Environment(\.dismiss) private var dismiss
    @Environment(\.viaReduceMotion) private var reduceMotion
    @Environment(AppEnvironment.self) private var appEnvironment: AppEnvironment?

    @State private var liveActivity = RosaryLiveActivity()

    private var steps: [RosaryStep] { RosaryGuide.steps(for: set) }

    private var isOnLastStep: Bool { index >= steps.count - 1 }

    /// Today's color, so the Lock Screen matches the app.
    private var colorName: String {
        appEnvironment?.liturgicalCalendar.day(for: Date())?.themeColor.rawValue ?? "green"
    }
    private var step: RosaryStep { steps[min(index, steps.count - 1)] }

    var body: some View {
        VStack(spacing: 0) {
            progressHeader
            ScrollView {
                VStack(alignment: .leading, spacing: ViaSpacing.large) {
                    beadRow
                    stepCard
                        // Like moving a finger to the next bead: tap the
                        // prayer to go on.
                        .contentShape(Rectangle())
                        .onTapGesture { if !isOnLastStep { move(by: 1) } }
                        .accessibilityAction(named: "Next bead") { move(by: 1) }
                    if index == 0 {
                        Label("Tap the prayer or Next to move to each bead.", systemImage: "hand.tap")
                            .font(.footnote)
                            .foregroundStyle(.secondary)
                    }
                }
                .padding(ViaSpacing.large)
                .viaPage()
            }
            controls
        }
        .viaScreenBackground()
        // A light tap with each bead, as the beads pass through the fingers.
        .viaHaptic(.bead, trigger: index)
        .navigationTitle(set.title)
        .navigationBarTitleDisplayMode(.inline)
        // The place in the Rosary follows the reader onto the Lock Screen.
        .onAppear { liveActivity.start(set: set, colorName: colorName, at: step) }
        .onChange(of: index) { liveActivity.update(set: set, step: step, isFinished: isOnLastStep) }
        .onDisappear { liveActivity.end(set: set, step: step, isFinished: isOnLastStep) }
    }

    private var stageLabel: String {
        if let decade = step.decade { return "Decade \(decade) of 5" }
        return index < steps.count / 2 ? "Opening prayers" : "Closing prayers"
    }

    private var progressHeader: some View {
        VStack(alignment: .leading, spacing: ViaSpacing.small) {
            HStack {
                Text(stageLabel).viaEyebrow()
                Spacer()
                Text("\(index + 1) of \(steps.count)")
                    .font(.caption.weight(.medium))
                    .monospacedDigit()
                    .foregroundStyle(.secondary)
            }
            ProgressView(value: Double(index + 1), total: Double(steps.count))
                .tint(theme.tint)
        }
        .padding(.horizontal, ViaSpacing.large)
        .padding(.vertical, ViaSpacing.medium)
        .background(ViaColors.surface)
    }

    /// Ten beads for a decade, three for the opening Hail Marys.
    @ViewBuilder
    private var beadRow: some View {
        let total = step.decade != nil ? 10 : 3
        let filled: Int = {
            if let bead = step.beadNumber { return bead }
            if step.kind == .gloryBe || step.kind == .fatima { return total }
            return 0
        }()

        HStack(spacing: ViaSpacing.small) {
            if step.decade != nil || step.kind == .hailMary {
                ForEach(1...total, id: \.self) { bead in
                    Circle()
                        .fill(bead <= filled ? theme.tint : theme.tint.opacity(0.15))
                        .frame(width: bead == filled ? 18 : 14, height: bead == filled ? 18 : 14)
                }
            } else {
                Image(systemName: step.kind == .signOfTheCross || step.kind == .creed ? "cross" : "circle.circle")
                    .font(.title2)
                    .foregroundStyle(theme.tint)
            }
        }
        .frame(maxWidth: .infinity)
        .frame(height: 28)
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(step.beadNumber.map { "Bead \($0) of \(total)" } ?? stageLabel)
    }

    @ViewBuilder
    private var stepCard: some View {
        VStack(alignment: .leading, spacing: ViaSpacing.medium) {
            if step.kind == .mystery, let decade = step.decade {
                let mystery = set.mysteries[decade - 1]
                Text("The \(ordinal(decade)) \(set.title.replacingOccurrences(of: " Mysteries", with: "")) Mystery")
                    .viaEyebrow()
                Text(mystery.title)
                    .font(.system(.largeTitle, design: .serif))
                    .fixedSize(horizontal: false, vertical: true)
                Label(mystery.scripture, systemImage: "book.closed")
                    .font(.subheadline.weight(.medium))
                    .foregroundStyle(theme.tint)
                Text("Fruit of the mystery: \(mystery.fruit)")
                    .viaBody()
                Text("Pause and picture the scene before beginning the decade.")
                    .viaSupporting()
            } else {
                Text(step.title)
                    .font(.system(.title, design: .serif))
                    .fixedSize(horizontal: false, vertical: true)
                if let id = step.prayerID, let prayer = PrayerLibrary.prayer(id: id) {
                    Text(prayer.text)
                        .font(.system(.body, design: .serif))
                        .lineSpacing(5)
                        .fixedSize(horizontal: false, vertical: true)
                }
            }
        }
        .padding(ViaSpacing.large)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(ViaColors.surface, in: RoundedRectangle(cornerRadius: ViaRadius.xLarge, style: .continuous))
        .overlay {
            RoundedRectangle(cornerRadius: ViaRadius.xLarge, style: .continuous)
                .strokeBorder(ViaColors.hairline, lineWidth: 1)
        }
        .id(index)
        .transition(.opacity)
    }

    private var controls: some View {
        HStack(spacing: ViaSpacing.medium) {
            Button {
                move(by: -1)
            } label: {
                Label("Back", systemImage: "chevron.left")
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, ViaSpacing.medium)
            }
            .buttonStyle(.bordered)
            .tint(theme.tint)
            .disabled(index == 0)

            if index < steps.count - 1 {
                Button {
                    move(by: 1)
                } label: {
                    Label("Next", systemImage: "chevron.right")
                        .labelStyle(TrailingIconLabelStyle())
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, ViaSpacing.medium)
                }
                .buttonStyle(.borderedProminent)
                .tint(theme.tint)
            } else {
                Button {
                    // A Rosary prayed to the end is noted for Impact, once a day.
                    appEnvironment?.perform {
                        try appEnvironment?.practiceEngine.recordFormationSession(.rosary, title: set.title)
                    }
                    dismiss()
                } label: {
                    Label("Amen", systemImage: "checkmark")
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, ViaSpacing.medium)
                }
                .buttonStyle(.borderedProminent)
                .tint(theme.tint)
            }
        }
        .font(.body.weight(.semibold))
        .padding(ViaSpacing.large)
        // Clear of the floating tab bar, so Back and Next are fully tappable.
        .padding(.bottom, ViaTabBar.reservedHeight)
        .background(ViaColors.surface)
    }

    private func move(by delta: Int) {
        let target = min(max(index + delta, 0), steps.count - 1)
        viaAnimated(reduceMotion: reduceMotion) { index = target }
    }

    private func ordinal(_ number: Int) -> String {
        ["First", "Second", "Third", "Fourth", "Fifth"][max(0, min(number - 1, 4))]
    }
}

/// Puts the icon after the title, for forward buttons.
struct TrailingIconLabelStyle: LabelStyle {
    func makeBody(configuration: Configuration) -> some View {
        HStack(spacing: ViaSpacing.small) {
            configuration.title
            configuration.icon
        }
    }
}

// MARK: - Guided prayers

/// A Scripture passage to pray with, written out in full.
struct ScriptureReading: Hashable, Sendable {
    let reference: String
    let text: String

    /// Today's passage from the daily invitations.
    static func today(_ date: Date = Date()) -> ScriptureReading? {
        guard let invitation = DailyInvitationLibrary.invitation(for: date),
              let text = invitation.passageText else { return nil }
        return ScriptureReading(reference: invitation.scriptureReference, text: text)
    }
}

/// The passage, set apart like a page of the lectionary.
struct ScriptureReadingCard: View {
    let reading: ScriptureReading
    var tint: Color = ViaColors.accent
    var onDark = false

    var body: some View {
        VStack(alignment: .leading, spacing: ViaSpacing.small) {
            Label(reading.reference, systemImage: "book.closed")
                .font(.subheadline.weight(.semibold))
                .foregroundStyle(onDark ? Color.white.opacity(0.85) : tint)
            Text(reading.text)
                .font(.system(.title3, design: .serif))
                .lineSpacing(5)
                .foregroundStyle(onDark ? Color.white : Color.primary)
                .fixedSize(horizontal: false, vertical: true)
                .textSelection(.enabled)
            Text("Douay-Rheims Bible")
                .font(.caption)
                .foregroundStyle(onDark ? Color.white.opacity(0.7) : .secondary)
        }
        .padding(ViaSpacing.standard)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(
            onDark ? AnyShapeStyle(Color.white.opacity(0.12)) : AnyShapeStyle(ViaColors.surface),
            in: RoundedRectangle(cornerRadius: ViaRadius.medium)
        )
        .accessibilityElement(children: .combine)
    }
}

struct GuidedPrayerView: View {
    let guide: GuidedPrayer
    let theme: FormationTheme
    /// The passage for Lectio Divina; today's when none is given.
    var reading: ScriptureReading? = nil

    @State private var isPraying = false

    private var passage: ScriptureReading? {
        guard guide == .lectio else { return nil }
        return reading ?? .today()
    }

    var body: some View {
        FormationPage(title: guide.title) {
            FormationDetailHeader(
                theme: theme,
                eyebrow: theme.title,
                title: guide.title,
                subtitle: guide.subtitle,
                symbol: guide.symbolName
            )

            StudyParagraphs(paragraphs: [guide.introduction], citation: guide.citation)

            if let passage {
                ScriptureReadingCard(reading: passage, tint: theme.tint)
            }

            Button {
                isPraying = true
            } label: {
                Label("Pray step by step", systemImage: "play.fill")
                    .font(.body.weight(.semibold))
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, ViaSpacing.standard)
                    .background(theme.tint, in: RoundedRectangle(cornerRadius: ViaRadius.small))
                    .foregroundStyle(.white)
            }
            .buttonStyle(.plain)

            StudyBlock(eyebrow: "\(guide.steps.count) movements", title: "The steps", tint: theme.tint) {
                NumberedSteps(steps: guide.steps, tint: theme.tint)
            }

            Text("Nothing you think or pray here is recorded.")
                .viaDisclosure()
        }
        .fullScreenCover(isPresented: $isPraying) {
            GuidedPrayerSession(guide: guide, theme: theme, reading: passage)
        }
    }
}

/// A calm, full-screen pager through a guided prayer.
private struct GuidedPrayerSession: View {
    let guide: GuidedPrayer
    let theme: FormationTheme
    let reading: ScriptureReading?

    @State private var page = 0
    @Environment(\.dismiss) private var dismiss
    @Environment(AppEnvironment.self) private var appEnvironment: AppEnvironment?

    var body: some View {
        ZStack {
            LinearGradient(colors: theme.heroColors, startPoint: .top, endPoint: .bottom)
                .ignoresSafeArea()

            VStack(spacing: ViaSpacing.large) {
                HStack {
                    Text(guide.title)
                        .font(.caption.weight(.semibold))
                        .textCase(nil)
                        .opacity(0.8)
                    Spacer()
                    Button("Close", systemImage: "xmark") { dismiss() }
                        .labelStyle(.iconOnly)
                        .font(.title3)
                }
                .foregroundStyle(.white)

                TabView(selection: $page) {
                    ForEach(Array(guide.steps.enumerated()), id: \.element.id) { offset, step in
                        // Each page scrolls, so a long prayer is never cut off.
                        ScrollView {
                            VStack(alignment: .leading, spacing: ViaSpacing.large) {
                                Text("\(offset + 1) of \(guide.steps.count)")
                                    .font(.subheadline.weight(.semibold))
                                    .monospacedDigit()
                                    .opacity(0.75)
                                Text(step.title)
                                    .font(.system(.largeTitle, design: .serif))
                                    .fixedSize(horizontal: false, vertical: true)
                                ForEach(Array(step.paragraphs.enumerated()), id: \.offset) { _, paragraph in
                                    Text(paragraph)
                                        .font(.system(.title3, design: .serif))
                                        .lineSpacing(5)
                                        .opacity(0.92)
                                        .fixedSize(horizontal: false, vertical: true)
                                }
                                if guide.passageStepIndices.contains(offset), let reading {
                                    ScriptureReadingCard(reading: reading, onDark: true)
                                }
                            }
                            .padding(.vertical, ViaSpacing.large)
                            .frame(maxWidth: .infinity, alignment: .leading)
                        }
                        .scrollIndicators(.hidden)
                        .foregroundStyle(.white)
                        .tag(offset)
                    }
                }
                .tabViewStyle(.page(indexDisplayMode: .always))

                Button {
                    if page < guide.steps.count - 1 {
                        withAnimation { page += 1 }
                    } else {
                        appEnvironment?.perform {
                            try appEnvironment?.practiceEngine.recordFormationSession(.guidedPrayer, title: guide.title)
                        }
                        dismiss()
                    }
                } label: {
                    Text(page < guide.steps.count - 1 ? "Continue" : "Amen")
                        .font(.body.weight(.semibold))
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, ViaSpacing.standard)
                        .background(.white, in: RoundedRectangle(cornerRadius: ViaRadius.small))
                        .foregroundStyle(theme.heroColors[0])
                }
                .buttonStyle(.plain)
            }
            .padding(ViaSpacing.large)
            .frame(maxWidth: ViaLayout.readingWidth)
        }
    }
}
