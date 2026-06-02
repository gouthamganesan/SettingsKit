import SwiftUI
import AppKit
import SettingsKit

/// A complete macOS settings window built entirely from SettingsKit's
/// data-driven model. Every control type, persistence, live search, modification
/// dots, per-row reset, validation, banners, palette tiles, and custom rows are
/// exercised here — this file is both the demo and the worked example.
@main
struct SettingsKitDemoApp: App {
    init() {
        // Brand the kit. One line retints banners, hero fallbacks, dots, rings.
        SKTokens.accent = Color(red: 0.15, green: 0.39, blue: 0.92)

        // SPM executables launch as background agents by default; promote to a
        // regular foreground app so the window takes focus and gets a menu bar.
        NSApplication.shared.setActivationPolicy(.regular)
        DispatchQueue.main.async { NSApplication.shared.activate(ignoringOtherApps: true) }
    }

    var body: some Scene {
        WindowGroup("SettingsKit Demo") {
            DemoSettings()
        }
        .windowResizability(.contentSize)
        // Unified titlebar so the chrome blends into the content — the macOS
        // System Settings feel. Pairs with SettingsKit hiding the title text.
        .windowToolbarStyle(.unified)
    }
}
