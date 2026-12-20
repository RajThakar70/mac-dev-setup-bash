#!/usr/bin/env bash
# Behaviour tests for .dots. Dry runs and throwaway copies only; installs nothing.
set -uo pipefail
REPO="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
cd "${REPO}" || exit 1

TMP="$(mktemp -d)"
trap 'rm -rf "${TMP}"' EXIT

# Stubs for commands that could change the machine, in case a dry run leaks.
mkdir -p "${TMP}/bin"
for c in sudo osascript defaults killall curl; do
    printf '#!/bin/sh\necho "%s $*" >> "%s/leaks"\n' "$c" "${TMP}" > "${TMP}/bin/$c"
    chmod +x "${TMP}/bin/$c"
done
command -v brew > /dev/null 2>&1 || { printf '#!/bin/sh\nexit 1\n' > "${TMP}/bin/brew"; chmod +x "${TMP}/bin/brew"; }
export PATH="${TMP}/bin:${PATH}"

failures=0
check() { # check "name" command...
    local name="$1"; shift
    if "$@" > /dev/null 2>&1; then printf '  ok   %s\n' "${name}"
    else printf '  FAIL %s\n' "${name}"; failures=$((failures + 1)); fi
}
has()   { grep -qF -- "$2" <<< "$1"; }
lacks() { [[ -n "$1" ]] && ! grep -qF -- "$2" <<< "$1"; }
dry()   { ./.dots --dry-run "$@" 2>&1; }

echo "macOS defaults respect dry-run"
# The script's real preamble (everything before the first section) plus a marker,
# so a broken guard can't apply real settings.
mkdir -p "${TMP}/repo/scripts" && cp -R lib "${TMP}/repo/"
src=scripts/macos.sh; [[ -f ${src} ]] || src=osx.sh
{ awk '/^##########/{exit} {print}' "${src}"; echo "touch '${TMP}/applied'"; } > "${TMP}/repo/scripts/macos.sh"
(cd "${TMP}/repo" && DRY_RUN=1 DOTS_DIR="${TMP}/repo" bash scripts/macos.sh) > /dev/null 2>&1
check "dry run stops before applying" test ! -e "${TMP}/applied"
check "dry run calls no system commands" test ! -e "${TMP}/leaks"

echo "choosing items"
out="$(dry --only=git --only=ghostty brew)"
check "brew keeps chosen formula" has "${out}" 'brew "git"'
check "brew keeps chosen cask" has "${out}" 'cask "ghostty"'
check "brew drops the rest" lacks "${out}" 'brew "vim"'
check "brew selection upgrades nothing else" lacks "${out}" 'brew upgrade'
check "brew allows optional (commented) entries" has "$(dry --only=node brew)" 'brew "node"'
check "brew offers both coding fonts" has "$(dry --only=font-fira-code --only=font-jetbrains-mono brew)" 'cask "font-jetbrains-mono"'
out="$(dry --only=redis datastores)"
check "datastores installs chosen" has "${out}" 'brew install redis'
check "datastores skips the rest" lacks "${out}" 'mysql'
check "datastores selection cleans up nothing else" lacks "${out}" 'brew cleanup'
check "datastores full run cleans up" has "$(dry datastores)" 'brew cleanup'
check "datastores brew update can be skipped" lacks "$(SKIP_BREW_UPDATE=1 dry --only=redis datastores)" 'brew update'
check "mysql brings Workbench" has "$(dry --only=mysql datastores)" 'mysqlworkbench'
out="$(dry --only=zsh-autosuggestions zsh)"
check "zsh installs chosen plugin" has "${out}" 'brew install zsh-autosuggestions'
check "zsh skips Oh My Zsh" lacks "${out}" 'tools/'
out="$(dry --only=bash bash)"
check "bash skips completion" lacks "${out}" 'brew install bash-completion@2'
check "osxprep can skip updates" lacks "$(dry --only=xcode osxprep)" 'softwareupdate --install --all'
check "osx lists only chosen section" has "$(dry --only=Finder osx)" 'would apply: Finder'
check "osx leaves other sections out" lacks "$(dry --only=Finder osx)" 'would apply: Dock'
check "osx can select Chrome" has "$(dry --only='Google Chrome' osx)" 'would apply: Google Chrome'
out="$(dry --only=Spotlight --only='Time Machine' --only='Activity Monitor' osx)"
for name in Spotlight 'Time Machine' 'Activity Monitor'; do
    check "osx can select ${name}" has "${out}" "would apply: ${name}"
