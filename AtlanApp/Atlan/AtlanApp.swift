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
    }

    var body: some Scene {
        WindowGroup {
            RootView()
                // "The ocean is the home." Dark is not a preference here, it is
                // the design. Light mode exists only for PDF/plan export.
                .preferredColorScheme(.dark)
        }
    }
}
