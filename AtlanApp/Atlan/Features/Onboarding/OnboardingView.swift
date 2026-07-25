//
//  OnboardingView.swift
//  Atlan
//
//  ▫️ SCAFFOLD — Phase 2. Four screens, two minutes, no defaults assumed.
//
//  01 Language     — "Choose your language" / "Elige tu idioma".
//                    Equal type weight, equal button shape. NO device-locale
//                    auto-pick, no flag icons, neither pre-highlighted.
//  02 Welcome      — Sage 45 / Hero 55. The only surface where Hero leads.
//                    EN "Built for athletes with lives."
//                    ES "Hecho para quienes entrenan entre todo lo demás."
//                    Different sentence structure, same emotional payload —
//                    that is what parity means.
//  03 Calibration  — 4 questions, 3 options each. "No right answers."
//                    Each answer tunes a real setting.
//  04 Tuned        — inferred settings shown back. No hidden personalization.
//
//  Parity is structural: type tokens, button heights, and spacing are
//  language-invariant. Long ES strings flow to two lines; they never shrink.
//

import SwiftUI
import AtlanDesign

struct OnboardingView: View {
    var body: some View {
        ScaffoldPlaceholder(
            eyebrow: "Onboarding",
            title: "First touch",
            note: "Phase 2. Language → Welcome → Calibration → Tuned."
        )
    }
}
