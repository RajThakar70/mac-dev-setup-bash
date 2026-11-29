# Progress

## Goal
Native macOS app (SwiftUI) fronting these setup scripts. Design system: https://claude.ai/artifact/75TVSQG3hyMyQNXw1zLZ6V

## Now
Install engine built; password flow proven in the VM with a stand-in helper.

## Next step
User runs the app cases in `tests/README.md` via `tests/vm.sh --app`. Then plan step 6 (port scripts to Swift) or retry (step 7). VM cases 5, 8, 10 still unrun.

## Open questions
- Script refactor (2026-11-29): shell and brew grouping done, checked by dry runs only. Not picked yet: step mapping written twice (`Wizard.commands`, `InstallTask.list`), `macos.sh` section families.
- A dry run still downloads the Homebrew and Oh My Zsh installers (`$(curl ...)` runs before `run`).
- Homebrew install on a Mac without it is untested (VM image already has it).
- `tests/smoke.sh` printed "rm: Directory not empty" on cleanup in the VM; harmless, not investigated.
