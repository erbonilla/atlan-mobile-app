//
//  PlanView.swift
//  Atlan
//
//  The week, as an arc. Voice ratio: Sage 90 / Hero 10.
//
//  THE RULE THIS SCREEN EXISTS TO HOLD: a calendar grid invites the athlete to
//  audit themselves — seven boxes, some of them empty, each empty one an
//  accusation. This is a list of days with an arc above it. The Wednesday that
//  didn't happen is rendered in the same weight as every other day, marked
//  "Skipped" in Foam rather than red, and the curve simply passes through it.
//
//  There is no adherence percentage on this screen, no "1 day behind plan", and
//  no catch-up session injected after a skip. The block counter — week 18 of 24
//  — is the only progress figure, because it is a fact about the plan rather
//  than a score about the person.
//
//  One Coral element: today's row, and only when today is still unstarted.
//

import SwiftUI
import AtlanDesign
import AtlanCore

struct PlanView: View {
    let language: AtlanLanguage
    let week: TrainingWeek
    let choice: ClubChoice?
    var onStartSession: (Session) -> Void
    var onClassDone: (Session) -> Void = { _ in }
    var onChooseClasses: (ClubChoice) -> Void = { _ in }

    @State private var choosingClasses = false

    var body: some View {
        NavigationStack {
            content
                .navigationDestination(for: Session.self) { session in
                    // Looked up again, so the screen is current after a run ends.
                    SessionDetailView(
                        session: week.sessions.first { $0.id == session.id } ?? session,
                        language: language, onStart: onStartSession, onClassDone: onClassDone
                    )
                }
        }
        .tint(Color.atlAccentText)
    }

    private var content: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: AtlanSpace.lg) {
                header
                classes
                if week.hasBlock { arc }
                days
            }
            .padding(.horizontal, AtlanSpace.md)
            .padding(.bottom, AtlanSpace.xxl)
        }
        .background(Color.atlBackground.ignoresSafeArea())
        .sheet(isPresented: $choosingClasses) {
            ClassPickerView(language: language, current: choice, onSave: onChooseClasses)
        }
    }

    private var header: some View {
        VStack(alignment: .leading, spacing: AtlanSpace.xs) {
            Text(Copy.plan(language)).atlEyebrow()
            Text(week.hasBlock ? Copy.weekAsArc(language) : Copy.yourWeek(language))
                .atlHeading(AtlanFont.h2)
            if week.hasBlock {
                Text(Copy.blockOf(language, week.blockIndex, week.blockTotal))
                    .atlSecondary()
            }
        }
        .padding(.top, AtlanSpace.sm)
        .frame(maxWidth: .infinity, alignment: .leading)
    }

    /// The athlete's plan at the club, or the way to choose one.
    private var classes: some View {
        VStack(alignment: .leading, spacing: AtlanSpace.sm) {
            Text(Copy.clubClasses(language)).atlEyebrow()
            if let choice {
                Text("\(choice.plan.name) · \(choice.plan.frequency(language))")
                    .font(AtlanFont.body)
                    .foregroundStyle(Color.atlTextPrimary)
            } else {
                Text(Copy.exampleWeek(language))
                    .atlSecondary()
                    .fixedSize(horizontal: false, vertical: true)
            }
            AtlanButton(
                choice == nil ? Copy.chooseClasses(language) : Copy.changeClasses(language),
                style: choice == nil ? .secondary : .outline
            ) { choosingClasses = true }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(AtlanSpace.md)
        .atlGlass()
    }

    private var arc: some View {
        VStack(alignment: .leading, spacing: AtlanSpace.sm) {
            WeeklyArcChart(week: week, language: language)
                .frame(height: 100)
            Text(volumeSummary)
                .font(AtlanFont.caption)
                .foregroundStyle(Color.atlTextMuted)
        }
        .padding(AtlanSpace.md)
        .atlGlass()
    }

    private var days: some View {
        VStack(spacing: AtlanSpace.xs) {
            ForEach(week.sessions) { session in
                if session.discipline == .rest {
                    // Rest is a day, not a link. There is nothing to open and
                    // nothing to do, and giving it a chevron would imply
                    // otherwise.
                    DayRow(session: session, language: language, isToday: isToday(session))
                } else {
                    NavigationLink(value: session) {
                        DayRow(session: session, language: language, isToday: isToday(session))
                    }
                    .buttonStyle(.plain)
                }
            }
        }
    }

    private func isToday(_ session: Session) -> Bool {
        Calendar.current.isDateInToday(session.date)
    }

    /// Planned volume for the week, stated as a total rather than as a target
    /// the athlete is behind on.
    private var volumeSummary: String {
        let swims = week.sessions.compactMap { session -> Double? in
            guard session.discipline == .pool || session.discipline == .openWater,
                  let distance = session.distance else { return nil }
            return distance.converted(to: .meters).value
        }
        let sessions = week.sessions.filter { $0.discipline != .rest }.count
        guard !swims.isEmpty else { return Copy.sessionsPlanned(language, sessions) }
        let total = Measurement(value: swims.reduce(0, +), unit: UnitLength.meters)
        return Copy.sessionsInWater(language, sessions, total.atlanFormatted)
    }
}

