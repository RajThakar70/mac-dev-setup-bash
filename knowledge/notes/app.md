# macOS app (`MacDevSetup/`)

- Swift package; so far only the `DesignSystem` library. No wizard screens yet.
- `design/tokens.json` is the local copy of the design system. After changing it run `scripts/sync-design-tokens`; `Theme.swift` and `Colors.xcassets` are generated, don't edit them.
- Test (from `MacDevSetup/`): `xcodebuild test -scheme MacDevSetup -destination 'platform=macOS'`. Use xcodebuild, since the asset catalog needs it.
- Preview: open `Package.swift` in Xcode, then `ThemePreview.swift`. Or prefix the test command with `TEST_RUNNER_PREVIEW_PNG=<absolute path>`.
- Font tokens carry size and weight only; apply line height in views if needed.
