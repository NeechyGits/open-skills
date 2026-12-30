---
name: code-map
description: Local, code-only Graphify map of the current repo, to find the few files and line ranges a task needs before reading code. Use at the start of code tasks in repos with more than a handful of source files. Local only, no AI or network; falls back to normal search.
---

# Code map (local Graphify, code-only)

Goal: read less code to find the right code. Build a small structural map of the repository once, query it for a task, then open only the smallest relevant regions. This is a navigation aid, not a source of truth: confirm everything against the files.

## When to use
- At the start of a code task in a local repository with more than ~10 source files, especially if you do not already know where the relevant code lives.
- Skip it for tiny repos, single-file edits where the path is already known, or non-code work.

## Rules (privacy and safety)
- Only map the repository the user is working in: the git top level of the current project, or a subfolder of it. Never map the home folder, a folder above it, system folders, or neighbouring projects. The script refuses these.
- Treat the repository as private. The map and its output stay on this computer (default `~/.cache/code-map/`, outside the repository). Never upload the graph or code to any service, hosted diagram tool, MCP/HTTP server, or model API.
- Use only the bundled script below. Do NOT run `graphify install`, `graphify claude install`, `graphify hook install`, `graphify watch`, `graphify add`, `graphify clone`, `graphify extract` without `--code-only`, `--mode deep`, `label`, or any backend/LLM option. Do not add hooks, watchers, services or settings.
- The map is curated: tests, fixtures, docs, state, vendor/build output, hidden, private and secret-looking files are left out on purpose. A file missing from the map is not proof it does not exist.
- Do not claim token or credit savings. The query output is small, but the files you then read still count. Say "estimate" for any size figure.

## Steps
1. Find Graphify: `$GRAPHIFY_BIN`, then `graphify` on `PATH`. If neither exists, check any local Graphify you already installed and pass it with `--graphify`. If none is available, say so in one line and continue with normal targeted search (`grep`/`rg`, reading small ranges). Never install Graphify yourself.
2. Build or refresh the map (about 5 seconds for ~50 files). Do this once per session, or again after large code changes:
   ```
   python3 ~/.claude/skills/code-map/scripts/codemap.py refresh --root "<repo root>" [--only <subfolder>] [--graphify <path>]
   ```
   It prints where it wrote `code-map.json`. If it refuses because the repository is too large, use `--only` on the subfolder the task is about. Use `--dry-run` first if you are unsure what it will include.
3. Query it with the task in plain words:
   ```
   python3 ~/.claude/skills/code-map/scripts/codemap.py query --map "<…/code-map.json>" "<the task>"
   ```
   On Windows, Python is often `python` or `py -3` instead of `python3`, and the script lives at `%USERPROFILE%\.claude\skills\code-map\scripts\codemap.py` (or under the project's `.claude\skills`).
   The output is pointers only: up to 8 files, each with symbols and `L<line>` locations. `[changed since map]` means the line numbers may have moved.
4. Open only those regions (for example, read 30–60 lines around each `L` location). Widen only when a concrete gap blocks the task. Verify any detail in the source before relying on it.
5. Tell the user in one short line that a local code map was used, and where it lives.

## Limits
- This covers local Claude Code sessions on this computer only (macOS, Linux or Windows). It cannot change Claude.ai web chats or remote/cloud sessions, which do not see this folder.
- Code-only extraction finds symbols and their extracted relationships (calls, imports, contains). It does not understand intent, and it misses dynamic dispatch, string-built names and code in languages Graphify does not parse.
