#!/usr/bin/env bash
# Install macOS updates and the Xcode Command Line Tools.

set -uo pipefail
source "$(dirname "${BASH_SOURCE[0]}")/lib/common.sh"

sudo_keepalive

info "Installing macOS updates. If a restart is needed, run this again afterwards."
# All available updates:
run sudo softwareupdate --install --all --verbose
# Only recommended updates:
# run sudo softwareupdate --install --recommended --verbose

# Rosetta 2 lets Intel-only apps run on Apple Silicon.
if [[ "$(uname -m)" == "arm64" ]] && ! /usr/bin/pgrep -q oahd; then
    info "Installing Rosetta 2"
    run sudo softwareupdate --install-rosetta --agree-to-license
fi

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
