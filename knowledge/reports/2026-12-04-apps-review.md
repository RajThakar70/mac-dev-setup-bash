---
type: report
summary: "Everything the setup installs, with the keep or remove decisions"
updated: 2026-12-20
date: 2026-12-04
---
# Apps and tools review

Everything the setup installs or copies, except macOS settings (see [macos-review.md](2026-12-04-macos-settings-review.md)). Rosetta 2, Sublime Text, Lua and Heroku CLI are already gone.

**Status:** all sections reviewed and applied on 2026-12-04. Ghostty replaced iTerm2 (faster, plain-text config; iTerm2 only wins on tmux -CC and scripting).

**How to review:** write keep, remove, or a change in the last column.

**Legend:**
- **Installed by**: the file and the `.dots` step. `Brewfile` items install with `.dots brew`.
- **In app?**: **on** = offered and ticked by default; **off** = offered, unticked; **no** = not offered in the app (CLI only).
- **Remove?** in Notes marks a likely candidate, with the reason.
- Versions were checked with `brew info` on 2026-12-04. Every package below still exists in Homebrew unless Notes says otherwise.

## 1. Prepare (2026-12-04)

| Item | What it is | Installed by | In app? | Notes | Your decision |
| --- | --- | --- | --- | --- | --- |
| Copy dotfiles | Copies this repo's dotfiles into `~`, backing up replaced files. | `.dots` bootstrap | on | Details in section 8. | |
| Command Line Tools | Apple's compilers and `git`; Homebrew needs them. | `scripts/install.sh` osxprep (`xcode`) | on | Required. | |
| macOS updates | Installs updates for the current major macOS only. | `scripts/install.sh` osxprep (`updates`) | off | Opt-in since today. | |
| Homebrew | The package manager everything else uses. | `lib/common.sh` `ensure_homebrew`, from `raw.githubusercontent.com/Homebrew/install` | no | Installed automatically by any step that needs it. Required. | |

## 2. Shell

