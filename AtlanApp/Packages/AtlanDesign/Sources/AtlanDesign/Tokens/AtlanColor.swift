//
//  AtlanColor.swift
//  AtlanDesign
//
//  Ported from `Atlan Design System/colors_and_type.css`.
//  The ONLY place a color literal may appear in this codebase.
//
//  Contrast corrections applied per ATLAN_CONFLICTS_TO_RESOLVE.md:
//    C-01 — foreground on Coral/Teal fills (white failed AA; navy/foam pass)
//    C-04 — link colors are mode-aware; teal never used for small text
//    C-07 — Abyss Deep #061a26 tokenized (absent from the source CSS)
//

import SwiftUI
// Re-exported so anything importing AtlanDesign also gets the pure token
// layer — AtlanSpace, AtlanRadius, AtlanLayout, AtlanContrast, AtlanVoice.
@_exported import AtlanFoundation

// MARK: - Palette

/// The four locked brand colors, plus the derived extended set.
/// Nothing outside this enum may construct a color from a hex value.
public enum AtlanPalette {

    // Four LOCKED colors. Everything else is derived from these.
    public static let abyssNavy  = Color(atlanHex: AtlanBrandHex.abyssNavy)  // Authority — canvas
    public static let tideTeal   = Color(atlanHex: AtlanBrandHex.tideTeal)  // Energy — data, accents
    public static let coralSpark = Color(atlanHex: AtlanBrandHex.coralSpark)  // Action — primary CTA
    public static let foam       = Color(atlanHex: AtlanBrandHex.foam)  // Clarity — text on dark

    // Extended
    public static let coralDark  = Color(atlanHex: AtlanBrandHex.coralDark)
    public static let tealDark   = Color(atlanHex: AtlanBrandHex.tealDark)
    public static let abyssLight = Color(atlanHex: AtlanBrandHex.abyssLight)  // --bg-2, raised surfaces
    public static let tealBright = Color(atlanHex: AtlanBrandHex.tealBright)  // teal as text on dark
    public static let foamMuted  = Color(atlanHex: AtlanBrandHex.foamMuted)

    /// Wet Mode canvas. Foam on this is 16.25:1 — the product's headline
    /// accessibility figure. Scoped to high-glare surfaces only; this is
    /// deliberately *not* a general background.
    public static let abyssDeep  = Color(atlanHex: AtlanBrandHex.abyssDeep)

    // Link colors — mode-aware. On a dark canvas hover must LIGHTEN;
    // darkening (the original `--color-teal-dark`) measured 2.40:1.
    public static let linkOnDark       = Color(atlanHex: AtlanBrandHex.linkOnDark)
    public static let linkOnDarkHover  = Color(atlanHex: AtlanBrandHex.linkOnDarkHover)
    public static let linkOnLight      = Color(atlanHex: AtlanBrandHex.linkOnLight)
    public static let linkOnLightHover = Color(atlanHex: AtlanBrandHex.linkOnLightHover)
}

// MARK: - Semantic roles
//
// Dark mode is the default and the app locks to it. "The ocean is the home."
// Light values exist for PDF/print export only.

public extension ShapeStyle where Self == Color {

    // Surfaces
    static var atlBackground: Color { AtlanPalette.abyssNavy }
    static var atlSurface:    Color { AtlanPalette.abyssLight }
    /// Wet Mode only.
    static var atlSurfaceDeep: Color { AtlanPalette.abyssDeep }

    // Text. Tide Teal fails AA as text on every brand surface.
    static var atlTextPrimary:   Color { AtlanPalette.foam }
    static var atlTextSecondary: Color { AtlanPalette.foam.opacity(0.72) }
    static var atlTextMuted:     Color { AtlanPalette.foamMuted }

    // Accents
    static var atlAccent:          Color { AtlanPalette.coralSpark }
    /// Borders, fills, icons, and chart lines. For text use `atlAccentText`.
    static var atlAccentSecondary: Color { AtlanPalette.tideTeal }
    static var atlAccentText:      Color { AtlanPalette.tealBright }

    /// Foreground for content sitting ON a Coral fill.
    /// Abyss Navy = 5.23:1 ✅. White (the original spec) = 2.85:1 ❌ — see C-01.
    static var atlOnCoral: Color { AtlanPalette.abyssNavy }

    /// Foreground for content sitting ON a Teal fill.
    /// Foam on Teal Dark = 5.68:1 ✅. White on Tide Teal = 4.10:1 ❌ — see C-01.
    static var atlOnTeal: Color { AtlanPalette.foam }

    // Hairlines are teal-tinted, never neutral gray.
    static var atlHairline:       Color { AtlanPalette.tideTeal.opacity(0.20) }
    static var atlHairlineStrong: Color { AtlanPalette.tideTeal.opacity(0.40) }

    // Links
    static var atlLink:      Color { AtlanPalette.linkOnDark }
    static var atlLinkHover: Color { AtlanPalette.linkOnDarkHover }
}

// MARK: - Fill styles
//
// Buttons must never pick their own foreground. These pairings are the only
// sanctioned ones and each is covered by a contrast test.

public struct AtlanFill: Sendable, Equatable {
    public let background: Color
    public let foreground: Color
    public let pressedBackground: Color

    /// Primary CTA — Coral Spark. One per screen, at most.
    ///
    /// The pressed state deliberately keeps Coral Spark rather than dropping to
    /// Coral Dark. The brand kit's "hover → Coral Dark" rule was written for a
    /// *white* label, where darkening the fill raises contrast. With the
    /// corrected Abyss Navy label it does the opposite: navy on Coral Dark is
    /// 3.90:1, below AA. Press feedback is carried by elevation instead —
    /// translateY → 0 and shadow md → sm — which is exactly what the design
    /// system specifies for the active state anyway.
    public static let primary = AtlanFill(
        background: AtlanPalette.coralSpark,
        foreground: AtlanPalette.abyssNavy,
        pressedBackground: AtlanPalette.coralSpark
    )

    /// Secondary action — Teal Dark at rest so Foam clears AA.
    public static let secondary = AtlanFill(
        background: AtlanPalette.tealDark,
        foreground: AtlanPalette.foam,
        pressedBackground: AtlanPalette.abyssLight
    )

    /// Outline — transparent with a teal border. Teal is border-only here,
    /// never the label color.
    public static let outline = AtlanFill(
        background: .clear,
        foreground: AtlanPalette.foam,
        pressedBackground: AtlanPalette.tideTeal.opacity(0.10)
    )

    /// Disabled. A dimmed Coral reads as muddy brown and drops the label below
    /// AA, so disabled is its own pairing rather than an opacity applied to an
    /// enabled one. Foam-muted on Abyss Light clears AA comfortably.
    public static let disabled = AtlanFill(
        background: AtlanPalette.abyssLight,
        foreground: AtlanPalette.foamMuted,
        pressedBackground: AtlanPalette.abyssLight
    )

    /// Ghost — text only.
    public static let ghost = AtlanFill(
        background: .clear,
        foreground: AtlanPalette.foam,
        pressedBackground: AtlanPalette.foam.opacity(0.08)
    )
}

// MARK: - Hex

public extension Color {
    /// Internal construction only — every call site lives in `AtlanPalette`.
    init(atlanHex hex: UInt32) {
        self.init(
            .sRGB,
            red:   Double((hex >> 16) & 0xFF) / 255,
            green: Double((hex >>  8) & 0xFF) / 255,
            blue:  Double( hex        & 0xFF) / 255,
            opacity: 1
        )
    }

}
