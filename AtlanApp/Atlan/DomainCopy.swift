//
//  DomainCopy.swift
//  Atlan
//
//  Bilingual display names for AtlanCore's raw-value enums. Kept out of
//  AtlanCore so the domain model stays free of presentation concerns, and
//  consolidated here (rather than scattered per-screen) because Discipline,
//  Intensity, and block kind all appear on Today, Plan, History, Session
//  Detail, and Wet Mode alike — one wrong word here would be wrong in five
//  places at once.
//
//  These become string-catalog lookups when localization lands; until then
//  they follow the same authored-pair convention as OnboardingCopy.
//

import AtlanCore

extension Discipline {
    func displayName(_ language: AtlanLanguage) -> String {
        let pair: Bilingual = switch self {
        case .pool:      Bilingual("Pool", "Piscina")
        case .openWater: Bilingual("Open water", "Aguas abiertas")
        case .run:       Bilingual("Run", "Carrera")
        case .bike:      Bilingual("Bike", "Ciclismo")
        case .strength:  Bilingual("Strength", "Fuerza")
        case .rest:      Bilingual("Rest", "Descanso")
        }
        return pair(language)
    }
}

extension Session.Intensity {
    func displayName(_ language: AtlanLanguage) -> String {
        let pair: Bilingual = switch self {
        case .recovery:  Bilingual("Recovery", "Recuperación")
        case .aerobic:   Bilingual("Aerobic", "Aeróbico")
        case .tempo:     Bilingual("Tempo", "Tempo")
        case .threshold: Bilingual("Threshold", "Umbral")
        case .vo2max:    Bilingual("VO2max", "VO2max")
        case .technique: Bilingual("Technique", "Técnica")
        }
        return pair(language)
    }
}

extension SessionBlock.Kind {
    func displayName(_ language: AtlanLanguage) -> String {
        let pair: Bilingual = switch self {
        case .warmUp:   Bilingual("Warm-up", "Calentamiento")
        case .mainSet:  Bilingual("Main set", "Serie principal")
        case .coolDown: Bilingual("Cool-down", "Vuelta a la calma")
        case .drill:    Bilingual("Drill", "Técnica")
        }
        return pair(language)
    }
}

extension Session.State {
    /// Nil for the states that need no label. "Planned" on every future row is
    /// noise; the absence of a label already says it.
    func planLabel(_ language: AtlanLanguage) -> String? {
        let pair: Bilingual? = switch self {
        case .planned:    nil
        case .inProgress: Bilingual("In progress", "En curso")
        case .completed:  Bilingual("Completed", "Completada")
        case .swapped:    Bilingual("Swapped", "Cambiada")
        case .skipped:    Bilingual("Skipped", "Omitida")
        }
        return pair?(language)
    }
}
