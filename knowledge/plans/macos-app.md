# Plan: macOS app (after the scripts are done)

Approach for now: finish and verify the scripts, then convert to an all-Swift app.

1. Scaffold a Swift package with the `macos-menubar-app` skill's template, adapted to a normal windowed app. No Xcode: Command Line Tools build it, tests run via its `scripts/test.sh`, packaging via `scripts/dmg.sh`.
2. Theme layer from the design system tokens (`Theme.swift` with light/dark colours in code, token sync script). Asset catalogs and `#Preview` need Xcode, as do automated UI tests (click through in the VM instead).
3. Catalog: one data file listing every item (name, packages, description, icon, step). Start from the mockup and `details.js`.
4. Wizard screens matching `design/mockup/`.
5. Installer engine: one item at a time, status and log per item; admin password prompt for updates and login shell.
6. Port the scripts into Swift, step by step (bootstrap, brew, shell, macOS defaults, data stores), checking each against the VM cases. Delete a script only when its Swift version passes.
7. Retry for failed items (future scope).
8. Package as a signed DMG (notarisation needs a paid Apple Developer account).
