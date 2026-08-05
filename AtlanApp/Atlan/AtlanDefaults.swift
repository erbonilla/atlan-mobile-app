//
//  AtlanDefaults.swift
//  Atlan
//
//  `UserDefaults` keys, in one place so a typo in a string literal cannot
//  silently create a second, empty setting.
//
//  Everything here is a *preference*. Training data does not live in
//  UserDefaults — that is SwiftData's job in Phase 2 — and nothing here is
//  read before onboarding sets it.
//

import Foundation

enum AtlanDefaults {
    /// Set by the last step of onboarding. Gates the whole app.
    static let onboardingCompleted = "atlan.onboarding.completed"
    /// `AtlanLanguage.rawValue`. Chosen explicitly on step 01 — never inferred
    /// from `Locale.current`, which is an IP address's opinion, not the
    /// athlete's.
    static let language = "atlan.language"

    // Notifications. Each is a separate switch because they are separate
    // intrusions: a reminder is scheduled, a swap proposal is a reaction to
    // disruption, and a coach reply is another human waiting.
    static let notifyReminders = "atlan.notify.reminders"
    static let notifySwaps     = "atlan.notify.swaps"
    static let notifyCoach     = "atlan.notify.coach"

    /// Opt-in, default off, and off means off. The case study's position is that
    /// depth is offered rather than extracted.
    static let shareTrainingData = "atlan.privacy.shareTrainingData"

    // Pace zones. Opt-in for the same reason the adaptation engine is a stub:
    // recalculating a coach's prescription from the athlete's own threshold is
    // a physiological claim, and it is not made unless the athlete asks for it.
    static let useZones       = "atlan.zones.enabled"
    /// Seconds per 100 m.
    static let swimThreshold  = "atlan.zones.swimThresholdSeconds"
    /// Seconds per kilometre.
    static let runThreshold   = "atlan.zones.runThresholdSeconds"

    // Timing.
    static let defaultRest     = "atlan.timing.defaultRestSeconds"
    static let autoAdvanceWork = "atlan.timing.autoAdvanceWork"
}
