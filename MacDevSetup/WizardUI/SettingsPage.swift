import Catalog
import DesignSystem
import SwiftUI

/// The macOS page: family tabs, one card per section, one row per setting.
struct SettingsPage: View {
    @Binding var wizard: Wizard
    @State private var family = "System"
    private static let families = ["System", "Input", "Desktop", "Apps"]

    var body: some View {
        let items = wizard.step(for: .macos)?.items ?? []
        ScrollView(.horizontal, showsIndicators: false) {
            DSSegmentedPicker(selection: $family, options: Self.families.map { name in
                let ticked = items.filter { $0.family == name && wizard.isOn($0.id, on: .macos) }.count
                return (name, ticked > 0 ? "\(name) · \(ticked)" : name)
            })
        }
        ForEach(items.filter { $0.family == family }) { item in section(item) }
    }

    private func section(_ item: Catalog.Item) -> some View {
        let on = wizard.isOn(item.id, on: .macos)
        return VStack(alignment: .leading, spacing: 0) {
            HStack(spacing: Spacing.space2) {
                ProductIcon(asset: item.icon, fallback: item.symbol)
                Text(item.name).font(.ds.headline).accessibilityHidden(true)
                InfoButton(title: item.name, text: item.info)
                Spacer()
                Toggle(isOn: Binding(get: { on }, set: { _ in wizard.toggle(item.id) })) { EmptyView() }
                    .toggleStyle(GradientSwitchStyle()).fixedSize()
                    .accessibilityLabel(item.name)
            }
            .padding(.horizontal, Spacing.space4)
            .padding(.vertical, Spacing.space2)
            ForEach(item.settings ?? []) { setting in
                Divider()
                SettingRow(setting: setting, wizard: $wizard)
            }
            .opacity(on ? 1 : 0.45)
            .disabled(!on)
        }
        .background(Color.ds.surface, in: RoundedRectangle(cornerRadius: Radius.lg))
        .overlay(RoundedRectangle(cornerRadius: Radius.lg).strokeBorder(Color.ds.border))
    }
}

private struct SettingRow: View {
    let setting: Catalog.Setting
    @Binding var wizard: Wizard
    @State private var draft = ""
    @FocusState private var editing: Bool

    var body: some View {
        let included = wizard.isIncluded(setting)
        HStack(spacing: Spacing.space2) {
            Toggle(isOn: Binding(get: { included }, set: { wizard.include(setting, $0) })) { EmptyView() }
                .toggleStyle(GradientSwitchStyle()).fixedSize()
                .accessibilityLabel("Include \(setting.name)")
                .accessibilityHint("Include this setting")
            Text(setting.name).accessibilityHidden(true)
            InfoButton(title: setting.name, text: setting.info)
            Spacer(minLength: Spacing.space2)
            Group {
                if setting.kind != .action, wizard.value(setting) != setting.default {
                    Button("Reset") { wizard.set(setting, to: setting.default ?? ""); draft = wizard.value(setting) }
                        .buttonStyle(.link).font(.ds.caption)
                        .accessibilityLabel("Reset \(setting.name)")
                }
                control
            }
            .disabled(!included)
        }
        .padding(.horizontal, Spacing.space4)
        .padding(.vertical, Spacing.space2)
    }

    // Bindings call this from a closure: passing `set` itself crashes the Xcode 26.6 compiler.
    private func set(_ value: String) { wizard.set(setting, to: value) }

    @ViewBuilder private var control: some View {
        let value = wizard.value(setting)
        let options = setting.options ?? []
        switch setting.kind {
        case .toggle where options.count == 2:
            DSSegmentedPicker(selection: Binding(get: { value }, set: { set($0) }), options: options.map { ($0.value, $0.label) })
                .fixedSize()
                .accessibilityElement(children: .contain)
                .accessibilityLabel(setting.name)
        case .choice:
            Picker(setting.name, selection: Binding(get: { value }, set: { set($0) })) {
                ForEach(options, id: \.value) { Text($0.label).tag($0.value) }
            }
            .pickerStyle(.menu).labelsHidden().fixedSize()
        case .number:
            let lo = setting.min ?? 0, hi = max(setting.max ?? 100, lo)
            let number = Self.clamp(Double(value) ?? lo, lo, hi)
            let binding = Binding(get: { number }, set: { set(Self.format(Self.clamp($0, lo, hi), setting)) })
            Group {
                if let step = setting.step, step > 0 {
                    Slider(value: binding, in: lo...hi, step: step)
                } else {
                    Slider(value: binding, in: lo...hi)
                }
            }
            .frame(width: 160)
            .accessibilityLabel(setting.name)
            .accessibilityValue(Self.label(number, setting))
            Text(Self.label(number, setting)).font(.ds.caption).foregroundStyle(Color.ds.inkMuted)
                .monospacedDigit().frame(width: 56, alignment: .leading)
                .accessibilityHidden(true)
        case .text:
            TextField(setting.name, text: $draft)
                .textFieldStyle(.roundedBorder).labelsHidden().frame(width: 200)
                .focused($editing)
                .onAppear { draft = value }
                .onChange(of: value) { if !editing { draft = value } }
                .onSubmit(commit)
                .onChange(of: editing) { if !editing { commit() } }
                // Tab change, Continue or sidebar can remove the row without moving focus.
                .onDisappear { if draft != wizard.value(setting) { commit() } }
        default:
            EmptyView()  // actions only run or skip
        }
    }

    /// A typed `skip` or an empty field goes back to the default; the screenshot folder must also
    /// be a path (starting with / or ~). The script never gets an empty or malformed value.
    private func commit() {
        let text = draft.trimmingCharacters(in: .whitespaces)
        let valid = !text.isEmpty && text != "skip"
            && (setting.id != "OSX_SCREENSHOT_DIR" || text.hasPrefix("/") || text.hasPrefix("~"))
        set(valid ? text : setting.default ?? "")
        draft = wizard.value(setting)
    }

    static func clamp(_ x: Double, _ lo: Double, _ hi: Double) -> Double { x.isFinite ? min(max(x, lo), hi) : lo }

    static func format(_ x: Double, _ s: Catalog.Setting) -> String {
        s.integer == true ? String(Int(x.rounded())) : String(format: "%g", x)
    }

    /// The nearest named stop, else the number.
    static func label(_ x: Double, _ s: Catalog.Setting) -> String {
        let stops = (s.options ?? []).compactMap { o in Double(o.value).map { (abs($0 - x), o.label) } }
        return stops.min { $0.0 < $1.0 }?.1 ?? format(x, s)
    }
}