private enum Copy {
    static let plan = Bilingual("Plan", "Plan")
    static let yourWeek = Bilingual("Your classes this week", "Tus clases de esta semana")
    static let clubClasses = Bilingual("Club classes", "Clases del club")
    static let exampleWeek = Bilingual(
        "This week is an example. Choose your plan and class times to see your own.",
        "Esta semana es un ejemplo. Elige tu plan y tus horarios para ver la tuya."
    )
    static let chooseClasses = Bilingual("Choose my classes", "Elegir mis clases")
    static let changeClasses = Bilingual("Change my classes", "Cambiar mis clases")
    static let weekAsArc = Bilingual("The week, as an arc", "La semana, como un arco")

    static func blockOf(_ language: AtlanLanguage, _ index: Int, _ total: Int) -> String {
        switch language {
        case .english: "Block \(index) of \(total)"
        case .spanish: "Bloque \(index) de \(total)"
        }
    }
    static func sessionsPlanned(_ language: AtlanLanguage, _ count: Int) -> String {
        switch language {
        case .english: "\(count) sessions planned"
        case .spanish: "\(count) sesiones planificadas"
        }
    }
    static func sessionsInWater(_ language: AtlanLanguage, _ count: Int, _ volume: String) -> String {
        switch language {
        case .english: "\(count) sessions · \(volume) in the water"
        case .spanish: "\(count) sesiones · \(volume) en el agua"
        }
    }
}

// MARK: - Day row

struct DayRow: View {
    let session: Session
    let language: AtlanLanguage
    let isToday: Bool
    /// Grows with the text, so "Wed" is never cut to "W…".
    @ScaledMetric(relativeTo: .caption) private var dayWidth = 34.0

    var body: some View {
        HStack(spacing: AtlanSpace.sm) {
            // The weekday is the anchor, so the eye scans one column rather
            // than parsing seven dates.
            VStack(spacing: 2) {
                Text(session.date.formatted(.dateTime.weekday(.abbreviated).locale(language.locale)))
                    .font(AtlanFont.caption)
                    .textCase(.uppercase)
                    .foregroundStyle(isToday ? Color.atlAccent : Color.atlTextMuted)
                Text(session.date.formatted(.dateTime.day().locale(language.locale)))
                    .font(AtlanFont.metric(17))
                    .foregroundStyle(Color.atlTextPrimary)
            }
            .frame(width: dayWidth)

            session.discipline.icon.image(size: 20)
                .foregroundStyle(iconTint)

            VStack(alignment: .leading, spacing: 2) {
                Text(session.displayTitle(language))
                    .font(AtlanFont.body)
                    .foregroundStyle(Color.atlTextPrimary)
                    // The class time is at the end, so it must not be cut off.
                    .atlSingleLine(minimumScale: 0.75)
                HStack(spacing: 6) {
                    Text(session.discipline.displayName(language))
                    if let distance = session.distance {
                        Text("·")
                        Text(distance.atlanFormatted)
                    }
                    if let label = session.state.planLabel(language) {
                        Text("·")
                        Text(label)
                    }
                }
                .font(AtlanFont.caption)
                .foregroundStyle(Color.atlTextMuted)
                .lineLimit(1)
                .minimumScaleFactor(0.8)
            }

            Spacer(minLength: 0)

            if session.discipline != .rest {
                AtlanIcon.caretRight.image(size: 12)
                    .foregroundStyle(Color.atlTextMuted)
            }
        }
        .padding(AtlanSpace.sm)
        .frame(minHeight: AtlanLayout.touchTargetMin)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background {
            RoundedRectangle(cornerRadius: AtlanRadius.lg, style: .continuous)
                .fill(Color.atlSurface.opacity(session.discipline == .rest ? 0.25 : 0.5))
        }
        .overlay {
            RoundedRectangle(cornerRadius: AtlanRadius.lg, style: .continuous)
                .strokeBorder(isToday ? Color.atlAccent : Color.atlHairline, lineWidth: 1)
        }
        .contentShape(Rectangle())
        .accessibilityElement(children: .combine)
    }

    /// Completed days go Teal. A skipped day is muted, never red — the state is
    /// legible without being scored.
    private var iconTint: Color {
        switch session.state {
        case .completed, .swapped: Color.atlAccentSecondary
        case .skipped:             Color.atlTextMuted
        case .planned, .inProgress: isToday ? Color.atlAccent : Color.atlTextSecondary
        }
    }
}

// MARK: - Display names
//
// Presentation, so it lives here rather than in AtlanCore. Bilingual variants
// (Discipline.displayName, Session.State.planLabel) live in DomainCopy.swift,
// shared across every screen that renders a session.

extension Discipline {
    var icon: AtlanIcon {
        switch self {
        case .pool:      .swim
        case .openWater: .openWater
        case .run:       .run
        case .bike:      .cycle
        case .strength:  .resilience
        case .rest:      .athleteCentric
        }
    }
}
