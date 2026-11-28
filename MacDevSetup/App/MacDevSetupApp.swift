import Catalog
import SwiftUI
import WizardUI

@main
struct MacDevSetupApp: App {
    private let catalog = Result { try Catalog.load() }

    var body: some Scene {
        Window("Mac Dev Setup", id: "main") {
            switch catalog {
            case .success(let catalog): WizardView(catalog: catalog)
            case .failure(let error): Text("Couldn't load the catalog: \(error.localizedDescription)").padding()
            }
        }
        .defaultSize(width: 980, height: 680)
    }
}
