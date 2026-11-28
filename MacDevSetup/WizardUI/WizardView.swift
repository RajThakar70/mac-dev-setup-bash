import AppKit
import Catalog
import DesignSystem
import Engine
import SwiftUI

public struct WizardView: View {
    @State private var wizard: Wizard
    @State private var showCommands = true
    @State private var installer: Installer?
    @State private var confirmInstall = false
    private let runner: Installer.Runner?
    @Environment(\.colorScheme) private var scheme

    /// Without a runner (no bundled scripts) Install stays disabled.
    public init(catalog: Catalog, page: Wizard.Page = .prepare, runner: Installer.Runner? = nil,
                installer: Installer? = nil) {
        self.runner = runner
        _installer = State(initialValue: installer)
        var wizard = Wizard(catalog: catalog)
        wizard.go(to: page)
        _wizard = State(initialValue: wizard)
    }

    public var body: some View {
        HStack(spacing: 0) {
            sidebar.disabled(installer != nil)
            VStack(spacing: 0) {
                if let installer {
                    InstallView(installer: installer)
                    Divider()
                    installFooter(installer)
                } else {
                    ScrollView {
                        VStack(alignment: .leading, spacing: Spacing.space4) {
                            if wizard.page == .review { review } else { stepContent }
                        }
                        .padding(Spacing.space8)
                        .frame(maxWidth: .infinity, alignment: .leading)
                    }
                    .id(wizard.page)  // each page starts at the top
                    Divider()
                    footer
                }
            }
            .background(Color.ds.bg)
        }
        .foregroundStyle(Color.ds.ink)
        .font(.ds.body)
        .frame(minWidth: 780, minHeight: 560)
        .confirmationDialog("Install on this Mac?", isPresented: $confirmInstall) {
            Button("Install \(InstallTask.list(for: wizard).count) items") { install() }
            Button("Cancel", role: .cancel) {}
        } message: {
            Text("This installs software and changes settings and files in your home folder. Replaced dotfiles are backed up.")
        }
        // Don't leave scripts running after the app quits.
        .onReceive(NotificationCenter.default.publisher(for: NSApplication.willTerminateNotification)) { _ in
            installer?.stop()
        }
    }

    private var sidebar: some View {
        VStack(alignment: .leading, spacing: Spacing.space1) {
            HStack(spacing: Spacing.space2) {
                Text("$").font(.ds.headline.monospaced()).foregroundStyle(Color.ds.signal)
                    .padding(.horizontal, 6)
                    .background(Color.ds.terminal, in: RoundedRectangle(cornerRadius: Radius.sm))
                Text("Mac Dev Setup").font(.ds.headline)
            }
            .padding(.bottom, Spacing.space4)
            ForEach(Wizard.Page.allCases, id: \.self) { page in
                Button { wizard.go(to: page) } label: { sidebarRow(page) }
                    .buttonStyle(.plain)
                    .accessibilityAddTraits(page == wizard.page ? .isSelected : [])
            }
            Spacer()
        }
        .padding(Spacing.space4)
        .frame(width: 220)
        .background(Color.ds.surface)
    }

    private func sidebarRow(_ page: Wizard.Page) -> some View {
        let current = page == wizard.page
        let done = page.rawValue < wizard.page.rawValue
        let symbols = ["wrench.and.screwdriver", "terminal", "puzzlepiece.extension", "shippingbox",
                       "gearshape.2", "cylinder.split.1x2", "checkmark.seal"]
        return HStack(spacing: Spacing.space2) {
            Image(systemName: symbols[page.rawValue]).frame(width: 18)
            Text(page.title).font(current ? .ds.headline : .ds.body)
            Spacer()
            // Lime nearly vanishes on a light sidebar, so done uses `success` (lime in Dark).
            Circle().fill(current ? Color.ds.accent : done ? Color.ds.success : .clear)
                .frame(width: 8, height: 8)
                .accessibilityLabel(done ? "Done" : "")
        }
        .foregroundStyle(current ? Color.ds.ink : Color.ds.inkMuted)
        .padding(.vertical, Spacing.space1)
        .contentShape(Rectangle())
    }

