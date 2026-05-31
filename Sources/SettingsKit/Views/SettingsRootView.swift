import SwiftUI

/// The one view a host app needs. Drop a `SettingsRootView` into a window and
/// describe your panes — SettingsKit renders the full searchable, navigable
/// settings experience (sidebar + grouping + hero cards + persistence) for you.
///
/// ```swift
/// SettingsRootView(appName: "MyApp", appSubtitle: "Preferences") {
///     SettingsPane("General", systemImage: "gearshape.fill", tint: .gray) {
///         SettingsSection("Startup") {
///             .toggle("Launch at login", key: "launchAtLogin")
///         }
///     }
///     SettingsPane("Appearance", systemImage: "paintpalette.fill", tint: .purple) {
///         SettingsSection("Theme") {
///             .color("Accent", key: "accent", default: .blue)
///         }
///     }
/// }
/// ```
///
/// Every keyed control auto-persists to the supplied `SettingsStore` (defaults
/// to `UserDefaults.standard`). The search field, modification dots, per-row
/// reset, and validation badges come for free from the model.
public struct SettingsRootView: View {
    @State private var store: SettingsStore
    @State private var selection: String?
    @State private var searchText = ""

    private let panes: [SettingsPane]
    private let catalog: [SKSearchableRow]
    private let appName: String
    private let appSubtitle: String?
    private let logo: Image?

    public init(
        store: SettingsStore = .standard,
        appName: String = "",
        appSubtitle: String? = nil,
        logo: Image? = nil,
        @SettingsPaneBuilder panes: () -> [SettingsPane]
    ) {
        self.init(store: store, appName: appName, appSubtitle: appSubtitle, logo: logo, panes: panes())
    }

    /// Array-based initializer for dynamically assembled panes.
    public init(
        store: SettingsStore = .standard,
        appName: String = "",
        appSubtitle: String? = nil,
        logo: Image? = nil,
        panes built: [SettingsPane]
    ) {
        _store = State(initialValue: store)
        _selection = State(initialValue: built.first?.id)
        self.panes = built
        self.catalog = built.flatMap { $0.searchEntries() }
        self.appName = appName
        self.appSubtitle = appSubtitle
        self.logo = logo
    }

    public var body: some View {
        NavigationSplitView {
            SKSettingsSidebar(
                panes: panes,
                catalog: catalog,
                selection: $selection,
                searchText: $searchText,
                appName: appName,
                appSubtitle: appSubtitle,
                logo: logo
            )
            .toolbar(removing: .sidebarToggle)
        } detail: {
            detail
        }
        .environment(store)
        .searchable(text: $searchText, placement: .sidebar, prompt: "Search settings")
        .frame(minWidth: 715, minHeight: 560)
    }

    @ViewBuilder
    private var detail: some View {
        if let id = selection, let pane = panes.first(where: { $0.id == id }) {
            SKPaneDetailView(pane: pane)
        } else {
            ContentUnavailableView(
                "Select a Section",
                systemImage: "sidebar.left",
                description: Text("Choose a category on the left to see its settings.")
            )
        }
    }
}
