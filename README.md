# Obi-Vault

**Obi-Vault** adalah Obsidian Vault sekaligus repositori GitHub pribadi untuk menyinkronkan ekosistem **Antigravity** (plugins, skills, preferensi kerja, dan memori pembelajaran *Harness²*) agar kedua PC Windows memiliki "kepintaran" yang sama persis.

---

## Isi Ekosistem

- **`plugins/obi-vault-core`** — Global rule ringan yang menghubungkan Antigravity ke vault ini + skill `sync-vault`.
- **`plugins/harness2`** — Adaptasi *Google Research Harness²* untuk Antigravity (*Propose–Probe–Compose* paralel/sekuensial + *Experience Reflector* ke Obsidian).
- **`plugins/ui-ux-pro-max`** — Design intelligence lokal (50+ gaya UI, 190+ palet warna, font pairings, UX guidelines, stack guides) dari `nextlevelbuilder/ui-ux-pro-max-skill`.
- **`plugins/agent-reach`** — Akses baca & riset lintas platform (Web, YouTube transcript, GitHub, Reddit, X, dll.) dari `Panniantong/Agent-Reach`.
- **`memory/`** — Graph pengetahuan Obsidian berisi preferensi kerja (`preferences.md`), pelajaran berbasis bukti (`lessons/`), dan template harness yang terbukti efektif (`harnesses/`).

> [!WARNING]
> **Repositori ini bersifat PUBLIC.** Jangan pernah menyimpan API key, password, `.env`, cookie, atau data sensitif ke dalam repo. Gunakan folder `memory/private/` (sudah di-`.gitignore`) untuk catatan lokal yang tidak boleh ter-push ke GitHub.

---

## Cara Pasang di PC Windows Lain (PC #2)

### Cara Paling Cepat (Serahkan ke Antigravity)
Buka Antigravity di PC #2 dan paste kalimat ini:

> Read `AGENTS.md` in `https://github.com/ObiKusakabe/Obi-Vault`, clone it to `~/Downloads/Obi-Vault`, run the Windows setup script, verify all plugins are active in Antigravity, and guide me to open it as an Obsidian vault with Obsidian Git.

### Cara Manual (PowerShell)
1. **Prasyarat:** Pastikan sudah terpasang **Git**, **Python 3.10+**, **Node.js 20+**, dan **Obsidian**.
2. **Clone repo ke folder `Downloads`:**
   ```powershell
   cd "$env:USERPROFILE\Downloads"
   git clone https://github.com/ObiKusakabe/Obi-Vault.git
   ```
3. **Jalankan bootstrap script:**
   ```powershell
   powershell -ExecutionPolicy Bypass -File "$env:USERPROFILE\Downloads\Obi-Vault\scripts\setup.ps1"
   ```
   Script ini otomatis mendaftarkan `plugins/` ke `~/.gemini/config/plugins.json`, meng-install CLI `agent-reach` via `pip`, dan menguji `ui-ux-pro-max`.
4. **Buka di Obsidian:**
   - Buka **Obsidian** → klik ikon Vault Switcher (pojok kiri bawah) → **Open folder as vault** → pilih `Downloads\Obi-Vault`.
   - Buka `Home.md` untuk melihat dashboard dan graph.
5. **Aktifkan Hybrid Sync dengan Obsidian Git:**
   - Di Obsidian: **Settings → Community plugins → Turn on community plugins → Browse** → cari **Git** (oleh *Vinzent / denolehov*) → **Install** → **Enable**.
   - Atur pengaturan plugin Git:
     - **Auto pull on startup:** Aktif
     - **Auto commit-and-sync interval:** `10` menit
     - **Sync method / Merge strategy:** `Rebase`
6. *(Opsional)* Pasang juga **Antigravity Context Monitor** di PC #2:
   ```powershell
   $f = Join-Path $env:TEMP 'acm-install.mjs'; irm 'https://raw.githubusercontent.com/AGI-is-going-to-arrive/Antigravity-Context-Window-Monitor/main/scripts/install-app-plugin.mjs' -OutFile $f; node $f --from-github; Remove-Item $f -Force
   ```

---

## Alur Kerja Harian (Hybrid Sync)

- **Dari Obsidian:** Edit catatan di `memory/`, lalu biarkan **Obsidian Git** auto-sync (atau tekan `Ctrl+P` → `Git: Commit-and-sync`).
- **Dari Terminal / Antigravity:** Jalankan:
  ```powershell
  .\scripts\sync.ps1
  # atau dengan pesan commit khusus:
  .\scripts\sync.ps1 -Message "harness2: tambah lesson baru"
  ```
- **Tarik update terbaru untuk `ui-ux-pro-max` & `agent-reach`:**
  ```powershell
  .\scripts\update-upstream.ps1
  ```

---

## Menambah Skill / Plugin Baru di Masa Depan

Cukup buat folder baru di `plugins/<nama-plugin>/` berisi `plugin.json` dan `skills/<nama-skill>/SKILL.md`, lalu jalankan `.\scripts\sync.ps1`. Di PC lain, cukup `git pull` (atau tunggu Obsidian Git pull) dan plugin baru langsung terdeteksi oleh Antigravity!
