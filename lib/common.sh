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

# Exit status for "the user skipped this", seen by the app only.
# shellcheck disable=SC2034 # used by the scripts that source this file
SKIPPED=3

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

# scripts/macos.sh settings read OSX_* vars (from the app), today's value as fallback.
# osx_skip NAME: true when NAME is `skip`, which leaves that setting untouched.
osx_skip() { [[ "${!1:-}" == "skip" ]]; }
# osx_path VALUE: VALUE with a leading ~ expanded to $HOME.
# shellcheck disable=SC2088 # the case matches a literal ~ on purpose
osx_path() {
    case "$1" in
        "~" | "~/"*) printf '%s\n' "${HOME}${1:1}" ;;
        *) printf '%s\n' "$1" ;;
    esac
}

# The app sets SUDO_ASKPASS to a dialog helper, as there is no terminal to type into.
sudo() {
    if [[ -n "${SUDO_ASKPASS:-}" && "${1:-}" != "-n" ]]; then
        command sudo -A "$@"
    else
        command sudo "$@"
    fi
}

# update_labels clt|macos MAJOR: labels from `softwareupdate --list` (stdin). clt: Command Line
# Tools. macos: everything else, except a macOS whose major version isn't MAJOR (an upgrade).
update_labels() {
    awk -v kind="$1" -v major="$2" '
        /^\* Label: / { label = substr($0, 10); next }
        /^\tTitle: / && label != "" {
            ver = $0; sub(/.*Version: /, "", ver); sub(/[.,].*/, "", ver)
            clt = label ~ /^Command Line Tools/
            upgrade = $0 ~ /^\tTitle: macOS / && ver != major
            if (kind == "clt" ? clt : !clt && !upgrade) print label
            label = ""
        }'
}

# ask_skip WHAT DETAIL: "Skip WHAT and continue?", yes by default. The app gets a dialog,
# --yes (ASSUME_YES=1) answers yes, otherwise it asks on the terminal.
ask_skip() {
    local reply
    if [[ -n "${SUDO_ASKPASS:-}" ]]; then
        [[ "$(osascript -e 'on run argv' \
            -e 'button returned of (display dialog (item 1 of argv) buttons {"Don'\''t Skip", "Skip and Continue"} default button 2 with title "Mac Dev Setup" with icon caution)' \
            -e 'end run' "$2"$'\n\n'"Skip $1 and continue?")" == "Skip and Continue" ]]
        return
    fi
    [[ "${ASSUME_YES:-0}" == "1" ]] && return 0
    printf 'Skip %s and continue? [Y/n] ' "$1"
    read -r reply || true
    [[ ! "${reply}" =~ ^[Nn] ]]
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

# Coding font for the Dracula profiles: Fira Code, else JetBrains Mono, else
# nothing. FONT_DIRS (space-separated) overrides where fonts are looked for.
theme_font() {
    local dir
    for dir in ${FONT_DIRS:-"${HOME}/Library/Fonts" /Library/Fonts}; do
        compgen -G "${dir}/FiraCode*" > /dev/null && { echo "Fira Code"; return; }
    done
    for dir in ${FONT_DIRS:-"${HOME}/Library/Fonts" /Library/Fonts}; do
        compgen -G "${dir}/JetBrainsMono*" > /dev/null && { echo "JetBrains Mono"; return; }
    done
}

# conf_set FILE KEY VALUE...: set `key = value` lines (Ghostty's config format)
# and keep every other line. The old file is kept as FILE.bak.
conf_set() {
    local file="$1"; shift
    mkdir -p "$(dirname "${file}")"
    python3 - "${file}" "$@" <<'PY'
import os, re, shutil, sys
path, pairs = sys.argv[1], sys.argv[2:]
lines = []
if os.path.exists(path):
    lines = open(path).read().splitlines()
    shutil.copy2(path, path + ".bak")
for key, value in zip(pairs[::2], pairs[1::2]):
    lines = [l for l in lines if not re.match(r"\s*%s\s*=" % re.escape(key), l)]
    lines.append("%s = %s" % (key, value))
with open(path, "w") as f:
    f.write("\n".join(lines) + "\n")
PY
}

# json_set FILE KEY VALUE...: set string keys in a JSON settings file and keep
# the rest. Whole-line // comments are dropped; the old file is kept as FILE.bak.
# A file it can't parse is left alone.
json_set() {
    local file="$1"; shift
    mkdir -p "$(dirname "${file}")"
    python3 - "${file}" "$@" <<'PY'
import json, os, shutil, sys
path, pairs = sys.argv[1], sys.argv[2:]
data = {}
if os.path.exists(path):
    lines = [l for l in open(path).read().splitlines() if not l.lstrip().startswith("//")]
    try:
        data = json.loads("\n".join(lines).strip() or "{}")
    except ValueError:
        sys.exit("Can't parse %s; left unchanged." % path)
    if not isinstance(data, dict):
        sys.exit("%s is not a JSON object; left unchanged." % path)
    shutil.copy2(path, path + ".bak")
data.update(zip(pairs[::2], pairs[1::2]))
with open(path, "w") as f:
    json.dump(data, f, indent=4)
    f.write("\n")
PY
}