done

echo "bad input"
rejects() { ! ./.dots --dry-run "$@"; }
check "brew leaves shell packages to the shell steps" rejects --only=zsh-completions brew
check "unknown item" rejects --only=nope brew
check "empty item" rejects --only= brew
check "two steps with --only" rejects --only=git brew zsh
check "bootstrap takes no items" rejects --only=x bootstrap
check "osx rejects removed Safari section" rejects --only='Safari & WebKit' osx
check "ONLY from the environment is ignored" has "$(ONLY=redis dry datastores)" 'brew install mysql'

echo "osx sections"
# shellcheck source=../lib/common.sh
source lib/common.sh
finder="$(filter_sections scripts/macos.sh Finder 2>/dev/null)"
check "filter keeps Finder" has "${finder}" 'com.apple.finder'
check "filter drops Screen" lacks "${finder}" 'com.apple.screencapture'
check "filter keeps the closing step" has "${finder}" 'killall'
broken=""
while IFS= read -r name; do
    filter_sections scripts/macos.sh "${name}" | bash -n 2>/dev/null || broken="${broken} ${name};"
done < <(section_names scripts/macos.sh 2>/dev/null)
check "every section parses on its own${broken}" test -z "${broken}"
check "the existing Dock id still works" has "$(filter_sections scripts/macos.sh 'Dock, Dashboard, and hot corners' 2>/dev/null)" 'com.apple.dock autohide'

check "osx can select Editors" has "$(dry --only=Editors osx)" 'would apply: Editors'

echo "fonts and Dracula"
font_in() { mkdir -p "${TMP}/fonts/$1"; shift; for f in "$@"; do touch "${TMP}/fonts/${f}"; done; }
font_in none
font_in jb jb/JetBrainsMono-Regular.ttf
font_in both both/JetBrainsMono-Regular.ttf both/FiraCode-Regular.ttf
check "no coding font" test -z "$(FONT_DIRS="${TMP}/fonts/none" theme_font)"
check "JetBrains Mono alone" test "$(FONT_DIRS="${TMP}/fonts/jb" theme_font)" = "JetBrains Mono"
check "Fira Code wins over JetBrains Mono" test "$(FONT_DIRS="${TMP}/fonts/both" theme_font)" = "Fira Code"
json="${TMP}/json/settings.json"
mkdir -p "${TMP}/json"
printf '// user settings\n{\n    "a.b": 1,\n    "editor.fontFamily": "Menlo"\n}\n' > "${json}"
json_set "${json}" editor.fontFamily "Fira Code" workbench.colorTheme "Dracula Theme" > /dev/null 2>&1
got() { python3 -c 'import json,sys; print(json.load(open(sys.argv[1])).get(sys.argv[2]))' "${json}" "$1"; }
check "json_set adds a key" test "$(got workbench.colorTheme)" = "Dracula Theme"
check "json_set replaces a key" test "$(got editor.fontFamily)" = "Fira Code"
check "json_set keeps other keys" test "$(got a.b)" = "1"
check "json_set keeps a backup" test -s "${json}.bak"
rm -f "${json}"
json_set "${json}" workbench.colorTheme "Dracula Theme" > /dev/null 2>&1
check "json_set creates a missing file" test "$(got workbench.colorTheme)" = "Dracula Theme"
printf '{ "a": 1, }\n' > "${json}"
check "json_set refuses unparsable JSON" bash -c "source lib/common.sh; ! json_set '${json}' k v"
check "json_set leaves unparsable JSON alone" test "$(cat "${json}")" = '{ "a": 1, }'
conf="${TMP}/ghostty/config"
mkdir -p "${TMP}/ghostty"
printf '# mine\nfont-size = 14\ntheme = Nord\n' > "${conf}"
conf_set "${conf}" theme Dracula font-family "Fira Code" > /dev/null 2>&1
check "conf_set replaces a key" grep -qx "theme = Dracula" "${conf}"
check "conf_set adds a key" grep -qx "font-family = Fira Code" "${conf}"
check "conf_set keeps other lines" bash -c "grep -qx '# mine' '${conf}' && grep -qx 'font-size = 14' '${conf}'"
check "conf_set leaves no duplicate" test "$(grep -c '^theme' "${conf}")" = 1
check "conf_set keeps a backup" test -s "${conf}.bak"
conf_set "${TMP}/ghostty/new/config" theme Dracula > /dev/null 2>&1
check "conf_set creates a missing file" grep -qx "theme = Dracula" "${TMP}/ghostty/new/config"
check "Terminal profile is a plist" python3 -c 'import plistlib,sys; plistlib.load(open(sys.argv[1], "rb"))' init/Dracula.terminal

