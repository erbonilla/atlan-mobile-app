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

    private let model = TodayModel()
    private var sample: Session { model.week.sessions[0] }

    var body: some View {
        if let surface {
            content(for: surface)
                .overlay(alignment: .top) { exitPill }
                .fullScreenCover(item: $wetModeSession) { session in
                    WetModeView(session: session) { wetModeSession = nil }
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
                SessionDetailView(session: sample) { wetModeSession = $0 }
            }
            .tint(Color.atlAccentSecondary)

        case .wetMode:
            WetModeView(session: sample) { self.surface = nil }

        case .whySourced:
            WhySheetView(rationaleKey: "why.threshold")

        case .whyUnsourced:
            WhySheetView(rationaleKey: "why.metric.recovery")

        case .swapSheet:
            if let proposal = StubAdaptationEngine()
                .propose(for: sample, in: model.week, reason: .timeConstrained) {
                Color.atlBackground.ignoresSafeArea()
                    .sheet(isPresented: .constant(true)) {
                        SessionSwapperView(proposal: proposal) { _ in self.surface = nil }
                    }
            }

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
