---
name: brief-writer
description: Turn a plan into a compact, safe run brief for an unattended Claude Code run. Use when asked to write, tighten or hand off a brief, task card or run plan.
---

# Brief writer

Turn the plan into one short brief another session can follow without
asking questions. Aim for one screen. Imperative lines, no essays.

## Config (optional)
Read `config.local.yml` next to this file if it exists (copy
`config.example.yml`). Keys: `default_skills`, `protected`,
`evidence_root`, `ready_prefix`. Plan values win over config.
Never copy secrets, tokens or personal details into a brief.

## The brief must name
1. **Title line**: project, round name, date, slot (light/heavy).
2. **Skills to load**: e.g. `/token-saver`, `/lean-coding`, `/lessons`.
3. **Working dir** and the only paths the run may write.
4. **Protected / do-not-touch**: other repos, dirty trees, running
   processes or ports, live services, real user data, older evidence.
5. **Git**: local commits only, in this repo only. Never push, never add
   remotes, never reset or rewrite history.
6. **Tests**: run each test once; on failure at most 2 retries, then
   record it and move on. No loops. List what was not run and why.
7. **Goal**: numbered tasks, each with a clear "done when".
8. **Evidence folder**: a new per-round folder (e.g. `evidence/<round>/`);
   never overwrite older evidence.
9. **Close-out**: `READY-FOR-REVIEW-<round>.md` with changes, tests
   (pass / fail / not run), evidence paths, commit hash, open questions.
10. **Hard limits**: no network, installs, spending, posting or signing
    unless the plan says so explicitly.

## Rules
- Keep the plan's intent. Do not add features or widen scope.
- If the plan is unclear on a risky action, write "do not; flag in READY"
  rather than guessing.
- Ask only when a missing fact blocks a safe brief.
- Output the brief in one fenced block, ready to paste.

## Hand-off
- Title the brief `Round <n> of <max>` (`max_rounds` in `open-skills.local.yml`,
  default 2).
- The close-out line says: when READY is written, `run-reviewer` reviews it.
- A follow-up brief from `run-reviewer` uses this same format, with the next
  round number and only the redo items.

## Autonomy (optional)
Read `autonomy.brief-writer` (else `autonomy.default`) from `open-skills.local.yml` in
your skills folder; an `autonomy:` key in this folder's `config.local.yml` wins.
Missing means `ask`.
- `ask`: do the task, and ask before anything extra.
- `suggest`: do the task, and list small extra fixes in the summary without making them.
- `act`: fill missing standard lines (tests, git, close-out, round number) yourself and say which.
- At every level: never push, delete, send, spend, publish or skip an approval on
  your own. Those always ask.
