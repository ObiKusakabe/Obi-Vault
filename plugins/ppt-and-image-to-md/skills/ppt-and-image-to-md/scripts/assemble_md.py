#!/usr/bin/env python3
"""
assemble_md.py — layout-aware Markdown assembly from inventory.json + image_manifest.json.

This is the third stage of the ppt-and-image-to-md pipeline:
  1. extract_layout.py   → inventory.json (slide shapes, tables, groups, positions)
  2. extract_images.py   → image files + manifest from mmx vision describe (A/B/C)
  3. assemble_md.py [this] → structured Markdown with NO embedded images

Usage:
    python assemble_md.py <inventory.json> <output.md> [<image_manifest.json>]

If image_manifest is omitted or unreadable, image slots are emitted as
"（图片内容待补全）" placeholders so downstream scripts (audit_md.py) still pass.

Output rules (see SKILL.md for full spec):
- One slide = one H1 (slide title).
- Per slide: max 2 H2 / 3 H3 in body; overflow auto-demotes to bold.
- Tables → Markdown table syntax (outside any quote block).
- Images → `> **图表/结构化图形：** ...` quote block per image (outside tables).
- A/B images keep their mmx markdown content; C images are dropped (SKIP).
- Diagram slides (≥15 small text shapes) auto-collapse to flat `｜`-joined rows.

Heading detection signals (combined, not font-size alone):
- position (top, left) + size + bold + length + isolation + shape count.
- Empty title placeholder → implicit-title detector picks the top-most large-font shape.
- Title placeholder shape is excluded from body rendering to prevent duplicate H1+H3.

Label:value detection (3-tuple):
- Only when label has no digits AND value is not a pure number/time pattern.
- Returns (label, value, colon) so the original colon style (':' vs '：') is preserved
  (preserves audit_md.py compatibility — full-width `：` differs from `:` after normalize).
"""
import argparse
import json
import re
import sys
from collections import defaultdict
from pathlib import Path


# ---------- helpers ----------

def is_standalone_digit(s):
    return bool(re.match(r"^\s*\d{1,2}\s*$", s))


def is_page_number(s):
    return bool(re.match(r"^\s*\d+\s*/\s*\d+\s*$", s))


def is_label_value(s):
    """Detect 'label：value' or 'label: value'.

    Conservative rules to avoid false positives:
    - Total length ≤ 100 chars.
    - Label has no digits (rejects time stamps like "09:00–09:45").
    - Value is not a pure number/time pattern (rejects "01:02:03" etc.).
    - Returns (label, value, colon) 3-tuple so the original colon style is preserved.
    """
    s = s.strip()
    if len(s) > 100:
        return None
    if "：" in s:
        idx = s.index("：")
        label = s[:idx].strip()
        value = s[idx + 1 :].strip()
        if 1 <= len(label) <= 25 and value and not any(c.isdigit() for c in label):
            return label, value, "："
    if ":" in s:
        idx = s.index(":")
        label = s[:idx].strip()
        value = s[idx + 1 :].strip()
        if 1 <= len(label) <= 25 and value and not any(c.isdigit() for c in label):
            if re.match(r"^[\d\-\s–—:：]+$", value):
                return None
            return label, value, ":"
    return None


def first_para_size(sh):
    sizes = []
    for p in sh.get("paragraphs", []):
        for r in p.get("runs", []):
            if r.get("size_pt"):
                sizes.append(r["size_pt"])
        if sizes:
            return max(sizes)
    return None


def first_para_bold(sh):
    for p in sh.get("paragraphs", []):
        for r in p.get("runs", []):
            if r.get("bold"):
                return True
    return False


def get_text(sh):
    return "\n".join(p.get("text", "") for p in sh.get("paragraphs", []) if p.get("text"))


# ---------- core detectors ----------

