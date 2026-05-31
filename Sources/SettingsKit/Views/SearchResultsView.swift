import SwiftUI

/// Sidebar replacement shown while the search field has a query. Renders matches
/// grouped by destination pane, preserving the natural sidebar order. Selecting
/// a row invokes `onSelect`, which navigates and clears the query.
struct SKSearchResultsView: View {
    let query: String
    let panes: [SettingsPane]
    let catalog: [SKSearchableRow]
    let onSelect: (SKSearchableRow) -> Void

    private var results: [SKSearchResult] {
        SKSearchEngine.results(for: query, in: catalog)
    }

    /// Results bucketed by pane, in sidebar order (not alphabetical).
    private var grouped: [(SettingsPane, [SKSearchResult])] {
        panes.compactMap { pane in
            let items = results.filter { $0.row.paneID == pane.id }
            return items.isEmpty ? nil : (pane, items)
        }
    }

    var body: some View {
        Group {
            if results.isEmpty {
                emptyState
            } else {
                List {
                    ForEach(grouped, id: \.0.id) { pane, items in
                        Section {
                            ForEach(items) { result in
                                Button {
                                    onSelect(result.row)
                                } label: {
                                    resultRow(result.row, pane: pane)
                                }
                                .buttonStyle(.plain)
                            }
                        } header: {
                            Text(pane.title)
                        }
                    }
                }
                .listStyle(.sidebar)
            }
        }
    }

    private func resultRow(_ row: SKSearchableRow, pane: SettingsPane) -> some View {
        HStack(spacing: 10) {
            SKSidebarIcon(systemImage: pane.systemImage, tint: pane.tint)
            VStack(alignment: .leading, spacing: 1) {
                Text(row.title)
                    .foregroundStyle(.primary)
                if let subtitle = row.subtitle {
                    Text(subtitle)
                        .font(.caption)
                        .foregroundStyle(.secondary)
                        .lineLimit(1)
                }
            }
            Spacer(minLength: 0)
        }
        .contentShape(Rectangle())
        .padding(.vertical, 2)
    }

    private var emptyState: some View {
        VStack(spacing: 6) {
            Image(systemName: "magnifyingglass")
                .font(.system(size: 28))
                .foregroundStyle(.tertiary)
            Text("No results")
                .foregroundStyle(.secondary)
            Text("Try a setting name or keyword.")
                .font(.caption)
                .foregroundStyle(.tertiary)
                .multilineTextAlignment(.center)
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .padding()
    }
}
