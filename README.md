<p align="left">
  <a href="./README.md"><img src="https://img.shields.io/badge/English-active-111827?style=for-the-badge" alt="English"></a>
  <a href="./README.id.md"><img src="https://img.shields.io/badge/Bahasa_Indonesia-switch-e5e7eb?style=for-the-badge" alt="Bahasa Indonesia"></a>
</p>

# Obi-Vault

My personal Obsidian vault and Antigravity setup synced through GitHub. The goal is simple: keep the same skills, preferences, and learned notes across all my Windows machines.

## What's Inside

- `plugins/obi-vault-core`: connects Antigravity to this vault (`rules/AGENTS.md`) and includes the `sync-vault` skill.
- `plugins/harness2`: Antigravity adaptation of Google Research's Harness² (`Propose-Probe-Compose` workflows plus an Experience Reflector that writes lessons into Obsidian).
- `plugins/ui-ux-pro-max`: local UI/UX design database and Python BM25 search script vendored from `nextlevelbuilder/ui-ux-pro-max-skill`.
- `plugins/agent-reach`: read-only multi-platform search and reading skill (Web, YouTube transcripts, GitHub, Reddit, X, etc.) vendored from `Panniantong/Agent-Reach`.
- `plugins/stitch-skills`: official Google Labs Stitch MCP skills (16 skills for screen generation, `DESIGN.md` extraction, React/shadcn/React Native/Remotion builds, and prompt enhancement) vendored from `google-labs-code/stitch-skills`.
- `plugins/figma-skills`: official Figma agent skills (18 skills for `figma-use`, `figma-design-to-code`, Code Connect, prototyping, motion, FigJam, and Slides) vendored from `figma/mcp-server-guide`.
- `plugins/craft-skills`: Storytold Craft / FigCraft agent skills (19 skills including `figcraft`, `photocraft`, `vectorcraft`, `designcraft`, and the Storytold router) vendored from `hermes-pro/storytold-skills`.
- `memory/`: Obsidian notes for working preferences (`preferences.md`), evidence-backed lessons (`lessons/`), and reusable domain harnesses (`harnesses/`). Local-only notes go in `memory/private/` (gitignored).

## Setup on Another Windows PC

### Fast Way (Using Antigravity)
Open Antigravity on the second PC and paste this prompt:

> Read `AGENTS.md` in `https://github.com/ObiKusakabe/Obi-Vault`, clone it to `~/Downloads/Obi-Vault`, run the Windows setup script, verify all plugins are active in Antigravity, and guide me to open it as an Obsidian vault with Obsidian Git.

### Manual Way (PowerShell)
1. Make sure **Git**, **Python 3.10+**, **Node.js 20+**, and **Obsidian** are installed.
2. Clone the repo into `Downloads`:
   ```powershell
   cd "$env:USERPROFILE\Downloads"
   git clone https://github.com/ObiKusakabe/Obi-Vault.git
   ```
3. Run the bootstrap script:
   ```powershell
   powershell -ExecutionPolicy Bypass -File "$env:USERPROFILE\Downloads\Obi-Vault\scripts\setup.ps1"
   ```
   This registers `plugins/` in `~/.gemini/config/plugins.json`, installs the `agent-reach` CLI via `pip`, and checks `ui-ux-pro-max`.
4. Open the vault in **Obsidian**:
   - Click the Vault Switcher (bottom-left), choose **Open folder as vault**, and pick `Downloads\Obi-Vault`.
   - Open `Home.md` to browse the dashboard and graph.
5. Set up **Obsidian Git** for automatic sync:
   - Go to **Settings > Community plugins > Turn on community plugins > Browse**, install **Git** (`obsidian-git`), and enable it.
   - Recommended settings: **Auto pull on startup** ON, **Auto commit-and-sync interval** `10` minutes, and **Merge strategy** set to `Rebase`.
6. Optional: install **Antigravity Context Monitor** on the second PC as well:
   ```powershell
   $f = Join-Path $env:TEMP 'acm-install.mjs'; irm 'https://raw.githubusercontent.com/AGI-is-going-to-arrive/Antigravity-Context-Window-Monitor/main/scripts/install-app-plugin.mjs' -OutFile $f; node $f --from-github; Remove-Item $f -Force
   ```

## Daily Workflow

- **From Obsidian:** edit notes inside `memory/`, then let **Obsidian Git** auto-sync (or run `Ctrl+P` > `Git: Commit-and-sync`).
- **From PowerShell / Antigravity:**
  ```powershell
  .\scripts\sync.ps1
  # or with a custom commit message:
  .\scripts\sync.ps1 -Message "harness2: add new lesson"
  ```
- **Refresh vendored skills (`ui-ux-pro-max`, `agent-reach`, `stitch-skills`, `figma-skills`, `craft-skills`):**
  ```powershell
  .\scripts\update-upstream.ps1
  ```

## Adding New Skills or Plugins

Create a new folder under `plugins/<plugin-name>/` with a `plugin.json` and `skills/<skill-name>/SKILL.md`, then run `.\scripts\sync.ps1`. Once the other PC pulls the changes, Antigravity picks up the new plugin automatically.
