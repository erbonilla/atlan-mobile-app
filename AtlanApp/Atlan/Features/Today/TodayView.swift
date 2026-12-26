//
//  TodayView.swift
//  Atlan
//
//  The morning glance. Voice ratio: Sage 80 / Hero 20.
//
//  ELEMENT BUDGET — 6, from Fig. 04 of the deep-dive study:
//    1. today's session card   2. Start session   3. weekly arc
//    4. Load chip   5. Consistency chip   6. Recovery chip
//
//  FOUR "Why" affordances: session, Load, Consistency, Recovery.
//  (The arc opens the same modal as the Load chip — it is not a fifth.)
//
//  Adding a seventh element requires removing one. That is the review gate,
//  not a guideline. Explicitly absent, each with a documented destination:
//  streak counter · peer comparison · percentile rank · notification badge ·
//  goal-progress bar · CTL/ATL/TSB strip · HR-zone pie · power curve ·
//  sleep bars · six-tab nav · inline coach panel.
//
//  The three-root bottom bar is chrome owned by RootView, not an element of
//  this screen — it is the same three destinations the page gesture always had,
//  now labelled. Six tabs stays on the absent list. See ATLAN_iOS_DESIGN_SPEC §2.
//

import SwiftUI
import AtlanDesign
import AtlanCore

struct TodayView: View {
    let language: AtlanLanguage
    let week: TrainingWeek
    var onStartSession: (Session) -> Void
    var onClassDone: (Session) -> Void = { _ in }

    @State private var whyKey: String?

    private var model: TodayModel { TodayModel(week: week) }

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

                if let session = model.todaySession {
                    SessionCard(
                        session: session,
                        language: language,
                        onStart: { onStartSession(session) },
                        onClassDone: onClassDone,
                        onWhy: { whyKey = session.rationaleKey }
                    )
                }

                if model.week.hasBlock {
                    weeklyArc
                    metricChips
                } else {
                    // The arc and chips are still sample figures. They are not
                    // shown beside the athlete's real classes.
                    nextClass
                }
            }
            .padding(.horizontal, AtlanSpace.md)
            .padding(.bottom, AtlanSpace.xxl)
        }
        .background(Color.atlBackground.ignoresSafeArea())
        .sheet(item: $whyKey) { key in
            WhySheetView(rationaleKey: key, language: language)
        }
    }

    /// Quiet header: wordmark, date, and a greeting. No navigation, no badges,
    /// no bell.
    ///
    /// The greeting is the whole of the "home" the landing root needs. Before
    /// it, the first thing on the first screen was a Coral CTA, which reads as
    /// a demand rather than a welcome. It names the time of day and nothing
    /// else — no name to get wrong, no streak, no "you've got this".
    private var header: some View {
        VStack(alignment: .leading, spacing: AtlanSpace.xs) {
            HStack {
                // Wordmark, not the mark. A header row shared with a date has
                // nowhere near the 60pt the stacked lockup needs — see
                // AtlanLogo.minimumHeight.
                AtlanLogo(.wordmark)

                Spacer()

                Text(model.formattedDate(for: language))
                    .atlSecondary()
            }

            Text(model.greeting(for: language))
                .atlHeading(AtlanFont.h3)
        }
        .padding(.top, AtlanSpace.sm)
    }

    @ViewBuilder
    private var nextClass: some View {
        if let next = model.week.nextSession(after: .now) {
            SessionCard(
                session: next,
                prefix: next.date.formatted(.dateTime.weekday(.wide).locale(language.locale)),
                language: language,
                onStart: { onStartSession(next) },
                onClassDone: onClassDone,
                onWhy: { whyKey = next.rationaleKey }
            )
        } else if model.todaySession == nil {
            Text(Copy.noMoreClasses(language)).atlSecondary()
        }
    }

    /// The one surviving chart. Load state is reported as meaning, not inputs.
    private var weeklyArc: some View {
        VStack(alignment: .leading, spacing: AtlanSpace.sm) {
            HStack {
                Text(Copy.weeklyArc(language)).atlEyebrow()
                Spacer()
                WhyAffordance(language: language) { whyKey = MetricSummary.Kind.load.rationaleKey }
            }

            WeeklyArcChart(week: model.week)
                .frame(height: 120)

            Text(model.arcSummary(for: language)).atlSecondary()
        }
        .padding(AtlanSpace.md)
        .atlGlass()
    }

    private var metricChips: some View {
        HStack(alignment: .top, spacing: AtlanSpace.xs) {
            ForEach(model.metrics(for: language)) { metric in
                MetricChip(metric: metric, language: language) { whyKey = metric.rationaleKey }
            }
        }
    }
}

