# What `scripts/macos.sh` changes

Refer to a setting by its number when asking for a change. Update this file with the script. See [macOS review](macos-review.md) for current behavior and sources. The script has no commented-out settings left; numbers of deleted settings are not reused.

- **App:** on / off = offered in the app, ticked or not by default; "no" = only the CLI applies it. `./.dots osx` and `all` apply every section.
- **Flags:** [sudo] needs the password. [unverified] the behavior or preference on macOS 27.2.1 is unverified. [review] worth a deliberate decision.

## Always runs, even with `--only`

- 0.1 Quits System Settings. [review]
- 0.2 Prepares admin access, even for sections that don't need it. The CLI may prompt upfront and the app uses its password helper.
- 0.3 At the end, force-quits Activity Monitor, cfprefsd, Dock, Finder, Google Chrome, SystemUIServer. [review] unsaved work in these apps can be lost.
- Nothing records the previous values, so there is no undo.

## 1. General UI/UX (app: on)

| No. | Change | Flags |
| --- | --- | --- |
| 1.4 | Sidebar icon size: medium | |
| 1.5 | Near-instant window resize | |
| 1.6 | Save and print panels open expanded | |
| 1.7 | New documents save to disk, not iCloud | |
| 1.8 | Printer app quits when jobs finish | |
| 1.9 | Refresh application registrations for “Open With” (`lsregister -f -r -apps local,system,user`) | |
| 1.10 | Show control characters in text views | [unverified] [review] |
| 1.11 | Help Viewer windows don't float | [unverified] |
| 1.12 | Login window clock shows host name and system info | [sudo] |
| 1.13 | Restart automatically after a freeze | [sudo] |
| 1.14 | Sleep after 60 minutes (`pmset -a sleep 60`) | [sudo] |
| 1.16 | Smart quotes off | |
| 1.17 | Smart dashes off | |
| 1.18 | Resume off: apps don't reopen their windows after quitting | |

## 3. Screen (app: on)

| No. | Change | Flags |
| --- | --- | --- |
| 3.1 | Require password immediately after sleep or screen saver | [unverified] check in System Settings; this is a security setting |
| 3.2 | Save screenshots to `~/Pictures/Screenshots` using the macOS 27 location key (folder is created) | |
| 3.4 | No shadow in window screenshots | |
| 3.5 | Turn on font smoothing for this Mac | |

## 4. Spotlight (app: on)

| No. | Change | Flags |
| --- | --- | --- |
| 4.1 | `com.apple.Spotlight` results only for Applications, System Settings, Folders, PDF, Fonts. Off: Documents, Messages, Contacts, Events, Images, Bookmarks, Music, Movies, Presentations, Spreadsheets, Source, definitions, conversions, calculator, web search, suggestions | [unverified] [review] |
| 4.3 | Erase and rebuild the whole index | [sudo] [review] slow, heavy |

## 5. Time Machine (app: on)

| No. | Change | Flags |
| --- | --- | --- |
| 5.1 | Don't offer new disks as backup drives | |

## 6. Activity Monitor (app: on)

| No. | Change |
| --- | --- |
| 6.1 | Open the main window on launch |
| 6.2 | Dock icon shows CPU usage |
| 6.3 | Show all processes |
| 6.4 | Sort by CPU usage |

## 7. Trackpad, mouse, keyboard, input (app: on)

| No. | Change | Flags |
| --- | --- | --- |
| 7.3 | Natural scrolling on | |
| 7.5 | Keyboard access to all dialog controls | |
| 7.6 | Ctrl + scroll zooms the screen, following keyboard focus | |
| 7.7 | Key repeat instead of the accent popup | |
| 7.8 | Very fast key repeat (rate 1, delay 15) | [review] |
| 7.9 | Auto-correct off | |
| 7.10 | Language English, US locale with dollars, inches, no metric units | [review] personal choice |

## 8. Finder (app: on)

| No. | Change | Flags |
| --- | --- | --- |
| 8.1 | Allow quitting Finder with ⌘Q | |
| 8.3 | New windows open Desktop | |
| 8.4 | Desktop shows internal, external, server and removable drives | |
| 8.5 | Show hidden files | [review] |
| 8.6 | Show all filename extensions | |
| 8.7 | Show path bar | |
| 8.9 | Request full POSIX path in window title | [unverified] |
| 8.10 | Search the current folder by default | |
| 8.11 | No warning when changing an extension | [review] |
| 8.12 | Spring-loaded folders, 0.5 s delay | |
| 8.13 | No `.DS_Store` files on network volumes | |
| 8.14 | Open a window when a volume is mounted | |
| 8.15 | Icon views: item info, labels at bottom (desktop), snap to grid, spacing 50, icon size 24 | [review] 24 is very small |
| 8.16 | List view by default | |
| 8.17 | No warning before emptying the Trash | [review] |
| 8.18 | AirDrop over any network interface | [unverified] |
| 8.19 | Show `~/Library` | |
| 8.20 | Request expanded General, Open With and Sharing & Permissions in Get Info | [unverified] |
| 8.21 | Show status bar | |

## 9. Dock (app: on)

| No. | Change | Flags |
| --- | --- | --- |
| 9.4 | Spring loading for all Dock items | |
| 9.5 | Dots under open apps | |
| 9.8 | Mission Control doesn't group windows by app | |
| 9.9 | Spaces keep their order | |
| 9.10 | Auto-hide the Dock | |

## 12. Terminal and iTerm 2 (app: on)

| No. | Change | Flags |
| --- | --- | --- |
| 12.1 | Terminal uses UTF-8 only | |
| 12.2 | Import the Dracula profile (`init/Dracula.terminal`) and make it the default; with a coding font installed, set it at 13 pt (AppleScript; opens and closes windows) | [review] asks for automation permission; [unverified] re-import when a Dracula profile already exists |
| 12.3 | iTerm2: Dracula Dynamic Profile with the coding font (Menlo without one) and ligatures, made the default profile | [unverified] |
| 12.4 | iTerm: no quit prompt | |

## 12b. Editors (app: on)

The section ID is `Editors`. The font is Fira Code if installed, else JetBrains Mono, else unchanged. Only the keys listed change; a settings file it can't parse is left alone, and the old file is kept as `.bak`.

| No. | Change | Flags |
| --- | --- | --- |
| 12b.1 | VS Code (if installed): Dracula extension, `workbench.colorTheme`, `editor.fontFamily`, `terminal.integrated.fontFamily` | |
| 12b.2 | Sublime Text (if installed): Dracula colour scheme in `Packages/User`, `color_scheme`, `font_face` | |
| 12b.3 | Vim: clone or update Dracula in `~/.vim/pack/themes/start/dracula`; the repo `.vimrc` turns it on | |

## 13. TextEdit (app: no)

| No. | Change | Flags |
| --- | --- | --- |
| 13.2 | TextEdit: plain text, UTF-8, tab width 4 | |

## 16. Chrome (app: off)

The section ID is `Google Chrome`.

| No. | Change | Flags |
| --- | --- | --- |
| 16.1 | Allow user script installs from `gist.githubusercontent.com` and `http://userscripts.org` | [unverified] [review] |
| 16.2 | No two-finger or mouse swipe to go back | |
| 16.3 | System print dialog instead of Chrome's preview | [review] |
| 16.4 | Print dialog expanded | |
