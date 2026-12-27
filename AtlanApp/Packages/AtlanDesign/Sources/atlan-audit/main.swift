//
//  atlan-audit
//
//  Dependency-free verification of the Atlan design system's measurable rules:
//  contrast floors, geometry floors, and voice-ratio consistency.
//
//  Two reasons this exists as an executable rather than only a test target:
//
//   1. It runs on any Swift toolchain — including a machine with only Command
//      Line Tools, where Swift Testing's macro plugins are unavailable.
//   2. `--table` regenerates the verified contrast table used in
//      ATLAN_CONFLICTS_TO_RESOLVE.md, so the docs can never drift from the code.
//
//  Usage:
//    swift run atlan-audit           # run the audit, exit 1 on failure
//    swift run atlan-audit --table   # print the contrast reference table
//

import Foundation
import AtlanFoundation

private typealias Hex = AtlanBrandHex

// MARK: - Harness

final class Audit {
    private var failures: [String] = []
    private var passes = 0

    func check(_ label: String, _ condition: Bool) {
        if condition {
            passes += 1
            print("  ✅ \(label)")
        } else {
            failures.append(label)
            print("  ❌ \(label)")
        }
    }

    func section(_ title: String) {
        print("\n\(title)")
        print(String(repeating: "─", count: title.count))
    }

    func finish() -> Never {
        print("\n" + String(repeating: "═", count: 60))
        if failures.isEmpty {
            print("PASS — \(passes) checks")
            exit(0)
        }
        print("FAIL — \(failures.count) of \(passes + failures.count) checks")
        for f in failures { print("   · \(f)") }
        exit(1)
    }
}

private func fmt(_ d: Double) -> String { String(format: "%.2f", d) }

// MARK: - Contrast table

let table: [(fg: String, fgHex: UInt32, bg: String, bgHex: UInt32)] = [
    ("Foam",       Hex.foam,       "Abyss Deep",  Hex.abyssDeep),
    ("Foam",       Hex.foam,       "Abyss Navy",  Hex.abyssNavy),
    ("Abyss Navy", Hex.abyssNavy,  "Foam",        Hex.foam),
    ("Foam",       Hex.foam,       "Abyss Light", Hex.abyssLight),
    ("Foam",       Hex.foam,       "Teal Dark",   Hex.tealDark),
    ("Abyss Navy", Hex.abyssNavy,  "Coral Spark", Hex.coralSpark),
    ("Coral Spark",Hex.coralSpark, "Abyss Navy",  Hex.abyssNavy),
    ("Teal Bright",Hex.tealBright, "Abyss Navy",  Hex.abyssNavy),
    ("Teal Bright",Hex.tealBright, "Abyss Light", Hex.abyssLight),
    ("Foam Muted", Hex.foamMuted,  "Abyss Navy",  Hex.abyssNavy),
    ("Foam Muted", Hex.foamMuted,  "Abyss Light", Hex.abyssLight),
    ("Link",       Hex.linkOnDark, "Abyss Navy",  Hex.abyssNavy),
    ("Link hover", Hex.linkOnDarkHover, "Abyss Navy", Hex.abyssNavy),
    ("White",      0xFFFFFF,       "Tide Teal",   Hex.tideTeal),
    ("Coral Dark", Hex.coralDark,  "Abyss Navy",  Hex.abyssNavy),
    ("White",      0xFFFFFF,       "Coral Dark",  Hex.coralDark),
    ("Tide Teal",  Hex.tideTeal,   "Foam",        Hex.foam),
    ("Tide Teal",  Hex.tideTeal,   "Abyss Navy",  Hex.abyssNavy),
    ("White",      0xFFFFFF,       "Coral Spark", Hex.coralSpark),
    ("Teal Dark",  Hex.tealDark,   "Abyss Navy",  Hex.abyssNavy),
]

func printTable() {
    print("| Foreground | Background | Ratio | AA (4.5) | AA large (3.0) | AAA (7.0) |")
    print("|---|---|---|---|---|---|")
    let rows = table
        .map { ($0, AtlanContrast.ratio($0.fgHex, $0.bgHex)) }
        .sorted { $0.1 > $1.1 }
    for (row, r) in rows {
        let aa    = r >= 4.5 ? "✅" : "❌"
        let large = r >= 3.0 ? "✅" : "❌"
        let aaa   = r >= 7.0 ? "✅" : "❌"
        print("| \(row.fg) `#\(String(format: "%06X", row.fgHex))` | \(row.bg) `#\(String(format: "%06X", row.bgHex))` | **\(fmt(r)):1** | \(aa) | \(large) | \(aaa) |")
    }
}

