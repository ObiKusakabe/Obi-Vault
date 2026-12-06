---
name: master-prompt
description: >-
  Rewrite a rough draft prompt into a stronger, more ambitious, context-grounded prompt and
  present it for user review BEFORE executing the task. Use when the user prefixes a request
  with "master prompt", asks to rewrite/upgrade/sharpen a prompt, or wants to refine an idea
  before the agent starts building or editing.
---

# Master Prompt

Transform short, rough user drafts into sharp, ambitious, execution-ready prompts, and **always let the user review before running**.

## Core Rules

1. **Rewrite first, never execute immediately:** When this skill is triggered, do NOT edit project files, run migrations, or build the feature yet. Your only deliverable for this turn is the upgraded Master Prompt.
2. **Match the user's language:** Write the upgraded prompt in the same language as the user's draft (Indonesian or English), keeping technical terms natural.
3. **Keep it grounded, not bloated:** Make the prompt more ambitious and strategic, not longer for the sake of length. Every sentence must raise output quality, clarify intent, or prevent common failure modes.
4. **Optional light context check (read-only):** If the draft refers to the active workspace, you may inspect 1 to 2 lightweight files (such as `README.md`, `package.json`, or a specifically named file) to anchor the prompt in real project conventions. Never modify anything during the rewrite step.

## How to Upgrade a Draft Prompt

Turn the rough draft into a clear, structured prompt that covers:

1. **Real Goal (Outcome, not just surface output):** Reframe naive requests into what actually matters (e.g., instead of "add three pricing boxes", aim for "design a pricing section that clarifies plan differentiation, reduces decision friction, and matches existing brand positioning").
2. **Discovery Before Acting:** Instruct the agent to inspect existing code, copy, design tokens, or conventions first before writing new code or prose.
3. **Concrete Scope & Quality Bar:** Specify key user flows, responsive/edge-case handling, visual or architectural standards, and concrete details the draft left implicit.
4. **Constraints & Non-Goals:** State what to avoid (no unnecessary dependencies, no scope creep, no breaking existing behavior).
5. **Verification / Definition of Done:** Define how the agent should verify the result (tests, lint/build checks, visual inspection, or edge-case checks).

## Output Format

Present the response in three compact parts:

1. **Upgraded Master Prompt** inside a fenced `text` code block so the user can read, copy, or tweak it easily.
2. **What Changed (2-3 short bullets):** Briefly explain the key upgrades made from the rough draft.
3. **Review Gate:** End with a single short line asking whether to execute as-is (e.g., reply `gas` / `run`) or adjust any part first.
