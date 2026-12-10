---
tags:
  - preferences
  - memory
  - core
updated: 2026-12-10
---

# Work Preferences & Tech Stack

> Edit this file anytime in Obsidian and sync via `scripts/sync.ps1` or Obsidian Git so Antigravity behaves identically across all PCs.

## Communication & Writing Style
- **Primary language:** Indonesian (casual, concise, clear) with English technical terms where natural.
- **Tone:** Natural and human, like a real developer writing notes. Skip generic AI filler, dramatic warning callouts, and promotional buzzwords.
- **Punctuation:** Never use em-dashes (long dashes) or en-dashes. Use commas, colons, parentheses, periods, or normal hyphens (`-`) instead.
- **Decision making:** Clarify ambiguities before making major architectural assumptions; offer a clear recommended option first.
- **Obi-Vault material approval:** Whenever an AI agent needs or is asked to use `Obi-Vault`, first list the candidate notes, lessons, or harnesses available in the vault and ask the user which materials they approve to use before loading and applying them.

## Environment & Tooling
- **Operating System:** Windows (both primary and secondary PCs), PowerShell.
- **Knowledge Base:** Obsidian (`~/Downloads/Obi-Vault`) synced via GitHub + Obsidian Git + `scripts/sync.ps1`.
- **Runtimes:** Python 3.12+, Node.js (via `nvm4w`), Git (with Git Credential Manager).

## Engineering & Design Standards
- **Frontend / UI:** Consult the `ui-ux-pro-max` skill before designing or styling interfaces so typography, color tokens, spacing, and accessibility stay solid.
- **Complex Tasks:** Use `harness2` (`Propose-Probe-Compose`) when tackling high-stakes architecture, multi-option design, or debugging tasks, then record proven lessons in [[memory/lessons/_index|Experience Lessons]].
- **Research & External Content:** Use built-in tools first; invoke `agent-reach` when needing structured transcripts, GitHub/Reddit/X threads, or deeper read-only platform extraction.
- **Safety:** Never commit secrets, `.env` files, cookies, or personal local paths into `Obi-Vault` (public repo). Put local-only private notes in `memory/private/`.
