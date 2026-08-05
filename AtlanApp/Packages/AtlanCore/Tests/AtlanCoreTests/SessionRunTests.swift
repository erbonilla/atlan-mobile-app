//
//  SessionRunTests.swift
//  AtlanCoreTests
//
//  Requires a full Xcode toolchain (Swift Testing macro plugins).
//
//  Time is injected everywhere, so none of these tests sleep.
//

import Testing
import Foundation
@testable import AtlanCore

private let t0 = Date(timeIntervalSince1970: 1_000_000)

/// The sample prescription: 400 warm-up, 4 × 100 at threshold on a 2:00
/// send-off at 1:35/100, 200 cool-down.
private func swimSession() -> Session {
    Session(
        date: t0,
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
        sendOff: .seconds(120)
    )
}

/// Auto-advance off — the athlete says when the wall was touched.
private let manual = PlanOptions(autoAdvanceWork: false)

@Suite("A prescription expands into the steps actually performed")
struct PlanExpansion {

    @Test("Repeats become one step each, with rest between but not after")
    func repeatsExpand() {
        let steps = swimSession().plan.steps

        // warm-up + (4 work + 3 rest) + cool-down
        #expect(steps.count == 9)
        #expect(steps.filter { $0.kind == .work }.count == 6)
        #expect(steps.filter { $0.kind == .rest }.count == 3)
        // The set does not end on a rest.
        #expect(steps.last?.kind == .work)
        #expect(steps.last?.blockKind == .coolDown)
    }

    @Test("A block's distance is the total, so each rep gets its share")
    func perRepDistance() {
        let mainSet = swimSession().plan.steps.filter { $0.blockKind == .mainSet && $0.kind == .work }

        #expect(mainSet.count == 4)
        #expect(mainSet.allSatisfy { $0.distance?.value == 100 })
        #expect(mainSet.first?.repIndex == 1)
        #expect(mainSet.last?.repIndex == 4)
    }

    @Test("A distance rep gets a countdown, derived from its target pace")
    func distanceBecomesDuration() {
        let steps = swimSession().plan.steps

        // 100m at 1:35/100m.
        let rep = steps.first { $0.blockKind == .mainSet && $0.kind == .work }
        #expect(rep?.duration == .seconds(95))
        #expect(rep?.targetPace?.seconds == 95)

        // 400m warm-up at the same pace is four times as long.
        #expect(steps.first?.duration == .seconds(380))
        // Distance survives the derivation — it is the label, not the clock.
        #expect(steps.first?.distance?.value == 400)
    }

    @Test("A prescribed duration beats one derived from pace")
    func prescribedDurationWins() {
        var session = swimSession()
        session.blocks[1].duration = .seconds(400)

        let rep = session.plan.steps.first { $0.blockKind == .mainSet && $0.kind == .work }
        #expect(rep?.duration == .seconds(100))   // 400s across 4 reps
    }

    @Test("Without a pace or a prescribed time there is no clock at all")
    func noClockWithoutEither() {
        var session = swimSession()
        session.targetPace = nil

        #expect(session.plan.steps.first?.duration == nil)
        #expect(session.plan.steps.first?.isTimed == false)
    }

    @Test("Rest is the send-off minus the effort at target pace")
    func restDerivedFromSendOff() {
        let rests = swimSession().plan.steps.filter { $0.kind == .rest }

        // 2:00 send-off − 1:35 at target = 25s.
        #expect(rests.allSatisfy { $0.duration == .seconds(25) })
    }

    @Test("An explicit rest overrides the derivation")
    func explicitRestWins() {
        var session = swimSession()
        session.blocks[1].restBetweenReps = .seconds(45)

        #expect(session.plan.steps.filter { $0.kind == .rest }.allSatisfy { $0.duration == .seconds(45) })
    }

    @Test("An impossible send-off falls back to the default rest, never a negative one")
    func impossibleSendOffFallsBack() {
        var session = swimSession()
        session.sendOff = .seconds(60)   // 100m at 1:35 does not fit in 1:00

        let rests = session.plan.steps.filter { $0.kind == .rest }
        #expect(!rests.isEmpty)
        #expect(rests.allSatisfy { $0.duration == PlanOptions.default.defaultRest })
    }

    @Test("Planned distance is the sum of the work steps")
    func plannedDistance() {
        #expect(swimSession().plan.plannedDistance?.value == 1000)
    }
}

@Suite("Pace zones recalculate the plan against the athlete's own numbers")
struct Zones {

    @Test("Zones are opt-in — the coach's pace stands by default")
    func coachPaceByDefault() {
        #expect(swimSession().effectivePace(with: nil)?.seconds == 95)
    }

