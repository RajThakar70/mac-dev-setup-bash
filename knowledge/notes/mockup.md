---
type: note
summary: "UI mockup: icons, colours and data it copies"
updated: 2026-12-20
module: mockup
---
# UI mockup (`design/mockup/index.html`)

## Icons, colours and data

- Single static file; open it directly. Needs network: icons load from jsDelivr (Simple Icons for products, Lucide standing in for SF Symbols).
- Installed-app icons live in `design/mockup/icons/` (gitignored). Missing ones fall back to a symbol. Regenerate per app:
  `sips -s format png -Z 128 "/Applications/<App>.app/Contents/Resources/<icon>.icns" --out design/mockup/icons/<name>.png`
  (names: vscode, chrome, docker).
- Colour values are hand-copied from `design/tokens.json` (Ember, dark only; the Switch appearance button no longer changes anything).
- Command previews are real `.dots --only=` commands; item ids must match the names in `scripts/`.
- Bundle tiles have a Details popover; package descriptions are in `design/mockup/details.js`.
