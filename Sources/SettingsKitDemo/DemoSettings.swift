import SwiftUI
import SettingsKit

/// The whole demo settings window — six panes across three sidebar groups,
/// touching every SettingsKit control and feature.
struct DemoSettings: View {
    var body: some View {
        SettingsRootView(
            appName: "SettingsKit",
            appSubtitle: "Demo App",
            logo: Image(systemName: "slider.horizontal.3"),
            // Window sizing. `width`/`sidebarWidth` each accept:
            //   .fixed(W)                          → pinned, not user-resizable
            //   .resizable(min: …, ideal: …, max: …) → draggable within a range
            // This demo pins both. To let users resize the window instead, swap to:
            //   width: .resizable(min: 760, ideal: 840, max: 1100),
            // (and likewise sidebarWidth: .resizable(min: 200, ideal: 220, max: 300)).
            // A fixed width also disables the zoom button + full-screen, and a
            // fixed sidebarWidth locks the divider so it can't be dragged.
            width: .fixed(860),
            sidebarWidth: .fixed(232)
        ) {
            generalPane
            appearancePane
            textPane
            privacyPane
            advancedPane
            aboutPane
        }
    }

    // MARK: - General

    private var generalPane: SettingsPane {
        SettingsPane(
            "General",
            systemImage: "gearshape.fill",
            tint: Color(NSColor.systemGray),
            description: "App-wide behavior, startup, and updates."
        ) {
            SettingsSection("Startup") {
                Setting.toggle("Launch at login", key: "general.launchAtLogin",
                        help: "Start the app automatically when you log in.")
                Setting.toggle("Restore windows on launch", key: "general.restoreWindows", default: true)
                Setting.segmented("Appearance", key: "general.appearance", default: "system",
                           options: [.init("system", "System"), .init("light", "Light"), .init("dark", "Dark")],
                           help: "Match the system appearance, or force light/dark.")
            }

            SettingsSection("Updates", footer: "Beta builds may be unstable.") {
                Setting.toggle("Check for updates automatically", key: "general.autoUpdate", default: true)
                Setting.picker("Update channel", key: "general.channel", default: "stable",
                        options: [.init("stable", "Stable"), .init("beta", "Beta"), .init("nightly", "Nightly")])
                Setting.stepper("Check every (days)", key: "general.checkInterval", default: 7, in: 1...30)
            }

            SettingsSection {
                Setting.banner(.info, title: "Everything here is real",
                        id: "general.note",
                        detail: "Toggle anything, quit, relaunch — your choices persist via UserDefaults.")
            }
        }
    }

    // MARK: - Appearance

    private var appearancePane: SettingsPane {
        SettingsPane(
            "Appearance",
            systemImage: "paintpalette.fill",
            tint: .purple,
            description: "Theme, accent color, and transparency.",
            gradient: [.purple, .pink],
            group: "Visual"
        ) {
            SettingsSection("Theme") {
                Setting.custom(id: "appearance.theme", title: "Theme",
                        keywords: ["palette", "colors", "scheme"]) {
                    ThemePickerRow()
                }
            }

            SettingsSection("Colors") {
                Setting.color("Accent color", key: "appearance.accent", default: .blue,
                       help: "Used for selection, dots, and emphasis throughout the app.")
                Setting.color("Background", key: "appearance.background", default: Color(white: 0.1))
            }

            SettingsSection("Transparency") {
                Setting.slider("Window opacity", key: "appearance.opacity", default: 1.0, in: 0.3...1.0,
                        leadingLabel: "Transparent", trailingLabel: "Opaque",
                        help: "Lower values let the desktop show through the window.",
                        keywords: ["transparency", "alpha", "blur"])
                Setting.slider("Blur radius", key: "appearance.blur", default: 20, in: 0...50,
                        leadingLabel: "None", trailingLabel: "Max")
            }
        }
    }

    // MARK: - Text

    private var textPane: SettingsPane {
        SettingsPane(
            "Text",
            systemImage: "textformat",
            tint: .pink,
            description: "Editor font and typography.",
            group: "Visual"
        ) {
            SettingsSection("Font") {
                Setting.textField("Font family", key: "text.fontFamily", default: "SF Mono",
                           subtitle: "e.g. JetBrains Mono",
                           help: "Name of an installed monospace font.",
                           keywords: ["typeface"]) { value in
                    value.trimmingCharacters(in: .whitespaces).isEmpty
                        ? .warning("No font specified — the system monospace font will be used.")
                        : nil
                }
                Setting.stepper("Font size", key: "text.fontSize", default: 13, in: 8...32)
                Setting.slider("Line height", key: "text.lineHeight", default: 1.2, in: 1.0...2.0,
                        leadingLabel: "Tight", trailingLabel: "Loose")
            }

            SettingsSection("Features") {
                Setting.toggle("Enable ligatures", key: "text.ligatures", default: true)
                Setting.toggle("Show invisible characters", key: "text.invisibles")
                Setting.segmented("Cursor style", key: "text.cursor", default: "block",
                           options: [.init("block", "Block"), .init("bar", "Bar"), .init("underline", "Underline")])
            }
        }
    }

    // MARK: - Privacy

