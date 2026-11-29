import Catalog

/// One `.dots` run, shown as one row on the install screen.
public struct InstallTask: Identifiable, Sendable {
    public let id: String
    public let title: String
    public var arguments: [String]
    public var environment: [String: String]
    public let item: Catalog.Item?

    public init(id: String, title: String, arguments: [String], environment: [String: String] = [:],
                item: Catalog.Item? = nil) {
        self.id = id
        self.title = title
        self.arguments = arguments
        self.environment = environment
        self.item = item
    }

    /// One task per ticked item, in page order. macOS sections share one task because each run
    /// restarts Finder, the Dock and others.
    public static func list(for wizard: Wizard) -> [InstallTask] {
        func only(_ packages: [String]) -> [String] { packages.map { "--only=\($0)" } }
        var tasks: [InstallTask] = []
        var brewUpdated = false
        for page in Wizard.Page.allCases {
            let items = wizard.pickedItems(on: page)
            func add(_ item: Catalog.Item, _ arguments: [String], _ environment: [String: String] = [:]) {
                tasks.append(InstallTask(id: "\(page)-\(item.id)", title: item.name,
                                         arguments: ["--yes"] + arguments, environment: environment, item: item))
            }
            switch page {
            case .shell, .review: break
            case .prepare:
                for item in items {
                    add(item, item.id == "bootstrap" ? ["bootstrap"] : only(item.packages) + ["osxprep"])
                }
            case .features:
                for item in items {
                    add(item, only(item.packages) + [wizard.shell], ["DEFAULT_SHELL": wizard.shell])
                }
            case .tools:
                for item in items {
                    add(item, only(item.packages) + ["brew"], brewUpdated ? ["SKIP_BREW_UPDATE": "1"] : [:])
                    brewUpdated = true
                }
            case .macos where !items.isEmpty:
                tasks.append(InstallTask(id: "macos", title: "macOS defaults: " + items.map(\.name).joined(separator: ", "),
                                         arguments: ["--yes"] + only(items.flatMap(\.packages)) + ["osx"]))
            case .macos: break
            case .datastores:
                for item in items {
                    add(item, only(item.packages) + ["datastores"], brewUpdated ? ["SKIP_BREW_UPDATE": "1"] : [:])
                    brewUpdated = true
                }
            }
        }
        return tasks
    }
}
