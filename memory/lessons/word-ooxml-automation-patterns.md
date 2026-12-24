---
tags:
  - lesson
  - harness2
  - ooxml
  - python-docx
  - word
domain: workflows
confidence: high
created: 2026-12-10
updated: 2026-12-24
---

# Word OOXML Automation Patterns with python-docx

Back to [[memory/lessons/_index|Experience Lessons]]

## Context
Automating complex academic and technical `.docx` reports using `python-docx` and raw OOXML (`oxml`) on Windows, including multilevel Roman-numeral chapter headings (`BAB I` to `BAB V`), native captions, automatic Tables of Figures/Tables, and back-matter pages without footer page numbers.

## Behavioral Contrast (Evidence)
- **Baseline / Candidate A (Inferior):**
  1. Changing a front-matter heading (such as `KATA PENGANTAR`) to `Heading 1` without suppressing list numbering caused Word to count it as Chapter 1, shifting the actual Chapter 1 to start from `2`.
  2. Writing captions as plain text prevented Word's `Daftar Tabel` and `Daftar Gambar` from auto-updating. Using Word's built-in `STYLEREF 1` on a Roman-numeral `Heading 1` template forced Roman captions (`Tabel IV.1`) that broke Arabic in-text references (`Tabel 4.1`).
  3. Leaving `table of figures` undefined in `styles.xml` caused mismatched font size and line spacing compared to `toc 1`.
  4. Deleting footer text on back-matter pages without a section break removed page numbers from the main body, and `F9` still re-injected page numbers for back-matter headings in the TOC.
  5. Mutating `.docx` paragraphs top-to-bottom by static index shifted downstream indices and risked corrupting protected backups.
- **Refined / Candidate B (Superior):**
  1. Adding `<w:numPr><w:ilvl w:val="0"/><w:numId w:val="0"/></w:numPr>` inside `<w:pPr>` of non-chapter `Heading 1` paragraphs kept them in the TOC while restoring exact `BAB I` to `BAB V` numbering.
  2. Building native OOXML `SEQ` caption fields (`Tabel {chapter}.` + `SEQ Tabel \* ARABIC \r 1` on the first item per chapter, then `SEQ Tabel \* ARABIC`) paired with `TOC \h \z \c "Tabel"` / `"Gambar"`, explicit `table of figures` style matching `toc 1`, and `<w:updateFields w:val="true"/>` produced 100% auto-updating lists with Arabic numbering and consistent styling.
  3. Inserting a Next-Page Section Break before back matter with `footer.is_linked_to_previous = False` (empty footer), removing back-matter titles from `Heading 1`, and placing `toc 1` paragraphs with a right-aligned dot-leader tab stop directly below the TOC field kept back matter free of page numbers even after repeated `Ctrl+A` -> `F9` refreshes.
  4. Executing bottom-to-top anchor-based mutations with a scratch rollback copy and post-run `SHA256` verification on protected archive files prevented index drift and accidental overwrites.

## Reusable Rule
When automating structured Word documents with `python-docx`:
1. Always add `<w:numPr><w:ilvl w:val="0"/><w:numId w:val="0"/></w:numPr>` to non-chapter `Heading 1` entries when `Heading 1` carries automatic chapter numbering.
2. For Arabic chapter-prefixed native captions on Roman-numeral chapter templates, use static chapter prefixes plus `SEQ <Label> \* ARABIC \r 1` (reset per chapter) and define `table of figures` explicitly to match `toc 1`.
3. To omit page numbers from back matter in both footers and the TOC safely across `F9` refreshes, isolate back matter behind a Next-Page Section Break with an unlinked empty footer, style back-matter titles visually like `Heading 1` without outline level 1, and append right-aligned dot-leader `toc 1` rows below the TOC field.
4. Always mutate bottom-to-top using text anchors, back up the working file first, and verify `SHA256` hashes of protected originals after every run.
5. Default to the user's strict formatting standard unless a specific university template explicitly overrides it: `12pt` font size on all elements (including tables, code/JSON blocks, placeholders, and footers), pure black `#000000` text color everywhere (zero gray or muted text), `1.5` line spacing on every paragraph and table cell, and pure white background with zero gray shading (`w:shd`), using clean thin black borders and bold headers instead.

## Related
- [[Home]]
- [[memory/lessons/hierarchical-planner-executor-workflow|Hierarchical Planner-Executor Workflow for Multi-Step Edits]]
- [[memory/harnesses/_index|Adopted Harnesses]]
