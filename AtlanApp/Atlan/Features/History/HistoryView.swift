//
//  HistoryView.swift
//  Atlan
//
//  What already happened, plus the coach. Voice ratio: Sage 100 / Hero 0.
//
//  The coach inbox lives here rather than on the dashboard. That relocation is
//  a case-study decision, not a layout convenience: coaching is asynchronous,
//  it is not glanceable, and a message count on Today would turn the morning
//  glance into an inbox check. It sits above history because it is *about* the
//  sessions listed below it.
//
//  HISTORY IS A RECORD, NOT A SCORECARD. The vocabulary is the same everywhere
//  else in the product: completed, swapped, skipped. There is no streak, no
//  percentage, no "you trained 4 of 6 sessions this week". The totals below the
//  header are volume, which is a fact, rather than adherence, which is a
//  judgement — the Consistency chip on Today already reports that as *meaning*,
//  and reporting it twice would make it a score.
//

import SwiftUI
import AtlanDesign
import AtlanCore

struct HistoryView: View {
    let language: AtlanLanguage
    let week: TrainingWeek

    @State private var openMessage: CoachMessage?

    /// Everything already behind the athlete, most recent first.
    private var past: [Session] {
        week.sessions
            .filter { session in
                guard session.discipline != .rest, session.state != .planned else { return false }
                // Finishing a later day's session early still counts as done.
                return session.state == .completed || session.date < .now
            }
            .sorted { $0.date > $1.date }
    }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: AtlanSpace.lg) {
                header
                coach
                totals
                sessions
            }
            .padding(.horizontal, AtlanSpace.md)
            .padding(.bottom, AtlanSpace.xxl)
        }
        .background(Color.atlBackground.ignoresSafeArea())
        .sheet(item: $openMessage) { message in
            CoachMessageSheet(message: message, language: language)
        }
    }

    private var header: some View {
        VStack(alignment: .leading, spacing: AtlanSpace.xs) {
            Text(Copy.history(language)).atlEyebrow()
            Text(Copy.whatAlreadyHappened(language)).atlHeading(AtlanFont.h2)
        }
        .padding(.top, AtlanSpace.sm)
        .frame(maxWidth: .infinity, alignment: .leading)
    }

    // MARK: Coach

    private var coach: some View {
        VStack(alignment: .leading, spacing: AtlanSpace.sm) {
            HStack {
                Text(Copy.coach(language)).atlEyebrow()
                Spacer()
                // Reply time, not an unread count. A count is a debt; a reply
                // window is an expectation the athlete can plan around.
                Text(Copy.repliesWithinDay(language))
                    .font(AtlanFont.caption)
                    .foregroundStyle(Color.atlTextMuted)
            }

            ForEach(CoachMessage.sample) { message in
                Button { openMessage = message } label: {
                    CoachRow(message: message, language: language)
                }
                .buttonStyle(.plain)
            }
        }
        .padding(AtlanSpace.md)
        .atlGlass()
    }

    // MARK: Totals

    private var totals: some View {
        HStack(spacing: AtlanSpace.xs) {
            total(Copy.sessions(language), "\(past.filter { $0.state != .skipped }.count)")
            total(Copy.inTheWater(language), waterVolume)
            total(Copy.time(language), movingTime)
        }
    }

    private func total(_ label: String, _ value: String) -> some View {
        VStack(alignment: .leading, spacing: AtlanSpace.xs) {
            Text(label)
                .atlEyebrow()
                .lineLimit(1)
                .minimumScaleFactor(0.7)
            Text(value)
                .atlMetric(20)
                .lineLimit(1)
                .minimumScaleFactor(0.7)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(AtlanSpace.sm)
        .atlGlass(.subtle, radius: AtlanRadius.lg)
        .accessibilityElement(children: .combine)
    }

    private var waterVolume: String {
        let metres = past
            .filter { $0.state == .completed && ($0.discipline == .pool || $0.discipline == .openWater) }
            .compactMap { $0.distance?.converted(to: .meters).value }
            .reduce(0, +)
        guard metres > 0 else { return "—" }
        return Measurement(value: metres, unit: UnitLength.meters).atlanFormatted
    }

    private var movingTime: String {
        let seconds = past
            .filter { $0.state == .completed }
            .map(\.estimatedDuration)
            .reduce(Duration.zero, +)
        return seconds == .zero ? "—" : seconds.atlanClock
    }

    // MARK: Sessions

    @ViewBuilder
    private var sessions: some View {
        VStack(alignment: .leading, spacing: AtlanSpace.xs) {
            Text(Copy.thisWeek(language)).atlEyebrow()

            if past.isEmpty {
                // An empty state that says what will fill it, and does not
                // apologise or exhort.
                Text(Copy.emptyState(language))
                    .atlSecondary()
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .padding(AtlanSpace.md)
                    .atlGlass(.subtle)
            } else {
                ForEach(past) { session in
                    HistoryRow(session: session, language: language)
                }
            }
        }
    }
}

private enum Copy {
    static let history = Bilingual("History", "Historial")
    static let whatAlreadyHappened = Bilingual("What already happened", "Lo que ya pasó")
    static let coach = Bilingual("Coach", "Entrenador")
    static let repliesWithinDay = Bilingual("Replies within a day", "Responde en un día")
    static let sessions = Bilingual("Sessions", "Sesiones")
    static let inTheWater = Bilingual("In the water", "En el agua")
    static let time = Bilingual("Time", "Tiempo")
    static let thisWeek = Bilingual("This week", "Esta semana")
    static let emptyState = Bilingual(
        "Sessions appear here once you have finished them.",
        "Las sesiones aparecen aquí una vez que las terminas."
    )
    static let close = Bilingual("Close", "Cerrar")
}

