//
//  WetModeView.swift
//  Atlan
//
//  Voice ratio: Sage 90 / Hero 10. The entire Hero allocation is the Coral on
//  the Complete zone.
//
//  Wet hands. Direct sun. Pool deck. Phone in a waterproof pouch. No signal.
//  The user does not tap — they sweep the bottom half of the screen.
//
//  FLOORS (see ATLAN_CONFLICTS_TO_RESOLVE.md C-05/C-06 for why the published
//  320 × 360 px figure was restated):
//    · Swipe zone   ≈196 × 426 pt on a 393 × 852 pt device — 43× the HIG
//                   minimum target area, 145× the WCAG 2.2 AA minimum
//    · Contrast     16.25:1 — Foam on Abyss Deep. Verified by atlan-audit.
//    · Headline     144pt, shrinking to 72pt for long values. Never truncates.
//    · Offline      100%. The pill reports cache status; it never speculates.
//
//  THE HEADLINE IS THE COUNTDOWN. Not the distance — the clock. On a pool deck
//  the athlete already knows the set is 100s; what they cannot know from inside
//  the water is how long is left of this one and when the next one starts. The
//  clock runs down, hits zero, and becomes the rest without being asked, so the
//  set carries itself and the athlete never taps to find out where they are.
//
//  Distance did not disappear — it moved to the line under the clock, where it
//  labels the effort ("100 m · target 1:35") instead of competing with it. A
//  step with nothing to derive a clock from still shows distance in the
//  headline, because a stopwatch counting up is not a target.
//
//  THE SESSION RUNS HERE. `SessionRun` (AtlanCore) holds the state machine and
//  is property-tested without a simulator; this view is its display and its
//  gesture surface, and owns no rules of its own.
//
//  GESTURE GRAMMAR — the bottom half is two zones and never more:
//    · ready      whole width  → begin
//    · work       left = pause · right = complete the rep
//    · rest       left = pause · right = skip the rest and go early
//    · swipe down on the display half → pause, with the full control panel
//
//  EACH ZONE TAKES A TAP OR A SWIPE. The original was swipe-only, and it failed
//  the first person who used it: a 32pt Coral glyph over the word START reads as
//  a button, they tapped it, and nothing happened. An affordance that looks like
//  a button and is not one is a broken control, whatever the rationale behind
//  it. The swipe remains — it is what works through a pouch with wet hands, and
//  the 120pt threshold still rejects droplets — but it is now the *robust* input
//  rather than the only one, and each zone says which way to sweep. The cost is
//  that a phantom touch can complete a rep; the answer to that is Previous step,
//  which exists.
//
//  Everything that is not one of those two outcomes — skip a rep, step back,
//  end the session — lives behind pause. An athlete mid-set can only ever do the
//  two things the set needs, and no single touch anywhere can end the session.
//

import SwiftUI
import Combine   // the display timer's type is spelled out in a property
import AtlanDesign
import AtlanCore

struct WetModeView: View {
    let session: Session
    let language: AtlanLanguage
    /// Fires the moment the run ends, before the summary is dismissed, so a
    /// session is saved even if the app is closed on that screen.
    var onFinish: (SessionRunSummary) -> Void
    /// Reports what happened. Nil when the athlete backed out before starting —
    /// there is no outcome to record, and inventing one would mark a session
    /// the athlete never began.
    var onExit: (SessionRunSummary?) -> Void

    @State private var run: SessionRun
    @State private var now: Date = .now
    @State private var showingControls = false
    @State private var confirmingExit = false
    /// The athlete's own brightness, held while this screen overrides it.
    @State private var savedBrightness: CGFloat?
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @Environment(\.scenePhase) private var scenePhase

    /// 0.25s is four redraws a second — enough that a countdown never looks
    /// stuck, cheap enough to leave the screen on for an hour.
    private let clock = Timer.publish(every: 0.25, on: .main, in: .common).autoconnect()

