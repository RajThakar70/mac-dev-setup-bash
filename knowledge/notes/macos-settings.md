# What `scripts/macos.sh` changes

Refer to a setting by its number when asking for a change. Update this file with the script.

- **App:** on / off = offered in the app, ticked or not by default; "no" = only the CLI applies it. `./.dots osx` and `all` apply every section.
- **Flags:** [sudo] needs the password. [old?] probably has no effect on current macOS (from general knowledge, not tested here). [review] worth a deliberate decision.

## Always runs, even with `--only`

- 0.1 Quits System Settings. [review]
- 0.2 Asks for the admin password, even if the chosen sections don't need it.
- 0.3 At the end, force-quits Activity Monitor, Address Book, Calendar, Contacts, cfprefsd, Dock, Finder, Chrome, Chrome Canary, Mail, Messages, Opera, Safari, SizeUp, Spectacle, SystemUIServer, Transmission, iCal. [review] unsaved work in these apps can be lost.
- Nothing records the previous values, so there is no undo.

## 1. General UI/UX (app: on)

| No. | Change | Flags |
| --- | --- | --- |
| 1.1 | Mute the startup sound | [sudo] |
| 1.2 | Reduce transparency | |
| 1.3 | Menu bar: hide Time Machine, Volume, User; show Bluetooth, Wi-Fi, Battery, Clock | [old?] |
| 1.4 | Sidebar icon size: medium | |
| 1.5 | Near-instant window resize | |
| 1.6 | Save and print panels open expanded | |
| 1.7 | New documents save to disk, not iCloud | |
| 1.8 | Printer app quits when jobs finish | |
| 1.9 | Rebuild the "Open With" database (`lsregister -kill`) | [old?] |
| 1.10 | Show control characters in text views | [review] |
| 1.11 | Help Viewer windows don't float | [old?] |
| 1.12 | Login window clock shows host name and system info | [sudo] |
| 1.13 | Restart automatically after a freeze | [sudo] |
| 1.14 | Computer never sleeps | [sudo] [review] battery drain on laptops |
| 1.15 | Check for software updates daily | |
| 1.16 | Smart quotes off | |
| 1.17 | Smart dashes off | |

Commented out: computer name, standby delay, green highlight, always show scrollbars, smooth scrolling, "Are you sure you want to open" dialog, Resume, automatic app termination, crash reporter, QuickLook UTF-8 fix, sleep after 60 min, Notification Center, custom wallpaper.

## 2. SSD-specific tweaks (app: no)

Everything is commented out (local snapshots, hibernation and sleep image, motion sensor). The section does nothing. [review] delete.

## 3. Screen (app: on)

| No. | Change | Flags |
| --- | --- | --- |
| 3.1 | Require password immediately after sleep or screen saver | [old?] check in System Settings; this is a security setting |
| 3.2 | Screenshots go to `~/Pictures/Screenshots` (folder is created) | |
| 3.3 | Screenshots as PNG | |
| 3.4 | No shadow in window screenshots | |
| 3.5 | Font smoothing for non-Apple LCDs | [old?] |
| 3.6 | Enable HiDPI display modes (restart) | [sudo] |

Commented out: screenshots to Desktop.

## 4. Spotlight (app: no)

| No. | Change | Flags |
| --- | --- | --- |
| 4.1 | Search only Applications, System Settings, Folders, PDF, Fonts. Off: Documents, Messages, Contacts, Events, Images, Bookmarks, Music, Movies, Presentations, Spreadsheets, Source, definitions, conversions, calculator, web search, suggestions | [review] hides documents and source files |
| 4.2 | Turn indexing on for the main volume | [sudo] |
| 4.3 | Erase and rebuild the whole index | [sudo] [review] slow, heavy |

## 5. Time Machine (app: no)

| No. | Change | Flags |
| --- | --- | --- |
| 5.1 | Don't offer new disks as backup drives | |

## 6. Activity Monitor (app: no)

| No. | Change |
| --- | --- |
| 6.1 | Open the main window on launch |
| 6.2 | Dock icon shows CPU usage |
| 6.3 | Show all processes |
| 6.4 | Sort by CPU usage |

## 7. Trackpad, mouse, keyboard, input (app: on)

| No. | Change | Flags |
| --- | --- | --- |
| 7.1 | Tap to click | |
| 7.2 | Bottom-right corner is right-click | |
| 7.3 | "Natural" scrolling off | [review] |
| 7.4 | Higher Bluetooth audio bitpool | [old?] |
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
| 8.2 | Finder animations off | |
| 8.3 | New windows open Desktop | |
| 8.4 | Desktop shows internal, external, server and removable drives | |
| 8.5 | Show hidden files | [review] |
| 8.6 | Show all filename extensions | |
| 8.7 | Show path bar | |
| 8.8 | Select text in Quick Look | [old?] |
| 8.9 | Full POSIX path in window title | |
| 8.10 | Search the current folder by default | |
| 8.11 | No warning when changing an extension | [review] |
| 8.12 | Spring-loaded folders, 0.5 s delay | |
| 8.13 | No `.DS_Store` files on network volumes | |
| 8.14 | Open a window when a volume is mounted | |
| 8.15 | Icon views: item info, labels at bottom (desktop), snap to grid, spacing 50, icon size 24 | [review] 24 is very small |
| 8.16 | List view by default | |
| 8.17 | No warning before emptying the Trash | [review] |
| 8.18 | AirDrop over any network interface | [old?] |
| 8.19 | Show `~/Library` | |
| 8.20 | Get Info opens General, Open With, Permissions | |

