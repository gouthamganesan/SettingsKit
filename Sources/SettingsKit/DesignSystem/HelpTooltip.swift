import SwiftUI

/// Small `ⓘ` button that reveals help text in a popover — the row-level
/// documentation affordance. De-coupled from any schema source: you pass the
/// text (and an optional footnote, e.g. the underlying key name or a doc link).
public struct SKHelpTooltip: View {
    let text: String
    var footnote: String?

    @State private var isPresented = false

    public init(text: String, footnote: String? = nil) {
        self.text = text
        self.footnote = footnote
    }

    public var body: some View {
        Button {
            isPresented.toggle()
        } label: {
            Image(systemName: "info.circle")
                .font(.system(size: 12))
                .foregroundStyle(.secondary)
        }
        .buttonStyle(.plain)
        .help(text)
        .accessibilityLabel("More information")
        .popover(isPresented: $isPresented, arrowEdge: .top) {
            VStack(alignment: .leading, spacing: 8) {
                Text(text)
                    .font(.callout)
                    .fixedSize(horizontal: false, vertical: true)
                if let footnote {
                    Text(footnote)
                        .font(.caption)
                        .foregroundStyle(.tertiary)
                        .textSelection(.enabled)
                }
            }
            .padding(12)
            .frame(width: 280, alignment: .leading)
        }
    }
}
