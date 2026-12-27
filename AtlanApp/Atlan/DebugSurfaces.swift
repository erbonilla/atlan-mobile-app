//
//  DebugSurfaces.swift
//  Atlan
//
//  Direct entry points to surfaces that normally sit behind a gesture, a
//  navigation push, or a notification.
//
//      xcrun simctl launch booted com.atlanperformance.atlan \
//          -atlanDebugSurface sessionDetail
//
//  Launch with no argument for the real app.
//
//  These are DEBUG-only and cannot reach a shipped build.
//
//  ⚠️ Every surface here wires its callbacks for real. An earlier version passed
//  `{ _ in }` to `SessionDetailView.onStart`, so "Start session" fired into an
//  empty closure and appeared broken — and because the surface was the root of
//  its own stack, there was no back button to escape with either. A debug entry
//  point that behaves differently from the real one is worse than no debug entry
//  point: it manufactures bugs that do not exist and hides ones that do.
//

#if DEBUG
import SwiftUI
import AtlanDesign
import AtlanCore

enum DebugSurface: String, CaseIterable, Identifiable {
    case sessionDetail
    case wetMode
    case wetModeWork
    case wetModeRest
    case wetModePaused
    case sessionSummary
    case plan
    case history
    case settings
    case whySourced
    case whyUnsourced
    case swapSheet
    case onboarding
    case onboardingES
    case onboardingCalibrationES
    case onboardingTunedES

    var id: String { rawValue }

    /// Resolved from the launch arguments, if any.
    static var fromLaunchArguments: DebugSurface? {
        allCases.first { CommandLine.arguments.contains($0.rawValue) }
    }
}

/// Hosts a debug surface with working callbacks and a way back out.
struct DebugSurfaceHost: View {
    @State var surface: DebugSurface?
    /// Set when a hosted surface starts a session, so Wet Mode actually opens.
    @State private var wetModeSession: Session?
    /// The outcome of the last run, so a debug launch exercises the same
    /// reporting path the real app records the week from.
    @State private var lastSummary: SessionRunSummary?

    private let model = TodayModel()
    /// Today's session, so a debug launch shows what the athlete would see —
    /// the week's first entry is three days in the past.
    private var sample: Session { model.todaySession ?? model.week.sessions[0] }

    /// A started run, wound forward by completing the first `steps` of it.
    ///
    /// Built with the athlete's real settings, exactly as `WetModeView` builds
    /// its own. An earlier version used `PlanOptions.default` here, so pace
    /// zones appeared to do nothing when reviewed through a debug surface —
    /// a bug in the debug path that looked like a bug in the feature.
    private func run(advancedBy steps: Int) -> SessionRun {
        var run = SessionRun(session: sample, options: TrainingPreferences.planOptions)
        run.start()
        for _ in 0..<steps { run.complete() }
        return run
    }

    private func paused(after steps: Int) -> SessionRun {
        var run = self.run(advancedBy: steps)
        run.pause()
        return run
    }

    /// Warm-up completed, first rep completed, its rest skipped, second rep
    /// skipped — then the athlete stopped.
    private var partialRun: SessionRun {
        var run = SessionRun(session: sample, options: TrainingPreferences.planOptions)
        run.start()
        run.complete()
        run.complete()
        run.skip()
        run.skip()
        run.finish()
        return run
    }

    var body: some View {
        if let surface {
            content(for: surface)
                .overlay(alignment: .top) { exitPill }
                .fullScreenCover(item: $wetModeSession) { session in
                    WetModeView(session: session, language: .english) { summary in
                        lastSummary = summary
                        wetModeSession = nil
                    }
                }
        } else {
            // Falls through to the real app, so "exit debug" is a real exit
            // rather than a relaunch.
            RootView()
        }
    }

    @ViewBuilder
    private func content(for surface: DebugSurface) -> some View {
        switch surface {
        case .sessionDetail:
            NavigationStack {
                SessionDetailView(session: sample, language: .english) { wetModeSession = $0 }
            }
            .tint(Color.atlAccentText)

        case .wetMode:
            WetModeView(session: sample, language: .english) { summary in
                lastSummary = summary
                self.surface = nil
            }

        case .wetModeWork:
            // Mid-set: warm-up done, resting between reps skipped past, so the
            // rep counter and the progress track have something to show.
            WetModeView(session: sample, language: .english, at: run(advancedBy: 3)) { summary in
                lastSummary = summary
                self.surface = nil
            }

        case .wetModeRest:
            // Parked on a rest, where the headline is a live countdown and the
            // right-hand zone reads "skip rest" rather than "complete".
            WetModeView(session: sample, language: .english, at: run(advancedBy: 2)) { summary in
                lastSummary = summary
                self.surface = nil
            }

        case .wetModePaused:
            // The control panel — skip, step back, end — which the athlete
            // reaches by pulling down hard on the display half.
            WetModeView(session: sample, language: .english, at: paused(after: 3), showingControls: true) { summary in
                lastSummary = summary
                self.surface = nil
            }

        case .sessionSummary:
            // A deliberately partial run: two efforts done, one rep and one
            // rest skipped. The tone rule is only testable on the case the
            // product is tempted to editorialise about.
            SessionSummaryView(session: sample, summary: partialRun.summary(), language: .english) {
                self.surface = nil
            }

        case .whySourced:
            WhySheetView(rationaleKey: "why.threshold", language: .english)

        case .whyUnsourced:
            WhySheetView(rationaleKey: "why.metric.recovery", language: .english)

        case .swapSheet:
            if let proposal = StubAdaptationEngine()
                .propose(for: sample, in: model.week, reason: .timeConstrained) {
                Color.atlBackground.ignoresSafeArea()
                    .sheet(isPresented: .constant(true)) {
                        SessionSwapperView(proposal: proposal, language: .english) { _ in self.surface = nil }
                    }
            }

        // The three non-Today roots, opened without the tab bar in the way, so
        // each can be reviewed at full height on its own.
        case .plan:
            PlanView(language: .english, week: model.week, choice: nil) { wetModeSession = $0 }

        case .history:
            HistoryView(language: .english, week: model.week)

        case .settings:
            SettingsView()

        case .onboarding:
            OnboardingView { _ in self.surface = nil }

        case .onboardingES:
            OnboardingView(startingIn: .spanish) { _ in self.surface = nil }

        case .onboardingCalibrationES:
            OnboardingView(startingIn: .spanish, at: .calibration) { _ in self.surface = nil }

        case .onboardingTunedES:
            OnboardingView(startingIn: .spanish, at: .tuned) { _ in self.surface = nil }
        }
    }

    /// Deliberately plain and slightly ugly. It must never be mistaken for
    /// product UI in a screenshot.
    private var exitPill: some View {
        Button {
            wetModeSession = nil
            surface = nil
        } label: {
            Text("DEBUG · exit")
                .font(.system(size: 11, weight: .semibold))
                .foregroundStyle(.black)
                .padding(.horizontal, 10)
                .padding(.vertical, 5)
                .background(Capsule().fill(.yellow))
        }
        .buttonStyle(.plain)
        .padding(.top, 2)
    }
}
#endif
