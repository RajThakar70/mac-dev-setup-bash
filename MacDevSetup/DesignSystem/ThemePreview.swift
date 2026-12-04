import SwiftUI

/// Every colour, plus type, status, product icons and the Ember components.
public struct ThemePreview: View {
    public init() {}

    static let marks = [
        "apple", "docker", "git", "github", "gnu", "gnubash", "googlechrome", "homebrew", "iterm2", "mongodb", "mysql", "nodedotjs", "postgresql", "python", "redis", "safari", "vim", "visualstudiocode", "xcode", "zsh",
    ]

    public var body: some View {
        HStack(alignment: .top, spacing: 0) {
            column("Dark", .dark)
        }
    }

    private func column(_ title: String, _ scheme: ColorScheme) -> some View {
        VStack(alignment: .leading, spacing: Spacing.space2) {
            Text(title).font(.ds.title)
            ForEach(Color.ds.all, id: \.name) { item in
                HStack(spacing: Spacing.space2) {
                    RoundedRectangle(cornerRadius: Radius.md)
                        .fill(item.color)
                        .overlay(RoundedRectangle(cornerRadius: Radius.md).stroke(Color.ds.border))
                        .frame(width: 56, height: 24)
                    Text(item.name).font(.ds.code)
                }
            }
            Divider()
            Text("Display").font(.ds.display)
            Text("Title").font(.ds.title)
            Text("Headline").font(.ds.headline)
            Text("Body text").font(.ds.body)
            Text("Caption").font(.ds.caption).foregroundStyle(Color.ds.inkMuted)
            HStack(spacing: Spacing.space1) {
                Text("$").foregroundStyle(Color.ds.signal)
                Text("brew install git").foregroundStyle(Color.ds.terminalInk)
            }
            .font(.ds.code)
            .padding(Spacing.space2)
            .background(Color.ds.terminal, in: RoundedRectangle(cornerRadius: Radius.lg))
            ForEach(DSStatus.allCases, id: \.self) { StatusLabel($0) }
            Divider()
            Components()
            HStack(spacing: Spacing.space2) {
                ProductIcon(bundleID: "com.microsoft.VSCode", asset: "visualstudiocode", fallback: "chevron.left.forwardslash.chevron.right")
                ProductIcon(bundleID: "com.google.Chrome", asset: "googlechrome", fallback: "globe")
                ProductIcon(bundleID: "com.googlecode.iterm2", asset: "iterm2", fallback: "terminal")
            }
            // Every bundled mark, as shown when the app isn't installed.
            ForEach(Array(stride(from: 0, to: Self.marks.count, by: 5)), id: \.self) { start in
                HStack(spacing: Spacing.space1) {
                    ForEach(Self.marks[start..<min(start + 5, Self.marks.count)], id: \.self) {
                        ProductIcon(asset: $0, fallback: "questionmark")
                    }
                }
            }
        }
        .foregroundStyle(Color.ds.ink)
        .padding(Spacing.space8)
        .frame(width: 280, alignment: .leading)
        .background(Color.ds.bg)
        .environment(\.colorScheme, scheme)
    }
}

private struct Components: View {
    @State private var tab = 1
    @State private var on = true

    var body: some View {
        VStack(alignment: .leading, spacing: Spacing.space2) {
            DSSegmentedPicker(selection: $tab, options: [(1, "Apps"), (2, "Tools")])
            HStack { RoundTick(isOn: true); RoundTick(isOn: false) }
            Toggle("Switch", isOn: $on).toggleStyle(GradientSwitchStyle())
            HStack { Button("Continue") {}.buttonStyle(PrimaryButtonStyle()); InfoButton(title: "Git", text: "Version control.") }
        }
    }
}

#Preview { ThemePreview() }
