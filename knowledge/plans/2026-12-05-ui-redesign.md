# UI Redesign Implementation Plan

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:subagent-driven-development (recommended) or superpowers:executing-plans to implement this plan task-by-task. Steps use checkbox (`- [ ]`) syntax for tracking.

**Goal:** Ember dark theme, real product icons, tabbed Tools page, ⓘ info tips, and a macOS page where every setting has its own include switch and value control.

**Architecture:** Colours stay generated from `design/tokens.json`. `catalog.json` gains `info` per item and `settings` per macOS section; `Wizard` keeps changed setting values and turns them into `OSX_*` env vars through the existing `environment(on:)`, so preview and install stay in sync. `scripts/macos.sh` reads each `OSX_*` var with today's value as fallback; `skip` leaves the setting untouched.

**Tech Stack:** Swift package (SwiftUI, macOS), bash, XCTest via xcodebuild, `tests/cases.sh`.

**Spec:** `knowledge/plans/2026-12-04-ui-redesign-design.md`

## Global Constraints
- Dark only: every token's `light` value equals its `dark` value; the window uses `.preferredColorScheme(.dark)`.
- Gradient: `accent` #f97316 → `accent-end` #ec4899. Warning is yellow (not orange); success green and error red stay distinct.
- `./.dots osx` with no `OSX_*` vars set behaves and prints exactly as today.
- Every catalog setting id is `OSX_<NAME>`; every setting accepts `skip`. Action settings have no value.
- No variables for TextEdit (CLI only) or the always-run steps 0.1–0.3. No new settings (no screenshot format).
- Real installs only in the VM: `tests/vm.sh --app`. Never run a real install on the host.
- Tests: from `MacDevSetup/`, `xcodebuild test -scheme MacDevSetup-Package -destination 'platform=macOS'`; shell: `tests/smoke.sh` (runs `tests/cases.sh`).
- One accessible control per tile/row for VoiceOver (checkbox/switch), plus the ⓘ button.
- Commit after each task with the `commit-style` skill format.

## Review Focus
1. Text value with spaces or a leading `~` (screenshot folder `~/My Shots`): preview quotes it; the script expands `~` to `$HOME` and passes it quoted. Test in Task 5 and Task 7.
2. Slider values: `-int` settings must get `2`, not `2.0`. Test in Task 7.
3. Values changed in a section that is then switched off send no `OSX_*` vars. Test in Task 7.
4. Setting a value back to its default removes the override, so the command equals today's. Test in Task 7.
5. Env var order in the preview is stable (sorted), so the review page doesn't reshuffle. Test in Task 7.

---

### Task 1: Ember tokens and theme components

**Files:**
- Modify: `design/tokens.json`, `scripts/sync-design-tokens` (no change expected unless needed), generated `MacDevSetup/DesignSystem/Theme.swift` + `Colors.xcassets`
- Modify: `MacDevSetup/DesignSystem/Components.swift`, `MacDevSetup/App/MacDevSetupApp.swift`, `MacDevSetup/DesignSystem/ThemePreview.swift`
- Test: `MacDevSetup/Tests/ThemeTests.swift`

**Interfaces:**
- Produces: `Color.ds.accent`, `Color.ds.accentEnd`, `Color.ds.glow` (plus existing names); `LinearGradient.dsAccent` (135°, accent → accentEnd); views/styles `GlowBackground`, `DSSegmentedPicker<T: Hashable>(selection: Binding<T>, options: [(T, String)])`, `RoundTick(isOn: Bool)`, `GradientSwitchStyle: ToggleStyle`, `InfoButton(title: String, text: String)`, `PrimaryButtonStyle` moved here as public.

- [ ] **Step 1: Write failing test** `testDarkOnly` in ThemeTests: for every token, `value["light"] == value["dark"]`; and `testEmberTokens`: `accent` = `#f97316`, `accent-end` = `#ec4899`, token `glow` exists, `warning` hue is yellow (red ≥ 0xe0, green ≥ 0xc0, blue < 0x60).
- [ ] **Step 2: Run** the test command; expect FAIL on `accent`.
- [ ] **Step 3: Update tokens.json** to Ember (both themes same): bg `#0f0d0c`, surface `#1a1716`, popover `#262120` (new token `popover`), border `#5f5753` at 3:1+ on surface, ink `#f7f2ef`, ink-muted `#a89d97`, accent `#f97316`, accent-end `#ec4899`, on-accent `#ffffff`, accent-ink `#fb923c`, glow `#f97316`, success `#4ade80`, warning `#facc15`, error `#f87171`, terminal `#0a0807`, terminal-ink `#f1ece9`; keep `signal`/`on-signal` only if still referenced (grep), else delete. Update `meta.source`. Run `scripts/sync-design-tokens`.
- [ ] **Step 4: Add the components** listed in Interfaces. `InfoButton`: `info.circle` button, hover opens a popover after ~0.4s, click toggles; `.help(text)` and `.accessibilityLabel("About \(title)")`, `.accessibilityHint(text)`. Popover background `Color.ds.popover`, width 260. `GlowBackground`: radial gradient of `glow` at ~35% opacity top-right behind content.
- [ ] **Step 5: Force dark** in `MacDevSetupApp` (`.preferredColorScheme(.dark)` on the window content). Update `ThemePreview` to show the new components.
- [ ] **Step 6: Run** tests; expect PASS. Write preview PNG (`TEST_RUNNER_PREVIEW_PNG=<abs path>`) and look at it.
- [ ] **Step 7: Commit.**

