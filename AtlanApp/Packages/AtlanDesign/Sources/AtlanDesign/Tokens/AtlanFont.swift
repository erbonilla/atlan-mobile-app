//
//  AtlanFont.swift
//  AtlanDesign
//
//  Four families, strict role separation, all Dynamic-Type-relative.
//
//    Outfit      — logo wordmark ONLY. Never body, never heading.
//    Montserrat  — headings, buttons, eyebrows, nav. ALWAYS uppercase.
//    Lato        — body, labels, form inputs.
//    Roboto Mono — metrics, timestamps, axis labels. Tabular numerics.
//
//  ⚠️ VARIABLE FONT GOTCHA — do not "simplify" this file.
//  The bundled Montserrat and Outfit are variable fonts whose default named
//  instance is Thin (wght 100):
//
//      family(1) = "Montserrat Thin"   postScript(6) = "Montserrat-Thin"
//
//  `.custom("Montserrat", size:)` therefore matches nothing and SwiftUI falls
//  back to the system face without warning — which is exactly what happened on
//  the first simulator run. iOS does not expose variable axes through
//  `Font.custom`, so weights are set explicitly through UIFontDescriptor's
//  variation dictionary. Reverting to `.custom(family)` silently loses both the
//  typeface AND the weight.
//
//  ⚠️ C-09: Lato and Roboto Mono are not bundled — the source design system
//  loads them from Google Fonts, which an app bundle cannot do. They fall back
//  to system faces and `AtlanFonts.missingFamilies` reports the gap.
//

import SwiftUI
import AtlanFoundation

#if canImport(UIKit)
import UIKit
#endif

// MARK: - Families

public enum AtlanFontFamily: String, CaseIterable, Sendable {
    case outfit     = "Outfit"
    case montserrat = "Montserrat"
    case lato       = "Lato"
    case robotoMono = "Roboto Mono"

    /// PostScript name of the *default instance* actually registered by the
    /// bundled variable font — not the typographic family name.
    var registeredPostScriptName: String {
        switch self {
        case .outfit:     "Outfit-Thin"
        case .montserrat: "Montserrat-Thin"
        case .lato:       "Lato-Regular"
        case .robotoMono: "RobotoMono-Regular"
        }
    }

    /// Families that ship as files today. See C-09.
    public var isBundled: Bool {
        switch self {
        case .outfit, .montserrat: true
        case .lato, .robotoMono:   false
        }
    }

    var isMonospaced: Bool { self == .robotoMono }
}

// MARK: - Weights
//
// Brand weight roles, from the design system:
//   Outfit 700/800 · Montserrat 600/700/800 · Lato 300/400/700 · Roboto Mono 400/500

public enum AtlanWeight: CGFloat, Sendable {
    case light    = 300
    case regular  = 400
    case medium   = 500
    case semibold = 600
    case bold     = 700
    case extraBold = 800

    var swiftUI: Font.Weight {
        switch self {
        case .light:     .light
        case .regular:   .regular
        case .medium:    .medium
        case .semibold:  .semibold
        case .bold:      .bold
        case .extraBold: .heavy
        }
    }
}

// MARK: - Roles

public enum AtlanFont {

    // Display & headings — uppercase applied by the type role, not the caller.
    public static func display(_ size: CGFloat = 56) -> Font {
        resolved(.montserrat, size: size, weight: .extraBold, relativeTo: .largeTitle)
    }
    public static var h1: Font      { resolved(.montserrat, size: 32, weight: .extraBold, relativeTo: .title) }
    public static var h2: Font      { resolved(.montserrat, size: 24, weight: .bold,      relativeTo: .title2) }
    public static var h3: Font      { resolved(.montserrat, size: 20, weight: .bold,      relativeTo: .title3) }
    public static var eyebrow: Font { resolved(.montserrat, size: 12, weight: .bold,      relativeTo: .caption) }
    public static var button: Font  { resolved(.montserrat, size: 15, weight: .bold,      relativeTo: .headline) }

    // Body
    public static var body: Font    { resolved(.lato, size: 16, weight: .regular, relativeTo: .body) }
    public static var small: Font   { resolved(.lato, size: 14, weight: .regular, relativeTo: .subheadline) }
    public static var caption: Font { resolved(.lato, size: 12, weight: .regular, relativeTo: .caption) }

    /// Metrics. Always paired with `.monospacedDigit()`.
    public static func metric(_ size: CGFloat, weight: AtlanWeight = .regular) -> Font {
        resolved(.robotoMono, size: size, weight: weight, relativeTo: .body)
    }

    /// Wordmark only. Lowercase `atlan` — lowercase appears nowhere else.
    public static var wordmark: Font { resolved(.outfit, size: 22, weight: .bold, relativeTo: .title3) }

    /// Wet Mode distance headline. Shrinks to `AtlanLayout.wetHeadlineRange`
    /// lower bound rather than truncating.
    public static func wetDisplay(_ size: CGFloat = 144) -> Font {
        resolved(.montserrat, size: size, weight: .extraBold, relativeTo: .largeTitle)
    }

    // MARK: Resolution

