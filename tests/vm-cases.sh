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
login_shell() { dscl . -read "/Users/${USER}" UserShell | grep -qF "$1"; }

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
check "4 chosen brew items" ./.dots --yes --only=git --only=iterm2 brew
check "4 git and iTerm2 installed" brew list git iterm2
check "4 nothing else added" bash -c '! brew list vim'
dock_before="$(defaults read com.apple.dock 2>/dev/null | grep -E 'tilesize|autohide')"
check "6 Finder section" ./.dots --yes --only=Finder osx
check "6 hidden files shown" bash -c '[[ "$(defaults read com.apple.finder AppleShowAllFiles)" == 1 ]]'
check "6 Dock unchanged" test "$(defaults read com.apple.dock 2>/dev/null | grep -E 'tilesize|autohide')" = "${dock_before}"
check "7 redis only" ./.dots --yes --only=redis datastores
check "7 redis answers" bash -c 'brew services start redis && sleep 5 && redis-cli ping | grep -q PONG'

echo "${failures} failure(s)."
[[ ${failures} -eq 0 ]]
