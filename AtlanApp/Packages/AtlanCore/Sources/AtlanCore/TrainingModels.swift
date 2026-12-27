//
//  TrainingModels.swift
//  AtlanCore
//
//  Domain models. Deliberately free of any UI framework so the adaptation logic
//  can be property-tested without a simulator.
//
//  The vocabulary here encodes a product rule: there is no `missed` state.
//  A session is planned, completed, swapped, or skipped — and skipped is a
//  legitimate outcome, not a failure. "Disruption is a planning input, not a
//  failure event."
//

import Foundation

// MARK: - Discipline

public enum Discipline: String, Codable, Sendable, CaseIterable {
    case pool, openWater, run, bike, strength, rest

    public var displayKey: String { "discipline.\(rawValue)" }
}

// MARK: - Session

public struct Session: Identifiable, Codable, Sendable, Equatable, Hashable {
    public let id: UUID
    public var date: Date
    public var discipline: Discipline
    public var title: String
    /// Meters for swim/run/bike; nil for strength and rest.
    public var distance: Measurement<UnitLength>?
    public var estimatedDuration: Duration
    public var intensity: Intensity
    public var blocks: [SessionBlock]
    public var targetPace: Pace?
    public var sendOff: Duration?
    public var state: State
    /// Key into the "Why" content bundle. Every prescription can explain itself.
    public var rationaleKey: String?
    /// Set when this is a class on the club's timetable.
    public var clubClass: ClassSlot?
    /// What the athlete did, once a run has ended. Nil when nothing measured
    /// it, as with a club class.
    public var outcome: SessionOutcome?

    public enum Intensity: String, Codable, Sendable {
        case recovery, aerobic, tempo, threshold, vo2max, technique
    }

    /// Note the absence of a `missed` case. That is the product thesis in the
    /// type system: the plan absorbs disruption, it does not mark it.
    public enum State: String, Codable, Sendable {
        case planned
        case inProgress
        case completed
        /// Replaced by a lower-cost alternative via the Session Swapper.
        case swapped
        /// The athlete chose to skip. A legitimate outcome — never rendered red.
        case skipped
    }

    public init(
        id: UUID = UUID(),
        date: Date,
        discipline: Discipline,
        title: String,
        distance: Measurement<UnitLength>? = nil,
        estimatedDuration: Duration,
        intensity: Intensity,
        blocks: [SessionBlock] = [],
        targetPace: Pace? = nil,
        sendOff: Duration? = nil,
        state: State = .planned,
        rationaleKey: String? = nil,
        clubClass: ClassSlot? = nil
    ) {
        self.id = id
        self.date = date
        self.discipline = discipline
        self.title = title
        self.distance = distance
        self.estimatedDuration = estimatedDuration
        self.intensity = intensity
        self.blocks = blocks
        self.targetPace = targetPace
        self.sendOff = sendOff
        self.state = state
        self.rationaleKey = rationaleKey
        self.clubClass = clubClass
    }
}

/// The measured part of a finished session, as opposed to what was planned.
public struct SessionOutcome: Codable, Sendable, Equatable, Hashable {
    /// Nil when the workout gave no way to tell how far the athlete got.
    public var distance: Measurement<UnitLength>?
    public var elapsed: Duration

    public init(distance: Measurement<UnitLength>?, elapsed: Duration) {
        self.distance = distance
        self.elapsed = elapsed
    }
}

public extension Session {
    /// Distance to count in a record. The planned figure stands in only when
    /// the session was completed without being measured.
    var completedDistance: Measurement<UnitLength>? {
        guard state == .completed else { return nil }
        if let outcome { return outcome.distance }
        return distance
    }

    var completedDuration: Duration {
        guard state == .completed else { return .zero }
        return outcome?.elapsed ?? estimatedDuration
    }
}

public struct SessionBlock: Identifiable, Codable, Sendable, Equatable, Hashable {
    public let id: UUID
    public var kind: Kind
    public var detail: String
    /// The total across every repeat — "4 × 100m" is 400m with `repeats: 4`.
    public var distance: Measurement<UnitLength>?
    public var duration: Duration?
    public var repeats: Int?
    /// Recovery between repeats, when the coach prescribed one outright.
    /// Left nil, `Session.plan` derives it from the send-off instead.
    public var restBetweenReps: Duration?

