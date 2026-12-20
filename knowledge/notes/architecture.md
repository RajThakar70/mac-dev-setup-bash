---
type: note
summary: Short map of how the app, the scripts and releases fit together
updated: 2026-12-20
module: architecture
---
# Architecture

`./.dots` is the one entry point, from Terminal and from the app. The app holds no install logic of its own. Details: [app](app.md), [scripts](scripts.md), [releases](release.md).

## Install flow

```mermaid
flowchart LR
  W[Wizard choices]:::input --> T[InstallTask: one per item]:::gate
  T --> I[Installer: one at a time]:::gate
  I --> D[.dots --only=ITEM step]:::gate
  D --> S[scripts/install.sh, shell.sh, macos.sh]:::gate
  S --> R[Exit status: row state and log]:::output
```
