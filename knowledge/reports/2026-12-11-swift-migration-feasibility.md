---
type: report
summary: "What could and could not move from bash to Swift; outcome: dropped"
updated: 2026-12-20
date: 2026-12-11
---
# Swift migration feasibility (2026-12-11, branch `swift-native-migration`)

Outcome: dropped (see decisions.md, 2026-12-11).

Goal: replace our bash with Swift in the app's engine, then delete the bash.

## Can move to Swift (2026-12-11)
| Bash today | Swift replacement |
|---|---|
| `.dots` step runner, `--only`, dry run, `ONLY`/`OSX_*` env plumbing | Engine runs steps directly; dry run = log instead of exec |
| `bootstrap` (find + cp + backup) | `FileManager` copy, `contentsEqual`, move to backup |
| `lib/common.sh` helpers: `update_labels` awk, `theme_font`, `homebrew_prefix`, `section_names`/`filter_sections` | Plain Swift functions (sections become data, no awk) |
| `conf_set`, `json_set` (python3) | Swift string edit / `JSONSerialization`: drops the python3 dependency |
| `bin/toolbox` (python3) | Swift parsing `brew info --json=v2` |
| `defaults write` (user domains), PlistBuddy nested edits | `CFPreferencesSetAppValue` + `CFPreferencesAppSynchronize` |
| `chflags nohidden ~/Library`, `killall`, `mkdir` | `URLResourceValues.isHidden`, `NSRunningApplication.terminate()`, `FileManager` |
| `ask_skip` / askpass dialogs (osascript) | SwiftUI alert; askpass = app binary run in helper mode |
| Terminal Dracula AppleScript | `NSAppleScript` (still AppleScript, but no bash) |
| `tests/cases.sh`, `tests/smoke.sh` | Swift Testing in the package |

## Can't be native (Swift still has to launch these CLIs via `Process`)
No public API exists; "native" here means Swift calls the tool instead of bash calling it.
- **Homebrew**: `brew bundle/install/upgrade/cleanup/info`. Its installer is upstream bash; we must still run it.
- **Oh My Zsh**: upstream `install.sh`/`upgrade.sh` (sh). Could be replaced by `git clone`, but that's still git.
- **Apple updates**: `softwareupdate`, `xcode-select --install`.
- **Root-only system settings**: `pmset`, `systemsetup`, `mdutil -E`, `sudo defaults write /Library/...`, appending to `/etc/shells`, `chsh`. Need root: keep `sudo -A` + askpass. A native privileged helper (`SMAppService`) needs a Developer ID team signature; the app is ad-hoc signed.
- **`lsregister`**, **`git clone`** (Dracula for Vim).

## Must stay shell (not scripts, the product)
- Dotfiles copied into `~`: `.bashrc`, `.zshrc`, `.bash_profile`, `.aliases`, `.functions`, `.exports`, prompts, `bin/httpcompression`. They are shell config by definition.

## Lost or changed if bash is removed
- `./.dots` terminal CLI (README usage, headless installs, CI `macos-install` job). Needs a Swift CLI target to keep it.
- Linux CI smoke job (tests dotfiles + scripts on Ubuntu).
- `--only` names, `OSX_*` vars and the `catalog.json` link to `scripts/macos.sh` sections (catalog test matches `OSX_[A-Z_]+`) must be re-keyed.

## Dev tooling (not shipped to users)
`scripts/build-app`, `appcast`, `cask`, `make-icon`, `release-notes`, `sparkle-public-key`, `sync-design-tokens`, `tests/vm.sh`, `tests/vm-cases.sh`, release workflow. Porting gains nothing; they wrap `codesign`, `tart`, `gh`, `iconutil`.

## Risks
- ~1,000 lines of runtime bash (macos.sh 504) and ~90 macOS settings to re-verify; only in the VM (never on the dev Mac).
- `CFPreferences` writes are cached by apps; `killall` of Dock/Finder/cfprefsd step still needed.
