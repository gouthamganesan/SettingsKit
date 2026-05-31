import SwiftUI

/// A compact pane-identity row: a tinted icon tile beside a title and a single
/// line of subtitle. Lighter than `SKHeroCard`, it's meant for the top of dense
/// panes or as a sticky header where vertical space is at a premium.
public struct SKPaneHeader: View {
    private let systemImage: String
    private let title: String
    private let subtitle: String
    private let tint: Color

    public init(systemImage: String, title: String, subtitle: String, tint: Color) {
        self.systemImage = systemImage
        self.title = title
        self.subtitle = subtitle
        self.tint = tint
    }

    public var body: some View {
        HStack(spacing: 10) {
            Image(systemName: systemImage)
                .font(.system(size: 13, weight: .medium))
                .foregroundStyle(.white)
                .frame(width: SKTokens.IconSize.paneHeader, height: SKTokens.IconSize.paneHeader)
                .background(
                    RoundedRectangle(cornerRadius: SKTokens.Radius.icon, style: .continuous)
                        .fill(tint)
                )
                .accessibilityHidden(true)
            VStack(alignment: .leading, spacing: 0) {
                Text(title).font(.headline).lineLimit(1)
                Text(subtitle).font(.caption).foregroundStyle(.secondary).lineLimit(1)
            }
            Spacer(minLength: 0)
        }
    }
}

/// A theme-picker tile: a rounded card showing a horizontal strip of color
/// swatches above a caption, with an optional accent ring when selected. Sizes
/// to its content like the palette tiles in a macOS appearance picker.
public struct SKPalettePreview: View {
    private let title: String
    private let colors: [Color]
    private let isSelected: Bool

    public init(title: String, colors: [Color], isSelected: Bool = false) {
        self.title = title
        self.colors = colors
        self.isSelected = isSelected
    }

    public var body: some View {
        VStack(spacing: 0) {
            // Swatch strip: equal-width, gapless, clipped to the card's top corners.
            HStack(spacing: 0) {
                ForEach(Array(colors.enumerated()), id: \.offset) { _, color in
                    Rectangle()
                        .fill(color)
                        .frame(maxWidth: .infinity)
                }
            }
            .frame(height: 28)
            .clipShape(
                .rect(
                    topLeadingRadius: SKTokens.Radius.card,
                    topTrailingRadius: SKTokens.Radius.card
                )
            )

            Text(title)
                .font(.caption)
                .fontWeight(.medium)
                .lineLimit(1)
                .padding(.horizontal, SKTokens.Spacing.sm)
                .padding(.vertical, SKTokens.Spacing.xs)
                .frame(maxWidth: .infinity, alignment: .leading)
        }
        .frame(width: 120)
        .background(
            RoundedRectangle(cornerRadius: SKTokens.Radius.card, style: .continuous)
                .fill(Color(NSColor.controlBackgroundColor))
        )
        .overlay(
            RoundedRectangle(cornerRadius: SKTokens.Radius.card, style: .continuous)
                .strokeBorder(SKTokens.accent, lineWidth: isSelected ? 2 : 0)
        )
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(title)
    }
}
