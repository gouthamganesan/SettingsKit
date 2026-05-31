import SwiftUI

/// One row in a settings pane — the atomic unit of the data-driven model.
///
/// A `SettingsRow` is *data*: it carries the metadata SettingsKit needs to index
/// the row for search, draw its modification dot, run its validator, and offer
/// per-row reset — plus a `content` closure that produces the interactive
/// control. You almost never construct one directly; use the control factories
/// (`.toggle`, `.slider`, `.picker`, `.color`, …) which fill all of this in.
///
/// ### Layout
/// - `.labeled` — SettingsKit draws `LabeledContent` with the title + affixes on
///   the leading edge and `content` (just the control) trailing. Used by toggle,
///   picker, color, text field, stepper.
/// - `.full` — `content` spans the row and is responsible for its own label and
///   affixes. Used by slider, banner, note, button, and custom rows.
public struct SettingsRow: Identifiable {
    public enum Layout: Sendable { case labeled, full }

    public let id: String
    /// Title shown in the label and indexed for search. `nil` for purely
    /// decorative rows (notes, banners) unless they opt into search.
    public var title: String?
    /// Optional secondary text used only for the search index.
    public var subtitle: String?
    /// The persistence key this row binds to, if any. Drives the modification
    /// dot and per-row reset.
    public var key: String?
    /// Help text revealed by the row's ⓘ button.
    public var help: String?
    /// Small footnote under the help text (e.g. the raw key name).
    public var helpFootnote: String?
    /// Extra search terms that don't appear in the UI.
    public var keywords: [String]
    /// When `true` the row is omitted from the global search index.
    public var searchExcluded: Bool
    public var layout: Layout

    /// Runs against the live store, returning an issue to badge the row with.
    var validate: (@MainActor (SettingsStore) -> SKValidationIssue?)?
    /// Produces the row's control (`.labeled`) or its whole body (`.full`).
    var content: @MainActor (SettingsStore) -> AnyView

    init(
        id: String,
        title: String? = nil,
        subtitle: String? = nil,
        key: String? = nil,
        help: String? = nil,
        helpFootnote: String? = nil,
        keywords: [String] = [],
        searchExcluded: Bool = false,
        layout: Layout,
        validate: (@MainActor (SettingsStore) -> SKValidationIssue?)? = nil,
        content: @escaping @MainActor (SettingsStore) -> AnyView
    ) {
        self.id = id
        self.title = title
        self.subtitle = subtitle
        self.key = key
        self.help = help
        self.helpFootnote = helpFootnote
        self.keywords = keywords
        self.searchExcluded = searchExcluded
        self.layout = layout
        self.validate = validate
        self.content = content
    }

    /// The search-index entry for this row, or `nil` if it shouldn't be indexed.
    @MainActor
    func searchEntry(paneID: String) -> SKSearchableRow? {
        guard !searchExcluded, let title else { return nil }
        return SKSearchableRow(
            id: "\(paneID).\(id)",
            paneID: paneID,
            title: title,
            subtitle: subtitle,
            keywords: keywords
        )
    }
}

// MARK: - Control factories

public extension SettingsRow {
    /// A boolean switch. Auto-persists `key` to the store.
    static func toggle(
        _ title: String,
        key: String,
        default def: Bool = false,
        subtitle: String? = nil,
        help: String? = nil,
        keywords: [String] = [],
        validate: (@MainActor (Bool) -> SKValidationIssue?)? = nil
    ) -> SettingsRow {
        SettingsRow(
            id: key, title: title, subtitle: subtitle, key: key, help: help,
            keywords: keywords, layout: .labeled,
            validate: Self.makeValidator(read: { $0.bool(key, default: def) }, check: validate),
            content: { store in
                AnyView(Toggle("", isOn: store.binding(key, default: def)).labelsHidden())
            }
        )
    }

