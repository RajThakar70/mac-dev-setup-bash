import SwiftUI

/// Every colour in both appearances, plus type, status and product icons.
public struct ThemePreview: View {
    public init() {}

    public var body: some View {
        HStack(alignment: .top, spacing: 0) {
            column("Light", .light)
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
            HStack(spacing: Spacing.space2) {
                ProductIcon(bundleID: "com.microsoft.VSCode", fallback: "chevron.left.forwardslash.chevron.right")
                ProductIcon(bundleID: "com.google.Chrome", fallback: "globe")
                ProductIcon(bundleID: "com.googlecode.iterm2", fallback: "terminal")
            }
        }
        .foregroundStyle(Color.ds.ink)
        .padding(Spacing.space8)
        .frame(width: 280, alignment: .leading)
        .background(Color.ds.bg)
        .environment(\.colorScheme, scheme)
    }
}

#Preview { ThemePreview() }
