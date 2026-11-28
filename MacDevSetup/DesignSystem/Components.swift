import AppKit
import SwiftUI

// Design system rules that code can enforce. The others are in the doc comments in Theme.swift:
// accent is for action fills only; signal only on dark surfaces or the terminal panel.

/// Status is always a symbol plus a word, never colour alone.
public enum DSStatus: CaseIterable, Sendable {
    case installed, warning, failed, downloading, queued

    public var symbol: String {
        switch self {
        case .installed: "checkmark.circle.fill"
        case .warning: "exclamationmark.triangle.fill"
        case .failed: "xmark.circle.fill"
        case .downloading: "arrow.down.circle"
        case .queued: "clock"
        }
    }

    public var label: String {
        switch self {
        case .installed: "Installed"
        case .warning: "Restart needed"
        case .failed: "Failed"
        case .downloading: "Downloading"
        case .queued: "Queued"
        }
    }

    var color: Color {
        switch self {
        case .installed: .ds.success
        case .warning: .ds.warning
        case .failed: .ds.error
        case .downloading, .queued: .ds.inkMuted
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
