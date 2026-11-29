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

    public func environment(on page: Page) -> [String: String] {
        page == .features ? ["DEFAULT_SHELL": shell] : [:]
    }

    public func commands(for page: Page) -> [String] {
        let env = environment(on: page).map { "\($0.key)=\($0.value) " }.joined()
        return calls(pickedItems(on: page).flatMap(\.packages), on: page).map { call in
            env + (["./.dots"] + call.only.map(Self.argument) + [call.step]).joined(separator: " ")
        }
    }

    public var allCommands: [String] { Page.allCases.flatMap { commands(for: $0) } }

    static func argument(_ item: String) -> String {
        if item.allSatisfy({ $0.isLetter || $0.isNumber || "_@./-".contains($0) }) { return "--only=\(item)" }
        return "--only='\(item.replacingOccurrences(of: "'", with: #"'\''"#))'"
    }
}
