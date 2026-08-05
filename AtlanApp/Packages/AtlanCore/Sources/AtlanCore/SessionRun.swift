//
//  SessionRun.swift
//  AtlanCore
//
//  The state machine behind a session in progress. Pure value type, no timers,
//  no UI framework — the executing surface supplies "now" and this decides what
//  that means.
//
//  Two rules shape the design:
//
//  1. TIME IS WALL-CLOCK, NOT TICKS. A phone in a waterproof pouch gets
//     suspended, and a run that counted animation frames would lose the minute
//     it spent asleep. Elapsed time is always `now − resumedAt + accumulated`,
//     so a backgrounded rest still ends on time.
//
//  2. SKIPPING IS AN OUTCOME, NOT A FAILURE. `StepResult` has `.completed` and
//     `.skipped` and nothing else — the same vocabulary as `Session.State`,
//     which deliberately has no `missed`. A skipped rep is recorded, counted,
//     and reported without a red state anywhere in the chain.
//

import Foundation

// MARK: - Run

public struct SessionRun: Sendable, Equatable {

    /// Where the run is, as distinct from where the athlete is in the plan.
    public enum Phase: String, Sendable {
        case ready       // built, not started — nothing is counting
        case running
        case paused
        case finished
    }

    public enum StepResult: String, Sendable, Equatable {
        case completed
        /// Deliberately passed over. Legitimate, never rendered as a failure.
        case skipped
    }

    /// Something the surface may want to react to that it did not itself
    /// trigger — i.e. an auto-advance. Returned from `tick`, so haptics and
    /// announcements have a single source.
    public enum Event: Sendable, Equatable {
        case advanced(to: SessionStep, from: SessionStep, result: StepResult)
        case finished
    }

    public let plan: SessionPlan
    public private(set) var phase: Phase
    /// Index into `plan.steps`. Equals `steps.count` once finished.
    public private(set) var index: Int
    /// One entry per step already left behind, in order.
    public private(set) var results: [StepResult]

    /// Per-step countdown edits, by step index. The plan stays the
    /// prescription; this is what the athlete did to it today.
    private var durationOverrides: [Int: Duration]

    // Clock state. `resumedAt` is nil whenever nothing is counting.
    private var resumedAt: Date?
    private var stepAccumulated: Duration
    private var totalAccumulated: Duration

    public init(plan: SessionPlan) {
        self.plan = plan
        self.phase = .ready
        self.index = 0
        self.results = []
        self.durationOverrides = [:]
        self.resumedAt = nil
        self.stepAccumulated = .zero
        self.totalAccumulated = .zero
    }

    public init(session: Session, options: PlanOptions = .default) {
        self.init(plan: session.plan(options))
    }

    // MARK: Position

    public var currentStep: SessionStep? {
        plan.steps.indices.contains(index) ? plan.steps[index] : nil
    }

    public var nextStep: SessionStep? {
        plan.steps.indices.contains(index + 1) ? plan.steps[index + 1] : nil
    }

    public var isResting: Bool { currentStep?.kind == .rest }

    public var isFinished: Bool { phase == .finished }

    /// Work steps only, so a rest never reads as progress.
    public var workStepsCompleted: Int {
        zip(plan.steps, results).filter { $0.0.kind == .work && $0.1 == .completed }.count
    }

    public var workStepsTotal: Int { plan.workSteps.count }

    /// 0...1 across the whole plan, rests included — it drives a bar, not a
    /// score.
    public var progress: Double {
        guard !plan.steps.isEmpty else { return 1 }
        return min(Double(index) / Double(plan.steps.count), 1)
    }

    // MARK: Clock

    public func stepElapsed(at now: Date) -> Duration {
        stepAccumulated + running(since: resumedAt, to: now)
    }

    public func totalElapsed(at now: Date) -> Duration {
        totalAccumulated + running(since: resumedAt, to: now)
    }

    /// The countdown for a step, including anything the athlete added or took
    /// off it today.
    public func duration(at index: Int) -> Duration? {
        guard plan.steps.indices.contains(index) else { return nil }
        return durationOverrides[index] ?? plan.steps[index].duration
    }

    /// The current step's countdown.
    public var currentDuration: Duration? { duration(at: index) }

    /// Time left on a timed step. Nil when the step has no clock, so a step
    /// with nothing to derive one from never renders a countdown it invented.
    public func remaining(at now: Date) -> Duration? {
        guard let target = currentDuration else { return nil }
        let left = target - stepElapsed(at: now)
        return left > .zero ? left : .zero
    }

    /// Adds to — or takes off — the current step's clock.
    ///
    /// The athlete is behind the target and wants the rep, or is ahead and
    /// wants the rest to end. This is the release valve on auto-advance: a
    /// countdown that retires a rep the athlete is still swimming is only
    /// acceptable because they can push it out from the wall.
    ///
    /// Floors at zero rather than at the elapsed time, so taking time off a
    /// step that is nearly done simply ends it.
    @discardableResult
    public mutating func adjust(by delta: Duration, at now: Date = .now) -> Bool {
        guard let current = currentDuration, phase != .finished else { return false }
        let adjusted = current + delta
        durationOverrides[index] = adjusted > .zero ? adjusted : .zero
        return true
    }

    /// Whether the current step can be adjusted at all — false for the steps
    /// that have no clock to move.
    public var isAdjustable: Bool { currentDuration != nil && phase != .finished }

    private func running(since start: Date?, to now: Date) -> Duration {
        guard let start, phase == .running else { return .zero }
        return .seconds(max(now.timeIntervalSince(start), 0))
    }

    // MARK: Transport

    public mutating func start(at now: Date = .now) {
        guard phase == .ready else { return }
        guard !plan.steps.isEmpty else { phase = .finished; return }
        phase = .running
        resumedAt = now
    }

