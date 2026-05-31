import SwiftUI

/// The detail side of the split view: one pane rendered as a grouped `Form`.
/// Draws the optional hero card first, then each `SettingsSection` as a `Form`
/// section with its header/footer.
struct SKPaneDetailView: View {
    let pane: SettingsPane

    var body: some View {
        Form {
            if let description = pane.description {
                Section {
                    SKHeroCard(
                        systemImage: pane.systemImage,
                        title: pane.title,
                        description: description,
                        gradient: pane.resolvedGradient
                    )
                    .listRowBackground(Color.clear)
                }
            }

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
    }
}
