//
//  ContrastTests.swift
//  AtlanFoundationTests
//
//  Every shipped foreground/background pairing is asserted here.
//
//  Rationale: the source design system specifies white-on-Coral for the primary
//  CTA — 2.85:1, which fails WCAG AA and even the 3:1 large-text floor — while
//  the case study claims documented AA conformance. That defect survived design
//  review, code review, and publication. It does not survive a test.
//
//  If you change a brand color or a fill pairing, this suite is the gate.
//

import Testing
@testable import AtlanFoundation

private typealias Hex = AtlanBrandHex
private func ratio(_ a: UInt32, _ b: UInt32) -> Double { AtlanContrast.ratio(a, b) }

// MARK: - Formula

@Suite("Contrast math matches WCAG 2.x")
struct ContrastMath {

    @Test("Black on white is exactly 21:1")
    func extremes() {
        #expect(abs(ratio(0x000000, 0xFFFFFF) - 21.0) < 0.01)
    }

    @Test("A color against itself is 1:1")
    func identity() {
        #expect(abs(ratio(Hex.coralSpark, Hex.coralSpark) - 1.0) < 0.0001)
    }

    @Test("Order does not matter")
    func symmetry() {
        #expect(abs(ratio(Hex.foam, Hex.abyssNavy) - ratio(Hex.abyssNavy, Hex.foam)) < 0.0001)
    }
}

// MARK: - Body text

@Suite("Body text meets WCAG 2.2 AA")
struct BodyTextContrast {

    @Test("Foam on Abyss Navy — the default reading pair")
    func foamOnAbyss() {
        #expect(AtlanContrast.meets(.aaa, Hex.foam, Hex.abyssNavy))
    }

    @Test("Foam on Abyss Light — raised surfaces")
    func foamOnAbyssLight() {
        #expect(AtlanContrast.meets(.aaa, Hex.foam, Hex.abyssLight))
    }

    @Test("Abyss Navy on Foam — light-mode export")
    func abyssOnFoam() {
        #expect(AtlanContrast.meets(.aaa, Hex.abyssNavy, Hex.foam))
    }

    /// C-02: the case study publishes 11.8:1 for this pair. It measures 13.6:1.
    /// Locking the real value so the corrected figure has a source of truth.
    @Test("Abyss on Foam measures 13.6:1, not the published 11.8:1")
    func publishedFigureIsWrong() {
        let measured = ratio(Hex.abyssNavy, Hex.foam)
        #expect(abs(measured - 13.63) < 0.05)
        #expect(measured > 11.8)
    }
}

// MARK: - Wet Mode

@Suite("Wet Mode clears AAA — the highest-stakes surface in the product")
struct WetModeContrast {

    /// C-03: fig-05 attributes 16:1 to Abyss Navy. It comes from Abyss Deep.
    @Test("Foam on Abyss Deep is at least 16:1")
    func foamOnAbyssDeep() {
        #expect(ratio(Hex.foam, Hex.abyssDeep) >= 16.0)
        #expect(AtlanContrast.meets(.aaa, Hex.foam, Hex.abyssDeep))
    }

    @Test("The 16:1 claim does NOT hold against Abyss Navy")
    func notAgainstAbyssNavy() {
        #expect(ratio(Hex.foam, Hex.abyssNavy) < 16.0)
    }

    @Test("Abyss Deep is meaningfully deeper than the standard canvas")
    func deeperThanCanvas() {
        // If these converge, Wet Mode has silently lost its contrast advantage.
        #expect(ratio(Hex.foam, Hex.abyssDeep) > ratio(Hex.foam, Hex.abyssNavy))
    }
}

// MARK: - Buttons

@Suite("Button fills meet AA for their own label color")
struct ButtonContrast {

    @Test("Primary CTA — Abyss Navy on Coral Spark")
    func primary() {
        #expect(AtlanContrast.meets(.aa, Hex.abyssNavy, Hex.coralSpark))
    }

    /// The pressed fill stays Coral Spark because Coral Dark would fail.
    @Test("Primary pressed — Abyss Navy on Coral Dark would fail AA")
    func primaryPressed() {
        #expect(!AtlanContrast.meets(.aa, Hex.abyssNavy, Hex.coralDark))
    }

    @Test("Secondary — Foam on Teal Dark")
    func secondary() {
        #expect(AtlanContrast.meets(.aa, Hex.foam, Hex.tealDark))
    }

    /// Regression guard for C-01. These are the pairings the source design
    /// system specifies today; both fail. If anyone reinstates them, this fails.
    @Test("Regression — the original white-on-fill pairings still fail AA")
    func originalPairingsStillFail() {
        #expect(!AtlanContrast.meets(.aa, 0xFFFFFF, Hex.coralSpark))
        #expect(!AtlanContrast.meets(.aa, 0xFFFFFF, Hex.tideTeal))
    }

    @Test("White on Coral fails even the large-text floor")
    func whiteOnCoralFailsLargeText() {
        #expect(!AtlanContrast.meets(.aaLarge, 0xFFFFFF, Hex.coralSpark))
    }
}

// MARK: - Tide Teal restriction

@Suite("Tide Teal is never used as small text")
struct TideTealRestriction {

    /// The hard rule exists because this pair fails AA. The test documents *why*
    /// the rule exists, so nobody "fixes" the rule by deleting it.
    @Test("Tide Teal fails AA as body text on every brand surface")
    func failsAsBodyText() {
        #expect(!AtlanContrast.meets(.aa, Hex.tideTeal, Hex.abyssNavy))
        // C-04: the source rule is scoped to dark backgrounds only. It fails on
        // Foam too — the rule must be surface-agnostic.
        #expect(!AtlanContrast.meets(.aa, Hex.tideTeal, Hex.foam))
    }

