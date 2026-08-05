//
//  AtlanIcon.swift
//  AtlanDesign
//
//  Phosphor Icons are the canonical icon system (brand mandate — "don't
//  substitute another library"). This enum is the ONLY place a concept maps to
//  a glyph, so the mandate stays auditable in one file.
//
//  Concept → Phosphor name comes verbatim from the Design System README
//  "Canonical mapping (must use these)" table.
//
//  Glyphs are vendored from phosphor-icons/core (MIT) into Assets.xcassets under
//  a `phosphor` namespace, as vector template images. Three weights ship:
//  regular (default UI), bold (emphasis, close, arrows), and fill (active or
//  selected). Thin and light — the decorative 48–64pt pillar end of the ladder —
//  are not vendored yet because no current surface uses them; `Weight.thin` and
//  `.light` therefore resolve to regular rather than silently rendering nothing.
//
//  Template rendering is what lets `.foregroundStyle` tint them, which is the
//  brand rule that icons inherit currentColor. `preserves-vector-representation`
//  means one asset serves a 16pt inline glyph and a 64pt pillar icon.
//
//  No emoji. No unicode symbols as icons. No hand-drawn SVGs outside assets/.
//

import SwiftUI
import AtlanFoundation

public struct AtlanIcon: Sendable, Equatable, Hashable {

    /// Phosphor icon name, e.g. "SwimmingPool".
    public let phosphorName: String
    /// SF Symbols name, used only if a vendored glyph is missing so a gap shows
    /// as the wrong icon rather than as blank space.
    let sfSymbolFallback: String

    private init(_ phosphor: String, fallback: String) {
        self.phosphorName = phosphor
        self.sfSymbolFallback = fallback
    }

    /// Asset name for a weight, matching the vendored file naming.
    func assetName(for weight: Weight) -> String {
        switch weight {
        case .bold: "phosphor/\(phosphorName)-bold"
        case .fill: "phosphor/\(phosphorName)-fill"
        // Thin and light are not vendored; regular is the closest shipped weight.
        case .regular, .thin, .light: "phosphor/\(phosphorName)"
        }
    }

    // Pillars
    public static let scientificIntegrity  = AtlanIcon("Flask",          fallback: "flask")
    public static let structuredDiscipline = AtlanIcon("CalendarCheck",  fallback: "calendar.badge.checkmark")
    public static let resilience           = AtlanIcon("Mountains",      fallback: "mountain.2")
    public static let athleteCentric       = AtlanIcon("HeartHalf",      fallback: "heart")

    // Disciplines
    public static let swim      = AtlanIcon("SwimmingPool",    fallback: "figure.pool.swim")
    public static let openWater = AtlanIcon("Waves",           fallback: "water.waves")
    public static let run       = AtlanIcon("PersonSimpleRun", fallback: "figure.run")
    public static let cycle     = AtlanIcon("Bicycle",         fallback: "bicycle")
    public static let triathlon = AtlanIcon("Medal",           fallback: "medal")

    // Metrics
    public static let pace      = AtlanIcon("Timer",     fallback: "timer")
    public static let heartRate = AtlanIcon("Heartbeat", fallback: "waveform.path.ecg")
    public static let distance  = AtlanIcon("Path",      fallback: "point.topleft.down.to.point.bottomright.curvepath")
    public static let trend     = AtlanIcon("TrendUp",   fallback: "chart.line.uptrend.xyaxis")

    // UI
    public static let home        = AtlanIcon("House",          fallback: "house")
    public static let menu        = AtlanIcon("List",           fallback: "line.3.horizontal")
    public static let close       = AtlanIcon("X",              fallback: "xmark")
    public static let lightMode   = AtlanIcon("Sun",            fallback: "sun.max")
    public static let darkMode    = AtlanIcon("Moon",           fallback: "moon")
    public static let language    = AtlanIcon("Globe",          fallback: "globe")
    public static let success     = AtlanIcon("CheckCircle",    fallback: "checkmark.circle.fill")
    public static let warning     = AtlanIcon("Warning",        fallback: "exclamationmark.triangle")
    public static let play        = AtlanIcon("Play",           fallback: "play.fill")

