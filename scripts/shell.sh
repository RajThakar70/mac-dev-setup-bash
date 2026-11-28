#!/usr/bin/env bash
# Shell setup. Usage: scripts/shell.sh bash|zsh
#   SET_LOGIN_SHELL=1 also makes it your login shell.
# Set ONLY (one item per line; `.dots --only=` does this) to pick items.
#
#   bash  items: bash bash-completion@2
#   zsh   items: oh-my-zsh zsh-completions zsh-autosuggestions zsh-syntax-highlighting
#
# The dotfiles themselves are copied into ~ by `.dots bootstrap`.

set -uo pipefail
source "$(dirname "${BASH_SOURCE[0]}")/../lib/common.sh"

SET_LOGIN_SHELL="${SET_LOGIN_SHELL:-0}"

setup_bash() {
    check_only "$(printf '%s\n' bash bash-completion@2)"
    local status=0 brew_bash
    ensure_homebrew

    # bash-completion (v1) conflicts with bash-completion@2.
    if selected bash-completion@2 && brew list --formula bash-completion > /dev/null 2>&1; then
        info "Removing old bash-completion (v1)"
        run brew uninstall bash-completion
    fi
    if selected bash; then run brew install bash || status=1; fi
    if selected bash-completion@2; then run brew install bash-completion@2 || status=1; fi

    brew_bash="$(homebrew_prefix)/bin/bash"
    if [[ -x "${brew_bash}" || "${DRY_RUN}" == "1" ]]; then
        allow_shell "${brew_bash}" || status=1
        if [[ "${SET_LOGIN_SHELL}" == "1" ]]; then set_login_shell "${brew_bash}" || status=1; fi
    fi

    echo "Bash setup done. Open a new terminal (or run: exec ${brew_bash} -l)."
    return "${status}"
}

# Uses Apple's /bin/zsh (macOS keeps it current).
setup_zsh() {
    check_only "$(printf '%s\n' oh-my-zsh zsh-completions zsh-autosuggestions zsh-syntax-highlighting)"
    local status=0 plugin zsh_dir="${ZSH:-$HOME/.oh-my-zsh}"
    ensure_homebrew

    for plugin in zsh-completions zsh-autosuggestions zsh-syntax-highlighting; do
        if selected "${plugin}"; then run brew install "${plugin}" || status=1; fi
    done

    # compinit refuses group/world-writable completion folders ("insecure
    # directories"); Homebrew's docs recommend this fix.
    run chmod -R go-w "$(homebrew_prefix)/share" 2>/dev/null || true

    if selected oh-my-zsh; then
        if [[ -d "${zsh_dir}" ]]; then
            info "Oh My Zsh already installed; updating"
            run env ZSH="${zsh_dir}" zsh "${zsh_dir}/tools/upgrade.sh" || warn "Oh My Zsh update failed."
        else
            info "Installing Oh My Zsh"
            # --unattended: no prompts, don't chsh. --keep-zshrc: keep this repo's .zshrc.
            run sh -c "$(curl -fsSL https://raw.githubusercontent.com/ohmyzsh/ohmyzsh/master/tools/install.sh)" \
                "" --unattended --keep-zshrc || status=1
        fi
    fi

    allow_shell "/bin/zsh" || status=1
    if [[ "${SET_LOGIN_SHELL}" == "1" ]]; then set_login_shell "/bin/zsh" || status=1; fi

    echo "zsh setup done. Open a new terminal (or run: exec zsh -l)."
    return "${status}"
}

case "${1:-}" in
    bash) setup_bash ;;
    zsh) setup_zsh ;;
    *) die "Usage: $0 bash|zsh" ;;
esac
