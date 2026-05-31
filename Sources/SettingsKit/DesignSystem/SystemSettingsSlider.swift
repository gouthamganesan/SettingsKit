import SwiftUI

/// A slider whose extremes are captioned beneath the track ends — the layout
/// macOS System Settings uses for continuous controls (e.g. "Slow … Fast"),
/// keeping the labels anchored to the values they describe.
public struct SKSlider: View {
    private let value: Binding<Double>
    private let range: ClosedRange<Double>
    private let leadingLabel: String
    private let trailingLabel: String

    public init(
        value: Binding<Double>,
        in range: ClosedRange<Double>,
        leadingLabel: String,
        trailingLabel: String
    ) {
        self.value = value
        self.range = range
        self.leadingLabel = leadingLabel
        self.trailingLabel = trailingLabel
    }

    public var body: some View {
        VStack(alignment: .leading, spacing: 4) {
            Slider(value: value, in: range)
            HStack {
                Text(leadingLabel)
                Spacer()
                Text(trailingLabel)
            }
            .font(.caption)
            .foregroundStyle(.secondary)
        }
    }
}
