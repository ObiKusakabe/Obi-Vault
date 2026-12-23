#!/usr/bin/env python3
"""
extract_images.py — Pull embedded images from a PPTX.

Usage:
    python extract_images.py <pptx_path> --out-dir <dir>

Writes images to <dir>/<stem>/slide<N>_img<M>.<ext> and a manifest.json.

Recurses into GROUP shapes. Image positions are relative to the immediate
parent group, not cumulative.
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
    return round((emu or 0) / 914400, 3)


def walk(shape, slide_idx, slide_h, count_box):
    st = shape.shape_type
    if st == MSO_SHAPE_TYPE.GROUP:
        for sub in shape.shapes:
            yield from walk(sub, slide_idx, slide_h, count_box)
        return
    if st != MSO_SHAPE_TYPE.PICTURE:
        return
    try:
        # First try the standard python-pptx API. Some PICTURE shapes (often
        # `.tif` embeds, or images whose part is a raw `Part` instead of an
        # `Image`) raise AttributeError here. Fall back to walking the blip
        # `r:embed` relationship directly so we don't silently drop pictures.
        try:
            image = shape.image
            ext = image.ext
            blob = image.blob
        except (AttributeError, Exception):
            blip = shape._element.blipFill.blip
            rId = blip.get(
                '{http://schemas.openxmlformats.org/officeDocument/2006/relationships}embed'
            )
            if not rId:
                return
            part = shape.part.related_part(rId)
            blob = part.blob
            ext = part.partname.split('.')[-1].lower()
        idx = count_box[0]
        count_box[0] += 1
        name = f"slide{slide_idx:02d}_img{idx:02d}.{ext}"
        yield {
            "name": name,
            "blob": blob,
            "ext": ext,
            "slide_number": slide_idx,
            "slide_top_ratio": round((shape.top or 0) / 914400 / slide_h, 3) if slide_h else None,
            "shape_name": shape.name,
        }
    except Exception:
        pass


def main():
    p = argparse.ArgumentParser()
    p.add_argument("pptx_path")
    p.add_argument("--out-dir", required=True)
    args = p.parse_args()

    pptx_path = Path(args.pptx_path)
    stem = pptx_path.stem
    out_dir = Path(args.out_dir) / stem
    out_dir.mkdir(parents=True, exist_ok=True)

    pres = Presentation(str(pptx_path))
    slide_h = pres.slide_height

    manifest = []
    for idx, slide in enumerate(pres.slides, start=1):
        count_box = [1]
        for shape in slide.shapes:
            for entry in walk(shape, idx, slide_h, count_box):
                out_path = out_dir / entry["name"]
                out_path.write_bytes(entry["blob"])
                manifest.append({
                    "path": str(out_path),
                    "name": entry["name"],
                    "slide_number": entry["slide_number"],
                    "ext": entry["ext"],
                    "slide_top_ratio": entry["slide_top_ratio"],
                    "shape_name": entry["shape_name"],
                })

    manifest_path = Path(args.out_dir) / f"{stem}_manifest.json"
    manifest_path.write_text(json.dumps(manifest, ensure_ascii=False, indent=2), encoding="utf-8")
    print(f"Extracted {len(manifest)} images to {out_dir}")
    print(f"Manifest: {manifest_path}")


if __name__ == "__main__":
    main()