| Item | What it is | Installed by | In app? | Notes | Your decision |
| --- | --- | --- | --- | --- | --- |
| zsh (Apple's `/bin/zsh`) | The default macOS shell, set as login shell. | `scripts/shell.sh` zsh | on | Nothing installed; just registered. | |
| Oh My Zsh | Zsh framework; `.zshrc` loads plugins git, gh, brew, macos, docker, python. | `scripts/shell.sh` zsh, from `raw.githubusercontent.com/ohmyzsh` | on | Prompt comes from `.zsh_prompt`, not an Oh My Zsh theme. | |
| zsh-completions | Extra completion definitions for zsh. | `scripts/shell.sh` zsh (`brew install`) | on | | |
| zsh-autosuggestions | Suggests commands from history as you type. | `scripts/shell.sh` zsh (`brew install`) | on | | |
| zsh-syntax-highlighting | Colours commands as you type. | `scripts/shell.sh` zsh (`brew install`) | on | | |
| bash 5.3 | Homebrew's Bash, newer than Apple's 3.2. | `scripts/shell.sh` bash (`brew install`) | off | Only if you pick Bash as your shell. | |
| bash-completion@2 | Tab completion for Bash 4.2+. | `scripts/shell.sh` bash (`brew install`) | off (with Bash) | Removes old `bash-completion` v1 if present. | |

## 3. Languages and runtimes

| Item       | What it is                      | Installed by               | In app? | Notes                                                           | Your decision |
| ---------- | ------------------------------- | -------------------------- | ------- | --------------------------------------------------------------- | ------------- |
| python     | Latest Python 3 (now 3.15).     | `Brewfile`                 | on      | macOS also ships `python3` with the Command Line Tools (older). |               |
| node       | JavaScript runtime.             | `Brewfile` (commented out) | off     |                                                                 |               |
| rbenv      | Ruby version manager.           | `Brewfile` (commented out) | no      |                                                                 |               |
| ruby-build | Builds Ruby versions for rbenv. | `Brewfile` (commented out) | no      | Only useful with rbenv.                                         |               |
| php        | PHP interpreter.                | `Brewfile` (commented out) | no      | **Remove?** Unused by anything here.                            | Remove        |

## 4. Dev tools and CLIs

### GNU tools

| Item | What it is | Installed by | In app? | Notes | Your decision |
| --- | --- | --- | --- | --- | --- |
| coreutils | GNU `ls`, `cp`, `date` and more, `g`-prefixed. | `Brewfile` | on (GNU tools) | | |
| moreutils | Extra tools: `sponge`, `ts`, `vipe`. | `Brewfile` | on (GNU tools) | | |
| findutils | GNU `find`, `xargs`, `locate` (`gfind`...). | `Brewfile` | on (GNU tools) | | |
| gnu-sed | GNU `sed` (`gsed`). | `Brewfile` | on (GNU tools) | | |
| grep | GNU `grep` (`ggrep`). | `Brewfile` | on (GNU tools) | | |
| wget | Downloads files from the web. | `Brewfile` | on (GNU tools) | Overlaps macOS `curl`; `.wgetrc` is copied for it. | |

### Newer versions of macOS tools

| Item | What it is | Installed by | In app? | Notes | Your decision |
| --- | --- | --- | --- | --- | --- |
| vim | Vim 9.2, newer than macOS's. | `Brewfile` | on | Dracula theme target (section 6). | |
| openssh | Newer `ssh` than macOS's. | `Brewfile` | on (Utilities) | **Remove?** macOS's OpenSSH is current and works with the Keychain; Homebrew's doesn't use the Keychain. | |
| screen | Terminal multiplexer. | `Brewfile` | on (Utilities) | **Remove?** Old; tmux is the usual choice now. `.screenrc` is copied for it. | |

### Git and GitHub

| Item | What it is | Installed by | In app? | Notes | Your decision |
| --- | --- | --- | --- | --- | --- |
| git | Newer Git than Apple's. | `Brewfile` | on (Git) | | |
| git-lfs | Large file storage for Git. | `Brewfile` | on (Git) | | |
| git-flow-next | git-flow branching commands. | `Brewfile` | on (Git) | Replaced the archived git-flow. Only useful if you use git-flow. | |
| git-extras | Extra git commands (`git summary`, `git undo`...). | `Brewfile` | on (Git) | | |
| gh | GitHub's official CLI. | `Brewfile` | on | | |

### Containers

| Item | What it is | Installed by | In app? | Notes | Your decision |
| --- | --- | --- | --- | --- | --- |
| docker | Docker CLI and completions. | `Brewfile` | on | Needs a runtime: Colima, Docker Desktop or OrbStack. | |
| colima | Light Docker runtime in a VM. | `Brewfile` | on | Overlaps Docker Desktop and OrbStack; pick one. | |

### Other utilities

| Item | What it is | Installed by | In app? | Notes | Your decision |
| --- | --- | --- | --- | --- | --- |
| shellcheck | Lints shell scripts. | `Brewfile` | on | Lints this repo. | |
| imagemagick | Converts and edits images. | `Brewfile` | on | Large, many dependencies. macOS `sips` covers simple resizing. | |
| ack | grep-like code search. | `Brewfile` | on (Utilities) | **Remove?** Replaced by ripgrep (`rg`) for most people. | |
| dark-mode | Toggles macOS dark mode from the command line. | `Brewfile` | on (Utilities) | **Remove?** Duplicates a built-in: `osascript -e 'tell app "System Events" to tell appearance preferences to set dark mode to not dark mode'`. | |
| lynx | Text web browser. | `Brewfile` | on (Utilities) | **Remove?** Rarely needed. | |
| p7zip | 7-Zip archiver (`7z`). | `Brewfile` | on (Utilities) | **Remove?** p7zip is unmaintained; the `sevenzip` formula is the official 7-Zip. | |
| pigz | Parallel gzip. | `Brewfile` | on (Utilities) | | |
| qpdf | Inspects and transforms PDFs. | `Brewfile` | on (Utilities) | Used by the `mergepdf` alias. | |
| libxml2 | XML library. | `Brewfile` | on (Utilities) | Keg-only; for building lxml. **Remove?** lxml wheels bundle it now. | |
| libxslt | XSLT library. | `Brewfile` | on (Utilities) | Same as libxml2. | |

### Security and CTF set (one tile in the app)

| Item | What it is | Installed by | In app? | Notes | Your decision |
| --- | --- | --- | --- | --- | --- |
| binutils | GNU binary tools (`objdump`, `readelf`). | `Brewfile` | on (Security set) | Keg-only. | |
| binwalk | Finds files embedded in firmware images. | `Brewfile` | on (Security set) | | |
| cifer | Classical cipher cracking. | `Brewfile` | on (Security set) | **Remove?** Old (1.2.0), niche. | |
| dex2jar | Converts Android `.dex` to Java `.class`. | `Brewfile` | on (Security set) | | |
| dns2tcp | TCP over DNS tunnel. | `Brewfile` | on (Security set) | **Remove?** Unmaintained (0.5.2). | |
| fcrackzip | Zip password cracker. | `Brewfile` | on (Security set) | **Remove?** Unmaintained (1.0); john covers zip. | |
| foremost | Recovers files from disk images. | `Brewfile` | on (Security set) | | |
| hydra | Network login cracker. | `Brewfile` | on (Security set) | | |
| john | John the Ripper password cracker. | `Brewfile` | on (Security set) | `john-jumbo` is the version with many more formats. | |
| knock | Port-knocking server and client. | `Brewfile` | on (Security set) | **Remove?** Niche. | |
| netpbm | Image format converters. | `Brewfile` | on (Security set) | Overlaps imagemagick. | |
| nmap | Network port scanner. | `Brewfile` | on (Security set) | | |
| pngcheck | Checks PNG files. | `Brewfile` | on (Security set) | | |
| socat | Relays data between sockets. | `Brewfile` | on (Security set) | | |
| sqlmap | SQL injection testing. | `Brewfile` | on (Security set) | | |
| tcpflow | Captures TCP streams to files. | `Brewfile` | on (Security set) | | |
| tcpreplay | Replays captured packets. | `Brewfile` | on (Security set) | | |
| ucspi-tcp | `tcpserver`/`tcpclient` tools. | `Brewfile` | on (Security set) | **Remove?** From 2000 (0.88); socat covers it. | |
| xpdf | PDF viewer and `pdftotext`. | `Brewfile` | on (Security set) | Preview covers viewing. | |
| xz | xz compression. | `Brewfile` | on (Security set) | Also pulled in as a dependency by others. | |

### Commented out in the Brewfile (installed only if picked with `--only=`)

| Item                               | What it is                                                 | Installed by | In app? | Notes                                                                                     | Your decision                         |
| ---------------------------------- | ---------------------------------------------------------- | ------------ | ------- | ----------------------------------------------------------------------------------------- | ------------------------------------- |
| sfnt2woff, sfnt2woff-zopfli, woff2 | Web font converters (with `tap "bramstein/webfonttools"`). | `Brewfile`   | no      | **Remove?** The sfnt2woff ones need the tap (not checked); woff2 is in core.              | Remove                                |
| aircrack-ng                        | Wi-Fi security tools.                                      | `Brewfile`   | no      |                                                                                           |                                       |
| bfg                                | Removes big files or secrets from Git history.             | `Brewfile`   | no      | `git filter-repo` is the newer choice.                                                    |                                       |
| exiv2                              | Reads and edits photo metadata.                            | `Brewfile`   | no      |                                                                                           | Remove                                |
| pv                                 | Shows progress of data through a pipe.                     | `Brewfile`   | no      |                                                                                           |                                       |
| rename                             | Perl rename tool.                                          | `Brewfile`   | no      |                                                                                           | Remove                                |
| rhino                              | JavaScript engine in Java.                                 | `Brewfile`   | no      | **Remove?** Obsolete; Node covers it.                                                     | Remove                                |
| speedtest-cli                      | Internet speed test.                                       | `Brewfile`   | no      | **Remove?** Deprecated in Homebrew (unmaintained). macOS has `networkQuality`.            | Remove                                |
| tree                               | Shows folders as a tree.                                   | `Brewfile`   | no      | The `tre` function in `.functions` needs it, but it's off, so `tre` fails out of the box. |                                       |
| zopfli                             | Better gzip compression.                                   | `Brewfile`   | no      |                                                                                           |                                       |
| pkg-config                         | Build tool helper.                                         | `Brewfile`   | no      | Now an alias of `pkgconf`; rename the line.                                               | okay                                  |
| libffi                             | Foreign function library.                                  | `Brewfile`   | no      | **Remove?** Keg-only; pulled in when needed.                                              | Remove                                |
| pandoc                             | Converts between document formats.                         | `Brewfile`   | no      |                                                                                           | Remove or replace with latest command |

## 5. Apps (casks)

| Item               | What it is                           | Installed by               | In app?                 | Notes                                                                | Your decision                                            |
| ------------------ | ------------------------------------ | -------------------------- | ----------------------- | -------------------------------------------------------------------- | -------------------------------------------------------- |
| iterm2             | Terminal app.                        | `Brewfile`                 | on                      | Dracula target. Overlaps Terminal. Updates itself.                   |                                                          |
| visual-studio-code | Code editor.                         | `Brewfile`                 | on                      | Dracula target. Updates itself.                                      |                                                          |
| syntax-highlight   | Quick Look previews for source code. | `Brewfile`                 | on (Quick Look plugins) |                                                                      | which othere plugin are available, shall we install all? |
| suspicious-package | Inspects `.pkg` installers.          | `Brewfile`                 | on (Quick Look plugins) |                                                                      | Remove                                                   |
| docker-desktop     | Docker's desktop app and runtime.    | `Brewfile` (commented out) | off                     | Paid for companies over 250 people or $10M revenue. Overlaps Colima. |                                                          |
| orbstack           | Fast Docker and Linux VM app.        | `Brewfile` (commented out) | no                      | Paid for commercial use. Overlaps Colima.                            | Remove                                                   |
| utm                | VM app for Apple Silicon.            | `Brewfile` (commented out) | no                      |                                                                      | Remove and use tart I guess or UTM is better?            |
| virtualbox         | VM app.                              | `Brewfile` (commented out) | no                      | **Remove?** Limited on Apple Silicon; UTM is the usual choice.       | Remove                                                   |
| vagrant            | Scripted dev VMs.                    | `Brewfile` (commented out) | no                      | **Remove?** Mostly used with VirtualBox.                             | Remove                                                   |
| xquartz            | X11 window system.                   | `Brewfile` (commented out) | no                      | **Remove?** Only for old X11 apps.                                   | Remove                                                   |
| google-chrome      | Web browser.                         | `Brewfile` (commented out) | off                     | Its macOS settings are a separate (off) section.                     |                                                          |
| slack              | Team chat.                           | `Brewfile` (commented out) | no                      |                                                                      |                                                          |
| dropbox            | Cloud file sync.                     | `Brewfile` (commented out) | no                      |                                                                      | Remove                                                   |
| 1password          | Password manager.                    | `Brewfile` (commented out) | no                      | Paid.                                                                |                                                          |
| mactex             | Full TeX distribution.               | `Brewfile` (commented out) | no                      | About 6 GB.                                                          | Remove                                                   |

## 6. Fonts and theme

| Item | What it is | Installed by | In app? | Notes | Your decision |
| --- | --- | --- | --- | --- | --- |
| font-fira-code | Coding font with ligatures. | `Brewfile` | on | First choice for the theme. | |
| font-jetbrains-mono | Coding font. | `Brewfile` (commented out) | off | Used when Fira Code isn't installed. | |
| Dracula for Terminal | Imports `init/Dracula.terminal` and makes it default. | `scripts/macos.sh` (`Terminal & iTerm 2`), `.dots osx` | on | | |
| Dracula for iTerm2 | Dynamic profile from `init/Dracula.iterm.json`. | `scripts/macos.sh` (`Terminal & iTerm 2`), `.dots osx` | on | | |
| Dracula for VS Code | Marketplace extension `dracula-theme.theme-dracula`, plus theme and font settings. | `scripts/macos.sh` (`Editors`), `.dots osx` | on | Only if VS Code is installed. | |
| Dracula for Vim | Clones `github.com/dracula/vim` into `~/.vim/pack/themes/start/`. | `scripts/macos.sh` (`Editors`), `.dots osx` | on | | |

## 7. Data stores

| Item | What it is | Installed by | In app? | Notes | Your decision |
| --- | --- | --- | --- | --- | --- |
| postgresql@17 | PostgreSQL 17 database. | `scripts/install.sh` datastores | off | PostgreSQL 18 (`postgresql@18`) is out. Keg-only. | |
| mysql | MySQL database. | `scripts/install.sh` datastores | off | | |
| mysqlworkbench | MySQL GUI (cask). | `scripts/install.sh` datastores, with mysql | off (with MySQL) | Always installed with MySQL; can't pick it alone. | |
| redis | Redis key-value store. | `scripts/install.sh` datastores | off | License changed in 2024 (now AGPL option); `valkey` is the open fork. | |
| mongodb-community | MongoDB database (from `tap mongodb/brew`). | `scripts/install.sh` datastores | off | Tap formula, not checked with `brew info`. SSPL licence. | |
| Elasticsearch | (Not installed.) | comment only | no | Removed from Homebrew; script says use Docker. | |

## 8. Dotfiles (copied by `.dots bootstrap`)

| Item                                       | What it is                                                | Installed by                        | In app?            | Notes                                                                                                        | Your decision               |
| ------------------------------------------ | --------------------------------------------------------- | ----------------------------------- | ------------------ | ------------------------------------------------------------------------------------------------------------ | --------------------------- |
| `.bash_profile`, `.bashrc`, `.bash_prompt` | Bash startup files and prompt.                            | `.dots` bootstrap                   | on (Copy dotfiles) |                                                                                                              |                             |
| `.zshrc`, `.zprofile`, `.zsh_prompt`       | Zsh startup files and prompt.                             | `.dots` bootstrap                   | on                 |                                                                                                              |                             |
| `.aliases`, `.functions`, `.exports`       | Shared aliases, functions, environment.                   | `.dots` bootstrap                   | on                 |                                                                                                              |                             |
| `.inputrc`                                 | Readline settings (case-insensitive completion).          | `.dots` bootstrap                   | on                 |                                                                                                              |                             |
| `.vimrc`, `.gvimrc`, `.vim/`               | Vim settings, JSON syntax file, backup/swap/undo folders. | `.dots` bootstrap                   | on                 | `.gvimrc` is for MacVim, which isn't installed.                                                              | Exclude it gvimrc           |
| `.gitconfig`, `.gitattributes`             | Git settings.                                             | `.dots` bootstrap                   | on                 | Not opened for this review. `.gitattributes` in `~` only works if `.gitconfig` points to it.                 | Ideally we should keep it.  |
| `.gitignore`                               | This repo's own ignore file.                              | `.dots` bootstrap                   | on                 | **Remove?** It lands in `~/.gitignore`; only useful if `.gitconfig` uses it as the global ignore file.       | Exclude it                  |
| `.hgignore`                                | Mercurial ignore file.                                    | `.dots` bootstrap                   | on                 | **Remove?** Mercurial isn't installed.                                                                       | Exclude it                  |
| `.curlrc`                                  | curl defaults.                                            | `.dots` bootstrap                   | on                 | **Remove?** Makes curl pretend to be Internet Explorer 9; some sites block that.                             | Exclude it                  |
| `.wgetrc`                                  | wget defaults.                                            | `.dots` bootstrap                   | on                 |                                                                                                              |                             |
| `.screenrc`                                | GNU screen settings.                                      | `.dots` bootstrap                   | on                 | Goes with `screen`.                                                                                          |                             |
| `.editorconfig`                            | Editor indentation defaults (tabs).                       | `.dots` bootstrap                   | on                 | A file in `~` applies to every project without its own.                                                      |                             |
| `.gdbinit`                                 | gdb uses Intel syntax.                                    | `.dots` bootstrap                   | on                 | **Remove?** gdb doesn't run on Apple Silicon; lldb is the debugger.                                          | what is it, do we need it ? |
| `.hushlogin`                               | Hides the "Last login" line.                              | `.dots` bootstrap                   | on                 |                                                                                                              |                             |
| `.aws/`, `.s3cfg`, `.mrjob.conf`           | AWS, s3cmd and mrjob config templates.                    | `.dots` bootstrap (only if missing) | on                 | **Remove?** Templates with placeholder keys; s3cmd and mrjob aren't installed. Not opened.                   | Exclude it                  |
| `bin/httpcompression`                      | Script that checks a URL's HTTP compression.              | `.dots` bootstrap                   | on                 |                                                                                                              |                             |
| `bin/bash`                                 | Symlink to `/usr/local/opt/bash/bin/bash`.                | `.dots` bootstrap                   | on                 | **Remove?** Intel Homebrew path; broken on Apple Silicon (`/opt/homebrew`).                                  | Exclude it                  |
| `.obsidian/`                               | Obsidian vault settings (untracked).                      | `.dots` bootstrap                   | on                 | **Bug:** bootstrap copies every file not excluded, so this local folder lands in `~/.obsidian/`. Exclude it. | Exclude it                  |

## 9. Answers to your questions

| Item                    | Answer                                                                                                                                                                                                                                                                     | Suggested                  | Your decision                   |
| ----------------------- | -------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------- | -------------------------- | ------------------------------- |
| `.gdbinit`              | Settings for the `gdb` debugger (shows Intel assembly). gdb isn't installed and doesn't run on Apple Silicon Macs; Xcode's `lldb` is the debugger now.                                                                                                                     | Exclude it                 | Okay                            |
| More Quick Look plugins | Still maintained, new API: `qlmarkdown` (rendered Markdown), `quicklook-video` (video thumbnails and previews), `apparency` (inspect app bundles; an app with a Quick Look extension). `qlstephen` and `glance-chamburr` are disabled in Homebrew. No need to install all. | Add `qlmarkdown`           | include new API extentions, all |
| UTM or Tart             | `tart` (formula) runs macOS and Linux VMs from the command line using Apple's virtualization; `tests/vm.sh` already uses it. UTM is a GUI app and also runs Windows and Intel VMs (slowly, through emulation).                                                             | Add `tart`, off by default |                                 |
| pandoc                  | Removed as you decided. It isn't outdated (3.14 is current), so there's no newer replacement; add it back if you convert documents.                                                                                                                                        | Removed                    |                                 |

## 10. Proposed additions

Checked with `brew info` on 2026-12-04; all exist and none are deprecated unless Notes says so. **Suggested**: on = add and tick in the app, off = add but untick, skip = don't add.

### AI coding CLIs

| Item               | What it is                                                       | Homebrew                  | Suggested | Notes                                                                                                          | Your decision       |
| ------------------ | ---------------------------------------------------------------- | ------------------------- | --------- | -------------------------------------------------------------------------------------------------------------- | ------------------- |
| Claude Code        | Anthropic's coding agent for the terminal.                       | cask `claude-code`        | on        | Needs a Claude plan or API key. Updates itself.                                                                |                     |
| Codex CLI          | OpenAI's coding agent for the terminal.                          | cask `codex`              | on        | Needs a ChatGPT plan or API key.                                                                               |                     |
| GitHub Copilot CLI | Copilot's coding agent for the terminal.                         | cask `copilot-cli`        | off       | Needs a Copilot plan. Replaces the old `gh copilot` extension.                                                 |                     |
| Antigravity CLI    | Google's agent CLI (Gemini models).                              | cask `antigravity-cli`    | off       | Replaces `gemini-cli`, which Homebrew deprecated (unsupported) on 2026-06-18. Free tier with a Google account. |                     |
| Cursor CLI         | Cursor's agent for the terminal.                                 | cask `cursor-cli`         | skip      | Only useful with a Cursor plan.                                                                                | ignore              |
| OpenCode           | Open-source coding agent; works with any model, local ones too.  | formula `opencode`        | off       |                                                                                                                |                     |
| Aider              | Open-source pair-programming agent.                              | formula `aider`           | skip      | Older style; OpenCode covers the open-source slot.                                                             | ignore              |
| Goose              | Block's open-source agent.                                       | formula `block-goose-cli` | skip      | Note: the formula named `goose` is a different tool (database migrations).                                     | ignore              |
| Qwen Code          | Alibaba's agent CLI (Qwen models).                               | formula `qwen-code`       | skip      |                                                                                                                | Keep but off in app |
| llm                | One CLI for many model providers and local models, with plugins. | formula `llm`             | off       | Handy for scripting prompts in shell pipelines.                                                                | Keep but off in app |

### Local models

| Item             | What it is                                                | Homebrew                                                                 | Suggested | Notes                                               | Your decision                                                      |
| ---------------- | --------------------------------------------------------- | ------------------------------------------------------------------------ | --------- | --------------------------------------------------- | ------------------------------------------------------------------ |
| Ollama           | Runs open models locally (CLI and server).                | cask `ollama-app` (menu bar app plus CLI) or formula `ollama` (CLI only) | off       | Pick one, not both. The app version updates itself. |                                                                    |
| LM Studio        | GUI to download and run local models; also serves an API. | cask `lm-studio`                                                         | skip      | Overlaps Ollama. Free.                              | keep but off in app                                                |
| Jan              | Offline chat app for local models.                        | cask `jan`                                                               | skip      | Overlaps LM Studio. `msty` is discontinued.         | Ignore                                                             |
| llama.cpp        | The inference engine under many local tools.              | formula `llama.cpp`                                                      | skip      | For power users; Ollama covers most uses.           | Keep, also assuming that it will work with ollama, in app keep off |
| mlx-lm           | Apple's MLX runner for models on Apple Silicon.           | formula `mlx-lm`                                                         | skip      | Fastest on Apple Silicon; for experiments.          | Keep                                                               |
| Hugging Face CLI | Downloads models and datasets from huggingface.co.        | formula `hf`                                                             | skip      |                                                     | Keep                                                               |

### AI apps

| Item                         | What it is                                          | Homebrew                                          | Suggested | Notes                                                                                                              | Your decision        |
| ---------------------------- | --------------------------------------------------- | ------------------------------------------------- | --------- | ------------------------------------------------------------------------------------------------------------------ | -------------------- |
| Claude Desktop               | Anthropic's Claude app (chat, Claude Code, Cowork). | cask `claude`                                     | on        | Updates itself.                                                                                                    | ok                   |
| ChatGPT                      | OpenAI's desktop app.                               | cask `chatgpt`                                    | off       | The separate Codex desktop app (`codex-app`) was discontinued on 2026-07-12; Homebrew points to `chatgpt` instead. | keep it on           |
| Cursor                       | AI code editor (VS Code fork).                      | cask `cursor`                                     | skip      | Overlaps VS Code; paid for heavy use.                                                                              | keep, but off in app |
| Devin Desktop (was Windsurf) | Agentic code editor.                                | cask `devin-desktop` (`windsurf` now points here) | skip      | Overlaps VS Code and Cursor.                                                                                       | Ignore               |
| Zed                          | Fast native editor with AI agents built in.         | cask `zed`                                        | skip      | Overlaps VS Code.                                                                                                  | Ignore               |
| Kiro                         | Amazon's agent IDE (spec-driven).                   | cask `kiro`                                       | skip      |                                                                                                                    | Keep, but off in App |
| Antigravity                  | Google's agent IDE.                                 | cask `antigravity`                                | skip      |                                                                                                                    | Keep, but off in App |
| GitHub Copilot for Xcode     | Copilot inside Xcode.                               | cask `github-copilot-for-xcode`                   | skip      | Xcode 26 has its own AI assistant (ChatGPT and Claude).                                                            | Ignore               |
| Superwhisper                 | Dictation with AI cleanup.                          | cask `superwhisper`                               | skip      | Paid; macOS has built-in dictation.                                                                                | Ignore               |

### Productivity and terminals

| Item     | What it is                                               | Homebrew        | Suggested | Notes                                              | Your decision                                         |
| -------- | -------------------------------------------------------- | --------------- | --------- | -------------------------------------------------- | ----------------------------------------------------- |
| Obsidian | Markdown notes on a local folder.                        | cask `obsidian` | on        | You already use a vault.                           |                                                       |
| Raycast  | Launcher, clipboard history, window tiling; optional AI. | cask `raycast`  | off       | Replaces Spotlight for many; AI features are paid. | ignore                                                |
| Ghostty  | Fast native terminal.                                    | cask `ghostty`  | off       | Overlaps iTerm2; would need its own Dracula setup. | which one is good, iterm2 or this ? keep the best one |
| Warp     | Terminal with built-in AI agents.                        | cask `warp`     | skip      | Needs an account; overlaps iTerm2.                 | can keep it with default app off                      |

### Runtimes the AI tools use All looks good, include it

| Item | What it is | Homebrew | Suggested | Notes | Your decision |
| --- | --- | --- | --- | --- | --- |
| node | JavaScript runtime. | formula `node` (already in Brewfile, off) | on | Many MCP servers and some agent CLIs run via `npx`. | |
| uv | Fast Python package and tool manager (`uvx`). | formula `uv` | on | Many MCP servers run via `uvx`; replaces pip and pipx for tools. | |
| mise | Manages versions of node, python and more per project. | formula `mise` | skip | Only if you need several versions. | |

### Modern CLI basics (replace older tools in section 4) - all looks good, let's have it.

| Item | What it is | Homebrew | Suggested | Notes | Your decision |
| --- | --- | --- | --- | --- | --- |
| ripgrep | Very fast code search (`rg`). | formula `ripgrep` | on | Replaces `ack`; AI agents use it too. | |
| fd | Simple fast `find` (`fd`). | formula `fd` | on | | |
| fzf | Fuzzy finder for files and history (Ctrl-R). | formula `fzf` | on | Needs one line in `.zshrc`/`.bashrc`. | |
| jq | JSON processor. | formula `jq` | on | Used by many scripts. | |
| bat | `cat` with syntax highlighting. | formula `bat` | off | Has a Dracula theme. | |
| eza | Modern `ls`. | formula `eza` | off | | |
| zoxide | Smarter `cd` that learns folders. | formula `zoxide` | off | Needs one line in the shell config. | |
| tmux | Terminal multiplexer. | formula `tmux` | off | Replaces `screen`. | |
| git-delta | Nicer `git diff` output. | formula `git-delta` | off | Needs `.gitconfig` lines. | |
| lazygit | Terminal UI for git. | formula `lazygit` | off | | |
| btop | Resource monitor. | formula `btop` | off | Overlaps Activity Monitor. | |
| yq | YAML/TOML processor. | formula `yq` | skip | | |
| direnv | Loads per-folder environment variables. | formula `direnv` | skip | | |
| sevenzip | Official 7-Zip (`7zz`). | formula `sevenzip` | off | Replaces unmaintained `p7zip`. | |
| tree | Folder tree. | formula `tree` (already in Brewfile, commented out) | on | The `tre` function needs it. | |

Sources for current AI tools: [amux comparison](https://amux.io/blog/best-terminal-ai-coding-agents-2026/), [OpenAgents December 2026 ranking](https://openagents.org/blog/posts/2026-12-01-best-local-ai-agents-december-2026), [awesome-cli-coding-agents](https://github.com/bradagi/awesome-cli-coding-agents), [Bundl Mac guide](https://bundl.run/guides/ai-code-assistants); availability from `brew info`.
