# Progress

## Goal
Native macOS app (SwiftUI) fronting these setup scripts. Design system: https://claude.ai/artifact/75TVSQG3hyMyQNXw1zLZ6V

## Now
Install engine built; password flow proven in the VM with a stand-in helper.

The user's macOS 27 review decisions are applied to `scripts/macos.sh`. Fonts (Fira Code, JetBrains Mono) and the Dracula theme are built; checked by tests and dry runs only.

Low disk space for Apple updates is now detected (softwareupdate exits 0 in that case). The CLI and the app ask whether to skip. Command Line Tools now update on their own, first; macOS updates are opt-in (unticked in the wizard) and never include the next major macOS. Checked with fake softwareupdate tests only.

Rosetta 2, Sublime Text (and its Dracula setup and `s` function), Lua and Heroku CLI are removed from the scripts, Brewfile, app catalog and mockup. Removing them does not uninstall them from Macs that already have them. Lua had no dependants (Homebrew vim does not need it).

Release pipeline (2026-12-06, branch `release-pipeline`): Sparkle updates, release scripts and workflow, open-source files, README. `tests/vm.sh --update` proved ad-hoc Sparkle updates install and a tampered zip is refused.

## Next step
Swift migration (branch `swift-native-migration`, 2026-12-11): feasibility in `plans/2026-12-11-swift-migration-feasibility.md`, scope in `decisions.md`. Next: write the implementation plan (port order, CI replacement for `./.dots`). VM tasks below are parked, not the focus.

Release: v0.1.0 published 2026-12-08 (tag at `1b38dd8`): universal zip with icon, appcast feed URL returns 200, tap cask `rajthakar70/tap/mac-dev-setup` updated. Next: in the VM, `brew install --cask rajthakar70/tap/mac-dev-setup`, then case K (needs a v0.1.1 release to update to).

UI redesign (Ember dark, logos, Tools tabs, macOS settings page) is built. Next: VM run of app cases G-J in `tests/README.md`, then the earlier pending VM cases below.

Apps review is fully applied: removals, bootstrap exclusions (incl. `.gdbinit`), Ghostty replaces iTerm2 (Dracula via `conf_set`), and the chosen AI CLIs, AI apps, Obsidian, Quick Look plugins and modern CLI basics are in Brewfile, catalog and mockup. Next: VM run of `.dots --yes brew` (also check `~/.config/ai/toolbox.md` and the Claude/Codex links `bin/toolbox` writes) and the `Terminal & Ghostty` osx section.

User runs `tests/vm.sh --app` with `./.dots --yes osx` and the font casks to check the Dracula Terminal/Ghostty/editor setup, sleep 60 and language settings. Then the app cases in `tests/README.md`. Then plan step 6 (port scripts to Swift) or retry (step 7). VM cases 5, 8, 10 still unrun. In the VM app run, tick macOS updates: the base image has too little space, so the skip dialog should appear, and macOS 27 must not be offered.

## Open questions
- `ShowCategory` 101-103 for 6.3 (`OSX_ACTIVITY_PROCESSES`, Activity Monitor) unverified on macOS 27.
- No logo found for Kiro, Antigravity, Antigravity CLI, ChatGPT, Codex CLI, Tart, ImageMagick, Fira Code (SF Symbol used).
- Script refactor (2026-11-29) is complete, checked by tests and dry runs only; no real install since.
- Homebrew install on a Mac without it is untested (VM image already has it).
- `tests/smoke.sh` printed "rm: Directory not empty" on cleanup in the VM; harmless, not investigated.