echo "a real selection runs only that section (fake sections, stubbed sudo)"
{ awk '/^##########/{exit} {print}' scripts/macos.sh
  for n in Alpha Beta; do printf '##########\n# %s #\n##########\ntouch "%s/ran-%s"\n' "$n" "${TMP}" "$n"; done
} > "${TMP}/repo/scripts/macos.sh"
(cd "${TMP}/repo" && ONLY=Alpha DOTS_DIR="${TMP}/repo" bash scripts/macos.sh) > /dev/null 2>&1
check "chosen section ran" test -e "${TMP}/ran-Alpha"
check "other section did not" test ! -e "${TMP}/ran-Beta"

echo "passwordless sudo works without a terminal"
mkdir -p "${TMP}/sudo"
# Like sudo with NOPASSWD and no terminal: -n works, -v wants a password.
printf '#!/bin/sh\n[ "$1" = -n ]\n' > "${TMP}/sudo/sudo"; chmod +x "${TMP}/sudo/sudo"
check "no password prompt needed" env PATH="${TMP}/sudo:${PATH}" bash -c 'source lib/common.sh; DRY_RUN=0; sudo_keepalive' 

echo "app mode: sudo goes through the askpass helper"
mkdir -p "${TMP}/ask"
printf '#!/bin/sh\necho "$*" >> "%s/sudo-args"\n[ -z "$FAIL_SUDO" ]\n' "${TMP}" > "${TMP}/ask/sudo"; chmod +x "${TMP}/ask/sudo"
printf '#!/bin/sh\nexit 1\n' > "${TMP}/ask/softwareupdate"; chmod +x "${TMP}/ask/softwareupdate"
asked() { : > "${TMP}/sudo-args"; env PATH="${TMP}/ask:${PATH}" SUDO_ASKPASS=/bin/false bash -c "source lib/common.sh; $1"; cat "${TMP}/sudo-args"; }
check "sudo uses the helper" test "$(asked 'sudo true')" = "-A true"
check "sudo -n is left alone" test "$(asked 'sudo -n true')" = "-n true"
check "no password asked up front" test -z "$(asked sudo_keepalive)"
check "a failed macOS update is reported" env PATH="${TMP}/ask:${PATH}" SUDO_ASKPASS=/bin/false FAIL_SUDO=1 ONLY=updates bash -c '! scripts/install.sh osxprep'

