<p align="left">
  <a href="./README.md"><img src="https://img.shields.io/badge/English-switch-e5e7eb?style=for-the-badge" alt="English"></a>
  <a href="./README.id.md"><img src="https://img.shields.io/badge/Bahasa_Indonesia-active-111827?style=for-the-badge" alt="Bahasa Indonesia"></a>
</p>

# Obi-Vault

Obsidian vault sekaligus repo pribadi buat nyimpan dan sinkronin setup **Antigravity** lewat GitHub. Tujuannya simpel: skill, preferensi kerja, dan catatan pembelajaran di semua PC Windows tetap sama.

## Instalasi Cepat (Skills via `npx`)

Tidak perlu publish ke npm. Siapa saja bisa memasang skill satuan maupun seluruh koleksi ke Antigravity, Claude Code, Codex, Cursor, dan agen kompatibel lainnya memakai CLI standar `skills`:

```bash
# Lihat daftar semua skill yang tersedia
npx skills add ObiKusakabe/Obi-Vault --list

# Pilih interaktif (centang skill yang mau dipasang)
npx skills add ObiKusakabe/Obi-Vault

# Pasang skill tertentu
npx skills add ObiKusakabe/Obi-Vault --skill harness2 master-prompt svgsmith

# Pasang semua skill secara global (-g) ke agen yang terdeteksi
npx skills add ObiKusakabe/Obi-Vault --all -g

# Pilih agen target secara manual
npx skills add ObiKusakabe/Obi-Vault --skill nestjs -g -a claude-code -a codex
```

Mode global (`-g`) menyimpan satu salinan utama di `~/.agents/skills/` lalu membuat symlink (atau fallback copy jika symlink tidak aktif di Windows) ke folder skill global tiap agen. Catatan: `sync-vault` khusus untuk vault pribadi `Obi-Vault`, sedangkan skill lainnya portable.

## Isi Vault

- `plugins/obi-vault-core`: menghubungkan Antigravity ke vault ini (`rules/AGENTS.md`) plus skill `sync-vault`.
- `plugins/harness2`: adaptasi Harness² dari Google Research untuk Antigravity (`Propose-Probe-Compose` plus Experience Reflector yang menyimpan lesson ke Obsidian).
- `plugins/ui-ux-pro-max`: database desain UI/UX lokal dan script pencarian Python BM25 dari `nextlevelbuilder/ui-ux-pro-max-skill`.
- `plugins/agent-reach`: skill baca dan riset lintas platform (Web, transkrip YouTube, GitHub, Reddit, X, dll.) dari `Panniantong/Agent-Reach`.
- `plugins/stitch-skills`: skill resmi Google Labs untuk Stitch MCP (16 skill untuk generate screen, ekstrak `DESIGN.md`, konversi ke React/shadcn/React Native/Remotion, dan optimasi prompt) dari `google-labs-code/stitch-skills`.
- `plugins/figma-skills`: skill resmi Figma (18 skill meliputi `figma-use`, `figma-design-to-code`, Code Connect, prototyping, motion, FigJam, dan Slides) dari `figma/mcp-server-guide`.
- `plugins/craft-skills`: skill Storytold Craft / FigCraft (19 skill termasuk `figcraft`, `photocraft`, `vectorcraft`, `designcraft`, dan router Storytold) dari `hermes-pro/storytold-skills`.
- `plugins/ui-skills`: skill design engineering (16 skill termasuk `baseline-ui`, `improve-ui`, `fixing-accessibility`, `fixing-motion-performance`, `fixing-metadata`, `create-design-md`, `extract-taste`, `refine-taste`, canvas, dan alat media software) dari `ibelick/skills` (`ui-skills.com`).
- `plugins/taste-skill`: skill desain frontend dan copywriting Taste Skill 2.6 (`design-taste-frontend` dan `taste-copywriting` lengkap dengan art direction, aset komponen, dan verifikasi browser responsif lokal) dari `Leonxlnx/taste-skill`.
- `plugins/master-prompt`: membantu menulis ulang prompt kasar menjadi prompt yang lebih tajam dan terstruktur sebelum dieksekusi.
- `plugins/svgsmith`: skill vektorisasi gambar raster ke SVG secara lokal menggunakan VTracer + Potrace dengan verifikasi visual.
- `plugins/nestjs`: skill resmi NestJS (6 skill: `nestjs`, `nestjs-feature`, `nestjs-auth`, `nestjs-data`, `nestjs-testing`, `nestjs-production`) dari `nestjs/agent-skills`.
- `plugins/ppt-and-image-to-md`: skill konversi PPT/PPTX ke Markdown terstruktur dengan ekstraksi teks lengkap dan audit kelengkapan dari `mebusw/ppt-and-image-to-md`.
- `memory/`: catatan Obsidian untuk preferensi kerja (`preferences.md`), pelajaran berbasis bukti (`lessons/`), dan template harness (`harnesses/`). Catatan lokal pribadi ditaruh di `memory/private/` (otomatis di-ignore Git).

## Cara Pasang di PC Windows Lain

### Cara Cepat (Pakai Antigravity)
Buka Antigravity di PC kedua lalu paste kalimat ini:

> Read `AGENTS.md` in `https://github.com/ObiKusakabe/Obi-Vault`, clone it to `~/Downloads/Obi-Vault`, run the Windows setup script, verify all plugins are active in Antigravity, and guide me to open it as an Obsidian vault with Obsidian Git.

