---
tags:
  - lesson
  - harness2
  - prompting
  - cache
domain: workflows
confidence: medium
created: 2026-12-06
updated: 2026-12-06
---

# Master Prompt Rewrite Gate & Prompt Cache Session Discipline

Back to [[memory/lessons/_index|Experience Lessons]]

## Context
Operating AI coding agents (Claude Code / Antigravity) across long coding sessions where rough one-line prompts produce generic first-pass results and idle gaps between turns quietly trigger expensive full-context re-reads.

## Behavioral Contrast (Evidence)
- **Baseline / Candidate A (Inferior):** Sending short, unrefined drafts directly into execution (e.g. "add a pricing section with three plans") yields generic boilerplate ("three boxes with prices") that requires multiple corrective follow-ups. In parallel, leaving long chats idle past the prompt cache TTL forces the model to re-read the entire context window on the next turn, burning 5h/7d quota rapidly.
- **Refined / Candidate B (Superior):** Combining three lightweight habits/tools solves both problems with zero extra monitoring cost:
  1. **Master Prompt Rewrite Gate:** Rewrite rough drafts into a stronger, context-grounded prompt and review it before execution (implemented as the `master-prompt` plugin in `Obi-Vault`).
  2. **Zero-Model-Call Telemetry:** Monitor context window fill, 5h/7d quota runway, and prompt cache TTL using passive local telemetry (`antigravity-context-monitor`) without making extra model calls.
  3. **Cache-Warm Batching:** Work in focused bursts while the prompt cache is warm. If a long session has gone cold (cache expired), run `/compact` or start a fresh focused thread instead of paying for a full cold re-read.

## Reusable Rule
- For non-trivial tasks, run rough ideas through `master-prompt` (or `/plan` / `harness2`) and review the upgraded prompt before execution.
- Keep session telemetry strictly passive (no model calls for monitoring).
- Batch follow-up turns while the prompt cache is warm; when returning to a long conversation after the cache has gone cold, compact (`/compact`) or open a fresh session with a concise handoff.

## Related
- [[Home]]
- [[memory/harnesses/_index|Adopted Harnesses]]
