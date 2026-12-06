# /// script
# requires-python = ">=3.11,<3.13"
# dependencies = [
#     "svgsmith @ git+https://github.com/realproject7/svgsmith.git",
#     "resvg-py>=0.5.0",
# ]
# ///
"""Cross-platform runner for svgsmith with automatic resvg-py shim on Windows.

On Windows, cairosvg fails when libcairo-2.dll is not installed system-wide.
This wrapper falls back cleanly to resvg_py so svgsmith's self-verification
loop works out of the box with `uv run`.
"""

from __future__ import annotations

import sys
import types


def _install_cairo_shim_if_needed() -> None:
    try:
        import cairosvg  # noqa: F401
        return
    except Exception:
        pass

    import resvg_py

    shim = types.ModuleType("cairosvg")

    def _svg2png(
        bytestring: bytes | str | None = None,
        url: str | None = None,
        output_width: int | None = None,
        output_height: int | None = None,
        **kwargs,
    ) -> bytes:
        if bytestring is None and url is not None:
            with open(url, "rb") as f:
                bytestring = f.read()
        svg_str = bytestring.decode("utf-8") if isinstance(bytestring, bytes) else str(bytestring)
        return resvg_py.svg_to_bytes(
            svg_string=svg_str,
            width=int(output_width) if output_width else None,
            height=int(output_height) if output_height else None,
        )

    shim.svg2png = _svg2png  # type: ignore[attr-defined]
    sys.modules["cairosvg"] = shim


def main() -> int:
    _install_cairo_shim_if_needed()
    from svgsmith.cli import main as svgsmith_main

    return int(svgsmith_main(sys.argv[1:]))


if __name__ == "__main__":
    raise SystemExit(main())
