#!/usr/bin/env bash
# Shared helpers for the setup scripts. Source it, don't run it:
#   source "$(dirname "${BASH_SOURCE[0]}")/lib/common.sh"

# Repo root (the folder that holds .dots, brew.sh, ...).
DOTS_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
export DOTS_DIR

# Set DRY_RUN=1 to print commands instead of running them (see `run`).
DRY_RUN="${DRY_RUN:-0}"

info() { printf '\n\033[1;34m==>\033[0m \033[1m%s\033[0m\n' "$*"; }
warn() { printf '\033[1;33mWarning:\033[0m %s\n' "$*" >&2; }
die()  { printf '\033[1;31mError:\033[0m %s\n' "$*" >&2; exit 1; }

# Run a command, or just print it when DRY_RUN=1.
run() {
    if [[ "${DRY_RUN}" == "1" ]]; then
        printf '[dry-run] %s\n' "$*"
    else
        "$@"
    fi
}

is_macos() { [[ "$(uname -s)" == "Darwin" ]]; }

# Ask for the administrator password once, then keep sudo alive until the
# calling script exits.
sudo_keepalive() {
    [[ "${DRY_RUN}" == "1" ]] && return 0
    sudo -v || die "sudo is required."
    while true; do sudo -n true; sleep 60; kill -0 "$$" || exit; done 2>/dev/null &
}

# Where Homebrew lives: /opt/homebrew on Apple Silicon, /usr/local on Intel.
homebrew_prefix() {
    if [[ "$(uname -m)" == "arm64" ]]; then
        echo "/opt/homebrew"
    else
        echo "/usr/local"
    fi
}

# Put brew on PATH for this script (a fresh install isn't on PATH yet).
load_brew_env() {
    local brew_bin
    brew_bin="$(homebrew_prefix)/bin/brew"
    if [[ -x "${brew_bin}" ]]; then
        eval "$("${brew_bin}" shellenv)"
    elif command -v brew > /dev/null 2>&1; then
        eval "$(brew shellenv)"
    fi
}

# Install Homebrew if missing, using the official installer.
ensure_homebrew() {
    load_brew_env
    if ! command -v brew > /dev/null 2>&1; then
        info "Installing Homebrew"
        run env NONINTERACTIVE=1 /bin/bash -c \
            "$(curl -fsSL https://raw.githubusercontent.com/Homebrew/install/HEAD/install.sh)"
        load_brew_env
    fi
    command -v brew > /dev/null 2>&1 || [[ "${DRY_RUN}" == "1" ]] || die "Homebrew is not available."
}

# Add a shell to /etc/shells (needed before chsh will accept it).
allow_shell() {
    local shell_path="$1"
    if ! grep -qxF "${shell_path}" /etc/shells; then
        info "Adding ${shell_path} to /etc/shells"
        run sudo sh -c "echo '${shell_path}' >> /etc/shells"
    fi
}

# Make a shell the login shell for the current user, if it isn't already.
set_login_shell() {
    local shell_path="$1"
    local current
    if is_macos; then
        current="$(dscl . -read "/Users/${USER}" UserShell 2>/dev/null | awk '{print $2}')"
    else
        current="$(getent passwd "${USER}" | cut -d: -f7)"
    fi
    if [[ "${current}" != "${shell_path}" ]]; then
        info "Changing login shell to ${shell_path}"
        run sudo chsh -s "${shell_path}" "${USER}"
    else
        echo "Login shell is already ${shell_path}."
    fi
}
