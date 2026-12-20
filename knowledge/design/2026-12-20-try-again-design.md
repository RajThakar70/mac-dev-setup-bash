---
type: design
summary: Try Again for failed or not-run installs, and a Skipped label for skipped macOS updates
updated: 2026-12-20
status: approved
stage: S7
---
# Try Again and the Skipped label

## Goal
Recover from a failed or stopped install without redoing the wizard, and stop showing skipped macOS updates as "Installed". Approved by the user on 2026-12-20.

## Design

### Try Again
- Shown next to Done when the install has ended and anything failed, or was not run because of Stop.
- Runs only the failed and not-run items, in the original order, with the same arguments and settings. Installed and skipped items are left alone.
- The log continues below the old one. It can be used any number of times.
- "macOS defaults" is one row, so a retry applies all the chosen settings again.
- No automatic retries and no per-row buttons.
- Accepted limit: after "Install and Relaunch" for an app update, the app restarts when the install ends and the chance to retry is lost.

### Skipped label
- "Skip and Continue" for macOS updates when space is low shows "Skipped", counted separately: `31 installed · 2 failed · 1 skipped`.
- The script tells the app directly with exit status 3, never through log text. Only the app gets it (`SUDO_ASKPASS` set); in Terminal a skip still exits 0.

## Verification
Script cases in `tests/cases.sh`, `EngineTests`, and app cases L and M in `tests/README.md` run in the VM.
