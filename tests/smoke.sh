#!/usr/bin/env bash
# Safe smoke test: never touches your real home folder or installs anything.
#
#   tests/smoke.sh
#
# 1. Lints every script with shellcheck (if installed) and syntax-checks the
#    zsh files.
# 2. Runs `.dots --dry-run all` to check the step wiring.
# 3. Bootstraps the dotfiles into a throwaway HOME, then starts interactive
#    Bash and zsh login shells there and fails if either prints an error.
# 4. Checks that the shared aliases/functions exist in both shells.
#
# Works on macOS and Linux (CI runs it on both).

set -uo pipefail

REPO="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
cd "${REPO}" || exit 1

failures=0
pass() { printf '  \033[32mok\033[0m   %s\n' "$*"; }
fail() { printf '  \033[31mFAIL\033[0m %s\n' "$*"; failures=$((failures + 1)); }
section() { printf '\n\033[1m%s\033[0m\n' "$*"; }

SCRIPTS=(scripts/sparkle-public-key scripts/appcast scripts/release-notes scripts/cask tests/vm.sh tests/vm-cases.sh .dots scripts/install.sh scripts/shell.sh scripts/macos.sh lib/common.sh tests/smoke.sh tests/cases.sh)
SHARED=(.bash_profile .bashrc .exports .aliases .functions .bash_prompt)
ZSH_FILES=(.zshrc .zprofile .zsh_prompt)

section "Syntax"
for f in "${SCRIPTS[@]}" "${SHARED[@]}"; do
    if bash -n "$f" 2> /tmp/smoke-err; then pass "bash -n $f"; else fail "bash -n $f: $(cat /tmp/smoke-err)"; fi
done
if command -v zsh > /dev/null; then
    for f in "${ZSH_FILES[@]}" .exports .aliases .functions; do
        if zsh -n "$f" 2> /tmp/smoke-err; then pass "zsh -n $f"; else fail "zsh -n $f: $(cat /tmp/smoke-err)"; fi
    done
else
    echo "  (zsh not installed, skipping zsh checks)"
fi

section "shellcheck"
if command -v shellcheck > /dev/null; then
    if shellcheck -x -s bash "${SCRIPTS[@]}"; then pass "setup scripts"; else fail "setup scripts (see above)"; fi
    if shellcheck -s bash -S error "${SHARED[@]}"; then pass "bash dotfiles (errors only)"; else fail "bash dotfiles"; fi
else
    echo "  (shellcheck not installed: brew install shellcheck)"
fi

section "Dry run"
if out="$(./.dots --dry-run all 2>&1)"; then
    pass ".dots --dry-run all"
else
    fail ".dots --dry-run all"; echo "${out}"
fi
if ./.dots nonsense > /dev/null 2>&1; then fail ".dots rejects unknown steps"; else pass ".dots rejects unknown steps"; fi

section "Behaviour cases"
if tests/cases.sh; then pass "tests/cases.sh"; else fail "tests/cases.sh (see above)"; fi

section "Bootstrap into a throwaway HOME"
FAKE_HOME="$(mktemp -d)"
trap 'rm -rf "${FAKE_HOME}"' EXIT
mkdir -p "${FAKE_HOME}/.aws"
echo "real-key" > "${FAKE_HOME}/.aws/credentials"
echo "old" > "${FAKE_HOME}/.aliases"

if HOME="${FAKE_HOME}" ./.dots --yes bootstrap > /tmp/smoke-out 2>&1; then
    pass "bootstrap ran"
else
    fail "bootstrap: $(cat /tmp/smoke-out)"
fi
for f in .bash_profile .zshrc .zprofile .zsh_prompt .aliases .functions .exports .gitconfig .vimrc; do
    if [[ -f "${FAKE_HOME}/$f" ]]; then pass "copied $f"; else fail "missing $f"; fi
done
for f in scripts .dots Brewfile README.md lib/common.sh; do
    if [[ -e "${FAKE_HOME}/$f" ]]; then fail "should not copy $f"; else pass "did not copy $f"; fi
done
if grep -qx "real-key" "${FAKE_HOME}/.aws/credentials"; then pass "kept existing AWS credentials"; else fail "overwrote AWS credentials"; fi
if ls "${FAKE_HOME}"/.dotfiles-backup/*/.aliases > /dev/null 2>&1; then pass "backed up replaced .aliases"; else fail "no backup of .aliases"; fi

# Oh My Zsh, so .zshrc runs the same way it will on a real Mac.
if command -v zsh > /dev/null && command -v git > /dev/null; then
    git clone -q --depth 1 https://github.com/ohmyzsh/ohmyzsh.git "${FAKE_HOME}/.oh-my-zsh" 2> /dev/null \
        || echo "  (could not download Oh My Zsh; zsh checks run without it)"
fi

section "Shells start cleanly"
check_shell() {
    local name="$1"; shift
    local err
    err="$(cd "${FAKE_HOME}" && env -i HOME="${FAKE_HOME}" TERM=xterm-256color PATH="/usr/bin:/bin:/usr/sbin:/sbin" USER="${USER:-test}" \
        "$@" 2>&1 > /dev/null)"
    # Ignore noise from running without a real terminal / locale (CI,
    # containers) and the expected warning when Oh My Zsh couldn't download.
    err="$(grep -vE 'Oh My Zsh not found|no job control|terminal process group|can.t open terminal|setlocale|^logout$' <<< "${err}")"
    # Linux CI only: the runner's own zsh folders are group-writable, so compinit stops.
    [[ "$(uname)" == Linux ]] && err="$(grep -v 'compinit: initialization aborted' <<< "${err}")"
    if [[ -z "${err}" ]]; then pass "${name} starts with no errors"; else fail "${name} printed: ${err}"; fi
}
check_shell "bash login shell" bash -l -i -c 'exit'
command -v zsh > /dev/null && check_shell "zsh login shell" zsh -l -i -c 'exit'

section "Shared aliases and functions"
for sh in bash zsh; do
    command -v "${sh}" > /dev/null || continue
    for name in g la mkd calc server tre reload; do
        if (cd "${FAKE_HOME}" && env -i HOME="${FAKE_HOME}" TERM=xterm-256color PATH="/usr/bin:/bin" USER="${USER:-test}" \
            "${sh}" -l -i -c "type ${name}" > /dev/null 2>&1); then
            pass "${sh}: ${name}"
        else
            fail "${sh}: ${name} not defined"
        fi
    done
done

echo ""
if [[ ${failures} -eq 0 ]]; then
    printf '\033[32mAll checks passed.\033[0m\n'
else
    printf '\033[31m%d check(s) failed.\033[0m\n' "${failures}"
    exit 1
fi
