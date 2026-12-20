---
type: report
summary: "macOS 27 compatibility of every setting, removed settings, font and theme choices"
updated: 2026-12-20
date: 2026-12-04
---
# macOS 27 settings review

Numbers match [macos-settings.md](../notes/macos-settings.md). Every option is a script command; nothing relies on clicking through System Settings.

**How to review:** read the summary table and write OK or your change in the last column. Open a detail card only when a row is unclear.

**Proof column:**
- **Mac**: checked read-only on this Mac (macOS 27.2.1). The key exists in the app's binary, or the help text lists the command.
- **VM**: plausible but untested. It must pass a VM run before we trust it.
- **Dead**: the key no longer exists in the app, so the line does nothing.

## 1. Summary (2026-12-04)

| No.  | Setting                                 | Your note               | Proposal                                                                             | Proof                     | Your decision                                                       |
| ---- | --------------------------------------- | ----------------------- | ------------------------------------------------------------------------------------ | ------------------------- | ------------------------------------------------------------------- |
| 1.9  | Rebuild "Open With" list                | replace with latest     | Already replaced: `lsregister -f -r -apps local,system,user`                         | Mac                       | OK                                                                  |
| 1.10 | Show control characters                 | replace with latest     | Keep. `NSTextShowsControlCharacters` is still the current key; there is no newer one | Mac                       | OK                                                                  |
| 1.11 | Help Viewer doesn't float               | ignore                  | Leave the line unchanged                                                             | VM                        | ignore                                                              |
| 1.15 | Daily update checks                     | (none)                  | **Delete.** macOS already checks automatically; the old key does nothing             | Mac                       | OK                                                                  |
| 3.1  | Password right after sleep              | no UI, latest command   | **Replace** the 2 old lines with `sysadminctl -screenLock immediate -password -`     | Mac (help), VM (app mode) | ignore                                                              |
| 3.2  | Screenshots to `~/Pictures/Screenshots` | replace with latest     | Already uses the new key `location-screenshot`                                       | Mac                       | where is this location? still ~/Pictures/Screenshots ? if so, okay. |
| 3.3  | PNG screenshots                         | drop                    | **Delete.** PNG is already the default                                               | Mac                       | OK                                                                  |
| 3.5  | Font smoothing                          | keep, latest command    | Keep. Already the latest form. Note: probably looks the same as default (see card)   | VM                        | OK                                                                  |
| 3.6  | HiDPI modes                             | remove                  | **Delete**                                                                           | n/a                       | OK                                                                  |
| 4.1  | Spotlight: hide source files and others | want it, latest command | Keep; fix domain casing to `com.apple.Spotlight`                                     | Mac                       | OK                                                                  |
| 4.2  | Turn indexing on                        | replace with latest     | **Delete.** Indexing is on by default, so the line does nothing                      | Mac                       | OK                                                                  |
| 4.3  | Rebuild the whole index                 | (enable in app)         | Keep `sudo mdutil -E /`; still the current command                                   | Mac                       | OK                                                                  |
| 7.4  | Bluetooth bitpool                       | ignore                  | Leave the line unchanged                                                             | VM                        | remove                                                              |
| 8.8  | Select text in Quick Look               | replace with latest     | **Delete.** Finder dropped the key and nothing replaced it                           | Dead                      | OK                                                                  |
| 8.9  | Full path in Finder title               | (none)                  | Keep                                                                                 | Mac                       | OK                                                                  |
| 8.11 | No warning on extension change          | (none)                  | Keep                                                                                 | Mac                       | OK                                                                  |
| 8.18 | AirDrop over any network                | (none)                  | Keep                                                                                 | Mac                       | OK                                                                  |
| 8.20 | Get Info sections expanded              | (none)                  | Keep                                                                                 | Mac                       | OK                                                                  |
| 13.1 | Contacts debug menu                     | (none)                  | **Delete.** It only adds a developer debug menu                                      | Mac                       | OK                                                                  |
| 13.1 | Calendar debug menu                     | (none)                  | **Delete**                                                                           | Dead                      | OK                                                                  |
| 13.2 | TextEdit plain text, UTF-8, tab 4       | (none)                  | Keep                                                                                 | Mac                       | OK                                                                  |
| 13.3 | Disk Utility debug menu, image options  | (none)                  | **Delete**                                                                           | Dead                      | OK                                                                  |
| 16.3 | Chrome uses the macOS print dialog      | (none)                  | Keep                                                                                 | VM                        | OK                                                                  |

