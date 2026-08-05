//
//  PaceZones.swift
//  AtlanCore
//
//  The athlete's own numbers, so a prescription can be recalculated against
//  them instead of against whatever the coach assumed.
//
//  A session arrives with a target pace attached. That target is the coach's
//  estimate of the athlete's threshold, and estimates go stale — a good block
//  makes the athlete faster, an illness makes them slower, and in both cases
//  every derived figure downstream (the countdown, the send-off, the rest) is
//  wrong until someone edits the plan. Zones let the athlete state their own
//  threshold once and have everything else follow from it.
//
//  ⚠️ The intensity multipliers below are a SIMPLE MODEL, not a validated one.
//  They follow the same rule as `AdaptationEngine`: shipped behind an explicit
//  opt-in, labelled as an estimate, and not treated as physiology until a
//  coaching/sports-science SME has reviewed them. Defaulting them ON would
//  silently overwrite a coach's prescription with arithmetic, which is exactly
//  the failure the case study describes as "the dashboard lied."
//

import Foundation

public struct PaceZones: Codable, Sendable, Equatable {
    /// Threshold pace in the pool, per 100 m.
    public var swimThreshold: Pace
    /// Threshold pace on foot, per kilometre.
    public var runThreshold: Pace

    public init(swimThreshold: Pace, runThreshold: Pace) {
        self.swimThreshold = swimThreshold
        self.runThreshold = runThreshold
    }

    /// Sane starting points, shown as *defaults to edit* rather than as facts
    /// about this athlete: 1:35/100 m and 5:00/km.
    public static let placeholder = PaceZones(
        swimThreshold: Pace(seconds: 95, per: Measurement(value: 100, unit: .meters)),
        runThreshold: Pace(seconds: 300, per: Measurement(value: 1, unit: .kilometers))
    )

    /// The pace this athlete should hold for a given effort.
    ///
    /// Nil where pace is not the right unit of prescription — the bike is
    /// governed by power, and returning a fabricated km split for it would be
    /// worse than returning nothing.
    public func pace(for discipline: Discipline, intensity: Session.Intensity) -> Pace? {
        let base: Pace?
        switch discipline {
        case .pool, .openWater: base = swimThreshold
        case .run:              base = runThreshold
        case .bike, .strength, .rest: base = nil
        }

        guard let base else { return nil }
        let scaled = Double(base.seconds) * intensity.paceMultiplier
        return Pace(seconds: Int(scaled.rounded()), per: base.per)
    }
}

// MARK: - Intensity → pace

public extension Session.Intensity {
    /// Multiplier on threshold pace. Above 1.0 is slower, below is faster —
    /// pace is a duration, so the arithmetic runs the opposite way to power.
    var paceMultiplier: Double {
        switch self {
        case .recovery:  1.25
        case .aerobic:   1.15
        case .tempo:     1.06
        case .threshold: 1.00
        case .vo2max:    0.94
        // Drill work is swum deliberately slowly; the target is the movement,
        // not the clock.
        case .technique: 1.20
        }
    }
}

// MARK: - Pace → duration

public extension Pace {
    /// How long this pace says a distance should take.
    ///
    /// This is what turns "100 m at 1:35/100 m" into a 95-second countdown, and
    /// it is the same arithmetic that turns a send-off into a rest.
    func duration(for distance: Measurement<UnitLength>) -> Duration {
        let units = distance.converted(to: per.unit).value / per.value
        return .seconds(Double(seconds) * units)
    }
}
