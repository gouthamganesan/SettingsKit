import SwiftUI

/// One destination in the settings sidebar and the detail view it shows.
///
/// A pane carries its sidebar identity (title, SF Symbol, tint), an optional
/// `group` label that buckets it under a sidebar section, an optional hero
/// (`description` + `gradient`) drawn at the top of the detail, and the
/// `SettingsSection`s that make up its body.
///
/// ```swift
/// SettingsPane("Appearance", systemImage: "paintpalette.fill", tint: .purple,
///              description: "Theme, accent color, and transparency.",
///              group: "Visual") {
///     SettingsSection("Theme") { … }
///     SettingsSection("Transparency") { … }
/// }
/// ```
public struct SettingsPane: Identifiable {
    public let id: String
    public var title: String
    public var systemImage: String
    public var tint: Color
    /// Sidebar bucket. Panes sharing a `group` render together under that label;
    /// `nil`-group panes form an unlabeled top bucket. Group order follows first
    /// appearance.
    public var group: String?
    /// When set, a `SKHeroCard` is drawn at the top of the detail.
    public var description: String?
    /// Hero gradient. Defaults to a shade ramp derived from `tint`.
    public var gradient: [Color]?
    public var sections: [SettingsSection]

    public init(
        _ title: String,
        systemImage: String,
        tint: Color,
        description: String? = nil,
        gradient: [Color]? = nil,
        group: String? = nil,
        id: String? = nil,
        @SettingsSectionBuilder sections: () -> [SettingsSection]
    ) {
        self.init(title, systemImage: systemImage, tint: tint, description: description,
                  gradient: gradient, group: group, id: id, sections: sections())
    }

    /// Array-based initializer for dynamic or conditional panes.
    public init(
        _ title: String,
        systemImage: String,
        tint: Color,
        description: String? = nil,
        gradient: [Color]? = nil,
        group: String? = nil,
        id: String? = nil,
        sections: [SettingsSection]
    ) {
        self.title = title
        self.systemImage = systemImage
        self.tint = tint
        self.description = description
        self.gradient = gradient
        self.group = group
        self.sections = sections
        self.id = id ?? Self.slug(title)
    }

    /// Effective hero gradient (explicit or a ramp from `tint`).
    var resolvedGradient: [Color] {
        gradient ?? [tint, tint.opacity(0.65)]
    }

    /// Flat search index for this pane.
    @MainActor
    func searchEntries() -> [SKSearchableRow] {
        sections.flatMap { $0.rows.compactMap { $0.searchEntry(paneID: id) } }
    }

    private static func slug(_ s: String) -> String {
        s.lowercased().split(whereSeparator: { !$0.isLetter && !$0.isNumber }).joined(separator: "-")
    }
}
