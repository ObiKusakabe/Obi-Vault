---
tags:
  - lesson
  - harness2
  - windows
  - antigravity
domain: workflows
confidence: high
created: 2026-12-03
updated: 2026-12-03
---

# Antigravity `plugins.json` Requires Absolute Forward-Slash Paths on Windows

Back to [[memory/lessons/_index|Experience Lessons]]

## Context
Registering an external plugin directory globally in `~/.gemini/config/plugins.json` on Windows.

## Behavioral Contrast (Evidence)
- **Baseline (Failed):** Writing `{"entries":[{"path":"~/Downloads/Obi-Vault/plugins"}]}` caused `GetAllPlugins` to skip the directory silently on Windows (0 external plugins discovered).
- **Refined (Succeeded):** Writing an absolute forward-slash path (`C:/Users/<user>/Downloads/Obi-Vault/plugins`, computed dynamically at setup time via `($PluginsDirAbs -replace '\\', '/')`) caused Antigravity's `GetAllPlugins` RPC to discover all 4 plugins immediately.

## Reusable Rule
On Windows, always write resolved absolute forward-slash paths into `~/.gemini/config/plugins.json` dynamically inside `setup.ps1` (never commit machine-local paths to the repo), and always verify live registration via `GetAllPlugins` RPC.

## Related
- [[Home]]
- [[memory/lessons/windows-plugin-staging-eperm|Windows Plugin Staging EPERM with Live File Watchers]]
