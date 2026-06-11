# SettingsKit for macOS

[![Platform](https://img.shields.io/badge/platform-macOS%2014%2B-blue.svg)](https://developer.apple.com/macos/)
[![Swift](https://img.shields.io/badge/Swift-6-orange.svg)](https://swift.org)
[![SPM](https://img.shields.io/badge/SPM-compatible-brightgreen.svg)](https://swift.org/package-manager/)
[![License](https://img.shields.io/badge/license-MIT-lightgrey.svg)](LICENSE)

A drop-in, **data-driven** settings layer for macOS apps, built around one
opinion: the polished settings window should be the default, not the stretch goal.

A basic settings window is the easy part. SwiftUI's `Settings` scene and a
grouped `Form` get you most of the way in an afternoon. What almost nobody
ships is the polish that makes System Settings feel like System Settings:
search across panes, modified-from-default indicators, per-row reset,
validation, consistent persistence. That layer is tedious per-app work, so it
gets skipped.

SettingsKit makes it the default. Describe your settings as data (panes,
sections, controls) and it renders the modern System-Settings sidebar
experience: traffic lights over a full-height sidebar, a large pinned pane
heading, live search, grouped panes, validation badges, modification dots,
per-row and per-pane reset. Every keyed control auto-saves to `UserDefaults`.
No view-model, no `@AppStorage` plumbing.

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
                 description: "Theme and transparency.", group: "Visual") {
        SettingsSection("Theme") {
            Setting.color("Accent", key: "accent", default: .blue)
            Setting.slider("Opacity", key: "opacity", default: 1, in: 0.3...1)
        }
    }
}
```

That's a complete, searchable, persistent settings window.

> **🧪 Early days. Come kick the tyres.** SettingsKit was extracted from
> [GhosttyConfigurator](https://github.com/gouthamganesan/GhosttyConfigurator),
> so it has shipped in at least one real app, but the package itself is new and
> looking for people to build with it. If you drop it into an app,
> [run the demo](#run-the-demo), or just read the API and have thoughts, I'd
> genuinely love to hear them. See [Try it & share feedback](#try-it--share-feedback).

## Contents

- [How it compares](#how-it-compares) · [Install](#install) · [A complete app](#a-complete-app) · [Run the demo](#run-the-demo)
- [Concepts](#concepts) · [Controls](#controls) · [Validation](#validation)
- [Persistence](#persistence) · [Search](#search) · [Sidebar grouping](#sidebar-grouping)
- [Pane headers](#pane-headers) · [Window sizing](#window-sizing) · [Dynamic content](#dynamic--conditional-content)
- [Design-system components](#design-system-components) · [Footprint](#footprint) · [Requirements](#requirements)
- [Try it & share feedback](#try-it--share-feedback)

## How it compares

The alternatives are good at what they do, so here's the honest landscape:

- **Native `Settings` scene + `Form`.** Free, and fine for a couple of toggles.
  You get the window and the grouped form style; the idiom is tabs, and search,
  reset, validation, and persistence wiring are all yours to build.
- **[sindresorhus/Settings](https://github.com/sindresorhus/Settings).** The
  canonical package, mature and widely used. It renders the classic pre-Sonoma
  tab-toolbar window, and each pane is a container view you fill in yourself.
- **[david-swift/SettingsKit-macOS](https://github.com/david-swift/SettingsKit-macOS).**
  Shares the name (and got there first). Also built around the tab idiom, with
  its own tab/subtab model.

This SettingsKit exists for the other idiom: the sidebar-style System Settings
window macOS itself moved to in Sonoma, described as data rather than assembled
from views. The schema is the point. Because SettingsKit knows what every row
is, search across panes, validation badges, modification dots, reset, and
persistence come for free instead of being per-app work.

## Install

Swift Package Manager. Add the package and depend on the `SettingsKit` product:

```swift
.package(url: "https://github.com/gouthamganesan/SettingsKit.git", branch: "main")
```

(Tagged releases will follow once the API settles; for now, track `main`.)

In Xcode: **File ▸ Add Package Dependencies…**, paste the URL, and add the
`SettingsKit` library to your app target.

## A complete app

`SettingsRootView` is just a view: drop it into a `Scene`. Two scene modifiers
give it the System Settings feel: `.windowToolbarStyle(.unified)` (renders the
pane title as the large heading and keeps the chrome clean) and
`.windowResizability(.contentSize)` (pins the window to its content).

```swift
import SwiftUI
import SettingsKit

@main
struct MyApp: App {
    var body: some Scene {
        WindowGroup("MyApp Settings") {
            SettingsRootView(appName: "MyApp", appSubtitle: "Preferences") {
                SettingsPane("General", systemImage: "gearshape.fill", tint: .gray,
                             description: "App-wide behavior.") {
                    SettingsSection("Startup") {
                        Setting.toggle("Launch at login", key: "launchAtLogin")
                    }
                }
            }
        }
        .windowToolbarStyle(.unified)        // large pane heading + clean chrome
        .windowResizability(.contentSize)    // pinned, System-Settings-style window
    }
}
```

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
| `SettingsPane` | One sidebar destination: title, SF Symbol, `tint`, optional `description` (the heading subtitle), optional `group`. |
| `SettingsSection` | A `Form` section with optional `header`/`footer`. |
| `Setting` | The control namespace: `Setting.toggle`, `Setting.slider`, … (a typealias for `SettingsRow`). |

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

- **Modification dots**: a row whose value differs from its default shows an
  accent dot.
- **Per-row reset**: right-click any keyed row → *Reset to Default*.
- **Per-pane reset**: the heading's circular reset button rolls back every key
  in that pane (enabled only when the pane has changes).
- **Reset everything**: `SettingsStore.standard.resetAll()`.

Read values elsewhere in your app via `store.bool("key", default:)`,
`store.double(...)`, `store.string(...)`, `store.color(...)`, or
`store.binding("key", default:)`.

## Search

Search is automatic. Every titled control is indexed by title, subtitle, and
`keywords`. The sidebar search field filters across all panes and navigates to
the matching pane on selection. Nothing to wire.

## Sidebar grouping

Give panes a `group:` label and they bucket under it in the sidebar, in
first-appearance order. Panes without a group form the top bucket, the macOS
idiom for the catch-all "General" section.

## Pane headers

Each pane leads with a System-Settings-style heading: the pane title as the
large in-content heading, its `description` as the subtitle, and a circular
**reset** button on the trailing edge. The title is rendered natively via
`navigationTitle` / `navigationSubtitle`, so it stays pinned while the form
scrolls, and the traffic lights sit over a full-height sidebar.

This look needs `.windowToolbarStyle(.unified)` on your `Scene` (see
[A complete app](#a-complete-app)); the unified toolbar is what lays the
title/subtitle out as the heading.

## Window sizing

By default the window is **fixed-width** (the macOS System Settings feel): the
user can't drag it wider or narrower, the zoom button and full-screen are
disabled, and only the height is resizable. Override per-app:

```swift
// Fixed (default): pinned width, resizable height:
SettingsRootView(appName: "MyApp", width: .fixed(760), sidebarWidth: .fixed(220)) { … }

// Fixed by default but adjustable if the user needs it:
SettingsRootView(appName: "MyApp",
                 width: .resizable(min: 715, ideal: 740, max: 960),
                 sidebarWidth: .resizable(min: 200, ideal: 220, max: 280)) { … }
```

`width` and `sidebarWidth` each take `.fixed(_)` or `.resizable(min:ideal:max:)`.
`minHeight` / `idealHeight` are also parameters. For a truly pinned window, pair
this with `.windowResizability(.contentSize)` on your `Scene`.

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

## Footprint

SettingsKit is small. Built in release and stripped like a shipping app, it adds
roughly **~150 KB** of compiled code to your binary (measured: ~145 KB in
`__text`). SwiftUI, AppKit, and the Swift runtime all ship with macOS, so they
add **zero**; the only cost is SettingsKit's own statically-linked code. There
are no third-party dependencies.

To reproduce the measurement:

```bash
swift build -c release
strip -rSTx .build/release/SettingsKitDemo -o /tmp/sk-stripped
size -m /tmp/sk-stripped     # inspect the __TEXT segment
```

## Requirements

- **macOS 14+**, **Swift 6**, no third-party dependencies.
- The large pinned pane heading is the modern System Settings treatment that
  macOS renders for a `navigationTitle` under the macOS 26 SDK. On earlier
  systems the title still appears (in the unified toolbar), just without the
  oversized heading. Build with the latest Xcode for the full treatment.

## Try it & share feedback

SettingsKit is young, and the fastest way to make it better is to have real
people put it in front of real settings windows. **You're invited.**

**The ask is small:** add the package, render one pane, and tell me how it felt.

```swift
.package(url: "https://github.com/gouthamganesan/SettingsKit.git", branch: "main")
```

Or just clone and run the worked example. No setup, no account:

```bash
git clone https://github.com/gouthamganesan/SettingsKit.git
cd SettingsKit && swift run SettingsKitDemo
```

Things I'd love to hear, however small:

- **Did the data-driven model click?** Could you express your app's settings as
  panes/sections/controls, or did you hit a wall?
- **What's missing?** A control type, a layout, an escape hatch: tell me.
- **Does it feel native?** Spacing, headers, search, reset: where does it break
  the System Settings illusion?
- **Rough edges.** Confusing API, a default that surprised you, a doc that lied.

**How to reach me:**

- 🐛 [Open an issue](https://github.com/gouthamganesan/SettingsKit/issues) for bugs,
  feature ideas, or just "here's what tripped me up." No template, no ceremony.
- 💬 [Start a discussion](https://github.com/gouthamganesan/SettingsKit/discussions)
  for questions, show-and-tell, or design debates.
- 🔧 **PRs welcome.** Small fixes, new controls, doc tweaks, all fair game. If
  it's a bigger idea, open an issue first so we can shape it together.
- ⭐ If it saved you time, a star helps others find it.

No contribution is too small, and "I tried it and bounced off because…" is some
of the most valuable feedback there is. Thanks for taking a look.

## License

MIT. See [LICENSE](LICENSE).
