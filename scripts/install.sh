#!/usr/bin/env bash
# Installers. Usage: scripts/install.sh osxprep|brew|datastores
# Set ONLY (one item per line; `.dots --only=` does this) to pick items.
#
#   osxprep     items: updates rosetta xcode
#   brew        items: any brew/cask name in Brewfile, commented-out ones included
#   datastores  items: mysql postgresql@17 redis mongodb-community

set -uo pipefail
source "$(dirname "${BASH_SOURCE[0]}")/../lib/common.sh"

# When space is short, softwareupdate prints the line below and still exits 0,
# so its output is checked and the user picks: skip and go on, or fail.
apple_updates() {
    local log need rc
    log="$(mktemp)"
    run sudo softwareupdate --install --all --verbose 2>&1 | tee "${log}"
    rc=${PIPESTATUS[0]}
    need="$(sed -n 's/.*Not enough free disk space: a total of \(.*\) is required.*/\1/p' "${log}" | head -1)"
    rm -f "${log}"
    [[ -n "${need}" ]] || return "${rc}"

    local detail
    detail="Not enough free disk space for Apple updates: ${need} needed, $(df -k / | awk 'NR == 2 { printf "%.2f GB", $4 * 1024 / 1e9 }') available."
    warn "${detail}"
    ask_skip "Apple updates" "${detail}" || return 1
    warn "Skipping Apple updates. Free up space, then run: ./.dots --only=updates osxprep"
}

osxprep() {
    check_only "$(printf '%s\n' updates rosetta xcode)"
    sudo_keepalive
    local status=0

    if selected updates; then
        info "Installing macOS updates. If a restart is needed, run this again afterwards."
        apple_updates || status=1
    fi

    # Rosetta 2 lets Intel-only apps run on Apple Silicon.
    if selected rosetta && [[ "$(uname -m)" == "arm64" ]] && ! /usr/bin/pgrep -q oahd; then
        info "Installing Rosetta 2"
        run sudo softwareupdate --install-rosetta --agree-to-license || status=1
    fi

    selected xcode || return "${status}"
    if xcode-select -p > /dev/null 2>&1; then
        echo "Xcode Command Line Tools are already installed."
    else
        info "Installing Xcode Command Line Tools (a dialog will open)"
        run xcode-select --install
        if [[ "${DRY_RUN}" != "1" ]]; then
            # Wait for the GUI installer so later steps (Homebrew) don't fail.
            until xcode-select -p > /dev/null 2>&1; do sleep 10; done
        fi
    fi
    return "${status}"
}

brew_packages() {
    local brewfile="${DOTS_DIR}/Brewfile" name picked
    # Every `brew "x"` / `cask "x"` line, including commented-out optional ones.
    check_only "$(sed -nE 's/^(# )?(brew|cask) "([^"]+)".*/\3/p' "${brewfile}")"

    if [[ -n "${ONLY}" ]]; then
        picked="$(mktemp)"
        while IFS= read -r name; do
            sed -nE 's/^(# )?((brew|cask) "[^"]+").*/\2/p' "${brewfile}" |
                grep -xF -e "brew \"${name}\"" -e "cask \"${name}\"" >> "${picked}"
        done <<< "${ONLY}"
        brewfile="${picked}"
    fi

    sudo_keepalive
    ensure_homebrew
    brew_update

    # A selection installs only what was picked: no upgrade or cleanup of the rest.
    if [[ -z "${ONLY}" ]]; then
        info "Upgrading already-installed formulae"
        run brew upgrade
    fi

    info "Installing from Brewfile"
    if [[ "${DRY_RUN}" == "1" && -n "${ONLY}" ]]; then sed 's/^/    /' "${brewfile}"; fi
    # brew bundle keeps going when one package fails and reports it at the end.
    local status=0
    run brew bundle --file="${brewfile}" || { warn "Some Brewfile entries failed; see above."; status=1; }

    brew_cleanup
    if [[ -n "${ONLY}" ]]; then rm -f "${brewfile}"; fi
    return "${status}"
}

datastores() {
    check_only "$(printf '%s\n' mysql postgresql@17 redis mongodb-community)"
    local status=0
    ensure_homebrew
    brew_update

    if selected mysql; then
        run brew install mysql || status=1
        run brew install --cask mysqlworkbench || status=1
    fi
    if selected postgresql@17; then run brew install postgresql@17 || status=1; fi
    if selected redis; then run brew install redis || status=1; fi
    # MongoDB lives in its own tap since its license change.
    if selected mongodb-community; then
        run brew tap mongodb/brew || status=1
        run brew install mongodb-community || status=1
    fi
    # Elasticsearch was removed from Homebrew core; run it in Docker instead.

    brew_cleanup
    return "${status}"
}

case "${1:-}" in
    osxprep) osxprep ;;
    brew) brew_packages ;;
    datastores) datastores ;;
    *) die "Usage: $0 osxprep|brew|datastores" ;;
esac
