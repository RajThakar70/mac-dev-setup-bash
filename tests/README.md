# Testing

| Where | Command | Changes the machine? |
| --- | --- | --- |
| Behaviour cases | `tests/cases.sh` | No |
| Lint, shells, throwaway HOME (includes the cases) | `tests/smoke.sh` | No |
| Smoke test + zsh setup in a disposable VM | `tests/vm.sh` | Only the VM |
| Try the app in a VM window | `tests/vm.sh --app` | Only the VM |
| Delete leftover test VMs (also done at the start of every VM run) | `tests/vm.sh --sweep` | Deletes stopped `dots-test-*` VMs; the macOS image stays |
| Real installs, checked (VM cases 1-4, 6, 7, 9 and the password flow) | `tests/vm.sh tests/vm-cases.sh` | Only the VM |

## VM test cases

Cases 5, 8 and 10 are manual: `KEEP=1 tests/vm.sh '<command>'`. The base image already has Homebrew, so installing Homebrew itself is not covered.

| # | Command | Expected |
| --- | --- | --- |
| 1 | `./.dots --yes bootstrap` | Dotfiles in `~`; replaced files in `~/.dotfiles-backup/`; no repo notes or scripts copied |
| 2 | `./.dots --yes zsh` | Oh My Zsh and plugins load; a new login shell prints no errors |
| 3 | `DEFAULT_SHELL=bash ./.dots --yes bash` | Login shell is Homebrew Bash 5; `git <Tab>` completes |
| 4 | `./.dots --yes --only=git --only=ghostty brew` | Only those two (and dependencies) are added |
| 5 | `./.dots --yes brew` | `brew bundle check --file=Brewfile` succeeds |
| 6 | `./.dots --yes --only=Finder osx` | Finder shows hidden files; Dock settings unchanged |
| 7 | `./.dots --yes --only=redis datastores` | `brew services start redis`, then `redis-cli ping` gives PONG |
| 8 | `./.dots --yes osxprep` | Updates and Command Line Tools complete; re-run is safe |
| 9 | Run case 2 twice | Second run succeeds without reinstalling |
| 10 | Case 4 with the network off | Exits non-zero and says what failed |

## App test cases (`tests/vm.sh --app`, password: admin)

| # | Do | Expected |
| --- | --- | --- |
| A | Pick only Command Line Tools and Vim, then Install | Confirmation first; password dialog only if needed; both end "Installed" |
| B | Choose Bash 5, Install, press Cancel in the password dialog | That item says "Failed"; the rest still run |
| C | Same again, type the password | Login shell becomes Bash 5 |
| D | Press Stop during a long install | Current item "Failed", the rest "Queued"; Try Again runs just those, in order |
| E | Tick macOS defaults "Finder" only | One row; Finder shows hidden files afterwards |
| F | Quit the app mid-install, reopen | No script left running; a new install works |
| G | Change key repeat, untick one Dock row, then Install | `defaults read -g KeyRepeat` shows the value; the Dock setting is untouched |
| H | Hover or keyboard-focus an ⓘ button | Info popover opens with the description |
| I | Open the Tools page with the apps uninstalled | Icons show for every item |
| J | Type a screenshot folder, switch tab without pressing Return | The value is kept |
| K | Start a long install, then Mac Dev Setup > Check for Updates… with a newer build on the feed and choose Install and Relaunch | The menu item is disabled while installing; if an update is already waiting, the relaunch happens only after the install finishes |
| L | Pick Copy dotfiles and Vim, block `ghcr.io` and `formulae.brew.sh` in the VM's `/etc/hosts`, Install, then remove the block and press Try Again | Vim "Failed" with Try Again next to Done; the retry runs only Vim, the first error stays in the log, then "Installed" and no Try Again |
| M | Tick macOS updates (the base image has too little free space), Install, press Skip and Continue | The row says "Skipped", the footer counts `1 skipped`, and there is no Try Again |

## Update test (`tests/vm.sh --update`, automated)

Builds 0.0.1 and 0.0.2 (Release, ad-hoc signed), serves a feed from `127.0.0.1:8765` inside the VM, and lets 0.0.1 update itself silently on quit. Then repeats with a zip changed by one byte. `DEBUG=1` prints Sparkle's log.

Expected: `version now: 0.0.2` for the good zip, `0.0.1` for the bad one (log: "EdDSA signature does not match"); the updated app has no quarantine flag and relaunches. Passed 2026-12-06. Sparkle refuses `file://` feeds, so the feed must be http(s).