## 2. Detail cards

### 1.9 Rebuild "Open With" list
- **What it does:** it refreshes macOS's list of which apps can open which file types, which feeds the Open With menu. It fixes duplicate or missing entries.
- **Default:** macOS updates the list on its own. This is a repair step.
- **Old:** `lsregister -kill -r -domain local -domain system -domain user`. `-kill` no longer appears in the help.
- **Now:** `lsregister -f -r -apps local,system,user`. These flags come from `lsregister -h` on 27.2.1.

### 1.10 Show control characters
- **What it does:** invisible characters such as ESC or NUL show as a visible symbol in Apple text boxes, for example TextEdit. This makes stray characters in pasted text easy to spot.
- **Default:** hidden.
- **Command:** `defaults write -g NSTextShowsControlCharacters -bool true`. This is Apple's text-system key and has no newer replacement.

### 1.15 Daily update checks
- **What it does:** the old line `com.apple.SoftwareUpdate ScheduleFrequency -int 1` asked for a daily check.
- **Default:** automatic checking is on. This Mac's `/Library/Preferences/com.apple.SoftwareUpdate` shows automatic download and install switched on.
- **Proposal:** delete the line. If you also want automatic install forced on: `sudo defaults write /Library/Preferences/com.apple.SoftwareUpdate AutomaticallyInstallMacOSUpdates -bool true`.

### 3.1 Password right after sleep
- **What it does:** it asks for your password as soon as the screen sleeps or the screen saver starts, with no grace period.
- **Default:** on fresh 27 this is unverified. This Mac reports `immediate`.
- **Old:** `defaults write com.apple.screensaver askForPassword` and `askForPasswordDelay`. Apple stopped reading these years ago.
- **New:** `sysadminctl -screenLock immediate -password -`. The `-` makes it ask for the login password, per `sysadminctl -h` on 27.2.1. Check it with `sysadminctl -screenLock status`.
- **Catch:** it needs your login password.
  - CLI: it prompts in the terminal, which is fine.
  - App: there is no terminal. The plan is to feed the password from the existing askpass dialog on stdin. This must be tested in the VM.
  - Passing the password as a command-line argument would expose it in `ps`, so the script won't do that.

### 3.2 Screenshot folder
- **Why the change was needed:** on 27.2.1 the screenshot tools (`screencapture` and `screencaptureui`) only contain the key `location-screenshot`. This Mac still has the old `location` key from an earlier run, and that key is now ignored.
- **Command:** `defaults write com.apple.screencapture location-screenshot -string "$HOME/Pictures/Screenshots"`. The script creates the folder first. `killall SystemUIServer` in the kill list applies the change.

### 3.3 PNG screenshots
- **Default:** PNG. Macs with HDR displays can also offer HEIF for HDR captures. Delete the line.

### 3.5 Font smoothing
- **What it does:** it makes text slightly bolder by thickening letter strokes. This mostly matters on non-Retina external monitors.
- **Default:** the key is absent on this Mac, so macOS decides.
- **Command:** `defaults -currentHost write -g AppleFontSmoothing -int 2`. This is the current form; `-currentHost` is per Mac.
- **Values:** 0 = off (thinner text); 1, 2, 3 = on. Tests on 27.2 found that 1, 2 and 3 look identical. The same tests suggest the default also thickens, so this line likely changes nothing you can see. Use `-int 0` if you ever want thinner text.

