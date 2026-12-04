import AppKit
import Catalog
import DesignSystem
import Engine
import SwiftUI

public struct WizardView: View {
    @State private var wizard: Wizard
    @State private var showCommands = true
    @State private var tab: String?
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
        NavigationSplitView {
            sidebar
        } detail: {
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
                    .onChange(of: wizard.page) { tab = nil }
                    Divider()
                    footer
                }
            }
            .background(GlowBackground())
            .foregroundStyle(Color.ds.ink)
            .font(.ds.body)
            .navigationTitle("Mac Dev Setup")
            .navigationSubtitle(installer == nil
                ? "Step \(wizard.page.rawValue + 1) of \(Wizard.Page.allCases.count)" : "Installing")
        }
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

    /// The system sidebar: selection, arrow keys and vibrancy come from List.
    private var sidebar: some View {
        List(selection: Binding(get: { wizard.page }, set: { if let page = $0 { wizard.go(to: page) } })) {
            Section("Steps") {
                ForEach(Wizard.Page.allCases, id: \.self) { page in sidebarRow(page).tag(page) }
            }
        }
        .listStyle(.sidebar)
        .disabled(installer != nil)
        .toolbar(removing: .sidebarToggle)
        .navigationSplitViewColumnWidth(min: 200, ideal: 220, max: 280)
    }

    private func sidebarRow(_ page: Wizard.Page) -> some View {
        let symbols = ["wrench.and.screwdriver", "terminal", "puzzlepiece.extension", "shippingbox",
                       "gearshape.2", "cylinder.split.1x2", "checkmark.seal"]
        return HStack {
            Label(page.title, systemImage: symbols[page.rawValue])
            Spacer()
            if page.rawValue < wizard.page.rawValue {
                Image(systemName: "checkmark.circle.fill").foregroundStyle(Color.ds.success)
                    .accessibilityLabel("Done")
            }
        }
    }

    @ViewBuilder private var stepContent: some View {
        if let step = wizard.step(for: wizard.page) {
            VStack(alignment: .leading, spacing: Spacing.space1) {
                Text(step.question).font(.ds.display).accessibilityAddTraits(.isHeader)
                Text(step.hint).foregroundStyle(Color.ds.inkMuted)
            }
            if wizard.page == .macos {
                SettingsPage(wizard: $wizard)
            } else {
                let groups = step.groups
                let tabbed = groups.filter { $0.name != nil }.count > 1
                let shown = tabbed ? [groups.first { $0.name == tab } ?? groups[0]] : groups
                if tabbed {
                    ScrollView(.horizontal, showsIndicators: false) {
                        DSSegmentedPicker(selection: Binding(get: { shown[0].name ?? "" }, set: { tab = $0 }),
                                          options: groups.map { g in
                            let name = g.name ?? ""
                            let ticked = g.items.filter { wizard.isOn($0.id, on: wizard.page) }.count
                            return (name, ticked > 0 ? "\(name) · \(ticked)" : name)
                        })
                    }
                }
                ForEach(shown, id: \.name) { group in
                    if !tabbed, let name = group.name { Text(name).font(.ds.title) }
                    LazyVGrid(columns: [GridItem(.adaptive(minimum: 220), spacing: Spacing.space4)],
                              spacing: Spacing.space4) {
                        ForEach(group.items) { item in
                            ItemTile(item: item, details: wizard.catalog.details,
                                     isOn: wizard.isOn(item.id, on: wizard.page)) { wizard.toggle(item.id) }
                        }
                    }
                }
            }
            // The shell page previews what its choice leads to.
            CommandPreview(commands: wizard.commands(for: wizard.page == .shell ? .features : wizard.page),
                           isExpanded: $showCommands)
        }
    }

    @ViewBuilder private var review: some View {
        Text("Ready to install?").font(.ds.display).accessibilityAddTraits(.isHeader)
        ForEach(Wizard.Page.allCases.dropLast(), id: \.self) { page in
            HStack(alignment: .firstTextBaseline) {
                Text(page.title).font(.ds.headline).frame(width: 130, alignment: .leading)
                let names = wizard.pickedItems(on: page).map(\.name).joined(separator: ", ")
                Text(names.isEmpty ? "Skipped" : names).foregroundStyle(Color.ds.inkMuted)
                Spacer()
                Button("Edit") { wizard.go(to: page) }
                    .buttonStyle(.link)
                    .accessibilityLabel("Edit \(page.title)")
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
        .background(.bar)
    }

    private var footer: some View {
        let count = wizard.page == .review
            ? Wizard.Page.allCases.dropLast().reduce(0) { $0 + wizard.pickedItems(on: $1).count }
            : wizard.pickedItems(on: wizard.page).count
        return HStack(spacing: Spacing.space2) {
            Text("\(count) selected")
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
        .background(.bar)
    }
}

private struct ItemTile: View {
    let item: Catalog.Item
    let details: [String: String]
    let isOn: Bool
    let toggle: () -> Void
    @State private var showDetails = false
    @FocusState private var focused: Bool
    @Environment(\.colorSchemeContrast) private var contrast

    /// Click anywhere on the tile, or tab to it and press Space. An invisible checkbox is the
    /// focusable, accessible toggle (VoiceOver reads "checkbox, checked") and the tile draws
    /// the focus ring; the ⓘ button is a separate accessible element.
    var body: some View {
        let installed = item.bundleID.map { NSWorkspace.shared.urlForApplication(withBundleIdentifier: $0) != nil } ?? false
        HStack(alignment: .top, spacing: Spacing.space2) {
            ProductIcon(bundleID: item.bundleID, asset: item.icon, fallback: item.symbol)
            VStack(alignment: .leading, spacing: 2) {
                HStack(spacing: Spacing.space1) {
                    Text(item.name).font(.ds.headline).accessibilityHidden(true)
                    // A Button, so clicking it doesn't reach the tile's tap gesture.
                    InfoButton(title: item.name, text: item.info)
                }
                Text(item.summary).foregroundStyle(Color.ds.inkMuted).accessibilityHidden(true)
                if installed { StatusLabel(.installed).accessibilityHidden(true) }
            }
            Spacer(minLength: 0)
            // RoundTick is the visible mark; the invisible checkbox stays the one accessible toggle.
            ZStack {
                RoundTick(isOn: isOn).accessibilityHidden(true)
                Toggle(item.name, isOn: Binding(get: { isOn }, set: { _ in toggle() }))
                    .toggleStyle(.checkbox).labelsHidden().opacity(0).allowsHitTesting(false)
                    .focused($focused)
                    .accessibilityHint(installed ? "\(item.summary). Installed" : item.summary)
            }
        }
        .padding(Spacing.space2 + Spacing.space1)
        .padding(.bottom, item.packages.count > 1 ? Spacing.space4 : 0)
        .frame(maxWidth: .infinity, minHeight: 64, maxHeight: .infinity, alignment: .topLeading)
        .background(Color.ds.surface, in: RoundedRectangle(cornerRadius: Radius.lg))
        .overlay {
            let shape = RoundedRectangle(cornerRadius: Radius.lg)
            if isOn { shape.strokeBorder(LinearGradient.dsAccent, lineWidth: 2) }
            else { shape.strokeBorder(contrast == .increased ? Color.ds.inkMuted : Color.ds.border) }
            if focused { shape.inset(by: -3).stroke(Color.accentColor, lineWidth: 2) }
        }
        .contentShape(Rectangle())
        .onTapGesture(perform: toggle)
        // Outside the tap area's action, so opening details doesn't tick the tile.
        .overlay(alignment: .bottomTrailing) {
            if item.packages.count > 1 {
                Button("Details…") { showDetails = true }
                    .buttonStyle(.link).font(.ds.caption)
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
