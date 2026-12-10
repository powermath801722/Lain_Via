//
//  CoursesView.swift
//  Lain_Via_Catholic_App_Design_2026
//
//  Learn › Courses and retreats: Sunday preparation, free for everyone, and
//  the study content of the paid plans. Each course shows the plan that
//  includes it; a session opens its passage and
//  Catechism paragraphs in the sources themselves, with questions for prayer
//  and one practice. Progress stays on the device.
//

import SwiftUI

/// Sessions the reader has finished, as "courseID/sessionTitle".
private enum CourseProgress {
    static let key = "courses.completedSessions"

    static func decode(_ raw: String) -> Set<String> {
        Set(raw.split(separator: "\n").map(String.init))
    }

    static func encode(_ set: Set<String>) -> String {
        set.sorted().joined(separator: "\n")
    }

    static func id(_ course: FormationCourse, _ session: CourseSession) -> String {
        "\(course.id)/\(session.title)"
    }
}

struct CoursesView: View {
    let environment: AppEnvironment

    @AppStorage(CourseProgress.key) private var completedRaw = ""

    private var tier: MembershipTier { environment.membershipStore.currentTier }

    var body: some View {
        FormationPage(title: "Courses") {
            HStack(alignment: .firstTextBaseline) {
                Text("Study and retreats")
                    .font(.system(.title2, design: .serif))
                    .fixedSize(horizontal: false, vertical: true)
                Spacer(minLength: ViaSpacing.small)
                ViaInfoButton("About courses", title: "How a session works") {
                    ViaInfoSection("Each session", symbol: "book.pages") {
                        ViaInfoList(
                            "A passage of Scripture",
                            "The Catechism on it",
                            "For the Church’s documents, the document itself",
                            "Questions to pray with",
                            "One practice to try",
                            "For classes, groups, and pathways, notes for the leader"
                        )
                    }
                    ViaInfoWhy(.teachingIsReviewed, "Every session sends you to the Church’s own texts, so the sources, not Via, have the last word.")
                }
                .labelStyle(.iconOnly)
                .foregroundStyle(ViaColors.accent)
            }

            sundayCard

            ForEach(FormationCourse.Kind.allCases, id: \.self) { kind in
                let courses = CourseLibrary.courses(of: kind)
                if !courses.isEmpty {
                    StudyBlock(eyebrow: .verbatim(courses.count == 1 ? String(localized: "1 to choose from") : String(localized: "\(courses.count) to choose from")), title: .verbatim(kind.title), tint: FormationTheme.prayer.tint) {
                        VStack(spacing: ViaSpacing.small) {
                            ForEach(courses) { course in
                                courseLink(course)
                            }
                        }
                    }
                }
            }

            Text("Your progress stays on this device.").viaDisclosure()
        }
        .environment(\.formationTopic, .prayer)
    }

    // MARK: Sunday

    /// Free for everyone: praying the Sunday readings is prayer, and prayer
    /// is never behind a subscription (`MembershipPolicy.neverGated`).
    @ViewBuilder
    private var sundayCard: some View {
        let sunday = SundayPreparation.nextSunday(after: Date())
        VStack(alignment: .leading, spacing: ViaSpacing.medium) {
            HStack(alignment: .firstTextBaseline) {
                Label("Prepare for Sunday", systemImage: "book.pages")
                    .font(.headline)
                Spacer()
                Text(sunday.formatted(.dateTime.weekday(.abbreviated).month(.abbreviated).day()))
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
            }
            ForEach(Array(SundayPreparation.steps.enumerated()), id: \.offset) { offset, step in
                Label(step, systemImage: "\(offset + 1).circle")
                    .font(.subheadline)
                    .fixedSize(horizontal: false, vertical: true)
            }
            if let url = SundayPreparation.readingsURL(for: sunday) {
                Link(destination: url) {
                    Label("Open Sunday’s readings", systemImage: "arrow.up.right")
                        .font(.body.weight(.semibold))
                }
            }
        }
        .padding(ViaSpacing.standard)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(FormationTheme.scripture.tint.opacity(0.08), in: RoundedRectangle(cornerRadius: ViaRadius.large))
    }

    // MARK: Courses

