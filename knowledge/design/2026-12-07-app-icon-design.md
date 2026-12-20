---
type: design
summary: "App icon drawn by a Swift script: a Mac with an Ember check mark"
updated: 2026-12-20
status: built
stage: S6
---
# App icon design (small change)

## Why
The app has no icon, so the Dock, Finder, Launchpad, Sparkle dialogs, Homebrew and the README show the generic placeholder. Fix before the first public release (v0.1.0).

## Goals / non-goals / anti-goals
- Goal: one icon that says "your Mac, set up" and matches the app's Ember look.
- Non-goal: Liquid Glass layered icon (Icon Composer); maybe later.
- Anti-goal: an icon macOS 26+ boxes in a grey square, or one that needs a new tool or a newer Xcode on the release runner.

## Approaches
- A (picked by user): draw the icon in a Swift script, export the sizes, pack with `iconutil` into a committed `AppIcon.icns`. Only stock tools; regenerate in seconds.
- B: Icon Composer `.icon` compiled with `actool`. Glass look, but a GUI design tool, poorly documented CLI compile, reported actool crashes, ties the release to the runner's Xcode.

## Design (user decided: Mac with a check mark, approach A)
```
 ╭──────────────╮   charcoal rounded square (#1a1716 → #0f0d0c), soft Ember glow
 │  ┌────────┐  │   white laptop outline (#f7f2ef)
 │  │   ✓    │  │   check mark stroked with the Ember gradient #f97316 → #ec4899 at 135°
 │  └────────┘  │
 │ ▔▔▔▔▔▔▔▔▔▔▔▔ │   laptop base
 ╰──────────────╯
```
- My call: Apple's macOS grid: 1024 canvas, 824 rounded square inset 100, corner radius ~185, small drop shadow inside the margin, so newer macOS shows it as is.
- My call: `scripts/make-icon` (Swift script) writes `design/icon/AppIcon.icns` and `design/icon/icon-1024.png`; both committed, so builds never draw.
- My call: `scripts/build-app` copies the icns to `Contents/Resources/AppIcon.icns` and sets `CFBundleIconFile` = `AppIcon`.
- My call: README shows the icon above the title text; the cask needs nothing (Homebrew reads the app).
- Check: a test that the icns holds every size (16 to 1024, @1x and @2x) and that a built app carries it.

## Left to the builder
Exact line widths, glow strength, laptop proportions; judge by eye at 16, 32 and 1024 px.
