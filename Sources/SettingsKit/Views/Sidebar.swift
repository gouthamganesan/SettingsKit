import SwiftUI

/// The leading column: either the grouped navigation list or, when searching,
/// the flat results list. The app-identity footer (if any) is pinned to the
/// bottom via a safe-area inset.
struct SKSettingsSidebar: View {
    let panes: [SettingsPane]
    let catalog: [SKSearchableRow]
    @Binding var selection: String?
    @Binding var searchText: String
    let appName: String
    let appSubtitle: String?
    let logo: Image?
    var columnWidth: SKWindowWidth = .fixed(220)

    var body: some View {
        Group {
            if searchText.isEmpty {
                navList
            } else {
                SKSearchResultsView(query: searchText, panes: panes, catalog: catalog) { row in
                    selection = row.paneID
                    searchText = ""
                }
            }
        }
        .navigationSplitViewColumnWidth(
            min: columnWidth.minValue, ideal: columnWidth.idealValue, max: columnWidth.maxValue
        )
        .safeAreaInset(edge: .bottom, spacing: 0) {
            if !appName.isEmpty {
                SKSidebarFooter(appName: appName, appSubtitle: appSubtitle, logo: logo)
            }
        }
    }

    private var navList: some View {
        List(selection: $selection) {
            ForEach(orderedGroups, id: \.id) { group in
                Section {
                    ForEach(group.panes) { pane in
                        Label {
                            Text(pane.title)
                        } icon: {
                            SKSidebarIcon(systemImage: pane.systemImage, tint: pane.tint)
                        }
                        .tag(pane.id)
                    }
                } header: {
                    if let name = group.name {
                        Text(name)
                    }
                }
            }
        }
        .listStyle(.sidebar)
    }

    // MARK: - Grouping

    private struct PaneGroup: Identifiable {
        let id: String
        let name: String?
        let panes: [SettingsPane]
    }

    /// Panes bucketed by their `group`, in first-appearance order. Panes with a
    /// `nil` group form a single unlabeled bucket wherever it first appears.
    private var orderedGroups: [PaneGroup] {
        var order: [String] = []
        var buckets: [String: [SettingsPane]] = [:]
        for pane in panes {
            let key = pane.group ?? "\u{0}ungrouped"
            if buckets[key] == nil { order.append(key) }
            buckets[key, default: []].append(pane)
        }
        return order.map { key in
            PaneGroup(
                id: key,
                name: key == "\u{0}ungrouped" ? nil : key,
                panes: buckets[key] ?? []
            )
        }
    }
}
