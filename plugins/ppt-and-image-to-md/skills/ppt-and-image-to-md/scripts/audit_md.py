#!/usr/bin/env python3
"""
audit_md.py — Verify every PPTX text frame appears in the markdown.

Usage:
    python audit_md.py <pptx_path> <md_path>

Strips markdown formatting and whitespace from both sides, then checks that
every non-trivial PPTX text frame string is present in the MD. Excludes
page-number patterns (X / Y) and standalone single digits (decorative).

Prints missing items and exits with code 1 if any are missing.
"""

import argparse
import os
import re
import sys

try:
    from pptx import Presentation
    from pptx.enum.shapes import MSO_SHAPE_TYPE
except ImportError:
    print("pip install --break-system-packages python-pptx", file=sys.stderr)
    sys.exit(1)


def normalize(text: str) -> str:
    """Strip markdown formatting and whitespace for fuzzy comparison."""
    text = re.sub(r'\*+', '', text)
    text = re.sub(r'^#+\s*', '', text, flags=re.MULTILINE)
    text = re.sub(r'^>\s*', '', text, flags=re.MULTILINE)
    text = re.sub(r'^\s*[-*]\s+', '', text, flags=re.MULTILINE)
    text = re.sub(r'```\w*\n?', '', text)
    # <br> is the assemble_md multi-line cell separator; treat it like whitespace
    # so multi-line cells (PPTX \n in cell) match the markdown <br> separator.
    text = re.sub(r'<br\s*/?>', '', text, flags=re.IGNORECASE)
    text = re.sub(r'\s+', '', text)
    return text


def get_pptx_texts(pptx_path):
    pres = Presentation(str(pptx_path))
    out = []

    def process(shape):
        if shape.shape_type == MSO_SHAPE_TYPE.GROUP:
            for sub in shape.shapes:
                process(sub)
            return
        if shape.shape_type == MSO_SHAPE_TYPE.PICTURE:
            return
        try:
            if hasattr(shape, "has_table") and shape.has_table:
                for row in shape.table.rows:
                    for cell in row.cells:
                        cell_text = cell.text.strip()
                        if not cell_text:
                            continue
                        # Emit each non-empty line as its own audit item so that
                        # multi-line cells can be matched independently against
                        # the markdown (which uses <br> as line separator).
                        for line in cell_text.split("\n"):
                            line = line.strip()
                            if line:
                                out.append(line)
                return
        except Exception:
            pass
        if not shape.has_text_frame:
            return
        for p in shape.text_frame.paragraphs:
            txt = "".join(r.text for r in p.runs).strip()
            if txt:
                out.append(txt)

    for slide in pres.slides:
        try:
            if slide.shapes.title and slide.shapes.title.text:
                out.append(slide.shapes.title.text.strip())
        except Exception:
            pass
        for shape in slide.shapes:
            process(shape)
    return out


def main():
    p = argparse.ArgumentParser()
    p.add_argument("pptx_path")
    p.add_argument("md_path")
    args = p.parse_args()

    pptx_texts = get_pptx_texts(args.pptx_path)
    md_content = Path_safe_read(args.md_path)
    md_norm = normalize(md_content)

    missing = []
    for txt in pptx_texts:
        if len(txt) < 3:
            continue
        if re.match(r'^\s*\d+\s*/\s*\d+\s*$', txt):
            continue
        if re.match(r'^\s*\d{1,2}\s*$', txt):
            continue
        norm = normalize(txt)
        if norm and norm not in md_norm:
            missing.append(txt)

    if missing:
        print(f"MISSING: {len(missing)} items in {os.path.basename(args.md_path)}", file=sys.stderr)
        for m in missing[:30]:
            print(f"  - {m[:120]}", file=sys.stderr)
        if len(missing) > 30:
            print(f"  ... and {len(missing) - 30} more", file=sys.stderr)
        sys.exit(1)
    else:
        print(f"OK: {os.path.basename(args.md_path)} — all {len(pptx_texts)} PPTX text frames present")


def Path_safe_read(p):
    with open(p, "r", encoding="utf-8") as f:
        return f.read()


if __name__ == "__main__":
    main()
