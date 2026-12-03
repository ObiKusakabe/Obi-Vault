---
name: sync-vault
description: >-
  Capture lessons, preference updates, or adopted harnesses into the Obi-Vault Obsidian vault
  (~/Downloads/Obi-Vault) and safely sync changes with GitHub via scripts/sync.ps1 so all
  Windows PCs stay identical. Use when the user asks to sync their vault, save a lesson,
  update preferences, or pull the latest skills/memory from GitHub.
---

# Sync Vault (`Obi-Vault`)

Manage knowledge updates and safe two-way GitHub sync for `~/Downloads/Obi-Vault` (`$env:USERPROFILE\Downloads\Obi-Vault`).

## Safety Checklist (Public Repo)

Before writing or committing anything to `Obi-Vault`, verify:
1. **Zero Secrets:** No API keys, tokens, cookies, `.env` contents, or passwords.
2. **Zero PII / Hardcoded Paths:** Never hardcode `C:\Users\<username>\...` in docs or scripts; use `~/` or `$env:USERPROFILE`.
3. **Private Notes Stay Local:** Any sensitive or personal-only note goes in `memory/private/` (gitignored).

## Workflow A: Pull Latest Changes Only

When starting work on a PC after working on another PC:

```powershell
powershell -ExecutionPolicy Bypass -File "$env:USERPROFILE\Downloads\Obi-Vault\scripts\sync.ps1" -PullOnly
```

## Workflow B: Save a Lesson or Preference Update

1. Read `memory/lessons/_template.md` (for lessons) or `memory/preferences.md` (for preferences).
2. Create or update the Markdown note using clean YAML frontmatter and Obsidian `[[wikilinks]]`.
3. If creating a new lesson or harness, add a link under the matching section in `memory/lessons/_index.md` or `memory/harnesses/_index.md`.
4. Confirm there are no secrets or local username paths in `git diff`.

## Workflow C: Full Two-Way Sync (Pull + Commit + Push)

Run the hybrid sync script with a descriptive commit message:

```powershell
powershell -ExecutionPolicy Bypass -File "$env:USERPROFILE\Downloads\Obi-Vault\scripts\sync.ps1" -Message "<concise summary>"
```

If a rebase conflict occurs, **stop**, inspect the conflicting files, resolve them carefully (never discard notes silently), and re-run `git rebase --continue` before pushing.
