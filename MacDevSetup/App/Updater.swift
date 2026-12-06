import Combine
import Engine
import Foundation
import Observation
import Sparkle

/// Sparkle's standard updater. Nil-safe: builds without a public key (tests, swift run) get no updater.
@MainActor @Observable final class Updater: NSObject, SPUUpdaterDelegate {
    private(set) var canCheck = false
    @ObservationIgnored private var controller: SPUStandardUpdaterController?
    @ObservationIgnored private var watch: AnyCancellable?

    override init() {
        super.init()
        guard Bundle.main.object(forInfoDictionaryKey: "SUPublicEDKey") != nil else { return }
        let controller = SPUStandardUpdaterController(startingUpdater: true, updaterDelegate: self, userDriverDelegate: nil)
        self.controller = controller
        watch = controller.updater.publisher(for: \.canCheckForUpdates).sink { [weak self] value in
            MainActor.assumeIsolated { self?.canCheck = value }
        }
    }

    var isAvailable: Bool { controller != nil }

    func checkForUpdates() { controller?.checkForUpdates(nil) }

    /// Never relaunch in the middle of an install: hold the relaunch until it ends.
    nonisolated func updater(_ updater: SPUUpdater, shouldPostponeRelaunchForUpdate item: SUAppcastItem,
                             untilInvokingBlock installHandler: @escaping () -> Void) -> Bool {
        nonisolated(unsafe) let resume = installHandler  // Sparkle calls this on the main thread
        return MainActor.assumeIsolated {
            guard Installer.isRunning else { return false }
            Task { @MainActor in
                // ponytail: polls every 2 s; observe Installer.isRunning if this ever matters.
                while Installer.isRunning { try? await Task.sleep(for: .seconds(2)) }
                resume()
            }
            return true
        }
    }
}
