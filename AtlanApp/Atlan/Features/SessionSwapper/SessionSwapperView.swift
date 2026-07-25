//
//  SessionSwapperView.swift
//  Atlan
//
//  Voice ratio: Sage 60 / Hero 40 — the one deliberate override.
//  ▫️ SCAFFOLD — Phase 3. Needs the notification service extension.
//
//  This is the product. It arrives as an INTERACTIVE NOTIFICATION: the
//  disruption reaches the user before the app does. Retiring the PWA's
//  named iOS push constraint is the single biggest native win.
//
//  Copy structure is locked — empathy, action, reassurance, in that order:
//
//    EN  "Life happens. Want to swap tomorrow's 6 AM threshold set for a
//         30-minute easy aerobic on Wednesday? The week still works."
//    ES  "La vida pasa así. ¿Cambiamos el set de umbral de las 6 AM de mañana
//         por 30 minutos aeróbicos suaves el miércoles? La semana sigue
//         funcionando."
//
//  The Spanish is authored, not translated — an earlier literal pass mirrored
//  the English sentence structure and lost the reassurance beat.
//
//  Behavior:
//   · One gesture commits. Swipe to accept, or tap "Skip today."
//   · BOTH outcomes are legitimate. Neither is a failure state.
//   · The week rebalances silently. No math on the surface; depth on demand.
//   · No red, no [MISSED] pill, no "1 day behind plan."
//

import SwiftUI
import AtlanDesign
import AtlanCore

struct SessionSwapperView: View {
    let proposal: AdaptationProposal
    var onOutcome: (SwapOutcome) -> Void

    var body: some View {
        ScaffoldPlaceholder(
            eyebrow: "Session Swapper",
            title: "Life happens",
            note: "Phase 3. Interactive notification, one-gesture commit, silent recalc."
        )
    }
}