def detect_implicit_title(slide):
    """Return (title_text, exclude_indices_set).

    If title placeholder is set: returns that text + index of the title shape.
    If empty: scores top text shapes by `sz*1.5 - top_in*2.5`, picks the best,
              excludes it from body. Falls back to 'Slide N' if nothing found.
    """
    exclude = set()
    if slide.get("title"):
        for i, sh in enumerate(slide["shapes"]):
            if sh.get("is_title"):
                exclude.add(i)
                break
        return slide["title"], exclude

    candidates = []
    for i, sh in enumerate(slide["shapes"]):
        if not sh.get("paragraphs") or sh.get("is_table"):
            continue
        text_paras = [p for p in sh["paragraphs"] if p.get("text", "").strip()]
        if not text_paras:
            continue
        full = "\n".join(p["text"] for p in text_paras).strip()
        if len(full) > 80:
            continue
        if len(text_paras) == 1 and is_label_value(text_paras[0]["text"]):
            continue
        sz = first_para_size(sh) or 18
        top_in = sh.get("top_in") or 99
        if top_in > 5.0:
            continue
        score = sz * 1.5 - top_in * 2.5
        candidates.append((score, i, full))

    if candidates:
        candidates.sort(reverse=True, key=lambda x: x[0])
        exclude.add(candidates[0][1])
        return candidates[0][2], exclude

    return f"Slide {slide['slide_number']}", exclude


def classify_shape(sh):
    """Classify a shape into: skip | quote | label_value | h3_with_labels | h2 | h3 | body."""
    if not sh.get("paragraphs"):
        return "skip"
    if sh.get("is_title"):
        return "title"

    paras = sh["paragraphs"]
    n = len(paras)
    text = get_text(sh)
    top_in = sh.get("top_in") or 0
    sz = first_para_size(sh)
    bold = first_para_bold(sh)

    if not text.strip():
        return "skip"
    if all(is_page_number(p.get("text", "")) or is_standalone_digit(p.get("text", "")) for p in paras):
        return "skip"

    # Decorative big-font text (sz ≥ 40) → quote block, never a heading.
    if sz is not None and sz >= 40:
        return "quote"

    if n == 1 and is_label_value(paras[0]["text"]):
        return "label_value"

    # Multi-paragraph "heading + colons" → h3 + label list
    if n >= 2:
        first_short = paras[0]["text"].strip()
        rest_colons = sum("：" in p["text"] or ":" in p["text"] for p in paras[1:])
        if (
            len(first_short) <= 30
            and not ("：" in first_short or ":" in first_short)
            and rest_colons >= 1
        ):
            return "h3_with_labels"

    # Top-portion short bold → H2 (rare)
    if top_in < 1.0 and n == 1 and len(text) <= 60:
        if sz is not None and 28 <= sz <= 40:
            return "h2"
        if sz is not None and 18 <= sz < 28 and bold:
            return "h3"

    if top_in < 1.5 and n == 1 and len(text) <= 50:
        return "h3"

    return "body"


def cluster_columns(shapes, gap=1.5):
    """Group shapes by X position. Returns (columns_with_2+, isolated_shapes)."""
    if not shapes:
        return [], []
    bins = defaultdict(list)
    for sh in shapes:
        bins[sh.get("left_in") or 0].append(sh)
    sorted_x = sorted(bins.keys())

    columns = []
    cur_shapes = []
    cur_x = sorted_x[0]
    for x in sorted_x:
        if not cur_shapes:
            cur_shapes = bins[x]
            cur_x = x
            continue
        if abs(x - cur_x) <= gap:
            cur_shapes.extend(bins[x])
        else:
            columns.append(cur_shapes)
            cur_shapes = bins[x]
            cur_x = x
    if cur_shapes:
        columns.append(cur_shapes)

    columns = [sorted(c, key=lambda s: s.get("top_in") or 0) for c in columns]
    real_cols = [c for c in columns if len(c) >= 2]

    used_ids = {id(s) for c in real_cols for s in c}
    isolated = [s for c in columns for s in c if id(s) not in used_ids]
    return real_cols, isolated


# ---------- shape renderers ----------

def render_shape_paragraphs_no_heading(sh):
    """Render paragraphs of a single shape as bullet lines. Merge continuation paras."""
    paras = sh.get("paragraphs", [])
    if not paras:
        return ""
    out = []
    current = []
    for p in paras:
        txt = p["text"].strip()
        if not txt:
            continue
        lv = is_label_value(txt)
        if lv:
            if current:
                out.append("- " + " ".join(current))
                current = []
            label, value, colon = lv
            out.append(f"- **{label}**{colon} {value}")
        else:
            current.append(txt)
    if current:
        out.append("- " + " ".join(current))
    return "\n".join(out)


