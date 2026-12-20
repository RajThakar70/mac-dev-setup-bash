# Brewfile: everything `.dots brew` installs, in one declarative list.
#
#   brew bundle --file=Brewfile          # install / update everything below
#   brew bundle check --file=Brewfile    # exit 0 if everything is installed
#   brew bundle cleanup --file=Brewfile  # list things installed but not listed here
#
# Shells and zsh plugins are not listed: scripts/shell.sh installs them.
#
# Lines that are commented out were turned off on purpose; uncomment to enable.
# Packages that no longer exist in Homebrew are noted at the bottom.

###############################################################################
# GNU tools (the BSD versions that ship with macOS are older / different)     #
###############################################################################

brew "coreutils"  # g-prefixed; add $(brew --prefix coreutils)/libexec/gnubin to PATH for plain names
brew "moreutils"  # sponge, ts, vipe, ...
brew "findutils"  # gfind, gxargs, glocate
brew "gnu-sed"    # gsed
brew "grep"       # ggrep
brew "wget"

###############################################################################
# Languages                                                                   #
###############################################################################

brew "python"     # latest Python 3 (python3 / pip3)
brew "node"       # many MCP servers and agent CLIs run via npx
brew "uv"         # fast Python package and tool manager (uvx)
# brew "mise"     # per-project versions of Node, Python, Ruby, ...; .zshrc/.bash_profile turn it on when installed
# brew "rbenv"
# brew "ruby-build"

###############################################################################
# Newer versions of tools that ship with macOS                                #
###############################################################################

brew "vim"
brew "openssh"
brew "screen"

###############################################################################
# CTF / security tools (see https://github.com/ctfs/write-ups)                #
###############################################################################

# brew "aircrack-ng"
# brew "bfg"
brew "binutils"
brew "binwalk"
brew "cifer"
brew "dex2jar"
brew "dns2tcp"
brew "fcrackzip"
brew "foremost"
brew "hydra"
brew "john"
brew "knock"
brew "netpbm"
brew "nmap"
brew "pngcheck"
brew "socat"
brew "sqlmap"
brew "tcpflow"
brew "tcpreplay"
brew "ucspi-tcp"  # `tcpserver` etc.
brew "xpdf"
brew "xz"

###############################################################################
# Other useful binaries                                                       #
###############################################################################

brew "ack"
brew "dark-mode"
brew "git"
brew "git-lfs"
brew "git-flow-next"  # git-flow was archived upstream; git-flow-next is its replacement
brew "git-extras"
brew "gh"             # GitHub's official CLI (hub is unmaintained)
brew "imagemagick"    # WebP support is built in now
brew "lynx"
brew "pigz"
brew "qpdf"           # used by the `mergepdf` alias
brew "shellcheck"     # lints these very scripts
# brew "pv"
brew "tree"       # used by the `tre` function
# brew "zopfli"
# brew "pkgconf"     # was pkg-config

# Modern basics
brew "ripgrep"        # rg: fast code search (replaces ack for most uses)
brew "fd"             # simple, fast find
brew "fzf"            # fuzzy finder; .zshrc/.bashrc turn on its key bindings
brew "jq"             # JSON processor
# brew "bat"          # cat with syntax highlighting
# brew "eza"          # modern ls
# brew "zoxide"       # smarter cd; .zshrc/.bashrc turn it on when installed
# brew "tmux"         # terminal multiplexer (replaces screen)
# brew "git-delta"    # nicer git diff output
# brew "lazygit"      # terminal UI for git
# brew "btop"         # resource monitor
brew "sevenzip"       # official 7-Zip: 7z, 7zz (clashes with the unmaintained p7zip)

# lxml / libxslt (keg-only: build tools find them via pkg-config, no force-linking)
brew "libxml2"
brew "libxslt"

###############################################################################
# AI tools                                                                    #
###############################################################################

cask "claude-code"         # Anthropic's coding agent
cask "codex"               # OpenAI's coding agent
# cask "copilot-cli"       # GitHub Copilot's coding agent
# cask "antigravity-cli"   # Google's agent CLI (replaces the deprecated gemini-cli)
# brew "opencode"          # open-source coding agent, any model
# brew "qwen-code"         # Qwen's agent CLI
# brew "llm"               # one CLI for many models

# Local models (Ollama bundles its own llama.cpp engine)
# cask "ollama-app"        # menu bar app plus the ollama CLI
# brew "llama.cpp"
brew "mlx-lm"              # run models with Apple's MLX
brew "hf"                  # Hugging Face CLI
# cask "lm-studio"

###############################################################################
# Containers and VMs                                                          #
###############################################################################

brew "docker"        # Docker CLI (+ completions)
brew "colima"        # lightweight Docker runtime; or use the docker-desktop cask below
# brew "tart"        # macOS and Linux VMs (tests/vm.sh uses it)

###############################################################################
# Apps (casks)                                                                #
###############################################################################

# Terminal
cask "ghostty"             # fast native terminal; Dracula setup in `.dots osx`
# cask "warp"              # terminal with AI agents (needs an account)

# Development tools
cask "visual-studio-code"  # Atom was discontinued in 2022
# cask "cursor"            # AI code editor
# cask "kiro"              # Amazon's agent IDE
# cask "antigravity"       # Google's agent IDE
# cask "docker-desktop"

# AI apps
cask "claude"              # Claude Desktop
cask "chatgpt"             # ChatGPT (also replaces the discontinued Codex app)

# Misc
cask "obsidian"
# cask "google-chrome"
# cask "slack"
# cask "1password"

# Fonts: the Dracula Terminal, Ghostty and editor setup (`.dots osx`) uses
# Fira Code, or JetBrains Mono when Fira Code isn't installed.
cask "font-fira-code"
# cask "font-jetbrains-mono"

# Quick Look: macOS 15 dropped the old .qlgenerator plugins (qlcolorcode,
# qlstephen, quicklook-json, ...). These use the new extension API:
cask "syntax-highlight"    # source code
cask "qlmarkdown"          # rendered Markdown
cask "quicklook-video"     # video thumbnails and previews
cask "apparency"           # inspect app bundles

###############################################################################
# Removed from Homebrew (kept here so nobody re-adds them by accident)        #
###############################################################################
# hashpump, tcptrace, git-flow-avh, atom, boot2docker, qlvideo, qlimagesize,
# skype, evernote -> gone or discontinued.
# ringojs, narwhal, homebrew/dupes/*, homebrew/x11/*, homebrew/php/* -> taps no longer exist.
