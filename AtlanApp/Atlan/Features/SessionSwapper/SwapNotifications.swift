//
//  SwapNotifications.swift
//  Atlan
//
//  The Session Swapper arrives as an INTERACTIVE NOTIFICATION. This is the
//  single biggest thing going native bought: the deep-dive study names
//  "iOS PWA push notifications constrained by Safari" as an accepted cost of the
//  PWA architecture. Here the athlete resolves the disruption from the lock
//  screen without opening the app at all.
//
//  ⚠️ Two details that look cosmetic and are not:
//
//  1. NEITHER action uses `.destructive`. iOS renders destructive actions in
//     red, and "Skip today" is a legitimate outcome, not a failure. Marking it
//     destructive would reintroduce the exact fail-state vocabulary the product
//     is designed against — in the system's own UI, where the design system
//     cannot reach.
//
//  2. NEITHER action uses `.authenticationRequired`. Requiring a passcode to
//     accept a swap would defeat "one-gesture commit" — the whole point is that
//     resolving this costs the athlete almost nothing at 9 PM.
//

import Foundation
import UserNotifications
import AtlanCore

@MainActor
final class SwapNotifications: NSObject {

    static let shared = SwapNotifications()

    // MARK: Identifiers

    private enum ID {
        static let category = "SESSION_SWAP"
        static let accept   = "SESSION_SWAP_ACCEPT"
        static let skip     = "SESSION_SWAP_SKIP"
    }

    /// Set by the app so a lock-screen action can drive the same state the
    /// in-app sheet does. Both paths converge on one handler. The proposal
    /// travels with the outcome so the caller never has to guess which session
    /// a lock-screen action referred to.
    var onOutcome: ((SwapOutcome, AdaptationProposal) -> Void)?

    /// The proposal a delivered notification refers to. In production this is
    /// resolved from the payload against the local store; the scaffold keeps the
    /// last-scheduled proposal in memory.
    private var pending: AdaptationProposal?

    // MARK: Setup

    /// Registers the category. Call at launch, before any notification is
    /// scheduled — a notification whose category is unregistered silently loses
    /// its action buttons and becomes a plain alert.
    func register() {
        let accept = UNNotificationAction(
            identifier: ID.accept,
            title: "Swap it",
            options: []          // deliberately not .destructive, not .authenticationRequired
        )
        let skip = UNNotificationAction(
            identifier: ID.skip,
            title: "Skip today",
            options: []          // a legitimate outcome — never rendered red
        )

        let category = UNNotificationCategory(
            identifier: ID.category,
            actions: [accept, skip],
            intentIdentifiers: [],
            options: []
        )

        let center = UNUserNotificationCenter.current()
        center.setNotificationCategories([category])
        center.delegate = self
    }

    func requestAuthorization() async {
        _ = try? await UNUserNotificationCenter.current()
            .requestAuthorization(options: [.alert, .sound, .badge])
    }

    // MARK: Scheduling

    /// Locked copy, from Phase 2 voice review. Structure is empathy → action →
    /// reassurance, and the Spanish is authored rather than translated: an
    /// earlier literal pass mirrored the English sentence structure and lost the
    /// reassurance beat.
    ///
    /// These live here rather than in a string catalog only because the catalog
    /// does not exist yet; they move to `Strings.xcstrings` with the ES/EN pass.
    static func body(for proposal: AdaptationProposal, spanish: Bool = false) -> String {
        spanish
        ? "La vida pasa así. ¿Cambiamos el set de umbral de las 6 AM de mañana por 30 minutos aeróbicos suaves el miércoles? La semana sigue funcionando."
        : "Life happens. Want to swap tomorrow's 6 AM threshold set for a 30-minute easy aerobic on Wednesday? The week still works."
    }

    func schedule(_ proposal: AdaptationProposal, after seconds: TimeInterval = 5) async {
        pending = proposal

        let content = UNMutableNotificationContent()
        // No title shouting, no emoji, no exclamation. The body carries the voice.
        content.title = "Atlan"
        content.body = Self.body(for: proposal)
        content.categoryIdentifier = ID.category
        content.sound = .default
        content.userInfo = ["proposalID": proposal.id.uuidString]

        let request = UNNotificationRequest(
            identifier: proposal.id.uuidString,
            content: content,
            trigger: UNTimeIntervalNotificationTrigger(timeInterval: seconds, repeats: false)
        )
        try? await UNUserNotificationCenter.current().add(request)
    }
}

// MARK: - Delegate

extension SwapNotifications: UNUserNotificationCenterDelegate {

    /// Show the banner even in the foreground. The disruption is time-sensitive
    /// and the athlete may well be looking at the app when it lands.
    nonisolated func userNotificationCenter(
        _ center: UNUserNotificationCenter,
        willPresent notification: UNNotification
    ) async -> UNNotificationPresentationOptions {
        [.banner, .sound]
    }

    nonisolated func userNotificationCenter(
        _ center: UNUserNotificationCenter,
        didReceive response: UNNotificationResponse
    ) async {
        // UNNotificationResponse is not Sendable, so only the identifier — a
        // String — crosses into the MainActor. Capturing `response` itself is a
        // data race under Swift 6 strict concurrency.
        let action = response.actionIdentifier

        await MainActor.run {
            guard let proposal = pending else { return }
            switch action {
            case ID.accept:
                onOutcome?(.accepted(proposal.alternative), proposal)
            case ID.skip:
                // Recorded exactly like an acceptance: an outcome, not an error.
                onOutcome?(.skipped, proposal)
            case UNNotificationDefaultActionIdentifier:
                // Tapped the body rather than an action — open the full sheet so
                // the athlete can see what is being proposed before committing.
                onOutcome?(.deferred(proposal), proposal)
            default:
                break
            }
        }
    }
}
