import SwiftUI

/// The persistence brain of SettingsKit.
///
/// A `SettingsStore` is an `@Observable`, `UserDefaults`-backed key/value bag
/// that vends typed SwiftUI `Binding`s. Controls read and write through it, so
/// a developer never has to wire `@AppStorage` or a view-model by hand — every
/// keyed control auto-persists.
///
/// ## Why not just `@AppStorage`?
/// `@AppStorage` is per-property and can't be introspected. SettingsKit needs a
/// store it can ask *"is this key modified from its default?"* and *"reset this
/// key"* generically across hundreds of rows — features that power the
/// modification dots, per-row reset, and "Reset all" affordances for free.
///
/// ## Observation model
/// Reads register a dependency on a private `revision` counter; any write bumps
/// it. That means every observing view re-renders on any change — which is the
/// right trade for a settings window (tiny scale, total correctness) and avoids
/// the "modifying state during view update" trap that naïve dictionary-backed
/// observables fall into.
///
/// ## Custom backing stores
/// Persistence defaults to `UserDefaults.standard`. Pass any `UserDefaults`
/// (e.g. a suite for an app group) to the initializer. The public typed API
/// (`bool(_:default:)`, `binding(...)`, `reset(_:)`, …) is deliberately small
/// so a future non-`UserDefaults` backing store can adopt it.
@MainActor
@Observable
public final class SettingsStore {
    /// Shared store backed by `UserDefaults.standard`. Most apps use this.
    public static let standard = SettingsStore()

    @ObservationIgnored private let defaults: UserDefaults

    /// In-memory mirror. `@ObservationIgnored` so hydrating it inside a getter
    /// doesn't trip SwiftUI's "state mutated during view update" runtime check —
    /// observation is driven solely by `revision`.
    @ObservationIgnored private var storage: [String: Any] = [:]

    /// Registered default per key, captured the first time a control asks for a
    /// value. Powers modification state and reset.
    @ObservationIgnored private var registeredDefaults: [String: Any] = [:]

    /// The single observed property. Reading it inside an accessor establishes
    /// the SwiftUI dependency; bumping it on write invalidates observers.
    private var revision = 0

    public init(defaults: UserDefaults = .standard) {
        self.defaults = defaults
    }

    // MARK: - Defaults registry

    /// Records the default for `key` if not already known. Idempotent — the
    /// first registration wins, so declaring the same key twice with different
    /// defaults is a programmer error that surfaces as the first value sticking.
    public func registerDefault(_ value: Any, for key: String) {
        if registeredDefaults[key] == nil {
            registeredDefaults[key] = value
        }
    }

    /// The registered default for `key`, or `nil` if no control has claimed it.
    public func defaultValue(for key: String) -> Any? {
        registeredDefaults[key]
    }

    // MARK: - Raw access

    /// Current raw value: in-memory mirror → `UserDefaults` → registered default.
    public func raw(_ key: String) -> Any? {
        _ = revision // establish observation dependency
        if let cached = storage[key] {
            return cached
        }
        if let stored = defaults.object(forKey: key) {
            storage[key] = stored
            return stored
        }
        return registeredDefaults[key]
    }

    /// Writes `value` (or removes the key when `nil`) to both the mirror and
    /// `UserDefaults`, then notifies observers.
    public func set(_ value: Any?, for key: String) {
        if let value {
            storage[key] = value
            defaults.set(value, forKey: key)
        } else {
            storage[key] = nil
            defaults.removeObject(forKey: key)
        }
        revision &+= 1
    }

    // MARK: - Typed accessors

    public func bool(_ key: String, default def: Bool = false) -> Bool {
        registerDefault(def, for: key)
        return raw(key) as? Bool ?? def
    }

    public func int(_ key: String, default def: Int = 0) -> Int {
        registerDefault(def, for: key)
        if let i = raw(key) as? Int { return i }
        if let d = raw(key) as? Double { return Int(d) }
        return def
    }

    public func double(_ key: String, default def: Double = 0) -> Double {
        registerDefault(def, for: key)
        if let d = raw(key) as? Double { return d }
        if let i = raw(key) as? Int { return Double(i) }
        return def
    }

    public func string(_ key: String, default def: String = "") -> String {
        registerDefault(def, for: key)
        return raw(key) as? String ?? def
    }

    public func color(_ key: String, default def: Color) -> Color {
        registerDefault(def.sk_hexRGBA, for: key)
        if let hex = raw(key) as? String, let c = Color(sk_hex: hex) { return c }
        return def
    }

    // MARK: - Bindings

    public func binding(_ key: String, default def: Bool) -> Binding<Bool> {
        Binding(get: { self.bool(key, default: def) },
                set: { self.set($0, for: key) })
    }

    public func binding(_ key: String, default def: Int) -> Binding<Int> {
        Binding(get: { self.int(key, default: def) },
                set: { self.set($0, for: key) })
    }

    public func binding(_ key: String, default def: Double) -> Binding<Double> {
        Binding(get: { self.double(key, default: def) },
                set: { self.set($0, for: key) })
    }

    public func binding(_ key: String, default def: String) -> Binding<String> {
        Binding(get: { self.string(key, default: def) },
                set: { self.set($0, for: key) })
    }

    public func colorBinding(_ key: String, default def: Color) -> Binding<Color> {
        registerDefault(def.sk_hexRGBA, for: key)
        return Binding(get: { self.color(key, default: def) },
                       set: { self.set($0.sk_hexRGBA, for: key) })
    }

    // MARK: - Modification & reset

    /// `true` when the live value differs from the registered default. Drives the
    /// modification dot and whether per-row "Reset to Default" is offered.
    public func isModified(_ key: String) -> Bool {
        guard let def = registeredDefaults[key] else { return false }
        let current = storage[key] ?? defaults.object(forKey: key) ?? def
        return !Self.areEqual(current, def)
    }

    /// Reverts `key` to its registered default by clearing any override.
    public func reset(_ key: String) {
        set(nil, for: key)
    }

    /// Reverts every key the store knows about back to its default.
    public func resetAll() {
        for key in registeredDefaults.keys {
            storage[key] = nil
            defaults.removeObject(forKey: key)
        }
        revision &+= 1
    }

    /// Loose equality across the handful of plist scalar types SettingsKit
    /// stores. Falls back to string description for anything exotic.
    private static func areEqual(_ a: Any, _ b: Any) -> Bool {
        switch (a, b) {
        case let (l as Bool, r as Bool): return l == r
        case let (l as Int, r as Int): return l == r
        case let (l as Double, r as Double): return l == r
        case let (l as String, r as String): return l == r
        case let (l as NSNumber, r as NSNumber): return l == r
        default: return String(describing: a) == String(describing: b)
        }
    }
}
