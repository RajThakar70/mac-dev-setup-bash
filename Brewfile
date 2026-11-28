# Brewfile: everything `.dots brew` installs, in one declarative list.
#
#   brew bundle --file=Brewfile          # install / update everything below
#   brew bundle check --file=Brewfile    # exit 0 if everything is installed
#   brew bundle cleanup --file=Brewfile  # list things installed but not listed here
#
# Lines that are commented out were turned off on purpose; uncomment to enable.
# Packages that no longer exist in Homebrew are noted at the bottom.

tap "heroku/brew"

###############################################################################
# Shells                                                                      #
###############################################################################

brew "bash"               # Bash 5 (macOS ships Bash 3.2 from 2007)
brew "bash-completion@2"  # completion for Bash 4.2+ (replaces bash-completion / bash-completion2)
brew "zsh-completions"    # extra completion definitions for zsh
brew "zsh-autosuggestions"
brew "zsh-syntax-highlighting"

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
brew "lua"
# brew "node"
# brew "rbenv"
# brew "ruby-build"
# brew "php"

###############################################################################
# Newer versions of tools that ship with macOS                                #
###############################################################################

brew "vim"
brew "openssh"
brew "screen"

###############################################################################
# Font tools                                                                  #
###############################################################################

# tap "bramstein/webfonttools"
# brew "sfnt2woff"
# brew "sfnt2woff-zopfli"
# brew "woff2"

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
# brew "exiv2"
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
# brew "rename"
# brew "rhino"
# brew "speedtest-cli"
# brew "tree"
# brew "zopfli"
# brew "pkg-config"
# brew "libffi"
# brew "pandoc"

# lxml / libxslt (keg-only: build tools find them via pkg-config, no force-linking)
brew "libxml2"
brew "libxslt"

brew "heroku/brew/heroku"

###############################################################################
# Containers                                                                  #
###############################################################################

brew "docker"        # Docker CLI (+ completions)
brew "colima"        # lightweight Docker runtime; or use the docker-desktop / orbstack cask below

###############################################################################
# Apps (casks)                                                                #
###############################################################################

# Core
# cask "alfred"
cask "iterm2"
# cask "xquartz"

# Development tools
cask "visual-studio-code"  # Atom was discontinued in 2022
cask "sublime-text"
cask "macdown-3000"        # maintained fork; the original macdown cask no longer passes Gatekeeper
# cask "docker-desktop"
# cask "orbstack"
# cask "utm"               # VMs on Apple Silicon (VirtualBox support there is limited)
# cask "virtualbox"
# cask "vagrant"

# Misc
# cask "google-chrome"
# cask "firefox"
# cask "slack"
# cask "dropbox"
# cask "1password"
# cask "gimp"
# cask "inkscape"
# cask "mactex"

# Quick Look: macOS 15 dropped the old .qlgenerator plugins (qlcolorcode,
# qlstephen, qlmarkdown, quicklook-json, ...). These two use the new API:
cask "syntax-highlight"
cask "suspicious-package"

###############################################################################
# Removed from Homebrew (kept here so nobody re-adds them by accident)        #
###############################################################################
# hashpump, tcptrace, git-flow-avh, atom, boot2docker, qlvideo, qlimagesize,
# skype, evernote -> gone or discontinued.
# ringojs, narwhal, homebrew/dupes/*, homebrew/x11/*, homebrew/php/* -> taps no longer exist.
