import SwiftUI

/// The detail side of the split view: one pane rendered as a grouped `Form`.
///
/// Mirrors GhosttyConfigurator's pane: the title + description are set as
/// `navigationTitle` / `navigationSubtitle`, which macOS renders as the large
/// in-content heading at the top of the scroll view and keeps pinned (sticky)
/// while the form scrolls. A `.toolbar` reload/reset button sits in the
/// trailing slot, beside the title. The window's titlebar text is hidden by
/// `SettingsRootView`, so the pane name appears exactly once. Requires the
/// detail to be hosted in a `NavigationStack` (see `SettingsRootView`).
struct SKPaneDetailView: View {
    @Environment(SettingsStore.self) private var store
    let pane: SettingsPane

    /// Every persistence key bound by a row in this pane.
    private var paneKeys: [String] {
        pane.sections.flatMap(\.rows).compactMap(\.key)
    }

    private var hasModifications: Bool {
        paneKeys.contains { store.isModified($0) }
    }

    var body: some View {
        Form {
            ForEach(pane.sections) { section in
                Section {
                    ForEach(section.rows) { row in
                        SKRowView(row: row)
                    }
                } header: {
                    if let header = section.header {
                        Text(header)
                    }
                } footer: {
                    if let footer = section.footer {
                        Text(footer)
                            .font(.caption)
                            .foregroundStyle(.secondary)
                    }
                }
            }
        }
        .formStyle(.grouped)
        .navigationTitle(pane.title)
        .navigationSubtitle(pane.description ?? "")
        .toolbar {
            ToolbarItem(placement: .primaryAction) {
                Button {
                    for key in paneKeys { store.reset(key) }
                } label: {
                    Image(systemName: "arrow.counterclockwise")
                }
                .help("Reset this section to defaults")
                .disabled(!hasModifications)
            }
        }
    }
}
