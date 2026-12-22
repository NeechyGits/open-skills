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
- Brief tells the run to read only the brief, DIGEST and a short rules file.
## Overseer
Briefs: one chunk, one screen. No polling. Check usage before batches. Keep a short local lessons digest and a small runner script as your reference.

On a network or API drop, follow the network-drop-resilience skill if you have it (wait, retry 3 times, keep working offline, never change code for it).
