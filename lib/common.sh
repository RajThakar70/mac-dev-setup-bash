#!/usr/bin/env bash
# Shared helpers for the setup scripts. Source it, don't run it:
#   source "$(dirname "${BASH_SOURCE[0]}")/lib/common.sh"

# Repo root (the folder that holds .dots, Brewfile, ...).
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

# Items picked with `.dots --only=`, one per line. Empty means everything.
ONLY="${ONLY:-}"
selected() { [[ -z "${ONLY}" ]] || grep -qxF -- "$1" <<< "${ONLY}"; }

# Die unless every picked item is in the list $1 (one per line).
check_only() {
    local item
    [[ -z "${ONLY}" ]] && return 0
    while IFS= read -r item; do
        grep -qxF -- "${item}" <<< "$1" || die "Unknown item: ${item}"
    done <<< "${ONLY}"
}

# scripts/macos.sh is split into sections by "####" comment boxes.
section_names() {
    awk '/^##########/ { box = !box; first = box; next }
         box && first { sub(/^# /, ""); sub(/ *#$/, ""); first = 0
                        if ($0 != "Kill affected applications") print }' "$1"
}

# filter_sections FILE NAME...: the preamble, the named sections and the closing step.
filter_sections() {
    local file="$1"; shift
    WANT="$(printf '%s\n' "$@")" awk '
        BEGIN { n = split(ENVIRON["WANT"], a, "\n"); for (i = 1; i <= n; i++) want[a[i]] = 1; keep = 1 }
        /^##########/ { box = !box; if (box) { first = 1; bar = $0 } else if (keep) print; next }
        box && first { first = 0; name = $0; sub(/^# /, "", name); sub(/ *#$/, "", name)
                       keep = (name in want) || name == "Kill affected applications"
                       if (keep) print bar }
        keep' "${file}"
}

is_macos() { [[ "$(uname -s)" == "Darwin" ]]; }

# The app sets SUDO_ASKPASS to a dialog helper, as there is no terminal to type into.
sudo() {
    if [[ -n "${SUDO_ASKPASS:-}" && "${1:-}" != "-n" ]]; then
        command sudo -A "$@"
    else
        command sudo "$@"
    fi
}

# Ask for the administrator password once, then keep sudo alive until the
# calling script exits.
sudo_keepalive() {
    [[ "${DRY_RUN}" == "1" ]] && return 0
    # With the dialog helper, only ask when a command really needs it.
    [[ -n "${SUDO_ASKPASS:-}" ]] && return 0
    sudo -n true 2>/dev/null || sudo -v || die "sudo is required."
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
