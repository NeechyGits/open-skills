---
name: no-loop-testing
description: Run tests without retry loops. Each test once, at most 2 attempts on failure, flaky tests logged to FLAKY.md, short pass/fail summary. Use whenever running tests, gates or checks in a run.
---

# No-loop testing

Tests give information; they are not a slot machine. Run, record, move on.

## Rules
- Run each test (or suite) once. Pick the focused test first; run the
  full suite once only when the change warrants it.
- On failure: read the failing assertion first. If it points at your
  change, fix the cause, then run again. At most 2 attempts total per
  test, then stop and record it.
- Never edit a test, lower a threshold or skip a gate just to get green.
- A failure that passes on the 2nd attempt with no code change is flaky:
  log it, do not call it a pass without saying so.
- Bound output: keep only the summary and the failing lines.

## FLAKY.md
Append one line per flaky test in the repo root `FLAKY.md` (create if
missing):
```
- YYYY-MM-DD <test id> — attempt 1 fail (<short reason>), attempt 2 pass. <suspected cause or "unknown">
```

## Summary (for READY or the reply)
```
Tests: <n> pass, <n> fail, <n> flaky, <n> not run
- FAIL <test>: <one-line reason>
- NOT RUN <test>: <why>
```
Never imply a pass. If a full suite was not re-run after a fix, say so.

## Autonomy (optional)
Read `autonomy.no-loop-testing` (else `autonomy.default`) from `open-skills.local.yml` in
your skills folder; an `autonomy:` key in this folder's `config.local.yml` wins.
Missing means `ask`.
- `ask`: do the task, and ask before anything extra.
- `suggest`: do the task, and list small extra fixes in the summary without making them.
- `act`: log a flaky test to `FLAKY.md` and move on without asking.
- At every level: never push, delete, send, spend, publish or skip an approval on
  your own. Those always ask.
