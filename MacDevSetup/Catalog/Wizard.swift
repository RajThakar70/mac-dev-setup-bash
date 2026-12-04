/// The wizard's state: which page, what is ticked, and the commands that follow from it.
public struct Wizard: Sendable {
    public enum Page: Int, CaseIterable, Sendable {
        case prepare, shell, features, tools, macos, datastores, review

        public var title: String {
            ["Prepare", "Shell", "Shell features", "Tools", "macOS defaults", "Data stores", "Review and install"][rawValue]
        }
    }

    public let catalog: Catalog
    public private(set) var page = Page.prepare
    public private(set) var shell = "zsh"
    private var picked: [String: Set<String>]  // step id -> item ids
    private var values: [String: String] = [:]  // setting id -> value that differs from its default
    private var skipped: Set<String> = []  // setting ids sent as `skip`

    public init(catalog: Catalog) {
        self.catalog = catalog
        picked = Dictionary(uniqueKeysWithValues: catalog.steps.map { step in
            (step.id, Set(step.items.filter(\.selected).map(\.id)))
        })
    }

    public mutating func go(to page: Page) { self.page = page }
    public mutating func next() { page = Page(rawValue: page.rawValue + 1) ?? page }
    public mutating func back() { page = Page(rawValue: page.rawValue - 1) ?? page }

    /// The catalog step shown on a page; none for review.
    public func step(for page: Page) -> Catalog.Step? {
        let id: String? = switch page {
        case .prepare: "prepare"
        case .shell: "shell"
        case .features: "features-\(shell)"
        case .tools: "tools"
        case .macos: "macos"
        case .datastores: "datastores"
        case .review: nil
        }
        return catalog.steps.first { $0.id == id }
    }

    public func isOn(_ id: String, on page: Page) -> Bool {
        if page == .shell { return id == shell }
        guard let step = step(for: page) else { return false }
        return picked[step.id]?.contains(id) ?? false
    }

    /// Ticks or unticks an item on the current page; the shell page is single choice.
    public mutating func toggle(_ id: String) {
        if page == .shell { shell = id; return }
        guard let step = step(for: page) else { return }
        picked[step.id, default: []].formSymmetricDifference([id])
    }

    public func pickedItems(on page: Page) -> [Catalog.Item] {
        step(for: page)?.items.filter { isOn($0.id, on: page) } ?? []
    }

    /// One `.dots` run: its `--only` items and its step.
    public struct Call: Sendable {
        public let only: [String]
        public let step: String
    }

    /// The `.dots` runs that install these packages from a page; the command preview and the
    /// install tasks both come from here. Nothing picked means no run: a bare step would
    /// install everything.
    public func calls(_ packages: [String], on page: Page) -> [Call] {
        func run(_ only: [String], _ step: String) -> [Call] { only.isEmpty ? [] : [Call(only: only, step: step)] }
        switch page {
        case .prepare:
            return (packages.contains("bootstrap") ? [Call(only: [], step: "bootstrap")] : [])
                + run(packages.filter { $0 != "bootstrap" }, "osxprep")
        case .features: return run(packages, shell)
        case .tools: return run(packages, "brew")
        case .macos: return run(packages, "osx")
        case .datastores: return run(packages, "datastores")
        case .shell, .review: return []  // the shell page only chooses DEFAULT_SHELL
        }
    }

    public func value(_ s: Catalog.Setting) -> String { values[s.id] ?? s.default ?? "" }

    /// Actions have no value; a value for one must never reach the script.
    public mutating func set(_ s: Catalog.Setting, to value: String) {
        guard s.kind != .action else { return }
        var value = value
        if s.kind == .number, s.integer == true, let d = Double(value) { value = String(Int(d.rounded())) }
        if value == s.default { values[s.id] = nil } else { values[s.id] = value }
    }

    public func isIncluded(_ s: Catalog.Setting) -> Bool { !skipped.contains(s.id) }

    public mutating func include(_ s: Catalog.Setting, _ on: Bool) {
        if on { skipped.remove(s.id) } else { skipped.insert(s.id) }
    }

    /// Env vars for a page's run; macOS gets only the changed or skipped settings of ticked sections.
    public func environment(on page: Page) -> [String: String] {
        if page == .features { return ["DEFAULT_SHELL": shell] }
        var env: [String: String] = [:]
        if page == .macos {
            for setting in pickedItems(on: page).flatMap({ $0.settings ?? [] }) {
                if skipped.contains(setting.id) { env[setting.id] = "skip" }
                else if let v = values[setting.id] { env[setting.id] = v }
            }
        }
        return env
    }

    public func commands(for page: Page) -> [String] {
        let env = environment(on: page).sorted { $0.key < $1.key }.map { "\($0.key)=\(Self.quoted($0.value)) " }.joined()
        return calls(pickedItems(on: page).flatMap(\.packages), on: page).map { call in
            env + (["./.dots"] + call.only.map(Self.argument) + [call.step]).joined(separator: " ")
        }
    }

    public var allCommands: [String] { Page.allCases.flatMap { commands(for: $0) } }

    static func argument(_ item: String) -> String { "--only=" + quoted(item) }

    static func quoted(_ text: String) -> String {
        if text.allSatisfy({ $0.isLetter || $0.isNumber || "_@./-".contains($0) }) { return text }
        return "'\(text.replacingOccurrences(of: "'", with: #"'\''"#))'"
    }
}
