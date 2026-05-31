import SwiftUI

/// 6pt accent dot rendered after a row label when its value differs from the
/// default. Under an auto-save model there's only one "modified" state — no
/// unsaved-vs-saved distinction — so this is a single boolean affordance.
public struct SKModificationIndicator: View {
    let isModified: Bool

    public init(isModified: Bool) {
        self.isModified = isModified
    }

    public var body: some View {
        Group {
            if isModified {
                Circle().fill(SKTokens.accent)
            } else {
                Color.clear
            }
        }
        .frame(width: 6, height: 6)
        .accessibilityLabel(isModified ? "Modified from default" : "")
    }
}
