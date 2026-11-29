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

# Download an installer and run it: remote_script URL INTERPRETER [ARG...]
# A dry run downloads nothing.
remote_script() {
    local url="$1" interpreter="$2" code
    shift 2
    if [[ "${DRY_RUN}" == "1" ]]; then
        echo "[dry-run] download and run ${url} $*"
        return 0
    fi
    code="$(curl -fsSL "${url}")" || return 1
    "${interpreter}" -c "${code}" "${interpreter}" "$@"
}

# Install Homebrew if missing, using the official installer.
ensure_homebrew() {
    load_brew_env
    if ! command -v brew > /dev/null 2>&1; then
        info "Installing Homebrew"
        NONINTERACTIVE=1 remote_script \
            https://raw.githubusercontent.com/Homebrew/install/HEAD/install.sh /bin/bash
        load_brew_env
    fi
    command -v brew > /dev/null 2>&1 || [[ "${DRY_RUN}" == "1" ]] || die "Homebrew is not available."
}

# The app updates once, then sets SKIP_BREW_UPDATE for the following runs.
brew_update() {
    [[ "${SKIP_BREW_UPDATE:-0}" == "1" ]] && return 0
    info "Updating Homebrew"
    run brew update
}

# A selection installs only what was picked, so it cleans up nothing else.
brew_cleanup() {
    [[ -n "${ONLY}" ]] && return 0
    info "Cleaning up old versions"
    run brew cleanup
}