# ---------- per-slide renderer ----------

def render_slide(slide, image_manifest=None):
    sn = slide["slide_number"]
    title, exclude = detect_implicit_title(slide)
    lines = [f"# Slide {sn}: {title}", ""]

    body_shapes_all = [sh for i, sh in enumerate(slide["shapes"]) if i not in exclude]
    h2_count = 0
    h3_count = 0

    # 1) Native PPTX tables → Markdown table syntax (outside quote blocks)
    for sh in body_shapes_all:
        if sh.get("is_table") and sh.get("table_data"):
            rows = sh["table_data"]
            if not rows:
                continue
            # Multi-line cell content: use <br> separator so audit_md.py's
            # whitespace-stripping normalize does NOT collapse the second line
            # into the first (which would lose content like '#12 所需要的').
            cleaned = [
                [("<br>".join(line.strip() for line in c.split("\n") if line.strip())).strip() for c in row]
                for row in rows
            ]
            ncols = max(len(r) for r in cleaned)
            # Skip header row if entirely empty (template-style table).
            if cleaned and all(not c for c in cleaned[0]) and len(cleaned) >= 2:
                cleaned = cleaned[1:]
            header = cleaned[0] if cleaned else [""] * ncols
            for r in cleaned:
                while len(r) < ncols:
                    r.append("")
            lines.append("")
            lines.append("| " + " | ".join(header) + " |")
            lines.append("| " + " | ".join(["---"] * ncols) + " |")
            for r in cleaned[1:]:
                lines.append("| " + " | ".join(r) + " |")
            lines.append("")

    body_shapes = [sh for sh in body_shapes_all if not sh.get("is_table") and sh.get("paragraphs")]

    # 2) Diagram mode: many small text shapes (flowchart, matrix, 2x2 quadrant, etc.)
    #    Skip column detection and H3 promotion; render flat rows joined by ' ｜ '.
    if len(body_shapes) >= 15:
        sorted_shapes = sorted(body_shapes, key=lambda s: ((s.get("top_in") or 0), (s.get("left_in") or 0)))
        current_y = None
        row_buf = []
        for sh in sorted_shapes:
            top = sh.get("top_in") or 0
            if current_y is None or abs(top - current_y) <= 0.3:
                if current_y is None:
                    current_y = top
                row_buf.append(sh)
            else:
                _flush_row(lines, row_buf)
                row_buf = [sh]
                current_y = top
        _flush_row(lines, row_buf)
    else:
        # 3) Standard mode: column detection + H3 promotion
        columns, isolated = cluster_columns(body_shapes)

        def render_one(sh):
            nonlocal h2_count, h3_count
            cls = classify_shape(sh)
            if cls in ("skip", "title") or not get_text(sh).strip():
                return
            txt = get_text(sh).strip()
            if cls == "quote":
                lines.append(f"> {txt}")
                lines.append("")
                return
            if cls == "h2":
                if h2_count < 2:
                    lines.append(f"## {txt}"); lines.append(""); h2_count += 1
                else:
                    lines.append(f"**{txt}**"); lines.append("")
                return
            if cls == "h3":
                if h3_count < 3:
                    lines.append(f"### {txt}"); lines.append(""); h3_count += 1
                else:
                    lines.append(f"**{txt}**"); lines.append("")
                return
            if cls == "h3_with_labels":
                first_p = sh["paragraphs"][0]["text"].strip()
                if h3_count < 3:
                    lines.append(f"### {first_p}"); h3_count += 1
                else:
                    lines.append(f"**{first_p}**")
                lines.append("")
                for p in sh["paragraphs"][1:]:
                    t = p["text"].strip()
                    if not t:
                        continue
                    lv = is_label_value(t)
                    if lv:
                        lines.append(f"- **{lv[0]}**{lv[2]} {lv[1]}")
                    else:
                        lines.append(f"- {t}")
                lines.append("")
                return
            # body / label_value / fallback
            rendered = render_shape_paragraphs_no_heading(sh)
            if rendered:
                lines.append(rendered); lines.append("")

        for col in columns:
            if not col:
                continue
            first = col[0]
            rest = col[1:]
            first_text = get_text(first).strip()
            first_sz = first_para_size(first)
            # Promote first shape in column to H3 only when:
            #   single short paragraph AND not big-font AND sz in 14–39 (regular text)
            promote = (
                len(first.get("paragraphs", [])) == 1
                and len(first_text) <= 40
                and not is_label_value(first_text)
                and h3_count < 3
                and (first.get("top_in") or 99) < 4.0
                and (first_sz is None or (14 <= first_sz < 40))
            )
            if promote:
                lines.append(f"### {first_text}"); lines.append("")
                h3_count += 1
            else:
                render_one(first)
            for sh in rest:
                render_one(sh)

        for sh in isolated:
            render_one(sh)

    # 4) Images → quote blocks (A/B keep mmx markdown; C/SKIP dropped)
    for pic_idx, pic in enumerate(slide.get("pictures", []), start=1):
        manifest_entry = _lookup_manifest(sn, pic_idx, image_manifest)
        if manifest_entry is None:
            lines.append("> **图表/结构化图形：** （图片内容待补全）")
            lines.append("")
            continue
        cls = manifest_entry.get("classification", "C")
        content = (manifest_entry.get("content") or "").strip()
        if cls == "C" or content.upper() == "SKIP" or not content:
            continue
        content = re.sub(r"^#\s*图像描述\s*\n+", "", content)
        lines.append("> **图表/结构化图形：**")
        lines.append(">")
        for ln in content.split("\n"):
            lines.append(f"> {ln}" if ln.strip() else ">")
        lines.append("")

    while lines and lines[-1] == "":
        lines.pop()
    lines.append("")
    return "\n".join(lines)