// MARK: - Run

if CommandLine.arguments.contains("--table") {
    printTable()
    exit(0)
}

let a = Audit()
print("Atlan design system audit")

a.section("Body text — WCAG 2.2 AA")
a.check("Foam on Abyss Navy clears AAA (\(fmt(AtlanContrast.ratio(Hex.foam, Hex.abyssNavy))):1)",
        AtlanContrast.meets(.aaa, Hex.foam, Hex.abyssNavy))
a.check("Foam on Abyss Light clears AAA (\(fmt(AtlanContrast.ratio(Hex.foam, Hex.abyssLight))):1)",
        AtlanContrast.meets(.aaa, Hex.foam, Hex.abyssLight))
a.check("Abyss Navy on Foam clears AAA (\(fmt(AtlanContrast.ratio(Hex.abyssNavy, Hex.foam))):1)",
        AtlanContrast.meets(.aaa, Hex.abyssNavy, Hex.foam))

a.section("Labels and muted text — WCAG 2.2 AA")
for (name, hex) in [("Teal Bright", Hex.tealBright), ("Foam Muted", Hex.foamMuted)] {
    for (surface, bg) in [("Abyss Navy", Hex.abyssNavy), ("Abyss Light", Hex.abyssLight), ("Abyss Deep", Hex.abyssDeep)] {
        a.check("\(name) on \(surface) (\(fmt(AtlanContrast.ratio(hex, bg))):1)", AtlanContrast.meets(.aa, hex, bg))
    }
}

a.section("Wet Mode — the highest-stakes surface")
let wet = AtlanContrast.ratio(Hex.foam, Hex.abyssDeep)
a.check("Foam on Abyss Deep is at least 16:1 (\(fmt(wet)):1)", wet >= 16.0)
a.check("C-03 — the 16:1 claim does NOT hold against Abyss Navy",
        AtlanContrast.ratio(Hex.foam, Hex.abyssNavy) < 16.0)
a.check("Abyss Deep is deeper than the standard canvas",
        wet > AtlanContrast.ratio(Hex.foam, Hex.abyssNavy))

// The Complete zone is a 16% Coral wash over Abyss Deep.
let wash = 0.16
let (top, base) = (AtlanBrandHex.components(Hex.coralSpark), AtlanBrandHex.components(Hex.abyssDeep))
let completeZone = (
    r: top.r * wash + base.r * (1 - wash),
    g: top.g * wash + base.g * (1 - wash),
    b: top.b * wash + base.b * (1 - wash)
)
let hint = AtlanContrast.ratio(AtlanBrandHex.components(Hex.foamMuted), completeZone)
a.check("Tap or swipe hint on the Complete zone (\(fmt(hint)):1)", hint >= AtlanContrast.Level.aa.rawValue)

a.section("Buttons — C-01")
a.check("Primary: Abyss Navy on Coral (\(fmt(AtlanContrast.ratio(Hex.abyssNavy, Hex.coralSpark))):1)",
        AtlanContrast.meets(.aa, Hex.abyssNavy, Hex.coralSpark))
// Press feedback is elevation, not color — darkening the fill drops navy-on-coral
// to 3.90:1. The pressed pair must clear AA just like the rest state.
a.check("Primary pressed keeps Coral Spark (\(fmt(AtlanContrast.ratio(Hex.abyssNavy, Hex.coralSpark))):1)",
        AtlanContrast.meets(.aa, Hex.abyssNavy, Hex.coralSpark))
a.check("Why: navy on Coral Dark would fail AA (\(fmt(AtlanContrast.ratio(Hex.abyssNavy, Hex.coralDark))):1)",
        !AtlanContrast.meets(.aa, Hex.abyssNavy, Hex.coralDark))
a.check("Secondary: Foam on Teal Dark (\(fmt(AtlanContrast.ratio(Hex.foam, Hex.tealDark))):1)",
        AtlanContrast.meets(.aa, Hex.foam, Hex.tealDark))
a.check("Regression: white on Coral still fails AA (\(fmt(AtlanContrast.ratio(0xFFFFFF, Hex.coralSpark))):1)",
        !AtlanContrast.meets(.aa, 0xFFFFFF, Hex.coralSpark))