private enum Copy {
    static let weeklyArc = Bilingual("Weekly arc", "Arco semanal")
    static let noMoreClasses = Bilingual(
        "No more classes this week. Your next week starts on its own.",
        "No hay más clases esta semana. La próxima empieza sola."
    )
    static let todayPrefix = Bilingual("Today", "Hoy")
    static let startSession = Bilingual("Start session", "Empezar sesión")
    static let openSessionHint = Bilingual("Opens the full session", "Abre la sesión completa")
    static let why = Bilingual("Why", "Por qué")
    static let whyHint = Bilingual("Explains the reasoning, with a source", "Explica el razonamiento, con una fuente")
}

// MARK: - Why affordance
//
// Tide-outlined, never Coral. Coral is reserved for productive gestures; the
// "Why" is a Sage affordance — quiet enough to ignore, visible enough to find.

struct WhyAffordance: View {
    var language: AtlanLanguage = .english
    var action: () -> Void

    var body: some View {
        Button(action: action) {
            AtlanIcon.why.image(size: 12, weight: .bold)
                .foregroundStyle(Color.atlAccentSecondary)
                .frame(width: 22, height: 22)
                .overlay(Circle().strokeBorder(Color.atlAccentSecondary, lineWidth: 1))
        }
        .buttonStyle(.plain)
        .atlTouchTarget()
        .accessibilityLabel(WhyCopy.why(language))
        .accessibilityHint(WhyCopy.whyHint(language))
    }
}

private enum WhyCopy {
    static let why = Bilingual("Why", "Por qué")
    static let whyHint = Bilingual("Explains the reasoning, with a source", "Explica el razonamiento, con una fuente")
}

// MARK: - Session card

struct SessionCard: View {
    let session: Session
    /// Names the day when it is not today.
    var prefix: String?
    let language: AtlanLanguage
    var onStart: () -> Void
    var onClassDone: (Session) -> Void = { _ in }
    var onWhy: () -> Void

    var body: some View {
        VStack(alignment: .leading, spacing: AtlanSpace.sm) {
            HStack {
                Text("\(prefix ?? Copy.todayPrefix(language)) · \(session.discipline.displayName(language))").atlEyebrow()
                Spacer()
                if session.rationaleKey != nil { WhyAffordance(language: language, action: onWhy) }
            }

            // Tapping the body opens the detail; the Coral button starts the
            // session outright. Two intents, two targets — the athlete who
            // already knows the workout never has to read it again.
            if session.discipline == .rest {
                // Rest is a day, not a link, exactly as in Plan.
                Text(session.title).atlSecondary()
            } else {
                NavigationLink(value: session) {
                    VStack(alignment: .leading, spacing: AtlanSpace.xs) {
                        if let distance = session.distance {
                            Text(distance.atlanFormatted).atlMetric(44)
                        }
                        HStack(spacing: 6) {
                            Text(session.displayTitle(language)).atlSecondary()
                            AtlanIcon.caretRight.image(size: 12)
                                .foregroundStyle(Color.atlTextMuted)
                        }
                    }
                    // A class has no distance, so its one line of text would
                    // otherwise be the whole target.
                    .frame(maxWidth: .infinity, minHeight: AtlanLayout.touchTargetMin, alignment: .leading)
                    .contentShape(Rectangle())
                }
                .buttonStyle(.plain)
                .accessibilityHint(Copy.openSessionHint(language))
            }

            // The only Coral element on this screen.
            if session.clubClass != nil, session.isStartable {
                ClassDoneButton(session: session, language: language, onDone: onClassDone)
                    .padding(.top, AtlanSpace.xs)
            } else if session.isStartable {
                AtlanButton(Copy.startSession(language), style: .primary, icon: .caretRight, action: onStart)
                    .padding(.top, AtlanSpace.xs)
            } else if let label = session.state.planLabel(language) {
                Text(label).atlSecondary()
            }
        }
        .padding(AtlanSpace.md)
        .atlGlass()
    }
}

