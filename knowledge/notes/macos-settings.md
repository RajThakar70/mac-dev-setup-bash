---
type: note
summary: "Numbered list of everything scripts/macos.sh changes"
updated: 2026-12-20
module: macos-settings
---
# What `scripts/macos.sh` changes

Refer to a setting by its number when asking for a change. Update this file with the script. See [macOS review](../reports/2026-12-04-macos-settings-review.md) for current behavior and sources. The script has no commented-out settings left; numbers of deleted settings are not reused.

- **App:** on / off = offered in the app, ticked or not by default; "no" = only the CLI applies it. `./.dots osx` and `all` apply every section.
- **Var:** the `OSX_*` environment variable the app sets when a value is changed; unset means today's value, `skip` leaves the setting untouched. Action settings (no value) only take `skip`. Full list of values: `scripts/macos.sh`.
- `OSX_LOCALE=skip` also drops the currency (7.10). Toggles that aren't boolean take literals `on`/`off`, `1`/`0` or `nohidden`/`hidden`: 1.13 uses `on`/`off`, 3.1 uses `1`/`0`, 8.19 uses `nohidden`/`hidden`.
- From Terminal, set a value for one run: `OSX_KEY_REPEAT=6 ./.dots --only=… osx`.
- **Flags:** [sudo] needs the password. [unverified] the behavior or preference on macOS 27.2.1 is unverified. [review] worth a deliberate decision.

## Always runs, even with `--only`

- 0.1 Quits System Settings. [review]
- 0.2 Prepares admin access, even for sections that don't need it. The CLI may prompt upfront and the app uses its password helper.
- 0.3 At the end, force-quits Activity Monitor, cfprefsd, Dock, Finder, Google Chrome, SystemUIServer. [review] unsaved work in these apps can be lost.
- Nothing records the previous values, so there is no undo.

## 1. General UI/UX (app: on)

| No. | Change | Var | Flags |
| --- | --- | --- | --- |
| 1.4 | Sidebar icon size: medium | `OSX_SIDEBAR_ICON_SIZE` | |
| 1.5 | Near-instant window resize | `OSX_WINDOW_RESIZE_TIME` | |
| 1.6 | Save and print panels open expanded | `OSX_EXPAND_PANELS` | |
| 1.7 | New documents save to disk, not iCloud | `OSX_SAVE_TO_ICLOUD` | |
| 1.8 | Printer app quits when jobs finish | `OSX_PRINTER_QUIT_WHEN_DONE` | |
| 1.9 | Refresh application registrations for “Open With” (`lsregister -f -r -apps local,system,user`) | `OSX_REFRESH_OPEN_WITH` | |
| 1.10 | Show control characters in text views | `OSX_SHOW_CONTROL_CHARS` | [unverified] [review] |
| 1.11 | Help Viewer windows don't float | `OSX_HELP_VIEWER_NONFLOATING` | [unverified] |
| 1.12 | Login window clock shows host name and system info | `OSX_LOGIN_CLOCK_INFO` | [sudo] |
| 1.13 | Restart automatically after a freeze | `OSX_RESTART_ON_FREEZE` | [sudo] |
| 1.14 | Sleep after 60 minutes (`pmset -a sleep 60`) | `OSX_SLEEP_MINUTES` | [sudo] |
| 1.16 | Smart quotes off | `OSX_SMART_QUOTES` | |
| 1.17 | Smart dashes off | `OSX_SMART_DASHES` | |
| 1.18 | Resume off: apps don't reopen their windows after quitting | `OSX_RESUME_WINDOWS` | |

## 3. Screen (app: on)

| No. | Change | Var | Flags |
| --- | --- | --- | --- |
| 3.1 | Require password immediately after sleep or screen saver | `OSX_ASK_PASSWORD` | [unverified] check in System Settings; this is a security setting |
| 3.2 | Save screenshots to `~/Pictures/Screenshots` using the macOS 27 location key (folder is created) | `OSX_SCREENSHOT_DIR` | |
| 3.4 | No shadow in window screenshots | `OSX_SCREENSHOT_NO_SHADOW` | |
| 3.5 | Turn on font smoothing for this Mac | `OSX_FONT_SMOOTHING` | |

