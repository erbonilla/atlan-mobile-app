//
//  SessionDetailView.swift
//  Atlan
//
//  Screen A from Fig. 06. Voice ratio: Sage 80 / Hero 20.
//
//  Anatomy, in order: header (date · discipline · distance · duration) →
//  warm-up / main set / cool-down blocks with per-block distance → target pace
//  and send-off as a two-column data row → START SESSION.
//
//  The "i" sits INLINE with the term it explains — "threshold" — not floating
//  in a separate column. Outlined, not filled: quiet enough to ignore, visible
//  enough to find. START SESSION is the single Coral element on the screen.
//

import SwiftUI
import AtlanDesign
import AtlanCore

struct SessionDetailView: View {
    let session: Session
    let language: AtlanLanguage
    var onStart: (Session) -> Void
    var onClassDone: (Session) -> Void = { _ in }

    @Environment(\.dynamicTypeSize) private var typeSize
    @State private var whyKey: String?

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: AtlanSpace.lg) {
                header
                if let slot = session.clubClass {
                    ClassDetails(session: session, slot: slot, language: language)
                } else {
                    blocks
                    targets
                }

                if session.clubClass != nil, session.isStartable {
                    ClassDoneButton(session: session, language: language, onDone: onClassDone)
                } else if session.isStartable {
                    AtlanButton(Copy.startSession(language), style: .primary, icon: .caretRight) {
                        onStart(session)
                    }
                } else if let label = session.state.planLabel(language) {
                    Text(label).atlSecondary()
                }
            }
            .padding(.horizontal, AtlanSpace.md)
            .padding(.bottom, AtlanSpace.xxl)
        }
        .background(Color.atlBackground.ignoresSafeArea())
        .navigationBarTitleDisplayMode(.inline)
        .sheet(item: $whyKey) { WhySheetView(rationaleKey: $0, language: language) }
    }

    // MARK: Header

    private var header: some View {
        VStack(alignment: .leading, spacing: AtlanSpace.xs) {
            Text(session.date.formatted(
                .dateTime.weekday(.wide).month(.abbreviated).day().locale(language.locale)
            ))
                .atlEyebrow()

            AtlanAdaptiveRow(alignment: .firstTextBaseline) {
                if let distance = session.distance {
                    Text(distance.atlanFormatted).atlMetric(40)
                        // "1000 m" is one figure and must not break across lines.
                        .lineLimit(1)
                        .minimumScaleFactor(0.5)
                }
                Text(session.distance == nil || typeSize.isAccessibilitySize ? durationLabel : "· \(durationLabel)")
                    .font(AtlanFont.small)
                    .foregroundStyle(Color.atlTextSecondary)
            }

            // The affordance sits inline with the term it explains.
            HStack(spacing: 6) {
                Text(session.discipline.displayName(language))
                    .font(AtlanFont.body)
                    .foregroundStyle(Color.atlTextSecondary)
                Text("·").foregroundStyle(Color.atlTextMuted)
                Text(session.clubClass == nil ? session.intensity.displayName(language) : Copy.clubClass(language))
                    .font(AtlanFont.body)
                    .foregroundStyle(Color.atlTextPrimary)
                if let key = session.rationaleKey {
                    WhyAffordance { whyKey = key }
                }
                Spacer(minLength: 0)
            }
        }
        .padding(.top, AtlanSpace.sm)
    }

    // MARK: Blocks

    private var blocks: some View {
        VStack(spacing: 1) {
            ForEach(session.blocks) { block in
                HStack(alignment: .top, spacing: AtlanSpace.sm) {
                    VStack(alignment: .leading, spacing: 2) {
                        Text(block.kind.displayName(language)).atlEyebrow()
                        Text(block.detail)
                            .font(AtlanFont.body)
                            .foregroundStyle(Color.atlTextPrimary)
                    }
                    Spacer(minLength: AtlanSpace.xs)
                    if let distance = block.distance {
                        Text(distance.atlanFormatted)
                            .font(AtlanFont.metric(13))
                            .monospacedDigit()
                            .foregroundStyle(Color.atlTextMuted)
                    }
                }
                .padding(AtlanSpace.sm)
                .frame(maxWidth: .infinity, alignment: .leading)
                .background(Color.atlSurface.opacity(0.5))
            }
        }
        .clipShape(RoundedRectangle(cornerRadius: AtlanRadius.lg, style: .continuous))
        .overlay {
            RoundedRectangle(cornerRadius: AtlanRadius.lg, style: .continuous)
                .strokeBorder(Color.atlHairline, lineWidth: 1)
        }
    }

    // MARK: Targets

    private var targets: some View {
        AtlanAdaptiveRow(spacing: AtlanSpace.sm) {
            // The pace Wet Mode will actually hold the athlete to. When they
            // have opted into their own zones, showing the coach's figure here
            // would contradict the countdown one screen later.
            if let pace = session.effectivePace(with: TrainingPreferences.zones) {
                dataColumn(Copy.targetPace(language), "\(pace.formatted) / \(pace.per.atlanFormatted)")
            }
            if let sendOff = session.sendOff {
                dataColumn(Copy.sendOff(language), format(sendOff))
            }
        }
    }

    private func dataColumn(_ label: String, _ value: String) -> some View {
        VStack(alignment: .leading, spacing: AtlanSpace.xs) {
            Text(label).atlEyebrow().lineLimit(1).minimumScaleFactor(0.8)
            Text(value).atlMetric(20).lineLimit(1).minimumScaleFactor(0.7)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(AtlanSpace.sm)
        .atlGlass(.subtle)
    }

    // MARK: Helpers

    private var durationLabel: String {
        let minutes = "\(Int(session.estimatedDuration.components.seconds / 60)) \(Copy.min(language))"
        // A class has a set length; a workout's is an estimate.
        return session.clubClass == nil ? "~\(minutes)" : minutes
    }

    private func format(_ duration: Duration) -> String {
        let total = Int(duration.components.seconds)
        return String(format: "%d:%02d", total / 60, total % 60)
    }
}

/// Offered from the day of the class on. The app cannot know the athlete went,
/// so it asks, and it says nothing at all if they never answer.
struct ClassDoneButton: View {
    let session: Session
    let language: AtlanLanguage
    var onDone: (Session) -> Void

    var body: some View {
        if session.date < .now || Calendar.current.isDateInToday(session.date) {
            AtlanButton(Copy.markAsDone(language), style: .primary, icon: .success) { onDone(session) }
        }
    }
}

private enum Copy {
    static let markAsDone = Bilingual("Mark as done", "Marcar como hecha")
    static let clubClass = Bilingual("Club class", "Clase del club")
    static let startSession = Bilingual("Start session", "Empezar sesión")
    static let targetPace = Bilingual("Target pace", "Ritmo objetivo")
    static let sendOff = Bilingual("Send-off", "Salida")
    static let min = Bilingual("min", "min")
}
