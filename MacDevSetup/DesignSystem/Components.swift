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

/// The installed app's own icon, never redrawn. Falls back to an SF Symbol.
/// 32pt icon in a 40pt slot.
public struct ProductIcon: View {
    let bundleID: String
    let fallback: String
    public init(bundleID: String, fallback: String) {
        self.bundleID = bundleID
        self.fallback = fallback
    }

    public var body: some View {
        Group {
            if let url = NSWorkspace.shared.urlForApplication(withBundleIdentifier: bundleID) {
                Image(nsImage: NSWorkspace.shared.icon(forFile: url.path)).resizable()
            } else {
                Image(systemName: fallback).resizable().scaledToFit().padding(Spacing.space1)
                    .foregroundStyle(Color.ds.ink)
            }
        }
        .frame(width: 32, height: 32)
        .frame(width: 40, height: 40)
        .accessibilityHidden(true)
    }
}
