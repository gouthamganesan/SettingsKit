import Foundation

/// One choice in a `.picker` / `.segmented` control. The persisted value is the
/// `value` string; `label` is what the user sees (defaults to `value`).
///
/// Keeping the stored representation a plain `String` keeps pickers trivially
/// `UserDefaults`-friendly and lets you map them onto any enum's `rawValue`.
public struct SKOption: Identifiable, Hashable, Sendable {
    public let value: String
    public let label: String

    public var id: String { value }

    public init(_ value: String, _ label: String? = nil) {
        self.value = value
        self.label = label ?? value
    }
}

public extension SKOption {
    /// Build options from a `CaseIterable` enum whose `RawValue` is `String`,
    /// using the raw value as both the stored value and the label.
    static func cases<E>(of type: E.Type) -> [SKOption]
    where E: CaseIterable & RawRepresentable, E.RawValue == String {
        E.allCases.map { SKOption($0.rawValue) }
    }
}