Commented out: status bar, skip disk image verification, secure Trash, SuperDrive, Dropbox icons.

## 9. Dock and hot corners (app: on)

| No. | Change | Flags |
| --- | --- | --- |
| 9.1 | Hover highlight in stack grid view | |
| 9.2 | Dock icon size 36 | |
| 9.3 | Minimise with the scale effect | |
| 9.4 | Spring loading for all Dock items | |
| 9.5 | Dots under open apps | |
| 9.6 | No launch animation | |
| 9.7 | Faster Mission Control animation | |
| 9.8 | Mission Control doesn't group windows by app | |
| 9.9 | Spaces keep their order | |
| 9.10 | Auto-hide the Dock, with no delay or animation | [review] |
| 9.11 | Reset Launchpad (deletes `~/Library/Application Support/Dock/*-*.db`) | [review] deletes files; [old?] |
| 9.12 | Link Simulator into `/Applications` (only with Xcode) | [sudo] |
| 9.13 | Hot corners: top left Mission Control, top right Desktop, bottom left screen saver | [review] |

Commented out: minimise into app icon, wipe Dock icons, Dashboard, translucent hidden apps, Launchpad gesture, spacers.

## 10. Safari and WebKit (app: off)

Safari's settings are sandboxed, so these writes probably need Full Disk Access.

| No. | Change | Flags |
| --- | --- | --- |
| 10.1 | Don't send searches to Apple; no search suggestions | |
| 10.2 | Tab highlights every item on a page | |
| 10.3 | Show the full URL | |
| 10.4 | Home page `about:blank` | |
| 10.5 | Don't auto-open "safe" downloads | |
| 10.6 | Hide bookmarks bar and Top Sites sidebar | [old?] |
| 10.7 | No thumbnail cache for History and Top Sites | [old?] |
| 10.8 | Internal debug menu | [old?] |
| 10.9 | Find on page matches "contains" | |
| 10.10 | Remove proxy icons from the bookmarks bar | [old?] |
| 10.11 | Develop menu and Web Inspector, also in app web views | |

Commented out: Backspace goes back.

## 11. Mail (app: no)

| No. | Change | Flags |
| --- | --- | --- |
| 11.1 | No send or reply animations | [old?] |
| 11.2 | Copy addresses without names | |
| 11.3 | ⌘Enter sends | |
| 11.4 | Threaded view sorted by date | |
| 11.5 | Attachments shown as icons | |
| 11.6 | Spell check off | [review] |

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
| 13.1 | Address Book and iCal debug menus | [old?] |
| 13.2 | TextEdit: plain text, UTF-8, tab width 4 | |
| 13.3 | Disk Utility debug menu and advanced image options | [old?] |

## 14. Mac App Store (app: no)

| No. | Change | Flags |
| --- | --- | --- |
| 14.1 | WebKit developer tools and debug menu | [old?] |

## 15. Messages (app: no)

| No. | Change | Flags |
| --- | --- | --- |
| 15.1 | Emoji substitution, smart quotes and spell check off | [old?] |

## 16. Chrome and Chrome Canary (app: off)

| No. | Change | Flags |
| --- | --- | --- |
| 16.1 | Allow user script installs from `gist.githubusercontent.com` and `http://userscripts.org` | [review] security: remove (plain http, dead site) |
| 16.2 | No two-finger or mouse swipe to go back | |
| 16.3 | System print dialog instead of Chrome's preview | [review] |
| 16.4 | Print dialog expanded | |

## 17 to 23. Other third-party apps (app: no)

| No. | App | Change | Flags |
| --- | --- | --- | --- |
| 17.1 | GPGMail 2 | Don't sign new mail by default | [old?] |
| 18.1 | Opera, Opera Developer | Print dialog expanded | |
| 19.1 | SizeUp | Start at login, don't show preferences | [old?] |
| 20.1 | Sublime Text | Copy `init/Preferences.sublime-settings` over yours | [review] overwrites without backup |
| 21.1 | Transmission | Incomplete downloads in `~/Documents/Torrents` | |
| 21.2 | Transmission | No download prompt; delete the original `.torrent` | [review] |
| 21.3 | Transmission | Hide donate and legal messages | [review] |
| 22.1 | Twitter.app | All commented out | [review] delete |
| 23.1 | Spectacle | 22 window shortcuts, stored as binary data | [old?] app is discontinued |
