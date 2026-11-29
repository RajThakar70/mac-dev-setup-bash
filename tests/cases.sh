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
out="$(dry --only=git --only=iterm2 brew)"
check "brew keeps chosen formula" has "${out}" 'brew "git"'
check "brew keeps chosen cask" has "${out}" 'cask "iterm2"'
check "brew drops the rest" lacks "${out}" 'brew "vim"'
check "brew selection upgrades nothing else" lacks "${out}" 'brew upgrade'
check "brew allows optional (commented) entries" has "$(dry --only=node brew)" 'brew "node"'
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
check "the existing Dock id still works" has "$(filter_sections scripts/macos.sh 'Dock, Dashboard, and hot corners' 2>/dev/null)" 'autohide -bool true'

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

echo "bootstrap copies only dotfiles"
mkdir -p "${TMP}/home"
HOME="${TMP}/home" ./.dots --yes bootstrap > /dev/null 2>&1
for f in AGENTS.md CLAUDE.md knowledge design .claude scripts MacDevSetup; do
    check "does not copy $f" test ! -e "${TMP}/home/$f"
done

[[ ${failures} -eq 0 ]] || { echo "${failures} case(s) failed."; exit 1; }
echo "All cases passed."
