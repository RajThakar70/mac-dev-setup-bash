import Catalog
import Engine
import SwiftUI
import WizardUI

@main
struct MacDevSetupApp: App {
    private let catalog = Result { try Catalog.load() }
    @State private var updater = Updater()

    /// The scripts that scripts/build-app copies into the app.
    private static var runner: Installer.Runner? {
        guard let resources = Bundle.main.resourceURL else { return nil }
        let setup = resources.appendingPathComponent("setup")
        let askpass = resources.appendingPathComponent("askpass.sh")
        guard FileManager.default.fileExists(atPath: setup.appendingPathComponent(".dots").path),
              FileManager.default.isExecutableFile(atPath: askpass.path) else { return nil }
        let scripts = ScriptRunner(setup: setup, askpass: askpass)
        return { await scripts.run($0, output: $1) }
    }

    var body: some Scene {
        Window("Mac Dev Setup", id: "main") {
            Group {
                switch catalog {
                case .success(let catalog): WizardView(catalog: catalog, runner: Self.runner)
                case .failure(let error): Text("Couldn't load the catalog: \(error.localizedDescription)").padding()
                }
            }
            .preferredColorScheme(.dark)
        }
        .defaultSize(width: 980, height: 680)
        .commands {
            if updater.isAvailable {
                CommandGroup(after: .appInfo) {
                    Button("Check for Updates…") { updater.checkForUpdates() }
                        .disabled(!updater.canCheck || Installer.isRunning)
                }
            }
        }
    }
}
