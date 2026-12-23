---
name: ppt-and-image-to-md
description: Convert PPT/PPTX slide decks to structured Markdown with faithful, no-omission text extraction. Use this skill whenever the user asks to extract content from PPT/PPTX files into Markdown, wants slides converted to MD, needs the textual content (including tables) from a slide deck captured without the actual images attached, or wants image/figure descriptions written into the markdown. Triggers on phrases like "ppt转markdown", "提取ppt内容", "幻灯片转md", "extract pptx text", "convert slides to markdown", or when the user has a presentation file and wants its content captured faithfully. Output markdown contains NO embedded images, only descriptions of images/figures, all text, and tables as Markdown tables.
author: JackyShen
---

# ppt-and-image-to-md

Faithful, no-omission conversion of slide decks (PPTX) into structured Markdown. Output preserves every text from the source, renders tables as Markdown tables, describes images/figures in prose (no image attachments), and reflects the original layout's hierarchy — without over-using headings.

## When this skill applies

Use this skill when:

- The user has one or more `.ppt` / `.pptx` files and wants the content extracted.
- The user asks for "幻灯片转 md", "ppt 转 markdown", "extract pptx text", "convert slides", or similar.
- The user explicitly says they want NO images in the output, but want figure/chart descriptions.
- The user wants tables from slides rendered as Markdown tables.
- The user wants the structure (sections, columns, cards, hierarchies) of the deck preserved.

Do NOT use this skill when:

- The user wants to **edit** an existing PPTX (use `jackyshen-gen-pptx` or `pptx`).
- The user only wants **OCR** of a single slide image (use a simpler pipeline).
- The deliverable should be a Word document, PDF, or HTML (different skills).
- The user explicitly wants the original images embedded in the output.

## Core principles (read these first)

1. **Faithful extraction has zero tolerance for omissions.** Every text frame, every paragraph, every cell of every table in the PPTX must appear in the output. If text is missing, the skill has failed.
2. **No images are ever attached to the markdown.** Tables and structured figures are described in prose inside `> **图表/结构化图形：**` quote blocks (tables use native Markdown table syntax inside the block). Photos of people / scenery / decorative-only images are described briefly and excluded from "图表" blocks, or skipped if purely decorative.
3. **Heading detection uses combined signals, never font size alone.** A line is a heading only when **layout position + structural context + font size + length + isolation** all point to it being a section break. Decorative large text (40pt+) is rarely a heading; it is usually a brand element or formula label.
4. **Same-shape paragraphs are siblings, not nested headings.** A shape containing 3 paragraphs renders as one logical block (paragraphs separated by blank lines, no per-paragraph heading promotion).
5. **Cross-shape visual neighbors form one logical unit.** Two shapes whose X/Y are within ~0.3" of each other and whose text flows into one concept render as a single paragraph, not two headings.
6. **Final QA is mandatory.** Before declaring done, the agent must (a) programmatically verify every text frame is in the output, and (b) use `mmx vision describe` to spot-check a few slides against the original visual.

## Workflow

### 0. Setup

```bash
pip install --break-system-packages python-pptx
```

The script bundle lives in `scripts/` of this skill. Helpers:

- `scripts/extract_layout.py <pptx_path>` — emits per-slide shape inventory (text, position, font size, table data, group structure).
- `scripts/extract_images.py <pptx_dir>` — pulls embedded images out, writes a manifest JSON.
- `scripts/assemble_md.py <inventory.json> <output.md> [<image_manifest.json>]` — **layout-aware Markdown assembly**. Implements all 7 decision rules in section 3: implicit-title detection, column H3 promotion (font-size lower bound 14pt, upper 39pt), diagram-mode (≥15 small text shapes → flat `｜`-joined rows), template-table empty-header skipping, label:value 3-tuple with original-colon preservation (`:` vs `：`). Manifest matching uses filesystem naming `slideNN_imgMM.ext`, not the inventory's PowerPoint internal `pic["name"]`.
- `scripts/audit_md.py <pptx_path> <md_path>` — verifies every text frame appears in the markdown (the must-pass check).

### 1. Inventory the PPTX

