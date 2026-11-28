#!/usr/bin/env bash
# Set up Bash: Homebrew's Bash 5 + bash-completion@2.
#
#   ./bash.sh                 install and allow Bash 5 as a login shell
#   SET_LOGIN_SHELL=1 ./bash.sh   ...and make it your login shell
#
# The dotfiles themselves (.bash_profile, .bashrc, .bash_prompt, ...) are
# copied into ~ by `.dots bootstrap`.

set -uo pipefail
source "$(dirname "${BASH_SOURCE[0]}")/lib/common.sh"

SET_LOGIN_SHELL="${SET_LOGIN_SHELL:-0}"

ensure_homebrew

info "Installing Bash 5 and bash-completion@2"
# bash-completion (v1) and bash-completion@2 conflict; v2 is the one to use
# with Bash 4.2+.
if brew list --formula bash-completion > /dev/null 2>&1; then
    info "Removing old bash-completion (v1)"
    run brew uninstall bash-completion
fi
run brew install bash bash-completion@2

BREW_BASH="$(homebrew_prefix)/bin/bash"
allow_shell "${BREW_BASH}"

if [[ "${SET_LOGIN_SHELL}" == "1" ]]; then
    set_login_shell "${BREW_BASH}"
fi

echo "Bash setup done. Open a new terminal (or run: exec ${BREW_BASH} -l)."
