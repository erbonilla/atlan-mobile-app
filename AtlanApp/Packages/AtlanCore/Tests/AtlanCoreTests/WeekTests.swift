//
//  WeekTests.swift
//  AtlanCoreTests
//
//  Requires a full Xcode toolchain (Swift Testing macro plugins).
//

import Testing
import Foundation
@testable import AtlanCore

private func session(_ state: Session.State, _ discipline: Discipline = .pool) -> Session {
    Session(
        date: .now,
        discipline: discipline,
        title: "Threshold",
        estimatedDuration: .seconds(1800),
        intensity: .threshold,
        state: state
    )
}

@Suite("Adherence counts swapping as adherence, not attrition")
struct CompletionRate {

    @Test("A swapped session counts as completed")
    func swappedCountsAsCompleted() {
        let week = TrainingWeek(
            startDate: .now,
            sessions: [session(.completed), session(.swapped)],
            blockIndex: 18, blockTotal: 24
        )
        #expect(week.completionRate == 1.0)
    }

    @Test("A skipped session reduces the rate but is not an error state")
    func skippedReducesRate() {
        let week = TrainingWeek(
            startDate: .now,
            sessions: [session(.completed), session(.skipped)],
            blockIndex: 18, blockTotal: 24
        )
        #expect(week.completionRate == 0.5)
    }

    @Test("Rest days are excluded from the denominator")
    func restExcluded() {
        let week = TrainingWeek(
            startDate: .now,
            sessions: [session(.completed), session(.planned, .rest)],
            blockIndex: 18, blockTotal: 24
        )
        #expect(week.completionRate == 1.0)
    }
}

@Suite("The Session Swapper never produces a failure state")
struct SwapOutcomes {
    let engine = StubAdaptationEngine()

    @Test("Accepting a swap marks the original swapped and adds the alternative")
    func accepting() {
        let original = session(.planned)
        let week = TrainingWeek(startDate: .now, sessions: [original], blockIndex: 1, blockTotal: 12)
        let proposal = engine.propose(for: original, in: week, reason: .timeConstrained)

        #expect(proposal != nil)
        let updated = engine.rebalance(week, after: .accepted(proposal!.alternative), replacing: original)

        #expect(updated.sessions.count == 2)
        #expect(updated.sessions.contains { $0.state == .swapped })
    }

    @Test("Skipping is recorded as skipped — never as missed")
    func skipping() {
        let original = session(.planned)
        let week = TrainingWeek(startDate: .now, sessions: [original], blockIndex: 1, blockTotal: 12)
        let updated = engine.rebalance(week, after: .skipped, replacing: original)

        #expect(updated.sessions.first?.state == .skipped)
        // No catch-up session is injected. Disruption is absorbed, not punished.
        #expect(updated.sessions.count == 1)
    }
}
