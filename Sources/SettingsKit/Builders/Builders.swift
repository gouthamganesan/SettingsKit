import Foundation

// Standard array-component result builders, which give full control flow
// (`if`, `if let`, `if/else`, `for`, limited availability) inside the DSL
// closures.
//
// Controls are written with the explicit `Setting.` namespace
// (`Setting.toggle(…)`, `Setting.slider(…)`) rather than leading-dot
// (`.toggle(…)`). That is deliberate: leading-dot relies on the result builder
// propagating a contextual type into each statement, and that inference breaks
// for a *cross-module* static factory nested several builders deep (the exact
// shape of `SettingsRootView { SettingsPane { SettingsSection { … } } }` used
// from another package). The explicit namespace sidesteps inference entirely, so
// it resolves reliably at any nesting depth — and, unlike the leading-dot
// workaround, it keeps `for`/`if` working. `Setting` is a typealias for
// `SettingsRow`; see Setting.swift.

/// Collects `SettingsRow`s inside a `SettingsSection { … }` body.
@resultBuilder
public enum SettingsRowBuilder {
    public static func buildExpression(_ expression: SettingsRow) -> [SettingsRow] { [expression] }
    public static func buildBlock(_ parts: [SettingsRow]...) -> [SettingsRow] { parts.flatMap { $0 } }
    public static func buildOptional(_ part: [SettingsRow]?) -> [SettingsRow] { part ?? [] }
    public static func buildEither(first part: [SettingsRow]) -> [SettingsRow] { part }
    public static func buildEither(second part: [SettingsRow]) -> [SettingsRow] { part }
    public static func buildArray(_ parts: [[SettingsRow]]) -> [SettingsRow] { parts.flatMap { $0 } }
    public static func buildLimitedAvailability(_ part: [SettingsRow]) -> [SettingsRow] { part }
}

/// Collects `SettingsSection`s inside a `SettingsPane { … }` body.
@resultBuilder
public enum SettingsSectionBuilder {
    public static func buildExpression(_ expression: SettingsSection) -> [SettingsSection] { [expression] }
    public static func buildBlock(_ parts: [SettingsSection]...) -> [SettingsSection] { parts.flatMap { $0 } }
    public static func buildOptional(_ part: [SettingsSection]?) -> [SettingsSection] { part ?? [] }
    public static func buildEither(first part: [SettingsSection]) -> [SettingsSection] { part }
    public static func buildEither(second part: [SettingsSection]) -> [SettingsSection] { part }
    public static func buildArray(_ parts: [[SettingsSection]]) -> [SettingsSection] { parts.flatMap { $0 } }
    public static func buildLimitedAvailability(_ part: [SettingsSection]) -> [SettingsSection] { part }
}

/// Collects `SettingsPane`s inside a `SettingsRootView { … }` body.
@resultBuilder
public enum SettingsPaneBuilder {
    public static func buildExpression(_ expression: SettingsPane) -> [SettingsPane] { [expression] }
    public static func buildBlock(_ parts: [SettingsPane]...) -> [SettingsPane] { parts.flatMap { $0 } }
    public static func buildOptional(_ part: [SettingsPane]?) -> [SettingsPane] { part ?? [] }
    public static func buildEither(first part: [SettingsPane]) -> [SettingsPane] { part }
    public static func buildEither(second part: [SettingsPane]) -> [SettingsPane] { part }
    public static func buildArray(_ parts: [[SettingsPane]]) -> [SettingsPane] { parts.flatMap { $0 } }
    public static func buildLimitedAvailability(_ part: [SettingsPane]) -> [SettingsPane] { part }
}
