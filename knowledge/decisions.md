# Decisions

- 2026-11-28: Test on a local Tart macOS VM. Why: disposable clean Mac where the app UI can be clicked through. Not installed yet.
- 2026-11-28: Scripts first, all-Swift app afterwards. Why: user wants the script version working before converting.
- 2026-11-28: Xcode installed, so theme colours live in an asset catalog and tests run with xcodebuild.
- 2026-11-29: Refresh Launch Services registrations without a database reset. The reset option in macOS 27 requires a reboot. Keep the Dock section ID for CLI callers.
- 2026-12-04: Drop `LSQuarantine`. Why: no documented replacement, and `spctl --master-disable` disables Gatekeeper entirely and needs a System Settings click; the user wants script-only settings.
- 2026-12-04: Fira Code wins when both coding fonts are installed. Editor settings are merged key by key (`json_set`), never overwritten. Why: user's choice in the review.
- 2026-12-04: Resume off and language/units became active settings. Why: user chose "make active".
- 2026-12-04: Native sidebar, checkbox tiles and macOS type sizes (26/17/13); brand colours kept. Why: user approved the ui-ux-pro-max design pass; the skill's suggested web palette and Google fonts didn't suit a native app.
- 2026-12-04: Apple updates: Command Line Tools update first and on their own; macOS updates are opt-in (unticked, `[y/N]` in the CLI) and never include the next major macOS; low space asks to skip. Why: `--all` pulled in macOS 27 and, when space was short, refused everything including CLT.
