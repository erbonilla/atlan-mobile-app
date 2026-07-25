//
//  SessionSwapperView.swift
//  Atlan
//
//  The product's thesis, as a surface. Voice ratio: Sage 60 / Hero 40 — the one
//  deliberate override of the Sage-dominant ceiling, because this is the moment
//  life actually interrupts training.
//
//  Copy structure is LOCKED and ordered:
//      empathy first  ("Life happens")
//      action second  ("Want to swap…")
//      reassurance third ("The week still works")
//
//  Three properties, from the case study:
//    1. Notification-reachable — the disruption reaches the user before the app
//       does. See SwapNotifications.
//    2. One-gesture commit — slide to accept, or tap "Skip today".
//    3. Silent recalc — the week rebalances without exposing the math. Depth is
//       one tap below, not forced onto the surface.
//
//  BOTH outcomes are legitimate. Neither is a failure state. There is no red,
//  no [MISSED] pill, no "1 day behind plan" — that is the vocabulary Atlan is
//  designed against.
//

import SwiftUI
import AtlanDesign
import AtlanCore

struct SessionSwapperView: View {
    let proposal: AdaptationProposal
    var onOutcome: (SwapOutcome) -> Void

    @Environment(\.dismiss) private var dismiss
    @State private var whyKey: String?

    var body: some View {
        VStack(alignment: .leading, spacing: AtlanSpace.md) {
            header
            swapCard
            reassurance

            Spacer(minLength: AtlanSpace.sm)

            SlideToCommit(label: "Slide to swap") {
                onOutcome(.accepted(proposal.alternative))
                dismiss()
            }

            // "Skip today" is a legitimate outcome, so it gets a legitimate
            // control — ghost, not destructive, never red.
            AtlanButton("Skip today", style: .ghost) {
                onOutcome(.skipped)
                dismiss()
            }
        }
        .padding(AtlanSpace.md)
        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topLeading)
        .background(Color.atlBackground.ignoresSafeArea())
        .presentationDetents([.height(560)])
        .presentationDragIndicator(.visible)
        .presentationBackground(Color.atlBackground)
        .sheet(item: $whyKey) { WhySheetView(rationaleKey: $0) }
    }

    // MARK: Header — empathy first

    private var header: some View {
        VStack(alignment: .leading, spacing: AtlanSpace.xs) {
            Text("Session adjusted").atlEyebrow()
            // The Hero beat. Warm, brief, and never about the athlete's failure.
            Text("Life happens.")
                .atlHeading(AtlanFont.h1)
            Text(proposal.reason.explanation)
                .atlSecondary()
                .fixedSize(horizontal: false, vertical: true)
        }
        // Clears the sheet's drag indicator, which otherwise overlaps the eyebrow.
        .padding(.top, AtlanSpace.md)
    }

    // MARK: The swap — action second

    private var swapCard: some View {
        VStack(alignment: .leading, spacing: AtlanSpace.sm) {
            sessionRow(proposal.original, emphasis: false)

            // A transition, not a strike-through. The original session is being
            // replaced, not marked as a failure.
            HStack(spacing: AtlanSpace.xs) {
                AtlanIcon.caretRight.image(size: 14, weight: .bold)
                    .foregroundStyle(Color.atlAccentSecondary)
                    .rotationEffect(.degrees(90))
                Text("swapped for").atlSecondary()
            }
            .padding(.leading, AtlanSpace.xs)

            sessionRow(proposal.alternative, emphasis: true)
        }
        .padding(AtlanSpace.md)
        .atlGlass()
    }

    private func sessionRow(_ session: Session, emphasis: Bool) -> some View {
        HStack(alignment: .firstTextBaseline, spacing: AtlanSpace.xs) {
            VStack(alignment: .leading, spacing: 2) {
                Text(session.discipline.displayName.uppercased())
                    .font(AtlanFont.caption)
                    .tracking(0.8)
                    .foregroundStyle(Color.atlTextMuted)
                Text(session.summary)
                    .font(AtlanFont.body)
                    .foregroundStyle(emphasis ? Color.atlTextPrimary : Color.atlTextSecondary)
            }
            Spacer(minLength: 0)
            Text(session.durationLabel)
                .font(AtlanFont.metric(14))
                .monospacedDigit()
                .foregroundStyle(emphasis ? Color.atlTextPrimary : Color.atlTextMuted)
        }
    }

    // MARK: Reassurance third — with the math one tap below, not on the surface

    private var reassurance: some View {
        HStack(spacing: AtlanSpace.xs) {
            Text("The week still works.")
                .font(AtlanFont.body)
                .foregroundStyle(Color.atlTextPrimary)
            WhyAffordance { whyKey = "why.metric.load" }
            Spacer(minLength: 0)
        }
    }
}