echo "Apple updates (fake softwareupdate, real one never runs)"
mkdir -p "${TMP}/full"
# --list output as seen in a macOS 26.6 VM, plus Command Line Tools.
printf '%s\n' 'Software Update Tool' '' 'Software Update found the following new or updated software:' \
    '* Label: Safari27.2TahoeAuto-27.2' '	Title: Safari, Version: 27.2, Size: 250130KiB, Recommended: YES, ' \
    '* Label: macOS Tahoe 26.7.3-25G342' '	Title: macOS Tahoe 26.7.3, Version: 26.7.3, Size: 3107325KiB, Recommended: YES, Action: restart, ' \
    '* Label: macOS 27.2.1-26B131' '	Title: macOS 27.2.1, Version: 27.2.1, Size: 11188513KiB, Recommended: YES, Action: restart, ' \
    '* Label: Command Line Tools for Xcode 27.2-27.2' '	Title: Command Line Tools for Xcode 27.2, Version: 27.2, Size: 521120KiB, Recommended: YES, ' \
    > "${TMP}/su-list"
printf '#!/bin/sh\ncase "$1" in -n|-v) exit 0 ;; -A) shift ;; esac\nexec "$@"\n' > "${TMP}/full/sudo"
# With LOW set, the install says what softwareupdate prints when space is short; it still exits 0.
printf '#!/bin/sh\n[ "$1" = --list ] && exec cat "%s/su-list"\nprintf "%%s|" "$@" >> "%s/su-args"; echo >> "%s/su-args"\n[ -n "$LOW" ] && echo "Not enough free disk space: a total of 21.71 GB is required." >&2\necho "Software Update Tool"\nexit "${SU_EXIT:-0}"\n' \
    "${TMP}" "${TMP}" "${TMP}" > "${TMP}/full/softwareupdate"