    @ViewBuilder private var stepContent: some View {
        if let step = wizard.step(for: wizard.page) {
            VStack(alignment: .leading, spacing: Spacing.space1) {
                Text(step.question).font(.ds.display).accessibilityAddTraits(.isHeader)
                Text(step.hint).foregroundStyle(Color.ds.inkMuted)
            }
            ForEach(groups(step.items), id: \.name) { group in
                if let name = group.name { Text(name).font(.ds.title) }
                LazyVGrid(columns: [GridItem(.adaptive(minimum: 220), spacing: Spacing.space4)],
                          spacing: Spacing.space4) {
                    ForEach(group.items) { item in
                        ItemTile(item: item, details: wizard.catalog.details,
                                 isOn: wizard.isOn(item.id, on: wizard.page)) { wizard.toggle(item.id) }
                    }
                }
            }
            // The shell page previews what its choice leads to.
            CommandPreview(commands: wizard.commands(for: wizard.page == .shell ? .features : wizard.page),
                           isExpanded: $showCommands)
        }
    }

    private func groups(_ items: [Catalog.Item]) -> [(name: String?, items: [Catalog.Item])] {
        var result: [(name: String?, items: [Catalog.Item])] = []
        for item in items {
            if result.last?.name == item.group, !result.isEmpty { result[result.count - 1].items.append(item) }
            else { result.append((item.group, [item])) }
        }
        return result
    }

    @ViewBuilder private var review: some View {
        Text("Ready to install?").font(.ds.display).accessibilityAddTraits(.isHeader)
        ForEach(Wizard.Page.allCases.dropLast(), id: \.self) { page in
            HStack(alignment: .firstTextBaseline) {
                Text(page.title).font(.ds.headline).frame(width: 130, alignment: .leading)
                let names = wizard.pickedItems(on: page).map(\.name).joined(separator: ", ")
                Text(names.isEmpty ? "Skipped" : names).foregroundStyle(Color.ds.inkMuted)
            }
            Divider()
        }
        CommandPreview(commands: wizard.allCommands, isExpanded: $showCommands)
        if runner == nil {
            Text("This build has no setup scripts inside. Build the app with scripts/build-app.")
                .font(.ds.caption).foregroundStyle(Color.ds.inkMuted)
        }
    }

    private func install() {
        guard let runner else { return }
        let installer = Installer(tasks: InstallTask.list(for: wizard), runner: runner)
        self.installer = installer
        installer.start()
    }

    private func installFooter(_ installer: Installer) -> some View {
        HStack(spacing: Spacing.space2) {
            Text("\(installer.count(.installed)) installed · \(installer.count(.failed)) failed · \(installer.count(.queued)) queued")
                .font(.ds.caption).foregroundStyle(Color.ds.inkMuted)
            Spacer()
            if installer.isFinished {
                Button("Done") { self.installer = nil }.buttonStyle(PrimaryButtonStyle())
            } else {
                Button("Stop") { installer.stop() }
            }
        }
        .padding(.horizontal, Spacing.space8)
        .padding(.vertical, Spacing.space4)
    }

    private var footer: some View {
        let count = wizard.page == .review
            ? Wizard.Page.allCases.dropLast().reduce(0) { $0 + wizard.pickedItems(on: $1).count }
            : wizard.pickedItems(on: wizard.page).count
        return HStack(spacing: Spacing.space2) {
            Text("Step \(wizard.page.rawValue + 1) of \(Wizard.Page.allCases.count) · \(count) selected")
                .font(.ds.caption).foregroundStyle(Color.ds.inkMuted)
            Spacer()
            Button("Back") { wizard.back() }
                .keyboardShortcut(.cancelAction)
                .disabled(wizard.page == .prepare)
            Button(wizard.page == .review ? "Install" : "Continue") {
                if wizard.page == .review { confirmInstall = true } else { wizard.next() }
            }
                .keyboardShortcut(.defaultAction)
                .buttonStyle(PrimaryButtonStyle())
                .disabled(wizard.page == .review && (runner == nil || InstallTask.list(for: wizard).isEmpty))
        }
        .padding(.horizontal, Spacing.space8)
        .padding(.vertical, Spacing.space4)
    }
}

/// Violet fill even when the window isn't key, which the system's prominent style doesn't keep.
private struct PrimaryButtonStyle: ButtonStyle {
    @Environment(\.isEnabled) private var isEnabled

    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .font(.ds.body.weight(.semibold))
            .foregroundStyle(Color.ds.onAccent)
            .padding(.horizontal, Spacing.space4)
            .padding(.vertical, Spacing.space1)
            .background(Color.ds.accent, in: RoundedRectangle(cornerRadius: Radius.md))
            .opacity(!isEnabled ? 0.4 : configuration.isPressed ? 0.8 : 1)
    }
}

