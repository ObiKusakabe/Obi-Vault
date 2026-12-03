---
tags:
  - preferences
  - memory
  - core
updated: 2026-12-03
---

# Work Preferences & Tech Stack

> Edit this file anytime in Obsidian and sync via `scripts/sync.ps1` or Obsidian Git so Antigravity behaves identically across all PCs.

## Communication & Language
- **Primary language:** Indonesian (casual, concise, clear) with English technical terms where natural.
- **Response style:** Direct, actionable, structured with GitHub-flavored Markdown; avoid fluff.
- **Decision making:** Clarify ambiguities before making major architectural assumptions; offer a clear recommended option first.

## Environment & Tooling
- **Operating System:** Windows (both primary and secondary PCs), PowerShell.
- **Knowledge Base:** Obsidian (`~/Downloads/Obi-Vault`) synced via GitHub + Obsidian Git + `scripts/sync.ps1`.
- **Runtimes:** Python 3.12+, Node.js (via `nvm4w`), Git (with Git Credential Manager).

## Engineering & Design Standards
- **Frontend / UI:** Consult the `ui-ux-pro-max` skill before designing or styling interfaces so typography, color tokens, spacing, and accessibility meet high standards.
- **Complex Tasks:** Use `harness2` (`Propose → Probe → Compose`) when tackling high-stakes architecture, multi-option design, or debugging tasks, then record proven lessons in [[memory/lessons/_index|Experience Lessons]].
- **Research & External Content:** Use built-in tools first; invoke `agent-reach` when needing structured transcripts, GitHub/Reddit/X threads, or deeper read-only platform extraction.
- **Safety:** Never commit secrets, `.env` files, cookies, or personal local paths into `Obi-Vault` (public repo). Put local-only private notes in `memory/private/`.
