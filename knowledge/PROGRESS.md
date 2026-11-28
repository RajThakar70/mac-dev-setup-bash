# Progress

## Goal
Native macOS app (SwiftUI) fronting these setup scripts. Design system: https://claude.ai/artifact/75TVSQG3hyMyQNXw1zLZ6V

## Now
Scripts done; real installs pass in a Tart VM (cases 1-4, 6, 7, 9).

## Next step
Start the Swift app (`plans/macos-app.md`, step 1: install Xcode). VM cases 5, 8, 10 still unrun.

## Open questions
- Full Xcode is not installed.
- `tests/smoke.sh` printed "rm: Directory not empty" on cleanup in the VM; harmless, not investigated.