    @ViewBuilder
    private func courseLink(_ course: FormationCourse) -> some View {
        let done = CourseProgress.decode(completedRaw)
        let finished = course.sessions.count { done.contains(CourseProgress.id(course, $0)) }
        let isIncluded = tier.includes(course)

        NavigationLink {
            // Everyone can look inside a course; only a plan opens its sessions.
            CourseDetailView(course: course, isIncluded: isIncluded)
        } label: {
            HStack(alignment: .top, spacing: ViaSpacing.medium) {
                Image(systemName: course.symbolName)
                    .font(.title3)
                    .foregroundStyle(FormationTheme.prayer.tint)
                    .frame(width: 32)
                    .accessibilityHidden(true)
                VStack(alignment: .leading, spacing: 4) {
                    Text(course.title)
                        .font(.body.weight(.semibold))
                        .foregroundStyle(.primary)
                        .multilineTextAlignment(.leading)
                    Text(course.summary)
                        .font(.footnote)
                        .foregroundStyle(.secondary)
                        .multilineTextAlignment(.leading)
                        .fixedSize(horizontal: false, vertical: true)
                    if isIncluded {
                        Text(course.kind.progress(finished: finished, total: course.sessions.count, note: course.note))
                            .font(.caption.weight(.semibold))
                            .foregroundStyle(FormationTheme.prayer.tint)
                    } else {
                        Label("With \(course.requiredTier.title)", systemImage: "lock")
                            .font(.caption.weight(.semibold))
                            .foregroundStyle(.secondary)
                    }
                }
                Spacer(minLength: 0)
                Image(systemName: "chevron.right")
                    .font(.footnote.weight(.semibold))
                    .foregroundStyle(.tertiary)
                    .accessibilityHidden(true)
            }
            .padding(ViaSpacing.medium)
            .background(ViaColors.surface, in: RoundedRectangle(cornerRadius: ViaRadius.medium))
            .overlay { RoundedRectangle(cornerRadius: ViaRadius.medium).strokeBorder(ViaColors.hairline, lineWidth: 1) }
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .accessibilityHint("Opens the course")
    }
}

// MARK: - A course

struct CourseDetailView: View {
    let course: FormationCourse
    var isIncluded = true

    @AppStorage(CourseProgress.key) private var completedRaw = ""
    @Environment(AppEnvironment.self) private var appEnvironment: AppEnvironment?

    var body: some View {
        let done = CourseProgress.decode(completedRaw)
        FormationPage(title: course.title) {
            FormationDetailHeader(
                theme: .prayer,
                eyebrow: course.kind.title,
                title: course.title,
                subtitle: course.summary,
                symbol: course.symbolName
            )
            Label(course.note, systemImage: "calendar")
                .font(.subheadline)
                .foregroundStyle(.secondary)

            if isIncluded {
                ProgressView(
                    value: Double(course.sessions.count { done.contains(CourseProgress.id(course, $0)) }),
                    total: Double(course.sessions.count)
                )
                .tint(FormationTheme.prayer.tint)
            } else if let appEnvironment {
                // A preview: every session is listed, and the plan opens them.
                NavigationLink {
                    MembershipView(environment: appEnvironment)
                } label: {
                    Label("Included with \(course.requiredTier.title) — see the plans", systemImage: "lock")
                        .font(.subheadline.weight(.semibold))
                        .frame(maxWidth: .infinity, alignment: .leading)
                        .padding(ViaSpacing.medium)
                        .background(FormationTheme.prayer.tint.opacity(0.08), in: RoundedRectangle(cornerRadius: ViaRadius.medium))
                }
                .buttonStyle(.plain)
            }

            VStack(spacing: ViaSpacing.small) {
                ForEach(Array(course.sessions.enumerated()), id: \.element.id) { offset, session in
                    let isDone = done.contains(CourseProgress.id(course, session))
                    NavigationLink {
                        CourseSessionView(course: course, session: session, number: offset + 1)
                    } label: {
                        HStack(spacing: ViaSpacing.medium) {
                            Image(systemName: !isIncluded ? "lock" : (isDone ? "checkmark.circle.fill" : "\(offset + 1).circle"))
                                .font(.title3)
                                .foregroundStyle(isDone ? ViaColors.success : FormationTheme.prayer.tint)
                                .accessibilityHidden(true)
                            VStack(alignment: .leading, spacing: 2) {
                                Text("\(course.kind.sessionName) \(offset + 1): \(session.title)")
                                    .font(.body.weight(.medium))
                                    .foregroundStyle(.primary)
                                    .multilineTextAlignment(.leading)
                                Text("\(session.scripture) · \(session.catechism)")
                                    .font(.caption)
                                    .foregroundStyle(.secondary)
                            }
                            Spacer(minLength: 0)
                            Image(systemName: "chevron.right")
                                .font(.footnote.weight(.semibold))
                                .foregroundStyle(.tertiary)
                                .accessibilityHidden(true)
                        }
                        .padding(ViaSpacing.medium)
                        .background(ViaColors.surface, in: RoundedRectangle(cornerRadius: ViaRadius.medium))
                        .contentShape(Rectangle())
                    }
                    .buttonStyle(.plain)
                    .disabled(!isIncluded)
                    .accessibilityValue(isIncluded ? (isDone ? "Finished" : "Not finished") : "Included with a plan")
                }
            }
        }
        .environment(\.formationTopic, .prayer)
    }
}

// MARK: - A session

struct CourseSessionView: View {
    let course: FormationCourse
    let session: CourseSession
    let number: Int