### 4.1 Spotlight categories (hide source files)
- **What it does:** Spotlight shows only Applications, System Settings, Folders, PDF and Fonts. Source code, documents, images and the other categories are hidden.
- **Proof it still works:** on this Mac, `com.apple.Spotlight orderedItems` has these categories disabled. macOS 27 converted that into `DisabledUTTypes`, which includes `public.source-code` and `public.shell-script`, so Spotlight still reads the old list.
- **Fix:** the script writes `com.apple.spotlight` in lowercase. The real domain is `com.apple.Spotlight`, so change the casing to match.
- **Limit:** it hides results; it does not stop indexing. Your code is still indexed, so `mdfind` and Finder search can find it.

### 4.2 and 4.3 Spotlight indexing
- **4.2** `sudo mdutil -i on /`: indexing is on by default, and `mdutil -s /` on this Mac prints "Indexing enabled". Delete the line.
- **4.3** `sudo mdutil -E /` erases and rebuilds the index. That takes hours of heavy disk and CPU use. `-E` is still in `mdutil`'s help on 27.2.1. Keep it, unticked by default in the app.

### 8.8 Quick Look text selection
- The key `QLEnableTextSelection` is no longer in Finder on 27.2.1, and macOS has no replacement key. Delete the line.
- Whether text in a Quick Look preview can be selected is now up to each preview extension.

### 8.9 Full path in Finder title
- **What it does:** a Finder window's title shows `/Users/raj/Projects` instead of just `Projects`.
- **Default:** the folder name only.
- **Command:** `defaults write com.apple.finder _FXShowPosixPathInTitle -bool true`. The key is in Finder on 27.2.1.

### 8.11 No warning on extension change
- **What it covers:** renaming `photo.jpg` to `photo.png` in Finder. The rename does not convert the file, so by default Finder asks "Are you sure?" This line turns that question off.
- **Default:** warning on.
- **Command:** `defaults write com.apple.finder FXEnableExtensionChangeWarning -bool false`. The key is in Finder on 27.2.1.

### 8.18 AirDrop over any network
- **What it does:** it lets AirDrop find Macs over any network connection, including wired Ethernet.
- **Default:** AirDrop uses Bluetooth and direct Wi-Fi only.
- **Command:** `defaults write com.apple.NetworkBrowser BrowseAllInterfaces -bool true`. The key is still in `sharingd`, the AirDrop service, on 27.2.1. Whether it changes anything is a VM check.

### 8.20 Get Info sections expanded
- **What it does:** a Get Info window (⌘I) opens with General, Open With and Sharing & Permissions already expanded.
- **Default:** General is expanded and the rest are collapsed.
- **Command:** `defaults write com.apple.finder FXInfoPanesExpanded -dict General -bool true OpenWith -bool true Privileges -bool true`. The key is in Finder on 27.2.1.

### 13.x Built-in apps
- **Contacts:** `ABShowDebugMenu` still exists, but it only adds a developer debug menu. Delete it.
- **Calendar:** `IncludeDebugMenu` no longer exists. Delete it.
- **TextEdit:** `RichText`, `PlainTextEncoding`, `PlainTextEncodingForWrite` and `TabWidth` all still exist in TextEdit. Defaults are rich text and automatic encoding. Keep.
- **Disk Utility:** `DUDebugMenuEnabled` and `advanced-image-options` no longer exist. Delete both.

### 16.3 Chrome print dialog
- **What it does:** ⌘P in Chrome opens the standard macOS print dialog, the same one every Mac app uses. Chrome's own preview page is skipped.
- **Default:** Chrome's own preview.
- **Command:** `defaults write com.google.Chrome DisablePrintPreview -bool true`. This is an official Chrome policy name. Whether Chrome honors it from a user `defaults` write without device management is a VM check.

### After a macOS update
- An update doesn't reset these settings. Apple can still rename or remove a key, as happened with the screenshot location in 27.
- Proposed follow-up: a read-only `--check` mode that reads each key back and reports which ones no longer match. Not built yet.

## 3. Commented-out lines

These lines are in the script but inactive. Proposal: delete them all, except one: keep the timezone example as a comment if you want it. Sources: original script `git show 04a8eb8:scripts/macos.sh`.

