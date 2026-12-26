//
//  HistoryView.swift
//  Atlan
//
//  What already happened, plus the coach. Voice ratio: Sage 100 / Hero 0.
//
//  The coach lives here rather than on the dashboard. That relocation is a
//  case-study decision, not a layout convenience: coaching is asynchronous and
//  not glanceable. It sits above history because it is *about* the sessions
//  listed below it.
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
    /// Ended weeks, newest first, holding only recorded sessions.
    var pastWeeks: [TrainingWeek] = []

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
                CoachCard(language: language)
                sessions
                earlierWeeks
            }
            .padding(.horizontal, AtlanSpace.md)
            .padding(.bottom, AtlanSpace.xxl)
        }
        .background(Color.atlBackground.ignoresSafeArea())
    }

    private var header: some View {
        VStack(alignment: .leading, spacing: AtlanSpace.xs) {
            Text(Copy.history(language)).atlEyebrow()
            Text(Copy.whatAlreadyHappened(language)).atlHeading(AtlanFont.h2)
        }
        .padding(.top, AtlanSpace.sm)
        .frame(maxWidth: .infinity, alignment: .leading)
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
            .filter { $0.discipline == .pool || $0.discipline == .openWater }
            .compactMap { $0.completedDistance?.converted(to: .meters).value }
            .reduce(0, +)
        guard metres > 0 else { return "—" }
        return Measurement(value: metres, unit: UnitLength.meters).atlanFormatted
    }

    private var movingTime: String {
        let seconds = past
            .map(\.completedDuration)
            .reduce(Duration.zero, +)
        return seconds == .zero ? "—" : seconds.atlanClock
    }

    // MARK: Sessions

    @ViewBuilder
    private var sessions: some View {
        VStack(alignment: .leading, spacing: AtlanSpace.xs) {
            Text(Copy.thisWeek(language)).atlEyebrow()
            totals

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

    @ViewBuilder
    private var earlierWeeks: some View {
        ForEach(pastWeeks) { week in
            VStack(alignment: .leading, spacing: AtlanSpace.xs) {
                Text(Copy.weekOf(language, week.startDate)).atlEyebrow()
                ForEach(week.sessions) { session in
                    HistoryRow(session: session, language: language)
                }
            }
        }
    }
}

private enum Copy {
    static func weekOf(_ language: AtlanLanguage, _ start: Date) -> String {
        let day = start.formatted(.dateTime.day().month(.abbreviated).locale(language.locale))
        return switch language {
        case .english: "Week of \(day)"
        case .spanish: "Semana del \(day)"
        }
    }

    static let history = Bilingual("History", "Historial")
    static let whatAlreadyHappened = Bilingual("What already happened", "Lo que ya pasó")
    static let headCoach = Bilingual("Head coach and founder", "Entrenador principal y fundador")
    static let experience = Bilingual(
        "25+ years of coaching experience", "25+ años de experiencia como entrenador"
    )
    static let certifications = [
        Bilingual("International certified swimming coach", "Entrenador certificado internacional de natación"),
        Bilingual("Swimming biomechanics specialist", "Especialista en biomecánica de natación"),
        Bilingual(
            "International Ironman certified coach, triathlon",
            "Entrenador certificado internacional Ironman, triatlón"
        ),
    ]
    static let message = Bilingual("Message us on WhatsApp", "Escríbenos por WhatsApp")
    static let question = Bilingual(
        "Hi Atlan, I have a question about my training",
        "Hola Atlan, tengo una consulta sobre mi entrenamiento"
    )
    static let sessions = Bilingual("Sessions", "Sesiones")
    static let inTheWater = Bilingual("In the water", "En el agua")
    static let time = Bilingual("Time", "Tiempo")
    static let thisWeek = Bilingual("This week", "Esta semana")
    static let emptyState = Bilingual(
        "Sessions appear here once you have finished them.",
        "Las sesiones aparecen aquí una vez que las terminas."
    )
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
                Text(session.displayTitle(language))
                    .font(AtlanFont.body)
                    .foregroundStyle(Color.atlTextPrimary)
                    .lineLimit(1)
            }

            Spacer(minLength: AtlanSpace.xs)

            VStack(alignment: .trailing, spacing: 2) {
                // What was done, or what was planned for one that was skipped.
                if let distance = session.state == .completed ? session.completedDistance : session.distance {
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

/// The real coach, and the one way to reach them. There is no inbox until
/// messages are real, and no promise about how soon a reply comes.
struct CoachCard: View {
    let language: AtlanLanguage

    var body: some View {
        VStack(alignment: .leading, spacing: AtlanSpace.sm) {
            Text(Copy.headCoach(language)).atlEyebrow()
            Text(verbatim: "Edgar Bonilla")
                .font(AtlanFont.h3)
                .foregroundStyle(Color.atlTextPrimary)
            Text(Copy.experience(language)).atlSecondary()

            VStack(alignment: .leading, spacing: AtlanSpace.xs) {
                ForEach(Copy.certifications, id: \.en) { certification in
                    Text(certification(language))
                        .font(AtlanFont.small)
                        .foregroundStyle(Color.atlTextPrimary)
                }
            }
            .fixedSize(horizontal: false, vertical: true)

            LinkButton(
                title: Copy.message(language), style: .secondary,
                url: ClubContact.whatsApp(message: Copy.question(language))
            )
            Text(verbatim: "WhatsApp \(ClubContact.phoneLabel)")
                .font(AtlanFont.caption)
                .foregroundStyle(Color.atlTextMuted)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(AtlanSpace.md)
        .atlGlass()
    }
}
