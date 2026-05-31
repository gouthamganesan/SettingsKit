import Foundation

/// One indexed row in the global search catalog.
///
/// Each row represents a destination the user can navigate to from search.
public struct SKSearchableRow: Identifiable, Hashable, Sendable {
    /// Stable unique identifier for this row.
    public let id: String

    /// The destination pane's id this result navigates to.
    public let paneID: String

    /// Human-readable primary label shown in search results.
    public let title: String

    /// Optional secondary label shown beneath the title.
    public let subtitle: String?

    /// Alternate terms the user might type that steer scoring but don't
    /// appear in the UI. For example, a "Appearance" row might carry
    /// keywords like "theme", "color", "dark mode" so that typing any of
    /// those surfaces it, even though none of those words are displayed.
    public let keywords: [String]

    /// Memberwise initializer.
    public init(
        id: String,
        paneID: String,
        title: String,
        subtitle: String? = nil,
        keywords: [String] = []
    ) {
        self.id = id
        self.paneID = paneID
        self.title = title
        self.subtitle = subtitle
        self.keywords = keywords
    }
}
