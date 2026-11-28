#!/usr/bin/env bash
# Install Homebrew and everything listed in the Brewfile.
# Works on Apple Silicon (/opt/homebrew) and Intel (/usr/local) Macs.

set -uo pipefail
source "$(dirname "${BASH_SOURCE[0]}")/lib/common.sh"

sudo_keepalive
ensure_homebrew

info "Updating Homebrew"
run brew update

info "Upgrading already-installed formulae"
run brew upgrade

info "Installing everything in Brewfile"
# brew bundle keeps going when one package fails and reports it at the end.
run brew bundle --file="${DOTS_DIR}/Brewfile" || warn "Some Brewfile entries failed; see above."

info "Cleaning up old versions"
run brew cleanup

# Shell setup (Bash 5 + bash-completion@2, zsh + Oh My Zsh) lives in bash.sh
# and zsh.sh; .dots runs them.
