# Plan: macOS app (after the scripts are done)

Approach for now: finish and verify the scripts, then convert to an all-Swift app.

1. Done: Swift package in `MacDevSetup/` (see `notes/app.md`).
2. Done: theme layer from the design tokens.
3. Done. Catalog: one data file listing every item (name, packages, description, icon, step). Start from the mockup and `details.js`.
4. Done, awaiting review. Wizard screens matching `design/mockup/`.
5. Done, awaiting VM test. Installer engine: one item at a time, status and log per item; admin password prompt for updates and login shell.
6. Port the scripts into Swift, step by step (bootstrap, brew, shell, macOS defaults, data stores), checking each against the VM cases. Delete a script only when its Swift version passes.
7. Retry for failed items (future scope).
8. Package as a signed DMG (notarisation needs a paid Apple Developer account).
