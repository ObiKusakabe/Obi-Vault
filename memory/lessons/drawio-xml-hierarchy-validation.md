---
tags:
  - lesson
  - harness2
  - drawio
  - xml
  - uml
domain: coding
confidence: high
created: 2026-12-10
updated: 2026-12-10
---

# Draw.io XML Use Case Hierarchy and Automated Validation

Back to [[memory/lessons/_index|Experience Lessons]]

## Context
Generating clean, print-ready UML Use Case Diagrams in Draw.io XML (`.drawio` / `.drawio.xml`) with 20+ nodes and multiple `<<include>>` and `<<extend>>` relationships for technical reports.

## Behavioral Contrast (Evidence)
- **Baseline / Candidate A (Inferior):** Mixing system/cron actors with human actors and giving every primary and secondary use case the same solid oval style made diagrams cluttered, blurred functional hierarchy, and drew reviewer feedback. Hand-authoring coordinates without programmatic checks risked overlapping shapes or broken edge IDs.
- **Refined / Candidate B (Superior):** Using a 3-column layout with pure human actors on opposite sides, solid pastel ovals (color-coded by actor role) for primary use cases, and white dashed-outline ovals (`dashed=1;dashPattern=4 4;`) in inner columns for `<<include>>` and `<<extend>>` sub-use-cases produced immediate visual clarity. Running an `xml.etree.ElementTree` validation script checked XML well-formedness, exact actor/solid/dashed counts, valid `source`/`target` IDs on every edge, and zero bounding-box overlaps across all 25 ovals before handing off the XML.

## Reusable Rule
When authoring Draw.io XML UML diagrams programmatically:
1. Keep actors strictly to human/external roles and distinguish primary use cases (solid role-colored pastel ovals) from secondary `<<include>>`/`<<extend>>` sub-use-cases (white ovals with `dashed=1;dashPattern=4 4;`).
2. Arrange actors on left/right outer lanes with primary ovals in adjacent lanes and secondary sub-ovals in inner columns to eliminate crossing lines.
3. Always validate generated Draw.io XML with Python `xml.etree.ElementTree` to assert zero parse errors, zero broken edge `source`/`target` references, and zero bounding-box overlaps between shapes before exporting or embedding.

## Related
- [[Home]]
- [[memory/lessons/hierarchical-planner-executor-workflow|Hierarchical Planner-Executor Workflow for Multi-Step Edits]]
- [[memory/harnesses/_index|Adopted Harnesses]]