    @AppStorage(CourseProgress.key) private var completedRaw = ""
    @Environment(AppEnvironment.self) private var appEnvironment: AppEnvironment?

    private var isDone: Bool {
        CourseProgress.decode(completedRaw).contains(CourseProgress.id(course, session))
    }

    var body: some View {
        FormationPage(title: session.title) {
            VStack(alignment: .leading, spacing: ViaSpacing.xSmall) {
                Text("\(course.kind.sessionName) \(number) of \(course.sessions.count)").viaEyebrow()
                Text(session.title).viaDisplay()
            }

            // A session on a Church document reads the document first.
            let offset = session.source == nil ? 0 : 1
            if let source = session.source {
                StudyBlock(eyebrow: "1 · Read the source", title: .verbatim(source.title), tint: ViaColors.brass) {
                    Text(source.detail).viaSupporting()
                    if let url = source.url {
                        Link(destination: url) {
                            Label("Open it", systemImage: "arrow.up.right.square")
                                .font(.body.weight(.semibold))
                        }
                    }
                }
            }

            StudyBlock(eyebrow: .verbatim(String(localized: "\(1 + offset) · Read")), title: "Scripture", tint: FormationTheme.scripture.tint) {
                Text("Read the passage slowly, twice.").viaSupporting()
                CitationLabel(text: session.scripture)
            }

            StudyBlock(eyebrow: .verbatim(String(localized: "\(2 + offset) · Learn")), title: "The Catechism", tint: FormationTheme.prayer.tint) {
                Text("Read what the Church teaches on it, in the Catechism itself.").viaSupporting()
                CitationLabel(text: session.catechism)
            }

            StudyBlock(eyebrow: .verbatim(String(localized: "\(3 + offset) · Pray")), title: "Questions for prayer", tint: FormationTheme.prayer.tint) {
                StudyBulletList(items: session.questions, tint: FormationTheme.prayer.tint, symbol: "questionmark.circle", symbolScale: .caption)
            }

            StudyBlock(eyebrow: .verbatim(String(localized: "\(4 + offset) · Live")), title: "This week’s practice", tint: FormationTheme.virtue.tint) {
                SuggestedPracticeList(practices: [session.practice], tint: FormationTheme.virtue.tint)
            }

            // Classroom units, parish groups, and pathways: how to lead it.
            if !session.leaderNotes.isEmpty {
                StudyBlock(eyebrow: "For the leader", title: "Leader’s notes", tint: ViaColors.brass) {
                    StudyBulletList(items: session.leaderNotes, tint: ViaColors.brass, symbol: "checklist", symbolScale: .caption)
                }
            }

            Button {
                toggleDone()
            } label: {
                Label(isDone ? String(localized: "Finished — tap to undo") : course.kind.markFinishedTitle,
                      systemImage: isDone ? "checkmark.circle.fill" : "checkmark.circle")
                    .font(.body.weight(.semibold))
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, ViaSpacing.medium)
            }
            .buttonStyle(.borderedProminent)
            .tint(isDone ? ViaColors.success : FormationTheme.prayer.tint)
            .viaHaptic(.success, trigger: isDone) { _, new in new }
        }
        .environment(\.formationTopic, .prayer)
    }

    private func toggleDone() {
        var done = CourseProgress.decode(completedRaw)
        let id = CourseProgress.id(course, session)
        if done.contains(id) {
            done.remove(id)
        } else {
            done.insert(id)
            // A finished session counts as study in Impact, once a day.
            appEnvironment?.perform {
                try appEnvironment?.practiceEngine.recordFormationSession(.studyCards, title: course.title)
            }
        }
        completedRaw = CourseProgress.encode(done)
    }
}