private struct ItemTile: View {
    let item: Catalog.Item
    let details: [String: String]
    let isOn: Bool
    let toggle: () -> Void
    @State private var showDetails = false
    @Environment(\.colorSchemeContrast) private var contrast

    var body: some View {
        Button(action: toggle) {
            HStack(spacing: Spacing.space2) {
                ProductIcon(bundleID: item.bundleID, asset: item.icon, fallback: item.symbol)
                VStack(alignment: .leading, spacing: 2) {
                    Text(item.name).font(.ds.headline)
                    Text(item.summary).foregroundStyle(Color.ds.inkMuted)
                    if let id = item.bundleID, NSWorkspace.shared.urlForApplication(withBundleIdentifier: id) != nil {
                        StatusLabel(.installed)
                    }
                }
                Spacer(minLength: 0)
            }
            .padding(Spacing.space4)
            .padding(.bottom, item.packages.count > 1 ? Spacing.space4 : 0)
            .frame(maxWidth: .infinity, minHeight: 88, maxHeight: .infinity)
            .background(Color.ds.surface, in: RoundedRectangle(cornerRadius: Radius.lg))
            .overlay(RoundedRectangle(cornerRadius: Radius.lg).strokeBorder(
                isOn ? Color.ds.accentInk : contrast == .increased ? Color.ds.inkMuted : Color.ds.border,
                lineWidth: isOn ? 2 : 1))
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .accessibilityAddTraits(isOn ? .isSelected : [])
        .overlay(alignment: .topTrailing) {
            if isOn {
                Image(systemName: "checkmark").font(.system(size: 10, weight: .bold))
                    .foregroundStyle(Color.ds.onAccent)
                    .frame(width: 18, height: 18)
                    .background(Color.ds.accent, in: Circle())
                    .offset(x: 6, y: -6)
                    .accessibilityHidden(true)
            }
        }
        // Outside the tile button, so opening details doesn't tick the tile.
        .overlay(alignment: .bottomTrailing) {
            if item.packages.count > 1 {
                Button("Details") { showDetails = true }
                    .buttonStyle(.plain).underline().foregroundStyle(Color.ds.accentInk).font(.ds.caption)
                    .padding(Spacing.space2)
                    .accessibilityLabel("Details: \(item.name)")
                    .popover(isPresented: $showDetails) { detailList }
            }
        }
    }

    private var detailList: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: Spacing.space2) {
                Text(item.name).font(.ds.title)
                ForEach(item.packages, id: \.self) { package in
                    VStack(alignment: .leading, spacing: 2) {
                        Text(package).font(.ds.code.bold())
                        Text(details[package] ?? "").foregroundStyle(Color.ds.inkMuted)
                    }
                }
            }
            .padding(Spacing.space4)
            .frame(maxWidth: .infinity, alignment: .leading)
        }
        .frame(width: 360, height: min(CGFloat(item.packages.count) * 48 + 64, 420))
    }
}

private struct CommandPreview: View {
    let commands: [String]
    @Binding var isExpanded: Bool
    @Environment(\.colorScheme) private var scheme

    var body: some View {
        VStack(alignment: .leading, spacing: Spacing.space2) {
            Button { isExpanded.toggle() } label: {
                Label("Command preview", systemImage: isExpanded ? "chevron.down" : "chevron.right")
                    .font(.ds.caption)
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .contentShape(Rectangle())
            }
            .buttonStyle(.plain)
            if isExpanded {
                ForEach(commands.isEmpty ? ["# Nothing selected"] : commands, id: \.self) { command in
                    HStack(alignment: .firstTextBaseline, spacing: Spacing.space2) {
                        Text("$").foregroundStyle(Color.ds.signal)
                        Text(command).textSelection(.enabled)
                    }
                    .font(.ds.code)
                }
                HStack(spacing: Spacing.space2) {
                    Text("$").foregroundStyle(Color.ds.signal)
                    Rectangle().fill(Color.ds.signal).frame(width: 7, height: 14)
                }
                .font(.ds.code)
                .accessibilityHidden(true)
            }
        }
        .foregroundStyle(Color.ds.terminalInk)
        .padding(Spacing.space4)
        .background(Color.ds.terminal, in: RoundedRectangle(cornerRadius: Radius.lg))
        .overlay(RoundedRectangle(cornerRadius: Radius.lg)
            .strokeBorder(scheme == .dark ? Color.ds.border : .clear))
    }
}
