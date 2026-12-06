#!/usr/bin/env bash
# Run the setup for real inside a disposable macOS VM (Tart, Apple Silicon only).
#
#   brew install openai/tools/tart                     # once
#   tests/vm.sh                                       # smoke test + bootstrap + zsh
#   tests/vm.sh './.dots --yes --only=git brew'       # any other command
#   KEEP=1 tests/vm.sh                                # leave the VM running to look around
#   tests/vm.sh --app                                 # try the app in a VM window
#   tests/vm.sh --update                              # check Sparkle updates an ad-hoc build
#   tests/vm.sh --sweep                               # only delete leftover test VMs
#
# --app builds the app, opens it inside the VM and asks for a password like a normal Mac
# (VM user and password: admin). Close it by shutting the VM down. HEADLESS=1 only checks it starts.
#
# The first run downloads the macOS image (tens of GB). Every run first deletes
# stopped dots-test-* VMs left by earlier runs (killed, or KEEP=1); the image stays.

set -euo pipefail
REPO="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
IMAGE="${IMAGE:-ghcr.io/cirruslabs/macos-tahoe-base:latest}"
VM="dots-test-$$"
CMD="${1:-tests/smoke.sh && ./.dots --yes bootstrap zsh}"

command -v tart > /dev/null || { echo "Install Tart first: brew install openai/tools/tart" >&2; exit 1; }

# ponytail: a run started in the seconds between another run's clone and its
# start can delete that VM; fine for one person running tests.
sweep() {
    local vm
    tart list --source local | awk '$2 ~ /^dots-test-/ && $NF == "stopped" { print $2 }' |
        while IFS= read -r vm; do
            echo "Deleting leftover test VM ${vm}"
            tart delete "${vm}"
        done
}
sweep
[[ "${1:-}" == "--sweep" ]] && exit 0

cleanup() {
    [[ "${KEEP:-0}" == "1" ]] && { echo "VM kept: ${VM}. Once stopped, the next tests/vm.sh run deletes it."; return; }
    tart stop "${VM}" > /dev/null 2>&1 || true
    tart delete "${VM}" > /dev/null 2>&1 || true
}

# Wait for the guest agent (about 3 minutes at most).
wait_for_vm() {
    for _ in $(seq 90); do
        tart exec "${VM}" true > /dev/null 2>&1 && return 0
        sleep 2
    done
    echo "The VM did not start." >&2
    return 1
}

