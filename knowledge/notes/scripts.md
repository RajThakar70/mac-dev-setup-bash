---
type: note
summary: "Setup scripts: .dots, item selection, updates, dotfiles, test VM"
updated: 2026-12-20
module: scripts
---
# Setup scripts

## Entry point and tests

- `.dots` is the only entry point; `scripts/{install,shell,macos}.sh` do the work, `lib/common.sh` holds helpers.
- `--only=ITEM` (repeatable) becomes `ONLY`, newline-separated because section names contain commas. Empty means everything, so callers must skip the step when nothing is picked.
- `scripts/macos.sh` handles dry run and section choice in a guard that must stay above the first `####` box.
- `.dots` exits 1 if any step failed. In the app (`SUDO_ASKPASS` set) it exits 3 (`SKIPPED` in `lib/common.sh`) when Apple updates were skipped for lack of space and nothing failed; in Terminal that skip exits 0. Only osxprep may report 3, so another tool's own 3 still counts as a failure.
- Tests: `tests/README.md`. Tart comes from `openai/tools/tart`; its `softnet` dependency is left untrusted in Homebrew (user's choice), so upgrading Tart needs a trust again.
- `tests/vm.sh` deletes stopped `dots-test-*` VMs at the start of every run (`--sweep` does only that), so killed or `KEEP=1` runs don't pile up. The OCI base image is never deleted.
- VM shared folder: copy with `cp -RX` (symlinks fail on extended attributes). `tart exec` has no terminal.

## Homebrew and shells

- With `SUDO_ASKPASS` set (the app), `sudo` is wrapped to add `-A` and nothing prompts up front. `SKIP_BREW_UPDATE=1` skips `brew update`.
- Shells and zsh plugins are installed by `scripts/shell.sh` only, not listed in `Brewfile` (so `brew bundle cleanup` reports them as unlisted).
- `brew` and `datastores` share `brew_update` (honours `SKIP_BREW_UPDATE`) and `brew_cleanup` (skipped when `ONLY` is set).
- Run downloaded installers with `remote_script` (never `run ... "$(curl ...)"`, which downloads even in a dry run).

## macOS settings and theme

- `scripts/macos.sh` sections are ordered by family (listed in its header). They share no settings keys or variables, so order only affects reading. A section that needs the coding font calls `theme_font` itself, because a section can run alone.
- `scripts/macos.sh` settings read `OSX_*` vars (see the Var column in [macOS settings](macos-settings.md)): `osx_skip OSX_X || defaults write … "${OSX_X:-today}"`. With none set, the run is unchanged. `osx_path` expands a leading `~` (screenshot folder). Var names have no digits (the catalog test matches `OSX_[A-Z_]+`).
- Dracula: theme files live in `init/` (`Dracula.terminal`); Ghostty uses its built-in Dracula theme, set with `conf_set` (key = value files). Editor settings are merged with `json_set` (needs python3).
- Use [the macOS settings inventory](macos-settings.md) for section choices and [the macOS 27 review](../reports/2026-12-04-macos-settings-review.md) for compatibility.

## Apple updates

- osxprep runs `xcode` first: Command Line Tools are installed, or updated by their own label, so a big or blocked macOS update can't hold them back. `updates` installs by label from `softwareupdate --list` (`update_labels`), never `--all`, which would include the next major macOS. On a full osxprep run, macOS updates are opt-in (`[y/N]`; `--yes` means no). A failed `--list` counts as a failure.
- `softwareupdate --install` prints `Not enough free disk space: a total of N GB is required.` and still exits 0 when space is short (seen in a VM; the same text is in the macOS 27 binary). `sw_update` looks for that line and calls `ask_skip`: a terminal `[Y/n]` prompt, a dialog in the app (`SUDO_ASKPASS` set), or yes with `--yes` (`ASSUME_YES` is exported). Answering no marks the step failed. The sizes `--list` reports add up to less than the real requirement, so the check can't happen before the run.

## Dotfiles, toolbox and CI

- bootstrap skips legacy files (`.aws/`, `.s3cfg`, `.mrjob.conf`, `.curlrc`, `.gvimrc`, `.hgignore`, `bin/bash`), the repo `.gitignore` and the local `.obsidian/` by `-path`, so nested `.vim/*/.gitignore` placeholders still create Vim folders.
- `bin/toolbox` (python3, ends the brew step, also `toolbox` in the shell via `~/bin`, now on zsh's PATH too): writes `~/.config/ai/toolbox.md` from `brew info --json=v2 --installed` (formulae installed on request, all casks; commands from `opt/<name>/bin` or cask `binary` artifacts, hidden when one matches the name). Links it per installed CLI: Claude `@~/.config/ai/toolbox.md` line in `~/.claude/CLAUDE.md`; Codex block between `<!-- toolbox:start/end -->` in `~/.codex/AGENTS.md` (no imports there); Copilot `~/.copilot/instructions/toolbox.instructions.md`. Changed files keep a `.bak`. ~2.5 KB on the dev Mac.
- CI: `.github/workflows/test.yml` runs the smoke test on push; `.github/workflows/release.yml` publishes a release on a `vX.Y.Z` tag (see `release.md`).
