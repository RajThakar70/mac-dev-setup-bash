#!/usr/bin/env bash

# scripts/macos.sh — macOS defaults. Originally from https://mths.be/osx
#
# Read this before running it: these defaults are opinionated.
# See knowledge/reports/2026-12-04-macos-settings-review.md for compatibility details.
#
# Sections are grouped by family, in this order:
#   System        General UI/UX to Activity Monitor
#   Input         Trackpad, mouse, keyboard
#   Desktop       Finder, Dock
#   Apps          Terminal, Ghostty, Editors, TextEdit, Chrome

source "${DOTS_DIR:-$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)}/lib/common.sh"

# Folder with the theme/settings files.
INIT_DIR="${DOTS_DIR}/init"

# Dry run or a selection (ONLY = section names, one per line) is handled here,
# before anything is changed. Keep this above the first section.
if [[ "${DRY_RUN}" == "1" || -n "${ONLY}" ]]; then
    self="${DOTS_DIR}/scripts/macos.sh"
    names="$(section_names "${self}")"
    check_only "${names}"
    chosen=()
    while IFS= read -r name; do
        if [[ -n "${name}" ]] && selected "${name}"; then chosen+=("${name}"); fi
    done <<< "${names}"
    if [[ "${DRY_RUN}" == "1" ]]; then
        if [[ ${#chosen[@]} -gt 0 ]]; then printf '[dry-run] would apply: %s\n' "${chosen[@]}"; fi
        exit 0
    fi
    code="$(filter_sections "${self}" "${chosen[@]}")"
    ONLY="" bash <(printf '%s\n' "${code}")
    exit
fi

# Close System Settings (System Preferences before macOS 13) so it doesn't
# override the settings we're about to change.
osascript -e 'tell application "System Settings" to quit' 2> /dev/null
osascript -e 'tell application "System Preferences" to quit' 2> /dev/null

# Ask for the administrator password upfront and keep it alive. In the app the
# prompt is a dialog; cancelling it must stop here rather than half-apply.
sudo_keepalive
if [[ -n "${SUDO_ASKPASS:-}" ]]; then
    sudo -n true 2> /dev/null || sudo -v || die "sudo is required."
fi

###############################################################################
# General UI/UX                                                               #
###############################################################################

# Each setting reads an OSX_* var (set by the app), with today's value as the
# fallback; `skip` leaves it untouched. Numbers refer to
# knowledge/notes/macos-settings.md.

# 1.4 Set sidebar icon size to medium
osx_skip OSX_SIDEBAR_ICON_SIZE || defaults write NSGlobalDomain NSTableViewDefaultSizeMode -int "${OSX_SIDEBAR_ICON_SIZE:-2}"

# 1.5 Increase window resize speed for Cocoa applications
osx_skip OSX_WINDOW_RESIZE_TIME || defaults write NSGlobalDomain NSWindowResizeTime -float "${OSX_WINDOW_RESIZE_TIME:-0.001}"

# 1.6 Expand save and print panels by default
if ! osx_skip OSX_EXPAND_PANELS; then
    defaults write NSGlobalDomain NSNavPanelExpandedStateForSaveMode -bool "${OSX_EXPAND_PANELS:-true}"
    defaults write NSGlobalDomain NSNavPanelExpandedStateForSaveMode2 -bool "${OSX_EXPAND_PANELS:-true}"
    defaults write NSGlobalDomain PMPrintingExpandedStateForPrint -bool "${OSX_EXPAND_PANELS:-true}"
    defaults write NSGlobalDomain PMPrintingExpandedStateForPrint2 -bool "${OSX_EXPAND_PANELS:-true}"
fi

# 1.7 Save to disk (not to iCloud) by default
osx_skip OSX_SAVE_TO_ICLOUD || defaults write NSGlobalDomain NSDocumentSaveNewDocumentsToCloud -bool "${OSX_SAVE_TO_ICLOUD:-false}"

# 1.8 Automatically quit printer app once the print jobs complete
osx_skip OSX_PRINTER_QUIT_WHEN_DONE || defaults write com.apple.print.PrintingPrefs "Quit When Finished" -bool "${OSX_PRINTER_QUIT_WHEN_DONE:-true}"

# 1.9 Refresh app registrations used by the “Open With” menu without a database reset
osx_skip OSX_REFRESH_OPEN_WITH || /System/Library/Frameworks/CoreServices.framework/Frameworks/LaunchServices.framework/Support/lsregister -f -r -apps local,system,user

# 1.10 Display ASCII control characters using caret notation in standard text views
# Try e.g. `cd /tmp; unidecode "\x{0000}" > cc.txt; open -e cc.txt`
osx_skip OSX_SHOW_CONTROL_CHARS || defaults write NSGlobalDomain NSTextShowsControlCharacters -bool "${OSX_SHOW_CONTROL_CHARS:-true}"

# 1.18 Don't reopen an app's windows after quitting it (Resume off)
osx_skip OSX_RESUME_WINDOWS || defaults write NSGlobalDomain NSQuitAlwaysKeepsWindows -bool "${OSX_RESUME_WINDOWS:-false}"

# 1.11 Set Help Viewer windows to non-floating mode
osx_skip OSX_HELP_VIEWER_NONFLOATING || defaults write com.apple.helpviewer DevMode -bool "${OSX_HELP_VIEWER_NONFLOATING:-true}"

# 1.12 Reveal IP address, hostname, OS version, etc. when clicking the clock
# in the login window
osx_skip OSX_LOGIN_CLOCK_INFO || sudo defaults write /Library/Preferences/com.apple.loginwindow AdminHostInfo "${OSX_LOGIN_CLOCK_INFO:-HostName}"

# 1.13 Restart automatically if the computer freezes
osx_skip OSX_RESTART_ON_FREEZE || sudo systemsetup -setrestartfreeze "${OSX_RESTART_ON_FREEZE:-on}"

# 1.14 Sleep after 60 minutes of inactivity, on battery and on power
osx_skip OSX_SLEEP_MINUTES || sudo pmset -a sleep "${OSX_SLEEP_MINUTES:-60}"

# 1.16 Disable smart quotes as they’re annoying when typing code
osx_skip OSX_SMART_QUOTES || defaults write NSGlobalDomain NSAutomaticQuoteSubstitutionEnabled -bool "${OSX_SMART_QUOTES:-false}"

# 1.17 Disable smart dashes as they’re annoying when typing code
osx_skip OSX_SMART_DASHES || defaults write NSGlobalDomain NSAutomaticDashSubstitutionEnabled -bool "${OSX_SMART_DASHES:-false}"

###############################################################################
# Screen                                                                      #
###############################################################################

# 3.1 Require password immediately after sleep or screen saver begins
if ! osx_skip OSX_ASK_PASSWORD; then
    defaults write com.apple.screensaver askForPassword -int "${OSX_ASK_PASSWORD:-1}"
    defaults write com.apple.screensaver askForPasswordDelay -int 0
fi

# 3.2 Save screenshots to the Pictures/Screenshots
if ! osx_skip OSX_SCREENSHOT_DIR; then
    shots="$(osx_path "${OSX_SCREENSHOT_DIR:-${HOME}/Pictures/Screenshots}")"
    mkdir -p "${shots}"
    defaults write com.apple.screencapture location-screenshot -string "${shots}"
fi

# 3.4 Disable shadow in screenshots
osx_skip OSX_SCREENSHOT_NO_SHADOW || defaults write com.apple.screencapture disable-shadow -bool "${OSX_SCREENSHOT_NO_SHADOW:-true}"

# 3.5 Turn on font smoothing for this Mac
osx_skip OSX_FONT_SMOOTHING || defaults -currentHost write NSGlobalDomain AppleFontSmoothing -int "${OSX_FONT_SMOOTHING:-2}"

###############################################################################
# Spotlight                                                                   #
###############################################################################

# 4.1 Change indexing order and disable some search results. macOS 27 converts this
# list into DisabledUTTypes. MENU_SPOTLIGHT_SUGGESTIONS and MENU_WEBSEARCH send
# search queries to Apple.
if ! osx_skip OSX_SPOTLIGHT_RESULTS; then
    defaults write com.apple.Spotlight orderedItems -array \
        '{"enabled" = 1;"name" = "APPLICATIONS";}' \
        '{"enabled" = 1;"name" = "SYSTEM_PREFS";}' \
        '{"enabled" = 1;"name" = "DIRECTORIES";}' \
        '{"enabled" = 1;"name" = "PDF";}' \
        '{"enabled" = 1;"name" = "FONTS";}' \
        '{"enabled" = 0;"name" = "DOCUMENTS";}' \
        '{"enabled" = 0;"name" = "MESSAGES";}' \
        '{"enabled" = 0;"name" = "CONTACT";}' \
        '{"enabled" = 0;"name" = "EVENT_TODO";}' \
        '{"enabled" = 0;"name" = "IMAGES";}' \
        '{"enabled" = 0;"name" = "BOOKMARKS";}' \
        '{"enabled" = 0;"name" = "MUSIC";}' \
        '{"enabled" = 0;"name" = "MOVIES";}' \
        '{"enabled" = 0;"name" = "PRESENTATIONS";}' \
        '{"enabled" = 0;"name" = "SPREADSHEETS";}' \
        '{"enabled" = 0;"name" = "SOURCE";}' \
        '{"enabled" = 0;"name" = "MENU_DEFINITION";}' \
        '{"enabled" = 0;"name" = "MENU_OTHER";}' \
        '{"enabled" = 0;"name" = "MENU_CONVERSION";}' \
        '{"enabled" = 0;"name" = "MENU_EXPRESSION";}' \
        '{"enabled" = 0;"name" = "MENU_WEBSEARCH";}' \
        '{"enabled" = 0;"name" = "MENU_SPOTLIGHT_SUGGESTIONS";}'
    # Load new settings before rebuilding the index
    killall mds > /dev/null 2>&1
fi
# 4.3 Rebuild the index from scratch
osx_skip OSX_SPOTLIGHT_REINDEX || sudo mdutil -E / > /dev/null

###############################################################################
# Time Machine                                                                #
###############################################################################

# 5.1 Prevent Time Machine from prompting to use new hard drives as backup volume
osx_skip OSX_TIME_MACHINE_NO_NEW_DISKS || defaults write com.apple.TimeMachine DoNotOfferNewDisksForBackup -bool "${OSX_TIME_MACHINE_NO_NEW_DISKS:-true}"

###############################################################################
# Activity Monitor                                                            #
###############################################################################

# 6.1 Show the main window when launching Activity Monitor
osx_skip OSX_ACTIVITY_MAIN_WINDOW || defaults write com.apple.ActivityMonitor OpenMainWindow -bool "${OSX_ACTIVITY_MAIN_WINDOW:-true}"

# 6.2 Visualize CPU usage in the Activity Monitor Dock icon
osx_skip OSX_ACTIVITY_DOCK_ICON || defaults write com.apple.ActivityMonitor IconType -int "${OSX_ACTIVITY_DOCK_ICON:-5}"

# 6.3 Show all processes in Activity Monitor
osx_skip OSX_ACTIVITY_PROCESSES || defaults write com.apple.ActivityMonitor ShowCategory -int "${OSX_ACTIVITY_PROCESSES:-0}"

# 6.4 Sort Activity Monitor results by CPU usage
if ! osx_skip OSX_ACTIVITY_SORT; then
    defaults write com.apple.ActivityMonitor SortColumn -string "CPUUsage"
    defaults write com.apple.ActivityMonitor SortDirection -int 0
fi

###############################################################################
# Trackpad, mouse, keyboard, Bluetooth accessories, and input                 #
###############################################################################

# 7.3 Enable natural scrolling
osx_skip OSX_NATURAL_SCROLL || defaults write NSGlobalDomain com.apple.swipescrolldirection -bool "${OSX_NATURAL_SCROLL:-true}"

# 7.5 Enable full keyboard access for all controls
# (e.g. enable Tab in modal dialogs)
osx_skip OSX_KEYBOARD_ACCESS || defaults write NSGlobalDomain AppleKeyboardUIMode -int "${OSX_KEYBOARD_ACCESS:-3}"

# 7.6 Use scroll gesture with the Ctrl (^) modifier key to zoom,
# following the keyboard focus while zoomed in
if ! osx_skip OSX_SCROLL_ZOOM; then
    defaults write com.apple.universalaccess closeViewScrollWheelToggle -bool "${OSX_SCROLL_ZOOM:-true}"
    defaults write com.apple.universalaccess HIDScrollZoomModifierMask -int 262144
    defaults write com.apple.universalaccess closeViewZoomFollowsFocus -bool "${OSX_SCROLL_ZOOM:-true}"
fi

# 7.7 Disable press-and-hold for keys in favor of key repeat
osx_skip OSX_PRESS_AND_HOLD || defaults write NSGlobalDomain ApplePressAndHoldEnabled -bool "${OSX_PRESS_AND_HOLD:-false}"

# 7.8 Set a blazingly fast keyboard repeat rate
osx_skip OSX_KEY_REPEAT || defaults write NSGlobalDomain KeyRepeat -int "${OSX_KEY_REPEAT:-1}"
osx_skip OSX_KEY_REPEAT_DELAY || defaults write NSGlobalDomain InitialKeyRepeat -int "${OSX_KEY_REPEAT_DELAY:-15}"

# 7.10 Set language and text formats. The currency is part of the locale.
osx_skip OSX_LANGUAGE || defaults write NSGlobalDomain AppleLanguages -array "${OSX_LANGUAGE:-en}"
currency="@currency=${OSX_CURRENCY:-USD}"
osx_skip OSX_CURRENCY && currency=""
osx_skip OSX_LOCALE || defaults write NSGlobalDomain AppleLocale -string "${OSX_LOCALE:-en_US}${currency}"
if ! osx_skip OSX_UNITS; then
    metric=false
    [[ "${OSX_UNITS:-Inches}" == "Centimeters" ]] && metric=true
    defaults write NSGlobalDomain AppleMeasurementUnits -string "${OSX_UNITS:-Inches}"
    defaults write NSGlobalDomain AppleMetricUnits -bool "${metric}"
fi

# 7.9 Disable auto-correct
osx_skip OSX_AUTOCORRECT || defaults write NSGlobalDomain NSAutomaticSpellingCorrectionEnabled -bool "${OSX_AUTOCORRECT:-false}"

###############################################################################
# Finder                                                                      #
###############################################################################

# 8.1 Finder: allow quitting via ⌘ + Q; doing so will also hide desktop icons
osx_skip OSX_FINDER_QUIT || defaults write com.apple.finder QuitMenuItem -bool "${OSX_FINDER_QUIT:-true}"

# 8.3 Set Desktop as the default location for new Finder windows
# Codes: PfDe Desktop, PfHm Home, PfDo Documents
if ! osx_skip OSX_FINDER_NEW_WINDOW; then
    case "${OSX_FINDER_NEW_WINDOW:-PfDe}" in
        PfHm) target_path="file://${HOME}/" ;;
        PfDo) target_path="file://${HOME}/Documents/" ;;
        *) target_path="file://${HOME}/Desktop/" ;;
    esac
    defaults write com.apple.finder NewWindowTarget -string "${OSX_FINDER_NEW_WINDOW:-PfDe}"
    defaults write com.apple.finder NewWindowTargetPath -string "${target_path}"