### Task 2: Info text and the new tile

**Files:**
- Modify: `MacDevSetup/Catalog/Catalog.swift`, `MacDevSetup/Catalog/catalog.json`, `MacDevSetup/WizardUI/WizardView.swift` (`ItemTile`)
- Test: `MacDevSetup/CatalogTests/CatalogTests.swift`

**Interfaces:**
- Consumes: Task 1 `RoundTick`, `InfoButton`, `LinearGradient.dsAccent`.
- Produces: `Catalog.Item.info: String`.

- [ ] **Step 1: Failing test** `testEveryItemHasInfo`: every item's `info` is ≥ 60 characters, ends with `.`, and differs from `summary`.
- [ ] **Step 2: Run**; expect FAIL (decode error / missing key).
- [ ] **Step 3: Add `info`** to `Item` and write 2–3 plain sentences per item in `catalog.json` (what it is, why you'd want it). Keep `summary` short.
- [ ] **Step 4: Restyle `ItemTile`:** surface background, thin `border` stroke; selected = gradient border (2pt) instead of tint; `RoundTick` replaces the visible checkbox but the tile keeps one accessible toggle (checkbox semantics); `InfoButton(item.name, item.info)` next to the name, outside the tap gesture.
- [ ] **Step 5: Run** tests; expect PASS.
- [ ] **Step 6: Commit.**

### Task 3: Product icons

**Files:**
- Create: `MacDevSetup/DesignSystem/ProductIcons.xcassets/<name>.imageset/{<name>.svg,Contents.json}` per new logo
- Modify: `MacDevSetup/Catalog/catalog.json` (`icon`), `MacDevSetup/DesignSystem/CREDITS.md`, `ProductIcon` in `Components.swift`
- Test: existing `testIconsExistAndBundlesAreDescribed`

**Interfaces:**
- Consumes: nothing new. `ProductIcon` keeps its signature.

- [ ] **Step 1:** For each item without `icon` (Ghostty, Warp, Cursor, Kiro, Antigravity, Claude, ChatGPT, Obsidian, Claude Code, Codex CLI, Copilot CLI, Antigravity CLI, OpenCode, Qwen Code, Ollama, LM Studio, Hugging Face CLI, Fira Code, JetBrains Mono, uv, ImageMagick, tmux, Tart, …) find an official mark in Simple Icons (CC0) or the vendor's press kit; skip any without a clear licence. Download each into its own new folder in the scratchpad, inspect the SVG (no scripts/external refs), then copy into an imageset with `"preserves-vector-representation": true` (match existing imagesets). Record source + licence per logo in CREDITS.md.
- [ ] **Step 2:** Set `icon` in catalog.json. CLIs sharing a vendor reuse its mark (Claude Code → claude, Codex CLI → openai). Items still without a mark get a fitting `symbol` (e.g. `terminal`, `textformat` for fonts, `eye` for Quick Look).
- [ ] **Step 3:** In `ProductIcon`, render bundled marks in a 30pt rounded square (`Radius.md`) on `surface`; multi-colour SVGs use `.original` rendering, one-colour stay `.template` in `ink`. Add `multicolor: Bool` to catalog only if needed to choose; otherwise decide by asset name list in `Components.swift`.
- [ ] **Step 4: Run** tests; expect PASS (every named icon exists).
- [ ] **Step 5: Commit.**

### Task 4: Tools tabs

**Files:**
- Modify: `MacDevSetup/Catalog/Catalog.swift`, `MacDevSetup/WizardUI/WizardView.swift`
- Test: `MacDevSetup/CatalogTests/CatalogTests.swift`

**Interfaces:**
- Consumes: Task 1 `DSSegmentedPicker`.
- Produces: `Catalog.Step.groups: [(name: String?, items: [Catalog.Item])]` (moved from `WizardView.groups`, same consecutive-run behaviour).

- [ ] **Step 1: Failing test** `testToolsGroupsInOrder`: `groups.map(\.name)` for `tools` == `["Apps", "AI tools", "Fonts", "Languages", "Command line", "Security and CTF"]`.
- [ ] **Step 2: Run**; expect FAIL (no member `groups`).
- [ ] **Step 3: Move** `groups` onto `Catalog.Step`; WizardView uses it.
- [ ] **Step 4: Tabs:** when a step has more than one named group, show `DSSegmentedPicker` over group names (with ticked count, e.g. "AI tools · 3") and only the chosen group's tiles. `@State` tab resets to the first group when the page changes.
- [ ] **Step 5: Run** tests; expect PASS.
- [ ] **Step 6: Commit.**

### Task 5: Overridable settings in macos.sh

**Files:**
- Modify: `scripts/macos.sh`, `knowledge/notes/macos-settings.md` (add a `Var` column)
- Test: `tests/cases.sh`

**Interfaces:**
- Produces: one `OSX_<NAME>` per numbered setting in offered sections; `skip` skips it. A helper in `lib/common.sh`: `osx_skip NAME` (true when `${!NAME}` is `skip`) and `osx_path VALUE` (expands a leading `~` to `$HOME`).

- [ ] **Step 1: Failing cases** in `tests/cases.sh` under "osx overrides", running only the Dock section of the real script with `HOME="${TMP}/home"` and the existing stubs (defaults/sudo/osascript/killall log to `${TMP}/leaks`):
  - `OSX_DOCK_AUTOHIDE=false` → leaks has `defaults write com.apple.dock autohide -bool false`
  - `OSX_DOCK_MRU_SPACES=skip` → leaks lacks `mru-spaces`
  - no vars → leaks has `autohide -bool true` (today's value)
  - `osx_path '~/My Shots'` prints `${HOME}/My Shots`
- [ ] **Step 2: Run** `tests/cases.sh`; expect those FAIL.
- [ ] **Step 3: Edit macos.sh** setting by setting, following the numbered list, using the split decided in the spec: 7.8 → `OSX_KEY_REPEAT` + `OSX_KEY_REPEAT_DELAY`; 7.10 → `OSX_LANGUAGE`, `OSX_LOCALE`, `OSX_CURRENCY`, `OSX_UNITS`; 8.15 → `OSX_FINDER_GRID_SPACING`, `OSX_FINDER_ICON_SIZE` + action `OSX_FINDER_ICON_VIEW`; 3.2 → `OSX_SCREENSHOT_DIR` (through `osx_path`, folder created); 4.1, 12.2, 12.3, 12b action-only. Pattern: `osx_skip OSX_X || defaults write … -bool "${OSX_X:-true}"`. Skip TextEdit and the preamble/kill steps.
- [ ] **Step 4: Update** `macos-settings.md` with each setting's var.
- [ ] **Step 5: Run** `tests/smoke.sh`; expect all ok, including existing dry-run cases (output unchanged).
- [ ] **Step 6: Commit.**

### Task 6: Settings in the catalog

**Files:**
- Modify: `MacDevSetup/Catalog/Catalog.swift`, `MacDevSetup/Catalog/catalog.json`
- Test: `MacDevSetup/CatalogTests/CatalogTests.swift`

**Interfaces:**
- Consumes: Task 5 var names.
- Produces:
```swift
public struct Setting: Decodable, Identifiable, Sendable {
    public enum Kind: String, Decodable, Sendable { case toggle, choice, number, text, action }
    public struct Option: Decodable, Sendable { public let value: String; public let label: String }
    public let id: String          // OSX_…
    public let name: String
    public let info: String
    public let kind: Kind
    public let `default`: String?  // nil only for action
    public let options: [Option]?  // toggle: exactly 2 (e.g. true/"Enabled", false/"Disabled"); choice: ≥2; number: optional named stops
    public let min: Double?, max: Double?, step: Double?  // number only
    public let integer: Bool?      // number: true when the script writes -int
}
```
`Catalog.Item.settings: [Setting]?` and `Catalog.Item.family: String?` (macOS: "System", "Input", "Desktop", "Apps").

- [ ] **Step 1: Failing tests:**
  - `testSettingsMatchTheScript`: every setting id in `macos` items appears in `scripts/macos.sh` as `${ID:-` or `osx_skip ID`; every `OSX_[A-Z_]+` in the script is a catalog setting id.
  - `testSettingsAreWellFormed`: ids unique and start with `OSX_`; toggle has 2 options and default is one of them; choice default is one of its options; number has min < max, default within range; action has no default; every setting has info ≥ 40 chars; every macos item has a family.
- [ ] **Step 2: Run**; expect FAIL.
- [ ] **Step 3: Add types and data** for every offered section's settings, with plain labels (Enabled/Disabled, Show/Hide, On/Off, named stops like Fast…Slow for key repeat).
- [ ] **Step 4: Run**; expect PASS.
- [ ] **Step 5: Commit.**

### Task 7: Setting values in the wizard

**Files:**
- Modify: `MacDevSetup/Catalog/Wizard.swift`
- Test: `MacDevSetup/CatalogTests/WizardTests.swift`, `MacDevSetup/EngineTests/EngineTests.swift`

**Interfaces:**
- Consumes: Task 6 `Setting`.
- Produces on `Wizard`:
  - `func value(_ s: Catalog.Setting) -> String` (override else default)
  - `mutating func set(_ s: Catalog.Setting, to value: String)` (removes override when equal to default; number+integer values stored without decimals)
  - `func isIncluded(_ s: Catalog.Setting) -> Bool`, `mutating func include(_ s: Catalog.Setting, _ on: Bool)` (off stores `skip`; on removes it)
  - `environment(on: .macos)` returns overrides only for settings in picked sections.
  - `commands(for:)` sorts env keys and quotes values with the same rule as `argument`.

- [ ] **Step 1: Failing tests** in WizardTests:
  - `testChangedValueReachesCommand`: set `OSX_DOCK_AUTOHIDE` to `false` with Dock picked → macos command starts with `OSX_DOCK_AUTOHIDE=false ./.dots`
  - `testDefaultValueRemovesOverride`: set to `false` then back to `true` → command equals the no-change command
  - `testExcludedSettingSendsSkip`: `include(…, false)` → env has `skip`
  - `testSectionOffSendsNothing`: change a Dock value, untick Dock → `environment(on: .macos)` has no Dock var
  - `testIntegerSliderValue`: `set(OSX_KEY_REPEAT, "2.0")` → env value `"2"`
  - `testTextValueIsQuoted`: `OSX_SCREENSHOT_DIR` = `~/My Shots` → command contains `OSX_SCREENSHOT_DIR='~/My Shots'`
  - `testEnvOrderIsSorted`: two overrides appear in alphabetical order
  - EngineTests `testMacosTaskCarriesOverrides`: `InstallTask.list` macos task's `environment` contains the override.
- [ ] **Step 2: Run**; expect FAIL.
- [ ] **Step 3: Implement** the Interfaces in `Wizard.swift`.
- [ ] **Step 4: Run**; expect PASS.
- [ ] **Step 5: Commit.**

### Task 8: macOS settings page

**Files:**
- Create: `MacDevSetup/WizardUI/SettingsPage.swift`
- Modify: `MacDevSetup/WizardUI/WizardView.swift`
- Test: `MacDevSetup/Tests/ScreenTests.swift` (screen render), manual check in the app

**Interfaces:**
- Consumes: Task 1 components, Task 4 tab behaviour, Task 6 `Setting`/`family`, Task 7 Wizard API.

- [ ] **Step 1:** `SettingsPage(wizard: Binding<Wizard>)`: `DSSegmentedPicker` over families (System, Input, Desktop, Apps); one card per section: header (icon, name, `InfoButton`, `GradientSwitchStyle` switch = section ticked); rows: include switch, name, `InfoButton`, control by kind — toggle → segmented 2-option or switch with the option label beside it; choice → `Picker(.menu)`; number → `Slider` with current label (named stop or number); text → `TextField` (folder path); action → no control. Changed rows show "Reset". Section off dims rows (`opacity 0.45`, disabled).
- [ ] **Step 2:** WizardView uses `SettingsPage` for `.macos`. Wrap all pages in `GlowBackground`.
- [ ] **Step 3: Render** screens (`TEST_RUNNER_SCREENS_DIR=<folder>` with the test command) and look at macOS and Tools pages.
- [ ] **Step 4: Run** all tests and `tests/smoke.sh`; expect PASS.
- [ ] **Step 5: Commit.**

### Task 9: Docs, mockup and VM check

**Files:**
- Modify: `knowledge/notes/app.md`, `knowledge/notes/macos-settings.md`, `knowledge/PROGRESS.md`, `knowledge/task/TASKS.md`, mockup HTML (see `knowledge/notes/mockup.md`), `tests/README.md` (new app cases G–I)

- [ ] **Step 1:** Update notes: Ember dark-only, components, tabs, info, settings env vars, parity test. Add app cases: G change key repeat + untick one Dock row → Install → `defaults read` shows the value and the Dock setting untouched; H info popover on hover and with keyboard; I icons show for uninstalled apps.
- [ ] **Step 2:** Update the mockup colours and the Claude design-system artifact (PROGRESS.md link) to Ember.
- [ ] **Step 3:** `tests/vm.sh --app` (background), screenshot the VM window, check cases G–I.
- [ ] **Step 4: Commit.**
