import Foundation

/// The control namespace you write inside a `SettingsSection`:
///
/// ```swift
/// SettingsSection("Startup") {
///     Setting.toggle("Launch at login", key: "launchAtLogin")
///     Setting.slider("Opacity", key: "opacity", default: 1, in: 0...1)
///     Setting.picker("Theme", key: "theme", default: "system", options: themeOptions)
/// }
/// ```
///
/// `Setting` is simply a typealias for `SettingsRow` — every `Setting.xxx(…)`
/// call is a static factory on `SettingsRow`. The explicit `Setting.` prefix (as
/// opposed to leading-dot `.toggle`) is what makes the DSL resolve reliably from
/// another module at any builder-nesting depth. See `Builders.swift` for the
/// full rationale.
public typealias Setting = SettingsRow