| Section | Line                                                                         | What it did                                   | Why delete                                                    | Should Keep it                                                     |
| ------- | ---------------------------------------------------------------------------- | --------------------------------------------- | ------------------------------------------------------------- | ------------------------------------------------------------------ |
| 1       | `scutil --set ComputerName/HostName/LocalHostName`, NetBIOSName              | Set the Mac's names to a sample value         | Machine-specific                                              | NO                                                                 |
| 1       | `pmset -a standbydelay 86400`                                                | 24 h before deep sleep                        | Fixed value, unverified on Apple silicon                      | NO                                                                 |
| 1       | `AppleHighlightColor`                                                        | Green text selection                          | Personal taste                                                | NO                                                                 |
| 1       | `AppleShowScrollBars Always`                                                 | Always show scroll bars                       | Personal taste                                                | NO                                                                 |
| 1       | `NSScrollAnimationEnabled false`                                             | No smooth scrolling                           | Unverified                                                    | NO                                                                 |
| 1       | `LSQuarantine false`                                                         | No "downloaded from internet" prompt          | Weakens Gatekeeper                                            | KEEP, REPLACE with latest command, ignore if no latest alternative. **Deleted:** no documented replacement; the only current route, `spctl --master-disable`, turns Gatekeeper off entirely and since macOS 15 also needs a click in System Settings |
| 1       | `NSQuitAlwaysKeepsWindows false`                                             | Don't reopen windows after quit               | Old domain                                                    | can keep this                                                      |
| 1       | `NSDisableAutomaticTermination`                                              | Keep idle apps running                        | Debug only                                                    | NO                                                                 |
| 1       | `CrashReporter DialogType none`                                              | Hide crash dialogs                            | Hides useful info                                             | NO                                                                 |
| 1       | `echo … > ~/.CFUserTextEncoding`                                             | Old Quick Look UTF-8 fix                      | Overwrites a system file; bug is gone                         | NO                                                                 |
| 1       | `systemsetup -setcomputersleep 60`                                           | Sleep after 60 min                            | Conflicts with 1.14 never-sleep                               | Keep this insted of 1.14, with latest command                      |
| 1       | `launchctl unload … notificationcenterui`                                    | Kill Notification Center                      | Blocked by system protection                                  | NO                                                                 |
| 1       | 3 wallpaper lines                                                            | Replace system wallpaper file                 | System volume is read-only                                    | NO                                                                 |
| 2       | `tmutil disablelocal`                                                        | Stop local snapshots                          | Command removed                                               | NO                                                                 |
| 2       | `pmset hibernatemode 0` + 3 sleepimage lines                                 | No hibernation file                           | Unsafe on Apple silicon                                       | NO                                                                 |
| 2       | `pmset -a sms 0`                                                             | Motion sensor off                             | No such hardware                                              | NO                                                                 |
| 3       | `screencapture location ~/Desktop`                                           | Screenshots to Desktop                        | Old key ignored on 27                                         | NO                                                                 |
| 4       | `chmod 600 …Search`                                                          | Hide Spotlight menu icon                      | System volume is read-only                                    | NO                                                                 |
| 4       | `VolumeConfiguration Exclusions /Volumes`                                    | Don't index external disks                    | Unverified; use `sudo mdutil -i off /Volumes/<disk>` per disk | NO                                                                 |
| 5       | `tmutil disablelocal`                                                        | Same as section 2                             | Command removed                                               | NO                                                                 |
| 7       | `AppleLanguages`, `AppleLocale`, `AppleMeasurementUnits`, `AppleMetricUnits` | Force English, US formats and dollars, inches | Personal choice, not dev setup                                | but should keep it                                                 |
| 7       | `systemsetup -settimezone America/New_York`                                  | Fixed timezone                                | Keep as an example only if you want it                        | NO, currently automatic is applied and it is fine                  |
| 7       | `launchctl unload … rcd.plist`                                               | Stop media keys opening iTunes                | Blocked by system protection                                  | NO                                                                 |
| 8       | `ShowStatusBar true`                                                         | Finder status bar                             | Works; enable it if you want it                               | KEEP IT                                                            |
| 8       | `skip-verify` ×3                                                             | Don't verify disk images                      | Weakens safety                                                | NO                                                                 |
| 8       | `EmptyTrashSecurely`                                                         | Overwrite on delete                           | Removed from macOS                                            | NO                                                                 |
| 8       | `nvram boot-args="mbasd=1"`                                                  | SuperDrive on any Mac                         | Overwrites boot args                                          | NO                                                                 |
| 8       | Dropbox badge `mv`                                                           | Hide old Dropbox icons                        | Old Dropbox path                                              | NO                                                                 |
| 12      | `FocusFollowsMouse`, `wm_ffm`                                                | Focus window under mouse                      | Unverified in Terminal or XQuartz                             | NO                                                                 |
| 13      | `com.apple.dashboard devmode`                                                | Dashboard widgets                             | Dashboard removed                                             | NO                                                                 |

