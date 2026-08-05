//
//  AtlanApp.swift
//  Atlan
//

import SwiftUI
import AtlanDesign

@main
struct AtlanApp: App {

    init() {
        // Surfaces open asset gaps (C-09 fonts, Phosphor icons, the brand mark)
        // in debug rather than letting them degrade silently in a shipped build.
        AtlanFonts.verify()
        AtlanIcons.verify()
        #if DEBUG
        if !AtlanLogo.hasMark {
            print("🛑 AtlanDesign: the `atlan-mark` asset is missing — the logo "
                  + "will fall back to the type-only wordmark everywhere.")
        }
        #endif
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
