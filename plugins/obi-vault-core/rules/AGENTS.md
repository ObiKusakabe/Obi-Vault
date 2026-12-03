# Obi-Vault Shared Brain Bridge

The user maintains a cross-device Obsidian vault and AI knowledge repository at `~/Downloads/Obi-Vault` (Windows: `%USERPROFILE%\Downloads\Obi-Vault`).

- **Natural Writing Style:** Write clearly and naturally like a person, without robotic AI phrasing, unnecessary warning boxes, or buzzword filler. Never use em-dashes (long dashes) or en-dashes in responses, READMEs, or notes; use commas, colons, parentheses, periods, or normal hyphens (`-`) instead.
- **Progressive Memory Lookup:** For non-trivial tasks (architecture, UI design, multi-step debugging, or domain workflows), check `~/Downloads/Obi-Vault/memory/preferences.md`, `memory/lessons/_index.md`, and `memory/harnesses/_index.md` on demand. Never dump every note into context unnecessarily.
- **Public Repo Privacy Guardrail:** `Obi-Vault` is synced to a **public** GitHub repository. Never write secrets, API keys, tokens, cookies, `.env` values, personal emails, or hardcoded user-specific local paths (`C:\Users\<name>\...`) into tracked vault files. Local-only private notes belong strictly under `memory/private/` (gitignored).
- **Capturing & Syncing Knowledge:** When saving a new lesson, preference update, or adopted harness into `Obi-Vault`, use Obsidian YAML frontmatter and `[[wikilinks]]`, update the corresponding `_index.md`, and use the `sync-vault` skill (or `scripts/sync.ps1`) when the user wants changes pushed to GitHub.
- **Proactive Reflection Offer:** After solving a tricky bug, non-trivial architecture decision, or reusable workflow insight, briefly offer to save the evidence-backed lesson into `Obi-Vault/memory/lessons/` and sync it so both PCs benefit (never write or push without user confirmation unless already requested).