// MARK: - Metric chip

struct MetricChip: View {
    let metric: MetricSummary
    let language: AtlanLanguage
    var onWhy: () -> Void

    var body: some View {
        VStack(alignment: .leading, spacing: AtlanSpace.xs) {
            // An eyebrow without the capitals and tracking: "CONSISTENCY" does
            // not fit a third of the screen, even scaled down. Sentence case is
            // also the website's rule for labels.
            Text(metric.id.label(language))
                .font(AtlanFont.eyebrow)
                .foregroundStyle(Color.atlAccentText)
                .lineLimit(1)
                .minimumScaleFactor(0.7)
                .padding(.trailing, 20)
            Text(metric.state)
                .font(AtlanFont.small)
                .fontWeight(.bold)
                .foregroundStyle(Color.atlTextPrimary)
                .lineLimit(1)
                .minimumScaleFactor(0.8)
            Text(metric.detail)
                .font(AtlanFont.caption)
                .foregroundStyle(Color.atlTextMuted)
                .lineLimit(2)
                .fixedSize(horizontal: false, vertical: true)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(AtlanSpace.sm)
        .atlGlass(.subtle, radius: AtlanRadius.lg)
        // Overlaid, not in the layout: the 48pt touch target still applies to
        // the tap region, but it no longer competes with the label for width.
        .overlay(alignment: .topTrailing) {
            WhyAffordance(language: language, action: onWhy)
                .offset(x: 6, y: -6)
        }
    }
}

// MARK: - Weekly arc
//
// Color Blind Protocol: the threshold is dashed AND labelled, so the chart never
// relies on hue alone. The Wednesday that didn't happen is absorbed into the
// curve — it is not rendered as a wound.

struct WeeklyArcChart: View {
    let week: TrainingWeek
    var language: AtlanLanguage = .english

    var body: some View {
        GeometryReader { geo in
            let points = normalizedPoints(in: geo.size)
            ZStack {
                // Threshold — Coral, dashed.
                Path { p in
                    let y = geo.size.height * 0.35
                    p.move(to: CGPoint(x: 0, y: y))
                    p.addLine(to: CGPoint(x: geo.size.width, y: y))
                }
                .stroke(Color.atlAccent,
                        style: StrokeStyle(lineWidth: 2, dash: [8, 4]))

                // Load — Teal, solid.
                Path { p in
                    guard let first = points.first else { return }
                    p.move(to: first)
                    for point in points.dropFirst() { p.addLine(to: point) }
                }
                .stroke(Color.atlAccentSecondary,
                        style: StrokeStyle(lineWidth: 2.5, lineCap: .round, lineJoin: .round))

                // Circle markers — shape as a second channel alongside color.
                ForEach(Array(points.enumerated()), id: \.offset) { _, point in
                    Circle()
                        .strokeBorder(Color.atlAccentSecondary, lineWidth: 2)
                        .background(Circle().fill(Color.atlBackground))
                        .frame(width: 8, height: 8)
                        .position(point)
                }
            }
        }
        .accessibilityElement()
        .accessibilityLabel(ArcCopy.label(language))
        .accessibilityValue(ArcCopy.value(language, week.blockIndex, week.blockTotal))
    }

