//
//  AtlanBrand.swift
//  AtlanFoundation
//
//  Pure, UI-framework-free design constants and the WCAG contrast engine.
//
//  This module deliberately imports no SwiftUI. That keeps the design system's
//  *rules* — contrast floors, geometry floors, the palette itself — testable on
//  any toolchain, including a machine with only Command Line Tools installed.
//  AtlanDesign layers SwiftUI types on top of these values.
//

import Foundation

// MARK: - Palette (source of truth)

/// The raw hex values. `AtlanPalette` in AtlanDesign wraps these as `Color`;
/// the contrast tests assert against them directly. One source, two consumers.
public enum AtlanBrandHex {

    // Four LOCKED brand colors.
    public static let abyssNavy:  UInt32 = 0x0B2A3C   // Authority — canvas
    public static let tideTeal:   UInt32 = 0x0E8A9A   // Energy — data, accents
    public static let coralSpark: UInt32 = 0xFF6A3D   // Action — primary CTA
    public static let foam:       UInt32 = 0xECF7F8   // Clarity — text on dark

    // Extended
    public static let coralDark:  UInt32 = 0xE0552D
    public static let tealDark:   UInt32 = 0x0A6B78
    public static let abyssLight: UInt32 = 0x0F3A50   // --bg-2

    // Text roles, matching the Atlan Performance website.
    /// Teal for text on dark surfaces. Tide Teal itself is 3.63:1 there.
    public static let tealBright: UInt32 = 0x3BAFC0
    /// Muted text. Solid, so its contrast can be tested on every surface.
    public static let foamMuted:  UInt32 = 0x9BB5BA

    /// Wet Mode canvas. Foam on this is 16.25:1 — the product's headline
    /// accessibility figure. High-glare surfaces only; not a general background.
    /// Absent from the source `colors_and_type.css` — see C-07.
    public static let abyssDeep:  UInt32 = 0x061A26

    // Links — mode-aware. On a dark canvas, hover must LIGHTEN. See C-04.
    public static let linkOnDark:       UInt32 = 0x3FB6C4
    public static let linkOnDarkHover:  UInt32 = 0x6FD3DE
    public static let linkOnLight:      UInt32 = 0x0A6B78
    public static let linkOnLightHover: UInt32 = 0x085460

    /// Normalized sRGB components in 0…1.
    public static func components(_ hex: UInt32) -> (r: Double, g: Double, b: Double) {
        (
            Double((hex >> 16) & 0xFF) / 255,
            Double((hex >>  8) & 0xFF) / 255,
            Double( hex        & 0xFF) / 255
        )
    }
}

// MARK: - Contrast

/// WCAG 2.x contrast. Exposed so every shipped color pairing can be asserted in
/// tests — the white-on-Coral defect (2.85:1, shipped as "documented AA") is
/// exactly the kind that survives review and dies in CI.
public enum AtlanContrast {

    public enum Level: Double, Sendable, CaseIterable {
        /// WCAG 2.2 — large text (18pt+, or 14pt+ bold) and non-text.
        case aaLarge = 3.0
        /// WCAG 2.2 AA — normal body text.
        case aa = 4.5
        /// WCAG 2.2 AAA.
        case aaa = 7.0
    }

    /// WCAG 2.x relative luminance of an sRGB color.
    public static func luminance(_ rgb: (r: Double, g: Double, b: Double)) -> Double {
        func linear(_ c: Double) -> Double {
            c <= 0.04045 ? c / 12.92 : pow((c + 0.055) / 1.055, 2.4)
        }
        return 0.2126 * linear(rgb.r) + 0.7152 * linear(rgb.g) + 0.0722 * linear(rgb.b)
    }

    /// Contrast ratio between two sRGB colors, in 1.0…21.0.
    public static func ratio(
        _ a: (r: Double, g: Double, b: Double),
        _ b: (r: Double, g: Double, b: Double)
    ) -> Double {
        let la = luminance(a), lb = luminance(b)
        return (max(la, lb) + 0.05) / (min(la, lb) + 0.05)
    }

    /// Convenience for hex pairs.
    public static func ratio(_ a: UInt32, _ b: UInt32) -> Double {
        ratio(AtlanBrandHex.components(a), AtlanBrandHex.components(b))
    }

    public static func meets(_ level: Level, _ a: UInt32, _ b: UInt32) -> Bool {
        ratio(a, b) >= level.rawValue
    }
}