    public mutating func pause(at now: Date = .now) {
        guard phase == .running else { return }
        fold(at: now)
        phase = .paused
    }

    public mutating func resume(at now: Date = .now) {
        guard phase == .paused else { return }
        phase = .running
        resumedAt = now
    }

    public mutating func togglePause(at now: Date = .now) {
        phase == .paused ? resume(at: now) : pause(at: now)
    }

    // MARK: Advancing

    /// The athlete touched the wall.
    public mutating func complete(at now: Date = .now) {
        advance(.completed, at: now)
    }

    /// The athlete passed on this one — a rep their shoulder didn't want, or a
    /// rest they didn't need. Recorded exactly like a completion, then read
    /// differently in the summary.
    public mutating func skip(at now: Date = .now) {
        advance(.skipped, at: now)
    }

    /// Steps back one step, discarding its result. Mis-swipes happen with wet
    /// hands; the alternative to an undo is an athlete fighting the app
    /// mid-set.
    public mutating func stepBack(at now: Date = .now) {
        guard index > 0 else { return }
        fold(at: now)
        index -= 1
        results.removeLast()
        stepAccumulated = .zero
        if phase == .finished { phase = .paused }
        if phase == .running { resumedAt = now }
    }

    /// Ends the session where it stands. Everything not reached is left
    /// unrecorded rather than back-filled as skipped — the athlete stopped, they
    /// didn't decline eight individual reps.
    public mutating func finish(at now: Date = .now) {
        guard phase != .finished else { return }
        fold(at: now)
        phase = .finished
        resumedAt = nil
    }

    private mutating func advance(_ result: StepResult, at now: Date) {
        guard phase == .running || phase == .paused, index < plan.steps.count else { return }
        fold(at: now)
        results.append(result)
        index += 1
        stepAccumulated = .zero

        if index >= plan.steps.count {
            phase = .finished
            resumedAt = nil
        } else if phase == .running {
            resumedAt = now
        }
    }

    /// Moves elapsed time out of the live clock and into the accumulators.
    private mutating func fold(at now: Date) {
        let elapsed = running(since: resumedAt, to: now)
        stepAccumulated += elapsed
        totalAccumulated += elapsed
        resumedAt = nil
    }

    // MARK: Tick

    /// Called by the surface on a display timer. The only thing it can do is
    /// retire steps that time out on their own — rests, and efforts prescribed
    /// in minutes rather than metres.
    @discardableResult
    public mutating func tick(at now: Date = .now) -> [Event] {
        var events: [Event] = []

        // A loop, not an `if`: a suspended phone that wakes four minutes later
        // may have run through several timed steps in one jump.
        while phase == .running,
              let step = currentStep,
              retiresOnItsOwn(step),
              let target = currentDuration,
              stepElapsed(at: now) >= target {

            // The step retired the instant its target elapsed, not the instant
            // the surface got around to ticking. Advancing at `now` would
            // silently donate the overshoot to nobody, and a 25-second rest
            // that woke up 90 seconds late would restart the next rep's clock
            // from zero rather than carrying the extra 65 seconds forward.
            let overshoot = stepElapsed(at: now) - target
            let deadline = now.addingTimeInterval(-overshoot.atlanSeconds)

            advance(.completed, at: deadline)
            if let landed = currentStep {
                events.append(.advanced(to: landed, from: step, result: .completed))
            } else {
                events.append(.finished)
                break
            }
        }

        return events
    }

    /// A rest always ends on its own — a rest that needs a tap is a rest the
    /// athlete overruns while adjusting goggles. A work step does too, unless
    /// the athlete has turned that off, in which case only they say when the
    /// wall was touched.
    private func retiresOnItsOwn(_ step: SessionStep) -> Bool {
        step.kind == .rest || plan.autoAdvancesWork
    }

    // MARK: Summary

    public func summary(at now: Date = .now) -> SessionRunSummary {
        let reached = Array(zip(plan.steps, results))
        let work = reached.filter { $0.0.kind == .work }

        let distances = work
            .filter { $0.1 == .completed }
            .compactMap { $0.0.distance }

        let covered: Measurement<UnitLength>? = distances.first.map { first in
            distances.dropFirst().reduce(first) { $0 + $1.converted(to: first.unit) }
        }

        return SessionRunSummary(
            elapsed: totalElapsed(at: now),
            distanceCovered: covered,
            plannedDistance: plan.plannedDistance,
            workCompleted: work.filter { $0.1 == .completed }.count,
            workSkipped: work.filter { $0.1 == .skipped }.count,
            workPlanned: plan.workSteps.count,
            restsSkipped: reached.filter { $0.0.kind == .rest && $0.1 == .skipped }.count
        )
    }
}

// MARK: - Summary

/// What happened, stated without judgement. There is no adherence percentage
/// here and no streak: the numbers are the athlete's, and the week absorbs the
/// difference elsewhere.
public struct SessionRunSummary: Sendable, Equatable {
    public let elapsed: Duration
    public let distanceCovered: Measurement<UnitLength>?
    public let plannedDistance: Measurement<UnitLength>?
    public let workCompleted: Int
    public let workSkipped: Int
    public let workPlanned: Int
    public let restsSkipped: Int

    /// Every prescribed effort was completed. Note that this is a fact about
    /// the plan, not a verdict on the athlete — a partial session is still a
    /// session, and the copy that reads this must say so.
    public var isComplete: Bool { workCompleted == workPlanned }

    /// The state the session should carry once the run ends. A session the
    /// athlete stood on the deck for is never left `planned`, and `missed`
    /// does not exist to fall back to.
    public var resultingState: Session.State {
        workCompleted == 0 ? .skipped : .completed
    }
}
