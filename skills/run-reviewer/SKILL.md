---
name: run-reviewer
description: Cheap review of a finished run. Reads only the READY file, git diff --stat and evidence screenshots, then gives a KEEP or REDO verdict. Use when asked to review, check or grade a completed round.
---

# Run reviewer

Judge a finished run from its summary, not by re-doing it. Keep it cheap.

## Read only
1. The run's `READY-FOR-REVIEW*.md` (newest one). Focus on changes,
   tests, unresolved items.
2. `git diff --stat` (or `git show --stat <hash>` if committed). Do not
   read the full diff unless one file looks wrong; then read only that hunk.
3. Evidence screenshots named in READY. Look at them; do not recapture.

## Never
- Read full logs, transcripts or test output. If READY cites a log, grep
  it for the one line you need.
- Re-run tests, builds or apps. Note "not verified" instead.
- Edit, commit, revert or delete anything.

## Check
- Did it do what the brief asked, and nothing it was told not to?
- Do the tests in READY say pass / fail / not run honestly?
- Does the diff size match the claimed change? Any surprise files?
- Do the shots show the claimed result?

## Output (short)
```
Verdict: KEEP | REDO
- <what works / what is wrong, with file or shot>
- <test honesty / risk>
- <scope: surprise files or missing tasks>
Leftovers: <unfinished items, open questions, next-round notes; or "none">
```
REDO only for a real defect, broken promise or unsafe change. Say what
the redo must fix in one line.

## On REDO: the follow-up brief
- Write the next brief in `brief-writer`'s format: the same protected list, git
  and test rules, and only the items the redo must fix, each with a "done when".
- Save it beside READY as `BRIEF-<round>-r<n+1>.md` and name it under
  Leftovers. With `ask` or `suggest`, print it instead of saving it.
- Cap: after round `max_rounds` (default 2), write no more briefs. Say
  "REDO, round cap reached, needs a person" and list what is still wrong.
- Never start the run yourself.

## Autonomy (optional)
Read `autonomy.run-reviewer` (else `autonomy.default`) from `open-skills.local.yml` in
your skills folder; an `autonomy:` key in this folder's `config.local.yml` wins.
Missing means `ask`.
- `ask`: do the task, and ask before anything extra.
- `suggest`: do the task, and list small extra fixes in the summary without making them.
- `act`: on REDO, save the follow-up brief yourself (see above).
- At every level: never push, delete, send, spend, publish or skip an approval on
  your own. Those always ask.
