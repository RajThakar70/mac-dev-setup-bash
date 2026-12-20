import AppKit
import SwiftUI

// Design system rules that code can enforce. The others are in the doc comments in Theme.swift:
// accent is for action fills only; the app is dark-only.

/// Status is always a symbol plus a word, never colour alone.
public enum DSStatus: CaseIterable, Sendable {
    case installed, warning, failed, skipped, downloading, queued

    public var symbol: String {
        switch self {
        case .installed: "checkmark.circle.fill"
        case .warning: "exclamationmark.triangle.fill"
        case .failed: "xmark.circle.fill"
        case .skipped: "minus.circle"
        case .downloading: "arrow.down.circle"
        case .queued: "clock"
        }
    }

    public var label: String {
        switch self {
        case .installed: "Installed"
        case .warning: "Restart needed"
        case .failed: "Failed"
        case .skipped: "Skipped"
        case .downloading: "Installing"
        case .queued: "Queued"
        }
    }

    var color: Color {
        switch self {
        case .installed: .ds.success
        case .warning: .ds.warning
        case .failed: .ds.error
        case .skipped, .downloading, .queued: .ds.inkMuted
        }
    }
}

public struct StatusLabel: View {
    let status: DSStatus
    public init(_ status: DSStatus) { self.status = status }
    public var body: some View {
        Label(status.label, systemImage: status.symbol)
            .font(.ds.caption)
            .foregroundStyle(status.color)
    }
}

/// Where a product's icon comes from: the installed app, else the bundled mark, else an SF Symbol.
public enum ProductArtwork: Equatable {
    case installed(URL)
    case bundled(String)
    case symbol

    public static func resolve(bundleID: String?, asset: String?) -> ProductArtwork {
        if let bundleID, let url = NSWorkspace.shared.urlForApplication(withBundleIdentifier: bundleID) {
            return .installed(url)
        }
        if let asset, image(asset) != nil { return .bundled(asset) }
        return .symbol
    }

    /// A one-colour product mark from ProductIcons.xcassets.
    public static func image(_ name: String) -> NSImage? {
        Bundle.module.image(forResource: name)
    }
}

/// 32pt icon in a 40pt slot. App icons are never redrawn; one-colour marks are drawn in ink.
public struct ProductIcon: View {
    let bundleID: String?
    let asset: String?
    let fallback: String
    public init(bundleID: String? = nil, asset: String? = nil, fallback: String) {
        self.bundleID = bundleID
        self.asset = asset
        self.fallback = fallback
    }

    public var body: some View {
        Group {
            switch ProductArtwork.resolve(bundleID: bundleID, asset: asset) {
            case .installed(let url):
                Image(nsImage: NSWorkspace.shared.icon(forFile: url.path)).resizable()
            case .bundled(let name):
                Image(name, bundle: .module).renderingMode(.template).resizable().scaledToFit()
                    .padding(Spacing.space1)
                    .frame(width: 30, height: 30)
                    .background(Color.ds.surface, in: RoundedRectangle(cornerRadius: Radius.md))
            case .symbol:
                Image(systemName: fallback).resizable().scaledToFit().padding(Spacing.space1)
            }
        }
        .foregroundStyle(Color.ds.ink)
        .frame(width: 32, height: 32)
        .frame(width: 40, height: 40)
        .accessibilityHidden(true)
    }
}

public extension LinearGradient {
    /// Orange to pink at 135 degrees: primary button, ticks, switch, selected segment.
    static let dsAccent = LinearGradient(colors: [.ds.accent, .ds.accentEnd], startPoint: .topLeading, endPoint: .bottomTrailing)
}

/// Gradient fill even when the window isn't key, which the system's prominent style doesn't keep.
public struct PrimaryButtonStyle: ButtonStyle {
    @Environment(\.isEnabled) private var isEnabled
    public init() {}

    public func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .font(.ds.body.weight(.semibold))
            .foregroundStyle(Color.ds.onAccent)
            .padding(.horizontal, Spacing.space4)
            .padding(.vertical, Spacing.space1)
            .background(LinearGradient.dsAccent, in: RoundedRectangle(cornerRadius: Radius.md))
            .opacity(!isEnabled ? 0.4 : configuration.isPressed ? 0.8 : 1)
    }
}

