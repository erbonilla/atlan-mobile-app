//
//  Localization.swift
//  AtlanCore
//
//  Language is a first-class choice, never inferred. There is deliberately no
//  `.system` case and no initializer that reads `Locale.current`: an IP or
//  locale guess would make the choice a default, which is the thing the design
//  explicitly refuses.
//
//  ⚠️ `Bilingual` is a stopgap. It exists because `Strings.xcstrings` isn't
//  wired up yet and app chrome needed to be demonstrable in both languages
//  before that catalog lands — see the note in OnboardingCopy.swift, which is
//  where this pattern started. Lives in AtlanCore, not the Onboarding feature,
//  because every screen needs to read the athlete's language choice, not just
//  the first four.
//

import Foundation

// MARK: - Language

public enum AtlanLanguage: String, CaseIterable, Identifiable, Sendable {
    case english = "en"
    case spanish = "es"

    public var id: String { rawValue }

    /// Each language names itself, in itself. Never "Spanish" in an English list.
    public var endonym: String {
        switch self {
        case .english: "English"
        case .spanish: "Español"
        }
    }

    /// For date/number formatting only — weekday and month names follow the
    /// chosen language, the same as every other piece of chrome. Fixed
    /// regions (`en_US`, `es_ES`) rather than `Locale.current`, for the same
    /// reason there's no `.system` case: the choice is the athlete's, not the
    /// device's.
    public var locale: Locale {
        switch self {
        case .english: Locale(identifier: "en_US")
        case .spanish: Locale(identifier: "es_ES")
        }
    }
}

// MARK: - Pair

/// A string that exists in both languages or not at all.
public struct Bilingual: Sendable, Equatable {
    public let en: String
    public let es: String

    public init(_ en: String, _ es: String) {
        self.en = en
        self.es = es
    }

    public func callAsFunction(_ language: AtlanLanguage) -> String {
        switch language {
        case .english: en
        case .spanish: es
        }
    }
}