printf '#!/bin/sh\necho "$ANSWER"\n' > "${TMP}/full/osascript"
printf '#!/bin/sh\necho 26.6.2\n' > "${TMP}/full/sw_vers"
printf '#!/bin/sh\nexit 0\n' > "${TMP}/full/xcode-select"
chmod +x "${TMP}/full/"*
check "update labels: Command Line Tools" test "$(update_labels clt 26 < "${TMP}/su-list")" = 'Command Line Tools for Xcode 27.2-27.2'
check "update labels: macOS skips the major upgrade" test "$(update_labels macos 26 < "${TMP}/su-list" | tr '\n' ';')" = 'Safari27.2TahoeAuto-27.2;macOS Tahoe 26.7.3-25G342;'
# Output goes through a file: sudo_keepalive's background loop would hold a pipe open.
# PICK is the --only item (default updates; empty means none).
full() {
    : > "${TMP}/su-args"
    env PATH="${TMP}/full:${PATH}" ONLY="${PICK-updates}" scripts/install.sh osxprep > "${TMP}/full.out" 2>&1
    echo "exit=$?"; cat "${TMP}/full.out" "${TMP}/su-args"
}
out="$(full < /dev/null)"
check "macOS updates install by label" has "${out}" '--install|Safari27.2TahoeAuto-27.2|macOS Tahoe 26.7.3-25G342|'
check "macOS updates skip the next major macOS" lacks "${out}" 'macOS 27.2.1'
check "macOS updates leave out Command Line Tools" lacks "${out}" 'Command Line Tools for Xcode'
out="$(PICK=xcode full < /dev/null)"
check "installed Command Line Tools get updated" has "${out}" '--install|Command Line Tools for Xcode 27.2-27.2|'
check "Command Line Tools alone install no macOS update" lacks "${out}" 'macOS Tahoe'
out="$(PICK='' ASSUME_YES=1 full < /dev/null)"
check "osxprep --yes updates Command Line Tools" has "${out}" 'Command Line Tools for Xcode 27.2-27.2'
check "osxprep --yes leaves macOS alone" lacks "${out}" 'macOS Tahoe'
check "osxprep asks about macOS updates" has "$(echo n | PICK='' full)" 'Install macOS updates too'
check "osxprep: no means no macOS updates" lacks "$(echo n | PICK='' full)" 'macOS Tahoe'
check "osxprep: yes adds macOS updates" has "$(echo y | PICK='' full)" 'macOS Tahoe'
check "Command Line Tools update before macOS" test "$(echo y | PICK='' full | grep -o -e 'Command Line Tools for Xcode 27.2-27.2|' -e 'macOS Tahoe 26.7.3-25G342|' | head -1)" = 'Command Line Tools for Xcode 27.2-27.2|'
check "dry run prints the install" has "$(dry osxprep)" 'softwareupdate --install'
export LOW=1
out="$(ASSUME_YES=1 full < /dev/null)"
check "low space: says how much is needed" has "${out}" '21.71 GB needed'
check "low space: says how much is free" has "${out}" 'available'
check "low space with --yes skips with a warning" has "${out}" 'Skipping Apple updates'
check "low space with --yes carries on" has "${out}" 'exit=0'
check "low space asks before skipping" has "$(echo y | full)" 'Skip Apple updates and continue? [Y/n]'
check "low space: Enter skips" has "$(echo | full)" 'exit=0'
check "low space: n marks it failed" has "$(echo n | full)" 'exit=1'
# Status 3 tells the app the update was skipped; in Terminal a skip is a success.
check "app: dialog Skip reports status 3" has "$(SUDO_ASKPASS=/bin/false ASSUME_YES=1 ANSWER='Skip and Continue' full < /dev/null)" 'exit=3'
check "app: dialog Don't Skip marks it failed" has "$(SUDO_ASKPASS=/bin/false ASSUME_YES=1 ANSWER="Don't Skip" full < /dev/null)" 'exit=1'
dots_skip() { env PATH="${TMP}/full:${PATH}" ./.dots --yes --only=updates osxprep > "${TMP}/full.out" 2>&1 < /dev/null; echo "exit=$?"; }
check ".dots passes the skip on to the app" test "$(SUDO_ASKPASS=/bin/false ANSWER='Skip and Continue' dots_skip)" = 'exit=3'
check ".dots: Don't Skip is a failure" test "$(SUDO_ASKPASS=/bin/false ANSWER="Don't Skip" dots_skip)" = 'exit=1'
check ".dots: a skip in Terminal succeeds" test "$(dots_skip)" = 'exit=0'
unset LOW
# Only a skip may use 3, so softwareupdate's own 3 must not pass for one.
check "app: softwareupdate failing with 3 is a failure" has "$(SUDO_ASKPASS=/bin/false SU_EXIT=3 full < /dev/null)" 'exit=1'
check "enough space: no question" lacks "$(echo n | full)" 'Skip Apple updates'
check "enough space: success" has "$(echo n | full)" 'exit=0'
check "brew update can be skipped" lacks "$(SKIP_BREW_UPDATE=1 dry --only=git brew)" 'brew update'

echo "installer downloads"
mkdir -p "${TMP}/net"
printf '#!/bin/sh\necho "$*" >> "%s/downloads"\nexit 22\n' "${TMP}" > "${TMP}/net/curl"; chmod +x "${TMP}/net/curl"
net() { : > "${TMP}/downloads"; env PATH="${TMP}/net:/usr/bin:/bin" ZSH="${TMP}/no-omz" bash -c "source lib/common.sh; load_brew_env() { :; }; $1"; }
net 'DRY_RUN=1; ensure_homebrew' > /dev/null 2>&1
check "dry run downloads no Homebrew installer" test ! -s "${TMP}/downloads"
: > "${TMP}/downloads"
env PATH="${TMP}/net:${PATH}" ZSH="${TMP}/no-omz" ./.dots --dry-run --only=oh-my-zsh zsh > /dev/null 2>&1
check "dry run downloads no Oh My Zsh installer" test ! -s "${TMP}/downloads"
check "a failed download is reported" net '! remote_script https://example.invalid/x sh'
printf '#!/bin/sh\necho '\''echo "got $1 $NONINTERACTIVE"'\''\n' > "${TMP}/net/curl"
check "downloaded installer gets arguments and environment" test "$(net 'NONINTERACTIVE=1 remote_script u sh --flag')" = "got --flag 1"

