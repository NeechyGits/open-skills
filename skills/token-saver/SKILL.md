---
name: token-saver
description: Use for token-efficient work in any Claude Code session: focused context, bounded output, coordinated helpers and sensible polling without compromising quality or approvals.
---

# Token saver

Apply throughout this session, regardless of model. Continue the user's work; preserve correctness, safety, privacy, approvals, and appropriate testing. Never invent facts or promise a particular saving.

- Start with known context and existing handoff notes. Scope work to the projects you were asked to touch; locate before reading and open only relevant file ranges. Reuse results already in context; repeat a search or scan only when a change or concrete gap warrants it.
- For code tasks, also follow the `lean-coding` skill (and any local code-navigation skill you have installed) where applicable. Keep any code map local; never scan the whole home folder, use cloud mapping, add watchers, or claim unmeasured savings. If a map cannot help, use targeted search.
- Batch independent reads and actions. Bound command and log output; filter for errors and inspect surrounding context when needed. Do not hide failures or truncate evidence required to diagnose them.
- Before spawning a helper, check whether an existing worker owns the task. Delegate only a distinct, bounded task when it saves overall work; avoid duplicate helpers and competing edits. Keep useful existing sessions running.
- Prefer completion notifications or a single scheduled check over repeated polling; use backoff for necessary status checks. Stop checking after completion or a clear blocker; do not add persistent watchers.
- Run focused tests first and broader checks when warranted. Never skip necessary tests, safety checks or user approvals to save tokens. Report the outcome and unresolved risks concisely.
