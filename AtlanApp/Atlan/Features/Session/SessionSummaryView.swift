//
//  SessionSummaryView.swift
//  Atlan
//
//  What just happened, at the end of a run. Voice ratio: Sage 90 / Hero 10 —
//  it inherits Wet Mode's, because it appears on top of it.
//
//  THE HARD RULE HERE IS TONE. This screen is the single most tempting place in
//  the product to congratulate, score, or scold, and it does none of the three:
//
//    · no adherence percentage        · no streak, kept or broken
//    · no "you missed 2 reps"         · no red, anywhere
//    · no comparison to last week     · no confetti
//
//  A partial session is reported in the same typeface, the same colour, and the
//  same voice as a complete one. Skipped reps are counted because the athlete
//  may want to know, and are named "skipped" because that is what they were —
//  the product has no `missed` state and this screen does not invent one.
//
//  The week rebalances silently elsewhere. Nothing is announced here.
//

import SwiftUI
import AtlanDesign
import AtlanCore

struct SessionSummaryView: View {
    let session: Session
    let summary: SessionRunSummary
    let language: AtlanLanguage
    var onDone: () -> Void

    var body: some View {
        ZStack {
            Color.atlSurfaceDeep.ignoresSafeArea()

            VStack(alignment: .leading, spacing: AtlanSpace.lg) {
                Spacer(minLength: 0)

                VStack(alignment: .leading, spacing: AtlanSpace.xs) {
                    Text(headline).atlEyebrow()
                    // The distance covered is the fact of the session. It is
                    // the largest thing on the screen whether it matched the
                    // prescription or not.
                    HStack(alignment: .firstTextBaseline, spacing: 4) {
                        Text(distanceValue)
                            .font(AtlanFont.display(72))
                            .monospacedDigit()
                        Text(distanceUnit).font(AtlanFont.display(24))
                    }
                    .foregroundStyle(Color.atlTextPrimary)
                    .lineLimit(1)
                    .minimumScaleFactor(0.6)

                    Text(subhead).atlSecondary()
                }

                rows

                Spacer(minLength: 0)

                AtlanButton(Copy.done(language), style: .primary, icon: .success, action: onDone)
            }
            .padding(AtlanSpace.md)
            .atlScrollsWhenTall()
            .frame(maxWidth: 480)
        }
    }

    // MARK: Rows

    private var rows: some View {
        VStack(spacing: 1) {
            row(Copy.time(language), summary.elapsed.atlanClock)
            row(Copy.efforts(language), Copy.ofCount(language, summary.workCompleted, summary.workPlanned))
            if summary.workSkipped > 0 {
                row(Copy.skipped(language), "\(summary.workSkipped)")
            }
            if summary.restsSkipped > 0 {
                row(Copy.restsCutShort(language), "\(summary.restsSkipped)")
            }
        }
        .clipShape(RoundedRectangle(cornerRadius: AtlanRadius.lg, style: .continuous))
        .overlay {
            RoundedRectangle(cornerRadius: AtlanRadius.lg, style: .continuous)
                .strokeBorder(Color.atlHairline, lineWidth: 1)
        }
    }

    private func row(_ label: String, _ value: String) -> some View {
        HStack {
            Text(label).atlEyebrow()
            Spacer(minLength: AtlanSpace.sm)
            Text(value)
                .font(AtlanFont.metric(17))
                .monospacedDigit()
                .foregroundStyle(Color.atlTextPrimary)
        }
        .padding(AtlanSpace.sm)
        .frame(maxWidth: .infinity)
        .background(Color.atlSurface.opacity(0.5))
        .accessibilityElement(children: .combine)
    }

    // MARK: Copy

    /// Neither of these is praise. "Session complete" is a statement about the
    /// plan; "Session logged" is a statement about the record. Both are facts.
    private var headline: String {
        summary.isComplete ? Copy.sessionComplete(language) : Copy.sessionLogged(language)
    }

    private var subhead: String {
        guard let planned = summary.plannedDistance, !summary.isComplete else {
            return session.title
        }
        return "\(session.title) · \(Copy.planned(language)) \(planned.atlanFormatted)"
    }

    private var distanceValue: String {
        guard let covered = summary.distanceCovered else { return summary.elapsed.atlanClock }
        return covered.value.formatted(.number.grouping(.never))
    }

    private var distanceUnit: String {
        summary.distanceCovered?.unit.symbol ?? ""
    }
}

private enum Copy {
    static let done = Bilingual("Done", "Listo")
    static let time = Bilingual("Time", "Tiempo")
    static let efforts = Bilingual("Efforts", "Esfuerzos")
    static let skipped = Bilingual("Skipped", "Omitidos")
    static let restsCutShort = Bilingual("Rests cut short", "Descansos acortados")
    static let sessionComplete = Bilingual("Session complete", "Sesión completa")
    static let sessionLogged = Bilingual("Session logged", "Sesión registrada")
    static let planned = Bilingual("planned", "planificado")

    static func ofCount(_ language: AtlanLanguage, _ completed: Int, _ planned: Int) -> String {
        switch language {
        case .english: "\(completed) of \(planned)"
        case .spanish: "\(completed) de \(planned)"
        }
    }
}
