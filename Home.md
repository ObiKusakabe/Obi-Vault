---
tags:
  - moc
  - dashboard
  - obi-vault
---

# Obi-Vault — Shared Knowledge & Antigravity Ecosystem

Welcome to **Obi-Vault**, a GitHub-synced Obsidian vault and modular Antigravity plugin suite designed to keep skills, workflows, and learned experience identical across Windows PCs.

---

## Core Memory (Obsidian Graph)

- [[memory/preferences|Work Preferences & Tech Stack]] — Personal working style, coding defaults, and tool conventions.
- [[memory/lessons/_index|Experience Lessons (Harness²)]] — Evidence-supported lessons captured by the Harness² Experience Reflector.
- [[memory/harnesses/_index|Adopted Harnesses]] — Proven domain harnesses (prompts, guardrails, verification checklists).

> [!tip] Private Local Notes
> Anything placed inside `memory/private/` is ignored by `.gitignore` and stays strictly local on this PC—never pushed to GitHub.

---

## Modular Antigravity Plugins (`plugins/`)

Registered globally via `~/.gemini/config/plugins.json`:

| Plugin | Folder | Purpose |
| :--- | :--- | :--- |
| **Obi Vault Core** | `plugins/obi-vault-core/` | Connects Antigravity to this vault (`rules/AGENTS.md`) + `sync-vault` skill |
| **Harness²** | `plugins/harness2/` | Recursive Propose–Probe–Compose optimization + persistent Experience Reflector |
| **UI/UX Pro Max** | `plugins/ui-ux-pro-max/` | Local offline BM25 design intelligence (styles, palettes, fonts, UX rules, stacks) |
| **Agent Reach** | `plugins/agent-reach/` | Read-only multi-platform web/YouTube/GitHub/social search & reading CLI skill |

---

## Sync & Maintenance

- **Quick Sync (PowerShell):** `.\scripts\sync.ps1` (or `.\scripts\sync.ps1 -Message "add lesson"`)
- **Obsidian Git:** Auto-pull on startup + periodic commit-and-sync inside Obsidian
- **Bootstrap New PC:** `.\scripts\setup.ps1` (see [[AGENTS]] and [[README]])
- **Update Upstream Skills:** `.\scripts\update-upstream.ps1`