fi

# 8.4 Show icons for hard drives, servers, and removable media on the desktop
if ! osx_skip OSX_DESKTOP_DRIVES; then
    defaults write com.apple.finder ShowExternalHardDrivesOnDesktop -bool "${OSX_DESKTOP_DRIVES:-true}"
    defaults write com.apple.finder ShowHardDrivesOnDesktop -bool "${OSX_DESKTOP_DRIVES:-true}"
    defaults write com.apple.finder ShowMountedServersOnDesktop -bool "${OSX_DESKTOP_DRIVES:-true}"
    defaults write com.apple.finder ShowRemovableMediaOnDesktop -bool "${OSX_DESKTOP_DRIVES:-true}"
fi

# 8.5 Finder: show hidden files by default
osx_skip OSX_SHOW_HIDDEN_FILES || defaults write com.apple.finder AppleShowAllFiles -bool "${OSX_SHOW_HIDDEN_FILES:-true}"

# 8.6 Finder: show all filename extensions
osx_skip OSX_SHOW_EXTENSIONS || defaults write NSGlobalDomain AppleShowAllExtensions -bool "${OSX_SHOW_EXTENSIONS:-true}"

# 8.21 Finder: show status bar
osx_skip OSX_FINDER_STATUS_BAR || defaults write com.apple.finder ShowStatusBar -bool "${OSX_FINDER_STATUS_BAR:-true}"

