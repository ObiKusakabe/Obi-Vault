# AGENTS.md: AI Onboarding Contract for `Obi-Vault`

Repository: `https://github.com/ObiKusakabe/Obi-Vault`  
Default Local Path (Windows): `~/Downloads/Obi-Vault` (`$env:USERPROFILE\Downloads\Obi-Vault`)

---

## One-Sentence Setup Prompt for a New Windows PC

Paste this sentence to **Antigravity** on your other PC to clone, bootstrap, verify plugins, and guide Obsidian setup automatically:

> Read `AGENTS.md` in `https://github.com/ObiKusakabe/Obi-Vault`, clone it to `~/Downloads/Obi-Vault`, run the Windows setup script, verify all plugins are active in Antigravity, and guide me to open it as an Obsidian vault with Obsidian Git.

---

## Mandatory Safety Boundaries

Every AI agent operating on this repository **MUST** obey these 5 rules:

1. **Public Repo Privacy:** `Obi-Vault` is a **public** repository. Never commit secrets, API keys, `.env` files, cookies, tokens, personal emails, or hardcoded local usernames (`C:\Users\<name>\...`). Always use `~/` or `$env:USERPROFILE` in configs and docs. Store machine-only private notes inside `memory/private/` (gitignored).
2. **Never Clobber `~/.gemini/config/config.json`:** Do not hand-edit `config.json`. Register plugins exclusively via `~/.gemini/config/plugins.json` using `scripts/setup.ps1`, and give the user clickable `customization://<dir>` links to toggle plugins in the UI.
3. **Never Kill Antigravity:** Never execute `taskkill` or `Stop-Process` on Antigravity during an active session. Plugin registration in `plugins.json` takes effect without killing the app.
4. **Preserve Upstream Licenses:** Vendored community skills under `plugins/` (`ui-ux-pro-max`, `agent-reach`, `stitch-skills`, `figma-skills`, `craft-skills`) keep their upstream `LICENSE` files. Use `scripts/update-upstream.ps1` to refresh them cleanly.
5. **Safe Git Sync:** Always pull with rebase (`scripts/sync.ps1`) before pushing so edits made on PC 1 and PC 2 (via CLI or Obsidian Git) merge cleanly without overwriting work.

---

## Fast Setup Playbook (Windows PC #2)

### Step 1: Clone the Repository
```powershell
cd "$env:USERPROFILE\Downloads"
git clone https://github.com/ObiKusakabe/Obi-Vault.git
cd "$env:USERPROFILE\Downloads\Obi-Vault"
```
*(If the folder already exists, run `git -C "$env:USERPROFILE\Downloads\Obi-Vault" pull --rebase --autostash origin main` instead.)*

### Step 2: Run the Idempotent Bootstrap Script
```powershell
powershell -ExecutionPolicy Bypass -File "$env:USERPROFILE\Downloads\Obi-Vault\scripts\setup.ps1"
```

What `setup.ps1` does automatically:
- Registers `<repo>/plugins` (absolute forward-slash path) inside `~/.gemini/config/plugins.json` without removing existing entries.
- Verifies `git`, `python`, `node`, and `yt-dlp`.
- Installs/verifies the `agent-reach` Python CLI (`pip install git+https://github.com/Panniantong/Agent-Reach.git`).
- Smoke-tests `ui-ux-pro-max`'s local Python search script.
- Checks whether optional companion plugin `antigravity-context-monitor` is installed (and prints its one-liner if missing).

### Step 3: Verify Live Plugin Discovery in Antigravity
Verify via Antigravity Language Server RPC (`GetAllPlugins`, filtered) that these 4 plugins appear:
- `obi-vault-core` (rule `rules/AGENTS.md` + skill `sync-vault`)
- `harness2` (skill `harness2`)
- `ui-ux-pro-max` (skill `ui-ux-pro-max`)
- `agent-reach` (skill `agent-reach`)

Then give the user direct clickable links:
- `[Obi Vault Core](customization://obi-vault-core)`
- `[Harness²](customization://harness2)`
- `[UI/UX Pro Max](customization://ui-ux-pro-max)`
- `[Agent Reach](customization://agent-reach)`

### Step 4: Guide the User to Open the Vault in Obsidian
Instruct the user to:
1. Open **Obsidian**, click the vault switcher (bottom-left), choose **Open folder as vault**, and select `Downloads\Obi-Vault`.
2. Open `Home.md` to verify the dashboard & wikilinks work.
3. Enable Community Plugins (**Settings > Community plugins > Turn on community plugins**), search and install **Git** (`obsidian-git`), and configure:
   - **Auto pull on startup:** ON
   - **Auto commit-and-sync interval:** `10` minutes (or manual via `Ctrl+P` > `Git: Commit-and-sync`)
   - **Pull updates on startup / Merge strategy:** `Rebase`

---

## Vault Map (How AI Agents Use `Obi-Vault`)

```text
Obi-Vault/
├── Home.md                       # Obsidian Dashboard (MOC)
├── AGENTS.md                     # This onboarding contract
├── README.md                     # English quickstart guide (with ID switcher)
├── README.id.md                  # Indonesian quickstart guide (with EN switcher)
├── memory/
│   ├── preferences.md            # Personal working style & tech stack
│   ├── lessons/
│   │   ├── _index.md             # MOC of Harness² evidence-supported lessons
│   │   └── _template.md          # Lesson template
│   ├── harnesses/
│   │   ├── _index.md             # MOC of adopted domain harnesses
│   │   └── _template.md          # Harness template (8 Harness² dimensions)
│   └── private/                  # Gitignored local-only notes (never pushed)
├── plugins/
│   ├── obi-vault-core/           # Always-on vault bridge rule + sync-vault skill
│   ├── harness2/                 # Propose-Probe-Compose + Experience Reflector skill
│   ├── ui-ux-pro-max/            # Vendored UI/UX design intelligence skill
│   ├── agent-reach/              # Vendored multi-platform read-only search skill
│   ├── stitch-skills/            # Vendored Google Stitch MCP agent skills
│   ├── figma-skills/             # Vendored Figma MCP agent skills
│   └── craft-skills/             # Vendored Storytold Craft / FigCraft agent skills
└── scripts/
    ├── setup.ps1                 # Windows PC bootstrap
    ├── sync.ps1                  # Hybrid Git pull/commit/push helper
    └── update-upstream.ps1       # Refresh vendored upstream skills
```
