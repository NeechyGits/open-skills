---
name: token-saver
description: Hard caps on context growth for any Codex run: bounded reads, trimmed build/test output, no re-reads, fresh sessions. Never lowers quality or approvals.
---
# Token saver
Context is re-read on every call, so a big read costs every later turn. Keep quality, tests, safety and approvals intact.
- Locate first: grep -n or glob, then a ranged read. No read of a file over ~200 lines in full. Never cat large files or logs.
- Never re-read a file already in context, or a file you just edited (the edit result is proof). Don't repeat a search.
- Build/test output: pipe through tail -40, or grep -E "error|fail|warning:" -m 30. Read the failing assertion, not the log.
- Run focused tests after each change; one full suite at the end of the round. Don't rerun the full suite after small edits.
- Screenshots only for the required S/M/L viewer-eye check. No terminal screenshots, no raw logs as images.
- Batch independent calls. Notes 1 line; summaries 5 lines.
- Subagents (Codex multi-agent) only for bulky searches, and none if one already owns the task. No polling; one scheduled check max.
- Long work: work through several items per session; near ~90k context, write a short handoff note file and restart fresh. Automatic compaction (model_auto_compact_token_limit in ~/.codex/config.toml) is only a backup, set above the restart point. Don't grow one session forever, and don't restart after every item.
- Long command output and file reads: keep a hard limit on tool output (tool_output_token_limit in ~/.codex/config.toml, or -c tool_output_token_limit=<n> for one run) so one big output can't fill the context; failures must stay visible.
- To-do lists: move finished [x] items to an archive file (never delete) and grep for the next open items.
- Lessons: read only lessons/DIGEST.md; see the lessons skill ($lessons).
- Budget: if a usage snapshot exists (usage_files in open-skills.local.yml, else ~/.neech-usage/*.json), 60-85% = ranges under 80 lines and no new helpers; over 85% = finish current task only. Never read credential files. Never skip tests or approvals.
Autonomy: autonomy.token-saver else default; missing = ask. Never push, delete, send, spend or publish unasked.