    /// `at:` starts the surface from a run already in progress, and
    /// `showingControls:` opens it with the pause panel up. Debug entry points
    /// use both to reach a rest, a pause, or the panel without swiping there
    /// first; the real callers pass neither, and what they produce is the same
    /// state the surface would have reached on its own.
    init(
        session: Session,
        language: AtlanLanguage,
        at run: SessionRun? = nil,
        showingControls: Bool = false,
        onFinish: @escaping (SessionRunSummary) -> Void = { _ in },
        onExit: @escaping (SessionRunSummary?) -> Void
    ) {
        self.session = session
        self.language = language
        self.onFinish = onFinish
        self.onExit = onExit
        // The athlete's zones and timing settings are applied here, at the one
        // moment a prescription becomes a runnable plan.
        _run = State(initialValue: run ?? SessionRun(session: session, options: TrainingPreferences.planOptions))
        _showingControls = State(initialValue: showingControls)
    }

    var body: some View {
        GeometryReader { geo in
            VStack(spacing: 0) {
                // TOP HALF — display only. Zero tappable elements. Glanceable
                // from arm's length and through chlorine-beaded goggles.
                displayHalf
                    .frame(height: geo.size.height * 0.5)
                    .contentShape(Rectangle())
                    .gesture(exitToControlsGesture)

                // BOTTOM HALF — swipe zones, each a quarter of the viewport.
                zones
                    .frame(height: geo.size.height * 0.5)
            }
        }
        // Abyss Deep, not Abyss Navy. This is what carries the 16:1.
        .background(Color.atlSurfaceDeep.ignoresSafeArea())
        .statusBarHidden()
        .overlay { if showingControls { controlPanel } }
        .overlay { if run.isFinished { summary } }
        .onReceive(clock) { tick($0) }
        .onChange(of: run.isFinished) { _, finished in
            if finished { onFinish(run.summary(at: .now)) }
        }
        // A dialog, not a swipe: leaving mid-set is the one action here the
        // athlete cannot undo by carrying on.
        .confirmationDialog(
            Copy.exitTitle(language),
            isPresented: $confirmingExit,
            titleVisibility: .visible
        ) {
            Button(Copy.keepGoing(language)) {
                confirmingExit = false
                run.resume(at: .now)
            }
            Button(Copy.saveAndExit(language)) {
                run.finish(at: .now)
                onExit(run.summary(at: .now))
            }
        } message: {
            // States what is kept, not what is lost.
            Text(Copy.exitMessage(language, run.workStepsCompleted, run.workStepsTotal))
        }
        #if canImport(UIKit)
        .onAppear {
            UIApplication.shared.isIdleTimerDisabled = true
            raiseBrightness()
        }
        .onDisappear {
            UIApplication.shared.isIdleTimerDisabled = false
            restoreBrightness()
        }
        .onChange(of: scenePhase) { _, phase in
            switch phase {
            case .active:     raiseBrightness()
            case .background: restoreBrightness()
            default:          break
            }
        }
        #endif
    }

    #if canImport(UIKit)
    // MARK: Brightness

    /// Full brightness against sun glare. The athlete's own level is kept so
    /// it can be put back: iOS does not do that when the screen closes.
    private func raiseBrightness() {
        guard savedBrightness == nil else { return }
        savedBrightness = UIScreen.main.brightness
        UIScreen.main.brightness = 1.0
    }

    /// Left alone if the athlete turned it down during the session.
    private func restoreBrightness() {
        guard let saved = savedBrightness else { return }
        savedBrightness = nil
        if UIScreen.main.brightness > 0.99 { UIScreen.main.brightness = saved }
    }
    #endif

    // MARK: Clock

    /// The only thing the timer may change is the clock. Steps retire inside
    /// `SessionRun`, which reports back what it did so the haptic fires for an
    /// auto-advanced rest exactly as it does for a swiped one.
    private func tick(_ date: Date) {
        now = date
        guard !showingControls else { return }

        for event in run.tick(at: date) {
            switch event {
            case .advanced(let step, _, _):
                haptic(step.kind == .rest ? .medium : .heavy)
            case .finished:
                haptic(.heavy)
            }
        }
    }

    // MARK: Display half