## 4. Fonts and Dracula theme (built 2026-12-04, VM run passed 2026-12-20)

Fonts are installed with `brew install --cask font-fira-code font-jetbrains-mono`; either one or both can be picked. Only the apps below are themed. System apps other than Terminal are left alone.

| App                                                                                       | What the script does                                                                                                                                                                                                            | What it can't do                                                                        |
| ----------------------------------------------------------------------------------------- | ------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------- | --------------------------------------------------------------------------------------- |
| Terminal                                                                                  | Imports a new "Dracula" profile with Fira Code from a `.terminal` file and makes it the default (`defaults write com.apple.Terminal "Default Window Settings" Dracula`).                                                        | Ligatures: I think it can. My currentl terminal has it. **Checked:** this Mac's Dracula profile uses FiraCode-Retina and Terminal 27.2.1 has no ligature setting, so ligatures come with the font. Nothing to switch on. |
| iTerm2                                                                                    | Adds a Dynamic Profile (a JSON file in `~/Library/Application Support/iTerm2/DynamicProfiles/`) with Dracula colours and the chosen font.                                                                                       | Nothing missing.                                                                        |
| VS Code                                                                                   | Runs `code --install-extension dracula-theme.theme-dracula` and sets `workbench.colorTheme`, `editor.fontFamily` and `terminal.integrated.fontFamily` in `settings.json`. Only those three keys are added; other settings stay. | Nothing missing.                                                                        |
| Vim                                                                                       | Clones Dracula into `~/.vim/pack/themes/start/dracula` and adds `colorscheme dracula` to the repo's `.vimrc`.                                                                                                                   | The font comes from the terminal.                                                       |
| Bash and zsh prompts                                                                      | Switches the repo's prompt colours from Solarized to the Dracula palette.                                                                                                                                                       | Nothing missing.                                                                        |
| Sublime Text                                                                              | Copies the Dracula scheme into `Packages/User/` and sets `color_scheme` and `font_face` in the user settings file.                                                                                                              | Nothing missing.                                                                        |
| MacDown 3000 - remove installing this app                                                 | Copies `Dracula.style` into its Styles folder.                                                                                                                                                                                  | Selecting it: the preference key is unverified.                                         |
| Chrome - keep, Firefox - remove                                                           | —                                                                                                                                                                                                                               | Browser themes install only from the web store, or through device management.           |
| Docker Desktop, Slack, Alfred - remove, MySQL Workbench, GIMP - remove, Inkscape - remove | —                                                                                                                                                                                                                               | No supported theme file or font setting outside the app.                                |
| CLI tools (git, docker, gh …)                                                             | Pick up the Terminal or iTerm2 colours and font automatically.                                                                                                                                                                  | —                                                                                       |

**Catch:** if only JetBrains Mono is chosen, Terminal still needs Fira Code for the Dracula + Fira Code preset you asked for. Proposal: the Terminal preset uses whichever font is installed. - okay, if both are installed then go for Fira Code as preset.
