#!/usr/bin/env bash
# Set up zsh: Oh My Zsh + the same tools the Bash setup gets.
#
#   ./zsh.sh                     install Oh My Zsh and zsh plugins
#   SET_LOGIN_SHELL=1 ./zsh.sh   ...and make zsh your login shell
#
# Uses Apple's /bin/zsh (macOS keeps it current). The dotfiles (.zshrc,
# .zprofile, .zsh_prompt, plus the shared .aliases/.functions/.exports) are
# copied into ~ by `.dots bootstrap`.

set -uo pipefail
source "$(dirname "${BASH_SOURCE[0]}")/lib/common.sh"

SET_LOGIN_SHELL="${SET_LOGIN_SHELL:-0}"
ZSH_DIR="${ZSH:-$HOME/.oh-my-zsh}"

ensure_homebrew

info "Installing zsh plugins from Homebrew"
run brew install zsh-completions zsh-autosuggestions zsh-syntax-highlighting

# compinit refuses group/world-writable completion folders ("insecure
# directories"); Homebrew's docs recommend this fix.
run chmod -R go-w "$(homebrew_prefix)/share" 2>/dev/null || true

if [[ -d "${ZSH_DIR}" ]]; then
    info "Oh My Zsh already installed; updating"
    run env ZSH="${ZSH_DIR}" zsh "${ZSH_DIR}/tools/upgrade.sh" || warn "Oh My Zsh update failed."
else
    info "Installing Oh My Zsh"
    # --unattended: no prompts, don't chsh, don't start zsh.
    # --keep-zshrc: keep the .zshrc from this repo instead of OMZ's template.
    run sh -c "$(curl -fsSL https://raw.githubusercontent.com/ohmyzsh/ohmyzsh/master/tools/install.sh)" \
        "" --unattended --keep-zshrc
fi

allow_shell "/bin/zsh"
if [[ "${SET_LOGIN_SHELL}" == "1" ]]; then
    set_login_shell "/bin/zsh"
fi

echo "zsh setup done. Open a new terminal (or run: exec zsh -l)."