def _flush_row(lines, row_buf):
    row_buf.sort(key=lambda s: s.get("left_in") or 0)
    texts = [get_text(s).strip() for s in row_buf]
    texts = [t for t in texts if t]
    if texts:
        lines.append("- " + " ｜ ".join(texts))


def _lookup_manifest(slide_number, pic_idx, manifest):
    """Find manifest entry by (slide_number, pic_idx) using filesystem naming convention.

    Manifest keys are like 'slide12_img03.png' (extract_images.py output). Inventory's
    pic['name'] is the PowerPoint internal name (e.g., 'Picture 8') which does NOT
    match the manifest key — that's why we match by (slide, idx) instead.
    """
    if not manifest:
        return None
    for ext in ("png", "jpg", "jpeg"):
        key = f"slide{slide_number:02d}_img{pic_idx:02d}.{ext}"
        if key in manifest:
            return manifest[key]
    return None


# ---------- CLI ----------

def main():
    p = argparse.ArgumentParser(description="Assemble Markdown from inventory.json + image_manifest.json")
    p.add_argument("inventory", help="Path to inventory.json from extract_layout.py")
    p.add_argument("output", help="Path to write output Markdown")
    p.add_argument("manifest", nargs="?", default=None,
                   help="Path to image_manifest.json (A/B/C from mmx vision describe). Optional.")
    args = p.parse_args()

    inv_path = Path(args.inventory)
    out_path = Path(args.output)
    manifest = {}
    if args.manifest:
        mp = Path(args.manifest)
        if mp.exists():
            try:
                manifest = json.loads(mp.read_text(encoding="utf-8"))
            except json.JSONDecodeError:
                print(f"WARNING: manifest at {mp} is not valid JSON; treating as empty", file=sys.stderr)
        else:
            print(f"NOTE: manifest not found at {mp}; image slots will be placeholders", file=sys.stderr)

    inv = json.loads(inv_path.read_text(encoding="utf-8"))
    out_parts = [render_slide(s, manifest) for s in inv["slides"]]
    out_path.write_text("\n".join(out_parts), encoding="utf-8")
    print(f"Wrote {out_path} ({len(inv['slides'])} slides)")


if __name__ == "__main__":
    main()
