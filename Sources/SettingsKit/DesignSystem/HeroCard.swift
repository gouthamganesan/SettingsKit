import SwiftUI

/// A large header element introducing a pane: a gradient-filled icon tile beside
/// a prominent title and a supporting description. Sets the visual tone at the
/// top of a settings section.
public struct SKHeroCard: View {
    private let systemImage: String
    private let title: String
    private let description: String
    private let gradient: [Color]

    public init(systemImage: String, title: String, description: String, gradient: [Color]) {
        self.systemImage = systemImage
        self.title = title
        self.description = description
        self.gradient = gradient
    }

    public var body: some View {
        HStack(spacing: 16) {
            Image(systemName: systemImage)
                .font(.system(size: 44))
                .foregroundStyle(.white)
                .frame(width: SKTokens.IconSize.hero, height: SKTokens.IconSize.hero)
                .background(
                    RoundedRectangle(cornerRadius: SKTokens.Radius.hero, style: .continuous)
                        .fill(LinearGradient(colors: gradient, startPoint: .top, endPoint: .bottom))
                )
                .accessibilityHidden(true)
            VStack(alignment: .leading, spacing: 2) {
                Text(title).font(.title2).bold()
                Text(description)
                    .font(.callout)
                    .foregroundStyle(.secondary)
                    .fixedSize(horizontal: false, vertical: true)
            }
            Spacer(minLength: 0)
        }
        .padding(.vertical, 6)
    }
}
