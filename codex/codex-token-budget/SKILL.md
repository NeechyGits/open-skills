---
name: codex-token-budget
description: Token budget rules for every project and every codex exec runner: context caps, lessons kept local, trimmed tool output, automatic compaction as a backup, fresh session per round. Use when setting up or running Codex sessions or runners.
---
# Codex token budget
Every call re-reads the whole context, so a big read or a growing session multiplies cost. Never lowers quality, tests, model, reasoning effort or approvals.
## Every session
- grep -n then ranged reads (under ~200 lines); never cat big files or logs; never re-read a file in context or one you just edited.
- Build/test output: | tail -40 or grep -E "error|fail" -m 30. Focused tests per change; full suite once at the end.
- Screenshots only for required visual checks. No terminal screenshots.
- Lessons/notes live in local files read by grep or a small DIGEST (under 3 KB). Never auto-load a notes file over ~4 KB. Append lessons with echo >>, no read-back.
- Instruction files (AGENTS.md, briefs, handovers): keep short, well under the project_doc_max_bytes limit (32 KiB by default); aim for under ~4 KB and put detail in files read on demand.
- Skills: Codex lists the available skill names at the start of every session (up to 2% of the context window). Keep skill descriptions concise. Don't change the user's Codex settings yourself.
## Headless runners (codex exec)
- Fresh session per round or chunk; hand off via a short file (under 2 KB). Don't use codex exec resume to keep growing one long session.
- codex exec runs read-only by default; use --sandbox workspace-write when the run must edit files. Use --ignore-user-config only for a controlled run that should not load ~/.codex/config.toml.
- Long-running sessions: work through several items per session, then start fresh near a set context size (for example ~90k). Automatic compaction is only a backup, so keep model_auto_compact_token_limit above that restart point (for example ~144k); compacting at or below the restart point makes sessions compact every few steps and re-read code.
- Hard limit on long tool output: tool_output_token_limit in ~/.codex/config.toml, or -c tool_output_token_limit=<n> for one run. Keep failures visible (pipefail with tail).
- To-do lists: move finished [x] items to a separate done/archive file (never delete), and find the next open items with grep instead of reading the whole list.
- Brief tells the run to read only the brief, DIGEST and a short rules file.
## Overseer
Briefs: one chunk, one screen. No polling. Check usage before batches. Keep a short local lessons digest and a small runner script as your reference.

On a network or API drop, follow the network-drop-resilience skill if you have it (wait, retry 3 times, keep working offline, never change code for it).