    @Test("Tide Teal remains valid for non-text and large text")
    func validForNonText() {
        #expect(AtlanContrast.meets(.aaLarge, Hex.tideTeal, Hex.abyssNavy))
    }
}

// MARK: - Labels and muted text

@Suite("Small labels and muted text meet AA")
struct SmallTextContrast {

    @Test("On every dark surface", arguments: [Hex.abyssNavy, Hex.abyssLight, Hex.abyssDeep])
    func onDarkSurfaces(surface: UInt32) {
        #expect(AtlanContrast.meets(.aa, Hex.tealBright, surface))
        #expect(AtlanContrast.meets(.aa, Hex.foamMuted, surface))
    }
}

// MARK: - Links

@Suite("Links meet AA in both modes")
struct LinkContrast {

    @Test("Link colors clear AA on the dark canvas")
    func linkOnDark() {
        #expect(AtlanContrast.meets(.aa, Hex.linkOnDark, Hex.abyssNavy))
        #expect(AtlanContrast.meets(.aa, Hex.linkOnDarkHover, Hex.abyssNavy))
    }

    @Test("Link colors clear AA on the light canvas")
    func linkOnLight() {
        #expect(AtlanContrast.meets(.aa, Hex.linkOnLight, Hex.foam))
        #expect(AtlanContrast.meets(.aa, Hex.linkOnLightHover, Hex.foam))
    }

    /// C-04: `a:hover { color: var(--color-teal-dark) }` measures 2.40:1 on the
    /// dark canvas — hovering made links *less* legible.
    @Test("Regression — darkening on hover fails on a dark canvas")
    func darkeningHoverFails() {
        #expect(!AtlanContrast.meets(.aaLarge, Hex.tealDark, Hex.abyssNavy))
    }
}

// MARK: - Geometry

@Suite("Geometry floors hold")
struct LayoutFloors {

    @Test("Touch targets exceed HIG and WCAG minimums")
    func touchTarget() {
        #expect(AtlanLayout.touchTargetMin >= 44)   // Apple HIG
        #expect(AtlanLayout.touchTargetMin >= 24)   // WCAG 2.2 AA (2.5.8)
        #expect(AtlanLayout.touchTargetMin == 48)   // Atlan standard
    }

    /// C-05/C-06: on a 393 × 852 pt iPhone a quarter-viewport zone is
    /// ≈196 × 400 pt — ≈40× the HIG minimum target area, ≈136× the WCAG AA one.
    @Test("Wet Mode swipe zones dwarf the platform minimums")
    func wetZone() {
        let zone = AtlanLayout.wetZoneSize(viewport: (w: 393, h: 852))
        let area = zone.w * zone.h

        #expect(area / (44 * 44) >= 40)
        #expect(area / (24 * 24) >= 130)
        #expect(zone.w >= AtlanLayout.touchTargetMin)
        #expect(zone.h >= AtlanLayout.touchTargetMin)
    }

    /// The source spec's literal dimensions cannot fit two side-by-side zones.
    @Test("Regression — the published 320pt zone width does not fit an iPhone")
    func publishedWidthDoesNotFit() {
        #expect(320.0 * 2 > 393.0)
    }

    /// The floor is set by what actually fits, not by a round number. The
    /// original 104pt was derived from a three-digit "100m" and truncated a
    /// four-digit distance on the first simulator run.
    @Test("Wet Mode headline shrinks rather than truncates")
    func headlineShrink() {
        #expect(AtlanLayout.wetHeadlineMinScale < 1.0)
        #expect(AtlanLayout.wetHeadlineRange.lowerBound >= 72)
    }

    @Test("A four-digit distance plus its unit fits at the floor")
    func fourDigitDistanceFits() {
        let floor = AtlanLayout.wetHeadlineRange.lowerBound
        let digits = floor * 0.6 * 4
        let unit = floor * AtlanLayout.wetUnitRatio * 0.6
        #expect(digits + unit <= 361)   // 393pt device minus gutters
    }
}

// MARK: - Voice

@Suite("Voice ratios are internally consistent")
struct VoiceRatios {

    @Test("Every surface's ratio sums to 100")
    func sumTo100() {
        for voice in AtlanVoice.all {
            #expect(voice.sage + voice.hero == 100, "\(voice.surface) does not sum to 100")
        }
    }

    /// C-10: the deep dive labels onboarding 55 Sage / 45 Hero while its own
    /// prose says "the only surface where Hero leads." Encoded per the prose.
    @Test("Onboarding Welcome is the only Hero-leading surface")
    func onlyHeroLeadingSurface() {
        let heroLeading = AtlanVoice.all.filter { $0.hero > $0.sage }
        #expect(heroLeading.count == 1)
        #expect(heroLeading.first?.surface == "Onboarding Welcome")
    }

    /// C-12: the "ceiling" was documented as 90/10, but the Why modal runs 95/5.
    /// Recorded as a range rather than a ceiling.
    @Test("Sage peaks at the Why modal, above the documented 90 ceiling")
    func sagePeak() {
        let maxSage = AtlanVoice.all.map(\.sage).max()
        #expect(maxSage == 95)
        #expect(AtlanVoice.whyModal.sage == maxSage)
    }
}
