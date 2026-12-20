<img src="design/icon/icon-1024.png" width="128" alt="Mac Dev Setup icon: a laptop with an orange-to-pink check mark">

# Mac Dev Setup

Set up a Mac for development in one go: a native wizard (or one command) that installs your tools, apps, fonts and shells, and applies sensible macOS settings you can tune one by one.

[![test](https://github.com/RajThakar70/mac-dev-setup-bash/actions/workflows/test.yml/badge.svg)](https://github.com/RajThakar70/mac-dev-setup-bash/actions/workflows/test.yml)
[![Latest release](https://img.shields.io/github/v/release/RajThakar70/mac-dev-setup-bash)](https://github.com/RajThakar70/mac-dev-setup-bash/releases/latest)
[![License](https://img.shields.io/badge/license-Apache%202.0-blue)](LICENSE)

![Mac Dev Setup: the macOS settings step](design/screenshots/app.png)

## Download

- **Latest build:** [Mac-Dev-Setup-X.Y.Z.zip from the latest release](https://github.com/RajThakar70/mac-dev-setup-bash/releases/latest). Unzip and move **Mac Dev Setup** to Applications.
- **Homebrew:**
  ```bash
  brew trust --cask rajthakar70/tap/mac-dev-setup   # Homebrew 7+ asks you to trust third-party taps once
  brew install --cask rajthakar70/tap/mac-dev-setup
  ```

Needs macOS 14 (Sonoma) or later, Apple Silicon or Intel.

### First launch

The app is free and open source, so it isn't notarized by Apple (that needs a paid developer account). The first time you open it, macOS blocks it:

1. Open the app once and dismiss the warning.
2. Open **System Settings → Privacy & Security**, scroll to **Security**, and click **Open Anyway** (within about an hour of the warning).
3. Confirm with your password. From then on it opens normally.

Or, from Terminal: `xattr -dr com.apple.quarantine "/Applications/Mac Dev Setup.app"`.

### Updates

The app checks for new versions and installs them itself (Mac Dev Setup → Check for Updates…). Updates are signed, and the app refuses any that don't match its key. It never restarts in the middle of an install. Homebrew users can also run `brew upgrade --cask mac-dev-setup`.

## Features

**The app**
- **Step-by-step wizard:** shells, tools, macOS settings, data stores, review, install. Nothing changes until you confirm.
- **Tools in tabs:** apps, AI tools, fonts, languages, command line, security and CTF, each with the product's own logo and a tick count.
- **Info tips:** hover the ⓘ next to any tool or setting for a plain explanation of what it is and why you'd want it.
- **macOS settings editor:** every setting starts at a sensible default and has a fitting control (Enabled/Disabled, Show/Hide, sliders, menus, folder paths). Switch a single row off to leave that setting untouched. Changes apply to this install only.
- **Command preview:** the review step shows the exact commands the install will run.
- **Try Again:** if something fails or you press Stop, one click runs only what's left.
- **Live install log** with per-item status, a native password prompt for admin steps, and dotfile backups before anything is replaced.
- **Ember dark theme.**

**The command line (`./.dots`)**
- Bootstrap dotfiles for Bash and zsh (shared aliases, functions and a Dracula prompt), Homebrew and the [Brewfile](Brewfile), Oh My Zsh with plugins, Bash 5, macOS defaults, data stores.
- `--dry-run` to see what would happen, `--only=` to pick single items.
- Dracula theme with Fira Code or JetBrains Mono for Terminal, Ghostty, VS Code and Vim.
- An AI toolbox list (`bin/toolbox`) that tells Claude Code, Codex and Copilot which CLI tools are installed.

## Command line quick start

Works on Apple Silicon and Intel Macs, with Bash or zsh.

```bash
git clone https://github.com/RajThakar70/mac-dev-setup-bash.git ~/mac-dev-setup-bash
cd ~/mac-dev-setup-bash

tests/smoke.sh                 # safe: lint + test in a throwaway HOME, installs nothing
./.dots --dry-run all          # print what would happen
./.dots all                    # bootstrap osxprep brew bash zsh osx (zsh becomes the login shell)
DEFAULT_SHELL=bash ./.dots all # same, but Bash 5 becomes the login shell
./.dots bootstrap zsh          # or pick individual steps
./.dots --only=git --only=ghostty brew    # or individual items of one step
./.dots --only=Finder --only=Screen osx  # macOS defaults by section
```

| Step | What it does |
| --- | --- |
| `bootstrap` | Copies the dotfiles into `~`. Replaced files are backed up to `~/.dotfiles-backup/<time>/`. Legacy files (`.aws/`, `.s3cfg`, `.mrjob.conf`, `.curlrc`, `.gvimrc`, `.hgignore`, `bin/bash`) and the repo's own `.gitignore` stay in the repo. |
| `osxprep` | Xcode Command Line Tools, then macOS updates (opt-in). |
| `brew` | Installs Homebrew and everything in [`Brewfile`](Brewfile) via `brew bundle`. Edit the Brewfile to choose packages. Shells are left to the `bash` and `zsh` steps. Then runs [`bin/toolbox`](bin/toolbox), which lists what Homebrew installed for AI tools (Claude Code, Codex, Copilot CLI); run `toolbox` again after installing things by hand. |
| `bash` | Homebrew's Bash 5 + `bash-completion@2`, added to `/etc/shells`. |
| `zsh` | Oh My Zsh + zsh-completions, zsh-autosuggestions, zsh-syntax-highlighting. |
| `osx` | Opinionated macOS settings, including Screen, Spotlight, Time Machine, Activity Monitor, Input, Finder and Dock, plus the Dracula theme with Fira Code (or JetBrains Mono) in Terminal, Ghostty, VS Code and Vim. See the [numbered settings](knowledge/notes/macos-settings.md) and [macOS 27 review](knowledge/reports/2026-12-04-macos-settings-review.md). |
| `datastores` | MySQL, PostgreSQL, Redis, MongoDB (not part of `all`). With `--only`, old versions aren't cleaned up. |

Item names for `--only` are listed at the top of the files in [`scripts/`](scripts). `--only` takes one step at a time; with `bash` or `zsh` it still sets the `DEFAULT_SHELL` login shell.

Shell files: `.exports`, `.aliases` and `.functions` are shared by both shells.
Bash uses `.bash_profile` / `.bashrc` / `.bash_prompt`; zsh uses `.zprofile` /
`.zshrc` / `.zsh_prompt` (the same Dracula prompt). Put machine-specific
settings in `~/.extra` (both shells) or `~/.zshrc.local`.

Testing: `tests/smoke.sh` runs locally on macOS or Linux. The GitHub Actions
workflow in `.github/workflows/test.yml` runs it, then does a real install on a
fresh macOS runner (run it manually with "full" checked to install the whole Brewfile).

## Build locally

Needs macOS 14+ and Xcode 16 or later (Swift 6).

```bash
git clone https://github.com/RajThakar70/mac-dev-setup-bash.git
cd mac-dev-setup-bash
scripts/build-app --open        # builds MacDevSetup/.build/Mac Dev Setup.app and opens it
tests/smoke.sh                  # shell lint + tests in a throwaway HOME, installs nothing
cd MacDevSetup && xcodebuild test -scheme MacDevSetup-Package -destination 'platform=macOS'
```

`scripts/build-app --release` builds the Release configuration; `VERSION=1.2.3` sets the version shown in the app.

**Try a real install safely:** never test installs on your own Mac. `tests/vm.sh` runs the setup in a disposable macOS VM ([Tart](https://tart.run), Apple Silicon): `tests/vm.sh --app` opens the app inside it. See [tests/README.md](tests/README.md).

Releases are built by GitHub Actions when a `vX.Y.Z` tag is pushed; see [knowledge/notes/release.md](knowledge/notes/release.md).

## Planned

- Port the setup scripts to Swift.
- Notarized builds (needs an Apple Developer ID).

Follow progress and vote on [planned issues](https://github.com/RajThakar70/mac-dev-setup-bash/issues?q=is%3Aissue+is%3Aopen+label%3Aplanned).

## Feature requests and issues

- [Request a feature](https://github.com/RajThakar70/mac-dev-setup-bash/issues/new?template=feature_request.yml): a tool, setting or app feature you'd like.
- [Report a bug](https://github.com/RajThakar70/mac-dev-setup-bash/issues/new?template=bug_report.yml): include your macOS and app version and the install log.
- Security problems: report privately, see [SECURITY.md](SECURITY.md).

## Contributing

Pull requests are welcome. See [CONTRIBUTING.md](CONTRIBUTING.md) for setup, tests and commit style.

## Credits

Forked from [donnemartin/dev-setup](https://github.com/donnemartin/dev-setup); its original, longer guide lives there. Product logos and other third-party assets are listed in [CREDITS.md](CREDITS.md). Updates by [Sparkle](https://sparkle-project.org).

## License

Apache License 2.0. Original work © 2015 Donne Martin; changes in this fork and the app © 2026 Raj Thakar. See [LICENSE](LICENSE).