# 8.7 Finder: show path bar
osx_skip OSX_FINDER_PATH_BAR || defaults write com.apple.finder ShowPathbar -bool "${OSX_FINDER_PATH_BAR:-true}"

# 8.9 Display full POSIX path as Finder window title
osx_skip OSX_FINDER_POSIX_TITLE || defaults write com.apple.finder _FXShowPosixPathInTitle -bool "${OSX_FINDER_POSIX_TITLE:-true}"

# 8.10 When performing a search, search the current folder by default
osx_skip OSX_FINDER_SEARCH_SCOPE || defaults write com.apple.finder FXDefaultSearchScope -string "${OSX_FINDER_SEARCH_SCOPE:-SCcf}"

# 8.11 Disable the warning when changing a file extension
osx_skip OSX_EXTENSION_WARNING || defaults write com.apple.finder FXEnableExtensionChangeWarning -bool "${OSX_EXTENSION_WARNING:-false}"

# 8.12 Enable spring loading for directories, with a shorter delay
if ! osx_skip OSX_SPRING_LOADING; then
    defaults write NSGlobalDomain com.apple.springing.enabled -bool "${OSX_SPRING_LOADING:-true}"
    defaults write NSGlobalDomain com.apple.springing.delay -float .5
fi

# 8.13 Avoid creating .DS_Store files on network volumes
osx_skip OSX_NO_NETWORK_DS_STORE || defaults write com.apple.desktopservices DSDontWriteNetworkStores -bool "${OSX_NO_NETWORK_DS_STORE:-true}"

