//
//  SessionPlan.swift
//  AtlanCore
//
//  A prescription flattened into the steps an athlete actually performs.
//
//  `Session.blocks` is how a coach writes a workout — "4 × 100m at threshold"
//  is one row. It is not how the workout is executed: that same row is four
//  efforts with three rests between them, and Wet Mode has to know which of the
//  eight it is showing. `SessionPlan` performs that expansion once, up front, so
//  the executing surface never does arithmetic mid-set.
//
//  EVERY STEP IS A COUNTDOWN. A distance rep is a duration too — "100 m at
//  1:35/100 m" is 95 seconds — and the clock is what the athlete is actually
//  racing on the pool deck. Distance is still carried, and still shown, but it
//  is the label on the effort rather than the thing being counted. A step with
//  no derivable duration (no pace, no prescribed time) keeps no clock at all
//  and waits for the athlete, which is honest: a countdown invented from
//  nothing would be a stopwatch pretending to be a target.
//
//  Presentation-free by the same rule as the rest of AtlanCore: a step exposes
//  its block kind and rep position, never a display string.
//

import Foundation

// MARK: - Options

/// Athlete-level settings that change how a prescription expands. Passed in
/// rather than read from storage, so the expansion stays a pure function and
/// the tests never touch `UserDefaults`.
public struct PlanOptions: Sendable, Equatable {
    /// The athlete's own thresholds. Nil means use the pace the coach attached
    /// to the session — the default, and deliberately so.
    public var zones: PaceZones?
    /// Rest between repeats when neither the block nor the send-off says.
    public var defaultRest: Duration
    /// Whether a work step retires itself when its countdown reaches zero.
    /// Off returns the surface to "the athlete says when the wall was touched".
    public var autoAdvanceWork: Bool

    public init(
        zones: PaceZones? = nil,
        defaultRest: Duration = .seconds(20),
        autoAdvanceWork: Bool = true
    ) {
        self.zones = zones
        self.defaultRest = defaultRest
        self.autoAdvanceWork = autoAdvanceWork
    }

    public static let `default` = PlanOptions()
}

// MARK: - Step

/// One thing the athlete does: an effort, or the rest that follows it.
public struct SessionStep: Identifiable, Codable, Sendable, Equatable, Hashable {
    public let id: UUID
    public var kind: Kind
    /// The block this step was expanded from, so a run can be folded back into
    /// the prescription it came from.
    public var blockID: UUID
    public var blockKind: SessionBlock.Kind
    /// The coach's own words for the parent block, carried through unedited.
    public var detail: String
    /// The countdown. Nil only when nothing in the prescription implies one.
    public var duration: Duration?
    /// What the effort covers. Nil for rests and for time-only work.
    public var distance: Measurement<UnitLength>?
    /// The pace the duration was derived from, so the surface can show the
    /// athlete what they are being held to rather than just a number falling.
    public var targetPace: Pace?
    /// 1-based position within the parent block's repeats, when it has any.
    public var repIndex: Int?
    public var repTotal: Int?

    public enum Kind: String, Codable, Sendable {
        case work
        /// Recovery between efforts. A first-class step — not dead time between
        /// the real ones — because skipping it is a decision worth recording.
        case rest
    }

    /// Whether this step has a clock at all.
    public var isTimed: Bool { duration != nil }

    public init(
        id: UUID = UUID(),
        kind: Kind,
        blockID: UUID,
        blockKind: SessionBlock.Kind,
        detail: String,
        duration: Duration? = nil,
        distance: Measurement<UnitLength>? = nil,
        targetPace: Pace? = nil,
        repIndex: Int? = nil,
        repTotal: Int? = nil
    ) {
        self.id = id
        self.kind = kind
        self.blockID = blockID
        self.blockKind = blockKind
        self.detail = detail
        self.duration = duration
        self.distance = distance
        self.targetPace = targetPace
        self.repIndex = repIndex
        self.repTotal = repTotal
    }
}

// MARK: - Plan

public struct SessionPlan: Sendable, Equatable {
    public let sessionID: UUID
    public let steps: [SessionStep]
    /// Carried from `PlanOptions` so the run does not need the options too.
    public let autoAdvancesWork: Bool

    public init(sessionID: UUID, steps: [SessionStep], autoAdvancesWork: Bool = true) {
        self.sessionID = sessionID
        self.steps = steps
        self.autoAdvancesWork = autoAdvancesWork
    }

