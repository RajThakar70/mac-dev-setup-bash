---
type: design
summary: "Free releases: Sparkle updates, GitHub Releases, own Homebrew tap, open-source files"
updated: 2026-12-20
status: built
stage: S5
---
# Release, auto-update and open-source readiness (2026-12-06)

## Why
The app works but only runs from a local build. The user wants people to install it from GitHub or Homebrew, get updates without re-downloading, and find a README that explains what it does, how to build it, what is planned and where to report issues. Everything must use free services.

## Decisions (user)
- Name stays **Mac Dev Setup**.
- Free only: no Apple Developer ID, so the app is ad-hoc signed and not notarized.
- Approach A: Sparkle 2 + GitHub Releases + own Homebrew tap, one tag-triggered workflow.

## Goals
1. Pushing a tag `vX.Y.Z` builds, signs, and publishes a release with no manual steps beyond the push.
2. Installed apps find and install new versions themselves (Sparkle), and `brew upgrade` also works.
3. README rewritten for the app: features, download link, Homebrew install, first-launch steps, build locally, planned work, feature requests and issue reports.
4. Repo has what an open-source project needs: licence with the fork's copyright, contributing and security notes, issue and PR templates, no secrets in history.

## Non-goals
- Notarization, Developer ID, the main Homebrew cask repo (can be added later without redoing the pipeline).
- Delta updates, beta channel, DMG, a website.
- Code of conduct (small personal project; add if contributors appear).
- Renaming the repo.

## Anti-goals
- An update must never relaunch the app while an install is running.
- A tampered or wrongly signed update must be refused (EdDSA check).
- No secret (Sparkle private key, tap token) ever in the repo or in logs.
- The CLI (`./.dots`) and its tests must not change.

