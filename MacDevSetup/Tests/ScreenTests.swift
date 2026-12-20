import SwiftUI
import XCTest
import Catalog
import Engine
import WizardUI

/// Writes each wizard page to $SCREENS_DIR for a visual check.
final class ScreenTests: XCTestCase {
    @MainActor
    func testWriteScreens() throws {
        guard let dir = ProcessInfo.processInfo.environment["SCREENS_DIR"] else {
            throw XCTSkip("set SCREENS_DIR to write the screens")
        }
        let catalog = try Catalog.load()
        // A finished run with one failure and one skip, from a fake runner: nothing is installed.
        var wizard = Wizard(catalog: catalog)
        wizard.go(to: .review)
        let installer = Installer(tasks: Array(InstallTask.list(for: wizard).prefix(6))) { task, output in
            output("brew install \(task.title)\n")
            return ["Oh My Zsh": .skipped, "Command Line Tools": .failed][task.title, default: .installed]
        }
        installer.start()
        RunLoop.current.run(until: Date().addingTimeInterval(0.5))
        for page in Wizard.Page.allCases.map(Optional.some) + [nil] {
            for (name, appearance) in [("light", NSAppearance.Name.aqua), ("dark", .darkAqua)] {
                let view = NSHostingView(rootView: WizardView(catalog: catalog, page: page ?? .review,
                                                              installer: page == nil ? installer : nil))
                let window = NSWindow(contentRect: NSRect(x: 0, y: 0, width: 980, height: 680),
                                      styleMask: [.titled], backing: .buffered, defer: false)
                window.appearance = NSAppearance(named: appearance)
                window.contentView = view
                view.layoutSubtreeIfNeeded()
                RunLoop.current.run(until: Date().addingTimeInterval(0.3))
                let rep = try XCTUnwrap(view.bitmapImageRepForCachingDisplay(in: view.bounds))
                view.cacheDisplay(in: view.bounds, to: rep)
                try XCTUnwrap(rep.representation(using: .png, properties: [:]))
                    .write(to: URL(fileURLWithPath: "\(dir)/\(page.map { "\($0)" } ?? "install")-\(name).png"))
            }
        }
    }
}