# 8.14 Automatically open a new Finder window when a volume is mounted
if ! osx_skip OSX_OPEN_ON_MOUNT; then
    defaults write com.apple.frameworks.diskimages auto-open-ro-root -bool "${OSX_OPEN_ON_MOUNT:-true}"
    defaults write com.apple.frameworks.diskimages auto-open-rw-root -bool "${OSX_OPEN_ON_MOUNT:-true}"
    defaults write com.apple.finder OpenWindowForNewRemovableDisk -bool "${OSX_OPEN_ON_MOUNT:-true}"
fi

# 8.15 Icon views: item info, labels at the bottom (desktop) and snap to grid
if ! osx_skip OSX_FINDER_ICON_VIEW; then
    # Show item info near icons on the desktop and in other icon views
    /usr/libexec/PlistBuddy -c "Set :DesktopViewSettings:IconViewSettings:showItemInfo true" ~/Library/Preferences/com.apple.finder.plist
    /usr/libexec/PlistBuddy -c "Set :FK_StandardViewSettings:IconViewSettings:showItemInfo true" ~/Library/Preferences/com.apple.finder.plist
    /usr/libexec/PlistBuddy -c "Set :StandardViewSettings:IconViewSettings:showItemInfo true" ~/Library/Preferences/com.apple.finder.plist

    # Show item info at the bottom of the icons on the desktop
    /usr/libexec/PlistBuddy -c "Set DesktopViewSettings:IconViewSettings:labelOnBottom true" ~/Library/Preferences/com.apple.finder.plist

    # Enable snap-to-grid for icons on the desktop and in other icon views
    /usr/libexec/PlistBuddy -c "Set :DesktopViewSettings:IconViewSettings:arrangeBy grid" ~/Library/Preferences/com.apple.finder.plist
    /usr/libexec/PlistBuddy -c "Set :FK_StandardViewSettings:IconViewSettings:arrangeBy grid" ~/Library/Preferences/com.apple.finder.plist
    /usr/libexec/PlistBuddy -c "Set :StandardViewSettings:IconViewSettings:arrangeBy grid" ~/Library/Preferences/com.apple.finder.plist
