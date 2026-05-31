import Foundation

/// One problem flagged against a settings row. The `message` surfaces as a
/// hover tooltip / click popover on a badge attached to the row label.
///
/// Rows declare validation as a closure `(SettingsStore) -> SKValidationIssue?`
/// so checks always run against the live value.
public struct SKValidationIssue: Hashable, Sendable {
    public enum Severity: Sendable { case warning, error }

    public let severity: Severity
    public let message: String

    public init(severity: Severity, message: String) {
        self.severity = severity
        self.message = message
    }

    /// Convenience for an amber, advisory issue.
    public static func warning(_ message: String) -> SKValidationIssue {
        .init(severity: .warning, message: message)
    }

    /// Convenience for a red, blocking issue.
    public static func error(_ message: String) -> SKValidationIssue {
        .init(severity: .error, message: message)
    }
}
