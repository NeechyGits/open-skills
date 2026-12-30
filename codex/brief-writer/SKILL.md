---
name: brief-writer
description: Turn a plan into a compact, safe brief for an unattended Codex run with codex exec (one screen, one chunk). Use when asked to write, tighten or hand off a brief.
---
# Brief writer
One short imperative brief (one screen, one fenced block) sized to ONE focused chunk, so the call ends before context bloats. Optional config.local.yml next to this file (default_skills, protected, evidence_root, ready_prefix); no secrets in briefs.
Name:
1. Title: project, round "n of max" (max_rounds default 2), date, slot (light/heavy).
2. Reads: only lessons/DIGEST.md (+ app file) and the previous short handoff. NEVER "read LESSONS.md" or big docs; give grep -n targets instead.
3. Working dir and the only writable paths.
4. Protected: other repos, dirty trees, ports, live services, real data, older evidence.
5. Git: local commits only, never push/remote/reset.
6. Tests: compile first; focused tests per change, one full pass at the end; each once, max 2 attempts; pipe output through tail -40 or an error grep; list what wasn't run.
7. Goal: numbered tasks, each with "done when".
8. Evidence: new per-round folder; screenshots only for the S/M/L check.
9. Close-out: READY-FOR-REVIEW-<round>.md (changes, tests pass/fail/not run, evidence, commit, questions) plus a handoff note under 2 KB for the next fresh run; run-reviewer reviews it.
10. Hard limits: no network, installs, spending, posting or signing unless the plan says so.
Keep the plan's intent; don't widen scope; if risky action is unclear, write "do not; flag in READY". Ask only if a missing fact blocks a safe brief. REDO briefs from run-reviewer use this format with only the redo items.
Autonomy: autonomy.brief-writer else default; missing = ask; act = fill standard lines and say which. Never push, delete, send, spend or publish unasked.
