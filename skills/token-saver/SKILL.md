---
name: token-saver
description: Use for token-efficient work in any Claude Code session: focused context, bounded output, coordinated helpers and sensible polling without compromising quality or approvals.
---

# Token saver

Apply throughout this session, regardless of model. Continue the user's work; preserve correctness, safety, privacy, approvals, and appropriate testing. Never invent facts or promise a particular saving.

Pairs with `lean-coding`, which covers finding, reading, searching and editing code. This skill covers session context, output budgets, helpers and polling.

- Start with known context and existing handoff notes. Scope work to the projects you were asked to touch. Reuse results already in context; repeat a search or scan only when a change or concrete gap warrants it.
- For code work, follow `lean-coding`. Keep any code map local; never scan the whole home folder, use cloud mapping, add watchers, or claim unmeasured savings.
- Batch independent reads and actions. Bound command and log output; filter for errors and inspect surrounding context when needed. Do not hide failures or truncate evidence required to diagnose them.
- Before spawning a helper, check whether an existing worker owns the task. Delegate only a distinct, bounded task when it saves overall work; avoid duplicate helpers and competing edits. Keep useful existing sessions running.
- Prefer completion notifications or a single scheduled check over repeated polling; use backoff for necessary status checks. Stop checking after completion or a clear blocker; do not add persistent watchers.
- Run focused tests first and broader checks when warranted. Never skip necessary tests, safety checks or user approvals to save tokens. Keep progress notes to one short line and report the outcome and unresolved risks concisely; do not restate the plan, the diff or output the user can already see.

## Budget-aware (optional)
At the start, and again before a big step, check one usage snapshot if there is
one. It is a few hundred tokens. If it can't check your usage, it saves tokens
the usual way. Your plan limit always applies.
- Where: the paths in `usage_files` in `open-skills.local.yml`; else
  `~/.neech-usage/*.json`; else the AI Usage overlay's
  `~/Library/Application Support/AI Usage/calibration.json` (newest `points`
  entry per `window`, field `percent`; skip a window whose `windowEnd`
  has passed).
- Any tool can write the generic format, one small JSON file per AI:
  `{"name": "claude", "percent_used": 72, "resets_at": "2026-12-08T07:00:00+08:00"}`.
  Use the highest `percent_used` among files updated in the last 24 hours.
- Under 60% (`budget_tight_at`): normal.
- 60 to 85%: tight. Read ranges of 80 lines or fewer, start no new helpers, keep
  progress notes to one line and summaries to 5 lines.
- Over 85% (`budget_minimal_at`): minimal. Finish the current task only, skip
  exploratory reads and optional checks, and give the user the reset time before
  starting anything new.
- Never read credential, token or auth files to find usage. Never skip tests or
  approvals at any tier.

## Autonomy (optional)
Read `autonomy.token-saver` (else `autonomy.default`) from `open-skills.local.yml` in
your skills folder; an `autonomy:` key in this folder's `config.local.yml` wins.
Missing means `ask`.
- `ask`: do the task, and ask before anything extra.
- `suggest`: do the task, and list small extra fixes in the summary without making them.
- `act`: apply the budget tier below and trim your own reads and output without asking.
- At every level: never push, delete, send, spend, publish or skip an approval on
  your own. Those always ask.
