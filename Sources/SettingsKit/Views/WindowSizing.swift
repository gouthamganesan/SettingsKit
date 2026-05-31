import SwiftUI
import AppKit

/// How a dimension (the whole window, or the sidebar column) is sized.
///
/// - `.fixed(_)` pins it: the user can't drag it wider or narrower. This is the
///   macOS *System Settings* feel and the default for a settings window.
/// - `.resizable(min:ideal:max:)` lets the user drag within a range — "fixed by
///   default, adjustable if they need it."
public enum SKWindowWidth: Sendable, Equatable {
    case fixed(CGFloat)
    case resizable(min: CGFloat, ideal: CGFloat, max: CGFloat)

    var isFixed: Bool { if case .fixed = self { return true } else { return false } }

    var minValue: CGFloat {
        switch self {
        case let .fixed(w): w
        case let .resizable(min, _, _): min
        }
    }

    var idealValue: CGFloat {
        switch self {
        case let .fixed(w): w
        case let .resizable(_, ideal, _): ideal
        }
    }

    var maxValue: CGFloat {
        switch self {
        case let .fixed(w): w
        case let .resizable(_, _, max): max
        }
    }
}

/// Bridges to the underlying `NSWindow` so SettingsKit can pin the window the way
/// System Settings does — no zoom button, no full-screen — when the width is
/// fixed. Harmless no-op until the view is in a window.
struct WindowAccessor: NSViewRepresentable {
    let configure: (NSWindow) -> Void

    func makeNSView(context: Context) -> NSView {
        let view = NSView()
        DispatchQueue.main.async { if let window = view.window { configure(window) } }
        return view
    }

    func updateNSView(_ nsView: NSView, context: Context) {
        DispatchQueue.main.async { if let window = nsView.window { configure(window) } }
    }
}
