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

/// Pins the sidebar column to a fixed width and makes the divider
/// non-draggable / non-collapsible.
///
/// `navigationSplitViewColumnWidth(min:ideal:max:)` only *hints* the width — the
/// divider stays draggable, and dragging it desyncs the column frame from its
/// (still ~fixed-width) content, which clips the sidebar. SwiftUI's
/// `NavigationSplitView` is backed by an `NSSplitViewController`, so the durable
/// fix is to clamp the sidebar `NSSplitViewItem`'s `minimumThickness` ==
/// `maximumThickness` and disable collapse. Re-applied on every SwiftUI update
/// (cheap, idempotent), which also heals any reset SwiftUI does on its own.
@MainActor
func pinSidebar(in window: NSWindow, to width: CGFloat) {
    guard let splitView = firstSplitView(in: window.contentView) else { return }

    // Preferred path: the controller-level API truly locks the pane.
    if let controller = enclosingSplitViewController(of: splitView),
       let sidebar = controller.splitViewItems.first {
        if sidebar.minimumThickness != width { sidebar.minimumThickness = width }
        if sidebar.maximumThickness != width { sidebar.maximumThickness = width }
        sidebar.canCollapse = false
        return
    }

    // Fallback: pin the sidebar subview's width directly.
    if let sidebarView = splitView.arrangedSubviews.first {
        for constraint in sidebarView.constraints where constraint.identifier == "SK.sidebarWidth" {
            constraint.isActive = false
        }
        let constraint = sidebarView.widthAnchor.constraint(equalToConstant: width)
        constraint.identifier = "SK.sidebarWidth"
        constraint.priority = NSLayoutConstraint.Priority(999)
        constraint.isActive = true
    }
}

@MainActor
private func firstSplitView(in view: NSView?) -> NSSplitView? {
    guard let view else { return nil }
    if let split = view as? NSSplitView { return split }
    for subview in view.subviews {
        if let found = firstSplitView(in: subview) { return found }
    }
    return nil
}

@MainActor
private func enclosingSplitViewController(of splitView: NSSplitView) -> NSSplitViewController? {
    var responder: NSResponder? = splitView
    while let current = responder {
        if let controller = current as? NSSplitViewController { return controller }
        responder = current.nextResponder
    }
    return splitView.delegate as? NSSplitViewController
}