echo "VM sweep deletes only stopped test VMs"
mkdir -p "${TMP}/tart"
cat > "${TMP}/tart/tart" <<EOF
#!/bin/sh
case "\$1" in
    list) printf '%s\n' 'Source Name Disk Size Accessed State' \
        'local dots-test-1 50 38 5 days ago stopped' \
        'local dots-test-2 50 32 1 minute ago running' \
        'local other-vm 50 20 2 days ago stopped' ;;
    delete) echo "\$2" >> "${TMP}/deleted" ;;
esac
EOF
chmod +x "${TMP}/tart/tart"
env PATH="${TMP}/tart:${PATH}" tests/vm.sh --sweep > /dev/null 2>&1
check "deletes a stopped test VM" grep -qx dots-test-1 "${TMP}/deleted"
check "keeps a running test VM" bash -c "! grep -qx dots-test-2 '${TMP}/deleted'"
check "keeps other VMs" bash -c "! grep -qx other-vm '${TMP}/deleted'"

echo "bootstrap copies only dotfiles"
mkdir -p "${TMP}/home"
HOME="${TMP}/home" ./.dots --yes bootstrap > /dev/null 2>&1
for f in AGENTS.md CLAUDE.md knowledge design .claude scripts MacDevSetup \
    .gvimrc .gitignore .hgignore .curlrc .gdbinit .aws .s3cfg .mrjob.conf bin/bash .obsidian; do
    check "does not copy $f" bash -c "[[ ! -e \"${TMP}/home/$f\" && ! -L \"${TMP}/home/$f\" ]]"
done
check "still creates the Vim backup folder" test -e "${TMP}/home/.vim/backups/.gitignore"

echo "toolbox tells AI tools what's installed (fake brew, throwaway HOME)"
tb="${TMP}/toolbox"; mkdir -p "${tb}/bin" "${tb}/prefix/opt/ripgrep/bin" "${tb}/prefix/opt/coreutils/bin" "${tb}/home/.claude" "${tb}/home/.codex"
touch "${tb}/prefix/opt/ripgrep/bin/rg"
for i in $(seq 1 20); do touch "${tb}/prefix/opt/coreutils/bin/g$i"; done
cat > "${tb}/brew.json" <<'JSON'
{"formulae": [
 {"name": "ripgrep", "desc": "Search tool like grep", "installed": [{"installed_on_request": true}]},
 {"name": "pcre2", "desc": "Regex library", "installed": [{"installed_on_request": false}]},
 {"name": "coreutils", "desc": "GNU utilities", "installed": [{"installed_on_request": true}]}],
 "casks": [
 {"token": "claude-code", "name": ["Claude Code"], "desc": "Terminal coding agent", "artifacts": [{"binary": ["claude"]}]},
 {"token": "ghostty", "name": ["Ghostty"], "desc": "Terminal emulator", "artifacts": [{"app": ["Ghostty.app"]}]}]}