    /// Work steps only. Rest is not something the athlete "gets through".
    public var workSteps: [SessionStep] { steps.filter { $0.kind == .work } }

    /// Sum of every work step's distance, in the unit the session was authored
    /// in. Endurance sport is metric everywhere — see `atlanFormatted`.
    public var plannedDistance: Measurement<UnitLength>? {
        let distances = workSteps.compactMap(\.distance)
        guard let first = distances.first else { return nil }
        return distances.dropFirst().reduce(first) { total, next in
            total + next.converted(to: first.unit)
        }
    }

    /// Everything the plan expects to take, rests included.
    public var plannedDuration: Duration {
        steps.compactMap(\.duration).reduce(.zero, +)
    }
}

// MARK: - Expansion

public extension Session {

    /// Expands the prescription into executable steps.
    ///
    /// A block carries the *total* for its repeats — "4 × 100m" is stored as
    /// 400m with `repeats: 4` — so per-rep figures are the block total divided
    /// by the rep count. Rest is inserted between reps and never after the last
    /// one: the next block or the end of the session is the rest.
    func plan(_ options: PlanOptions = .default) -> SessionPlan {
        var steps: [SessionStep] = []
        let pace = effectivePace(with: options.zones)

        for block in blocks {
            let reps = max(block.repeats ?? 1, 1)
            let distance = block.distance.map {
                Measurement(value: $0.value / Double(reps), unit: $0.unit)
            }
            let work = workDuration(for: block, reps: reps, distance: distance, pace: pace)
            let rest = restBetweenReps(for: block, work: work, options: options)

            for rep in 1...reps {
                steps.append(
                    SessionStep(
                        kind: .work,
                        blockID: block.id,
                        blockKind: block.kind,
                        detail: block.detail,
                        duration: work,
                        distance: distance,
                        targetPace: distance == nil ? nil : pace,
                        repIndex: reps > 1 ? rep : nil,
                        repTotal: reps > 1 ? reps : nil
                    )
                )

                if rep < reps, let rest, rest > .zero {
                    steps.append(
                        SessionStep(
                            kind: .rest,
                            blockID: block.id,
                            blockKind: block.kind,
                            detail: block.detail,
                            duration: rest,
                            repIndex: rep,
                            repTotal: reps
                        )
                    )
                }
            }
        }

        return SessionPlan(
            sessionID: id,
            steps: steps,
            autoAdvancesWork: options.autoAdvanceWork
        )
    }

    /// Convenience for callers with no athlete settings to apply.
    var plan: SessionPlan { plan(.default) }

    /// The pace this session is actually held to. The athlete's own zones win
    /// when they have opted into them; otherwise the coach's figure stands.
    func effectivePace(with zones: PaceZones?) -> Pace? {
        zones?.pace(for: discipline, intensity: intensity) ?? targetPace
    }

    // MARK: Derivation

    /// A prescribed duration wins. Failing that, distance and pace imply one —
    /// which is what gives a "100 m" rep a clock.
    private func workDuration(
        for block: SessionBlock,
        reps: Int,
        distance: Measurement<UnitLength>?,
        pace: Pace?
    ) -> Duration? {
        if let duration = block.duration { return duration / reps }
        guard let distance, let pace else { return nil }
        return pace.duration(for: distance)
    }

    /// Explicit rest wins. Failing that, rest is derived from the send-off,
    /// which is what a swim set is actually written against: send-off is the
    /// cycle time, so rest is whatever is left of it after the effort. A
    /// 1:35/100 m effort on a 2:00 send-off is a 25-second rest.
    ///
    /// The fallback is the athlete's default rest rather than nothing, so a
    /// repeated block always breathes somewhere — but only for repeated blocks,
    /// because a single warm-up needs no rest appended to it.
    private func restBetweenReps(
        for block: SessionBlock,
        work: Duration?,
        options: PlanOptions
    ) -> Duration? {
        if let explicit = block.restBetweenReps { return explicit }
        guard let reps = block.repeats, reps > 1 else { return nil }

        if let sendOff, let work {
            let remainder = sendOff - work
            // A send-off the effort does not fit inside is a prescription
            // error. Falling through to the default rest beats inventing a
            // negative one, and beats silently giving the athlete none.
            if remainder > .zero { return remainder }
        }

        return options.defaultRest
    }
}