Use `scripts/extract_layout.py` (or inline `python-pptx`) to produce a per-slide inventory:

- slide title (from `slide.shapes.title.text`)
- every text-bearing shape: text content, position (left/top/width/height in inches), font sizes, bold flags
- every table: rows × columns
- every group: recursive children with their LOCAL positions (relative to the immediate parent group)
- embedded pictures (recorded by name and position; not OCR'd here)

Tables and groups are the two most-frequently-failed cases — always recurse into groups, always handle tables explicitly.

### 2. Extract image content with mmx

Run `scripts/extract_images.py` to pull images to a working directory, then call `mmx vision describe` on each. The mmx prompt MUST include the classification + extraction rules:

```
请识别这张图片的类型，严格按以下规则输出：
- 规则 A — 数据表格（含清晰的多行多列文字）：输出完整 Markdown table（用 ```markdown ... ``` 包裹，保留所有文字）。
- 规则 B — 结构化图形（三阶段流程 / 四象限 / 卡片矩阵 / 金字塔 / 漏斗 / 对比表 / 思维导图 / 框架图 / 层级图）等转换列表或矩阵：用 Markdown 列表/标题描述组织结构、逻辑顺序与文字内容，用 ```markdown ... ``` 包裹。
- 规则 C — 结构化图形（流程图 / 时序图）：用 mermaid 代码描述节点的非二维矩阵式的、有向或无向图的逻辑顺序，用 ```markdown ... ``` 包裹。
- 规则 D — 人物头像 / 风景 / 装饰 / 仅Logo / 仅icon / 纯插画：回复 SKIP。
只输出 A/B/C/D 的结果，不要任何解释。
```

Process images in parallel (mmx calls are independent). Save per-image results to a JSON manifest keyed by `(stem, slide_number, image_index)`.

#### 2.1 Mermaid 图表生成的"四大踩坑点"（mmx 高频翻车点）

mmx 在按规则 C 生成 Mermaid 流程图/时序图时，经常产生解析错误。下面四个坑点出现频率最高，必须在生成后立即自检一遍：

1. **特殊字符与标点符号未加双引号（最高频的解析错误）**
   - **现象**：节点的文本内容中包含括号 `()`、中括号 `[]`、HTML 标签（如 `<br>`）、连字符等特殊符号时，若没有用双引号将整个节点的文本包裹起来，Mermaid 解析器会直接报 `Parse error`。
   - **错误写法**：`root[图像总数<br>(534)]`
   - **正确写法**：`root["图像总数<br>(534)"]`
   - **原则**：凡是带有 HTML 标签（如 `<br>`）、英文括号或特殊标点的节点文本，一律使用双引号 `""` 紧跟在节点 ID 后。

2. **混淆子图（Subgraph）语法与不标准泳道**
   - **现象**：实验性的 `swimlanes` 或复杂的自定义泳道语法，在不同渲染器（部分版本的 Notion、Obsidian、在线编辑器）中兼容性极差，容易导致白屏或语法报错。
   - **避坑**：在生产环境中最稳妥的"泳道图"替代方案是使用标准的 `graph TD` 或 `graph LR` 配合 `subgraph` 来模拟区域划分；除非运行环境明确支持，否则不要盲目使用实验性特性。

3. **节点 ID 命名规范与关键字冲突**
   - **现象**：使用纯数字、系统关键字（`end`、`subgraph` 等）或包含空格的字符串作为节点 ID，会导致语法解析紊乱。
   - **避坑**：节点 ID 采用规范的英文 + 下划线组合（如 `data_query_mod`、`step_1`）；文本描述与节点 ID 严格分离 — 格式固定为 `ID["显示文本"]`。

4. **复杂连线与样式污染**
   - **现象**：流程图线条过多时，直接使用 `-->` 常常发生线条交叉打架、排版混乱；同时使用 `classDef` 全局样式时容易发生样式污染。
   - **避坑**：合理使用 `direction TB` 或 `direction LR` 控制子图流向；用虚线 `-.->` 或加粗粗线 `==>` 区分不同类型的交互（如数据流、触发流）；`classDef` / `class` 统一集中写在代码末尾，保持结构清晰。

### 3. Layout-aware structuring (the core heuristic)

For each slide, the goal is to infer its visual structure, not just dump text. Apply these detectors **in order**:

1. **N-column layout detector** — Cluster top-level shapes by X position. If N clusters each contain 2+ shapes at distinct Y positions, treat as columns. Within each column, the top-most shape becomes the column header (H3); subsequent shapes are sub-items (label list or body text). **Isolated shapes that fall outside both clusters must still be rendered**, never silently dropped.

2. **Card matrix detector** — If 3+ shapes share similar widths and are arranged in a row or grid, they are likely parallel cards. Render as a labeled list or as a Markdown table if they share fields.

3. **Stack / row group** — If shapes are at similar Y positions (within ~0.4"), they are in the same row. Render left-to-right.

4. **Large graphics-visuals / SmartArt / Infographic / arrow-driven slide** — When a slide is not composed of a few text blocks but instead is made up of many small shapes and text boxes, AND a single dominant graphic (a large arrow, curved ribbon, diagrams, organized-charts, Concentric Circles, Steps, flows, branch line, or guiding shapes) runs across the slide horizontally, vertically, or diagonally — then the slide is **a graphic / schematic slide driven by a guiding shape**. The orientation of that dominant graphic IS the logical reading order. Do NOT default to top-to-bottom / left-to-right sorting: infer the semantic flow from the diagram / flow / arrow's direction.
   - Common directions to detect: **left → right** (process / pipeline / sequence), **right → left** (reverse chronology, regression), **top → bottom** (hierarchy / drill-down), **bottom → top** (climb / maturation / accumulation), **diagonal** (transformation / evolution — often bottom-left to top-right for "growth" or top-left to bottom-right for "decay").
   - The arrow's direction must be inferred from the shape's geometry, not assumed. Look for arrowheads, tapering, gradient, color-shift, or labelled start/end markers on the graphic itself. Cross-check with any text labels along the path (a node labelled "Step 1" closer to the arrow's tail is the first step).
   - When this detector fires, list the elements along the path **in the arrow's reading order**, with the direction noted once at the top: `> **走向：** 左 → 右（流程 / 演进）`. If a node has both an inline label and a side description, render the inline label first and the side description as a sub-bullet, matching the visual reading order along the arrow.

5. **Default** — sort all shapes top-to-bottom, then left-to-right; group consecutive shapes within 0.4" Y tolerance into rows.

Each shape type has specific render rules:

| Shape characteristic | How to render |
|----------------------|---------------|
| Top of slide (Y < 0.3"), single line, short | **Slide H1** (already extracted as title) |
| Title placeholder | Slide H1 (`# Slide N: <title>`) |
| Within-column, top-most shape | **H3 column header** |
| Within-column, other shapes | Sub-items: label list / body text |
| Standalone short text + bold + in top portion | Could be H2 sub-title (rare) |
| Text in card body, even if multi-paragraph | List items or body paragraphs (NOT multiple H3s) |
| Cross-shape neighbor (within 0.3" both axes) | Merge into one paragraph |
| Font size **≥ 40pt** + short | **NOT a heading** — render as bold (`**...**`) or quote (`> ...`) |
| Font size **28-40pt**, top portion, short, no colon, no math/brand feel | **Could be H2 sub-title (rare, case-by-case)** |
| Font size 22-28pt, top portion, short, no colon | Could be H3 sub-heading (case-by-case, NOT automatic) |
| Multi-line within one shape | Render as a single bulleted list (one per paragraph); do NOT promote inner lines to headings |
| Table shape | Render as Markdown table, clean cell newlines to spaces |
| Group shape | Recurse into children, render children using parent's local positions |
| Dominant graphic / arrow-driven slide | Render nodes **in the arrow's reading order**, not by top-to-bottom / left-to-right. Note the direction once at top: `> **走向：** 左 → 右`. Inline label first, side description as sub-bullet. |

### 4. Heading decision rules

The biggest quality failure mode is heading over-use. Apply these rules strictly:

- **One slide = one H1** (the slide title).
- **Per slide, max 2 H2 / 3 H3 / 0 H4 in body.** If you find yourself emitting more, you are over-using headings.
- **Combine same-shape multi-paragraph into list.** If a shape has 4 paragraphs that look like parallel points, render as a bulleted list — do NOT emit each as a sub-heading.
- **Detect "label:value" text** (regex `[：:]\s*\S`, single paragraph < 60 chars) → render as `- **label：** value` list item, NOT as heading.
- **Detect multi-paragraph "heading + labels"** (first paragraph short no-colon, rest with colons) → first paragraph H3, rest as label list.
- **Card label text** (very short, no colon, in middle of slide, with visual neighbors at similar X) → bold label or H3 only if it's the topmost in a column.
- **Card matrix slides (2×3, 3×3 grid of parallel cards)** → render as Markdown table inside the `> **图表/结构化图形：**` quote block (one row per card, columns: position / name / description). Do NOT promote every card label to H3 — it would violate the ≤3-H3/slide cap.
- **Image-only decks** (template-based decks with 0 extractable text paragraphs) → render the whole deck to JPEGs via `soffice` + `pdftoppm`, then run mmx on each slide image. The mmx output becomes the entire content source. Audit will report "0 PPTX text frames" — that is expected, not a pass-through.

### 5. Assemble per slide

```
# Slide N: <title or "Slide N">

<body content per layout-aware rules>

> **图表/结构化图形：**
>
> ```markdown
> ... mmx-extracted content (table or structured description) ...
> ```
```

If a slide has multiple images, repeat the block. Render tables as native Markdown table syntax outside the quote block.

### 6. Final QA (mandatory, do not skip)

Two checks MUST pass before declaring complete:

**Check A — content completeness (scriptable, must be 100%):**

```bash
python scripts/audit_md.py <pptx_path> <md_path>
```

The audit strips markdown formatting (`**`, `*`, `#`, `>`, list markers) and whitespace from both the PPTX text and the markdown, then verifies every non-trivial PPTX text frame string appears in the markdown. Page-number patterns (`X / Y`) and standalone digits (`1`, `2`) are excluded. **If this check fails, fix the script or extraction logic — never ship an MD missing PPTX content.**

**Check B — visual / structural audit (LLM + mmx, manual):**

1. Use `soffice --headless --convert-to pdf` then `pdftoppm -jpeg -r 100` to render selected slides.
2. Open 3-5 representative slides in the rendered PPTX as JPEGs.
3. Call `mmx vision describe --image <slide.jpg> --prompt` asking for:
   - Title and visual layout
   - Which text blocks are headings vs body
   - Whether the markdown's structure matches the visual structure
4. Compare against the markdown. Fix any:
   - Mis-classified headings (decorative text as H2, body text as H3, etc.)
   - Missing section groupings
   - Cross-shape visual joins that the script missed

**Check C — table count check:**

Verify the number of `TABLE` shapes in the PPTX matches the number of Markdown tables in the output (count occurrences of `\| --- \|` patterns). If they don't match, locate the missing tables.

### 7. Output location

Place the output Markdown files in a location of the user's choosing. **Never write them into the source PPTX directory** — Nutstore sync and other watchers may delete the new files. Common convention: a sibling `markdown/` directory or the user's primary working directory. If unsure, ask.

## Common failure modes (and how to avoid them)

| Failure | Cause | Fix |
|---------|-------|-----|
| Text in nested groups lost | Script doesn't recurse into GROUP shapes | Recurse; track immediate parent group so siblings can be grouped together |
| Tables render as broken pipes | Cell text contains `\n` newline | Replace `\n` with space before joining `\| ... \|` |
| 5+ headings on a single slide | Heuristic treats any short large-font text as H3 | Apply the layout+context combined rules in section 4; cap per-slide heading counts |
| Decorative 96pt text becomes H2 | "Big font = heading" shortcut | Require position (top) AND short AND no decorative patterns (numbers, math symbols, brand names) |
| Same shape's 3 paragraphs become 3 H3s | Per-paragraph heading classification | Treat all paragraphs in one shape as siblings of the same level |
| Two adjacent shapes form one phrase, become 2 H3s | No visual-adjacency detection | Detect cross-shape neighbors (X gap < 0.3", Y gap < 0.2", semantics flow) and merge |
| Footer page numbers ("3 / 13") treated as content | Position filter too aggressive | Filter by content pattern (`X / Y`), not position. Real footers have specific patterns. |
| Image extraction content shows up at end of slide instead of correct slide | Slide index mismatch in manifest | Image manifest must record `slide_number` from the shape's parent slide; verify before merging |
| Column detection drops isolated shapes | Algorithm only renders shapes inside detected clusters | Return `(columns, isolated)` from detector; render isolated shapes separately |
| Image extraction returns < 10% of inventory picture count | `walk()` is a generator but GROUP recursion uses bare `walk(sub)` instead of `yield from walk(sub)` — yields inside groups are silently dropped | Use `yield from walk(sub, ...)` (or refactor walk to a list builder) |
| Card-matrix slides use 6+ H3s | Each card label auto-promoted to H3 | Render the matrix as a Markdown table inside the `> **图表/结构化图形：**` block; preserve heading budget |
| Image-only deck produces empty markdown | `extract_layout.py` reports 0 text paragraphs; agent assumes deck has no content | Render PPTX → PDF → JPEG with soffice/pdftoppm, run mmx on each slide image; mmx output IS the source |
| mmx returns "无结构化图形" wrapped in a code block | Naively inserting mmx output inserts empty filler | Only insert structured-graphics code blocks when mmx returned A or B content (real table/diagram) |
| mmx OCR ambiguity on single character (e.g., 启 vs 录) | Single-character homographs in Chinese | Re-prompt mmx with explicit alternatives: "是 A 还是 B？" — focused second pass reliably resolves |
| Arrow-driven / schematic slide rendered top-to-bottom | No detector for a dominant guiding graphic; agent defaulted to Y-sorted reading | Apply detector #4 (large graphic / arrow-driven slide): infer direction from arrow geometry, then list nodes in the arrow's reading order with `> **走向：** ...` annotation |
| Inventory `pic["name"]` is PowerPoint internal name ("Picture 8", "图片 7") but manifest uses filesystem name ("slide01_img01.png") | Direct key match fails; coverage check reports 0% | Always match by `(slide_number, pic_index_within_slide)` where pic_index is the 1-based position in `slide["pictures"]`, not by `pic["name"]` |
| Empty title placeholder + top text shape contains the actual title | Default `slide.shapes.title.text` returns empty string → "Slide N" fallback | Implement implicit-title detector: score top text shapes by `sz*1.5 - top_in*2.5`, pick highest non-label:value single-paragraph shape with `len ≤ 80`, exclude from body rendering |
| Title placeholder shape leaks into body, becomes duplicate H1+H3 | Column H3 promotion doesn't know which shape is the title | When title is set, locate the `is_title=True` shape and exclude its index from `shapes_for_body` |
| `is_label_value` splits "开场破冰与分组 · 09:00–09:45" into label="开场破冰与分组 · 09" / value="00–09:45" | Splits on first `:` regardless of context | Require label has no digits AND value is not a pure number/time pattern (`^[\d\-\s–—:：]+$`) |
| `is_label_value` rewrites "Remento: As Seen on Shark Tank" to "**Remento：As Seen on Shark Tank**" with full-width colon | Substituted colon style; audit normalize sees `：` ≠ `:` and reports MISSING | Preserve original colon (`:` or `：`); render as `**{label}**{colon} {value}` and return 3-tuple `(label, value, colon)` |
| Diagram slide with 94 small text shapes (sz=8-10) gets 30+ H3s | Column promotion treats every short shape as header | Add diagram-mode detector: if `len(text_shapes) ≥ 15`, skip column detection and H3 promotion; render shapes flat, sorted by Y, with same-Y rows joined by ` ｜ ` |
| Column promotion makes 8-10pt flowchart chips into H3 | No font-size lower bound in promotion rule | Require `14 ≤ sz < 40` for H3 column promotion (skip if sz unknown or out of band) |
| Template table with empty first row + 1-3 row category labels renders as broken "|  |  |  |  |  |" | Empty header row preserved | If `cleaned[0]` is all empty AND `len ≥ 2`, drop first row and use second as header |
| mmx returns mixed formats for "SKIP" ("C" / "SKIP" / "判定：SKIP" wrapped markdown) | Single regex misses some forms | Multi-rule classifier: literal `"SKIP"` / first-line `"C"` / contains "判定：SKIP" or keywords "icon/Logo/插画/装饰/风景/人物/头像" → C |
| Long image-processing task (>100 imgs) loses all progress on crash | No incremental persistence | Write manifest every 10 entries (or every 20 imgs); append-safe JSON encoding |
| mmx rate-limit causes batch failure | No sleep between calls | Sleep 5s every 20 images; total runtime ~5-7 sec/image including call |
| Visual spot-check: PDF page N ≠ PPTX slide N | `soffice --headless --convert-to pdf` skips hidden slides (97 slides → 93-page PDF) | Use python-pptx directly for canonical slide indexing; or render slides individually via `slide.shapes._element` introspection. Don't rely on `pdftoppm -f N -l N` to map to a specific slide |
| Cross-platform batch script fails on macOS | `mapfile` not available in zsh | Use Python (subprocess + json) for batch processing; avoid bash-only constructs (`mapfile`, arrays-as-positional-args, etc.) when the host shell is unknown |
| Coverage check shows 0 even when manifest is full | Compares `pic["name"]` (PPTX internal) to filesystem keys | Compute expected filenames from inventory: `f"slide{sn:02d}_img{idx:02d}.{ext}"` for each picture in inventory order |
| `extract_images.py` silently drops 10–25% of pictures (e.g. 22/162) | For some PICTURE shapes, `shape.image` returns a raw `Part` instead of an `Image` object, raising `AttributeError`; the `except Exception: pass` swallows it. Common for `.tif`/`.tiff` embeds and certain linked/optimized image parts. | After the standard extraction, cross-check picture count from `inventory.json` (`sum(len(s["pictures"]) for s in inv["slides"])`) against files on disk; if `files_on_disk < inventory_count`, fall back to a custom walker that reads `shape._element.blipFill.blip` → `r:embed` rId → `shape.part.related_part(rId)` → `part.blob` with extension from `part.partname`. Diff is usually 5–25%. |
| Every image block renders as "（图片内容待补全）" despite manifest being full | Manifest field-name mismatch: scripts naturally write `class`/`payload` but `assemble_md.py` reads `classification`/`content` | Normalize manifest schema before running `assemble_md.py`: `{"classification": <A\|B\|C>, "content": <text>, "file": <fname>}` — the assemble script's `_lookup_manifest` returns the dict, then reads `.get("classification", "C")` and `.get("content")`. |
| Zero image quote blocks despite a manifest with 162 entries | Manifest keys were built from `Path(f).stem` (no extension), but `_lookup_manifest` builds keys WITH extension: `f"slide{sn:02d}_img{idx:02d}.{ext}"` iterated over `("png", "jpg", "jpeg")` | Use the full filename (with extension) as the manifest key. Verify with a diff between manifest keys and `os.listdir(img_dir)`; missing-extension keys won't match any lookup branch. |
| mmx returns `{"content": "...", "base_resp": {...}}` wrapper; classifier sees raw JSON and routes valid B responses to class C | The classifier regex (`SKIP` / `判定：SKIP` / first-line `C`) doesn't run because the input is JSON, not plain text. `json.loads(out)` succeeds and `inner = j.get("content")` is the actual description. | Always try `json.loads(out).get("content", out)` first to unwrap, then classify the inner string. Also strip a leading `# 图像描述` header (mmx sometimes prepends it) before assembly. |
| C/SKIP image classifications get a long JSON envelope stored as `content`, making audit mark those slides as "missing content" (false positive) | Manifest stores raw mmx stdout in `content`; downstream consumers try to substring-search the JSON | After `json.loads(out).get("content")`, if the inner string is `"C"` or `"SKIP"`, set `content = ""` so the assemble script's `content.upper() == "SKIP" or not content → continue` short-circuits cleanly. |
| Some image files have uppercase extension (`.JPG`, `.JPEG`, `.TIF`); manifest lookup misses them | `_lookup_manifest` only iterates `("png", "jpg", "jpeg")` in lowercase | When writing filenames via `Path.stem` or splitting on `.`, also lowercase the extension; ensure the manifest key is `slideNN_imgMM.png` not `slideNN_imgMM.JPG`. |
| Final output has hundreds of class-C images that "should" have been retained (e.g. consultant headshots that the user actually wants described) | mmx classifies photos of people as SKIP per the rule; this is by design but some decks (e.g. team-profile slides) need them | After the full pass, run a second mmx pass on class-C images whose slide has no other images — re-prompt with a context-aware rule: "If this image is on a team-profile slide and shows a person's portrait with name/title nearby, output B with the visible name and title as a Markdown list." Otherwise leave as SKIP. |
| Hidden slides (show="0") inflate the slide count but `soffice --convert-to pdf` skips them — page N in PDF ≠ slide N in PPTX | soffice honors `<p:sld show="0">` by default; the skill warned about this for spot-checking, but it also means visual spot-check by `pdftoppm -f N -l N` is unreliable | Detect hidden slides via `python-pptx`: `s._element.get('show') == '0'`. For visual spot-check, render slides individually via `pres.slides[N-1]` and convert that single slide, not by page range. Or skip hidden slides entirely from the spot-check (their content is still in the markdown; the audit covers completeness). |
| mmx 生成的 Mermaid 报 `Parse error: Expecting ...` | 节点文本含 `()`/`[]`/`<br>`/特殊标点未加双引号 | 强制规则：所有含 HTML 标签、英文括号或特殊标点的节点文本必须用 `""` 包裹（参考 §2.1 坑点 1） |
| mmx 用了 `swimlanes` 或自定义泳道，渲染器白屏或语法报错 | 高级实验性语法在 Notion / Obsidian / 在线编辑器中兼容性差 | 改用 `graph TD/LR` + `subgraph` 模拟泳道；除非运行环境明确支持，否则不用实验特性（参考 §2.1 坑点 2） |
| mmx 用 `end`/`subgraph` 等关键字或纯数字作为节点 ID | 关键字冲突导致解析紊乱 | 节点 ID 强制采用英文+下划线命名（如 `data_query_mod`、`step_1`），文本与 ID 严格分离（参考 §2.1 坑点 3） |
| 复杂流程图线条交叉打架，`classDef` 出现样式污染 | 线条过多且 `-->` 全部用同一种实线；`classDef` 散落在多处 | 用 `direction TB/LR` 控制流向；用 `-.->`（虚线）/ `==>`（粗线）区分交互类型；`classDef`/`class` 集中写在代码末尾（参考 §2.1 坑点 4） |

## When to call out to the user

- If a slide contains images that mmx classifies as `SKIP`, briefly note this to the user (they may want to know decorative-only slides exist).
- If `audit_md.py` reports content that can't be matched even after multiple passes (rare, usually OCR/extraction edge cases), surface it explicitly.
- If a slide has more than 4 candidate "heading" texts and the structure is genuinely ambiguous, present the visual via mmx and ask the user how they want the hierarchy resolved.

## Bundled scripts

- `scripts/extract_layout.py` — inventory per-slide shapes, fonts, tables, groups
- `scripts/extract_images.py` — pull embedded images to a working directory
- `scripts/assemble_md.py` — **layout-aware Markdown assembly** from `inventory.json` + optional `image_manifest.json`. Implements all 7 decision rules below; handles implicit-title detection, column H3 promotion, diagram-mode (≥15 small text shapes → flat `｜`-joined rows), template-table empty-header skipping, and label:value 3-tuple with original-colon preservation.
- `scripts/audit_md.py` — content completeness audit

Typical 3-stage pipeline:
```bash
python scripts/extract_layout.py deck.pptx --out inventory.json
python scripts/extract_images.py deck.pptx --out-dir images/
# ... run mmx vision describe on each image, build image_manifest.json ...
python scripts/assemble_md.py inventory.json deck.md image_manifest.json
python scripts/audit_md.py deck.pptx deck.md   # must report "OK"
```

See `references/recipe.md` for the end-to-end worked example from a real extraction (RSGSH26 演讲材料).
