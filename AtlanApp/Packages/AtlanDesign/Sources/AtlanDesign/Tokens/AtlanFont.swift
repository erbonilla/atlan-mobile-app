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
//  All four families are now bundled (C-09 closed). Two shapes coexist:
//
//    Variable (Montserrat, Outfit, Roboto Mono) — one registered face; weight
//      comes from the `wght` variation axis.
//    Static (Lato) — three separate faces; weight selects a PostScript name.
//
//  Lato cannot use the variation path: asking a static face for a `wght` it does
//  not carry silently returns the face unchanged, so Light and Bold would both
//  render as Regular.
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

    /// Whether weight comes from a variation axis or from picking a face.
    ///
    /// Montserrat and Outfit register their *Thin* instance by default, which is
    /// why `Font.custom(family)` silently fails for them — see the file header.
    /// Roboto Mono registers Regular, but is still variable.
    var isVariable: Bool { self != .lato }

    /// PostScript name of the face actually registered for a given weight.
    /// For variable families this is the default instance, which the `wght` axis
    /// then moves; for Lato it selects one of the three shipped faces.
    func registeredPostScriptName(for weight: AtlanWeight) -> String {
        switch self {
        case .outfit:     "Outfit-Thin"
        case .montserrat: "Montserrat-Thin"
        case .robotoMono: "RobotoMono-Regular"
        case .lato:
            switch weight {
            case .light:                    "Lato-Light"
            case .regular, .medium:         "Lato-Regular"
            case .semibold, .bold, .extraBold: "Lato-Bold"
            }
        }
    }

    /// All four families ship as files. C-09 is closed; the check remains so a
    /// dropped resource is caught rather than silently degrading.
    public var isBundled: Bool { true }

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

    /// Tab titles stop growing where four of them still fit. Past that size a
    /// long press shows the title large, as in the system tab bar.
    public static var tabTitle: Font {
        resolved(.lato, size: 12, weight: .regular, relativeTo: .caption, maximumSize: 16)
    }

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
        relativeTo style: Font.TextStyle,
        maximumSize: CGFloat? = nil
    ) -> Font {
        #if canImport(UIKit)
        if let uiFont = brandFont(family, size: size, weight: weight, relativeTo: style, maximumSize: maximumSize) {
            return Font(uiFont)
        }
        #endif
        // Visible, intentional degradation rather than a silent swap.
        return .system(size: size, design: family.isMonospaced ? .monospaced : .default)
            .weight(weight.swiftUI)
    }

    #if canImport(UIKit)
    /// Resolves a brand face at a given weight, then scales it for Dynamic Type.
    /// Both steps matter: the right face/axis for weight, UIFontMetrics for
    /// accessibility text sizes.
    private static func brandFont(
        _ family: AtlanFontFamily,
        size: CGFloat,
        weight: AtlanWeight,
        relativeTo style: Font.TextStyle,
        maximumSize: CGFloat?
    ) -> UIFont? {
        let name = family.registeredPostScriptName(for: weight)

        let descriptor: UIFontDescriptor
        if family.isVariable {
            // 'wght' as a four-char code — the OpenType variation axis identifier.
            let wghtAxis: Int = 0x77676874
            descriptor = UIFontDescriptor(fontAttributes: [
                .name: name,
                kCTFontVariationAttribute as UIFontDescriptor.AttributeName: [wghtAxis: weight.rawValue],
            ])
        } else {
            descriptor = UIFontDescriptor(fontAttributes: [.name: name])
        }

        let base = UIFont(descriptor: descriptor, size: size)
        // Guard against a silent system substitution.
        guard base.familyName.localizedCaseInsensitiveContains(family.rawValue.prefix(4)) else {
            return nil
        }
        let metrics = UIFontMetrics(forTextStyle: style.uiKit)
        guard let maximumSize else { return metrics.scaledFont(for: base) }
        return metrics.scaledFont(for: base, maximumPointSize: maximumSize)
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
            return UIFont(name: family.registeredPostScriptName(for: .regular), size: 12) == nil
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
            let names = unregisteredFamilies.map { $0.registeredPostScriptName(for: .regular) }
            print("""
            🛑 AtlanDesign: \(names.joined(separator: ", ")) bundled but NOT registered.
               Check Info.plist UIAppFonts against the actual filenames, then the
               PostScript names against UIFont.fontNames(forFamilyName:).
            """)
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
            .foregroundStyle(Color.atlAccentText)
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
