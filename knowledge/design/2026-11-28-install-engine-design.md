---
type: design
summary: "How the app runs .dots: one item per run, password dialog, states and log"
updated: 2026-12-20
status: built
stage: S2
---
# Install engine (design approved 2026-11-28)

- App bundles the scripts and dotfiles, runs `.dots` as the user, one item per run; macOS sections run together (they restart Finder and Dock).
- Password: `SUDO_ASKPASS` dialog helper; sudo prompts only when a command needs it. The app never stores it.
- Queued / Installing / Installed / Failed with a log; failures don't stop the rest; Stop button; confirm before start.
- Real installs are tested only in the VM. Retry is later.