## Approaches
- **A. Sparkle 2 + GitHub Releases + own tap (picked).** Real in-app updates, free, one new dependency.
- B. Notify only (app checks GitHub's latest release, shows a banner). No dependency, but manual install each time. Fallback if A fails the VM check.
- Notarized cask in Homebrew main repo: needs the paid Developer ID; ruled out by the user.

## Design

### Version and identity
- Version comes from the tag: `CFBundleShortVersionString` = `X.Y.Z`; `CFBundleVersion` = `git rev-list --count HEAD` (always rises, which Sparkle compares). Local builds without a tag get `0.0.0` and the same count.
- Bundle id changes from `local.macdevsetup` to `io.github.rajthakar70.macdevsetup` (no installed users yet).
- First release: `v0.1.0` (pre-1.0 because real installs are only tested in the VM).

### App
- Add Sparkle 2 (current 2.x, at least 2.6.1 for the signature-bypass fix) as an SPM dependency of the app target.
- `scripts/build-app` gains `--release` (Release configuration), embeds `Sparkle.framework` in `Contents/Frameworks` (with the needed rpath), writes the version keys plus `SUFeedURL`, `SUPublicEDKey`, `SUEnableAutomaticChecks` into Info.plist, and ad-hoc signs the bundle and framework without Hardened Runtime (Hardened Runtime's library validation blocks Sparkle in ad-hoc apps).
- "Check for Updates…" item in the app menu (Sparkle's standard updater controller). Sparkle's default first-launch prompt asks whether to check automatically.
- While an install runs, the updater postpones relaunch until it finishes (Sparkle delegate), and the menu item is disabled.

### Update feed
- Feed URL: `https://github.com/RajThakar70/mac-dev-setup-bash/releases/latest/download/appcast.xml`. Each release uploads its own `appcast.xml` with one item (the newest version), so no hosting and no CI commits back to `master`.
- Each item points at that release's immutable zip and its release page for notes, with the EdDSA signature and length.

### Release workflow (`.github/workflows/release.yml`)
- Trigger: push of a tag `v*`. Runner: `macos-latest` (free for public repos).
- Steps: run the Swift tests and `tests/smoke.sh`; `scripts/build-app --release` with the tag's version; zip with `ditto -c -k --keepParent`; sign the zip with Sparkle's `sign_update` using secret `SPARKLE_ED_PRIVATE_KEY`; write `appcast.xml`; release notes from `git log <previous tag>..<tag> --pretty='- %s'` (the commit tags make these readable); `gh release create` with the zip and appcast; update the cask in the tap with the new version and sha256, pushed with secret `TAP_TOKEN`.
- If the tap secret is missing, the release still publishes and the job prints a warning.
- (My call) Only tags matching `vX.Y.Z` on `master` run the job; no pre-release tags. The release is created as a draft and published only after build, signing and upload all succeed, so `releases/latest` never points at a half-made release. The tap update runs after publishing; if it fails the job fails but the release stays.
- (My call) Checkout uses full history (`fetch-depth: 0`) for the build number, release notes and the secret scan.

### Homebrew tap
- New public repo `RajThakar70/homebrew-tap` with `Casks/mac-dev-setup.rb`: version, sha256, release zip url, `auto_updates true` (Sparkle owns updates), `depends_on macos: ">= :sonoma"`, `app "Mac Dev Setup.app"`, `zap` for the app's preferences, and a caveat explaining the one-time Open Anyway step.
- Install: `brew install --cask rajthakar70/tap/mac-dev-setup`.

### Gatekeeper
- First launch after a download shows Apple's warning; README and cask caveat show System Settings → Privacy & Security → Open Anyway, plus the `xattr -dr com.apple.quarantine` alternative for brew users.
- Updates installed by Sparkle are expected to open without that warning (to verify in the VM). An ad-hoc signature changes per build, so any privacy permissions the app was granted may be asked again after an update; note this in the README if the VM shows it.

### README
Rewritten top to bottom, upstream guide replaced by a link to the original repo (it stays in git history). Sections:
1. Name, one-line pitch, badges (tests, latest release), one app screenshot.
2. Download: latest release link, Homebrew command, first-launch steps.
3. Features: the wizard (tool tabs, product logos, info tips, macOS settings editor with per-value controls, password dialog, live log, command preview) and the CLI, each with a short description.
4. CLI quick start (today's section, kept).
5. Build locally: requirements (macOS 14+, Xcode version), `scripts/build-app`, running the tests, the VM.
6. Updates: how the app updates and how to release (short; details in `knowledge/notes/release.md`).
7. Planned: short list (retry for failed installs, port scripts to Swift, notarization) linking to issues labelled `planned`.
8. Feature requests and issues: links to the issue forms.
9. Contributing, security, credits, licence.

### Open-source files
- `LICENSE`: keep Apache 2.0 and Donne Martin's notice; add a copyright line for the fork's changes.
- `CONTRIBUTING.md` (setup, tests, commit style, VM-only installs), `SECURITY.md` (private reporting through GitHub's security advisories).
- `.github/ISSUE_TEMPLATE/` bug report and feature request forms plus `config.yml`; `.github/pull_request_template.md`.
- `.gitignore`: add `.obsidian/`, `.superpowers/`, `.claude/`. Commit `AGENTS.md` and `CLAUDE.md`.
- Secret scan of the full history (gitleaks) before the first release; fix anything found before publishing.

## User steps (cannot be automated, asked before each)
- Generate the Sparkle key pair on their Mac (stores the private key in their keychain), export it, and add it as the `SPARKLE_ED_PRIVATE_KEY` secret; the public key goes in the build script.
- Create `RajThakar70/homebrew-tap`, create a fine-grained token with write access to it, add it as `TAP_TOKEN`.
- Enable private vulnerability reporting and create the `planned` label; update the repo description.
- Push the `v0.1.0` tag.

## Constraints
- Bash 3.2-compatible scripts, Swift package layout as today, `master` branch, commit-style tags.
- Real installs only in the VM. The update path is checked in the VM: install one build, point it at a local or test feed with a newer build, confirm it updates, and confirm a wrongly signed zip is refused.
- (Agreed with approach A) This VM check is the gate. If Sparkle can't be embedded in the hand-built bundle, or ad-hoc updates fail or come back quarantined, v0.1.0 ships with approach B (notify-only banner) instead: no appcast, no Sparkle key; release workflow, tap and README stay.
- (My call) The install-running state for postponing relaunch lives where the Engine already tracks a running install; adding an observable flag there is fine as long as Engine tests pass.
- (My call) Old `local.macdevsetup` preferences on the developer's Mac are ignored, not migrated.

## Left to the builder
- Exact Sparkle version pin and how CI gets Sparkle's tools (SPM artifacts or the release tarball).
- How the VM update test serves its feed.
- Wording of README, templates and caveats.
- Whether gitleaks runs locally or as a one-off CI job.