// MARK: - Spacing (8pt base)

public enum AtlanSpace {
    public static let xs:   Double = 8
    public static let sm:   Double = 16
    public static let md:   Double = 24
    public static let lg:   Double = 32
    public static let xl:   Double = 48
    public static let xxl:  Double = 64
    public static let xxxl: Double = 96
}

// MARK: - Radii

public enum AtlanRadius {
    public static let sm:   Double = 4
    public static let md:   Double = 8      // buttons
    public static let lg:   Double = 16     // cards — see C-17b
    public static let xl:   Double = 24
    public static let full: Double = 9999   // pills, badges
}

// MARK: - Layout floors

public enum AtlanLayout {

    /// An Atlan standard that *exceeds* WCAG 2.2 AA (24×24), WCAG 2.2 AAA
    /// (44×44), and the Apple HIG minimum (44×44 pt). It is not itself a WCAG
    /// requirement, despite what the brand kit currently claims — see C-18a.
    public static let touchTargetMin: Double = 48

    /// Wet Mode: each swipe zone occupies one quarter of the viewport.
    ///
    /// The source spec's `320 × 360 px` cannot fit two side-by-side zones on a
    /// 393pt-wide iPhone (C-05). The fraction is the real, resolution-independent
    /// constraint; on a 393 × 852 pt device it yields ≈196 × 400 pt.
    public static let wetZoneFraction: Double = 0.25

    /// Swipe distance required to commit. Rejects water droplets and finger
    /// drag from goggle adjustment.
    public static let wetSwipeThreshold: Double = 120

    /// Nominal 144pt. The floor was originally specified as 104pt, derived from
    /// a three-digit "100m" — but a four-digit distance plus its unit cannot fit
    /// 361pt of usable width at any weight, and the headline truncated on the
    /// first simulator run. "Shrink, never truncate" is the binding rule, so the
    /// floor is set by what actually fits: 72pt, with the unit rendered
    /// separately at `wetUnitRatio` so the number stays dominant.
    public static let wetHeadlineRange: ClosedRange<Double> = 72...144

    /// Unit ("m") size as a fraction of the distance headline.
    public static let wetUnitRatio: Double = 0.34

    public static var wetHeadlineMinScale: Double {
        wetHeadlineRange.lowerBound / wetHeadlineRange.upperBound
    }

    public static let containerMax: Double = 1280

    /// Zone size for a given viewport, so the geometry is derived rather than
    /// hard-coded per device.
    public static func wetZoneSize(viewport: (w: Double, h: Double)) -> (w: Double, h: Double) {
        (w: viewport.w / 2, h: viewport.h * wetZoneFraction * 2)
    }
}

// MARK: - Voice

/// Per-surface Sage/Hero ratios. Recorded in code so the string catalog and the
/// case study cannot drift apart — see C-10 and C-12.
public struct AtlanVoice: Sendable, Equatable {
    public let surface: String
    public let sage: Int
    public let hero: Int
    public let note: String

    public init(surface: String, sage: Int, hero: Int, note: String) {
        self.surface = surface
        self.sage = sage
        self.hero = hero
        self.note = note
    }

    public static let wetMode = AtlanVoice(
        surface: "Wet Mode", sage: 90, hero: 10,
        note: "Only Coral element: the Complete swipe zone."
    )
    public static let whyModal = AtlanVoice(
        surface: "\"Why\" modal", sage: 95, hero: 5,
        note: "Zero motivational copy. Strongest Sage surface."
    )
    /// ⚠️ C-10: the deep dive labels this 55 Sage / 45 Hero while its own prose
    /// and fig-07 both say Hero leads. Encoded here as Hero-leading, matching
    /// the prose. Confirm before the case study is re-exported.
    public static let onboardingWelcome = AtlanVoice(
        surface: "Onboarding Welcome", sage: 45, hero: 55,
        note: "The only surface where Hero leads — briefly."
    )
    public static let dailySession = AtlanVoice(
        surface: "Daily session view", sage: 80, hero: 20,
        note: "Workout card + the locked encouragement line."
    )
    public static let sessionSwapper = AtlanVoice(
        surface: "Session Swapper", sage: 60, hero: 40,
        note: "Empathy first, action second, reassurance third."
    )

    public static let all: [AtlanVoice] = [
        .wetMode, .whyModal, .onboardingWelcome, .dailySession, .sessionSwapper
    ]
}
