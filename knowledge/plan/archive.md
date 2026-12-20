---
type: plan-archive
summary: Finished stages S1-S7, changed decisions and insights
updated: 2026-12-20
---
# Plan archive

## Stages

### S1 · Scripts: dry run, item selection, VM tests
Goal: G1
Tasks: 5 of 5
Plan: [scripts](../archive/2026-11-28-scripts.md)

### S2 · App: package, theme, catalog, wizard, install engine
Goal: G2
Tasks: 5 of 5
Plan: [macOS app](../archive/macos-app.md), design: [install engine](../design/2026-11-28-install-engine-design.md)

### S3 · Fonts and Dracula
Goal: G1
Tasks: 7 of 7
Design: [fonts and Dracula](../design/2026-12-04-dracula-design.md)

### S4 · Ember redesign and editable macOS settings
Goal: G2
Tasks: 9 of 9
Plan: [redesign](../archive/2026-12-05-ui-redesign.md), design: [redesign](../design/2026-12-04-ui-redesign-design.md)

### S5 · Releases, updates and open-source files
Goal: G3
Tasks: 8 of 8
Plan: [release](../archive/2026-12-06-release.md), design: [release](../design/2026-12-06-release-design.md)

### S6 · App icon
Goal: G2
Tasks: 1 of 1
Plan: [icon](../archive/2026-12-07-app-icon.md), design: [icon](../design/2026-12-07-app-icon-design.md)

### S7 · Try Again and the Skipped label
Goal: G2
Tasks: 1 of 1
Design: [Try Again](../design/2026-12-20-try-again-design.md)

## Changed decisions
- 2026-12-11 · port the scripts to Swift, then delete the bash -> keep the bash scripts · [feasibility report](../reports/2026-12-11-swift-migration-feasibility.md)
- 2026-12-06 · package as a signed DMG -> ad-hoc signed zip, Sparkle and a Homebrew tap · no paid Apple Developer ID
- 2026-12-04 · iTerm2 gets the Dracula profile -> Ghostty replaces iTerm2 · [apps review](../reports/2026-12-04-apps-review.md)

## Insights
- 2026-12-20 · `p7zip` clashes with `sevenzip` and fails the whole brew step · VM test round
- 2026-12-20 · the app needs `NSAppleEventsUsageDescription` to theme Terminal, and the refusal is silent without it · VM test round