## 4. Spotlight (app: on)

| No. | Change | Var | Flags |
| --- | --- | --- | --- |
| 4.1 | `com.apple.Spotlight` results only for Applications, System Settings, Folders, PDF, Fonts. Off: Documents, Messages, Contacts, Events, Images, Bookmarks, Music, Movies, Presentations, Spreadsheets, Source, definitions, conversions, calculator, web search, suggestions | `OSX_SPOTLIGHT_RESULTS` | [unverified] [review] |
| 4.3 | Erase and rebuild the whole index | `OSX_SPOTLIGHT_REINDEX` | [sudo] [review] slow, heavy |

## 5. Time Machine (app: on)

| No. | Change | Var | Flags |
| --- | --- | --- | --- |
| 5.1 | Don't offer new disks as backup drives | `OSX_TIME_MACHINE_NO_NEW_DISKS` | |

## 6. Activity Monitor (app: on)

| No. | Change | Var |
| --- | --- | --- |
| 6.1 | Open the main window on launch | `OSX_ACTIVITY_MAIN_WINDOW` |
| 6.2 | Dock icon shows CPU usage | `OSX_ACTIVITY_DOCK_ICON` |
| 6.3 | Show all processes | `OSX_ACTIVITY_PROCESSES` |
| 6.4 | Sort by CPU usage | `OSX_ACTIVITY_SORT` |

## 7. Trackpad, mouse, keyboard, input (app: on)

| No. | Change | Var | Flags |
| --- | --- | --- | --- |
| 7.3 | Natural scrolling on | `OSX_NATURAL_SCROLL` | |
| 7.5 | Keyboard access to all dialog controls | `OSX_KEYBOARD_ACCESS` | |
| 7.6 | Ctrl + scroll zooms the screen, following keyboard focus | `OSX_SCROLL_ZOOM` | |
| 7.7 | Key repeat instead of the accent popup | `OSX_PRESS_AND_HOLD` | |
| 7.8 | Very fast key repeat (rate 1, delay 15) | `OSX_KEY_REPEAT`, `OSX_KEY_REPEAT_DELAY` | [review] |
| 7.9 | Auto-correct off | `OSX_AUTOCORRECT` | |
| 7.10 | Language English, US locale with dollars, inches, no metric units | `OSX_LANGUAGE`, `OSX_LOCALE`, `OSX_CURRENCY`, `OSX_UNITS` | [review] personal choice |

## 8. Finder (app: on)

| No. | Change | Var | Flags |
| --- | --- | --- | --- |
| 8.1 | Allow quitting Finder with ⌘Q | `OSX_FINDER_QUIT` | |
| 8.3 | New windows open Desktop | `OSX_FINDER_NEW_WINDOW` | |
| 8.4 | Desktop shows internal, external, server and removable drives | `OSX_DESKTOP_DRIVES` | |
| 8.5 | Show hidden files | `OSX_SHOW_HIDDEN_FILES` | [review] |
| 8.6 | Show all filename extensions | `OSX_SHOW_EXTENSIONS` | |
| 8.7 | Show path bar | `OSX_FINDER_PATH_BAR` | |
| 8.9 | Request full POSIX path in window title | `OSX_FINDER_POSIX_TITLE` | [unverified] |
| 8.10 | Search the current folder by default | `OSX_FINDER_SEARCH_SCOPE` | |
| 8.11 | No warning when changing an extension | `OSX_EXTENSION_WARNING` | [review] |
| 8.12 | Spring-loaded folders, 0.5 s delay | `OSX_SPRING_LOADING` | |
| 8.13 | No `.DS_Store` files on network volumes | `OSX_NO_NETWORK_DS_STORE` | |
| 8.14 | Open a window when a volume is mounted | `OSX_OPEN_ON_MOUNT` | |
| 8.15 | Icon views: item info, labels at bottom (desktop), snap to grid, spacing 50, icon size 24 | `OSX_FINDER_ICON_VIEW`, `OSX_FINDER_GRID_SPACING`, `OSX_FINDER_ICON_SIZE` | [review] 24 is very small |
| 8.16 | List view by default | `OSX_FINDER_VIEW` | |
| 8.17 | No warning before emptying the Trash | `OSX_TRASH_WARNING` | [review] |
| 8.18 | AirDrop over any network interface | `OSX_AIRDROP_ALL_INTERFACES` | [unverified] |
| 8.19 | Show `~/Library` | `OSX_SHOW_LIBRARY` | |
| 8.20 | Request expanded General, Open With and Sharing & Permissions in Get Info | `OSX_INFO_PANES` | [unverified] |
| 8.21 | Show status bar | `OSX_FINDER_STATUS_BAR` | |

