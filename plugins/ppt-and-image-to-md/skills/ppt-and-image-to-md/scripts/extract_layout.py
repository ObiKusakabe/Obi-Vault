#!/usr/bin/env python3
"""
extract_layout.py — Inventory a PPTX file's per-slide layout.

Usage:
    python extract_layout.py <pptx_path> [--out inventory.json]

Emits JSON describing per-slide:
  - title
  - shapes: text content, position (in inches), font sizes, bold flags,
            immediate parent group, is_table flag, table_data
  - pictures: name + position only (no OCR)

Notes:
  - Recurses into GROUP shapes; tracks immediate parent (not cumulative).
  - Tables are extracted as 2D arrays of cleaned cell text.
"""

import argparse
import json
import os
import sys
from pathlib import Path

try:
    from pptx import Presentation
    from pptx.enum.shapes import MSO_SHAPE_TYPE
except ImportError:
    print("pip install --break-system-packages python-pptx", file=sys.stderr)
    sys.exit(1)


def emu_to_in(emu):
    if emu is None:
        return 0.0
    return round(emu / 914400, 3)


def get_paragraph_info(p):
    runs_info = []
    for r in p.runs:
        if not r.text:
            continue
        size_pt = None
        if r.font.size and r.font.size.pt:
            size_pt = round(r.font.size.pt, 2)
        runs_info.append({
            "text": r.text,
            "bold": bool(r.font.bold),
            "size_pt": size_pt,
        })
    return {
        "text": "".join(r.text for r in p.runs).strip(),
        "level": getattr(p, "level", 0) or 0,
        "runs": runs_info,
    }


def walk_shape(shape, parent_group=None, out_shapes=None, out_pictures=None):
    if out_shapes is None:
        out_shapes = []
    if out_pictures is None:
        out_pictures = []

    st = shape.shape_type
    if st == MSO_SHAPE_TYPE.GROUP:
        for sub in shape.shapes:
            walk_shape(sub, parent_group=shape, out_shapes=out_shapes, out_pictures=out_pictures)
        return out_shapes, out_pictures

    if st == MSO_SHAPE_TYPE.PICTURE:
        out_pictures.append({
            "name": shape.name,
            "left_in": emu_to_in(shape.left),
            "top_in": emu_to_in(shape.top),
            "width_in": emu_to_in(shape.width),
            "height_in": emu_to_in(shape.height),
        })
        return out_shapes, out_pictures

    entry = {
        "name": shape.name,
        "left_in": emu_to_in(shape.left),
        "top_in": emu_to_in(shape.top),
        "width_in": emu_to_in(shape.width),
        "height_in": emu_to_in(shape.height),
        "parent_group": parent_group.name if parent_group else None,
        "is_table": False,
        "is_title": False,
        "paragraphs": [],
    }

    # Tables
    try:
        if hasattr(shape, "has_table") and shape.has_table:
            rows = []
            for row in shape.table.rows:
                rows.append([cell.text.strip() for cell in row.cells])
            entry["is_table"] = True
            entry["table_data"] = rows
            out_shapes.append(entry)
            return out_shapes, out_pictures
    except Exception:
        pass

    if shape.has_text_frame:
        paras = []
        for p in shape.text_frame.paragraphs:
            pi = get_paragraph_info(p)
            if pi["text"]:
                paras.append(pi)
        entry["paragraphs"] = paras

    # Mark title placeholder
    if getattr(shape, "is_placeholder", False):
        try:
            if shape.placeholder_format.idx == 0:
                entry["is_title"] = True
        except Exception:
            pass

    out_shapes.append(entry)
    return out_shapes, out_pictures


def extract_pptx(pptx_path):
    pres = Presentation(str(pptx_path))
    slides = []

    for idx, slide in enumerate(pres.slides, start=1):
        title = ""
        try:
            if slide.shapes.title and slide.shapes.title.text:
                title = slide.shapes.title.text.strip()
        except Exception:
            pass

        shapes, pictures = [], []
        for shape in slide.shapes:
            walk_shape(shape, out_shapes=shapes, out_pictures=pictures)

        slides.append({
            "slide_number": idx,
            "title": title,
            "shapes": shapes,
            "pictures": pictures,
        })

    return {
        "pptx": str(pptx_path),
        "slide_width_in": emu_to_in(pres.slide_width),
        "slide_height_in": emu_to_in(pres.slide_height),
        "slide_count": len(pres.slides),
        "slides": slides,
    }


def main():
    p = argparse.ArgumentParser()
    p.add_argument("pptx_path")
    p.add_argument("--out", default=None)
    args = p.parse_args()

    inventory = extract_pptx(args.pptx_path)

    if args.out:
        Path(args.out).write_text(json.dumps(inventory, ensure_ascii=False, indent=2), encoding="utf-8")
        print(f"Wrote inventory to {args.out}")
    else:
        print(json.dumps(inventory, ensure_ascii=False, indent=2))


if __name__ == "__main__":
    main()
