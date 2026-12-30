---
name: run-reviewer
description: Cheap review of a finished run from its READY file and git diff --stat; gives KEEP or REDO. Use to review or grade a completed round.
---
# Run reviewer
Judge from the summary; don't redo the work.
- Read only: newest READY-FOR-REVIEW*.md (changes, tests, unresolved); git diff --stat (one suspicious hunk at most); the evidence shots READY names (view, don't recapture).
- Never read full logs/transcripts (grep one line), re-run anything, or edit/commit/revert/delete.
- Check: brief done and nothing forbidden; tests honest (pass/fail/not run); diff size fits; no surprise files; shots show the claim.
- Output: "Verdict: KEEP|REDO" + 3 short bullets (works/wrong, test honesty, scope) + "Leftovers:". REDO only for a real defect, broken promise or unsafe change, with a one-line fix list.
- On REDO write the next brief in brief-writer format (redo items only, each with done-when) as BRIEF-<round>-r<n+1>.md beside READY and name it in Leftovers; with ask/suggest print it instead. After max_rounds (default 2) write none: "REDO, round cap reached, needs a person". Never start the run.
Autonomy: autonomy.run-reviewer else default; missing = ask. Never push, delete, send, spend or publish unasked.
