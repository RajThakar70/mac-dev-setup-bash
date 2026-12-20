#!/usr/bin/env bash
# Installers. Usage: scripts/install.sh osxprep|brew|datastores
# Set ONLY (one item per line; `.dots --only=` does this) to pick items.
#
#   osxprep     items: xcode updates (updates: same major macOS only)
#   brew        items: any brew/cask name in Brewfile, commented-out ones included
#   datastores  items: mysql postgresql@17 redis mongodb-community

set -uo pipefail
source "$(dirname "${BASH_SOURCE[0]}")/../lib/common.sh"

# sw_update WHAT KIND ITEM: install the updates `update_labels KIND` picks, by label and
# never with `--all`, so the next major macOS is left out. When space is short,
# softwareupdate prints the line below and still exits 0, so its output is checked and the
# user picks: skip and go on, or fail. Returns 1 for any failure, and SKIPPED for a skip
# in the app, so its row doesn't say "Installed"; in Terminal a skip is a success.
sw_update() {
    local what="$1" kind="$2" item="$3" list log need rc label labels=()
    if [[ "${DRY_RUN}" == "1" ]]; then
        echo "[dry-run] sudo softwareupdate --install <${what}> --verbose"
        return 0
    fi
    list="$(softwareupdate --list 2>&1)" || { echo "${list}"; return 1; }
    while IFS= read -r label; do labels+=("${label}"); done < <(
        update_labels "${kind}" "$(sw_vers -productVersion | cut -d. -f1)" <<< "${list}")
    [[ ${#labels[@]} -gt 0 ]] || { echo "No ${what} available."; return 0; }

    log="$(mktemp)"
    sudo softwareupdate --install "${labels[@]}" --verbose 2>&1 | tee "${log}"
    rc=${PIPESTATUS[0]}
    need="$(sed -n 's/.*Not enough free disk space: a total of \(.*\) is required.*/\1/p' "${log}" | head -1)"
    rm -f "${log}"
    if [[ -z "${need}" ]]; then
        [[ "${rc}" == 0 ]]
        return
    fi

    local detail
    detail="Not enough free disk space for ${what}: ${need} needed, $(df -k / | awk 'NR == 2 { printf "%.2f GB", $4 * 1024 / 1e9 }') available."
    warn "${detail}"
    ask_skip "${what}" "${detail}" || return 1
    warn "Skipping ${what}. Free up space, then run: ./.dots --only=${item} osxprep"
    [[ -z "${SUDO_ASKPASS:-}" ]] || return "${SKIPPED}"
}

# macOS updates are opt-in on a full osxprep run: big downloads and often a restart.
want_macos_updates() {
    local reply
    [[ -n "${ONLY}" ]] && { selected updates; return; }
    [[ "${DRY_RUN}" == "1" ]] && return 0
    [[ "${ASSUME_YES:-0}" == "1" ]] && return 1
    printf 'Install macOS updates too (big download, may need a restart)? [y/N] '
    read -r reply || true
    [[ "${reply}" =~ ^[Yy] ]]
}

osxprep() {
    check_only "$(printf '%s\n' updates xcode)"
    sudo_keepalive
    local status=0

    # Command Line Tools first and on their own, so a blocked macOS update can't hold them back.
    if selected xcode; then
        if xcode-select -p > /dev/null 2>&1; then
            info "Updating Xcode Command Line Tools"
            sw_update "Command Line Tools updates" clt xcode || status=$?
        else
            info "Installing Xcode Command Line Tools (a dialog will open)"
            run xcode-select --install
            if [[ "${DRY_RUN}" != "1" ]]; then
                # Wait for the GUI installer so later steps (Homebrew) don't fail.
                until xcode-select -p > /dev/null 2>&1; do sleep 10; done
            fi
        fi
    fi

    if want_macos_updates; then
        info "Installing macOS updates (not the next major macOS). If a restart is needed, run this again afterwards."
        sw_update "Apple updates" macos updates || { local rc=$?; [[ "${status}" == 1 ]] || status="${rc}"; }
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

    info "Telling AI tools what is installed (bin/toolbox)"
    run "${DOTS_DIR}/bin/toolbox" || warn "Couldn't write the AI toolbox list."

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
