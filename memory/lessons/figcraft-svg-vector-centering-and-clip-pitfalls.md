---
tags:
  - lesson
  - harness2
  - figcraft
  - svg
  - ui-ux
domain: ui-ux
confidence: high
created: 2026-12-10
updated: 2026-12-10
---

# FigCraft MCP Vector Centering, Outlined Capsule Charts, and Shadow Clipping

Back to [[memory/lessons/_index|Experience Lessons]]

## Context
Building multi-screen mobile interfaces in FigCraft MCP with custom SVG line-art icons, Neo-Brutalist duotone icons, multi-segment rounded donut charts, mini progress rings, and crisp hard-offset micro shadows.

## Behavioral Contrast (Evidence)
- **Baseline / Candidate A (Inferior):**
  1. Creating `24x24` SVG icon vectors inside smaller `18x18` or `20x20` frames (`clip: true`) while passing centering `x/y` offsets triggered FigCraft's double-offset behavior (`create_node` adds the SVG path's own `minX/minY` bounding origin to `x/y`). Icons shifted into the bottom-right corner and clipped strokes (for example, a 3-line menu lost its 3rd line at `y=22`, and navbar icons lost their right and bottom edges).
  2. Drawing donut segments and mini progress rings with single thick stroked arcs (`strokeWeight: 12` or `4`) prevented applying a crisp dark outer/inner outline around colored rounded segments, leaving flat square ends (`butt` caps) without individual segment borders.
  3. Applying `[2, 2]` micro hard shadows to buttons or badges inside auto-layout parents with `clip: true` silently sliced off the right and bottom edges of the shadow.
- **Refined / Candidate B (Superior):**
  1. Setting `layout: null, clip: false` on every icon wrapper frame, authoring vector paths directly in target-box coordinates (`14x14`, `18x18`, `20x20`, `22x22`, `26x26`, `42x42`), and calling `create_node` with `x: 0, y: 0` without `width` or `height` (or using exact centered `rectangle`/`ellipse` primitives) eliminated 100% of icon drift and clipping.
  2. Replacing single thick strokes on progress rings and donut charts with mathematically generated **closed SVG annular-capsule paths** (`R_out` outer arc, semicircular end cap `r = (R_out - R_in) / 2`, `R_in` inner arc, and matching concave/convex start cap + `Z`) allowed binding `fill` directly to color variables while drawing a continuous `1.25px - 1.5px` dark outline around every colored segment and interlocking rounded seam with zero z-order glitches.
  3. Explicitly setting `clip: false` on every parent frame containing micro-shadowed children kept all `[2, 2]` offset shadows intact, verified via `get_node` bounds checks and zoomed `screenshot` + `read_file` inspection.

## Reusable Rule
When generating icons, charts, or hard-shadowed elements via FigCraft MCP:
1. Never combine a non-zero `x/y` with an unnormalized SVG `path` in `create_node`. Always normalize vector coordinates into the parent frame's exact coordinate box and pass `x: 0, y: 0` with no `width`/`height` (or reposition afterward via `set_properties`, which sets the true left/top edge).
2. Always set `clip: false` on icon wrapper frames and on any ancestor frame that contains elements with hard drop shadows.
3. For rounded-cap outlined progress rings or seamless interlocking multi-color donuts, generate closed annular-capsule SVG paths (`fill` bound to variable + crisp `stroke` outline) rather than thick stroked open paths.
4. Always run a bounds check (`x >= 0`, `y >= 0`, `x + width <= boxW`, `y + height <= boxH`) via `get_node` and inspect zoomed screenshots directly before marking icon work complete.

## Related
- [[Home]]
- [[memory/lessons/soft-neobrutalism-mobile-design-system-patterns|Soft Neo-Brutalism Mobile Design System and Golden-Master-First Mass-Apply]]
- [[memory/lessons/figcraft-interactive-prototyping-scroll-and-export-limits|FigCraft Mobile Prototyping: Sticky Nav, Scroll Overflow, and Export Limits]]
- [[memory/harnesses/_index|Adopted Harnesses]]