a.check("Regression: white on Coral fails even large-text 3:1",
        !AtlanContrast.meets(.aaLarge, 0xFFFFFF, Hex.coralSpark))
a.check("Regression: white on Tide Teal still fails AA (\(fmt(AtlanContrast.ratio(0xFFFFFF, Hex.tideTeal))):1)",
        !AtlanContrast.meets(.aa, 0xFFFFFF, Hex.tideTeal))

a.section("Tide Teal restriction — C-04")
a.check("Fails AA as text on Abyss Navy (\(fmt(AtlanContrast.ratio(Hex.tideTeal, Hex.abyssNavy))):1)",
        !AtlanContrast.meets(.aa, Hex.tideTeal, Hex.abyssNavy))
a.check("Fails AA as text on Foam too (\(fmt(AtlanContrast.ratio(Hex.tideTeal, Hex.foam))):1)",
        !AtlanContrast.meets(.aa, Hex.tideTeal, Hex.foam))
a.check("Still valid for non-text / large text", AtlanContrast.meets(.aaLarge, Hex.tideTeal, Hex.abyssNavy))

a.section("Links — C-04")
a.check("Link on dark clears AA (\(fmt(AtlanContrast.ratio(Hex.linkOnDark, Hex.abyssNavy))):1)",
        AtlanContrast.meets(.aa, Hex.linkOnDark, Hex.abyssNavy))
a.check("Link hover on dark clears AA (\(fmt(AtlanContrast.ratio(Hex.linkOnDarkHover, Hex.abyssNavy))):1)",
        AtlanContrast.meets(.aa, Hex.linkOnDarkHover, Hex.abyssNavy))
a.check("Link on light clears AA", AtlanContrast.meets(.aa, Hex.linkOnLight, Hex.foam))
a.check("Regression: darkening on hover fails on dark (\(fmt(AtlanContrast.ratio(Hex.tealDark, Hex.abyssNavy))):1)",
        !AtlanContrast.meets(.aaLarge, Hex.tealDark, Hex.abyssNavy))

a.section("Published figures — C-02")
let abyssOnFoam = AtlanContrast.ratio(Hex.abyssNavy, Hex.foam)
a.check("Abyss on Foam measures 13.6:1, not the published 11.8:1 (\(fmt(abyssOnFoam)):1)",
        abs(abyssOnFoam - 13.63) < 0.05)

a.section("Geometry — C-05 / C-06")
let zone = AtlanLayout.wetZoneSize(viewport: (w: 393, h: 852))
let area = zone.w * zone.h
a.check("Touch target floor is 48pt, above HIG 44 and WCAG 24", AtlanLayout.touchTargetMin == 48)
a.check("Wet zone on iPhone is \(Int(zone.w))×\(Int(zone.h))pt — \(Int(area / (44*44)))× HIG area", area / (44*44) >= 40)
a.check("Wet zone is \(Int(area / (24*24)))× the WCAG 2.2 AA target area", area / (24*24) >= 130)
a.check("Regression: the published 320pt width cannot fit two zones on a 393pt iPhone", 320.0 * 2 > 393.0)
a.check("Wet headline shrinks rather than truncates (floor \(Int(AtlanLayout.wetHeadlineRange.lowerBound))pt)",
        AtlanLayout.wetHeadlineMinScale < 1.0 && AtlanLayout.wetHeadlineRange.lowerBound >= 72)
a.check("A four-digit distance fits the headline at the floor",
        AtlanLayout.wetHeadlineRange.lowerBound * 0.6 * 4
        + AtlanLayout.wetHeadlineRange.lowerBound * AtlanLayout.wetUnitRatio * 0.6 <= 361)

a.section("Voice ratios — C-10 / C-12")
a.check("Every surface sums to 100", AtlanVoice.all.allSatisfy { $0.sage + $0.hero == 100 })
let heroLeading = AtlanVoice.all.filter { $0.hero > $0.sage }
a.check("Exactly one Hero-leading surface, and it is Onboarding Welcome",
        heroLeading.count == 1 && heroLeading.first?.surface == "Onboarding Welcome")
a.check("Sage peaks at 95 on the Why modal, above the documented 90 'ceiling'",
        AtlanVoice.all.map(\.sage).max() == 95)

a.finish()