    /// A continuous slider with System-Settings-style end labels and a live
    /// value readout. Full-width layout.
    static func slider(
        _ title: String,
        key: String,
        default def: Double,
        in range: ClosedRange<Double>,
        leadingLabel: String? = nil,
        trailingLabel: String? = nil,
        format: String = "%.2f",
        help: String? = nil,
        keywords: [String] = [],
        validate: (@MainActor (Double) -> SKValidationIssue?)? = nil
    ) -> SettingsRow {
        SettingsRow(
            id: key, title: title, key: key, help: help, keywords: keywords,
            layout: .full,
            validate: Self.makeValidator(read: { $0.double(key, default: def) }, check: validate),
            content: { store in
                AnyView(
                    VStack(alignment: .leading, spacing: 8) {
                        HStack(spacing: 6) {
                            Text(title)
                            SKRowAffix(
                                issue: validate?(store.double(key, default: def)),
                                isModified: store.isModified(key),
                                help: help
                            )
                            Spacer(minLength: 8)
                            Text(String(format: format, store.double(key, default: def)))
                                .foregroundStyle(.secondary)
                                .monospacedDigit()
                        }
                        SKSlider(
                            value: store.binding(key, default: def),
                            in: range,
                            leadingLabel: leadingLabel ?? Self.trim(range.lowerBound),
                            trailingLabel: trailingLabel ?? Self.trim(range.upperBound)
                        )
                    }
                )
            }
        )
    }

    /// An integer stepper with a numeric readout. Labeled layout.
    static func stepper(
        _ title: String,
        key: String,
        default def: Int,
        in range: ClosedRange<Int>,
        step: Int = 1,
        help: String? = nil,
        keywords: [String] = []
    ) -> SettingsRow {
        SettingsRow(
            id: key, title: title, key: key, help: help, keywords: keywords,
            layout: .labeled,
            content: { store in
                AnyView(
                    HStack(spacing: 8) {
                        Text("\(store.int(key, default: def))")
                            .monospacedDigit()
                            .foregroundStyle(.secondary)
                        Stepper("", value: store.binding(key, default: def), in: range, step: step)
                            .labelsHidden()
                    }
                )
            }
        )
    }

    /// A menu (pop-up) picker over string-valued options. Labeled layout.
    static func picker(
        _ title: String,
        key: String,
        default def: String,
        options: [SKOption],
        help: String? = nil,
        keywords: [String] = [],
        validate: (@MainActor (String) -> SKValidationIssue?)? = nil
    ) -> SettingsRow {
        SettingsRow(
            id: key, title: title, key: key, help: help, keywords: keywords,
            layout: .labeled,
            validate: Self.makeValidator(read: { $0.string(key, default: def) }, check: validate),
            content: { store in
                AnyView(
                    Picker("", selection: store.binding(key, default: def)) {
                        ForEach(options) { option in
                            Text(option.label).tag(option.value)
                        }
                    }
                    .labelsHidden()
                    .fixedSize()
                )
            }
        )
    }

    /// A segmented control over string-valued options. Full-width layout so the
    /// segments get room to breathe.
    static func segmented(
        _ title: String,
        key: String,
        default def: String,
        options: [SKOption],
        help: String? = nil,
        keywords: [String] = []
    ) -> SettingsRow {
        SettingsRow(
            id: key, title: title, key: key, help: help, keywords: keywords,
            layout: .full,
            content: { store in
                AnyView(
                    VStack(alignment: .leading, spacing: 8) {
                        HStack(spacing: 6) {
                            Text(title)
                            SKRowAffix(isModified: store.isModified(key), help: help)
                            Spacer(minLength: 0)
                        }
                        Picker("", selection: store.binding(key, default: def)) {
                            ForEach(options) { option in
                                Text(option.label).tag(option.value)
                            }
                        }
                        .labelsHidden()
                        .pickerStyle(.segmented)
                    }
                )
            }
        )
    }

    /// A color well. Stores the chosen color as `#RRGGBBAA`. Labeled layout.
    static func color(
        _ title: String,
        key: String,
        default def: Color,
        supportsOpacity: Bool = true,
        help: String? = nil,
        keywords: [String] = []
    ) -> SettingsRow {
        SettingsRow(
            id: key, title: title, key: key, help: help, keywords: keywords,
            layout: .labeled,
            content: { store in
                AnyView(
                    ColorPicker(
                        "",
                        selection: store.colorBinding(key, default: def),
                        supportsOpacity: supportsOpacity
                    )
                    .labelsHidden()
                )
            }
        )
    }

