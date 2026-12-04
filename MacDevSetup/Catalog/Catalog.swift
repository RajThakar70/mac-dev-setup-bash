import Foundation

/// Everything the app can set up, loaded from catalog.json.
public struct Catalog: Decodable, Sendable {
    public struct Step: Decodable, Identifiable, Sendable {
        public let id: String
        public let title: String
        public let question: String
        public let hint: String
        public let items: [Item]

        /// Consecutive items sharing a group, in catalog order.
        public var groups: [(name: String?, items: [Item])] {
            var result: [(name: String?, items: [Item])] = []
            for item in items {
                if result.last?.name == item.group, !result.isEmpty { result[result.count - 1].items.append(item) }
                else { result.append((item.group, [item])) }
            }
            return result
        }
    }

    public struct Item: Decodable, Identifiable, Sendable {
        public let id: String
        public let name: String
        public let summary: String
        /// Two or three plain sentences shown in the info popover.
        public let info: String
        public let group: String?
        /// Brewfile names, script item names or macos.sh section names.
        public let packages: [String]
        /// Ticked by default.
        public let selected: Bool
        /// Asset name in DesignSystem's ProductIcons, if the tool has a mark.
        public let icon: String?
        /// SF Symbol shown when there is no mark.
        public let symbol: String
        /// Set for apps, so the installed app's own icon can be used.
        public let bundleID: String?
        /// macOS only: "System", "Input", "Desktop" or "Apps".
        public let family: String?
        /// macOS only: the OSX_* settings the section offers.
        public let settings: [Setting]?
    }

    /// One macOS.sh setting, sent to the script as the env var named by `id`.
    public struct Setting: Decodable, Identifiable, Sendable {
        public enum Kind: String, Decodable, Sendable { case toggle, choice, number, text, action }
        public struct Option: Decodable, Sendable { public let value: String; public let label: String }
        public let id: String
        public let name: String
        public let info: String
        public let kind: Kind
        /// The literal the script falls back to; nil only for an action.
        public let `default`: String?
        /// Toggle: exactly 2; choice: 2 or more; number: optional named stops.
        public let options: [Option]?
        /// Number only.
        public let min: Double?, max: Double?, step: Double?
        /// Number: true when the script writes an integer.
        public let integer: Bool?
    }

    public let steps: [Step]
    /// What each package in a multi-package item does.
    public let details: [String: String]

    public static func load() throws -> Catalog {
        guard let url = Bundle.module.url(forResource: "catalog", withExtension: "json") else {
            throw CocoaError(.fileNoSuchFile)
        }
        return try JSONDecoder().decode(Catalog.self, from: Data(contentsOf: url))
    }
}