// MARK: - History row

struct HistoryRow: View {
    let session: Session
    let language: AtlanLanguage

    var body: some View {
        HStack(spacing: AtlanSpace.sm) {
            session.discipline.icon.image(size: 20)
                .foregroundStyle(session.state == .skipped ? Color.atlTextMuted : Color.atlAccentSecondary)

            VStack(alignment: .leading, spacing: 2) {
                Text(session.date.formatted(
                    .dateTime.weekday(.wide).month(.abbreviated).day().locale(language.locale)
                ))
                    .font(AtlanFont.caption)
                    .foregroundStyle(Color.atlTextMuted)
                Text(session.title)
                    .font(AtlanFont.body)
                    .foregroundStyle(Color.atlTextPrimary)
                    .lineLimit(1)
            }

            Spacer(minLength: AtlanSpace.xs)

            VStack(alignment: .trailing, spacing: 2) {
                if let distance = session.distance {
                    Text(distance.atlanFormatted)
                        .font(AtlanFont.metric(15))
                        .foregroundStyle(Color.atlTextPrimary)
                }
                if let label = session.state.planLabel(language) {
                    Text(label)
                        .font(AtlanFont.caption)
                        .foregroundStyle(Color.atlTextMuted)
                }
            }
        }
        .padding(AtlanSpace.sm)
        .frame(minHeight: AtlanLayout.touchTargetMin)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background {
            RoundedRectangle(cornerRadius: AtlanRadius.lg, style: .continuous)
                .fill(Color.atlSurface.opacity(0.5))
        }
        .overlay {
            RoundedRectangle(cornerRadius: AtlanRadius.lg, style: .continuous)
                .strokeBorder(Color.atlHairline, lineWidth: 1)
        }
        .accessibilityElement(children: .combine)
    }
}

// MARK: - Coach

/// Placeholder content for the inbox. Phase 2 replaces this with the real
/// async thread; the shape is what matters here — a human, a subject, and a
/// date, with no unread badge anywhere in it.
struct CoachMessage: Identifiable, Equatable {
    let id = UUID()
    let coach: String
    let subject: String
    let body: String
    let date: Date
    let isUnread: Bool

    static var sample: [CoachMessage] {
        [
            CoachMessage(
                coach: "Marta",
                subject: "Thursday's threshold set",
                body: "Saw you moved Wednesday. That's fine — the block still works, and I'd rather you arrive at Thursday's threshold set fresh than tick off a session you were too tired to hold pace in.\n\nKeep the send-off at 2:00. If the last two reps drift past 1:40, stop the set there and tell me.",
                date: Calendar.current.date(byAdding: .hour, value: -20, to: .now) ?? .now,
                isUnread: true
            ),
            CoachMessage(
                coach: "Marta",
                subject: "Open water on Sunday",
                body: "Bring the tow float and swim the 600s along the buoy line rather than across it. Sighting every six strokes, not every stroke — you were over-lifting last time and it costs you the hips.",
                date: Calendar.current.date(byAdding: .day, value: -3, to: .now) ?? .now,
                isUnread: false
            ),
        ]
    }
}

struct CoachRow: View {
    let message: CoachMessage
    let language: AtlanLanguage

    var body: some View {
        HStack(spacing: AtlanSpace.sm) {
            // Unread is a dot, in Teal, at the start of the row — not a red
            // numeral on a tab. It marks; it does not tally.
            Circle()
                .fill(message.isUnread ? Color.atlAccentSecondary : Color.clear)
                .frame(width: 6, height: 6)

            VStack(alignment: .leading, spacing: 2) {
                // Subject and body are coach-authored content — same category
                // as a session prescription — and stay in the language they
                // were written in until that pipeline is itself bilingual.
                Text(message.subject)
                    .font(AtlanFont.body)
                    .foregroundStyle(Color.atlTextPrimary)
                    .lineLimit(1)
                Text("\(message.coach) · \(message.date.formatted(.relative(presentation: .named).locale(language.locale)))")
                    .font(AtlanFont.caption)
                    .foregroundStyle(Color.atlTextMuted)
                    .lineLimit(1)
            }

            Spacer(minLength: 0)

            AtlanIcon.caretRight.image(size: 12)
                .foregroundStyle(Color.atlTextMuted)
        }
        .frame(minHeight: AtlanLayout.touchTargetMin)
        .contentShape(Rectangle())
        .accessibilityElement(children: .combine)
    }
}

struct CoachMessageSheet: View {
    let message: CoachMessage
    let language: AtlanLanguage
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: AtlanSpace.sm) {
                    Text("\(message.coach) · \(message.date.formatted(.dateTime.month(.abbreviated).day().locale(language.locale)))")
                        .atlEyebrow()
                    Text(message.subject).atlHeading(AtlanFont.h2)
                    Text(message.body)
                        .atlBody()
                        .fixedSize(horizontal: false, vertical: true)
                    Spacer(minLength: 0)
                }
                .frame(maxWidth: .infinity, alignment: .leading)
                .padding(AtlanSpace.md)
            }
            .background(Color.atlBackground.ignoresSafeArea())
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button(Copy.close(language)) { dismiss() }
                }
            }
        }
        .tint(Color.atlAccentText)
        .presentationDetents([.medium, .large])
        .presentationBackground(Color.atlBackground)
    }
}
