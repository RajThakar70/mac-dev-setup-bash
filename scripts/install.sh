#!/usr/bin/env bash
# Installers. Usage: scripts/install.sh osxprep|brew|datastores
# Set ONLY (one item per line; `.dots --only=` does this) to pick items.
#
#   osxprep     items: updates rosetta xcode
#   brew        items: any brew/cask name in Brewfile, commented-out ones included
#   datastores  items: mysql postgresql@17 redis mongodb-community

set -uo pipefail
source "$(dirname "${BASH_SOURCE[0]}")/../lib/common.sh"

osxprep() {
    check_only "$(printf '%s\n' updates rosetta xcode)"
    sudo_keepalive
    local status=0

    if selected updates; then
        info "Installing macOS updates. If a restart is needed, run this again afterwards."
        run sudo softwareupdate --install --all --verbose || status=1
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
    # The app updates once, then sets SKIP_BREW_UPDATE for the following items.
    if [[ "${SKIP_BREW_UPDATE:-0}" != "1" ]]; then
        info "Updating Homebrew"
        run brew update
    fi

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

    if [[ -z "${ONLY}" ]]; then
        info "Cleaning up old versions"
        run brew cleanup
    else
        rm -f "${brewfile}"
    fi
    return "${status}"
}

datastores() {
    check_only "$(printf '%s\n' mysql postgresql@17 redis mongodb-community)"
    local status=0
    ensure_homebrew
    run brew update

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

    run brew cleanup
    return "${status}"
}

case "${1:-}" in
    osxprep) osxprep ;;
    brew) brew_packages ;;
    datastores) datastores ;;
    *) die "Usage: $0 osxprep|brew|datastores" ;;
esac