    private func normalizedPoints(in size: CGSize) -> [CGPoint] {
        let values: [Double] = [0.45, 0.60, 0.52, 0.70, 0.58, 0.66, 0.50]
        guard values.count > 1 else { return [] }
        return values.enumerated().map { index, value in
            CGPoint(
                x: size.width * Double(index) / Double(values.count - 1),
                y: size.height * (1 - value)
            )
        }
    }
}

private enum ArcCopy {
    static func label(_ language: AtlanLanguage) -> String {
        Bilingual("Weekly load arc", "Arco de carga semanal")(language)
    }
    static func value(_ language: AtlanLanguage, _ index: Int, _ total: Int) -> String {
        switch language {
        case .english: "Load on track, week \(index) of \(total)"
        case .spanish: "Carga en curso, semana \(index) de \(total)"
        }
    }
}

// MARK: - Model

struct TodayModel {
    let week: TrainingWeek

    init(week: TrainingWeek = TodayModel.sampleWeek()) {
        self.week = week
    }

    /// Sample data for the scaffold, until a real plan source replaces it.
    static func sampleWeek() -> TrainingWeek {
        TrainingWeek(
            startDate: day(-3),
            sessions: sampleSessions,
            blockIndex: 18,
            blockTotal: 24
        )
    }

    /// Computed insight text — state words and the plain-language summary of
    /// them — not coach-authored prescription copy, so it follows the
    /// athlete's language the same as any other chrome.
    func metrics(for language: AtlanLanguage) -> [MetricSummary] {
        let (loadState, loadDetail) = language == .english
            ? ("On track", "Week 18/24") : ("En curso", "Semana 18/24")
        let (consistencyState, consistencyDetail) = language == .english
            ? ("72 days", "Sustainable") : ("72 días", "Sostenible")
        let (recoveryState, recoveryDetail) = language == .english
            ? ("Good", "Sleep 7h32") : ("Buena", "Sueño 7h32")
        return [
            MetricSummary(id: .load,        state: loadState,        detail: loadDetail,        rationaleKey: MetricSummary.Kind.load.rationaleKey),
            MetricSummary(id: .consistency, state: consistencyState, detail: consistencyDetail, rationaleKey: MetricSummary.Kind.consistency.rationaleKey),
            MetricSummary(id: .recovery,    state: recoveryState,    detail: recoveryDetail,    rationaleKey: MetricSummary.Kind.recovery.rationaleKey),
        ]
    }

    var todaySession: Session? {
        week.session(on: .now)
    }

    // MARK: Sample week
    //
    // Seven days around today, with three days already behind the athlete —
    // one of them skipped, because a week where everything went to plan is not
    // the week this product was designed for. The skipped Wednesday is what
    // Plan and History have to render without a red mark anywhere.

    private static func day(_ offset: Int) -> Date {
        Calendar.current.date(byAdding: .day, value: offset, to: .now) ?? .now
    }