    @Test("A faster threshold shortens every derived countdown")
    func fasterThresholdShortensSteps() {
        let zones = PaceZones(
            swimThreshold: Pace(seconds: 80, per: Measurement(value: 100, unit: .meters)),
            runThreshold: Pace(seconds: 300, per: Measurement(value: 1, unit: .kilometers))
        )
        let plan = swimSession().plan(PlanOptions(zones: zones))

        let rep = plan.steps.first { $0.blockKind == .mainSet && $0.kind == .work }
        #expect(rep?.duration == .seconds(80))
        // And the rest grows, because the send-off did not change.
        #expect(plan.steps.first { $0.kind == .rest }?.duration == .seconds(40))
    }

    @Test("Intensity scales off threshold — easy is slower, VO2max is faster")
    func intensityScales() {
        let zones = PaceZones.placeholder   // 1:35/100m swim

        let threshold = zones.pace(for: .pool, intensity: .threshold)
        let recovery  = zones.pace(for: .pool, intensity: .recovery)
        let vo2       = zones.pace(for: .pool, intensity: .vo2max)

        #expect(threshold?.seconds == 95)
        #expect((recovery?.seconds ?? 0) > 95)
        #expect((vo2?.seconds ?? 0) < 95)
    }

    @Test("The bike gets no fabricated pace — it is governed by power")
    func bikeHasNoPace() {
        #expect(PaceZones.placeholder.pace(for: .bike, intensity: .tempo) == nil)
    }
}

@Suite("A run advances only when the athlete or the clock says so")
struct RunTransport {

    @Test("Nothing counts before the run starts")
    func readyIsInert() {
        let run = SessionRun(session: swimSession())

        #expect(run.phase == .ready)
        #expect(run.totalElapsed(at: t0.addingTimeInterval(60)) == .zero)
    }

    @Test("A work step retires itself when its countdown runs out")
    func workAutoAdvances() {
        var run = SessionRun(session: swimSession())
        run.start(at: t0)

        // 400m warm-up at 1:35/100m = 380s.
        run.tick(at: t0.addingTimeInterval(379))
        #expect(run.index == 0)

        run.tick(at: t0.addingTimeInterval(380))
        #expect(run.currentStep?.blockKind == .mainSet)
        #expect(run.results == [.completed])
    }

    @Test("With auto-advance off, only the athlete ends a work step")
    func manualWorkNeedsTheAthlete() {
        var run = SessionRun(session: swimSession(), options: manual)
        run.start(at: t0)

        run.tick(at: t0.addingTimeInterval(3600))

        #expect(run.index == 0)
        #expect(run.currentStep?.blockKind == .warmUp)
    }

    @Test("A rest retires itself even when work does not")
    func restAlwaysAutoAdvances() {
        var run = SessionRun(session: swimSession(), options: manual)
        run.start(at: t0)
        run.complete(at: t0)            // warm-up done → first 100
        run.complete(at: t0)            // rep 1 done → 25s rest

        #expect(run.isResting)

        let events = run.tick(at: t0.addingTimeInterval(25))

        #expect(!run.isResting)
        #expect(run.currentStep?.repIndex == 2)
        #expect(events.count == 1)
        if case .advanced(_, _, let result) = events.first {
            #expect(result == .completed)
        } else {
            Issue.record("expected an advance event")
        }
    }

    @Test("A phone asleep through several steps catches up in one tick")
    func tickCatchesUpAcrossSteps() {
        var session = swimSession()
        session.blocks = [
            SessionBlock(kind: .mainSet, detail: "3 × 1 min", duration: .seconds(180), repeats: 3, restBetweenReps: .seconds(30))
        ]
        var run = SessionRun(session: session)
        run.start(at: t0)

        // 3 × (60s work) + 2 × (30s rest) = 240s — the whole set.
        let events = run.tick(at: t0.addingTimeInterval(240))

        #expect(run.isFinished)
        #expect(events.last == .finished)
        #expect(run.results.allSatisfy { $0 == .completed })
    }

    @Test("Pausing stops the clock; resuming does not backdate it")
    func pauseHoldsTheClock() {
        var run = SessionRun(session: swimSession())
        run.start(at: t0)
        run.pause(at: t0.addingTimeInterval(10))

        // Ten minutes on the deck, still ten seconds swum.
        #expect(run.totalElapsed(at: t0.addingTimeInterval(600)) == .seconds(10))

        run.resume(at: t0.addingTimeInterval(600))
        #expect(run.totalElapsed(at: t0.addingTimeInterval(605)) == .seconds(15))
    }

    @Test("A paused step does not expire underneath the athlete")
    func pausedStepDoesNotAutoAdvance() {
        var run = SessionRun(session: swimSession())
        run.start(at: t0)
        run.pause(at: t0)

        run.tick(at: t0.addingTimeInterval(600))

        #expect(run.index == 0)
    }

