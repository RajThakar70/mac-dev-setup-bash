---
type: design
summary: "Ember dark theme, real icons, tabs, info tips and editable macOS settings"
updated: 2026-12-20
status: built
stage: S4
---
# UI redesign: Ember theme, real icons, tabs, info tips, editable macOS settings (2026-12-04)

## Why
After the first VM run the user found the app looking dated (lavender tint, purple border on every ticked tile), symbols where product logos should be, a Tools page too long to scan, and macOS defaults that can only be switched on or off as whole sections. Goal: a modern, clear wizard where each choice is easy to understand and each macOS value can be changed.

## Goals
1. **Ember theme, dark only.** Warm charcoal background, orange (#f97316) → pink (#ec4899) gradient on primary button, ticks, switches, slider fill and selected tab; soft radial glow behind content. Mockup: `.superpowers/brainstorm/*/content/palette-dark.html`, option C.
2. **Product icons.** Every catalog item with a real product gets its own logo bundled in `ProductIcons.xcassets` (shows even when not installed). Existing order stays: installed app's icon → bundled logo → SF Symbol. Items without a findable, licence-safe logo get a fitting SF Symbol (e.g. `terminal` for CLIs).
3. **Tools tabs.** Tools page shows a segmented control with the existing groups (Apps, AI tools, Fonts, Languages, Command line, Security and CTF); one group visible at a time.
4. **Info tips.** Tiles and setting rows keep a short summary line and gain an ⓘ icon; hovering (and clicking, for keyboard/VoiceOver) shows 2–3 plain sentences: what it is and why you'd want it. New `info` text for every catalog item and every macOS setting.
5. **Editable macOS settings (approach A).** Each setting in `scripts/macos.sh` reads an optional override env var, falling back to today's value. The app shows every setting with a fitting control, starting at the script's value, and passes only changed values, for this install only.

## Non-goals
- No light theme (user chose dark only).
- No saving settings between installs; `./.dots osx` from Terminal behaves exactly as today.
- No reading the Mac's current values; the starting value is the script's value.
- No new install behaviour, no retry (separate task).

## Anti-goals
- Orange gradient must not be mistaken for a warning: warning token becomes yellow; success green and error red stay distinct.
- The CLI must not break or change output when no overrides are set.
- Catalog and script must not drift: a test fails if a catalog setting has no matching variable in the script, or vice versa.

## Approaches considered (macOS values)
- **A. App passes changed values as env vars to the script (picked).** Small edits per setting, CLI unchanged, test guards the duplicated list.
- B. One shared settings table read by script and app. No duplication, but rewrites the script into a generic loop and still needs special cases (Spotlight rebuild, folders).
- C. App writes defaults itself in Swift. Two code paths doing one job; ruled out.

## Design

### Theme
- Update `design/tokens.json` to Ember dark values (one theme), run `scripts/sync-design-tokens` to regenerate `Theme.swift` and `Colors.xcassets`. Add gradient start/end tokens (`accent`, `accent-end`) and a `glow` colour. Force dark appearance for the app window (`.preferredColorScheme(.dark)`).
- Controls: segmented tabs with gradient-filled selection; round gradient ticks; selected tile = gradient border, unselected = thin neutral border; primary button gradient with soft shadow; secondary button outlined.
- Update the Claude design-system artifact (link in PROGRESS.md) to match, and the HTML mockup's colours.

### Icons
- Add SVG logos for items currently on a symbol (e.g. Kiro, Antigravity, Claude, ChatGPT, Obsidian, Codex, Ghostty, fonts' foundries where sensible) from Simple Icons or the vendor's press kit; record source and licence in CREDITS.md. Set `icon` in `catalog.json`. `ProductIconTests` keeps checking every named icon exists.
- Tiles show the logo inside a 30pt rounded square; logos keep their own colours (single-colour marks rendered in `ink`).

### Tools tabs
- `WizardView` Tools page: `Picker(.segmented)`-style custom control over the distinct `group` values in catalog order; selection kept in view state; selection counts per tab optional (builder's call).

### Info tips
- `Catalog.Item` gains `info: String`. New per-setting entries carry `info` too.
- ⓘ is a button; hover opens a popover after a short delay, click toggles it; VoiceOver reads the info as the button's help/hint.

### macOS settings editor
- **Script:** each numbered setting in `knowledge/notes/macos-settings.md` gets one env var `OSX_<NAME>` (e.g. `OSX_SHOW_HIDDEN_FILES`, `OSX_KEY_REPEAT`, `OSX_SCREENSHOT_DIR`). Pattern: `defaults write com.apple.finder AppleShowAllFiles -bool "${OSX_SHOW_HIDDEN_FILES:-true}"`. Value `skip` skips that setting (guard: `[[ "${OSX_X:-}" != skip ]] && ...`); every setting supports `skip`. Action-only settings (Spotlight rebuild, lsregister, `chflags nohidden`) have no value, only `skip` or unset.
- **Settings that write several values (my call):** split where each value means something on its own: 7.8 becomes key repeat rate and delay (two sliders); 7.10 becomes language, locale, currency and units (menus); 8.15 becomes grid spacing and icon size (numbers) plus an action for the rest; 3.2 screenshot folder is a `text` kind (a path field). Spotlight categories (4.1) and theme/profile imports (12.2, 12.3, 12b) are action-only.
- **No variables (my call):** CLI-only sections (TextEdit) and the always-run steps 0.1–0.3. The parity test only covers sections the catalog offers. Chrome is offered (off by default), so it gets variables.
- No new settings: screenshot format is not added.
- **Catalog:** the `macos` step's items (sections) gain `settings: [Setting]`. `Setting` = `id` (env var), `name`, `info`, `kind` (`toggle` | `choice` | `number` | `text` | `action`), `default`, and for toggle `labels` (e.g. ["Enabled","Disabled"], ["Show","Hide"]), for choice `options` ([value, label]), for number `min`/`max`/`step` and optional named stops (e.g. key repeat "Fast"…"Slow").
- **Wizard state:** `values: [String: String]` holding only changed settings (a changed value or `skip`). `environment(on: .macos)` returns those as `OSX_…` vars; the command preview shows them. Resetting a value to its default removes it.
- **UI:** macOS page uses the same segmented tabs by family: System, Input, Desktop, Apps (family from the script header). Each section is a card: header with icon, name, ⓘ and a switch (section on/off = today's selection); rows below with an include switch (user's choice: off sends `skip`, so the script leaves that setting untouched), name, ⓘ and the control; changed rows show a small "Reset" link. Section off dims its rows.
- **Test:** a test reads `scripts/macos.sh` and checks every catalog setting id appears as `${ID:-` in the script and every `OSX_` var in the script is in the catalog. A shell case in `tests/cases.sh` runs a dry run or fake `defaults` with one override and one `skip`.

## Constraints
- Swift package as today; build with `scripts/build-app`, test with xcodebuild. Real installs only in the VM (`tests/vm.sh --app`).
- Keep `Wizard.calls` / `environment` as the single source for preview and install.
- Keep VoiceOver behaviour: one accessible control per tile/row.

## Left to the builder
- Exact env var names and which settings get choice vs number controls, following the numbered list.
- Exact radii, spacing, popover delay, glow size.
- Which SF Symbol each logo-less item gets.
- Whether tabs show per-tab selection counts.