    private static var sampleSessions: [Session] {
        [
            Session(
                date: day(-3), discipline: .run, title: "Aerobic · ~45 min",
                distance: Measurement(value: 8, unit: .kilometers),
                estimatedDuration: .seconds(2700), intensity: .aerobic,
                blocks: [
                    SessionBlock(kind: .warmUp,   detail: "10 min easy",  duration: .seconds(600)),
                    SessionBlock(kind: .mainSet,  detail: "25 min steady", duration: .seconds(1500)),
                    SessionBlock(kind: .coolDown, detail: "10 min easy",  duration: .seconds(600)),
                ],
                state: .completed
            ),
            Session(
                date: day(-2), discipline: .strength, title: "Dryland · ~35 min",
                estimatedDuration: .seconds(2100), intensity: .technique,
                blocks: [
                    SessionBlock(kind: .mainSet, detail: "3 × 12 pull-downs, rows, core", duration: .seconds(1800), repeats: 3, restBetweenReps: .seconds(90)),
                ],
                state: .completed
            ),
            Session(
                date: day(-1), discipline: .pool, title: "Endurance · ~40 min",
                distance: Measurement(value: 1400, unit: .meters),
                estimatedDuration: .seconds(2400), intensity: .aerobic,
                blocks: [
                    SessionBlock(kind: .warmUp,   detail: "300m easy",       distance: .init(value: 300, unit: .meters)),
                    SessionBlock(kind: .mainSet,  detail: "8 × 100m steady", distance: .init(value: 800, unit: .meters), repeats: 8),
                    SessionBlock(kind: .coolDown, detail: "300m easy",       distance: .init(value: 300, unit: .meters)),
                ],
                targetPace: Pace(seconds: 105, per: Measurement(value: 100, unit: .meters)),
                sendOff: .seconds(130),
                // The Wednesday that didn't happen. Absorbed into the curve,
                // never marked.
                state: .skipped
            ),
            Session(
                date: .now, discipline: .pool, title: "Threshold · ~30 min",
                distance: Measurement(value: 1000, unit: .meters),
                estimatedDuration: .seconds(1800), intensity: .threshold,
                blocks: [
                    SessionBlock(kind: .warmUp,   detail: "400m easy",             distance: .init(value: 400, unit: .meters)),
                    SessionBlock(kind: .mainSet,  detail: "4 × 100m at threshold", distance: .init(value: 400, unit: .meters), repeats: 4),
                    SessionBlock(kind: .coolDown, detail: "200m easy",             distance: .init(value: 200, unit: .meters)),
                ],
                targetPace: Pace(seconds: 95, per: Measurement(value: 100, unit: .meters)),
                sendOff: .seconds(120),
                rationaleKey: "why.threshold"
            ),
            Session(
                date: day(1), discipline: .bike, title: "Tempo · ~75 min",
                distance: Measurement(value: 40, unit: .kilometers),
                estimatedDuration: .seconds(4500), intensity: .tempo,
                blocks: [
                    SessionBlock(kind: .warmUp,   detail: "15 min spin",        duration: .seconds(900)),
                    SessionBlock(kind: .mainSet,  detail: "3 × 12 min at tempo", duration: .seconds(2160), repeats: 3, restBetweenReps: .seconds(300)),
                    SessionBlock(kind: .coolDown, detail: "10 min spin",        duration: .seconds(600)),
                ]
            ),
            Session(
                date: day(2), discipline: .rest, title: "Rest",
                estimatedDuration: .seconds(0), intensity: .recovery
            ),
            Session(
                date: day(3), discipline: .openWater, title: "Open water · ~50 min",
                distance: Measurement(value: 2000, unit: .meters),
                estimatedDuration: .seconds(3000), intensity: .aerobic,
                blocks: [
                    SessionBlock(kind: .warmUp,  detail: "200m easy, sighting",   distance: .init(value: 200, unit: .meters)),
                    SessionBlock(kind: .mainSet, detail: "3 × 600m continuous",   distance: .init(value: 1800, unit: .meters), repeats: 3, restBetweenReps: .seconds(120)),
                ]
            ),
        ]
    }

    func formattedDate(for language: AtlanLanguage) -> String {
        Date.now.formatted(
            .dateTime.weekday(.wide).month(.abbreviated).day().locale(language.locale)
        )
    }

    /// Time of day, nothing more. The boundaries are the ones an athlete would
    /// recognise, not the ones a clock would: a 5 AM masters swim is a morning.
    func greeting(for language: AtlanLanguage) -> String {
        let pair: Bilingual = switch Calendar.current.component(.hour, from: .now) {
        case 4..<12:  Bilingual("Good morning", "Buenos días")
        case 12..<18: Bilingual("Good afternoon", "Buenas tardes")
        default:      Bilingual("Good evening", "Buenas noches")
        }
        return pair(language)
    }

    func arcSummary(for language: AtlanLanguage) -> String {
        Bilingual("Load on track", "Carga en curso")(language)
    }
}

extension MetricSummary.Kind {
    var rationaleKey: String { "why.metric.\(rawValue)" }

    func label(_ language: AtlanLanguage) -> String {
        let pair: Bilingual = switch self {
        case .load:        Bilingual("Load", "Carga")
        case .consistency: Bilingual("Consistency", "Constancia")
        case .recovery:    Bilingual("Recovery", "Recuperación")
        }
        return pair(language)
    }
}

// Lets a plain String drive `.sheet(item:)`.
extension String: @retroactive Identifiable {
    public var id: String { self }
}