/// A soft glow in the top-right corner, behind the content.
public struct GlowBackground: View {
    public init() {}
    public var body: some View {
        ZStack {
            Color.ds.bg
            RadialGradient(colors: [Color.ds.glow.opacity(0.35), .clear], center: .topTrailing, startRadius: 0, endRadius: 420)
        }
        .ignoresSafeArea()
    }
}

/// Segmented tabs: the selected one is filled with the accent gradient.
public struct DSSegmentedPicker<T: Hashable>: View {
    @Binding var selection: T
    let options: [(T, String)]
    public init(selection: Binding<T>, options: [(T, String)]) {
        _selection = selection
        self.options = options
    }

    public var body: some View {
        HStack(spacing: 2) {
            ForEach(options, id: \.0) { value, title in
                let on = value == selection
                Button { selection = value } label: {
                    Text(title)
                        .font(.ds.body.weight(.semibold))
                        .foregroundStyle(on ? Color.ds.onAccent : Color.ds.inkMuted)
                        .padding(.horizontal, Spacing.space2 + Spacing.space1)
                        .padding(.vertical, Spacing.space1)
                        .background { if on { Capsule().fill(LinearGradient.dsAccent) } }
                        .contentShape(Capsule())
                }
                .buttonStyle(.plain)
                .accessibilityAddTraits(on ? .isSelected : [])
            }
        }
        .padding(2)
        .background(Color.ds.surface, in: Capsule())
        .overlay(Capsule().stroke(Color.ds.border.opacity(0.5)))
    }
}

/// Round tick: gradient with a check when on, an empty ring when off.
public struct RoundTick: View {
    let isOn: Bool
    public init(isOn: Bool) { self.isOn = isOn }
    public var body: some View {
        ZStack {
            if isOn {
                Circle().fill(LinearGradient.dsAccent)
                Image(systemName: "checkmark").font(.system(size: 11, weight: .bold)).foregroundStyle(Color.ds.onAccent)
            } else {
                Circle().stroke(Color.ds.border, lineWidth: 1.5)
            }
        }
        .frame(width: 20, height: 20)
        .accessibilityHidden(true)
    }
}

public struct GradientSwitchStyle: ToggleStyle {
    public init() {}
    public func makeBody(configuration: Configuration) -> some View {
        Button { configuration.isOn.toggle() } label: {
            HStack {
                configuration.label
                Spacer()
                Capsule()
                    .fill(configuration.isOn ? AnyShapeStyle(LinearGradient.dsAccent) : AnyShapeStyle(Color.ds.border))
                    .frame(width: 38, height: 22)
                    .overlay(alignment: configuration.isOn ? .trailing : .leading) {
                        Circle().fill(.white).padding(2)
                    }
                    .animation(.easeOut(duration: 0.15), value: configuration.isOn)
            }
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .accessibilityRepresentation { Toggle(isOn: configuration.$isOn) { configuration.label } }
    }
}

/// An info button: hover (after a beat) or click opens a popover with the text.
public struct InfoButton: View {
    let title: String
    let text: String
    @State private var shown = false
    @State private var hover: Task<Void, Never>?
    public init(title: String, text: String) {
        self.title = title
        self.text = text
    }

    public var body: some View {
        Button { hover?.cancel(); shown.toggle() } label: {
            Image(systemName: "info.circle").foregroundStyle(Color.ds.inkMuted)
        }
        .buttonStyle(.plain)
        .onHover { inside in
            hover?.cancel()
            guard inside, !shown else { return }
            hover = Task {
                try? await Task.sleep(for: .milliseconds(400))
                if !Task.isCancelled { shown = true }
            }
        }
        .popover(isPresented: $shown) {
            Text(text)
                .font(.ds.body)
                .foregroundStyle(Color.ds.ink)
                .padding(Spacing.space4)
                .frame(width: 260, alignment: .leading)
                .background(Color.ds.popover)
        }
        .help(text)
        .accessibilityLabel("About \(title)")
        .accessibilityHint(text)
    }
}
