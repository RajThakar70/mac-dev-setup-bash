# Testing

| Where | Command | Changes the machine? |
| --- | --- | --- |
| Behaviour cases | `tests/cases.sh` | No |
| Lint, shells, throwaway HOME (includes the cases) | `tests/smoke.sh` | No |
| Smoke test + zsh setup in a disposable VM | `tests/vm.sh` | Only the VM |
| Real installs, checked (VM cases 1-4, 6, 7, 9) | `tests/vm.sh tests/vm-cases.sh` | Only the VM |

## VM test cases

Cases 5, 8 and 10 are manual: `KEEP=1 tests/vm.sh '<command>'`. The base image already has Homebrew, so installing Homebrew itself is not covered.

| # | Command | Expected |
| --- | --- | --- |
| 1 | `./.dots --yes bootstrap` | Dotfiles in `~`; replaced files in `~/.dotfiles-backup/`; no repo notes or scripts copied |
| 2 | `./.dots --yes zsh` | Oh My Zsh and plugins load; a new login shell prints no errors |
| 3 | `DEFAULT_SHELL=bash ./.dots --yes bash` | Login shell is Homebrew Bash 5; `git <Tab>` completes |
| 4 | `./.dots --yes --only=git --only=iterm2 brew` | Only those two (and dependencies) are added |
| 5 | `./.dots --yes brew` | `brew bundle check --file=Brewfile` succeeds |
| 6 | `./.dots --yes --only=Finder osx` | Finder shows hidden files; Dock settings unchanged |
| 7 | `./.dots --yes --only=redis datastores` | `brew services start redis`, then `redis-cli ping` gives PONG |
| 8 | `./.dots --yes osxprep` | Updates and Command Line Tools complete; re-run is safe |
| 9 | Run case 2 twice | Second run succeeds without reinstalling |
| 10 | Case 4 with the network off | Exits non-zero and says what failed |