    @Test("Stepping back undoes the last result and restarts its clock")
    func stepBackUndoes() {
        var run = SessionRun(session: swimSession())
        run.start(at: t0)
        run.skip(at: t0.addingTimeInterval(30))

        #expect(run.results == [.skipped])

        run.stepBack(at: t0.addingTimeInterval(40))

        #expect(run.index == 0)
        #expect(run.results.isEmpty)
        #expect(run.stepElapsed(at: t0.addingTimeInterval(40)) == .zero)
        // Total elapsed is not rewound — the time was still spent on the deck.
        #expect(run.totalElapsed(at: t0.addingTimeInterval(40)) == .seconds(40))
    }
}

@Suite("The athlete can move the clock they are being held to")
struct TimerAdjustment {

    @Test("Adding time pushes the countdown out and delays the auto-advance")
    func addingTimeDelaysAdvance() {
        var run = SessionRun(session: swimSession())
        run.start(at: t0)

        run.adjust(by: .seconds(15), at: t0)
        #expect(run.currentDuration == .seconds(395))

        // The step that would have retired at 380s is still running.
        run.tick(at: t0.addingTimeInterval(380))
        #expect(run.index == 0)

        run.tick(at: t0.addingTimeInterval(395))
        #expect(run.index == 1)
    }

    @Test("Taking time off a nearly-finished step ends it on the next tick")
    func removingTimeEndsTheStep() {
        var run = SessionRun(session: swimSession())
        run.start(at: t0)

        run.adjust(by: .seconds(-360), at: t0)
        #expect(run.currentDuration == .seconds(20))

        run.tick(at: t0.addingTimeInterval(20))
        #expect(run.index == 1)
    }

    @Test("A countdown never goes negative")
    func neverNegative() {
        var run = SessionRun(session: swimSession())
        run.start(at: t0)

        run.adjust(by: .seconds(-9999), at: t0)

        #expect(run.currentDuration == .zero)
    }

    @Test("An adjustment applies to this step only, not to the rest of the set")
    func adjustmentIsPerStep() {
        var run = SessionRun(session: swimSession())
        run.start(at: t0)
        run.adjust(by: .seconds(60), at: t0)
        run.complete(at: t0)

        // Rep 1 of the main set is untouched at its derived 95s.
        #expect(run.currentDuration == .seconds(95))
    }

    @Test("A step with no clock cannot be adjusted")
    func unclockedStepIsNotAdjustable() {
        var session = swimSession()
        session.targetPace = nil
        var run = SessionRun(session: session)
        run.start(at: t0)

        // Called outside the macro: `#expect` evaluates its expression in a
        // closure, which cannot call a mutating method on a local.
        let adjusted = run.adjust(by: .seconds(15), at: t0)

        #expect(!run.isAdjustable)
        #expect(!adjusted)
    }
}

@Suite("A run reports what happened without calling any of it a failure")
struct RunSummary {

    @Test("Skipped reps are counted as skipped, never as missed")
    func skippedCounted() {
        var run = SessionRun(session: swimSession())
        run.start(at: t0)
        run.complete(at: t0)        // 400 warm-up
        run.complete(at: t0)        // 100 #1
        run.skip(at: t0)            // its rest
        run.skip(at: t0)            // 100 #2

        let summary = run.summary(at: t0)

        #expect(summary.workCompleted == 2)
        #expect(summary.workSkipped == 1)
        #expect(summary.restsSkipped == 1)
        #expect(!summary.isComplete)
    }

    @Test("Distance covered counts completed work only")
    func distanceCovered() {
        var run = SessionRun(session: swimSession())
        run.start(at: t0)
        run.complete(at: t0)        // 400
        run.complete(at: t0)        // 100 → 500 covered
        run.finish(at: t0)

        let summary = run.summary(at: t0)

        #expect(summary.distanceCovered?.value == 500)
        #expect(summary.plannedDistance?.value == 1000)
    }

    @Test("Finishing early leaves unreached steps unrecorded")
    func finishEarlyDoesNotBackfill() {
        var run = SessionRun(session: swimSession())
        run.start(at: t0)
        run.complete(at: t0)
        run.finish(at: t0)

        #expect(run.isFinished)
        #expect(run.results.count == 1)
        #expect(run.summary(at: t0).workSkipped == 0)
    }

    @Test("A session with nothing completed resolves to skipped, not missed")
    func nothingCompletedIsSkipped() {
        var run = SessionRun(session: swimSession())
        run.start(at: t0)
        run.skip(at: t0)
        run.finish(at: t0)

        #expect(run.summary(at: t0).resultingState == .skipped)
    }

    @Test("Completing every step finishes the run")
    func completingEverythingFinishes() {
        var run = SessionRun(session: swimSession())
        run.start(at: t0)
        for _ in run.plan.steps { run.complete(at: t0) }

        #expect(run.isFinished)
        #expect(run.progress == 1)
        #expect(run.summary(at: t0).isComplete)
        #expect(run.summary(at: t0).resultingState == .completed)
    }
}
