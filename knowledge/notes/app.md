# macOS app (`MacDevSetup/`)

- Swift package; libraries `DesignSystem` and `Catalog`. No wizard screens or app target yet.
- `Catalog/catalog.json` is the list of everything the app offers; tests check it against the scripts. The mockup has its own copy of the data.
- Icons: installed app, else `ProductIcons.xcassets` (see CREDITS.md), else SF Symbol. Oh My Zsh's mark renders as a block, so it uses a symbol.
- `design/tokens.json` is the local copy of the design system. After changing it run `scripts/sync-design-tokens`; `Theme.swift` and `Colors.xcassets` are generated, don't edit them.
- Test (from `MacDevSetup/`): `xcodebuild test -scheme MacDevSetup-Package -destination 'platform=macOS'`. Use xcodebuild, since the asset catalog needs it.
- Preview: open `Package.swift` in Xcode, then `ThemePreview.swift`. Or prefix the test command with `TEST_RUNNER_PREVIEW_PNG=<absolute path>`.
- Font tokens carry size and weight only; apply line height in views if needed.
