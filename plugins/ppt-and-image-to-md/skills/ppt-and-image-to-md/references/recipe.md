# Worked Recipe: RSGSH26 Speaker Decks → Markdown

This is the concrete end-to-end workflow that produced 19 high-quality MD files from 19 PPTX decks. Use it as a reference for similar extractions.

## Source corpus

- 19 PPTX files in nested directories under `.../RSG2026/嘉宾演讲PPT/`
- Sizes range from 0.5 MB to 108 MB
- Slide counts 10–45 per file
- ~593 embedded images, 26 tables across the corpus

## Final output stats

- 19 markdown files, each with one MD per PPTX
- 0 missing PPTX text frames (audited)
- 26/26 tables preserved
- All image-extracted content (tables / structured graphics) inserted at the correct slide positions
- No raw image references or links in any MD

## Workflow that worked

### Stage 1 — Inventory

```python
# Inline python-pptx invocation per file
from pptx import Presentation
pres = Presentation(pptx_path)

for slide_idx, slide in enumerate(pres.slides, 1):
    title = ""
    try:
        if slide.shapes.title:
            title = slide.shapes.title.text.strip()
    except Exception:
        pass

    # Walk all shapes including groups
    def walk(shape, parent_group=None):
        if shape.shape_type == MSO_SHAPE_TYPE.GROUP:
            for sub in shape.shapes:
                walk(sub, parent_group=shape)
            return
        if shape.shape_type == MSO_SHAPE_TYPE.PICTURE:
            return  # handle separately
        if hasattr(shape, "has_table") and shape.has_table:
            # capture rows
        if shape.has_text_frame:
            # capture paragraphs, font sizes, positions

    for shape in slide.shapes:
        walk(shape)
```

Key things this stage must capture:
- `parent_group` so column detection can group siblings
- Font sizes per run (for heading decision)
- Position relative to immediate parent group (NOT cumulative — see "Don't double-count positions" below)

### Stage 2 — Image extraction with mmx

```bash
# Parallelize: up to 6 concurrent mmx calls
mmx vision describe --image <path> --prompt <classification+extraction prompt> \
  --quiet --output json
```

The prompt MUST include the three rules (table / structured / skip) and the explicit instruction to wrap output in `\`\`\`markdown ... \`\`\``.

### Stage 3 — Layout detection

Heuristics used (in priority order):

1. **2-column detector** — sort top-level shapes by X, split into clusters where consecutive gap > 3.0". A column is a cluster with 2+ shapes at distinct Y positions. **Return both columns and isolated shapes** so nothing is dropped.
2. **Row detector** — sort by (Y, X), group consecutive shapes within 0.4" Y tolerance into rows. Within a row, render left-to-right.
3. **Same-shape merge** — paragraphs within one shape are siblings (list items), not nested headings.

### Stage 4 — Heading decision

Combine ALL of:
- Position (top of slide? within column? in body?)
- Length (short < 30 chars more likely a label/heading)
- Font size (large AND short AND in heading position → heading; large AND short AND decorative position → bold/quote)
- Surrounding context (topmost in a column → column header; middle of column → sub-item)

Hard caps:
- ≤ 2 H2 per slide
- ≤ 3 H3 per slide
- 0 H4 in body (use lists instead)
- 0 multi-paragraph heading promotion

### Stage 5 — Tables

```python
def render_table(table_data):
    def clean_cell(text):
        return re.sub(r'\s+', ' ', text.replace('\n', ' ').replace('\r', ' ')).strip()

    cleaned = [[clean_cell(c) for c in row] for row in table_data]
    headers = cleaned[0]
    lines = ["| " + " | ".join(headers) + " |",
             "| " + " | ".join(["---"] * len(headers)) + " |"]
    for row in cleaned[1:]:
        padded = row + [""] * (len(headers) - len(row))
        lines.append("| " + " | ".join(padded) + " |")
    return "\n".join(lines)
```

### Stage 6 — Image content placement

Insert mmx-extracted content at the same slide it came from, formatted as:

```markdown
> **图表/结构化图形：**
>
> ```markdown
> ... mmx output ...
> ```
```

The `> ` prefix on every line makes it a quote block that visually demarcates extracted content from authored text.

### Stage 7 — Audit (programmatic)

```python
def normalize(text):
    text = re.sub(r'\*+', '', text)         # bold/italic
    text = re.sub(r'^#+\s*', '', text, flags=re.MULTILINE)  # headers
    text = re.sub(r'^>\s*', '', text, flags=re.MULTILINE)    # quotes
    text = re.sub(r'^\s*[-*]\s+', '', text, flags=re.MULTILINE)  # bullets
    text = re.sub(r'```\w*\n?', '', text)     # code fences
    text = re.sub(r'\s+', '', text)
    return text
