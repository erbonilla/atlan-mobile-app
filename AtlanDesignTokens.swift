//
//  AtlanDesignTokens.swift
//  AtlanDesign
//
//  Ported 1:1 from `Atlan Design System/colors_and_type.css`.
//  This file is the single source of truth for color, type, spacing, and motion.
//  No view in the app may declare a literal hex value, spacing number, or animation curve.
//

import SwiftUI

// MARK: - Color

public extension Color {

    // Four locked brand colors. Everything else is derived.
    static let atlAbyssNavy  = Color(hex: 0x0B2A3C)  // Authority — canvas, dark mode
    static let atlTideTeal   = Color(hex: 0x0E8A9A)  // Energy — accents, data lines
    static let atlCoralSpark = Color(hex: 0xFF6A3D)  // Action — primary CTA, focus, thresholds
    static let atlFoam       = Color(hex: 0xECF7F8)  // Clarity — text on dark

    // Extended
    static let atlCoralDark  = Color(hex: 0xE0552D)
    static let atlTealDark   = Color(hex: 0x0A6B78)
    static let atlAbyssLight = Color(hex: 0x0F3A50)  // --bg-2, raised surfaces

    /// Wet Mode canvas. Foam on this is a verified 16:1 — exceeds WCAG 2.2 AAA.
    /// Present in the case study but absent from colors_and_type.css; add it there too.
    static let atlAbyssDeep  = Color(hex: 0x061A26)

    // Semantic — dark mode is the default. "The ocean is the home."
    static let atlBackground      = atlAbyssNavy
    static let atlSurface         = atlAbyssLight
    static let atlTextPrimary     = atlFoam
    static let atlTextSecondary   = atlFoam.opacity(0.72)
    static let atlTextMuted       = atlFoam.opacity(0.50)
    static let atlAccent          = atlCoralSpark
    static let atlAccentSecondary = atlTideTeal

    /// Hairlines are teal-tinted, never neutral gray.
    static let atlHairline       = atlTideTeal.opacity(0.20)
    static let atlHairlineStrong = atlTideTeal.opacity(0.40)
}

// MARK: - Typography
//
// Four families, strict role separation:
//   Outfit      — logo wordmark ONLY, never body or heading
//   Montserrat  — headings, buttons, eyebrows, nav. ALWAYS uppercase, tracking -0.02em
//   Lato        — body, labels, form inputs
//   Roboto Mono — metrics, timestamps, axis labels. Tabular numerics.
//
// Every role is Dynamic-Type-relative via `relativeTo:`.

public enum AtlanFont {
    private static let logo    = "Outfit"
    private static let heading = "Montserrat"
    private static let body    = "Lato"
    private static let data    = "RobotoMono"

    // Display & headings — uppercase is applied by the type role, not by the caller.
    public static func display(_ size: CGFloat = 56) -> Font { .custom(heading, size: size, relativeTo: .largeTitle) }
    public static let h1       = Font.custom(heading, size: 32, relativeTo: .title)
    public static let h2       = Font.custom(heading, size: 24, relativeTo: .title2)
    public static let h3       = Font.custom(heading, size: 20, relativeTo: .title3)
    public static let eyebrow  = Font.custom(heading, size: 12, relativeTo: .caption)

    // Body
    public static let bodyText = Font.custom(body, size: 16, relativeTo: .body)
    public static let small    = Font.custom(body, size: 14, relativeTo: .subheadline)
    public static let caption  = Font.custom(body, size: 12, relativeTo: .caption)

    // Data — always paired with .monospacedDigit()
    public static func metric(_ size: CGFloat) -> Font { .custom(data, size: size, relativeTo: .body) }

    /// Wordmark only. Lowercase `atlan` — lowercase appears nowhere else in the product.
    public static let wordmark = Font.custom(logo, size: 20, relativeTo: .title3)

    /// Wet Mode distance headline. Shrinks to 104pt for 5+ glyphs; never truncates.
    public static let wetDisplay = Font.custom(heading, size: 144, relativeTo: .largeTitle)
}

public extension View {

    /// Headings are always uppercase ("Team Bold") with tight tracking.
    func atlHeading(_ font: Font) -> some View {
        self.font(font)
            .textCase(.uppercase)
            .tracking(-0.02 * 16)
            .foregroundStyle(Color.atlTextPrimary)
    }

    /// Eyebrow / overline — uppercase, wide tracking, Tide Teal.
    /// Tide Teal is legible here because eyebrows are non-body, tracked, and bold.
    func atlEyebrow() -> some View {
        self.font(AtlanFont.eyebrow)
            .textCase(.uppercase)
            .tracking(0.08 * 12)
            .foregroundStyle(Color.atlAccentSecondary)
    }

    /// Body is sentence case, always. Foam — never Tide Teal below 18pt on dark (3.8:1 fails AA).
    func atlBody() -> some View {
        self.font(AtlanFont.bodyText)
            .foregroundStyle(Color.atlTextPrimary)
    }

    /// Metrics, timestamps, axis labels.
    func atlMetric(_ size: CGFloat = 32) -> some View {
        self.font(AtlanFont.metric(size))
            .monospacedDigit()
            .foregroundStyle(Color.atlTextPrimary)
    }
}

// MARK: - Spacing (8pt base)

