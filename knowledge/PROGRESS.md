---
type: progress
summary: v0.1.1 is public; building Try Again and the Skipped label for v0.1.2
updated: 2026-12-20
---
# Progress

## Goal
Native macOS app (SwiftUI) fronting these setup scripts. Design system: https://claude.ai/artifact/75TVSQG3hyMyQNXw1zLZ6V

## Now
- G2-S7 · Try Again and the Skipped label: design approved 2026-12-20, tests and code next [plan](plan/plan.md)
- G3-S5 · v0.1.1 published 2026-12-20 (tag at `1f2fac7`). Self-update passed: v0.1.0 found it, waited for the running install, then relaunched as 0.1.1. The Homebrew cask installs 0.1.1.
- G1-S1 · VM test round passed 2026-12-20 (macOS 26.6.2 image): script cases 1-10; full default app install with 34 installed and 0 failed, cases G-J, the password and low-space dialogs, Dracula and Fira Code in Terminal and Ghostty.

## Next step
- S7: failing tests for the skip status and the retry, then the code, VM check and release v0.1.2.

## Open questions
- `ShowCategory` 101-103 for 6.3 (`OSX_ACTIVITY_PROCESSES`, Activity Monitor) unverified on macOS 27.
- No logo found for Kiro, Antigravity, Antigravity CLI, ChatGPT, Codex CLI, Tart, ImageMagick, Fira Code (SF Symbol used).
- Homebrew install on a Mac without it is untested (VM image already has it).
- `tests/smoke.sh` printed "rm: Directory not empty" on cleanup in the VM; harmless, not investigated.

## Blocked
- Nothing.
