---
name: lean-coding
description: use for all coding sessions to cut wasted tokens without lowering quality. Apply whenever reading, searching, editing, testing or committing code.
---

# Lean coding

Spend tokens on the work, not on overhead. Cut waste in how you find,
read, run and report. Never cut the quality of what you ship.

Pairs with `token-saver`, which covers session context, output budgets, helpers
and polling. This skill covers finding, reading, editing and testing code.

## Find before you read
- Locate code with rg/grep and glob first, then read only the relevant line ranges.
- If you have a code-navigation or code-map skill installed, use it for navigation.
  This skill covers general token hygiene and does not replace or duplicate it.
- Never cat or dump whole large files. Read the region you need, widen only if required.
- Do not re-read files already in context. Do not repeat a search you already ran.

## Edit small
- Prefer small, targeted edits over full-file rewrites.
- Change only what the task needs; leave unrelated code as it is.

## Test smart
- Run the focused tests for the change first.
- Run the full suite once at the end, before calling the work done.
- Do not dump long test output. Filter to failures and their key lines.
- On failure, read the failing assertion and stack, not the whole log.

## Never cut
- Design thinking: understand the problem and choose the right approach.
- UX polish: clear wording, sensible states, no rough edges.
- Accessibility: labels, contrast, keyboard and screen reader support.
- Edge cases: empty, error, large, slow and unexpected inputs.
- Real tests and verification: run them and report results honestly.
- Existing features: keep them working (see Feature guard).
- Careful commit messages: say what changed and why.

## Feature guard
- Never remove, hide or disable an existing feature, screen, setting or
  behaviour unless the instruction explicitly names it.
- If wording is ambiguous ("clean up", "simplify", "declutter", "make it less
  busy"), keep the feature and take the non-destructive reading: reorganise or
  restyle. Tuck it behind a menu only if clearly asked.
- Flag any such ambiguity as a question in the final summary.
- Lean token use never justifies deleting code paths or tests.

## When they conflict
- Quality wins over token use, every time.
- Spend the tokens you save on finishing touches, not on more chatter.

## Autonomy (optional)
Read `autonomy.lean-coding` (else `autonomy.default`) from `open-skills.local.yml` in
your skills folder; an `autonomy:` key in this folder's `config.local.yml` wins.
Missing means `ask`.
- `ask`: do the task, and ask before anything extra.
- `suggest`: do the task, and list small extra fixes in the summary without making them.
- `act`: also fix small, in-scope slips you find (a typo, a stale import, a dead link) and list each one.
- At every level: never push, delete, send, spend, publish or skip an approval on
  your own. Those always ask.