fi

# 8.15 Set grid spacing for icons on the desktop and in other icon views
if ! osx_skip OSX_FINDER_GRID_SPACING; then
    /usr/libexec/PlistBuddy -c "Set :DesktopViewSettings:IconViewSettings:gridSpacing ${OSX_FINDER_GRID_SPACING:-50}" ~/Library/Preferences/com.apple.finder.plist
    /usr/libexec/PlistBuddy -c "Set :FK_StandardViewSettings:IconViewSettings:gridSpacing ${OSX_FINDER_GRID_SPACING:-50}" ~/Library/Preferences/com.apple.finder.plist
    /usr/libexec/PlistBuddy -c "Set :StandardViewSettings:IconViewSettings:gridSpacing ${OSX_FINDER_GRID_SPACING:-50}" ~/Library/Preferences/com.apple.finder.plist
fi

# 8.15 Set the size of icons on the desktop and in other icon views
if ! osx_skip OSX_FINDER_ICON_SIZE; then
    /usr/libexec/PlistBuddy -c "Set :DesktopViewSettings:IconViewSettings:iconSize ${OSX_FINDER_ICON_SIZE:-24}" ~/Library/Preferences/com.apple.finder.plist
    /usr/libexec/PlistBuddy -c "Set :FK_StandardViewSettings:IconViewSettings:iconSize ${OSX_FINDER_ICON_SIZE:-24}" ~/Library/Preferences/com.apple.finder.plist
    /usr/libexec/PlistBuddy -c "Set :StandardViewSettings:IconViewSettings:iconSize ${OSX_FINDER_ICON_SIZE:-24}" ~/Library/Preferences/com.apple.finder.plist