    private var privacyPane: SettingsPane {
        SettingsPane(
            "Privacy",
            systemImage: "lock.fill",
            tint: .green,
            description: "Data collection and storage.",
            group: "System"
        ) {
            SettingsSection("Telemetry") {
                Setting.toggle("Share anonymous usage data", key: "privacy.analytics")
                Setting.toggle("Send crash reports", key: "privacy.crashReports", default: true)
                Setting.textField("Reporting endpoint", key: "privacy.endpoint",
                           default: "https://telemetry.example.com",
                           placeholder: "https://…", width: 280,
                           help: "Where reports are sent. Must use HTTPS.") { value in
                    value.isEmpty || value.hasPrefix("https://")
                        ? nil
                        : .error("Endpoint must use HTTPS.")
                }
            }

            SettingsSection("Storage", footer: "Clearing the cache cannot be undone.") {
                Setting.button("Clear cache…", id: "privacy.clearCache", systemImage: "trash", role: .destructive) {
                    // Hook your real action here.
                }
            }
        }
    }

    // MARK: - Advanced

    private var advancedPane: SettingsPane {
        SettingsPane(
            "Advanced",
            systemImage: "slider.horizontal.3",
            tint: Color(NSColor.systemGray),
            description: "Power-user knobs. Validation runs live as you type.",
            group: "System"
        ) {
            SettingsSection("Performance") {
                Setting.textField("Cache size (MB)", key: "advanced.cacheSize", default: "512",
                           width: 120,
                           help: "Whole number of megabytes.") { value in
                    guard let n = Int(value) else { return .error("Enter a whole number.") }
                    return n > 4096 ? .warning("Above 4 GB is unusually large.") : nil
                }
                Setting.stepper("Render threads", key: "advanced.threads", default: 4, in: 1...16)
                Setting.toggle("Use experimental renderer", key: "advanced.experimentalRenderer")
            }

            SettingsSection {
                Setting.banner(.warning, title: "Experimental features",
                        id: "advanced.warn",
                        detail: "These settings can degrade stability. Change them only if you know what you're doing.")
            }

            SettingsSection("Reset") {
                Setting.button("Reset all settings to defaults", id: "advanced.resetAll",
                        systemImage: "arrow.counterclockwise", role: .destructive) {
                    SettingsStore.standard.resetAll()
                }
                Setting.note("Right-click any individual row to reset just that setting.", id: "advanced.resetNote")
            }
        }
    }

    // MARK: - About

    private var aboutPane: SettingsPane {
        SettingsPane(
            "About",
            systemImage: "info.circle.fill",
            tint: .blue,
            group: "System"
        ) {
            SettingsSection {
                Setting.custom(id: "about.card") {
                    AboutCard()
                }
            }
            SettingsSection("Links") {
                Setting.button("View on GitHub", id: "about.github", systemImage: "link") {}
                Setting.button("Documentation", id: "about.docs", systemImage: "book") {}
            }
        }
    }
}

// MARK: - Custom rows

/// Interactive custom row: selectable theme tiles backed by the shared store.
/// Demonstrates reading/writing `SettingsStore` from a hand-rolled view inside
/// a `.custom` row.
private struct ThemePickerRow: View {
    @Environment(SettingsStore.self) private var store

    private struct Theme: Identifiable {
        let id: String
        let name: String
        let colors: [Color]
    }

    private let themes: [Theme] = [
        .init(id: "dawn", name: "Dawn", colors: [Color(white: 0.97), .orange, .pink, Color(white: 0.2)]),
        .init(id: "ocean", name: "Ocean", colors: [Color(red: 0.05, green: 0.1, blue: 0.2), .teal, .cyan, .white]),
        .init(id: "forest", name: "Forest", colors: [Color(red: 0.07, green: 0.13, blue: 0.09), .green, .yellow, .white]),
        .init(id: "mono", name: "Mono", colors: [Color(white: 0.1), Color(white: 0.4), Color(white: 0.7), .white]),
    ]

    var body: some View {
        let selection = store.string("appearance.themeName", default: "ocean")
        HStack(spacing: 12) {
            ForEach(themes) { theme in
                SKPalettePreview(title: theme.name, colors: theme.colors, isSelected: theme.id == selection)
                    .onTapGesture { store.set(theme.id, for: "appearance.themeName") }
            }
            Spacer(minLength: 0)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }
}

/// Static custom row for the About pane.
private struct AboutCard: View {
    var body: some View {
        HStack(spacing: 16) {
            Image(systemName: "slider.horizontal.3")
                .font(.system(size: 36))
                .foregroundStyle(.white)
                .frame(width: 56, height: 56)
                .background(
                    RoundedRectangle(cornerRadius: 12, style: .continuous)
                        .fill(LinearGradient(colors: [.blue, .indigo], startPoint: .top, endPoint: .bottom))
                )
            VStack(alignment: .leading, spacing: 2) {
                Text("SettingsKit Demo").font(.title3).bold()
                Text("Version 1.0.0").foregroundStyle(.secondary)
                Text("A drop-in settings layer for macOS apps.")
                    .font(.callout)
                    .foregroundStyle(.secondary)
            }
            Spacer(minLength: 0)
        }
        .padding(.vertical, 6)
    }
}
