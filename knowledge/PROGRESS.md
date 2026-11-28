# Progress

## Goal
Native macOS app (SwiftUI) fronting these setup scripts. Design system: https://claude.ai/artifact/75TVSQG3hyMyQNXw1zLZ6V

## Now
Wizard screens built (`scripts/build-app --open`); user to click through.

## Next step
Apply feedback, then the installer engine (`plans/macos-app.md`, step 5): decide how the app runs steps and asks for the admin password. VM cases 5, 8, 10 still unrun.

## Open questions
- `tests/smoke.sh` printed "rm: Directory not empty" on cleanup in the VM; harmless, not investigated.
