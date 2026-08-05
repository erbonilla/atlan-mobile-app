//
//  TrainingPreferences.swift
//  Atlan
//
//  Reads the athlete's stored settings into the value type AtlanCore expects.
//
//  This is the only place `UserDefaults` and `PlanOptions` meet. AtlanCore takes
//  its options as an argument rather than reading storage, which is what keeps
//  the expansion a pure function and lets the plan tests run without touching a
//  defaults database — so the bridge has to live on this side of the line.
//
//  `object(forKey:)` rather than `integer(forKey:)` throughout: the latter
//  returns 0 for a key that was never written, and a 0-second rest read as a
//  deliberate choice is worse than no setting at all.
//

import Foundation
import AtlanCore

enum TrainingPreferences {

    private static var store: UserDefaults { .standard }

    static var swimThresholdSeconds: Int {
        store.object(forKey: AtlanDefaults.swimThreshold) as? Int
            ?? PaceZones.placeholder.swimThreshold.seconds
    }

    static var runThresholdSeconds: Int {
        store.object(forKey: AtlanDefaults.runThreshold) as? Int
            ?? PaceZones.placeholder.runThreshold.seconds
    }

    static var defaultRestSeconds: Int {
        store.object(forKey: AtlanDefaults.defaultRest) as? Int ?? 20
    }

    static var autoAdvanceWork: Bool {
        store.object(forKey: AtlanDefaults.autoAdvanceWork) as? Bool ?? true
    }

    static var usesZones: Bool {
        store.object(forKey: AtlanDefaults.useZones) as? Bool ?? false
    }

    /// The athlete's thresholds, or nil when they have not opted in — in which
    /// case the coach's prescribed pace stands, untouched.
    static var zones: PaceZones? {
        guard usesZones else { return nil }
        return PaceZones(
            swimThreshold: Pace(seconds: swimThresholdSeconds, per: Measurement(value: 100, unit: .meters)),
            runThreshold: Pace(seconds: runThresholdSeconds, per: Measurement(value: 1, unit: .kilometers))
        )
    }

    /// Everything a prescription needs to become a runnable plan.
    static var planOptions: PlanOptions {
        PlanOptions(
            zones: zones,
            defaultRest: .seconds(defaultRestSeconds),
            autoAdvanceWork: autoAdvanceWork
        )
    }
}