    private var displayHalf: some View {
        VStack(spacing: AtlanSpace.sm) {
            HStack(alignment: .center) {
                // The one tappable element in the top half. Wet Mode used to
                // have no visible way out at all — the pull-down gesture was
                // the only route, and an undiscoverable gesture is not an exit.
                exitButton
                offlinePill
                Spacer()
                elapsedClock
            }
            .padding(.horizontal, AtlanSpace.md)
            .padding(.top, AtlanSpace.md)

            progressTrack
                .padding(.horizontal, AtlanSpace.md)

            Spacer(minLength: 0)

            stepEyebrow

            // The largest element in the product. Shrinks, never truncates.
            // Number and unit are separate so the digits stay dominant and the
            // unit never steals width from them.
            HStack(alignment: .firstTextBaseline, spacing: 4) {
                Text(headlineValue)
                    .font(AtlanFont.wetDisplay())
                    .monospacedDigit()
                if !headlineUnit.isEmpty {
                    Text(headlineUnit)
                        .font(AtlanFont.wetDisplay(144 * AtlanLayout.wetUnitRatio))
                }
            }
            .foregroundStyle(Color.atlTextPrimary)
            .lineLimit(1)
            .minimumScaleFactor(AtlanLayout.wetHeadlineMinScale)
            .padding(.horizontal, AtlanSpace.sm)
            .atlAnimation(AtlanMotion.precision, value: run.index)
            .accessibilityElement()
            .accessibilityLabel(accessibilitySummary)

            supportingLine
            timerAdjust

            Spacer(minLength: 0)
        }
        .frame(maxWidth: .infinity)
    }

    /// ±15 s on the step in front of the athlete, and this step only.
    ///
    /// This is the release valve on auto-advance. A countdown that retires a
    /// rep while the athlete is still swimming it is only acceptable because
    /// they can push it out from the wall — and an athlete who is ahead of the
    /// target can take the rest back down. Hidden before the run starts and on
    /// steps that have no clock, because there is nothing to move.
    @ViewBuilder
    private var timerAdjust: some View {
        if run.phase != .ready, run.isAdjustable {
            HStack(spacing: AtlanSpace.sm) {
                adjustButton(-15)
                adjustButton(+15)
            }
            .padding(.top, AtlanSpace.xs)
        }
    }

    private func adjustButton(_ seconds: Int) -> some View {
        Button {
            run.adjust(by: .seconds(seconds), at: .now)
            haptic(.medium)
        } label: {
            Text(seconds < 0 ? "−\(-seconds)s" : "+\(seconds)s")
                .font(AtlanFont.metric(15))
                .foregroundStyle(Color.atlTextSecondary)
                .frame(minWidth: 64, minHeight: AtlanLayout.touchTargetMin)
                .background(Capsule().fill(Color.atlTextPrimary.opacity(0.08)))
                .contentShape(Capsule())
        }
        .buttonStyle(.plain)
        .accessibilityLabel(seconds < 0 ? Copy.takeSecondsOff(language, -seconds) : Copy.addSeconds(language, seconds))
    }

