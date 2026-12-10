---
tags:
  - lesson
  - harness2
  - design-system
  - neo-brutalism
  - ui-ux
domain: ui-ux
confidence: high
created: 2026-12-10
updated: 2026-12-10
---

# Soft Neo-Brutalism Mobile Design System and Golden-Master-First Mass-Apply

Back to [[memory/lessons/_index|Experience Lessons]]

## Context
Upgrading a 20+ screen monochrome mobile wireframe set into a vibrant, cohesive Soft Neo-Brutalism high-fidelity design system (with semantic design tokens, icons, and interactive components) ready for both presentation demos and Ionic Vue + Tailwind CSS implementation.

## Behavioral Contrast (Evidence)
- **Baseline / Candidate A (Inferior):**
  1. Using large solid dark `#18181B` fills on multiple action buttons and floating center FABs alongside heavy `[2, 3]` drop shadows and bordered boxes around every small stat item made the mobile dashboard feel bottom-heavy, cramped, and harsh compared to airy EdTech references.
  2. Attempting to recolor and restyle 20+ screens in a single bulk pass before locking visual polish caused inconsistent radii, mismatched course color mappings, and costly rework across files.
- **Refined / Candidate B (Superior):**
  1. Locking **1 Golden Master screen** first, paired with a side-by-side draggable 4-variant CTA component strip (`Component Set`) on the same canvas so stakeholders could test button color choices visually before committing, then rolling out to 24 screens across 4 modular execution batches (5-7 screens per batch) inside one shared master file.
  2. Restricting dark ink `#18181B` strictly to **typography, `1.5px` outlines, icons, and selective `[2, 2]` micro hard shadows** (zero large solid dark fills, zero heavy drop shadows on large cards), while verifying WCAG AA/AAA text contrast on every vibrant surface (for example: `#18181B` on Lime `#BEF264` at 13.56:1, Yellow `#FFD600` at 12.55:1, Orange `#F97316` at 6.32:1; `#FFFFFF` on Purple `#7C3AED` at 5.70:1).
  3. Improving visual breathing room ("aesthetic spacing") by removing boxes around secondary 2x2 mini-progress items (borderless directly on warm off-white `#FAFAF9`), adopting generous rounded corners (`24px` hero/modal, `20px` cards, `999px` pills), and upgrading focal icons to **Neo-Brutalist Duotone** inside `42x42` white circular badges with `[2, 2]` micro shadows while keeping inactive tab icons as clean monochrome line-art.

## Reusable Rule
When styling a multi-screen vibrant Soft Neo-Brutalism mobile app:
1. Always polish and lock **1 Golden Master screen** (plus a small component variant strip for unresolved CTA choices) and get explicit visual sign-off before mass-applying across the full screen set in modular 5-7 screen batches.
2. Reserve dark ink (`#18181B`) for text, outlines (`1.5px`), icons, and selective micro shadows (`[2, 2]`) on focal circular badges and primary CTAs; keep large cards cleanly flat (`effects: []`) and secondary stat grids borderless so the layout breathes.
3. Keep color semantics consistent across the whole app (primary CTA, active tab/filter pill, FAB/urgent accent, AI/special accent, soft destructive accent) and verify WCAG contrast ratios programmatically before locking tokens.
4. Pair vibrant Neo-Brutalist Duotone icons (or white circular icon badges on colored cards) on focal elements with clean muted line-art on inactive navigation items so active hierarchy stays unmistakable.

## Related
- [[Home]]
- [[memory/lessons/figcraft-svg-vector-centering-and-clip-pitfalls|FigCraft MCP Vector Centering, Outlined Capsule Charts, and Shadow Clipping]]
- [[memory/lessons/hierarchical-planner-executor-workflow|Hierarchical Planner-Executor Workflow for Multi-Step Edits]]
- [[memory/harnesses/_index|Adopted Harnesses]]
