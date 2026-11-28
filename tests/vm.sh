#!/usr/bin/env bash
# Run the setup for real inside a disposable macOS VM (Tart, Apple Silicon only).
#
#   brew install openai/tools/tart                     # once
#   tests/vm.sh                                       # smoke test + bootstrap + zsh
#   tests/vm.sh './.dots --yes --only=git brew'       # any other command
#   KEEP=1 tests/vm.sh                                # leave the VM running to look around
#
# The first run downloads the macOS image (tens of GB).

set -euo pipefail
REPO="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
IMAGE="${IMAGE:-ghcr.io/cirruslabs/macos-tahoe-base:latest}"
VM="dots-test-$$"
CMD="${1:-tests/smoke.sh && ./.dots --yes bootstrap zsh}"

command -v tart > /dev/null || { echo "Install Tart first: brew install openai/tools/tart" >&2; exit 1; }

cleanup() {
    [[ "${KEEP:-0}" == "1" ]] && { echo "VM kept: ${VM} (tart stop ${VM}; tart delete ${VM})"; return; }
    tart stop "${VM}" > /dev/null 2>&1 || true
    tart delete "${VM}" > /dev/null 2>&1 || true
}

tart clone "${IMAGE}" "${VM}"
trap cleanup EXIT
tart run "${VM}" --no-graphics --dir="repo:${REPO}:ro" &

# Wait for the guest agent (about 3 minutes at most).
for _ in $(seq 90); do
    tart exec "${VM}" true > /dev/null 2>&1 && break
    sleep 2
done

# Work on a copy so the VM can't change your checkout.
tart exec "${VM}" bash -lc "cp -RX '/Volumes/My Shared Files/repo' ~/dots && cd ~/dots && ${CMD}"
