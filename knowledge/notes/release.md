---
type: note
summary: "Releases: workflow, Sparkle feed, keys, Homebrew tap, how to cut one"
updated: 2026-12-20
module: release
---
# Releases and updates

## How releases work

- Design: `design/2026-12-06-release-design.md`. Free only: ad-hoc signed, not notarized; Sparkle 2 + GitHub Releases + own tap `RajThakar70/homebrew-tap`.
- Feed: `https://github.com/RajThakar70/mac-dev-setup-bash/releases/latest/download/appcast.xml`. Each release uploads its own one-item `appcast.xml`, so `latest` always serves the newest. Never mark a broken release as latest.
- Version: tag `vX.Y.Z` → `CFBundleShortVersionString`; build number = `git rev-list --count HEAD` (Sparkle compares this).
- Helpers (tested in `tests/cases.sh` "release helpers"):
  - `scripts/appcast VERSION BUILD ZIP_URL LENGTH ED_SIGNATURE NOTES_URL` prints the feed.
  - `scripts/release-notes TAG` prints `- <subject>` per commit since the previous `v*` tag (all commits for the first).
  - `scripts/cask VERSION SHA256` fills `packaging/mac-dev-setup.rb.in`.
- Keys: Sparkle private key in the maintainer's login keychain (made 2026-12-06 with `generate_keys`) and the `SPARKLE_ED_PRIVATE_KEY` repo secret; public key is the default in `scripts/build-app`. Losing the private key means installed apps can't verify updates any more: back it up (`generate_keys -x`).
- Sign a zip by hand: `MacDevSetup/.build/xcode/SourcePackages/artifacts/sparkle/Sparkle/bin/sign_update <zip>` (reads the keychain).
- Workflow `.github/workflows/release.yml` (tag `v*`, `macos-latest`, full history): guard (tag is `vX.Y.Z` and on `master`) → smoke + Swift tests → `scripts/build-app --release` → zip → `sign_update --ed-key-file -` (key from secret on stdin) → appcast + notes → `gh release create --draft`, then publish as latest → cask pushed to the tap with `TAP_TOKEN` (missing token: warning, release still out; failed push: job fails, release stays).
- Reruns are safe: one release job at a time (`concurrency: release`), a leftover draft for the tag is deleted and rebuilt, a published one is never touched (create fails), and an unchanged cask skips the tap commit. `sign_update` is found under `MacDevSetup/.build` rather than a fixed path.

## Cut a release

- Cut a release: `git tag vX.Y.Z && git push origin vX.Y.Z` from an up-to-date `master`.
- The release job checks the secret against the app: `scripts/sparkle-public-key` (private key on stdin → public key) must equal `SUPublicEDKey`, else it stops before publishing.
- Release builds are universal (`arm64 x86_64`); Debug builds only the native arch.
- CI differs from this Mac: the runner has shellcheck 0.11 (local smoke skips lint if shellcheck is missing) and Xcode 26.6 (local is 27.2). Run `brew install shellcheck` before tagging; Xcode-only crashes show up only in the release job. Known 26.6 crash: passing a `@MainActor` method as a `Binding` setter (`set: set`); use `{ set($0) }`.
- Homebrew 7+ refuses casks from untrusted third-party taps: users run `brew trust --cask rajthakar70/tap/mac-dev-setup` once before `brew install` (README shows both).
