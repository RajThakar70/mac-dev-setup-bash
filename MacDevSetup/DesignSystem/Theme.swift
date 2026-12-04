// Generated from design/tokens.json by scripts/sync-design-tokens. Do not edit.
import SwiftUI

public struct DSColors: Sendable {
    /// Window background and the content area of every wizard step. Near-black and near-white, both tinted toward the violet.
    public let bg = Color("bg", bundle: .module)
    /// Sidebar step list and option tiles. One level above bg; never nest surface on surface.
    public let surface = Color("surface", bundle: .module)
    /// The command-preview panel and install log. Dark in BOTH themes so it reads as a real terminal; give it a 1px border in dark, where it sits close to bg.
    public let terminal = Color("terminal", bundle: .module)
    /// Command text on terminal (14:1+).
    public let terminalInk = Color("terminal-ink", bundle: .module)
    /// Control borders: unselected option tiles, checkboxes, text fields, the terminal panel in dark. 3:1+ on bg and surface; 1px.
    public let border = Color("border", bundle: .module)
    /// Primary text and icons on bg and surface (15:1+).
    public let ink = Color("ink", bundle: .module)
    /// Secondary text: option descriptions, step counters, captions (6:1+).
    public let inkMuted = Color("ink-muted", bundle: .module)
    /// Brand violet, exact. Fills only: the primary button (Continue / Install), the selected-tile check badge, the current step marker. Text on it uses on-accent.
    public let accent = Color("accent", bundle: .module)
    /// Text and icons on accent (5.9:1).
    public let onAccent = Color("on-accent", bundle: .module)
    /// Violet as text or line on bg and surface: links, the selected tile border (2px), focus rings. Lightened in dark, where pure #8614ff is only 3.3:1.
    public let accentInk = Color("accent-ink", bundle: .module)
    /// Brand lime, exact. The prompt $ and cursor in the terminal panel, the progress bar, completed-step dots. On a light background it nearly disappears (1.2:1), so in Light use it only on terminal, accent or behind on-signal text.
    public let signal = Color("signal", bundle: .module)
    /// Text on signal (15:1).
    public let onSignal = Color("on-signal", bundle: .module)
    /// Installed / step complete, as text or icon on bg and surface. Lime in Dark; deep green in Light for contrast. Always with a checkmark symbol and a label.
    public let success = Color("success", bundle: .module)
    /// Needs attention but can continue: already installed, restart needed, large download. Always with an exclamation-triangle symbol and a label.
    public let warning = Color("warning", bundle: .module)
    /// Install failed or a step cannot continue. Always with an x-circle symbol and a label; never colour alone.
    public let error = Color("error", bundle: .module)

    public var all: [(name: String, color: Color)] {
        [
            ("bg", bg),
            ("surface", surface),
            ("terminal", terminal),
            ("terminal-ink", terminalInk),
            ("border", border),
            ("ink", ink),
            ("ink-muted", inkMuted),
            ("accent", accent),
            ("on-accent", onAccent),
            ("accent-ink", accentInk),
            ("signal", signal),
            ("on-signal", onSignal),
            ("success", success),
            ("warning", warning),
            ("error", error),
        ]
    }
}

public struct DSFonts: Sendable {
    /// 26/32. The question at the top of each wizard step. One per screen.
    public let display = Font.system(size: 26, weight: .bold)
    /// 17/22. Section headings inside a step, and the summary screen.
    public let title = Font.system(size: 17, weight: .semibold)
    /// 13/16. Option tile titles and row labels. The macOS 13pt headline.
    public let headline = Font.system(size: 13, weight: .semibold)
    /// 13/18. Default text, matching the macOS 13pt body size.
    public let body = Font.system(size: 13, weight: .regular)
    /// 11/14. Step counters, sizes, durations, in ink-muted.
    public let caption = Font.system(size: 11, weight: .medium)
    /// 12/18. Command preview panel and the install log. Show the real command for every choice.
    public let code = Font.system(size: 12, weight: .regular, design: .monospaced)
}

public extension Color { static let ds = DSColors() }
public extension Font { static let ds = DSFonts() }

public enum Spacing {
    public static let space1: CGFloat = 4
    public static let space2: CGFloat = 8
    public static let space4: CGFloat = 16
    public static let space8: CGFloat = 32
}

public enum Radius {
    public static let sm: CGFloat = 4
    public static let md: CGFloat = 6
    public static let lg: CGFloat = 10
}
