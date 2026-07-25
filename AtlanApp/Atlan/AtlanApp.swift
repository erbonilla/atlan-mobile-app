//
//  AtlanApp.swift
//  Atlan
//

import SwiftUI
import AtlanDesign

@main
struct AtlanApp: App {

    init() {
        // Surfaces the two open asset gaps (C-09 fonts, Phosphor icons) in debug
        // rather than letting them degrade silently in a shipped build.
        AtlanFonts.verify()
        AtlanIcons.verify()
        // Categories must be registered before anything is scheduled, or the
        // notification loses its action buttons and becomes a plain alert.
        SwapNotifications.shared.register()
    }

    var body: some Scene {
        WindowGroup {
            root
                // "The ocean is the home." Dark is not a preference here, it is
                // the design. Light mode exists only for PDF/plan export.
                .preferredColorScheme(.dark)
        }
    }

    /// In DEBUG the host may open a specific surface from the launch arguments,
    /// and falls through to RootView when there is none. Kept as a property so
    /// the `#if` does not sit inside a modifier chain, where it breaks type
    /// inference for everything applied after it.
    @ViewBuilder
    private var root: some View {
        #if DEBUG
        DebugSurfaceHost(surface: DebugSurface.fromLaunchArguments)
        #else
        RootView()
        #endif
    }
}