fi

# 8.16 Use list view in all Finder windows by default
# Four-letter codes for the other view modes: `icnv`, `clmv`, `glyv`
osx_skip OSX_FINDER_VIEW || defaults write com.apple.finder FXPreferredViewStyle -string "${OSX_FINDER_VIEW:-Nlsv}"

# 8.17 Disable the warning before emptying the Trash
osx_skip OSX_TRASH_WARNING || defaults write com.apple.finder WarnOnEmptyTrash -bool "${OSX_TRASH_WARNING:-false}"

# 8.18 Enable AirDrop over Ethernet and on unsupported Macs running Lion
osx_skip OSX_AIRDROP_ALL_INTERFACES || defaults write com.apple.NetworkBrowser BrowseAllInterfaces -bool "${OSX_AIRDROP_ALL_INTERFACES:-true}"

# 8.19 Show the ~/Library folder
osx_skip OSX_SHOW_LIBRARY || chflags "${OSX_SHOW_LIBRARY:-nohidden}" ~/Library

# 8.20 Expand the following File Info panes:
# “General”, “Open with”, and “Sharing & Permissions”
osx_skip OSX_INFO_PANES || defaults write com.apple.finder FXInfoPanesExpanded -dict \
    General -bool "${OSX_INFO_PANES:-true}" \
    OpenWith -bool "${OSX_INFO_PANES:-true}" \
    Privileges -bool "${OSX_INFO_PANES:-true}"

###############################################################################
# Dock, Dashboard, and hot corners                                            #
###############################################################################

