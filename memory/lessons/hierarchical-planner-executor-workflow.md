---
tags:
  - lesson
  - harness2
  - workflow
  - planning
domain: workflows
confidence: high
created: 2026-12-10
updated: 2026-12-10
---

# Hierarchical Planner-Executor Workflow for Multi-Step Edits

Back to [[memory/lessons/_index|Experience Lessons]]

## Context
Large, multi-turn document engineering and code/XML transformation tasks where design alignment, visual inspection, deterministic script execution, and independent verification all matter.

## Behavioral Contrast (Evidence)
- **Baseline / Candidate A (Inferior):** Running design decisions, visual curation, and bulk file mutations in a single unstructured pass led to missed edge cases (such as leaked raw markdown asterisks, stale cross-references after table renumbering, uncurated duplicate/empty screenshots, or oversized changes that are hard to audit).
- **Refined / Candidate B (Superior):** Splitting work into a Hierarchical Planner-Executor loop with `/grill-me` and `/plan`:
  1. The Planner inspects real workspace state and visual assets first (rejecting duplicate, empty, or out-of-scope screenshots before writing any plan), then resolves design decisions one-by-one with a recommended option.
  2. Each execution stage is packaged as a small, self-contained plan Markdown file containing exact anchors, full XML/code snippets, a copy-paste prompt for the Executor, and a mandatory `100% PASS` automated verification checklist.
  3. After the Executor runs, the Planner runs an independent read-only audit script (checking `SHA256` integrity, exact counts, cross-references, and typography rules), catching subtle regressions (like a missing `numPr` or stray punctuation) immediately.

## Reusable Rule
For high-stakes multi-file or document-automation projects:
1. Keep big changes split into small, independently verifiable stages (for example: content upgrade -> front/back matter -> native fields -> visual asset embedding) rather than one monolithic script.
2. Always inspect visual assets (screenshots, diagrams) directly before referencing them in a plan so empty states, duplicates, or out-of-scope features are filtered out early.
3. Have the Planner write deterministic, self-contained `.md` execution specs with explicit verification assertions, and always run an independent read-only audit after execution.

## Related
- [[Home]]
- [[memory/lessons/word-ooxml-automation-patterns|Word OOXML Automation Patterns with python-docx]]
- [[memory/lessons/drawio-xml-hierarchy-validation|Draw.io XML Use Case Hierarchy and Automated Validation]]
- [[memory/harnesses/_index|Adopted Harnesses]]
