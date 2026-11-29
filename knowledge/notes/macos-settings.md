# What `scripts/macos.sh` changes

Refer to a setting by its number when asking for a change. Update this file with the script. See [macOS review](macos-review.md) for current behavior, sources and the original commented settings.

- **App:** on / off = offered in the app, ticked or not by default; "no" = only the CLI applies it. `./.dots osx` and `all` apply every section.
- **Flags:** [sudo] needs the password. [unverified] the behavior or preference on macOS 27.2.1 is unverified. [review] worth a deliberate decision.

## Always runs, even with `--only`

- 0.1 Quits System Settings. [review]
- 0.2 Prepares admin access, even for sections that don't need it. The CLI may prompt upfront and the app uses its password helper.
- 0.3 At the end, force-quits Activity Monitor, Address Book, Calendar, Contacts, cfprefsd, Dock, Finder, Google Chrome, SystemUIServer, iCal. [review] unsaved work in these apps can be lost.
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
| 1.14 | Computer never sleeps | [sudo] [review] battery drain on laptops |
| 1.15 | Request daily software update checks | [unverified] |
| 1.16 | Smart quotes off | |
| 1.17 | Smart dashes off | |

Commented out: computer name, standby delay, green highlight, always show scrollbars, smooth scrolling, "Are you sure you want to open" dialog, Resume, automatic app termination, crash reporter, QuickLook UTF-8 fix, sleep after 60 min, Notification Center, custom wallpaper.

## 2. SSD-specific tweaks (app: no)

Everything is commented out (local snapshots, hibernation and sleep image, motion sensor). The section does nothing. [review] delete.

## 3. Screen (app: on)

| No. | Change | Flags |
| --- | --- | --- |
| 3.1 | Require password immediately after sleep or screen saver | [unverified] check in System Settings; this is a security setting |
| 3.2 | Save screenshots to `~/Pictures/Screenshots` using the macOS 27 location key (folder is created) | |
| 3.3 | Request PNG screenshots | [unverified] HDR interaction |
| 3.4 | No shadow in window screenshots | |
| 3.5 | Turn on font smoothing for this Mac | |
| 3.6 | Request additional HiDPI display modes | [sudo] [unverified] |

Commented out: screenshots to Desktop.

## 4. Spotlight (app: on)

| No. | Change | Flags |
| --- | --- | --- |
| 4.1 | Request results only for Applications, System Settings, Folders, PDF, Fonts. Off: Documents, Messages, Contacts, Events, Images, Bookmarks, Music, Movies, Presentations, Spreadsheets, Source, definitions, conversions, calculator, web search, suggestions | [unverified] [review] |
| 4.2 | Turn indexing on for the main volume | [sudo] |
| 4.3 | Erase and rebuild the whole index | [sudo] [review] slow, heavy |

Commented out: hide the Spotlight menu item and exclude newly mounted volumes.

## 5. Time Machine (app: on)

| No. | Change | Flags |
| --- | --- | --- |
| 5.1 | Don't offer new disks as backup drives | |

Commented out: disable local Time Machine backups.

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
| 7.4 | Higher Bluetooth audio bitpool | [unverified] |
| 7.5 | Keyboard access to all dialog controls | |
| 7.6 | Ctrl + scroll zooms the screen, following keyboard focus | |
| 7.7 | Key repeat instead of the accent popup | |
| 7.8 | Very fast key repeat (rate 1, delay 15) | [review] |
| 7.9 | Auto-correct off | |

Commented out: language and units, timezone, iTunes media keys.

## 8. Finder (app: on)

| No. | Change | Flags |
| --- | --- | --- |
| 8.1 | Allow quitting Finder with ⌘Q | |
| 8.3 | New windows open Desktop | |
| 8.4 | Desktop shows internal, external, server and removable drives | |
| 8.5 | Show hidden files | [review] |
| 8.6 | Show all filename extensions | |
| 8.7 | Show path bar | |
| 8.8 | Select text in Quick Look | [unverified] |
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

Commented out: status bar, skip disk image verification, secure Trash, SuperDrive, Dropbox icons.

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
| 12.2 | Import "Solarized Dark xterm-256color" and make it the default (AppleScript; opens and closes windows) | [review] asks for automation permission |
| 12.3 | Open iTerm if installed and import Solarized Dark colours (not made default) | [review] |
| 12.4 | iTerm: no quit prompt | |

Commented out: focus follows mouse.

## 13. Address Book, iCal, TextEdit, Disk Utility (app: no)

| No. | Change | Flags |
| --- | --- | --- |
| 13.1 | Address Book and iCal debug menus | [unverified] |
| 13.2 | TextEdit: plain text, UTF-8, tab width 4 | |
| 13.3 | Disk Utility debug menu and advanced image options | [unverified] |

Commented out: Dashboard developer mode.

## 16. Chrome (app: off)

The section ID is `Google Chrome`.

| No. | Change | Flags |
| --- | --- | --- |
| 16.1 | Allow user script installs from `gist.githubusercontent.com` and `http://userscripts.org` | [unverified] [review] |
| 16.2 | No two-finger or mouse swipe to go back | |
| 16.3 | System print dialog instead of Chrome's preview | [review] |
| 16.4 | Print dialog expanded | |
