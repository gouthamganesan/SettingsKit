import Foundation

/// A grouped block of rows within a pane — renders as one `Form` section with an
/// optional header and footer. Build it with a trailing `@SettingsRowBuilder`
/// closure:
///
/// ```swift
/// SettingsSection("Startup", footer: "Applies on next launch.") {
///     .toggle("Launch at login", key: "launchAtLogin")
///     .toggle("Restore windows", key: "restoreWindows", default: true)
/// }
/// ```
public struct SettingsSection: Identifiable {
    public let id: String
    public var header: String?
    public var footer: String?
    public var rows: [SettingsRow]

    public init(
        _ header: String? = nil,
        footer: String? = nil,
        id: String? = nil,
        @SettingsRowBuilder rows: () -> [SettingsRow]
    ) {
        self.init(header, footer: footer, id: id, rows: rows())
    }

    /// Array-based initializer for dynamic or conditional content. Build the
    /// `rows` with ordinary Swift (`map`, `filter`, `if`) and pass them in — this
    /// is the escape hatch for the cases the `{ … }` builder can't express.
    public init(
        _ header: String? = nil,
        footer: String? = nil,
        id: String? = nil,
        rows: [SettingsRow]
    ) {
        self.header = header
        self.footer = footer
        self.rows = rows
        self.id = id ?? header.map(Self.slug) ?? "section-\(rows.first?.id ?? "anon")"
    }

    private static func slug(_ s: String) -> String {
        s.lowercased().split(whereSeparator: { !$0.isLetter && !$0.isNumber }).joined(separator: "-")
    }
}
