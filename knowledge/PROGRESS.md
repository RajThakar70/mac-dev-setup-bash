# Progress

## Goal
Native macOS app (SwiftUI) fronting these setup scripts. Design system: https://claude.ai/artifact/75TVSQG3hyMyQNXw1zLZ6V

## Now
VM test round (2026-12-20, macOS 26.6.2 image) is done for v0.1.1. Scripts: cases 1-10. App: full default install with 34 installed and 0 failed, cases G-J, the password dialog, the low-space skip dialog (macOS 27 not offered), Dracula and Fira Code in Terminal and Ghostty.

Fixed from that round: p7zip clashed with sevenzip and failed the brew step; Terminal never got Dracula from the app (missing `NSAppleEventsUsageDescription`) and the refusal was silent; Terminal asked to terminate processes when the theme window closed too early; the Bash prompt printed a colour code when loaded. mise added as an opt-in tool.

## Next step
Publish v0.1.1, then app case K in the VM (update v0.1.0 to v0.1.1). After that: design the retry mechanism for failed installs.

## Open questions
- `ShowCategory` 101-103 for 6.3 (`OSX_ACTIVITY_PROCESSES`, Activity Monitor) unverified on macOS 27.
- No logo found for Kiro, Antigravity, Antigravity CLI, ChatGPT, Codex CLI, Tart, ImageMagick, Fira Code (SF Symbol used).
- After macOS updates are skipped, the app still shows that row as "Installed".
- Homebrew install on a Mac without it is untested (VM image already has it).
- `tests/smoke.sh` printed "rm: Directory not empty" on cleanup in the VM; harmless, not investigated.
