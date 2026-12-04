# Setup scripts

- `.dots` is the only entry point; `scripts/{install,shell,macos}.sh` do the work, `lib/common.sh` holds helpers.
- `--only=ITEM` (repeatable) becomes `ONLY`, newline-separated because section names contain commas. Empty means everything, so callers must skip the step when nothing is picked.
- `scripts/macos.sh` handles dry run and section choice in a guard that must stay above the first `####` box.
- `.dots` exits non-zero if any step failed.
- Tests: `tests/README.md`. Tart comes from `openai/tools/tart`; its `softnet` dependency is left untrusted in Homebrew (user's choice), so upgrading Tart needs a trust again.
- VM shared folder: copy with `cp -RX` (symlinks fail on extended attributes). `tart exec` has no terminal.
- With `SUDO_ASKPASS` set (the app), `sudo` is wrapped to add `-A` and nothing prompts up front. `SKIP_BREW_UPDATE=1` skips `brew update`.
- Shells and zsh plugins are installed by `scripts/shell.sh` only, not listed in `Brewfile` (so `brew bundle cleanup` reports them as unlisted).
- `brew` and `datastores` share `brew_update` (honours `SKIP_BREW_UPDATE`) and `brew_cleanup` (skipped when `ONLY` is set).
- Run downloaded installers with `remote_script` (never `run ... "$(curl ...)"`, which downloads even in a dry run).
- `scripts/macos.sh` sections are ordered by family (listed in its header). They share no settings keys or variables, so order only affects reading. A section that needs the coding font calls `theme_font` itself, because a section can run alone.
- Dracula: theme files live in `init/` (`Dracula.terminal`, `Dracula.iterm.json` with a `__FONT__` placeholder, `Dracula.sublime-color-scheme`). Editor settings are merged with `json_set` (needs python3). `init/Solarized*` and `.vim/colors/solarized.vim` are no longer used.
- Use [the macOS settings inventory](macos-settings.md) for section choices and [the macOS 27 review](macos-review.md) for compatibility.