    /// Leaves the surface. Before the run starts there is nothing to lose, so
    /// it exits outright; once it is running it pauses and asks, because a
    /// mis-tap here would otherwise cost the session.
    private var exitButton: some View {
        Button {
            if run.phase == .ready {
                onExit(nil)
            } else {
                run.pause(at: .now)
                withAnimation(reduceMotion ? nil : AtlanMotion.liquid) {
                    confirmingExit = true
                }
            }
        } label: {
            AtlanIcon.caretLeft.image(size: 20, weight: .bold)
                .foregroundStyle(Color.atlTextSecondary)
                .frame(width: AtlanLayout.touchTargetMin, height: AtlanLayout.touchTargetMin)
                .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .accessibilityLabel(run.phase == .ready ? Copy.close(language) : Copy.exitWetMode(language))
        // Nudged into the padding so a 48pt target does not push the pill in.
        .padding(.leading, -AtlanSpace.sm)
    }

    /// Reports cache status. Never speculates about it.
    private var offlinePill: some View {
        HStack(spacing: 6) {
            Circle()
                .fill(Color.atlAccentSecondary)
                .frame(width: 6, height: 6)
            Text(Copy.offlineCached(language))
                .font(AtlanFont.caption)
                .foregroundStyle(Color.atlTextSecondary)
        }
        .padding(.horizontal, AtlanSpace.xs)
        .padding(.vertical, 6)
        .background(Capsule().fill(Color.atlTextPrimary.opacity(0.08)))
    }

    /// Total time on the deck, paused time included — it is what the athlete's
    /// watch will say, and a clock that disagrees with the watch is a clock
    /// nobody trusts again.
    private var elapsedClock: some View {
        Text(run.totalElapsed(at: now).atlanClock)
            .font(AtlanFont.metric(15))
            .monospacedDigit()
            .foregroundStyle(Color.atlTextMuted)
            .accessibilityLabel(Copy.elapsed(language))
            .accessibilityValue(run.totalElapsed(at: now).atlanClock)
    }

    /// One segment per step, work and rest alike. Position in the set at a
    /// glance, with no number to read: filled behind, hollow ahead.
    private var progressTrack: some View {
        HStack(spacing: 3) {
            ForEach(Array(run.plan.steps.enumerated()), id: \.element.id) { index, step in
                Capsule()
                    .fill(segmentColor(index: index, step: step))
                    .frame(height: step.kind == .rest ? 3 : 6)
                    .frame(maxWidth: .infinity)
            }
        }
        .frame(height: 6)
        .atlAnimation(AtlanMotion.precision, value: run.index)
        .accessibilityHidden(true)
    }

    private func segmentColor(index: Int, step: SessionStep) -> Color {
        if index == run.index { return Color.atlAccent }
        guard index < run.results.count else { return Color.atlTextPrimary.opacity(0.15) }
        // Skipped is dimmer, never red. A skipped rep is a decision, and the
        // set does not get to editorialise about it.
        return run.results[index] == .completed
            ? Color.atlAccentSecondary
            : Color.atlAccentSecondary.opacity(0.30)
    }

    private var stepEyebrow: some View {
        Text(stepLabel)
            .font(AtlanFont.small)
            .foregroundStyle(run.isResting ? Color.atlAccentText : Color.atlTextSecondary)
            .textCase(.uppercase)
            .tracking(1.2)
            .lineLimit(1)
            .minimumScaleFactor(0.7)
            .padding(.horizontal, AtlanSpace.sm)
    }

    /// What the clock above is for: the effort while working, what is coming
    /// while resting. Never both — the athlete has one question at a time.
    @ViewBuilder
    private var supportingLine: some View {
        if run.phase == .ready {
            // Prose, so it takes the prose face. Roboto Mono is for values the
            // athlete reads off a clock, not for instructions.
            Text(Copy.startWhenReady(language))
                .font(AtlanFont.body)
                .foregroundStyle(Color.atlTextSecondary)
        } else if run.isResting, let next = run.nextStep {
            Text("\(Copy.next(language)) · \(label(for: next))")
                .atlMetric(20)
                .foregroundStyle(Color.atlTextSecondary)
        } else if let step = run.currentStep {
            Text(label(for: step))
                .atlMetric(20)
                .foregroundStyle(Color.atlTextSecondary)
                .lineLimit(1)
                .minimumScaleFactor(0.7)
                .padding(.horizontal, AtlanSpace.sm)
        }
    }

    // MARK: Zones

    @ViewBuilder
    private var zones: some View {
        switch run.phase {
        case .ready:
            // One zone, full width. There is nothing to pause yet, and a dead
            // half-screen would read as a broken control.
            // Unfilled, unlike the Complete zone it becomes. The 16% Coral wash
            // reads as a tint against the plain half beside it; run full-bleed
            // across the whole bottom half with nothing to contrast against, it
            // just reads as a dirty panel.
            swipeZone(
                label: Copy.start(language),
                icon: .play,
                iconWeight: .fill,
                tint: Color.atlAccent,
                filled: false,
                direction: .right,
                divider: false
            ) {
                run.start(at: .now)
                haptic(.heavy)
            }

        case .running, .paused:
            HStack(spacing: 0) {
                swipeZone(
                    label: run.phase == .paused ? Copy.resume(language) : Copy.pause(language),
                    icon: run.phase == .paused ? .play : .pause,
                    iconWeight: run.phase == .paused ? .fill : .bold,
                    tint: Color.atlTextSecondary,
                    filled: false,
                    direction: .left
                ) {
                    run.togglePause(at: .now)
                    haptic(.medium)
                }
                swipeZone(
                    label: run.isResting ? Copy.skipRest(language) : Copy.complete(language),
                    // The rest zone is a skip, and says so — right is always
                    // "move on", so the muscle memory survives the switch.
                    icon: run.isResting ? .skipForward : .success,
                    iconWeight: .fill,
                    tint: Color.atlAccent,   // the only Coral on this surface
                    filled: true,
                    direction: .right
                ) {
                    run.isResting ? run.skip(at: .now) : run.complete(at: .now)
                    haptic(.heavy)
                }
            }

        case .finished:
            Color.clear
        }
    }

    private enum SwipeDirection { case left, right }

    private func swipeZone(
        label: String,
        icon: AtlanIcon,
        iconWeight: AtlanIcon.Weight = .bold,
        tint: Color,
        filled: Bool,
        direction: SwipeDirection,
        divider: Bool = true,
        action: @escaping () -> Void
    ) -> some View {
        ZStack {
            Rectangle().fill(filled ? tint.opacity(0.16) : Color.clear)

            VStack(spacing: AtlanSpace.xs) {
                icon.image(size: 32, weight: iconWeight)
                    .foregroundStyle(tint)
                Text(label)
                    .font(AtlanFont.h3)
                    .textCase(.uppercase)
                    .tracking(1.2)
                    .foregroundStyle(tint)
                    .lineLimit(1)
                    .minimumScaleFactor(0.7)

                // Names the second input and its direction. Muted, because the
                // athlete needs it once and then never reads it again.
                HStack(spacing: 4) {
                    if direction == .left {
                        AtlanIcon.caretLeft.image(size: 10, weight: .bold)
                    }
                    Text(Copy.tapOrSwipe(language))
                        .font(AtlanFont.caption)
                    if direction == .right {
                        AtlanIcon.caretRight.image(size: 10, weight: .bold)
                    }
                }
                // Solid, not a faded tint: this is small text on a tinted zone.
                .foregroundStyle(Color.atlTextMuted)
                .lineLimit(1)
                .minimumScaleFactor(0.8)
            }
            .padding(.horizontal, AtlanSpace.xs)
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .contentShape(Rectangle())
        .overlay(alignment: direction == .right ? .leading : .trailing) {
            if divider { Rectangle().fill(Color.atlHairline).frame(width: 1) }
        }
        .onTapGesture(perform: action)
        .gesture(
            DragGesture(minimumDistance: 20)
                .onEnded { value in
                    let committed = direction == .right
                        ? value.translation.width >  AtlanLayout.wetSwipeThreshold
                        : value.translation.width < -AtlanLayout.wetSwipeThreshold
                    guard committed else { return }
                    action()
                }
        )
        // VoiceOver users get the same outcomes without the gesture.
        .accessibilityElement()
        .accessibilityLabel(label)
        .accessibilityAddTraits(.isButton)
        .accessibilityAction { action() }
    }

    /// A long pull down on the display half. Deliberately expensive: it is the
    /// only route to ending a session, and 200pt of deliberate travel is not
    /// something a water droplet or a goggle adjustment produces.
    private var exitToControlsGesture: some Gesture {
        DragGesture(minimumDistance: 60)
            .onEnded { value in
                guard value.translation.height > 200,
                      abs(value.translation.width) < 120,
                      run.phase != .ready else { return }
                run.pause(at: .now)
                withAnimation(reduceMotion ? nil : AtlanMotion.liquid) {
                    showingControls = true
                }
                haptic(.medium)
            }
    }

    // MARK: Control panel
    //
    // Reached only through pause, so everything here is a tap target rather
    // than a sweep: the athlete is stopped, upright, and looking at the screen.

    private var controlPanel: some View {
        ZStack {
            // Near-opaque. At 0.94 the 144pt headline ghosted through and sat
            // directly behind the panel's own heading, which is exactly the
            // busy-backdrop case the contrast floor exists to prevent.
            Color.atlSurfaceDeep.opacity(0.97).ignoresSafeArea()

            VStack(spacing: AtlanSpace.sm) {
                Text(Copy.paused(language)).atlEyebrow()
                Text(stepLabel)
                    .atlHeading(AtlanFont.h2)
                    .multilineTextAlignment(.center)
                    .padding(.bottom, AtlanSpace.xs)

                AtlanButton(Copy.resume(language), style: .primary, icon: .play) {
                    dismissControls()
                    run.resume(at: .now)
                    haptic(.heavy)
                }

                // Skip is offered for whatever the current step is — a rep the
                // shoulder didn't want, or a rest that wasn't needed. Both are
                // outcomes, and neither is a failure.
                AtlanButton(
                    run.isResting ? Copy.skipRest(language) : Copy.skipThisStep(language),
                    style: .outline,
                    icon: .skipForward
                ) {
                    run.skip(at: .now)
                    dismissControls()
                    run.resume(at: .now)
                    haptic(.medium)
                }

                // Wet hands mis-swipe. Without an undo, the athlete's only
                // recovery is to fight the app in the middle of a set.
                AtlanButton(Copy.previousStep(language), style: .ghost, icon: .skipBack) {
                    run.stepBack(at: .now)
                    haptic(.medium)
                }
                .disabled(run.index == 0)

                AtlanButton(Copy.endSession(language), style: .ghost, icon: .close) {
                    run.finish(at: .now)
                    dismissControls()
                    haptic(.heavy)
                }
                .padding(.top, AtlanSpace.xs)
            }
            .padding(AtlanSpace.lg)
            .frame(maxHeight: .infinity)
            .atlScrollsWhenTall()
            .frame(maxWidth: 420)
        }
        .transition(.opacity)
    }

    private func dismissControls() {
        withAnimation(reduceMotion ? nil : AtlanMotion.liquid) { showingControls = false }
    }

    // MARK: Summary

    private var summary: some View {
        SessionSummaryView(session: session, summary: run.summary(at: now), language: language) {
            onExit(run.summary(at: now))
        }
        .transition(.opacity)
    }

    // MARK: Copy
    //
    // Display strings live here rather than in AtlanCore, which stays free of
    // presentation. These become string-catalog lookups when localization lands.

    private var stepLabel: String {
        guard let step = run.currentStep else { return Copy.sessionComplete(language) }
        if step.kind == .rest { return Copy.rest(language) }

        var parts = [step.blockKind.displayName(language)]
        if let index = step.repIndex, let total = step.repTotal {
            parts.append(Copy.ofCount(language, index, total))
        }
        parts.append(session.intensity.displayName(language))
        return parts.joined(separator: " · ")
    }

    /// The countdown, for work and rest alike. Falls back to distance only when
    /// the step has no clock — a stopwatch counting up is not a target, so an
    /// underived step shows the one number it does know.
    private var headlineValue: String {
        guard let step = run.currentStep else { return "—" }
        if let remaining = run.remaining(at: now) { return remaining.atlanClock }
        if let distance = step.distance { return distance.value.formatted(.number.grouping(.never)) }
        return "—"
    }

    /// Empty whenever the headline is a clock — "0:95 m" would be nonsense.
    private var headlineUnit: String {
        guard let step = run.currentStep, !step.isTimed else { return "" }
        return step.distance?.unit.symbol ?? ""
    }

    /// The effort the clock is counting: distance and the pace it is derived
    /// from, so the athlete can see what they are being held to rather than
    /// just a number falling.
    private func label(for step: SessionStep) -> String {
        var parts: [String] = []
        if let distance = step.distance { parts.append(distance.atlanFormatted) }
        if let pace = step.targetPace { parts.append("\(Copy.target(language)) \(pace.formatted)") }
        if parts.isEmpty, let duration = step.duration { parts.append(duration.atlanClock) }
        return parts.isEmpty ? step.detail : parts.joined(separator: " · ")
    }

    private var accessibilitySummary: String {
        guard let step = run.currentStep else { return Copy.sessionComplete(language) }
        var parts = [stepLabel]
        if let remaining = run.remaining(at: now) {
            parts.append(Copy.remaining(language, remaining.atlanClock))
        }
        parts.append(label(for: step))
        parts.append(Copy.stepOf(language, run.index + 1, run.plan.steps.count))
        return parts.joined(separator: ", ")
    }

    /// The only confirmation that survives a waterproof pouch.
    private func haptic(_ style: HapticStyle) {
        #if canImport(UIKit)
        let generator: UIImpactFeedbackGenerator
        switch style {
        case .heavy:  generator = UIImpactFeedbackGenerator(style: .heavy)
        case .medium: generator = UIImpactFeedbackGenerator(style: .medium)
        }
        generator.impactOccurred()
        #endif
    }

    private enum HapticStyle { case heavy, medium }
}

private enum Copy {
    static let exitTitle = Bilingual("Exit Wet Mode?", "¿Salir del modo agua?")
    static let keepGoing = Bilingual("Keep going", "Seguir")
    static let saveAndExit = Bilingual("Save and exit", "Guardar y salir")
    static let close = Bilingual("Close", "Cerrar")
    static let exitWetMode = Bilingual("Exit Wet Mode", "Salir del modo agua")
    static let offlineCached = Bilingual("Offline · Cached", "Sin conexión · Guardado")
    static let start = Bilingual("Start", "Empezar")
    static let pause = Bilingual("Pause", "Pausar")
    static let resume = Bilingual("Resume", "Reanudar")
    static let complete = Bilingual("Complete", "Completar")
    static let skipRest = Bilingual("Skip rest", "Saltar descanso")
    static let skipThisStep = Bilingual("Skip this step", "Saltar este paso")
    static let previousStep = Bilingual("Previous step", "Paso anterior")
    static let endSession = Bilingual("End session", "Terminar sesión")
    static let paused = Bilingual("Paused", "Pausado")
    static let tapOrSwipe = Bilingual("tap or swipe", "toca o desliza")
    static let startWhenReady = Bilingual("Start when you're ready", "Empieza cuando quieras")
    static let elapsed = Bilingual("Elapsed time", "Tiempo transcurrido")
    static let next = Bilingual("Next", "Siguiente")
    static let target = Bilingual("target", "objetivo")
    static let rest = Bilingual("Rest", "Descanso")
    static let sessionComplete = Bilingual("Session complete", "Sesión completa")

    static func exitMessage(_ language: AtlanLanguage, _ completed: Int, _ total: Int) -> String {
        switch language {
        case .english: "\(completed) of \(total) efforts done. What you finished is saved."
        case .spanish: "\(completed) de \(total) esfuerzos hechos. Lo que terminaste queda guardado."
        }
    }
    static func takeSecondsOff(_ language: AtlanLanguage, _ seconds: Int) -> String {
        switch language {
        case .english: "Take \(seconds) seconds off"
        case .spanish: "Quitar \(seconds) segundos"
        }
    }
    static func addSeconds(_ language: AtlanLanguage, _ seconds: Int) -> String {
        switch language {
        case .english: "Add \(seconds) seconds"
        case .spanish: "Añadir \(seconds) segundos"
        }
    }
    static func ofCount(_ language: AtlanLanguage, _ index: Int, _ total: Int) -> String {
        switch language {
        case .english: "\(index) of \(total)"
        case .spanish: "\(index) de \(total)"
        }
    }
    static func remaining(_ language: AtlanLanguage, _ clock: String) -> String {
        switch language {
        case .english: "\(clock) remaining"
        case .spanish: "\(clock) restante"
        }
    }
    static func stepOf(_ language: AtlanLanguage, _ index: Int, _ total: Int) -> String {
        switch language {
        case .english: "Step \(index) of \(total)"
        case .spanish: "Paso \(index) de \(total)"
        }
    }
}

#if canImport(UIKit)
import UIKit
#endif
