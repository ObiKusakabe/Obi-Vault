---
name: harness2
description: >-
  Recursive agent harnessing adapted from Google Research's Harness² (arXiv:2610.14224) for Antigravity.
  Uses task-level Propose-Probe-Compose recursion (parallel or sequential subagent probes compared via
  behavioral contrasts, without ground-truth answers) and harnessing-level Experience Reflection that
  persists evidence-supported lessons and adopted harnesses into ~/Downloads/Obi-Vault/memory/.
  Use when tackling complex coding, architecture, UI/UX, or research tasks where testing multiple
  harness strategies and composing the best result beats single-pass execution.
---

# Harness²: Recursive Agent Harnessing for Antigravity

A **harness** is the system around the model (prompts, guardrails, memory, skills, tool guidance, scripts, subagents, plugins). **Harness²** optimizes that harness at two coupled levels without changing model weights:

1. **Task-Level Recursion (`Propose -> Probe -> Compose`):** Propose concrete harness edits, probe them on the actual task via isolated subagents, compare **behavioral contrasts**, and compose the superior solution.
2. **Harnessing-Level Recursion (`Experience Reflector`):** Persist only **evidence-supported lessons** and **adopted harnesses** into `~/Downloads/Obi-Vault/memory/` so future tasks start smarter.

---

## Step 0: Seed the Improvement Harness (Memory Load)

Before proposing anything, read these index files from `Obi-Vault` (progressive disclosure: read only the relevant linked notes):
1. `~/Downloads/Obi-Vault/memory/preferences.md`
2. `~/Downloads/Obi-Vault/memory/lessons/_index.md`
3. `~/Downloads/Obi-Vault/memory/harnesses/_index.md`

If an existing **Adopted Harness** or **Lesson** matches the current task domain, read it and incorporate it into your baseline framing.

---

## Step 1: Choose Recursion Mode & Budget (`k`)

Select the smallest budget that justifies the task complexity (state your chosen mode and `k` clearly to the user):

| Mode & Budget | Behavior | Best For |
| :--- | :--- | :--- |
| `parallel`, `k=1` *(default)* | Probe **1 general/invariant** + **1 domain-specific** candidate harness in parallel (2 probes), then compose | Moderate-to-complex tasks where you want high ROI without heavy token spend |
| `parallel`, `k=2` | Probe **2 general** + **2 domain-specific** candidates in parallel (4 probes), then compose | High-stakes architecture, UI/UX systems, or ambiguous open-world problems |
| `sequential`, `k=2..3` | Carry the composed harness and behavioral evidence through `k` successive Propose-Probe-Compose rounds | Deep iterative refinement (hard debugging, performance, rigorous specs) |

---

## Step 2: Task-Level Recursion (`Propose -> Probe -> Compose`)

### 2.1 Frame the Task & 8 Editable Harness Dimensions
Identify which of Harness²'s 8 dimensions matter most for this task:
- **Context construction:** `system prompt / framing`, `guardrails`, `memory`, `skills`
- **Tool interface:** `tool guidance`, `scripts`
- **Orchestration & middleware:** `subagents`, `plugins`

### 2.2 Propose (`Harness Editor`)
Design distinct candidate harnesses (never cosmetic rewrites; each candidate must test a genuinely different hypothesis):
- **General / Invariant Edit(s):** Broad reliability improvements (e.g., stricter verification checklist, adversarial edge-case audit, explicit failure-mode guardrails, structured decomposition).
- **Domain-Specific Edit(s):** Tailored to the task's domain (e.g., invoking `ui-ux-pro-max` tokens & a11y checks for frontend, `agent-reach` multi-source triangulation for research, contract-first tests for backend).

### 2.3 Probe (`Candidate Probes` via `invoke_subagent`)
Run each candidate harness on the **same task** using `invoke_subagent`:
- For **analysis, architecture, planning, or research** tasks: launch parallel `research` or `self` subagents with distinct Role names (e.g., `Harness Probe: Invariant-1`, `Harness Probe: Domain-1`).
- For **code modification** tasks: use `Workspace: "branch"` (or read-only prototype probes first) so probes never overwrite each other's files.
- Give every probe a self-contained prompt containing:
  1. Its specific candidate harness edits (explicitly labeled across the 8 dimensions).
  2. The exact user task and observable acceptance criteria.
  3. A requirement to return both its deliverable **and** a brief execution trace (assumptions made, tools/checks run, and unresolved risks).

Wait reactively for all probes to complete (do not poll).

### 2.4 Compose (`Harness Composer` via Behavioral Contrasts)
Evaluate probes side-by-side **without needing ground truth** by constructing a concise **Behavioral Contrast Matrix**:
- Where did Probe A catch an edge case, constraint, or verification step that Probe B missed?
- Where did Probe B produce cleaner structure, better domain accuracy, or fewer failure modes than Probe A?
- Which harness edits caused those observable differences?

Synthesize the **Composed Harness** by merging only the winning mechanisms, then produce (or execute) the final refined deliverable and verify it concretely (tests, builds, lint, or rubric checks).

*(In `sequential` mode with `k > 1`, feed the Composed Harness and Behavioral Contrast Matrix as the new baseline for the next round.)*

---

## Step 3: Harnessing-Level Recursion (`Experience Reflector`)

After delivering and verifying the solution, reflect briefly:
1. **Filter for Evidence:** Only record a lesson if a concrete **behavioral contrast** proved that a specific harness change improved the outcome. Never save vague platitudes ("be careful", "double check").
2. **Persist to `Obi-Vault` (Obsidian):**
   - **New Lesson:** Copy the structure from `~/Downloads/Obi-Vault/memory/lessons/_template.md` into `~/Downloads/Obi-Vault/memory/lessons/<kebab-slug>.md`, link it in `memory/lessons/_index.md`.
   - **Adopted Harness (when reusable across future tasks):** Save using `~/Downloads/Obi-Vault/memory/harnesses/_template.md` into `~/Downloads/Obi-Vault/memory/harnesses/<domain>-<slug>.md`, link it in `memory/harnesses/_index.md`.
3. **Privacy Check:** Remember `Obi-Vault` is a **public** GitHub repo. Strip any project secrets, private client names, tokens, or hardcoded usernames before writing to `memory/`.
4. **Sync Offer:** Let the user know what was captured in `Obi-Vault`, and run `scripts/sync.ps1` (via the `sync-vault` skill) if they want it pushed to GitHub immediately.
