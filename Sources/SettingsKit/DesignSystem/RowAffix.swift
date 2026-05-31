import SwiftUI

/// The trailing decorator for a settings row's label, bundling the three status
/// affordances in a consistent order: a validation badge, the "modified from
/// default" dot, and a help (ⓘ) button. Each element is optional, so a row only
/// shows the affordances it needs.
public struct SKRowAffix: View {
    private let issue: SKValidationIssue?
    private let isModified: Bool
    private let help: String?
    private let helpFootnote: String?

    public init(
        issue: SKValidationIssue? = nil,
        isModified: Bool = false,
        help: String? = nil,
        helpFootnote: String? = nil
    ) {
        self.issue = issue
        self.isModified = isModified
        self.help = help
        self.helpFootnote = helpFootnote
    }

    public var body: some View {
        HStack(spacing: 4) {
            if let issue { SKValidationBadge(issue: issue) }
            SKModificationIndicator(isModified: isModified)
            if let help { SKHelpTooltip(text: help, footnote: helpFootnote) }
        }
    }
}
