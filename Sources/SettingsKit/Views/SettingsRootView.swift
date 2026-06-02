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
    private let width: SKWindowWidth
    private let sidebarWidth: SKWindowWidth
    private let minHeight: CGFloat
    private let idealHeight: CGFloat

    public init(
        store: SettingsStore = .standard,
        appName: String = "",
        appSubtitle: String? = nil,
        logo: Image? = nil,
        width: SKWindowWidth = .fixed(740),
        sidebarWidth: SKWindowWidth = .fixed(220),
        minHeight: CGFloat = 480,
        idealHeight: CGFloat = 600,
        @SettingsPaneBuilder panes: () -> [SettingsPane]
    ) {
        self.init(store: store, appName: appName, appSubtitle: appSubtitle, logo: logo,
                  width: width, sidebarWidth: sidebarWidth, minHeight: minHeight,
                  idealHeight: idealHeight, panes: panes())
    }

    /// Array-based initializer for dynamically assembled panes.
    public init(
        store: SettingsStore = .standard,
        appName: String = "",
        appSubtitle: String? = nil,
        logo: Image? = nil,
        width: SKWindowWidth = .fixed(740),
        sidebarWidth: SKWindowWidth = .fixed(220),
        minHeight: CGFloat = 480,
        idealHeight: CGFloat = 600,
        panes built: [SettingsPane]
    ) {
        _store = State(initialValue: store)
        _selection = State(initialValue: built.first?.id)
        self.panes = built
        self.catalog = built.flatMap { $0.searchEntries() }
        self.appName = appName
        self.appSubtitle = appSubtitle
        self.logo = logo
        self.width = width
        self.sidebarWidth = sidebarWidth
        self.minHeight = minHeight
        self.idealHeight = idealHeight
    }

    public var body: some View {
        NavigationSplitView(columnVisibility: .constant(.all)) {
            SKSettingsSidebar(
                panes: panes,
                catalog: catalog,
                selection: $selection,
                searchText: $searchText,
                appName: appName,
                appSubtitle: appSubtitle,
                logo: logo,
                columnWidth: sidebarWidth
            )
            .toolbar(removing: .sidebarToggle)
        } detail: {
            // Host the pane in a NavigationStack so `navigationTitle` /
            // `navigationSubtitle` render as the large in-content heading rather
            // than going to the (hidden) window titlebar.
            NavigationStack {
                detail
            }
        }
        .navigationSplitViewStyle(.balanced)
        .environment(store)
        .searchable(text: $searchText, placement: .sidebar, prompt: "Search settings")
        .frame(
            minWidth: width.minValue, idealWidth: width.idealValue, maxWidth: width.maxValue,
            minHeight: minHeight, idealHeight: idealHeight
        )
        .background(WindowAccessor { window in
            // A fixed-width settings window shouldn't offer zoom or full-screen —
            // both fight a pinned content size. Matches the System Settings feel.
            if width.isFixed {
                window.collectionBehavior.insert(.fullScreenNone)
                window.collectionBehavior.remove(.fullScreenPrimary)
                window.standardWindowButton(.zoomButton)?.isEnabled = false
            }
            // Lock the sidebar so its divider can't be dragged (which would
            // otherwise clip the column). Only when a fixed width is requested.
            if case let .fixed(sidebar) = sidebarWidth {
                pinSidebar(in: window, to: sidebar)
            }
        })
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