// MARK: - Slide to commit
//
// One gesture, not a tap. The gesture is the commitment — it cannot fire from a
// stray touch while the phone is in a pocket or a wet hand is drying.

struct SlideToCommit: View {
    let label: String
    var onCommit: () -> Void

    @State private var offset: CGFloat = 0
    @State private var committed = false
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    private let knob: CGFloat = 56

    var body: some View {
        GeometryReader { geo in
            let travel = max(geo.size.width - knob - 8, 1)

            ZStack(alignment: .leading) {
                Capsule().fill(Color.atlSurface)
                Capsule().strokeBorder(Color.atlHairline, lineWidth: 1)

                Text(label)
                    .font(AtlanFont.button)
                    .textCase(.uppercase)
                    .tracking(0.8)
                    .foregroundStyle(Color.atlTextSecondary)
                    .frame(maxWidth: .infinity)
                    .opacity(1 - Double(offset / travel))

                // Coral: this is the productive gesture, so it earns the accent.
                Circle()
                    .fill(Color.atlAccent)
                    .frame(width: knob, height: knob)
                    .overlay {
                        AtlanIcon.caretRight.image(size: 20, weight: .bold)
                            .foregroundStyle(Color.atlOnCoral)
                    }
                    .offset(x: offset + 4)
                    .gesture(
                        DragGesture()
                            .onChanged { value in
                                guard !committed else { return }
                                offset = min(max(0, value.translation.width), travel)
                            }
                            .onEnded { _ in
                                guard !committed else { return }
                                if offset > travel * 0.75 {
                                    committed = true
                                    withAnimation(reduceMotion ? nil : AtlanMotion.precision) {
                                        offset = travel
                                    }
                                    onCommit()
                                } else {
                                    withAnimation(reduceMotion ? nil : AtlanMotion.liquid) {
                                        offset = 0
                                    }
                                }
                            }
                    )
            }
        }
        .frame(height: knob + 8)
        // VoiceOver gets the same outcome without the gesture.
        .accessibilityElement()
        .accessibilityLabel(label)
        .accessibilityAddTraits(.isButton)
        .accessibilityAction { onCommit() }
    }
}

// MARK: - Presentation helpers

private extension Session {
    /// Always derived from the session's own fields, never from a title that a
    /// caller may have carried over from somewhere else.
    var summary: String {
        let effort = intensity.rawValue.capitalized
        guard let distance else { return effort }
        return "\(distance.atlanFormatted) · \(effort)"
    }

    var durationLabel: String {
        "\(Int(estimatedDuration.components.seconds / 60)) min"
    }
}

private extension ProposalReason {
    /// Acknowledges real-world context without assigning blame. "Life happens"
    /// is the frame; these are the specifics.
    var explanation: String {
        switch self {
        case .timeConstrained:
            "Tomorrow's window got shorter than the session needs."
        case .facilityUnavailable:
            "The pool isn't reachable for this one."
        case .fatigueSignal:
            "Your recent recovery suggests easing this one back."
        case .scheduleCollision:
            "This one collides with something already on your week."
        }
    }
}
