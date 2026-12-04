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
# brew "node"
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
brew "p7zip"
brew "pigz"
brew "qpdf"           # used by the `mergepdf` alias
brew "shellcheck"     # lints these very scripts
# brew "pv"
# brew "tree"
# brew "zopfli"
# brew "pkgconf"     # was pkg-config

# lxml / libxslt (keg-only: build tools find them via pkg-config, no force-linking)
brew "libxml2"
brew "libxslt"

###############################################################################
# Containers                                                                  #
###############################################################################

brew "docker"        # Docker CLI (+ completions)
brew "colima"        # lightweight Docker runtime; or use the docker-desktop cask below

###############################################################################
# Apps (casks)                                                                #
###############################################################################

# Core
cask "iterm2"

# Development tools
cask "visual-studio-code"  # Atom was discontinued in 2022
# cask "docker-desktop"

# Misc
# cask "google-chrome"
# cask "slack"
# cask "1password"

# Fonts: the Dracula Terminal, iTerm2 and editor setup (`.dots osx`) uses
# Fira Code, or JetBrains Mono when Fira Code isn't installed.
cask "font-fira-code"
# cask "font-jetbrains-mono"

# Quick Look: macOS 15 dropped the old .qlgenerator plugins (qlcolorcode,
# qlstephen, qlmarkdown, quicklook-json, ...). This one uses the new API:
cask "syntax-highlight"

###############################################################################
# Removed from Homebrew (kept here so nobody re-adds them by accident)        #
###############################################################################
# hashpump, tcptrace, git-flow-avh, atom, boot2docker, qlvideo, qlimagesize,
# skype, evernote -> gone or discontinued.
# ringojs, narwhal, homebrew/dupes/*, homebrew/x11/*, homebrew/php/* -> taps no longer exist.
