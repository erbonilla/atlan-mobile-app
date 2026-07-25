//
//  OnboardingCopy.swift
//  Atlan
//
//  Bilingual copy, authored in pairs.
//
//  "Spanish is not a translation of English. It's the same product, built
//  twice." Every string here is a pair rather than a base plus a translation,
//  because the two are written to carry the same *posture*, not the same words:
//
//      EN  "Built for athletes with lives."
//      ES  "Hecho para quienes entrenan entre todo lo demás."
//
//  A literal rendering — "Hecho para atletas con vidas" — is grammatical and
//  wrong. It loses the beat. The pair type makes that authorship visible instead
//  of hiding it behind a lookup key.
//
//  ⚠️ These move to `Strings.xcstrings` when localization lands. They are here
//  only because the catalog does not exist yet, and the flow needs to be
//  demonstrable before it can be reviewed. The Spanish still needs a native ES
//  copy editor — the case study names that as an open gap.
//

import Foundation

// MARK: - Language

/// Language is a first-class choice, never inferred. There is deliberately no
/// `.system` case and no initializer that reads `Locale.current`: an IP or
/// locale guess would make the choice a default, which is the thing the design
/// explicitly refuses.
enum AtlanLanguage: String, CaseIterable, Identifiable, Sendable {
    case english = "en"
    case spanish = "es"

    var id: String { rawValue }

    /// Each language names itself, in itself. Never "Spanish" in an English list.
    var endonym: String {
        switch self {
        case .english: "English"
        case .spanish: "Español"
        }
    }
}

// MARK: - Pair

/// A string that exists in both languages or not at all.
struct Bilingual: Sendable, Equatable {
    let en: String
    let es: String

    init(_ en: String, _ es: String) {
        self.en = en
        self.es = es
    }

    func callAsFunction(_ language: AtlanLanguage) -> String {
        switch language {
        case .english: en
        case .spanish: es
        }
    }
}

// MARK: - Copy

enum OnboardingCopy {

    // Step 01 — Language. Both prompts show at once, in both languages, because
    // the user has not chosen one yet and the screen cannot presume.
    static let choosePromptEN = "Choose your language"
    static let choosePromptES = "Elige tu idioma"

    // Step 02 — Welcome. Voice 45 Sage / 55 Hero: the only surface where Hero
    // leads, and only until the second sentence.
    static let welcomeEyebrow = Bilingual("Welcome", "Bienvenida")
    static let welcomeTitle = Bilingual(
        "Built for athletes with lives.",
        "Hecho para quienes entrenan entre todo lo demás."
    )
    static let welcomeBody = Bilingual(
        "Atlan adapts the plan around your week — not the other way around. Before we start, a few short questions to tune the app to how you actually train.",
        "Atlan adapta el plan a tu semana — no al revés. Antes de empezar, unas preguntas cortas para afinarla a tu manera de entrenar."
    )
    static let welcomeCTA = Bilingual("Begin", "Comenzar")

    // Step 03 — Calibration. Voice returns to 70/30.
    static let calibrationTitle = Bilingual(
        "A few short questions",
        "Unas preguntas cortas"
    )
    static let calibrationSubtitle = Bilingual(
        "No right answers. Just calibration.",
        "No hay respuestas correctas. Es solo calibración."
    )
    static let continueCTA = Bilingual("Continue", "Continuar")

    /// Four questions, three options each. No scoring, no good-athlete framing —
    /// each answer tunes a real setting rather than producing a grade.
    static let questions: [Question] = [
        Question(
            prompt: Bilingual(
                "What pulls you to training most weeks?",
                "¿Qué te lleva a entrenar la mayoría de las semanas?"
            ),
            options: [
                Bilingual("The space it gives me from work", "El espacio que me da del trabajo"),
                Bilingual("The pursuit of getting better", "La búsqueda de mejorar"),
                Bilingual("The structure for my week", "La estructura que le da a mi semana"),
            ],
            tunes: Bilingual("Autonomy framing", "Enfoque de autonomía")
        ),
        Question(
            prompt: Bilingual(
                "When the plan meets life, what works?",
                "Cuando el plan se cruza con la vida, ¿qué funciona?"
            ),
            options: [
                Bilingual("Flex the plan around the constraint", "Ajustar el plan a la restricción"),
                Bilingual("Hold the plan and catch up later", "Mantener el plan y recuperar después"),
                Bilingual("Drop the session and move on", "Soltar la sesión y seguir"),
            ],
            tunes: Bilingual("Adaptive scheduling", "Programación adaptativa")
        ),
        Question(
            prompt: Bilingual(
                "How much of the science do you want to see?",
                "¿Cuánta ciencia quieres ver?"
            ),
            options: [
                Bilingual("Only when I ask for it", "Solo cuando la pida"),
                Bilingual("A short reason with each session", "Una razón breve en cada sesión"),
                Bilingual("The full mechanism, every time", "El mecanismo completo, siempre"),
            ],
            tunes: Bilingual("Depth density", "Densidad de detalle")
        ),
        Question(
            prompt: Bilingual(
                "When should the app speak to you?",
                "¿Cuándo debería hablarte la app?"
            ),
            options: [
                Bilingual("Mornings and Sunday evenings", "Mañanas y domingos por la tarde"),
                Bilingual("Only when something changes", "Solo cuando algo cambie"),
                Bilingual("Before every session", "Antes de cada sesión"),
            ],
            tunes: Bilingual("Notification cadence", "Frecuencia de avisos")
        ),
    ]

    struct Question: Identifiable, Sendable {
        let id = UUID()
        let prompt: Bilingual
        let options: [Bilingual]
        /// The real setting this answer tunes. Surfaced in step 04 so nothing
        /// about the personalization is hidden.
        let tunes: Bilingual
    }

    // Step 04 — Tuned. What the calibration actually did, shown back.
    static let tunedTitle = Bilingual("Tuned to your week", "Ajustada a tu semana")
    static let tunedSubtitle = Bilingual(
        "Here's how I'll work with you.",
        "Así voy a trabajar contigo."
    )
    static let tunedCTA = Bilingual("See your first session", "Ver tu primera sesión")

    static let settings: [(label: Bilingual, state: Bilingual, detail: Bilingual)] = [
        (
            Bilingual("Adaptive scheduling", "Programación adaptativa"),
            Bilingual("On", "Activada"),
            Bilingual(
                "I'll absorb disruption before it becomes a missed session.",
                "Voy a absorber los imprevistos antes de que se conviertan en una sesión perdida."
            )
        ),
        (
            Bilingual("Depth on demand", "Detalle cuando lo pidas"),
            Bilingual("On", "Activado"),
            Bilingual(
                "The \u{201C}why\u{201D} lives one tap from the term, with sources.",
                "El \u{201C}porqué\u{201D} está a un toque del término, con fuentes."
            )
        ),
        (
            Bilingual("Notifications", "Avisos"),
            Bilingual("Minimal", "Mínimos"),
            Bilingual(
                "Mornings and Sunday evenings only.",
                "Solo por las mañanas y los domingos por la tarde."
            )
        ),
    ]
}
