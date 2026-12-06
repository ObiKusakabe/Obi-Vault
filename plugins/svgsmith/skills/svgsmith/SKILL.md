---
name: svgsmith
description: >-
  Convert a raster image (PNG, JPG, WebP) into a clean, editable SVG locally using
  svgsmith (VTracer + Potrace) with self-verification and Windows-safe resvg rendering.
  Use when the user wants to vectorize, trace, or turn a logo, icon, illustration,
  sticker, or pixel-art image into SVG.
---

# SVGSmith Vectorizer (`svgsmith`)

Turn a raster image into a clean, **editable** SVG locally by driving `svgsmith`, then verify the output quality and decide whether to accept, retry, or report limitations without making the user tune tracer flags manually.

Based on upstream [`realproject7/svgsmith`](https://github.com/realproject7/svgsmith) with a Windows-friendly `resvg-py` runner (`scripts/svgsmith_run.py`) so Cairo DLLs are never required on Windows.

## Prerequisite & Runner

Run through the bundled `uv` script wrapper (auto-caches `svgsmith` + `resvg-py` on first run, works on Windows, macOS, and Linux):

```powershell
uv run "$env:USERPROFILE\Downloads\Obi-Vault\plugins\svgsmith\skills\svgsmith\scripts\svgsmith_run.py" convert <input> --mode <mode> --out <output.svg> --report json
```

If `svgsmith` is already installed on `PATH` and Cairo is available, `svgsmith convert ...` works directly too. For `--mode binary` (strict black-and-white line art), install the `potrace` binary if needed.

## Step 1: Map Intent to Flags

Choose `--mode` and `--quality` from what the user asked for. When unsure, use `auto`.

| User intent | Flags |
| :--- | :--- |
| "clean logo", "crisp icon", line art, black & white | `--mode binary --quality 0.95` |
| "trace this illustration", colorful logo, flat art, graphic | `--mode color` |
| "pixel art", sprite, low-res blocky image | `--mode pixel` |
| anything unspecified / "vectorize this" | `--mode auto` |

Add **refinement flags** based on what the user asks for (these compose):

| User wants | Add flag |
| :--- | :--- |
| Clean / flat / solid background, remove background texture | `--solid-background` |
| Make the background white or a specific `<color>` | `--background white` |
| Cut it out / transparent background / remove background | `--transparent-background` |
| Maximum detail, keep fine texture or shading | `--detail high` |
| Cleaner / tidier, less noise or grain | `--detail clean` |
| Poster / flat / bold graphic / minimalist | `--detail poster` |
| Glossy or shaded art looks scratchy or broken | `--flatten-shading` |
| Even / consistent dark outline weight | `--uniform-outline` |
| Keep raw / rough / hand-drawn look | `--no-smooth` |

Always pass `--report json` and an explicit `--out` (default: input path with `.svg` extension).

## Step 2: Run the CLI & Parse JSON

`stdout` returns a single JSON object. Exit codes:
- `0`: success (`similarity >= quality`)
- `2`: SVG produced, but below the quality target
- `1`: hard error

Report fields: `output`, `mode_used`, `engine`, `preset`, `iterations`, `similarity`, `passed_threshold`, `svg: {paths, groups, colors, bytes}`, `warnings[]`.

## Step 3: Decide (Accept, Retry, or Report)

- **`passed_threshold: true` (exit 0):** accept. Report the output path, file size, path count, and similarity score.
- **Below threshold (exit 2), first attempt:** retry once:
  - If `mode_used` was `auto`, re-run with an explicit mode (`color` for multi-color logos/illustrations, `binary` for crisp B&W).
  - If warnings mention photographic gradients, try `--flatten-shading` or accept a realistic score instead of chasing 0.95+ on photos.
  - Otherwise raise `--max-iters` (e.g. `8`) or adjust `--quality`.
- **Still below threshold after retry:** report honestly with the generated SVG path, achieved `similarity`, and `warnings`.
- **Exit 1:** report stderr (missing `potrace` binary is the most common cause for binary mode).

## Step 4: Visual Self-Check

Before declaring success, render the produced SVG back to PNG (using `resvg-py` or a browser preview) and inspect it visually against the source image. Confirm text, outlines, colors, and small details match. If something looks off despite a high SSIM score, say so clearly.

## Notes

- `--editable` is enabled by default (grouped `<g>` layers, simplified paths, consolidated palette). Only pass `--no-editable` if the user wants raw traced paths.
- Everything runs 100% locally; images never leave the machine.