    /// A single-line text field. Labeled layout.
    static func textField(
        _ title: String,
        key: String,
        default def: String = "",
        placeholder: String = "",
        width: CGFloat = 220,
        help: String? = nil,
        keywords: [String] = [],
        validate: (@MainActor (String) -> SKValidationIssue?)? = nil
    ) -> SettingsRow {
        SettingsRow(
            id: key, title: title, key: key, help: help, keywords: keywords,
            layout: .labeled,
            validate: Self.makeValidator(read: { $0.string(key, default: def) }, check: validate),
            content: { store in
                AnyView(
                    TextField(placeholder, text: store.binding(key, default: def))
                        .textFieldStyle(.roundedBorder)
                        .frame(maxWidth: width)
                )
            }
        )
    }

    /// An action row rendered as a trailing button. Not persisted.
    static func button(
        _ title: String,
        id: String,
        systemImage: String? = nil,
        role: ButtonRole? = nil,
        keywords: [String] = [],
        action: @escaping @MainActor () -> Void
    ) -> SettingsRow {
        SettingsRow(
            id: id, title: title, keywords: keywords, layout: .full,
            content: { _ in
                AnyView(
                    HStack {
                        Button(role: role) {
                            action()
                        } label: {
                            if let systemImage {
                                Label(title, systemImage: systemImage)
                            } else {
                                Text(title)
                            }
                        }
                        Spacer(minLength: 0)
                    }
                )
            }
        )
    }

    /// An inline notice (warning/info). Decorative — excluded from search by
    /// default. Provide a stable `id`.
    static func banner(
        _ kind: SKBanner.Kind,
        title: String,
        id: String,
        detail: String? = nil,
        actionTitle: String? = nil,
        action: (@MainActor () -> Void)? = nil
    ) -> SettingsRow {
        SettingsRow(
            id: id, searchExcluded: true, layout: .full,
            content: { _ in
                AnyView(
                    SKBanner(kind, title: title, detail: detail, actionTitle: actionTitle, action: action)
                        .clipShape(RoundedRectangle(cornerRadius: SKTokens.Radius.card, style: .continuous))
                )
            }
        )
    }

    /// A small caption line for explanatory text. Decorative.
    static func note(_ text: String, id: String) -> SettingsRow {
        SettingsRow(
            id: id, searchExcluded: true, layout: .full,
            content: { _ in
                AnyView(
                    Text(text)
                        .font(.caption)
                        .foregroundStyle(.secondary)
                        .fixedSize(horizontal: false, vertical: true)
                        .frame(maxWidth: .infinity, alignment: .leading)
                )
            }
        )
    }

    /// An escape hatch: drop in any SwiftUI view as a full-width row. Set
    /// `title`/`keywords` to make it searchable.
    static func custom<V: View>(
        id: String,
        title: String? = nil,
        subtitle: String? = nil,
        keywords: [String] = [],
        @ViewBuilder content: @escaping @MainActor () -> V
    ) -> SettingsRow {
        SettingsRow(
            id: id, title: title, subtitle: subtitle,
            keywords: keywords, searchExcluded: title == nil, layout: .full,
            content: { _ in AnyView(content()) }
        )
    }

    /// Trims a trailing `.0` so slider end labels read "1" not "1.00".
    private static func trim(_ value: Double) -> String {
        value == value.rounded() ? String(Int(value)) : String(format: "%g", value)
    }

    /// Lifts a typed `(Value) -> Issue?` check into a row-level
    /// `(SettingsStore) -> Issue?` by reading the live value first. Pulling the
    /// `@MainActor` closure out as an explicitly-typed local anchors inference
    /// (a bare `.map` here trips a compiler isolation-inference crash).
    private static func makeValidator<V>(
        read: @escaping @MainActor (SettingsStore) -> V,
        check: (@MainActor (V) -> SKValidationIssue?)?
    ) -> (@MainActor (SettingsStore) -> SKValidationIssue?)? {
        guard let check else { return nil }
        let validator: @MainActor (SettingsStore) -> SKValidationIssue? = { store in
            check(read(store))
        }
        return validator
    }
}