public enum AtlanSpace {
    public static let xs:   CGFloat = 8
    public static let sm:   CGFloat = 16
    public static let md:   CGFloat = 24
    public static let lg:   CGFloat = 32
    public static let xl:   CGFloat = 48
    public static let xxl:  CGFloat = 64
    public static let xxxl: CGFloat = 96
}

public enum AtlanRadius {
    public static let sm: CGFloat = 4
    public static let md: CGFloat = 8    // buttons
    public static let lg: CGFloat = 16   // cards
    public static let xl: CGFloat = 24
    public static let full: CGFloat = 9999  // pills, badges
}

public enum AtlanLayout {
    /// Brand standard, above Apple's 44pt HIG minimum.
    public static let touchMin: CGFloat = 48
    /// Wet Mode swipe threshold — rejects water droplets and goggle-adjustment drag.
    public static let wetSwipeThreshold: CGFloat = 120
    /// Wet Mode zones occupy one quarter of the viewport each.
    public static let wetZoneFraction: CGFloat = 0.25
}

// MARK: - Motion — "Liquid Precision"
//
// Two personalities. NEVER mixed on a single element.
// No springs that overshoot. No bounce. Buttons "land," they don't click.

public enum AtlanMotion {

    /// Organic, flowing — sheet presentation, page transitions, card lifts, the arc drawing itself.
    public static let liquid = Animation.timingCurve(0.25, 0.46, 0.45, 0.94, duration: 0.6)

    /// Mechanical, snappy — button press, set completion, metric counters, data updates.
    public static let precision = Animation.timingCurve(0.4, 0, 0.2, 1, duration: 0.2)

    /// Quick press/hover feedback — the -2pt lift.
    public static let feedback = Animation.easeOut(duration: 0.3)

    /// Resolves to nil under Reduce Motion so no call site can forget to check.
    public static func resolved(_ animation: Animation, reduceMotion: Bool) -> Animation? {
        reduceMotion ? nil : animation
    }
}

// MARK: - Elevation & glass

public enum AtlanShadow {
    public static let sm  = (color: Color.black.opacity(0.05), radius: CGFloat(2),  y: CGFloat(1))
    public static let md  = (color: Color.black.opacity(0.12), radius: CGFloat(12), y: CGFloat(4))
    public static let lg  = (color: Color.black.opacity(0.20), radius: CGFloat(32), y: CGFloat(12))
    public static let glowTeal  = (color: Color.atlTideTeal.opacity(0.25),   radius: CGFloat(32), y: CGFloat(8))
    public static let glowCoral = (color: Color.atlCoralSpark.opacity(0.30), radius: CGFloat(32), y: CGFloat(8))
}

/// Glass is a deliberate metaphor for water — used with intent, never as decoration.
/// Always paired with the inset top highlight (the "glass lip").
/// Falls back to 95% opaque Abyss Navy under Reduce Transparency.
public struct AtlanGlass: ViewModifier {
    public enum Variant {
        case standard   // 70% + 16pt blur — cards, sheets
        case subtle     // 50% + 12pt blur — tooltips, dropdowns
        case strong     // 85% + 24pt blur — nav, overlays
        case accent     // 25% Tide Teal + 12pt blur — highlights

        var opacity: Double {
            switch self {
            case .standard: 0.70
            case .subtle:   0.50
            case .strong:   0.85
            case .accent:   0.25
            }
        }
        var tint: Color { self == .accent ? .atlTideTeal : .atlAbyssNavy }
    }

    @Environment(\.accessibilityReduceTransparency) private var reduceTransparency
    let variant: Variant
    let radius: CGFloat

    public func body(content: Content) -> some View {
        content
            .background {
                RoundedRectangle(cornerRadius: radius, style: .continuous)
                    .fill(.ultraThinMaterial)
                    .overlay(
                        RoundedRectangle(cornerRadius: radius, style: .continuous)
                            .fill(variant.tint.opacity(reduceTransparency ? 0.95 : variant.opacity))
                    )
            }
            .overlay(alignment: .top) {
                // The glass lip: inset 0 1px 0 rgba(236,247,248,0.10)
                Rectangle()
                    .fill(Color.atlFoam.opacity(0.10))
                    .frame(height: 1)
                    .clipShape(RoundedRectangle(cornerRadius: radius, style: .continuous))
            }
            .overlay {
                RoundedRectangle(cornerRadius: radius, style: .continuous)
                    .strokeBorder(Color.atlTideTeal.opacity(0.25), lineWidth: 1)
            }
    }
}

public extension View {
    func atlGlass(_ variant: AtlanGlass.Variant = .standard,
                  radius: CGFloat = AtlanRadius.lg) -> some View {
        modifier(AtlanGlass(variant: variant, radius: radius))
    }

    /// 3pt Coral Spark outline with 2pt offset. Every interactive element. Never removed.
    func atlFocusRing(_ isFocused: Bool) -> some View {
        overlay {
            RoundedRectangle(cornerRadius: AtlanRadius.sm, style: .continuous)
                .strokeBorder(Color.atlCoralSpark, lineWidth: isFocused ? 3 : 0)
                .padding(-2)
        }
    }
}

// MARK: - Hex helper

private extension Color {
    init(hex: UInt32) {
        self.init(
            .sRGB,
            red:   Double((hex >> 16) & 0xFF) / 255,
            green: Double((hex >>  8) & 0xFF) / 255,
            blue:  Double( hex        & 0xFF) / 255,
            opacity: 1
        )
    }
}
