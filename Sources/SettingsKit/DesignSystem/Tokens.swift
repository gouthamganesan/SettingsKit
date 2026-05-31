import SwiftUI

/// Design tokens for SettingsKit. Components reference these instead of
/// hardcoding magic numbers, so a host app can retint or rescale the whole kit
/// in one place. Override `accent` to brand the kit; the rest follow the macOS
/// System Settings metrics and are rarely changed.
public enum SKTokens {
    // MARK: - Brand

    /// Accent used by info banners, the hero gradient fallback, and selection
    /// affordances. Defaults to the app's `Color.accentColor`.
    nonisolated(unsafe) public static var accent: Color = .accentColor

    // MARK: - Spacing (4pt grid)

    public enum Spacing {
        public static let xs: CGFloat = 4
        public static let sm: CGFloat = 8
        public static let md: CGFloat = 12
        public static let lg: CGFloat = 16
        public static let xl: CGFloat = 24
    }

    // MARK: - Corner radii

    public enum Radius {
        /// Sidebar/pane-header icon squircles.
        public static let icon: CGFloat = 5
        /// Cards, tiles, previews.
        public static let card: CGFloat = 10
        /// Hero icon.
        public static let hero: CGFloat = 14
    }

    // MARK: - Icon sizes

    public enum IconSize {
        public static let sidebar: CGFloat = 20
        public static let paneHeader: CGFloat = 22
        public static let hero: CGFloat = 64
    }
}