    // Session transport. Not in the design system's canonical table — the table
    // predates an executing surface — so these follow its escape clause:
    // "prefer the closest Phosphor match, don't substitute another library."
    public static let pause       = AtlanIcon("Pause",          fallback: "pause.fill")
    public static let skipForward = AtlanIcon("SkipForward",    fallback: "forward.end.fill")
    public static let skipBack    = AtlanIcon("SkipBack",       fallback: "backward.end.fill")

    public static let caretRight  = AtlanIcon("CaretRight",     fallback: "chevron.right")
    public static let caretLeft   = AtlanIcon("CaretLeft",      fallback: "chevron.left")
    public static let arrowRight  = AtlanIcon("ArrowRight",     fallback: "arrow.right")
    public static let externalLink = AtlanIcon("ArrowSquareOut", fallback: "arrow.up.right.square")

    /// The "Why" affordance. Tide-outlined, never Coral — Coral is reserved for
    /// productive gestures; the "Why" is a Sage affordance.
    public static let why = AtlanIcon("Info", fallback: "info")

    // Roots. Same escape clause as the transport glyphs: the canonical table
    // predates a settings surface and a history surface.
    public static let settings = AtlanIcon("Gear",                   fallback: "gearshape")
    public static let history  = AtlanIcon("ClockCounterClockwise",  fallback: "clock.arrow.circlepath")

    // MARK: Rendering

    /// Weight ladder maps to the Liquid → Precision spectrum:
    /// thin/light = decorative & pillar, regular = default UI,
    /// bold = emphasis/close/arrows, fill = active/selected.
    public enum Weight: Sendable {
        case thin, light, regular, bold, fill

        var fontWeight: Font.Weight {
            switch self {
            case .thin:    .ultraLight
            case .light:   .light
            case .regular: .regular
            case .bold:    .bold
            case .fill:    .semibold
            }
        }
    }

    /// Canonical sizes: 16 inline · 24 standard UI · 32 feature card · 48–64 pillar.
    public func image(size: CGFloat = 24, weight: Weight = .regular) -> some View {
        AtlanIconView(icon: self, size: size, weight: weight)
    }
}

private struct AtlanIconView: View {
    let icon: AtlanIcon
    let size: CGFloat
    let weight: AtlanIcon.Weight

    var body: some View {
        Group {
            #if canImport(UIKit)
            if let ui = UIImage(named: icon.assetName(for: weight)) {
                Image(uiImage: ui)
                    .renderingMode(.template)
                    .resizable()
                    .scaledToFit()
            } else {
                fallback
            }
            #else
            fallback
            #endif
        }
        .frame(width: size, height: size)
        .accessibilityHidden(true)   // Icons are decorative; the label carries meaning.
    }

    private var fallback: some View {
        Image(systemName: icon.sfSymbolFallback)
            .resizable()
            .scaledToFit()
            .fontWeight(weight.fontWeight)
    }
}

public enum AtlanIcons {
    /// Every concept in the canonical map, at every shipped weight.
    static var allIcons: [AtlanIcon] {
        [.scientificIntegrity, .structuredDiscipline, .resilience, .athleteCentric,
         .swim, .openWater, .run, .cycle, .triathlon,
         .pace, .heartRate, .distance, .trend,
         .home, .menu, .close, .lightMode, .darkMode, .language,
         .success, .warning, .play, .pause, .skipForward, .skipBack,
         .caretRight, .caretLeft, .arrowRight, .externalLink, .why,
         .settings, .history]
    }

    /// Concept/weight pairs with no vendored asset. Non-empty means a glyph will
    /// silently render as an SF Symbol — the substitution the brand kit forbids.
    public static var missingGlyphs: [String] {
        #if canImport(UIKit)
        allIcons.flatMap { icon in
            [AtlanIcon.Weight.regular, .bold, .fill].compactMap { weight in
                UIImage(named: icon.assetName(for: weight)) == nil
                    ? icon.assetName(for: weight) : nil
            }
        }
        #else
        []
        #endif
    }

    public static func verify() {
        #if DEBUG
        let missing = missingGlyphs
        guard !missing.isEmpty else { return }
        print("""
        🛑 AtlanDesign: \(missing.count) Phosphor glyph(s) missing — SF Symbols
           will stand in, which the brand kit forbids. Missing: \(missing.prefix(8).joined(separator: ", "))
        """)
        #endif
    }
}

#if canImport(UIKit)
import UIKit
#endif
