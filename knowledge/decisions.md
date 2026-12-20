---
type: decision
summary: Decisions with reasons, for the scripts, the app and releases
updated: 2026-12-20
---
# Decisions

## 2026-11-28 · Test in a local Tart VM
Goals: G1
Test on a local Tart macOS VM. Why: disposable clean Mac where the app UI can be clicked through.

## 2026-11-28 · Scripts first, app afterwards
Goals: G1
Scripts first, all-Swift app afterwards. Why: user wants the script version working before converting. Superseded 2026-12-11: the bash scripts stay.

## 2026-11-28 · Theme colours in an asset catalog
Goals: G2
Xcode installed, so theme colours live in an asset catalog and tests run with xcodebuild.

## 2026-11-29 · Launch Services refresh without a reset
Goals: G1
Refresh Launch Services registrations without a database reset. The reset option in macOS 27 requires a reboot. Keep the Dock section ID for CLI callers.

## 2026-12-04 · Drop LSQuarantine
Goals: G1
Drop `LSQuarantine`. Why: no documented replacement, and `spctl --master-disable` disables Gatekeeper entirely and needs a System Settings click; the user wants script-only settings.

## 2026-12-04 · Fira Code first, editor settings merged
Goals: G1
Fira Code wins when both coding fonts are installed. Editor settings are merged key by key (`json_set`), never overwritten. Why: user's choice in the review.

## 2026-12-04 · Resume off and language/units active
Goals: G1
Resume off and language/units became active settings. Why: user chose "make active".

## 2026-12-04 · Native sidebar and macOS type sizes
Goals: G2
Native sidebar, checkbox tiles and macOS type sizes (26/17/13); brand colours kept. Why: user approved the ui-ux-pro-max design pass; the skill's suggested web palette and Google fonts didn't suit a native app.

## 2026-12-04 · Apple updates: tools first, macOS opt-in
Goals: G1
Apple updates: Command Line Tools update first and on their own; macOS updates are opt-in (unticked, `[y/N]` in the CLI) and never include the next major macOS; low space asks to skip. Why: `--all` pulled in macOS 27 and, when space was short, refused everything including CLT.

## 2026-12-11 · Keep the bash scripts (no Swift port)
Goals: G1, G2
- Checked porting the setup scripts to Swift (`reports/2026-12-11-swift-migration-feasibility.md`). Dropped: Swift would still run brew, softwareupdate, sudo, pmset and chsh, and a port removes terminal use (`./.dots`, incl. `./.dots osx`).
- Even a `macos.sh`-only port loses `./.dots osx`. Revisit only if the `OSX_*`/awk section plumbing causes real bugs, or the per-setting progress in the app is needed.

## 2026-12-20 · mise is opt-in
Goals: G1
- Added unticked; `.zshrc` and `.bash_profile` turn it on when installed. Why: useful only when projects need different versions of Node, Python or Ruby; Homebrew's node and python stay the default.

## 2026-12-20 · sevenzip replaces p7zip
Goals: G1
- Why: `binwalk` pulls in sevenzip, which now ships `7z` too, so p7zip could not link and the brew step failed.

## 2026-12-20 · Manual Try Again, and a skip has its own exit status
Goals: G2
- One button reruns failed and not-run items; no automatic retries and no per-row buttons. A skipped macOS update reaches the app as exit status 3, because the app must not guess from log text.
