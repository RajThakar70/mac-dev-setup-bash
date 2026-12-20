import DesignSystem
import Engine
import SwiftUI

/// Progress, one row per task, and the live log.
struct InstallView: View {
    let installer: Installer

    var body: some View {
        let done = installer.count(.installed) + installer.count(.skipped) + installer.count(.failed)
        VStack(alignment: .leading, spacing: Spacing.space4) {
            Text(heading).font(.ds.title).accessibilityAddTraits(.isHeader)
            // Lime only reads on a dark surface, so the bar sits on `terminal`.
            GeometryReader { proxy in
                RoundedRectangle(cornerRadius: Radius.sm).fill(Color.ds.signal)
                    .frame(width: proxy.size.width * CGFloat(done) / CGFloat(max(installer.tasks.count, 1)))
            }
            .frame(height: 8)
            .padding(Spacing.space1)
            .background(Color.ds.terminal, in: RoundedRectangle(cornerRadius: Radius.sm))
            .accessibilityElement()
            .accessibilityLabel("Progress")
            .accessibilityValue("\(done) of \(installer.tasks.count)")

            ScrollView {
                VStack(spacing: Spacing.space1) {
                    ForEach(installer.tasks) { task in
                        HStack(spacing: Spacing.space2) {
                            ProductIcon(bundleID: task.item?.bundleID, asset: task.item?.icon,
                                        fallback: task.item?.symbol ?? "gearshape.2")
                            Text(task.title).font(.ds.headline).lineLimit(1)
                            Spacer()
                            StatusLabel(status(task))
                        }
                    }
                }
            }
            ScrollView {
                Text(installer.log.isEmpty ? "Starting…" : installer.log)
                    .font(.ds.code).textSelection(.enabled)
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .padding(Spacing.space4)
            }
            .defaultScrollAnchor(.bottom)
            .frame(height: 180)
            .foregroundStyle(Color.ds.terminalInk)
            .background(Color.ds.terminal, in: RoundedRectangle(cornerRadius: Radius.lg))
            .overlay(RoundedRectangle(cornerRadius: Radius.lg).strokeBorder(Color.ds.border))
        }
        .padding(Spacing.space8)
    }

    private var heading: String {
        guard installer.isFinished else { return "Installing your tools" }
        let failed = installer.count(.failed), notRun = installer.count(.queued), skipped = installer.count(.skipped)
        if notRun > 0 { return "Stopped. \(notRun) not run" }
        if failed > 0 { return "\(failed) failed. The log says why" }
        return skipped == 0 ? "Everything is installed" : "Done. \(skipped) skipped"
    }

    private func status(_ task: InstallTask) -> DSStatus {
        switch installer.states[task.id] ?? .queued {
        case .queued: .queued
        case .running: .downloading
        case .installed: .installed
        case .skipped: .skipped
        case .failed: .failed
        }
    }
}