# 9.4 Enable spring loading for all Dock items
osx_skip OSX_DOCK_SPRING_LOAD || defaults write com.apple.dock enable-spring-load-actions-on-all-items -bool "${OSX_DOCK_SPRING_LOAD:-true}"

# 9.5 Show indicator lights for open applications in the Dock
osx_skip OSX_DOCK_INDICATORS || defaults write com.apple.dock show-process-indicators -bool "${OSX_DOCK_INDICATORS:-true}"

# 9.8 Don’t group windows by application in Mission Control
# (i.e. use the old Exposé behavior instead)
osx_skip OSX_MISSION_CONTROL_GROUP || defaults write com.apple.dock expose-group-by-app -bool "${OSX_MISSION_CONTROL_GROUP:-false}"

# 9.9 Don’t automatically rearrange Spaces based on most recent use
osx_skip OSX_DOCK_MRU_SPACES || defaults write com.apple.dock mru-spaces -bool "${OSX_DOCK_MRU_SPACES:-false}"

# 9.10 Automatically hide and show the Dock
osx_skip OSX_DOCK_AUTOHIDE || defaults write com.apple.dock autohide -bool "${OSX_DOCK_AUTOHIDE:-true}"

###############################################################################
# Terminal & Ghostty                                                          #
###############################################################################

# 12.1 Only use UTF-8 in Terminal.app
osx_skip OSX_TERMINAL_UTF_ONLY || defaults write com.apple.terminal StringEncodings -array 4

# Coding font for the Dracula profiles: Fira Code, else JetBrains Mono.
font="$(theme_font)"
font_ps="${font// /}-Regular"

# 12.2 Import the Dracula profile into Terminal.app and make it the default. With a
# coding font installed it uses that font at 13 pt; ligatures come with the font.
osx_skip OSX_TERMINAL_DRACULA || osascript <<EOD ||

tell application "Terminal"

    local allOpenedWindows
    local initialOpenedWindows
    local windowID
    set themeName to "Dracula"

    (* Store the IDs of all the open terminal windows. *)
    set initialOpenedWindows to id of every window

    (* Open the custom theme so that it gets added to the list
       of available terminal themes (note: this will open two
       additional terminal windows). *)
    do shell script "open '${INIT_DIR}/" & themeName & ".terminal'"

    (* Wait a little bit to ensure that the custom theme is added. *)
    delay 1

    (* Set the custom theme as the default terminal theme. *)
    set default settings to settings set themeName
    if "${font}" is not "" then
        set font name of settings set themeName to "${font_ps}"
        set font size of settings set themeName to 13
    end if

    (* Get the IDs of all the currently opened terminal windows. *)
    set allOpenedWindows to id of every window

    repeat with windowID in allOpenedWindows

        (* Close the additional windows that were opened in order
           to add the custom theme to the list of terminal themes. *)
        if initialOpenedWindows does not contain windowID then
            (* Closing while its shell still starts makes Terminal ask to
               terminate processes, so wait up to 15 seconds. *)
            repeat 60 times
                if not busy of tab 1 of (first window whose id is windowID) then exit repeat
                delay 0.25
            end repeat
            close (every window whose id is windowID)

        (* Change the theme for the initial opened terminal windows
           to remove the need to close them in order for the custom
           theme to be applied. *)
        else
            set current settings of tabs of (every window whose id is windowID) to settings set themeName
        end if

    end repeat

end tell

EOD
    warn "Could not set the Dracula profile in Terminal. Allow this app to control Terminal in System Settings > Privacy & Security > Automation, then run: ./.dots '--only=Terminal & Ghostty' osx"

