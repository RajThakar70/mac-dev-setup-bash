# Progress

## Goal
Native macOS app (SwiftUI) fronting these setup scripts. Design system: https://claude.ai/artifact/75TVSQG3hyMyQNXw1zLZ6V

## Now
Install engine built; password flow proven in the VM with a stand-in helper.

The user's macOS 27 review decisions are applied to `scripts/macos.sh`. Fonts (Fira Code, JetBrains Mono) and the Dracula theme are built; checked by tests and dry runs only.

Low disk space for Apple updates is now detected (softwareupdate exits 0 in that case). The CLI and the app ask whether to skip. Command Line Tools now update on their own, first; macOS updates are opt-in (unticked in the wizard) and never include the next major macOS. Checked with fake softwareupdate tests only.

Rosetta 2, Sublime Text (and its Dracula setup and `s` function), Lua and Heroku CLI are removed from the scripts, Brewfile, app catalog and mockup. Removing them does not uninstall them from Macs that already have them. Lua had no dependants (Homebrew vim does not need it).

## Next step
Apps review round 1 is applied (removals, bootstrap exclusions). User fills "Your decision" in sections 9 and 10 of `notes/apps-review.md` (questions answered, AI tools and modern CLIs proposed); then add the chosen ones to Brewfile, catalog.json and the mockup, wire any shell lines (fzf, zoxide), and run smoke and Swift tests.

User runs `tests/vm.sh --app` with `./.dots --yes osx` and the font casks to check the Dracula Terminal/iTerm2/editor setup, sleep 60 and language settings. Then the app cases in `tests/README.md`. Then plan step 6 (port scripts to Swift) or retry (step 7). VM cases 5, 8, 10 still unrun. In the VM app run, tick macOS updates: the base image has too little space, so the skip dialog should appear, and macOS 27 must not be offered.

## Open questions
- Script refactor (2026-11-29) is complete, checked by tests and dry runs only; no real install since.
- Homebrew install on a Mac without it is untested (VM image already has it).
- `tests/smoke.sh` printed "rm: Directory not empty" on cleanup in the VM; harmless, not investigated.