JSON
printf '#!/bin/sh\ncase "$1" in --prefix) echo "%s/prefix";; info) cat "%s/brew.json";; esac\n' "${tb}" "${tb}" > "${tb}/bin/brew"
for c in brew claude codex; do [[ -e "${tb}/bin/$c" ]] || printf '#!/bin/sh\n' > "${tb}/bin/$c"; chmod +x "${tb}/bin/$c"; done
echo "my rules" > "${tb}/home/.claude/CLAUDE.md"
printf 'codex rules\n' > "${tb}/home/.codex/AGENTS.md"
toolbox() { HOME="${tb}/home" PATH="${tb}/bin:/usr/bin:/bin" bin/toolbox; }
toolbox > /dev/null 2>&1; toolbox > /dev/null 2>&1
md="${tb}/home/.config/ai/toolbox.md"
check "toolbox lists a formula with its command" grep -q 'ripgrep (rg): Search tool like grep' "${md}"
check "toolbox skips dependencies" bash -c "! grep -q pcre2 '${md}'"
check "toolbox shortens long command lists" grep -q 'coreutils (g1, .*, +' "${md}"
check "toolbox lists a cask with its command" grep -q 'Claude Code (claude): Terminal coding agent' "${md}"
check "toolbox lists an app" grep -q 'Ghostty: Terminal emulator' "${md}"
check "Claude imports it once, keeps own rules" test "$(grep -c '^@~/.config/ai/toolbox.md$' "${tb}/home/.claude/CLAUDE.md")" = 1 -a "$(head -1 "${tb}/home/.claude/CLAUDE.md")" = "my rules"
check "Codex gets one block, keeps own rules" test "$(grep -c 'toolbox:start' "${tb}/home/.codex/AGENTS.md")" = 1 -a "$(head -1 "${tb}/home/.codex/AGENTS.md")" = "codex rules"
check "Codex block holds the list" grep -q 'ripgrep (rg)' "${tb}/home/.codex/AGENTS.md"
check "Copilot left alone when not installed" test ! -e "${tb}/home/.copilot"
printf '#!/bin/sh\n' > "${tb}/bin/copilot"; chmod +x "${tb}/bin/copilot"; toolbox > /dev/null 2>&1
check "Copilot gets its own instructions file" grep -q 'ripgrep (rg)' "${tb}/home/.copilot/instructions/toolbox.instructions.md"
check "brew step refreshes the toolbox" has "$(dry --only=git brew)" 'toolbox'

echo "osx overrides (real Dock section, stubbed commands, throwaway HOME)"
cp scripts/macos.sh "${TMP}/repo/scripts/macos.sh"
mkdir -p "${TMP}/home"
# SUDO_ASKPASS skips the keepalive loop; the stubbed sudo always succeeds.
dock() {
    : > "${TMP}/leaks"
    (cd "${TMP}/repo" && env "$@" HOME="${TMP}/home" SUDO_ASKPASS=/bin/false ONLY='Dock, Dashboard, and hot corners' \
        DOTS_DIR="${TMP}/repo" bash scripts/macos.sh) > /dev/null 2>&1
    cat "${TMP}/leaks"
}
check "override reaches defaults" has "$(dock OSX_DOCK_AUTOHIDE=false)" 'defaults write com.apple.dock autohide -bool false'
check "skip leaves a setting alone" lacks "$(dock OSX_DOCK_MRU_SPACES=skip)" 'mru-spaces'
check "no override keeps today's value" has "$(dock)" 'defaults write com.apple.dock autohide -bool true'
# Only the Terminal script fails here; every other setting in the section is skipped.
mkdir -p "${TMP}/noauto"
printf '#!/bin/sh\nexit 1\n' > "${TMP}/noauto/osascript"; chmod +x "${TMP}/noauto/osascript"
out="$(cd "${TMP}/repo" && env PATH="${TMP}/noauto:${PATH}" HOME="${TMP}/home" SUDO_ASKPASS=/bin/false ONLY='Terminal & Ghostty' \
    OSX_TERMINAL_UTF_ONLY=skip OSX_GHOSTTY_DRACULA=skip OSX_GHOSTTY_CONFIRM_CLOSE=skip \
    DOTS_DIR="${TMP}/repo" bash scripts/macos.sh 2>&1)"
check "refused Terminal permission is reported" has "${out}" 'Could not set the Dracula profile in Terminal'
# shellcheck disable=SC2088
check "osx_path expands ~" test "$(osx_path '~/My Shots')" = "${HOME}/My Shots"

echo "dotfiles"
check "Bash prompt prints nothing when loaded" test -z "$(TERM=xterm-256color bash -c 'source ./.bash_prompt' 2>&1)"

