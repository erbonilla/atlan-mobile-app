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

import SwiftUI
import AtlanDesign
import AtlanCore

struct TodayView: View {
    var onStartSession: (Session) -> Void

    @State private var model = TodayModel()
    @State private var whyKey: String?

    var body: some View {
        NavigationStack {
            content
                .navigationDestination(for: Session.self) { session in
                    SessionDetailView(session: session, onStart: onStartSession)
                }
        }
        .tint(Color.atlAccentSecondary)
    }

    private var content: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: AtlanSpace.lg) {
                header

                if let session = model.todaySession {
                    SessionCard(
                        session: session,
                        onStart: { onStartSession(session) },
                        onWhy: { whyKey = session.rationaleKey }
                    )
                }

                weeklyArc
                metricChips
            }
            .padding(.horizontal, AtlanSpace.md)
            .padding(.bottom, AtlanSpace.xxl)
        }
        .background(Color.atlBackground.ignoresSafeArea())
        .sheet(item: $whyKey) { key in
            WhySheetView(rationaleKey: key)
        }
    }

    /// Quiet header: wordmark and date. No navigation, no badges, no bell.
    private var header: some View {
        HStack {
            Text("atlan")
                .font(AtlanFont.wordmark)
                .foregroundStyle(Color.atlTextPrimary)
            + Text(".")
                .font(AtlanFont.wordmark)
                .foregroundStyle(Color.atlAccent)

            Spacer()

            Text(model.formattedDate)
                .atlSecondary()
        }
        .padding(.top, AtlanSpace.sm)
    }

    /// The one surviving chart. Load state is reported as meaning, not inputs.
    private var weeklyArc: some View {
        VStack(alignment: .leading, spacing: AtlanSpace.sm) {
            HStack {
                Text("Weekly arc").atlEyebrow()
                Spacer()
                WhyAffordance { whyKey = MetricSummary.Kind.load.rationaleKey }
            }

            WeeklyArcChart(week: model.week)
                .frame(height: 120)

            Text(model.arcSummary).atlSecondary()
        }
        .padding(AtlanSpace.md)
        .atlGlass()
    }

    private var metricChips: some View {
        HStack(alignment: .top, spacing: AtlanSpace.xs) {
            ForEach(model.metrics) { metric in
                MetricChip(metric: metric) { whyKey = metric.rationaleKey }
            }
        }
    }
}

// MARK: - Why affordance
//
// Tide-outlined, never Coral. Coral is reserved for productive gestures; the
// "Why" is a Sage affordance — quiet enough to ignore, visible enough to find.

struct WhyAffordance: View {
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
        .accessibilityLabel("Why")
        .accessibilityHint("Explains the reasoning, with a source")
    }
}

// MARK: - Session card

struct SessionCard: View {
    let session: Session
    var onStart: () -> Void
    var onWhy: () -> Void

    var body: some View {
        VStack(alignment: .leading, spacing: AtlanSpace.sm) {
            HStack {
                Text("Today · \(session.discipline.rawValue.capitalized)").atlEyebrow()
                Spacer()
                if session.rationaleKey != nil { WhyAffordance(action: onWhy) }
            }

            // Tapping the body opens the detail; the Coral button starts the
            // session outright. Two intents, two targets — the athlete who
            // already knows the workout never has to read it again.
            NavigationLink(value: session) {
                VStack(alignment: .leading, spacing: AtlanSpace.xs) {
                    if let distance = session.distance {
                        Text(distance.atlanFormatted).atlMetric(44)
                    }
                    HStack(spacing: 6) {
                        Text(session.title).atlSecondary()
                        AtlanIcon.caretRight.image(size: 12)
                            .foregroundStyle(Color.atlTextMuted)
                    }
                }
                .frame(maxWidth: .infinity, alignment: .leading)
                .contentShape(Rectangle())
            }
            .buttonStyle(.plain)
            .accessibilityHint("Opens the full session")

            // The only Coral element on this screen.
            AtlanButton("Start session", style: .primary, icon: .caretRight, action: onStart)
                .padding(.top, AtlanSpace.xs)
        }
        .padding(AtlanSpace.md)
        .atlGlass()
    }
}

// MARK: - Metric chip

struct MetricChip: View {
    let metric: MetricSummary
    var onWhy: () -> Void

    var body: some View {
        VStack(alignment: .leading, spacing: AtlanSpace.xs) {
            Text(metric.id.label)
                .atlEyebrow()
                .lineLimit(1)
                // "CONSISTENCY" is 11 uppercase glyphs in ~77pt of chip.
                // Scaling beats truncating: the label is the chip's least
                // important element — the state word carries the meaning.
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
            WhyAffordance(action: onWhy)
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
        .accessibilityLabel("Weekly load arc")
        .accessibilityValue("Load on track, week \(week.blockIndex) of \(week.blockTotal)")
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

// MARK: - Model

@Observable
final class TodayModel {
    var week: TrainingWeek
    var metrics: [MetricSummary]

    /// Sample data for the scaffold. Phase 2 replaces this with SwiftData.
    init() {
        let session = Session(
            date: .now,
            discipline: .pool,
            title: "Threshold · ~30 min",
            distance: Measurement(value: 1000, unit: .meters),
            estimatedDuration: .seconds(1800),
            intensity: .threshold,
            blocks: [
                SessionBlock(kind: .warmUp,   detail: "400m easy",             distance: .init(value: 400, unit: .meters)),
                SessionBlock(kind: .mainSet,  detail: "4 × 100m at threshold", distance: .init(value: 400, unit: .meters), repeats: 4),
                SessionBlock(kind: .coolDown, detail: "200m easy",             distance: .init(value: 200, unit: .meters)),
            ],
            targetPace: Pace(seconds: 95, per: Measurement(value: 100, unit: .meters)),
            sendOff: .seconds(120),
            rationaleKey: "why.threshold"
        )

        week = TrainingWeek(startDate: .now, sessions: [session], blockIndex: 18, blockTotal: 24)
        metrics = [
            MetricSummary(id: .load,        state: "On track",  detail: "Week 18/24",   rationaleKey: MetricSummary.Kind.load.rationaleKey),
            MetricSummary(id: .consistency, state: "72 days",   detail: "Sustainable", rationaleKey: MetricSummary.Kind.consistency.rationaleKey),
            MetricSummary(id: .recovery,    state: "Good",      detail: "Sleep 7h32",  rationaleKey: MetricSummary.Kind.recovery.rationaleKey),
        ]
    }

    var todaySession: Session? {
        week.sessions.first { Calendar.current.isDateInToday($0.date) }
    }

    var formattedDate: String {
        Date.now.formatted(.dateTime.weekday(.wide).month(.abbreviated).day())
    }

    var arcSummary: String { "Load on track" }
}

extension MetricSummary.Kind {
    var rationaleKey: String { "why.metric.\(rawValue)" }

    var label: String {
        switch self {
        case .load:        "Load"
        case .consistency: "Consistency"
        case .recovery:    "Recovery"
        }
    }
}

// Lets a plain String drive `.sheet(item:)`.
extension String: @retroactive Identifiable {
    public var id: String { self }
}