### Cara Manual (PowerShell)
1. Pastikan **Git**, **Python 3.10+**, **Node.js 20+**, dan **Obsidian** sudah terpasang.
2. Clone repo ke folder `Downloads`:
   ```powershell
   cd "$env:USERPROFILE\Downloads"
   git clone https://github.com/ObiKusakabe/Obi-Vault.git
   ```
3. Jalankan script setup:
   ```powershell
   powershell -ExecutionPolicy Bypass -File "$env:USERPROFILE\Downloads\Obi-Vault\scripts\setup.ps1"
   ```
   Script ini mendaftarkan `plugins/` ke `~/.gemini/config/plugins.json`, meng-install CLI `agent-reach` via `pip`, dan mengecek `ui-ux-pro-max`.
4. Buka di **Obsidian**:
   - Klik Vault Switcher (pojok kiri bawah), pilih **Open folder as vault**, lalu arahkan ke `Downloads\Obi-Vault`.
   - Buka `Home.md` untuk lihat dashboard dan graph.
5. Aktifkan **Obsidian Git** biar sync otomatis:
   - Masuk ke **Settings > Community plugins > Turn on community plugins > Browse**, install **Git** (`obsidian-git`), lalu aktifkan.
   - Pengaturan yang disarankan: **Auto pull on startup** ON, **Auto commit-and-sync interval** `10` menit, dan **Merge strategy** pilih `Rebase`.
6. Opsional: pasang juga **Antigravity Context Monitor** di PC kedua:
   ```powershell
   $f = Join-Path $env:TEMP 'acm-install.mjs'; irm 'https://raw.githubusercontent.com/AGI-is-going-to-arrive/Antigravity-Context-Window-Monitor/main/scripts/install-app-plugin.mjs' -OutFile $f; node $f --from-github; Remove-Item $f -Force
   ```

## Alur Kerja Harian

- **Dari Obsidian:** edit catatan di `memory/`, lalu biarkan **Obsidian Git** sync otomatis (atau tekan `Ctrl+P` > `Git: Commit-and-sync`).
- **Dari PowerShell / Antigravity:**
  ```powershell
  .\scripts\sync.ps1
  # atau dengan pesan commit sendiri:
  .\scripts\sync.ps1 -Message "harness2: tambah lesson baru"
  ```
- **Update skill upstream (`ui-ux-pro-max`, `agent-reach`, `stitch-skills`, `figma-skills`, `craft-skills`, `ui-skills`, `taste-skill`):**
  ```powershell
  .\scripts\update-upstream.ps1
  ```

## Menambah Skill atau Plugin Baru

Buat folder baru di `plugins/<nama-plugin>/` berisi `plugin.json` dan `skills/<nama-skill>/SKILL.md`, lalu jalankan `.\scripts\sync.ps1`. Setelah PC lain melakukan pull, Antigravity langsung mendeteksi plugin barunya.

## Kredit & Lisensi Upstream

Skill pihak ketiga yang disalin atau diadaptasi di repository ini tetap menjadi hak cipta pembuat aslinya dan mengikuti lisensi upstream masing-masing:

| Plugin | Repository Upstream | Pembuat / Organisasi | Lisensi |
| --- | --- | --- | --- |
| `plugins/nestjs` | [nestjs/agent-skills](https://github.com/nestjs/agent-skills) | NestJS | MIT (`plugins/nestjs/LICENSE`) |
| `plugins/ppt-and-image-to-md` | [mebusw/ppt-and-image-to-md](https://github.com/mebusw/ppt-and-image-to-md) | JackyShen (mebusw) | Tidak ada file LICENSE di upstream |
| `plugins/ui-ux-pro-max` | [nextlevelbuilder/ui-ux-pro-max-skill](https://github.com/nextlevelbuilder/ui-ux-pro-max-skill) | nextlevelbuilder | Lihat `plugins/ui-ux-pro-max/LICENSE` |
| `plugins/agent-reach` | [Panniantong/Agent-Reach](https://github.com/Panniantong/Agent-Reach) | Panniantong | Lihat `plugins/agent-reach/LICENSE` |
| `plugins/stitch-skills` | [google-labs-code/stitch-skills](https://github.com/google-labs-code/stitch-skills) | Google Labs | Lihat `plugins/stitch-skills/LICENSE` |
| `plugins/figma-skills` | [figma/mcp-server-guide](https://github.com/figma/mcp-server-guide) | Figma | Lihat repository upstream |
| `plugins/craft-skills` | [hermes-pro/storytold-skills](https://github.com/hermes-pro/storytold-skills) | Storytold / hermes-pro | Lihat `plugins/craft-skills/LICENSE` |
| `plugins/ui-skills` | [ibelick/skills](https://github.com/ibelick/skills) | Julien Thibeaut (ibelick) | MIT (`plugins/ui-skills/LICENSE`) |
| `plugins/taste-skill` | [Leonxlnx/taste-skill](https://github.com/Leonxlnx/taste-skill) | Leonxlnx | MIT (`plugins/taste-skill/LICENSE`) |
| `plugins/harness2` | Adaptasi dari Harness² (`arXiv:2610.14224`) | Google Research | Adaptasi riset |