    public enum Kind: String, Codable, Sendable {
        case warmUp, mainSet, coolDown, drill
    }

    public init(
        id: UUID = UUID(),
        kind: Kind,
        detail: String,
        distance: Measurement<UnitLength>? = nil,
        duration: Duration? = nil,
        repeats: Int? = nil,
        restBetweenReps: Duration? = nil
    ) {
        self.id = id
        self.kind = kind
        self.detail = detail
        self.distance = distance
        self.duration = duration
        self.repeats = repeats
        self.restBetweenReps = restBetweenReps
    }
}

/// Time per 100m (swim) or per km (run). Rendered in Roboto Mono, tabular.
public struct Pace: Codable, Sendable, Equatable, Hashable {
    public var seconds: Int
    public var per: Measurement<UnitLength>

    public init(seconds: Int, per: Measurement<UnitLength>) {
        self.seconds = seconds
        self.per = per
    }

    public var formatted: String {
        String(format: "%d:%02d", seconds / 60, seconds % 60)
    }
}

// MARK: - Week

public struct TrainingWeek: Identifiable, Codable, Sendable, Equatable {
    public let id: UUID
    public var startDate: Date
    public var sessions: [Session]
    public var blockIndex: Int
    public var blockTotal: Int

    public init(
        id: UUID = UUID(),
        startDate: Date,
        sessions: [Session],
        blockIndex: Int,
        blockTotal: Int
    ) {
        self.id = id
        self.startDate = startDate
        self.sessions = sessions
        self.blockIndex = blockIndex
        self.blockTotal = blockTotal
    }

    /// Adherence Consistency Index input: completed ÷ planned, where a swapped
    /// session counts as completed. Swapping is adherence, not attrition — that
    /// distinction is the whole point of the Session Swapper.
    public var completionRate: Double {
        let counted = sessions.filter { $0.discipline != .rest }
        guard !counted.isEmpty else { return 1 }
        let done = counted.filter { $0.state == .completed || $0.state == .swapped }
        return Double(done.count) / Double(counted.count)
    }
}

// MARK: - Dashboard state

/// The three metric chips on Today. Each reports *meaning*, not inputs — the
/// underlying numbers live behind the "i". Five interpretable numbers became
/// one summary state.
public struct MetricSummary: Identifiable, Sendable, Equatable {
    public let id: Kind
    public var state: String
    public var detail: String
    public var rationaleKey: String

    public enum Kind: String, Sendable, CaseIterable, Identifiable {
        case load, consistency, recovery
        public var id: String { rawValue }
    }

    public init(id: Kind, state: String, detail: String, rationaleKey: String) {
        self.id = id
        self.state = state
        self.detail = detail
        self.rationaleKey = rationaleKey
    }
}


// MARK: - Formatting
//
// Endurance sport is metric, everywhere, always. The default
// `.formatted(.measurement(...))` localizes to the device region — on a US
// simulator a 1,000 m swim rendered as "3,281 ft", which is not a unit any
// pool in the world is marked in. Distances are therefore formatted with
// `usage: .asProvided`, which keeps the unit the value was authored in.

public extension Duration {
    /// Seconds as a `TimeInterval`, for the places that must hand a duration to
    /// a `Date` — chiefly `SessionRun`, which does its arithmetic against the
    /// wall clock.
    var atlanSeconds: TimeInterval {
        let parts = components
        return TimeInterval(parts.seconds) + TimeInterval(parts.attoseconds) * 1e-18
    }

    /// `m:ss`, or `h:mm:ss` past the hour. Tabular digits are the caller's job.
    var atlanClock: String {
        let total = Int(atlanSeconds.rounded())
        let (h, m, s) = (total / 3600, (total % 3600) / 60, total % 60)
        return h > 0
            ? String(format: "%d:%02d:%02d", h, m, s)
            : String(format: "%d:%02d", m, s)
    }
}

public extension Measurement where UnitType == UnitLength {
    /// Distance as the athlete reads it on the pace clock. Never region-converted.
    var atlanFormatted: String {
        formatted(
            .measurement(width: .abbreviated, usage: .asProvided)
                .locale(Locale(identifier: "en_US_POSIX"))
        )
    }
}
