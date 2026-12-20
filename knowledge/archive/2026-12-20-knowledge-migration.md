---
type: task-doc
summary: Log of the knowledge layout v3 migration
updated: 2026-12-20
stage: none
---
# Knowledge layout v3 migration

## Goal
Move `knowledge/` to layout v3. Baseline: `6076a54`, clean tree, 0 missing links, 0 anchor warnings, 21 header issues.

## Steps
- [x] Steps 1-14 done 2026-12-20

## Notes

### Moves
- `plans/` scripts, macos-app, ui-redesign, release, app-icon -> `archive/` (merged into `plan/plan.md` and `plan/archive.md`)
- `plans/*-design.md`, install-engine, dracula -> `design/`
- `plans/2026-12-11-swift-migration-feasibility.md` -> `reports/`
- `notes/macos-review.md`, `notes/apps-review.md` -> `reports/2026-12-04-macos-settings-review.md`, `reports/2026-12-04-apps-review.md` (audits)

### Exceptions
- Step 4: the user waived the review of the draft goals and stages (2026-12-20).
- `setup/` and `misc/` not created: nothing to put in them.
