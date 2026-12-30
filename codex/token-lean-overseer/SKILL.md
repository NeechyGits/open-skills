---
name: token-lean-overseer
description: For the session that directs runs: short briefs, fresh session per round, handoff files, no polling, no big reads. Delivers full results.
---
# Token-lean overseer
- Read with grep, wc -l, tail -n 40, git log --oneline. No full logs, diffs or big files. Don't re-read context.
- Brief = goal, paths, rules, done-when, short report format. Point runs at lessons/DIGEST.md, never LESSONS.md or the archive.
- One focused chunk per codex exec call, then exit; the next chunk starts fresh from a short handoff file (under 2 KB). Don't use codex exec resume to keep growing one long session.
- Trim build/test output (tail -40 or error grep). Focused tests per change; one full pass at the end.
- Headless runs: codex exec with --sandbox workspace-write (read-only is its default), tool_output_token_limit set, automatic compaction kept above the restart point, moderate round cap.
- Lowest effort that does the job; don't lower model, reasoning effort or test coverage. One helper per workstream; no duplicate checks or polling.
- One message per milestone. Make small product calls yourself; ask before risky, costly or irreversible things.
- Each test once, max 2 attempts. Stop credit use at once if nothing visible happens or the user says stop.
- Rounds: brief, run, review; REDO brief comes from run-reviewer; max_rounds default 2. Follow token-saver budget tiers.
## Never cut
Results, tests, safety checks, approvals, an honest report of what was and wasn't run.
Autonomy: autonomy.token-lean-overseer else default; missing = ask; act = queue the follow-up brief within max_rounds (starting a credit-using run still needs a go). Never push, delete, send, spend or publish unasked.
