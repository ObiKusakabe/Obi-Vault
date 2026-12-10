---
tags:
  - lesson
  - harness2
  - figcraft
  - prototyping
  - mobile
  - ui-ux
domain: ui-ux
confidence: high
created: 2026-12-10
updated: 2026-12-10
---

# FigCraft Mobile Prototyping: Sticky Nav, Scroll Overflow, and Export Limits

Back to [[memory/lessons/_index|Experience Lessons]]

## Context
Connecting 24 mobile screens into a zero-dead-end interactive prototype inside a single FigCraft master file, adding realistic sticky bottom navigation, vertical scrolling, horizontal carousels, offline HTML export, and experimental `.fig` import into Figma Web.

## Behavioral Contrast (Evidence)
- **Baseline / Candidate A (Inferior):**
  1. Leaving frames at variable content heights (`880px` to `1040px`) on a `390x844` prototype viewport caused bottom tab bars and action CTAs to scroll off-screen and made screen transitions jump in height.
  2. Using native `openOverlay` for modals/sheets caused those modals to disappear in `file.exportPrototypeHtml`, which only exports top-level frames and click `navigate`/`back` links.
  3. Rebuilding frames from scratch to add scrolling risks wiping out wired `proto.interaction` click links across dozens of buttons.
  4. Dragging an exported `.fig` archive onto an already-open Figma Web canvas (`figma.com/design/...`) failed with `"Drop .fig or .jam files into the file browser to import them"`.
- **Refined / Candidate B (Superior):**
  1. Standardizing all 24 frames to exact `390x844` viewport dimensions with `StatusBar` (`44px`) sticky at top, `ScrollBody` (`clip: true`, `overflow: "vertical"`, `paddingBottom: 104`) in the middle, and `BottomTabBar` at top z-order with `absolute: true, x: 0, y: 758` produced native sticky navigation matching Ionic Vue (`ion-header` / `ion-content` / `ion-tabs`) 1:1. Using Hybrid headers (scrolling header on top-level tab screens, sticky header on Back-button sub-pages) works natively in FigCraft, while Hide-on-Scroll-Down / Reveal-on-Scroll-Up belongs in real Ionic Vue `@ionScroll` code.
  2. Making carousels and chip rows truly swipeable required full-bleed `width: 390, clip: true, overflow: "horizontal"` containers (`padding: [4, 20]`) whose total child width strictly exceeds `390px`.
  3. Moving existing headers and content into `ScrollBody` via **`node.reparent`** preserved 100% of existing prototype click interactions, and deterministic hotspot names (`Hit_Tab_*`, `Btn_*`, `Card_*`) across modular batches made bulk `proto.interaction.add` wiring fast and zero-dead-end.
  4. Building modals/sheets as full-screen `390x844` frames with a 45% dark scrim wired via `onClick -> navigate` kept all 24 screens clickable in both FigCraft Presenter and offline HTML export (noting clearly that FigCraft's HTML exporter renders static PNG snapshots without inner scroll, so full scroll/sticky behavior must be demonstrated in FigCraft Presenter). Importing `.fig` files into Figma Web succeeded only from the **File Browser / Drafts** (`figma.com/files/drafts`).

## Reusable Rule
For multi-screen mobile prototypes in FigCraft MCP:
1. Combine all screens into **1 master file** with deterministic interactive layer names (`Hit_Tab_*`, `Btn_*`, `Card_*`) before bulk prototype wiring.
2. Lock every top-level screen frame to the exact mobile viewport (`390x844`). Place scrollable content inside a `clip: true` `ScrollBody` (`overflow: "vertical"` with generous `paddingBottom` above curved tab bars), pin `BottomTabBar` at top z-order with `absolute: true`, and always use **`node.reparent`** when refactoring existing frames so wired interactions are never lost.
3. Build horizontal carousels and filter chip strips as full-bleed `width: 390, clip: true, overflow: "horizontal"` containers whose content strictly exceeds `390px`.
4. Use full-screen scrim frames + `onClick -> navigate` for modals when offline `file.exportPrototypeHtml` compatibility is required, and set expectations clearly that inner scroll/sticky physics run natively in FigCraft Presenter (not static HTML exports).
5. Always import `.fig` exports into Figma Web via the **File Browser / Drafts** screen, never by dropping onto an open canvas.

## Related
- [[Home]]
- [[memory/lessons/figcraft-svg-vector-centering-and-clip-pitfalls|FigCraft MCP Vector Centering, Outlined Capsule Charts, and Shadow Clipping]]
- [[memory/lessons/soft-neobrutalism-mobile-design-system-patterns|Soft Neo-Brutalism Mobile Design System and Golden-Master-First Mass-Apply]]
- [[memory/lessons/hierarchical-planner-executor-workflow|Hierarchical Planner-Executor Workflow for Multi-Step Edits]]
- [[memory/harnesses/_index|Adopted Harnesses]]
