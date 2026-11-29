# Progress

## Goal
Native macOS app (SwiftUI) fronting these setup scripts. Design system: https://claude.ai/artifact/75TVSQG3hyMyQNXw1zLZ6V

## Now
Install engine built; password flow proven in the VM with a stand-in helper.

The macOS 27 settings review and script update are complete. The numbered settings and review are linked from the index. The font and Dracula work is a design only.

## Next step
User runs the app cases in `tests/README.md` via `tests/vm.sh --app`. Then plan step 6 (port scripts to Swift) or retry (step 7). VM cases 5, 8, 10 still unrun.

## Open questions
- Script refactor (2026-11-29) is complete, checked by tests and dry runs only; no real install since.
- Homebrew install on a Mac without it is untested (VM image already has it).
- `tests/smoke.sh` printed "rm: Directory not empty" on cleanup in the VM; harmless, not investigated.
- Fonts and Dracula theme: design in `notes/macos-review.md`, waiting for approval before building.
