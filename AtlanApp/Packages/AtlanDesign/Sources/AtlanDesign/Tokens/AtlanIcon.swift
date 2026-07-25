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
//  ⚠️ Open item: Phosphor glyphs are not yet vendored. Until they are, `image()`
//  renders an SF Symbols equivalent and `AtlanIcons.usingFallback` reports true.
//  Resolve by adding the PhosphorSwift package or vendoring the SVG set into
//  Assets.xcassets as template images named `phosphor/<name>`.
//
//  No emoji. No unicode symbols as icons. No hand-drawn SVGs outside assets/.
//

import SwiftUI
import AtlanFoundation

public struct AtlanIcon: Sendable, Equatable, Hashable {

    /// Phosphor icon name, e.g. "SwimmingPool".
    public let phosphorName: String
    /// SF Symbols stand-in used only while Phosphor is unvendored.
    let sfSymbolFallback: String

    private init(_ phosphor: String, fallback: String) {
        self.phosphorName = phosphor
        self.sfSymbolFallback = fallback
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
    public static let caretRight  = AtlanIcon("CaretRight",     fallback: "chevron.right")
    public static let caretLeft   = AtlanIcon("CaretLeft",      fallback: "chevron.left")
    public static let arrowRight  = AtlanIcon("ArrowRight",     fallback: "arrow.right")
    public static let externalLink = AtlanIcon("ArrowSquareOut", fallback: "arrow.up.right.square")

    /// The "Why" affordance. Tide-outlined, never Coral — Coral is reserved for
    /// productive gestures; the "Why" is a Sage affordance.
    public static let why = AtlanIcon("Info", fallback: "info")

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
            if let ui = UIImage(named: "phosphor/\(icon.phosphorName)") {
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
    /// True while Phosphor glyphs are unvendored and SF Symbols stand in.
    public static var usingFallback: Bool {
        #if canImport(UIKit)
        UIImage(named: "phosphor/House") == nil
        #else
        true
        #endif
    }

    public static func verify() {
        #if DEBUG
        guard usingFallback else { return }
        print("""
        ⚠️ AtlanDesign: Phosphor glyphs not vendored — using SF Symbols fallback.
           The brand kit mandates Phosphor and forbids substituting another library.
           Add PhosphorSwift, or vendor the SVG set as `phosphor/<Name>` template
           images in Assets.xcassets.
        """)
        #endif
    }
}

#if canImport(UIKit)
import UIKit
#endif
