//
//  AdaptationEngine.swift
//  AtlanCore
//
//  The Session Swapper's brain: given a disrupted session, propose a
//  lower-cost alternative and rebalance the week silently.
//
//  ⚠️ This is a SCAFFOLD. The case study is candid that an early sprint shipped
//  wrong periodization math and "the dashboard lied." The rule for this module
//  is therefore: no UI ships against it until the logic is property-tested and
//  reviewed by a coaching/sports-science SME. `ProposalReason` exists so every
//  proposal can explain itself rather than presenting a black box.
//

import Foundation

// MARK: - Proposal

public struct AdaptationProposal: Identifiable, Sendable, Equatable {
    public let id: UUID
    /// The session that no longer fits the day.
    public let original: Session
    /// The lower-cost alternative offered in its place.
    public let alternative: Session
    public let reason: ProposalReason
    /// Week-level effect, stated plainly. Surfaced as reassurance ("The week
    /// still works"), with the arithmetic available one tap below.
    public let weeklyLoadDelta: Double

    public init(
        id: UUID = UUID(),
        original: Session,
        alternative: Session,
        reason: ProposalReason,
        weeklyLoadDelta: Double
    ) {
        self.id = id
        self.original = original
        self.alternative = alternative
        self.reason = reason
        self.weeklyLoadDelta = weeklyLoadDelta
    }
}

public enum ProposalReason: String, Sendable {
    case timeConstrained      // the meeting ran late
    case facilityUnavailable  // pool closed, travel
    case fatigueSignal        // HRV / sleep suggests backing off
    case scheduleCollision
}

/// The outcome of a swap prompt. Every case is legitimate; none is a failure.
public enum SwapOutcome: Sendable, Equatable {
    case accepted(Session)
    case skipped
    /// The athlete tapped the notification body rather than an action button —
    /// they want to see the proposal before committing. Not an outcome yet.
    case deferred(AdaptationProposal)
}

// MARK: - Engine

public protocol AdaptationEngine: Sendable {
    /// Propose an alternative for a session that no longer fits.
    func propose(for session: Session, in week: TrainingWeek, reason: ProposalReason) -> AdaptationProposal?

    /// Rebalance the week after an outcome. Silent by default — the result is
    /// a new week, not a diff shown to the athlete.
    func rebalance(_ week: TrainingWeek, after outcome: SwapOutcome, replacing original: Session) -> TrainingWeek
}

// MARK: - Placeholder implementation

/// Deliberately simple and clearly labelled. Swapping the real periodization
/// model in behind this protocol is Phase 2 work; shipping this to users is not.
public struct StubAdaptationEngine: AdaptationEngine {

    public init() {}

    public func propose(
        for session: Session,
        in week: TrainingWeek,
        reason: ProposalReason
    ) -> AdaptationProposal? {
        guard session.state == .planned else { return nil }

        // Lower-cost stand-in: same discipline where possible, aerobic, ~half
        // the duration. Real periodization must preserve weekly intensity
        // distribution — this does not, and must not ship as-is.
        //
        // The title is regenerated rather than copied. Carrying the original's
        // title made the proposal contradict itself: a row labelled "Threshold ·
        // ~30 min" next to a 15-minute aerobic duration.
        let halved = session.estimatedDuration / 2
        let minutes = Int(halved.components.seconds / 60)

        let alternative = Session(
            date: session.date.addingTimeInterval(60 * 60 * 24),
            discipline: session.discipline,
            title: "Easy aerobic · ~\(minutes) min",
            distance: session.distance.map { Measurement(value: ($0.value / 2).rounded(), unit: $0.unit) },
            estimatedDuration: halved,
            intensity: .aerobic,
            rationaleKey: "why.swap.lowerCost"
        )

        return AdaptationProposal(
            original: session,
            alternative: alternative,
            reason: reason,
            weeklyLoadDelta: -0.08
        )
    }

    public func rebalance(
        _ week: TrainingWeek,
        after outcome: SwapOutcome,
        replacing original: Session
    ) -> TrainingWeek {
        var updated = week
        guard let index = updated.sessions.firstIndex(where: { $0.id == original.id }) else {
            return updated
        }

        switch outcome {
        case .deferred:
            // No decision has been made yet; the week is untouched.
            return updated
        case .accepted(let alternative):
            updated.sessions[index].state = .swapped
            updated.sessions.append(alternative)
        case .skipped:
            // Skipped is a legitimate outcome. No red state, no catch-up
            // session injected, no streak to break.
            updated.sessions[index].state = .skipped
        }

        updated.sessions.sort { $0.date < $1.date }
        return updated
    }
}