## 9. Dock (app: on)

| No. | Change | Var | Flags |
| --- | --- | --- | --- |
| 9.4 | Spring loading for all Dock items | `OSX_DOCK_SPRING_LOAD` | |
| 9.5 | Dots under open apps | `OSX_DOCK_INDICATORS` | |
| 9.8 | Mission Control doesn't group windows by app | `OSX_MISSION_CONTROL_GROUP` | |
| 9.9 | Spaces keep their order | `OSX_DOCK_MRU_SPACES` | |
| 9.10 | Auto-hide the Dock | `OSX_DOCK_AUTOHIDE` | |

## 12. Terminal and Ghostty (app: on)

| No. | Change | Var | Flags |
| --- | --- | --- | --- |
| 12.1 | Terminal uses UTF-8 only | `OSX_TERMINAL_UTF_ONLY` | |
| 12.2 | Import the Dracula profile (`init/Dracula.terminal`) and make it the default; with a coding font installed, set it at 13 pt (AppleScript; opens and closes windows) | `OSX_TERMINAL_DRACULA` | [review] asks for automation permission; [unverified] re-import when a Dracula profile already exists |
| 12.3 | Ghostty: `theme = Dracula` (built-in theme) and `font-family` set to the coding font in `~/.config/ghostty/config`; other lines kept, old file saved as `.bak` | `OSX_GHOSTTY_DRACULA` | [unverified] |
| 12.4 | Ghostty: no prompt when closing a window (`confirm-close-surface = false`) | `OSX_GHOSTTY_CONFIRM_CLOSE` | |

## 12b. Editors (app: on)

The section ID is `Editors`. The font is Fira Code if installed, else JetBrains Mono, else unchanged. Only the keys listed change; a settings file it can't parse is left alone, and the old file is kept as `.bak`.

| No. | Change | Var | Flags |
| --- | --- | --- | --- |
| 12b.1 | VS Code (if installed): Dracula extension, `workbench.colorTheme`, `editor.fontFamily`, `terminal.integrated.fontFamily` | `OSX_EDITOR_VSCODE` | |
| 12b.2 | Vim: clone or update Dracula in `~/.vim/pack/themes/start/dracula`; the repo `.vimrc` turns it on | `OSX_EDITOR_VIM` | |

## 13. TextEdit (app: no)

| No. | Change | Var | Flags |
| --- | --- | --- | --- |
| 13.2 | TextEdit: plain text, UTF-8, tab width 4 | none (CLI only) | |

## 16. Chrome (app: off)

The section ID is `Google Chrome`.

| No. | Change | Var | Flags |
| --- | --- | --- | --- |
| 16.1 | Allow user script installs from `gist.githubusercontent.com` and `http://userscripts.org` | `OSX_CHROME_USER_SCRIPTS` | [unverified] [review] |
| 16.2 | No two-finger or mouse swipe to go back | `OSX_CHROME_SWIPE_BACK` | |
| 16.3 | System print dialog instead of Chrome's preview | `OSX_CHROME_SYSTEM_PRINT` | [review] |
| 16.4 | Print dialog expanded | `OSX_CHROME_PRINT_EXPANDED` | |
