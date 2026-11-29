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
        var tasks: [InstallTask] = []
        var brewUpdated = false
        for page in Wizard.Page.allCases {
            let items = wizard.pickedItems(on: page)
            func add(_ id: String, _ title: String, _ packages: [String], item: Catalog.Item? = nil) {
                for call in wizard.calls(packages, on: page) {
                    var environment = wizard.environment(on: page)
                    if call.step == "brew" || call.step == "datastores" {
                        if brewUpdated { environment["SKIP_BREW_UPDATE"] = "1" }
                        brewUpdated = true
                    }
                    tasks.append(InstallTask(id: id, title: title,
                                             arguments: ["--yes"] + call.only.map { "--only=\($0)" } + [call.step],
                                             environment: environment, item: item))
                }
            }
            if page == .macos {
                add("macos", "macOS defaults: " + items.map(\.name).joined(separator: ", "), items.flatMap(\.packages))
            } else if page != .shell {
                for item in items { add("\(page)-\(item.id)", item.name, item.packages, item: item) }
            }
        }
        return tasks
    }
}
