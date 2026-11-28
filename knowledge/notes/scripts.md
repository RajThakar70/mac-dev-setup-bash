# Setup scripts

- `.dots` is the only entry point; `scripts/{install,shell,macos}.sh` do the work, `lib/common.sh` holds helpers.
- `--only=ITEM` (repeatable) becomes `ONLY`, newline-separated because section names contain commas. Empty means everything, so callers must skip the step when nothing is picked.
- `scripts/macos.sh` handles dry run and section choice in a guard that must stay above the first `####` box.
- `.dots` exits non-zero if any step failed.
- Tests: `tests/README.md`. `tests/vm.sh` has not been run yet (Tart not installed).
