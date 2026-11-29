# macOS app (`MacDevSetup/`)

- Swift package; `DesignSystem`, `Catalog` (data and `Wizard` state), `WizardUI` (screens), `Engine` (tasks, runner), `App` (entry point).
- Install runs `.dots` from `Contents/Resources/setup` (tracked files copied by `scripts/build-app`), one item per run; `askpass.sh` is the password dialog. Without the bundled scripts (run from Xcode) Install is disabled.
- Only test installs in the VM: `tests/vm.sh --app`.
- Limits: Stop can't end processes already running as root; the real dialog is untested by automation.
- Build and run: `scripts/build-app --open`. Screen images: prefix the test command with `TEST_RUNNER_SCREENS_DIR=<folder>` (offscreen renders; check window behaviour in the real app).
- `Catalog/catalog.json` is the list of everything the app offers; tests check it against the scripts. The mockup has its own copy of the data.
- Screen, Spotlight, Time Machine and Activity Monitor are selected by default on the macOS page. See [the numbered settings](macos-settings.md) for the full selection.
- Icons: installed app, else `ProductIcons.xcassets` (see CREDITS.md), else SF Symbol. Oh My Zsh's mark renders as a block, so it uses a symbol.
- `design/tokens.json` is the local copy of the design system. After changing it run `scripts/sync-design-tokens`; `Theme.swift` and `Colors.xcassets` are generated, don't edit them.
- Test (from `MacDevSetup/`): `xcodebuild test -scheme MacDevSetup-Package -destination 'platform=macOS'`. Use xcodebuild, since the asset catalog needs it.
- Preview: open `Package.swift` in Xcode, then `ThemePreview.swift`. Or prefix the test command with `TEST_RUNNER_PREVIEW_PNG=<absolute path>`.
- Font tokens carry size and weight only; apply line height in views if needed.
- The page to `.dots` mapping lives in `Wizard.calls` and `Wizard.environment`; the command preview and `InstallTask.list` both use it.
