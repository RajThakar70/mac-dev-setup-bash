---
type: design
summary: "Coding fonts and the Dracula theme for terminals and editors"
updated: 2026-12-20
status: built
stage: S3
---
# Fonts and Dracula (approved design, 2026-12-04)

Design: section 4 of [macos-review.md](../reports/2026-12-04-macos-settings-review.md), approved with changes.

1. Tests first (`tests/cases.sh`): `theme_font` picks Fira Code over JetBrains Mono, `json_set` merges keys without losing others and leaves unparsable files alone, the iTerm2 profile template is valid JSON, and `osx` offers an `Editors` section.
2. `lib/common.sh`: `theme_font` (font family from `~/Library/Fonts` and `/Library/Fonts`) and `json_set FILE KEY VALUE...` (python3; strips whole-line `//` comments, keeps a `.bak`).
3. `Brewfile` and catalog: `font-fira-code` (on) and `font-jetbrains-mono` (optional) casks in a Fonts group; drop MacDown 3000, Firefox, Alfred, GIMP, Inkscape.
4. `scripts/macos.sh` section 12: import `init/Dracula.terminal` and set the font by AppleScript; iTerm2 Dynamic Profile from `init/Dracula.iterm.json`, made default.
5. New section `Editors`: VS Code extension and 3 settings, Sublime Text scheme plus `color_scheme`/`font_face`, Vim package clone.
6. Repo dotfiles: `.vimrc` uses Dracula; `.bash_prompt`/`.zsh_prompt` use the Dracula 256-colour palette.
7. Docs: settings list, review, README, scripts notes, PROGRESS, TASKS.

Terminal ligatures: Terminal has no ligature setting (no such string in its binary on 27.2.1); this Mac's Dracula profile uses FiraCode-Retina and shows ligatures, so they come with the font.