echo "release helpers"
feed="$(scripts/appcast 1.2.3 42 'https://example.com/v1.2.3/Mac-Dev-Setup-1.2.3.zip' 1234 'abc==' 'https://example.com/tag/v1.2.3' 2>&1)"
if command -v xmllint > /dev/null 2>&1; then check "appcast is valid XML" xmllint --noout - <<< "${feed}"; fi
check "appcast has the shown version" has "${feed}" 'sparkle:shortVersionString>1.2.3<'
check "appcast has the build number" has "${feed}" 'sparkle:version>42<'
check "appcast points at the zip" has "${feed}" 'url="https://example.com/v1.2.3/Mac-Dev-Setup-1.2.3.zip"'
check "appcast carries the signature" has "${feed}" 'sparkle:edSignature="abc=="'
check "appcast carries the length" has "${feed}" 'length="1234"'
check "appcast links the notes" has "${feed}" 'sparkle:releaseNotesLink>https://example.com/tag/v1.2.3<'
rel="${TMP}/rel"
mkdir -p "${rel}" && git -C "${rel}" init -q
commit() { git -C "${rel}" -c user.name=t -c user.email=t@t commit -q --allow-empty -m "$1"; }
commit '[ADD] a'; git -C "${rel}" tag v0.1.0
commit '[FIX] b'; git -C "${rel}" tag v0.2.0
notes2="$(cd "${rel}" && "${REPO}/scripts/release-notes" v0.2.0 2>&1)"
notes1="$(cd "${rel}" && "${REPO}/scripts/release-notes" v0.1.0 2>&1)"
check "notes list commits since the last tag" has "${notes2}" '- [FIX] b'
check "notes leave out older commits" lacks "${notes2}" '[ADD] a'
check "first release lists all commits" has "${notes1}" '- [ADD] a'
if command -v openssl > /dev/null 2>&1; then
    openssl genpkey -algorithm ed25519 -out "${TMP}/ed.pem" 2> /dev/null
    seed="$(openssl pkey -in "${TMP}/ed.pem" -outform DER | tail -c 32 | base64)"
    pub="$(openssl pkey -in "${TMP}/ed.pem" -pubout -outform DER | tail -c 32 | base64)"
    check "public key comes from the signing key" test "$(printf '%s' "${seed}" | scripts/sparkle-public-key)" = "${pub}"
fi
cask="$(scripts/cask 1.2.3 deadbeef 2>&1)"
check "cask has the version" has "${cask}" 'version "1.2.3"'
check "cask has the checksum" has "${cask}" 'sha256 "deadbeef"'
check "cask installs the app" has "${cask}" 'app "Mac Dev Setup.app"'
check "cask leaves updates to Sparkle" has "${cask}" 'auto_updates true'
check "cask needs Sonoma" has "${cask}" 'depends_on macos: :sonoma'
check "cask downloads the release zip" has "${cask}" 'releases/download/v#{version}/Mac-Dev-Setup-#{version}.zip'
if command -v ruby > /dev/null 2>&1; then check "cask is valid Ruby" ruby -c - <<< "${cask}"; fi

echo "app icon"
if command -v iconutil > /dev/null; then # macOS-only tools; Linux CI skips these
    iconset="${TMP}/icon.iconset"
    iconutil -c iconset -o "${iconset}" design/icon/AppIcon.icns 2> /dev/null
    for size in 16 32 128 256 512; do
        check "icon has ${size}px" test -f "${iconset}/icon_${size}x${size}.png"
        check "icon has ${size}px @2x" test -f "${iconset}/icon_${size}x${size}@2x.png"
    done
    check "large icon is 1024px" has "$(sips -g pixelWidth design/icon/icon-1024.png 2>&1)" 'pixelWidth: 1024'
fi
check "app bundle explains why it controls Terminal" has "$(cat scripts/build-app)" '<key>NSAppleEventsUsageDescription</key>'
check "app bundle names the icon" has "$(cat scripts/build-app)" '<key>CFBundleIconFile</key><string>AppIcon</string>'

[[ ${failures} -eq 0 ]] || { echo "${failures} case(s) failed."; exit 1; }
echo "All cases passed."