if [[ "${1:-}" == "--app" ]]; then
    "${REPO}/scripts/build-app"
    share="$(mktemp -d)"   # only the app, not the build folder around it
    cp -R "${REPO}/MacDevSetup/.build/Mac Dev Setup.app" "${share}/"
    tart clone "${IMAGE}" "${VM}"
    trap 'cleanup; rm -rf "${share}"' EXIT
    graphics=()
    [[ "${HEADLESS:-0}" == "1" ]] && graphics=(--no-graphics)
    tart run "${VM}" ${graphics[@]+"${graphics[@]}"} --dir="app:${share}:ro" &
    wait_for_vm
    # Copy the app in, require a password for sudo (the image doesn't), and open it.
    tart exec "${VM}" bash -lc "cp -RX '/Volumes/My Shared Files/app/Mac Dev Setup.app' ~/Desktop/ &&
        sudo sed -i '' '/NOPASSWD/d' /etc/sudoers &&
        { sudo grep -l NOPASSWD /etc/sudoers.d/* 2> /dev/null | while read -r f; do sudo rm \"\$f\"; done; true; }"
    tart exec "${VM}" bash -lc 'open ~/Desktop/Mac\ Dev\ Setup.app'
    if [[ "${HEADLESS:-0}" == "1" ]]; then
        sleep 5
        tart exec "${VM}" bash -lc 'pgrep -f MacDevSetupApp > /dev/null && echo "app is running in the VM"'
        tart exec "${VM}" bash -lc 'cd ~/Desktop/Mac\ Dev\ Setup.app/Contents/Resources/setup && ./.dots --dry-run --only=git brew > /dev/null && echo "bundled scripts run"'
        tart exec "${VM}" bash -lc '! sudo -n true 2> /dev/null && echo "sudo asks for a password"'
    else
        echo "The app is open in the VM window. Shut the VM down when you are done."
        wait
    fi
    exit
fi

# Sparkle update check (Sparkle needs http/https): build 0.0.1 and 0.0.2 with a feed served inside the VM, let 0.0.1 update itself
# silently on quit, then repeat with a tampered zip that must be refused.
if [[ "${1:-}" == "--update" ]]; then
    share="$(mktemp -d)"
    trap 'cleanup; rm -rf "${share}"' EXIT
    feed=/Users/admin/feed
    app="${REPO}/MacDevSetup/.build/Mac Dev Setup.app"
    sign_update="${REPO}/MacDevSetup/.build/xcode/SourcePackages/artifacts/sparkle/Sparkle/bin/sign_update"
    served=http://127.0.0.1:8765
    export FEED_URL="${served}/appcast.xml"
    VERSION=0.0.1 BUILD_NUMBER=1 "${REPO}/scripts/build-app" --release
    ditto "${app}" "${share}/old/Mac Dev Setup.app"
    VERSION=0.0.2 BUILD_NUMBER=2 "${REPO}/scripts/build-app" --release
    (cd "$(dirname "${app}")" && ditto -c -k --keepParent "Mac Dev Setup.app" "${share}/good/Mac-Dev-Setup-0.0.2.zip")
    mkdir -p "${share}/bad"
    cp "${share}/good/Mac-Dev-Setup-0.0.2.zip" "${share}/bad/"
    printf 'X' | dd of="${share}/bad/Mac-Dev-Setup-0.0.2.zip" bs=1 seek=5000 conv=notrunc 2> /dev/null
    sig="$("${sign_update}" -p "${share}/good/Mac-Dev-Setup-0.0.2.zip")"
    len="$(stat -f %z "${share}/good/Mac-Dev-Setup-0.0.2.zip")"
    for kind in good bad; do
        "${REPO}/scripts/appcast" 0.0.2 2 "${served}/Mac-Dev-Setup-0.0.2.zip" "${len}" "${sig}" \
            "https://example.com" > "${share}/${kind}/appcast.xml"
    done
    tart clone "${IMAGE}" "${VM}"
    tart run "${VM}" --no-graphics --dir="share:${share}:ro" &
    wait_for_vm
    # One web server for both runs; only the files it serves change.
    tart exec "${VM}" bash -lc "mkdir -p ${feed} && cd ${feed} && (nohup python3 -m http.server 8765 --bind 127.0.0.1 > /dev/null 2>&1 &) && sleep 2"
    for kind in good bad; do
        echo "== ${kind} update"
        # The old app as a user would have it after "Open Anyway"; the feed and zip as downloads.
        tart exec "${VM}" bash -lc "rm -rf ~/Applications/Mac\ Dev\ Setup.app ${feed}/* && mkdir -p ~/Applications &&
            cp -RX '/Volumes/My Shared Files/share/old/Mac Dev Setup.app' ~/Applications/ &&
            cp -X '/Volumes/My Shared Files/share/${kind}'/* ${feed}/ &&
            curl -sf ${served}/appcast.xml > /dev/null && echo 'feed is served' &&
            defaults delete io.github.rajthakar70.macdevsetup 2> /dev/null;
            defaults write io.github.rajthakar70.macdevsetup SUHasLaunchedBefore -bool true &&
            defaults write io.github.rajthakar70.macdevsetup SUEnableAutomaticChecks -bool true &&
            defaults write io.github.rajthakar70.macdevsetup SUAutomaticallyUpdate -bool true &&
            open ~/Applications/Mac\ Dev\ Setup.app && sleep 30 &&
            osascript -e 'quit app \"Mac Dev Setup\"'; sleep 20
            echo \"version now: \$(defaults read ~/Applications/Mac\ Dev\ Setup.app/Contents/Info.plist CFBundleShortVersionString)\"
            echo \"quarantine: \$(xattr -p com.apple.quarantine ~/Applications/Mac\ Dev\ Setup.app 2>&1 | head -1)\"
            open ~/Applications/Mac\ Dev\ Setup.app && sleep 5 && pgrep -f MacDevSetupApp > /dev/null && echo 'relaunched app runs'
            pkill -f MacDevSetupApp
            [[ -n \"${DEBUG:-}\" ]] && log show --last 3m --style compact --predicate 'subsystem CONTAINS[c] \"sparkle\" OR process CONTAINS[c] \"autoupdate\" OR (process == \"MacDevSetupApp\" AND messageType >= 16)' | tail -40; true"
    done
    exit
fi

tart clone "${IMAGE}" "${VM}"
trap cleanup EXIT
tart run "${VM}" --no-graphics --dir="repo:${REPO}:ro" &
wait_for_vm

# Work on a copy so the VM can't change your checkout.
tart exec "${VM}" bash -lc "cp -RX '/Volumes/My Shared Files/repo' ~/dots && cd ~/dots && ${CMD}"
