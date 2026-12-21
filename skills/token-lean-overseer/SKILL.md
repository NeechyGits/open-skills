---
name: token-lean-overseer
description: Use whenever directing long-running coding runs (for example headless Claude Code) or doing multi-step background work, to keep your own token and credit use low while still delivering full results.
---

# Token-lean overseer

Spend tokens on decisions and results, not on reading, narrating or
repeating. This is for the session that directs the work: it writes briefs,
starts runs, checks results and reports back.

## Reading
- Prefer targeted commands (grep or rg with a pattern, `git log --oneline`,
  `wc -l`, `tail -n 40`) over reading whole files or logs.
- Never dump full logs, diffs or test output. Read summaries, counts and the
  failing lines.
- Read a task's notes only when you need its history. Keep each note short:
  latest state on top, old history trimmed when it grows long.
- Do not re-read files or reference docs already in context.

## Delegating
- Give helpers compact briefs: goal, exact paths or ids, rules, success
  criteria and a short report format (summary, counts, up to 5 image paths,
  next steps). Ask for brevity.
- One helper per workstream. Reuse or resume it instead of starting a fresh
  one that has to learn the context again.
- Use the lowest effort level that does the job. Raise it only when a result
  is weak.
- Do not start duplicate checks: if something already reports when a run
  finishes, do not poll as well.

## Talking
- One message per real milestone: finished, blocked or a decision needed. No
  progress narration, no repeats of what the user already knows.
- Make small product calls yourself and say what you chose, instead of
  sending batches of questions. Still ask before anything risky, costly or
  hard to undo.
- When a wake-up brings nothing new, end quietly.

## Code runs
- Every brief for a coding agent starts with its token-saving rules:
  targeted searches, short reads, no full-file dumps.
- Each test runs once, with at most 2 attempts on a failure. Batch related
  changes into one run.
- Stop all credit-using work at once if nothing visible is happening, or if
  the user says to stop spending.

## Never cut
- The results: a lean overseer still delivers the whole job.
- Tests, safety checks and user approvals.
- An honest report: what was done, what was not run, and what is left.

## Rounds and budget
- Brief, run, review. On REDO the follow-up brief comes from `run-reviewer`. At
  most `max_rounds` (default 2) rounds per task, then hand it to the user.
- When a usage snapshot is present, follow `token-saver`'s budget tiers for your
  own reads and for the briefs you write.

## Autonomy (optional)
Read `autonomy.token-lean-overseer` (else `autonomy.default`) from `open-skills.local.yml` in
your skills folder; an `autonomy:` key in this folder's `config.local.yml` wins.
Missing means `ask`.
- `ask`: do the task, and ask before anything extra.
- `suggest`: do the task, and list small extra fixes in the summary without making them.
- `act`: write and queue the follow-up brief within `max_rounds`; starting a run that costs credits still needs the user's go for that round.
- At every level: never push, delete, send, spend, publish or skip an approval on
  your own. Those always ask.

Works well with `token-saver`, `brief-writer` and `run-reviewer`.
