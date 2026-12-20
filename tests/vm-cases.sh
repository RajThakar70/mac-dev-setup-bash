#!/usr/bin/env bash
# Real installs, checked. ONLY for a throwaway VM:  tests/vm.sh tests/vm-cases.sh
set -uo pipefail
[[ "$(sysctl -n kern.hv_vmm_present 2>/dev/null)" == "1" ]] || { echo "Refusing: this is not a VM." >&2; exit 1; }
cd "$(dirname "${BASH_SOURCE[0]}")/.." || exit 1
eval "$(/opt/homebrew/bin/brew shellenv)"

failures=0
check() { # check "name" command...
    local name="$1"; shift
    if "$@" > /tmp/case.log 2>&1; then echo "PASS ${name}"
    else echo "FAIL ${name}"; tail -15 /tmp/case.log; failures=$((failures + 1)); fi
}
quiet_shell() {
    local err
    err="$("$1" -l -i -c exit 2>&1 > /dev/null | grep -vE 'no job control|terminal process group|^logout$')"
    echo "${err}"; [[ -z "${err}" ]]
}
login_shell() { [[ "$(dscl . -read "/Users/${USER}" UserShell)" == *"$1"* ]]; }

check "1 bootstrap" ./.dots --yes bootstrap
check "1 repo notes not copied" test ! -e "${HOME}/knowledge"
check "2 zsh setup" ./.dots --yes zsh
check "2 zsh starts clean" quiet_shell /bin/zsh
check "2 Oh My Zsh loads" /bin/zsh -l -i -c 'type omz'
check "9 zsh setup again" ./.dots --yes zsh
check "3 bash setup" env DEFAULT_SHELL=bash ./.dots --yes bash
check "3 login shell is Homebrew bash" login_shell /opt/homebrew/bin/bash
check "3 bash starts clean" quiet_shell /opt/homebrew/bin/bash
check "3 git completion" /opt/homebrew/bin/bash -l -i -c '_completion_loader git; complete -p git'
check "4 chosen brew items" ./.dots --yes --only=git --only=ghostty brew
check "4 git and Ghostty installed" brew list git ghostty
check "4 nothing else added" bash -c '! brew list vim'
dock_before="$(defaults read com.apple.dock 2>/dev/null | grep -E 'tilesize|autohide')"
check "6 Finder section" ./.dots --yes --only=Finder osx
check "6 hidden files shown" bash -c '[[ "$(defaults read com.apple.finder AppleShowAllFiles)" == 1 ]]'
check "6 Dock unchanged" test "$(defaults read com.apple.dock 2>/dev/null | grep -E 'tilesize|autohide')" = "${dock_before}"
check "7 redis only" ./.dots --yes --only=redis datastores
check "7 redis answers" bash -c 'brew services start redis && sleep 5 && redis-cli ping | grep -q PONG'

# The app's password flow: a real password is required and a helper supplies it, no terminal.
# (The stand-in answers with the base image's password, "admin".)
sudo grep -l NOPASSWD /etc/sudoers.d/* 2> /dev/null | while read -r f; do sudo rm "$f"; done
sudo sed -i '' '/NOPASSWD/d' /etc/sudoers 2> /dev/null
sudo -k
printf '#!/bin/sh\necho asked >> /tmp/asked\necho admin\n' > /tmp/askpass
printf '#!/bin/sh\nexit 1\n' > /tmp/cancel
chmod +x /tmp/askpass /tmp/cancel
app() { local helper="$1"; shift; sudo -k; env SUDO_ASKPASS="${helper}" "$@" < /dev/null; }
prompts() { wc -l < /tmp/asked | tr -d ' '; : > /tmp/asked; }
: > /tmp/asked
check "A1 password now required" bash -c '! sudo -n true'
check "A2 cancel fails the item" bash -c '! SUDO_ASKPASS=/tmp/cancel DEFAULT_SHELL=zsh ./.dots --yes --only=zsh-completions zsh < /dev/null'
check "A2 shell unchanged after cancel" login_shell /opt/homebrew/bin/bash
check "A3 shell change with helper" app /tmp/askpass env DEFAULT_SHELL=zsh ./.dots --yes --only=zsh-completions zsh
check "A3 login shell is zsh" login_shell /bin/zsh
echo "     password prompts for A3: $(prompts)"
check "A4 macOS section with helper" app /tmp/askpass ./.dots --yes --only=Screen osx
echo "     password prompts for A4: $(prompts)"
check "A5 brew item needs no password" app /tmp/cancel ./.dots --yes --only=pngcheck brew

echo "${failures} failure(s)."
[[ ${failures} -eq 0 ]]
