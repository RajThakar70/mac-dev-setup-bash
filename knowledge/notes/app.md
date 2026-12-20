---
type: note
summary: "SwiftUI app: package layout, theme, catalog, settings page, updates, tests"
updated: 2026-12-20
module: app
---
# macOS app (`MacDevSetup/`)

## Package and install

- Swift package; `DesignSystem`, `Catalog` (data and `Wizard` state), `WizardUI` (screens), `Engine` (tasks, runner), `App` (entry point).
- Install runs `.dots` from `Contents/Resources/setup` (tracked files copied by `scripts/build-app`), one item per run; `askpass.sh` is the password dialog. Without the bundled scripts (run from Xcode) Install is disabled.
- Only test installs in the VM: `tests/vm.sh --app`.
- Limits: Stop can't end processes already running as root; the real dialog is untested by automation.
- When there is not enough space for Apple updates, the script shows its own osascript dialog (Skip and Continue / Don't Skip). A skip comes back as exit status 3, which `ScriptRunner` turns into the "Skipped" state (Command Line Tools updates included).
- Try Again (`Installer.retry()`) puts failed tasks back to queued and runs every queued one in the original order; the log continues (it keeps roughly the last 100,000 characters). `Installer.isRunning` counts the retry too, so an update relaunch waits for it. If an update was already waiting, the app restarts when the install ends and the retry is lost (accepted).
- Prepare page order: Copy dotfiles, Command Line Tools, macOS updates (unticked by default).

## Build and catalog

- Build and run: `scripts/build-app --open` → `MacDevSetup/.build/Mac Dev Setup.app` (bundle id `io.github.rajthakar70.macdevsetup`). `--release` builds the Release configuration; `VERSION=X.Y.Z` sets the shown version (default 0.0.0), the build number is `git rev-list --count HEAD`. Screen images: prefix the test command with `TEST_RUNNER_SCREENS_DIR=<folder>` (offscreen renders; check window behaviour in the real app).
- `Catalog/catalog.json` is the list of everything the app offers; tests check it against the scripts. The mockup has its own copy of the data.
- Each macOS item in `catalog.json` has a `family` (System, Input, Desktop, Apps) and its `settings`: one per `OSX_*` var in `scripts/macos.sh` (toggle, choice, number, text or action). A setting `default` is the script's own fallback literal; tests check ids and defaults against the script.
- All macOS sections are selected by default except Chrome. See [the numbered settings](macos-settings.md) for the full selection.
- Icons: installed app, else `ProductIcons.xcassets` (real logos, see CREDITS.md), else SF Symbol. Items without a licence-safe logo use an SF Symbol. Logos looked for and not found: Kiro, Antigravity (and CLI), ChatGPT, Codex CLI, Tart, ImageMagick, Fira Code. Oh My Zsh's mark renders as a block, so it uses a symbol.
- App icon: `scripts/make-icon` (Swift, CoreGraphics) draws a laptop with an Ember check on Apple's 1024 grid (824 tile, radius 185) and writes `design/icon/AppIcon.icns` + `icon-1024.png` (committed; rerun after changing the drawing). Lines get thicker at 16/32/64 px. `build-app` copies the icns to Resources with `CFBundleIconFile` = `AppIcon`. Finder may cache the old icon: `touch` the app or `lsregister -f` it.

## Theme, tests and previews

- Theme: Ember, dark only (`design/tokens.json`; app forced dark, light values equal dark). Components in `DesignSystem/Components.swift`: `dsAccent` gradient, `GlowBackground`, `DSSegmentedPicker`, `RoundTick`, `GradientSwitchStyle`, `InfoButton`, `PrimaryButtonStyle`.
- `design/tokens.json` is the local copy of the design system. After changing it run `scripts/sync-design-tokens`; `Theme.swift` and `Colors.xcassets` are generated, don't edit them.
- Test (from `MacDevSetup/`): `xcodebuild test -scheme MacDevSetup-Package -destination 'platform=macOS'`. Use xcodebuild, since the asset catalog needs it.
- Preview: open `Package.swift` in Xcode, then `ThemePreview.swift`. Or prefix the test command with `TEST_RUNNER_PREVIEW_PNG=<absolute path>`.
- Font tokens carry size and weight only; apply line height in views if needed.
- The page to `.dots` mapping lives in `Wizard.calls` and `Wizard.environment`; the command preview and `InstallTask.list` both use it.

## Screens

- Layout (2026-12-04 design pass): `NavigationSplitView` with a `List(.sidebar)` of steps; the window title shows "Step n of 7". Keep `.navigationSplitViewColumnWidth` as the sidebar's last modifier, or macOS ignores it. A saved narrow width lives in `defaults read io.github.rajthakar70.macdevsetup` ("NSSplitView Subview Frames").
- Option tiles: the checkbox is the accessible element (VoiceOver reads one checkbox per tile); clicking the tile body also toggles. Selected tiles get a 2pt `accent-ink` border and a gradient tick.
- Offscreen screen renders (`TEST_RUNNER_SCREENS_DIR`) draw the sidebar selection black and controls inactive; check the sidebar in the real app.
- `ui-ux-pro-max` skill is installed for this project in `.claude/skills/` (untracked). Its `--design-system` output is web-oriented; use `--stack swiftui` and `--domain ux` searches.
- Tools page: one tab per `Catalog.Step.groups` entry (Apps, AI tools, Fonts, Languages, Command line, Security and CTF), drawn from consecutive items, so keep each group together in `catalog.json`. Every item and setting has an ⓘ (`InfoButton`) with its description. Bundle IDs come from the cask's zap/quit data (ChatGPT is `com.openai.codex`).
- macOS page (`WizardUI/SettingsPage.swift`): family tabs, one card per section (header switch = section ticked; off dims its rows). Each row: include switch (off sends `skip`), name, ⓘ, control by kind (toggle switch with option label, menu, slider with nearest stop label or number, text field where empty, `skip` or a non-path screenshot folder means default), and Reset when changed. `Wizard` exposes value/set/include for it, and `Wizard.environment` turns them into `OSX_*` vars. `CatalogTests` has a parity test (catalog ids and defaults against `scripts/macos.sh`). All pages sit on `GlowBackground`.

## Updates and bundling

- Updates (2026-12-06): Sparkle 2.10.1 (SPM, app target only). `App/Updater.swift` wraps `SPUStandardUpdaterController`; "Check for Updates…" sits after About and is disabled while `Installer.isRunning` (static, observable counter across installers). A relaunch for an update waits until no install runs. No `SUPublicEDKey` in Info.plist → no updater (tests, `SPARKLE_PUBLIC_KEY= scripts/build-app`).
- `scripts/build-app` embeds `Sparkle.framework` in `Contents/Frameworks`, adds the `@executable_path/../Frameworks` rpath, writes `SUFeedURL` (override with `FEED_URL`), `SUPublicEDKey`, `SUEnableAutomaticChecks`, and ad-hoc signs inside out without Hardened Runtime. The Sparkle private key is in the maintainer's login keychain. `bin/bash` (dead legacy link) is left out of the bundled setup: it broke `codesign --verify --strict`.