    static func resolved(
        _ family: AtlanFontFamily,
        size: CGFloat,
        weight: AtlanWeight,
        relativeTo style: Font.TextStyle
    ) -> Font {
        guard family.isBundled else {
            // Visible, intentional degradation rather than a silent swap.
            return .system(size: size, design: family.isMonospaced ? .monospaced : .default)
                .weight(weight.swiftUI)
        }
        #if canImport(UIKit)
        if let uiFont = variableFont(family, size: size, weight: weight, relativeTo: style) {
            return Font(uiFont)
        }
        #endif
        return .system(size: size).weight(weight.swiftUI)
    }

    #if canImport(UIKit)
    /// Builds a UIFont from a variable font with the `wght` axis pinned, then
    /// scales it for Dynamic Type. Both steps are required: the axis for the
    /// correct weight, UIFontMetrics for accessibility text sizes.
    private static func variableFont(
        _ family: AtlanFontFamily,
        size: CGFloat,
        weight: AtlanWeight,
        relativeTo style: Font.TextStyle
    ) -> UIFont? {
        // 'wght' as a four-char code — the OpenType variation axis identifier.
        let wghtAxis: Int = 0x77676874

        let descriptor = UIFontDescriptor(fontAttributes: [
            .name: family.registeredPostScriptName,
            kCTFontVariationAttribute as UIFontDescriptor.AttributeName: [wghtAxis: weight.rawValue],
        ])

        let base = UIFont(descriptor: descriptor, size: size)
        // Guard against a silent system substitution.
        guard base.familyName.localizedCaseInsensitiveContains(family.rawValue.prefix(6)) else {
            return nil
        }
        return UIFontMetrics(forTextStyle: style.uiKit).scaledFont(for: base)
    }
    #endif
}

#if canImport(UIKit)
private extension Font.TextStyle {
    var uiKit: UIFont.TextStyle {
        switch self {
        case .largeTitle:  .largeTitle
        case .title:       .title1
        case .title2:      .title2
        case .title3:      .title3
        case .headline:    .headline
        case .subheadline: .subheadline
        case .body:        .body
        case .callout:     .callout
        case .footnote:    .footnote
        case .caption:     .caption1
        case .caption2:    .caption2
        @unknown default:  .body
        }
    }
}
#endif

// MARK: - Verification

public enum AtlanFonts {

    /// Families the design system requires that are not yet bundled. See C-09.
    public static var missingFamilies: [AtlanFontFamily] {
        AtlanFontFamily.allCases.filter { !$0.isBundled }
    }

    /// Bundled families that failed to register — a build/Info.plist problem
    /// rather than a missing file.
    public static var unregisteredFamilies: [AtlanFontFamily] {
        #if canImport(UIKit)
        AtlanFontFamily.allCases.filter { family in
            guard family.isBundled else { return false }
            return UIFont(name: family.registeredPostScriptName, size: 12) == nil
        }
        #else
        []
        #endif
    }

    /// Call once at launch. Both failure modes are loud in debug so neither can
    /// degrade silently the way the Thin-instance bug did.
    public static func verify() {
        #if DEBUG
        if !missingFamilies.isEmpty {
            print("⚠️ AtlanDesign: \(missingFamilies.map(\.rawValue).joined(separator: ", ")) not bundled — system fallback. See C-09.")
        }
        if !unregisteredFamilies.isEmpty {
            print("🛑 AtlanDesign: \(unregisteredFamilies.map(\.registeredPostScriptName).joined(separator: ", ")) bundled but NOT registered. Check Info.plist UIAppFonts and the PostScript names.")
        }
        #endif
    }
}

// MARK: - Type roles

public extension View {

    /// Headings: uppercase, tight tracking, Foam. "Team Bold."
    func atlHeading(_ font: Font = AtlanFont.h2) -> some View {
        self.font(font)
            .textCase(.uppercase)
            .tracking(-0.32)              // -0.02em at 16pt
            .foregroundStyle(Color.atlTextPrimary)
    }

    /// Eyebrow / overline: uppercase, wide tracking, Tide Teal.
    ///
    /// Documented exception to the Tide-Teal-never-for-text rule (C-04):
    /// eyebrows are uppercase, bold, and tracked +0.08em — a non-body role.
    /// Tide Teal on Abyss Navy is 3.63:1: below AA for body text, above the 3:1
    /// large/non-text threshold. Do not reuse this style for prose.
    func atlEyebrow() -> some View {
        self.font(AtlanFont.eyebrow)
            .textCase(.uppercase)
            .tracking(0.96)               // +0.08em at 12pt
            .foregroundStyle(Color.atlAccentSecondary)
    }

    /// Body: sentence case, Foam. Never Tide Teal.
    func atlBody() -> some View {
        self.font(AtlanFont.body)
            .foregroundStyle(Color.atlTextPrimary)
    }

    func atlSecondary() -> some View {
        self.font(AtlanFont.small)
            .foregroundStyle(Color.atlTextSecondary)
    }

    /// Metrics, timestamps, axis labels.
    func atlMetric(_ size: CGFloat = 32) -> some View {
        self.font(AtlanFont.metric(size))
            .monospacedDigit()
            .foregroundStyle(Color.atlTextPrimary)
    }
}
