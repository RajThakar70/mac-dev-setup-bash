# Contributing

Thanks for helping. Bug reports, ideas and pull requests are all welcome.

## Before you start
- Search the [issues](https://github.com/RajThakar70/mac-dev-setup-bash/issues) first.
- For bigger changes, open a feature request so we can agree on the approach.

## Set up
```bash
git clone https://github.com/RajThakar70/mac-dev-setup-bash.git
cd mac-dev-setup-bash
tests/smoke.sh                     # lint + tests in a throwaway HOME, installs nothing
scripts/build-app --open           # build and open the app (needs Xcode)
cd MacDevSetup && xcodebuild test -scheme MacDevSetup-Package -destination 'platform=macOS'
```

## Rules
- **Never run real installs on your own Mac while testing.** Use the disposable VM: `tests/vm.sh` (needs [Tart](https://tart.run)), or `tests/vm.sh --app` for the app.
- Scripts must run on macOS's Bash 3.2. `tests/smoke.sh` runs ShellCheck when it is installed.
- Add or update a test for any logic you change, and update the notes in `knowledge/` that describe it.
- Design tokens live in `design/tokens.json`; run `scripts/sync-design-tokens` instead of editing `Theme.swift` or `Colors.xcassets`.

## Commit messages
`[TAG] short description` (under 72 characters), with TAG one of ADD, UPDATE, DELETE, FIX, REFACTOR, DOCS, TEST, CONFIG. Commits touching 3+ files get 2–3 `* ` bullet lines in the body. The release notes are built from these subjects.

## Releasing (maintainer)
See [knowledge/notes/release.md](knowledge/notes/release.md). In short: push a `vX.Y.Z` tag on `master`.
