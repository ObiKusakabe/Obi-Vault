---
tags:
  - lesson
  - harness2
  - windows
domain: workflows
confidence: high
created: 2026-12-03
updated: 2026-12-03
---

# Windows Plugin Staging EPERM with Live File Watchers

Back to [[memory/lessons/_index|Experience Lessons]]

## Context
Installing or upgrading Antigravity sidecar plugins on Windows while Antigravity App is actively running.

## Behavioral Contrast (Evidence)
- **Baseline (Failed):** Staging extracted plugin files inside `~/.gemini/config/plugins/.<name>.staging-*` caused Antigravity's live plugin watcher to detect `plugin.json` immediately and launch the sidecar from inside the staging directory, causing Windows `fs.renameSync` to fail with `EPERM`.
- **Refined (Succeeded):** Staging extracted files inside `%TEMP%` on the same volume (`C:`) kept the staging folder invisible to the watcher until a single atomic `renameSync` moved it directly into its final path.

## Reusable Rule
On Windows, never stage plugin directories inside a live-watched `~/.gemini/config/plugins/` folder. Always stage in `%TEMP%` (same drive) before moving atomically, or register an already-complete external directory via `~/.gemini/config/plugins.json`.

## Related
- [[Home]]
- [[memory/preferences|Work Preferences]]