# 12.3 Ghostty: its built-in Dracula theme and the coding font; 12.4 no prompt
# when closing a window. Only these keys change; other lines stay.
keys=()
osx_skip OSX_GHOSTTY_DRACULA || keys+=(theme Dracula)
osx_skip OSX_GHOSTTY_CONFIRM_CLOSE || keys+=(confirm-close-surface "${OSX_GHOSTTY_CONFIRM_CLOSE:-false}")
[[ -n "${font}" ]] && ! osx_skip OSX_GHOSTTY_DRACULA && keys+=(font-family "${font}")
[[ ${#keys[@]} -gt 0 ]] && conf_set "${HOME}/.config/ghostty/config" "${keys[@]}"

###############################################################################
# Editors                                                                     #
###############################################################################

# Dracula and the coding font (Fira Code, else JetBrains Mono) in the editors
# that are installed. Only the keys named here change; other settings stay.
font="$(theme_font)"

# 12b.1 VS Code: the Dracula extension, its theme, and the font in the editor and terminal
code_bin="$(command -v code || echo "/Applications/Visual Studio Code.app/Contents/Resources/app/bin/code")"
if [[ -x "${code_bin}" ]] && ! osx_skip OSX_EDITOR_VSCODE; then
    "${code_bin}" --install-extension dracula-theme.theme-dracula > /dev/null || warn "Dracula for VS Code failed to install."
    keys=(workbench.colorTheme "Dracula Theme")
    [[ -n "${font}" ]] && keys+=(editor.fontFamily "${font}" terminal.integrated.fontFamily "${font}")
    json_set "${HOME}/Library/Application Support/Code/User/settings.json" "${keys[@]}"
fi

# 12b.2 Vim: Dracula as a native package; the repo's .vimrc turns it on
vim_pack="${HOME}/.vim/pack/themes/start/dracula"
if osx_skip OSX_EDITOR_VIM; then
    :
elif [[ -d "${vim_pack}/.git" ]]; then
    git -C "${vim_pack}" pull -q || warn "Could not update Dracula for Vim."
else
    git clone -q --depth 1 https://github.com/dracula/vim.git "${vim_pack}" || warn "Could not download Dracula for Vim."
fi

###############################################################################
# TextEdit                                                                    #
###############################################################################

# Use plain text mode for new TextEdit documents
defaults write com.apple.TextEdit RichText -int 0
# Open and save files as UTF-8 in TextEdit
defaults write com.apple.TextEdit PlainTextEncoding -int 4
defaults write com.apple.TextEdit PlainTextEncodingForWrite -int 4
# Set tab width to 4 instead of the default 8
defaults write com.apple.TextEdit "TabWidth" '4'

###############################################################################
# Google Chrome                                                               #
###############################################################################

# 16.1 Allow installing user scripts via GitHub Gist or Userscripts.org
osx_skip OSX_CHROME_USER_SCRIPTS || defaults write com.google.Chrome ExtensionInstallSources -array "https://gist.githubusercontent.com/" "http://userscripts.org/*"

# 16.2 Disable the all too sensitive backswipe on trackpads and Magic Mouse
if ! osx_skip OSX_CHROME_SWIPE_BACK; then
    defaults write com.google.Chrome AppleEnableSwipeNavigateWithScrolls -bool "${OSX_CHROME_SWIPE_BACK:-false}"
    defaults write com.google.Chrome AppleEnableMouseSwipeNavigateWithScrolls -bool "${OSX_CHROME_SWIPE_BACK:-false}"
fi

# 16.3 Use the system-native print preview dialog
osx_skip OSX_CHROME_SYSTEM_PRINT || defaults write com.google.Chrome DisablePrintPreview -bool "${OSX_CHROME_SYSTEM_PRINT:-true}"

# 16.4 Expand the print dialog by default
osx_skip OSX_CHROME_PRINT_EXPANDED || defaults write com.google.Chrome PMPrintingExpandedStateForPrint2 -bool "${OSX_CHROME_PRINT_EXPANDED:-true}"

###############################################################################
# Kill affected applications                                                  #
###############################################################################

for app in "Activity Monitor" "cfprefsd" "Dock" "Finder" "Google Chrome" "SystemUIServer"; do
    killall "${app}" > /dev/null 2>&1
done
echo "Done. Note that some of these changes require a logout/restart of your OS to take effect.  At a minimum, be sure to restart your Terminal."
