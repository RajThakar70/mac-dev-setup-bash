# Decisions

- 2026-11-28: Test on a local Tart macOS VM. Why: disposable clean Mac where the app UI can be clicked through. Not installed yet.
- 2026-11-28: Scripts first, all-Swift app afterwards. Why: user wants the script version working before converting.
- 2026-11-28: Xcode installed, so theme colours live in an asset catalog and tests run with xcodebuild.
- 2026-11-29: Refresh Launch Services registrations without a database reset. The reset option in macOS 27 requires a reboot. Keep the Dock section ID for CLI callers.
