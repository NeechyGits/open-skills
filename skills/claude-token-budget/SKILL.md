---
name: claude-token-budget
description: Token budget rules for every project and every claude -p runner: context caps, lessons kept local, trimmed output, empty MCP config, early auto-compact, fresh session per round.
---
# Claude token budget
Every call re-reads the whole context, so a big read or a growing session multiplies cost. Never lowers quality, tests, model, thinking or approvals.
## Every session
- grep -n then ranged reads (under ~200 lines); never cat big files or logs; never re-read a file in context or one you just edited.
- Build/test output: | tail -40 or grep -E "error|fail" -m 30. Focused tests per change; full suite once at the end.
- Screenshots only for required visual checks. No terminal screenshots.
- Lessons/notes live in local files read by grep or a small DIGEST (under 3 KB). Never auto-load a notes file over ~4 KB. Append lessons with echo >>, no read-back.
- Instruction files (CLAUDE.md, briefs, handovers): keep under ~4 KB; put detail in files read on demand.
## Headless runners (claude -p)
- Fresh session per round or chunk; hand off via a short file (under 2 KB). No --continue/--resume on a growing session.
- Pass --strict-mcp-config --mcp-config <path to an empty MCP config, e.g. empty-mcp.json containing {"mcpServers":{}}> unless the task needs MCP; your global Claude config may otherwise load large MCP servers (hundreds of tools) on every call.
- Set CLAUDE_AUTOCOMPACT_PCT_OVERRIDE=55 (verified present in claude 2.1.339 binary; CLAUDE_CODE_AUTO_COMPACT_WINDOW also exists, unverified behaviour).
- Long-running interactive sessions: work through several items per session, then restart fresh near a set context size (for example ~90k). Auto-compact is only a backup, so set it above that restart point (for example a 200k window x 72% = ~144k); compacting at or below the restart point makes sessions compact every few steps and re-read code.
- Hard limits on long output, set per session (launcher environment or --settings), not globally: BASH_MAX_OUTPUT_LENGTH and CLAUDE_CODE_FILE_READ_MAX_OUTPUT_TOKENS (both present in the claude binary), plus the bashOutputMaxChars setting for inline Bash output. Keep failures visible (pipefail with tail).
- To-do lists: move finished [x] items to a separate done/archive file (never delete), and find the next open items with grep instead of reading the whole list.
- Brief tells the run to read only the brief, DIGEST and a short rules file.
## Overseer
Briefs: one chunk, one screen. No polling. Check usage before batches. Keep a short local lessons digest and a small runner script as your reference.

On a network or API drop, follow the network-drop-resilience skill if you have it (wait, retry 3 times, keep working offline, never change code for it).
