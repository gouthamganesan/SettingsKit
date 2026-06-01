import SwiftUI

/// Renders a single `SettingsRow` inside a `Form`. Bridges the row's *data*
/// (title, key, validator, content closure) to the right SwiftUI layout:
/// `.labeled` rows get a `LabeledContent` with the title + affixes leading and
/// the control trailing; `.full` rows render their content edge-to-edge.
///
/// Adds the per-row right-click "Reset to Default" affordance for any keyed row.
struct SKRowView: View {
    @Environment(SettingsStore.self) private var store
    let row: SettingsRow

    var body: some View {
        content
            .contextMenu { resetButton }
    }

    @ViewBuilder
    private var content: some View {
        switch row.layout {
        case .full:
            row.content(store)
        case .labeled:
            LabeledContent {
                row.content(store)
            } label: {
                VStack(alignment: .leading, spacing: 2) {
                    HStack(spacing: 6) {
                        if let title = row.title {
                            Text(title)
                        }
                        SKRowAffix(
                            issue: row.validate?(store),
                            isModified: row.key.map { store.isModified($0) } ?? false,
                            help: row.help,
                            helpFootnote: row.helpFootnote
                        )
                    }
                    if let subtitle = row.subtitle, !subtitle.isEmpty {
                        Text(subtitle)
                            .font(.caption)
                            .foregroundStyle(.secondary)
                    }
                }
            }
        }
    }

    @ViewBuilder
    private var resetButton: some View {
        if let key = row.key {
            Button("Reset to Default") {
                store.reset(key)
            }
            .disabled(!store.isModified(key))
        }
    }
}
