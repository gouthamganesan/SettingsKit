import SwiftUI

/// A small tinted, rounded-square glyph used to give each sidebar row its own
/// visual identity — mirroring the icon tiles macOS System Settings places at
/// the leading edge of every list item.
public struct SKSidebarIcon: View {
    private let systemImage: String
    private let tint: Color

    public init(systemImage: String, tint: Color) {
        self.systemImage = systemImage
        self.tint = tint
    }

    public var body: some View {
        RoundedRectangle(cornerRadius: SKTokens.Radius.icon, style: .continuous)
            .fill(tint)
            .frame(width: SKTokens.IconSize.sidebar, height: SKTokens.IconSize.sidebar)
            .overlay(
                Image(systemName: systemImage)
                    .font(.system(size: 12, weight: .medium))
                    .foregroundStyle(.white)
            )
            .accessibilityHidden(true)
    }
}