```

For each PPTX text frame: skip empty / page-number patterns / single digits. Otherwise the normalized string must appear in the normalized MD content.

### Stage 8 — Audit (visual)

Spot-check 3-5 slides per file by rendering the PPTX to JPEG and using mmx:

```bash
soffice --headless --convert-to pdf <pptx>
pdftoppm -jpeg -r 100 -f N -l N <pdf> slide
mmx vision describe --image slide-N.jpg --prompt "..." --quiet --output json
```

Compare the mmx description of layout, columns, cards, and visual hierarchy against the markdown. Fix any:
- Decorative text mis-promoted to heading
- Cards rendered as separate sections instead of a group
- Same-shape paragraphs split into H3s

## Hard-won lessons (apply to any similar extraction)

1. **GROUP recursion is not optional.** A significant fraction of slide text lives in nested groups. Without recursion, content vanishes silently.

2. **Use the immediate parent's local position, not cumulative.** When text is inside `组合 3 → 组合 14 → Bullet`, the Bullet's position is local to 组合 14, not absolute on the slide. Trying to compute cumulative positions can push shapes off-slide and break layout heuristics.

3. **Filter footers by content pattern, not position.** A position threshold (e.g., "skip anything below 85% of slide height") will erroneously drop caption text like "1994年出版！" placed near the bottom of a book-cover slide. Only filter by content pattern (`X / Y` for page numbers, single digit for decorative numbers).

4. **Cell text in tables can contain `\n`.** Replace with space before joining `| ... |`. Otherwise the rendered Markdown has broken pipe tables.

5. **Columns detector must return isolated shapes.** A naïve implementation that only renders shapes inside detected column clusters will silently drop single-element clusters (e.g., a single decorative badge at the far right).

6. **Heading threshold uses combined signals.** Font size alone is not enough — 96pt decorative "KBS" labels get promoted to H2 if you only check font size. Position + length + isolation + font size together give correct classification.

7. **Same-shape paragraphs are siblings.** A shape containing 3 paragraphs represents 3 sibling points, not a heading + 2 sub-headings. Render them as a list with no per-paragraph heading promotion.

8. **Image extraction needs parallelism.** ~600 mmx calls sequentially = 30-60 minutes. With 6-way parallelism, the same workload completes in 5-10 minutes.

9. **Output to the user's working directory, not the source directory.** Cloud sync (Nutstore, iCloud) may delete new files in source directories. Choose a stable output path the user controls.

10. **mmx prompt must forbid extra commentary.** "只输出 A/B/C 的结果，不要任何解释文字。" Without this, mmx adds preamble ("好的，我看到这张图片...") that breaks parsing.

11. **Image-only decks have no extractable text frames.** Some template-based decks (e.g., "待改模板" decks with all content rendered as raster images) have **0 text paragraphs** in their shapes. `audit_md.py` will pass with 0 items but the markdown must still capture all visible content. In this case, **render the deck to JPEGs and run mmx on each slide image** — that becomes the entire content source. Do not skip the deck just because `extract_layout.py` reports empty.

12. **Generators that walk into GROUP must use `yield from`.** A naïve `for sub in shape.shapes: walk(sub)` discards the yields from the recursive call because `walk()` is a generator. Use `yield from walk(sub)` (or refactor to a list-building helper) to preserve yielded values from GROUP descendants. Otherwise image extraction silently misses all nested pictures.

13. **mmx can OCR-ambigu single characters.** When mmx returns "组织录用" but the real text is "组织启用", re-prompt with explicit alternatives ("是 A 还是 B？") — the focused second pass reliably resolves single-character ambiguities. Apply this whenever you suspect a near-homograph in extracted text (启/录、己/已/巳 etc.).

14. **Card-matrix slides resist heading-based rendering.** A 2×3 or 3×3 card grid has 6-9 short labels — promoting them all to H3 violates the ≤3-H3-per-slide cap. Render card matrices as **Markdown tables** (one row per card, columns: position / name / description) inside a `> **图表/结构化图形：**` block. The visual structure stays faithful and the heading budget is preserved.

15. **Drop "无结构化图形" code blocks.** mmx returns `\`\`\`markdown\n无结构化图形\n\`\`\`` for slide images that contain only photos/text. Inserting these into the MD is noise. **Only insert structured-graphics code blocks when mmx returns A or B content** (real table or structured diagram).

16. **Decks with 2-column "优势/局限" cards repeat the same H3 labels across many slides** (Slides 10–13 of William Li all use "### 优势" and "### 局限"). This is fine — the SKILL.md cap is per slide, not per deck. The repetition is the *visual rhythm* of the deck; flattening it to "advantage1/advantage2..." would lose the speaker's framework.

17. **Arrow-driven / schematic slides need direction inference, not Y-sorting.** When a slide is built from many small shapes/text boxes threaded by a single dominant arrow (left→right pipeline, right→left regression, top→bottom hierarchy, bottom→top climb, or diagonal growth/decay), default sorting by Y then X will scramble the logical order. Detect this layout: look for a single shape that spans >60% of slide width or height and is non-rectangular (arrowhead, curve, ribbon, branch line). List nodes in the arrow's reading order, prefixed once with `> **走向：** ...`. The direction is read from the graphic's geometry (tapering, arrowhead, colour gradient, start/end labels), not assumed.
