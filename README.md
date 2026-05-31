# SettingsKit for macOS

A drop-in, **data-driven** settings layer for macOS apps. Describe your settings
as data — panes, sections, controls — and SettingsKit renders the whole
experience: a System-Settings-style sidebar, live search, grouped panes, hero
cards, validation badges, modification dots, per-row reset, and persistence.
Every keyed control auto-saves to `UserDefaults`. No view-model, no `@AppStorage`
plumbing.

```swift
import SettingsKit

SettingsRootView(appName: "MyApp", appSubtitle: "Preferences") {
    SettingsPane("General", systemImage: "gearshape.fill", tint: .gray,
                 description: "App-wide behavior.") {
        SettingsSection("Startup") {
            Setting.toggle("Launch at login", key: "launchAtLogin")
            Setting.toggle("Restore windows", key: "restoreWindows", default: true)
        }
    }
    SettingsPane("Appearance", systemImage: "paintpalette.fill", tint: .purple,
                 group: "Visual") {
        SettingsSection("Theme") {
            Setting.color("Accent", key: "accent", default: .blue)
            Setting.slider("Opacity", key: "opacity", default: 1, in: 0.3...1)
        }
    }
}
```

That's a complete, searchable, persistent settings window.

## Install

Swift Package Manager. Add the package and depend on the `SettingsKit` product:

```swift
.package(url: "https://github.com/youruser/SettingsKit.git", from: "1.0.0")
```

Requires **macOS 14+**, Swift 6.

## Run the demo

```bash
swift run SettingsKitDemo
```

The demo (`Sources/SettingsKitDemo`) is a worked example exercising every
control, validation, banners, palette tiles, custom rows, search, and reset.

## Concepts

The model is three nested value types, built with result builders:

| Type | Role |
|------|------|
| `SettingsRootView` | The window. Renders sidebar + search + detail. Owns the `SettingsStore`. |
| `SettingsPane` | One sidebar destination: title, SF Symbol, tint, optional hero, optional `group`. |
| `SettingsSection` | A `Form` section with optional header/footer. |
| `Setting` | The control namespace — `Setting.toggle`, `Setting.slider`, … (a typealias for `SettingsRow`). |

## Controls

Every keyed control persists automatically under its `key`.

```swift
Setting.toggle("Launch at login", key: "launchAtLogin", default: false)

Setting.slider("Opacity", key: "opacity", default: 1, in: 0...1,
               leadingLabel: "Clear", trailingLabel: "Opaque")

Setting.stepper("Font size", key: "fontSize", default: 13, in: 8...32)

Setting.picker("Theme", key: "theme", default: "system",
               options: [.init("system", "System"), .init("light", "Light")])

Setting.segmented("Cursor", key: "cursor", default: "block",
                  options: [.init("block", "Block"), .init("bar", "Bar")])

Setting.color("Accent", key: "accent", default: .blue)

Setting.textField("Font family", key: "font", default: "SF Mono",
                  placeholder: "e.g. JetBrains Mono")

Setting.button("Clear cache…", id: "clearCache",
               systemImage: "trash", role: .destructive) { /* action */ }

Setting.banner(.warning, title: "Experimental", id: "warn",
               detail: "These settings can degrade stability.")

Setting.note("Right-click any row to reset it.", id: "tip")

Setting.custom(id: "myRow", title: "Theme") { MyCustomView() }
```

Most controls take optional `help:` (an ⓘ popover), `keywords:` (extra search
terms), and a typed `validate:` closure.

### Validation

`validate` runs live against the current value and badges the row:

```swift
Setting.textField("Endpoint", key: "endpoint", default: "https://…") { value in
    value.hasPrefix("https://") ? nil : .error("Must use HTTPS.")
}
```

Return `.warning(_)` (amber triangle) or `.error(_)` (red octagon), or `nil`.

## Persistence

By default everything is backed by `UserDefaults.standard`. To use a custom
suite (e.g. an app group), pass a store:

```swift
let store = SettingsStore(defaults: UserDefaults(suiteName: "group.myapp")!)
SettingsRootView(store: store, appName: "MyApp") { … }
```

The store also drives:

- **Modification dots** — a row whose value differs from its default shows an
  accent dot.
- **Per-row reset** — right-click any keyed row → *Reset to Default*.
- **Reset everything** — `SettingsStore.standard.resetAll()`.

Read values elsewhere in your app via `store.bool("key", default:)`,
`store.double(...)`, `store.string(...)`, `store.color(...)`, or
`store.binding("key", default:)`.

## Search

Search is automatic. Every titled control is indexed by title, subtitle, and
`keywords`. The sidebar search field filters across all panes and navigates to
the matching pane on selection. Nothing to wire.

## Sidebar grouping

Give panes a `group:` label and they bucket under it in the sidebar, in
first-appearance order. Panes without a group form the top bucket — the macOS
idiom for the catch-all "General" section.

## Window sizing

By default the window is **fixed-width** (the macOS System Settings feel): the
user can't drag it wider or narrower, the zoom button and full-screen are
disabled, and only the height is resizable. Override per-app:

```swift
// Fixed (default) — pinned width, resizable height:
SettingsRootView(appName: "MyApp", width: .fixed(760), sidebarWidth: .fixed(220)) { … }

// Fixed by default but adjustable if the user needs it:
SettingsRootView(appName: "MyApp",
                 width: .resizable(min: 715, ideal: 740, max: 960),
                 sidebarWidth: .resizable(min: 200, ideal: 220, max: 280)) { … }
```

`width` and `sidebarWidth` each take `.fixed(_)` or `.resizable(min:ideal:max:)`.
`minHeight` / `idealHeight` are also parameters. For a truly pinned window, pair
this with `.windowResizability(.contentSize)` on your `Scene` (the demo does).

## Dynamic / conditional content

The `{ … }` builders support `if`, `if let`, `if/else`, and `for`. For fully
dynamic assembly, every level also has an array initializer:

```swift
SettingsSection("Plugins", rows: plugins.map { p in
    Setting.toggle(p.name, key: "plugin.\(p.id)")
})
```

## Design-system components

The building blocks are public if you want them à la carte: `SKBanner`,
`SKHeroCard`, `SKSlider`, `SKSidebarIcon`, `SKValidationBadge`, `SKRowAffix`,
`SKPaneHeader`, `SKPalettePreview`, `SKHelpTooltip`, and `SKTokens` (spacing,
radii, accent). Set `SKTokens.accent` once to brand the kit.

## License

MIT.
