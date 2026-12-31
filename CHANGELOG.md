# Changelog

## v1.5.0 (31 December 2026)

- Added skill-clash-guard, skill-safety-gate and untrusted-input-limits for Claude Code, Cursor and Codex.
- The clash guard includes a catalogue of the sixteen existing pack skills and their triggers.
- Updated all packs to nineteen skills.

## v1.4.0 (30 December 2026)

- Codex versions of all sixteen skills, in `codex/`. `codex-token-budget`
  replaces `claude-token-budget`; Claude-specific paths, commands and token
  settings are replaced with Codex equivalents.
- Codex packs for macOS, Windows and Linux, a script-free Codex pack, and a
  Codex pack with every installer. They install into `~/.agents/skills`.
- The Claude Code and Cursor packs from v1.3.0 are unchanged.

## v1.3.0 (30 December 2026)

- Separate packs for macOS, Windows and Linux, each with all sixteen skills and
  that system's installer; new `Install.cmd` for double-click install on Windows.
- Script-free pack `open-skills-no-scripts.zip` for email that blocks scripts.
- `claude-token-budget` and `code-map` now included in the download packs.
- Includes the 29 December 2026 token-saving updates to `claude-token-budget`,
  `token-saver` and `lean-coding`.
- `code-map` handles Windows paths and is no longer described as Mac only.
- `keyboard-in-use-sign` marked macOS only.
- Windows installer: reliable home folder, `~` in chosen paths, alphabetical list.

## Unreleased (29 December 2026)

Token-saving guidance aligned with long-running sessions:
- `claude-token-budget`, `token-saver`: sessions work through several items
  before a clean restart near ~90k context; auto-compact is only a backup, set
  above the restart point. Adds per-session hard limits on long command output
  and file reads, and moving finished to-do items to an archive file.
- `lean-coding`: query the code map first when the code location is unknown.

## Unreleased (22 December 2026)

Two token-saving skills added from the live Claude skills folder, bringing the
repo to sixteen skills. They are on `main` only; the v1.2.0 release zips still
hold the fourteen skills of that release.
- `claude-token-budget`: token budget rules for every project and every
  `claude -p` runner: context caps, lessons kept local, trimmed output, an empty
  MCP config, early auto-compact and a fresh session per round.
- `code-map`: a local, code-only map of the current repo, to find the few files
  and line ranges a task needs before reading code. Local only; falls back to
  normal search.
Both are worded for public use: local folder paths and personal references from
the private copies are replaced with general wording, and the rules are the same.

## v1.2.0 (December 2026)

Thirteen skills, and the original ten can now work together on their own.
- `build-naming`: keeps the current build under a clean name, files older
  standalone copies with date and version, and records a local current-builds
  registry so agents always open the right copy. Never deletes. When the
  registry is missing, scans must recurse into company or group subfolders
  of `current_apps_dir` (a top-level glob misses apps such as
  `~/Applications/Neech Media/Stick Parkour.app`). The explainer
  video still says twelve skills. This cut updates the budget-aware card and
  renames Ultimate Lawyer to Fine Print on screen; Lily still says “Ultimate
  Lawyer” in the existing take (not re-recorded). The teaser, banners and pack
  copy now say thirteen.

### New skills
- `fine-print` (renamed from `ultimate-lawyer`): a risk review that starts with an infringement
  scan (licences, copied assets, look-alikes, AI provenance), then privacy,
  terms, store rules, contracts and a pre-launch checklist. Not legal advice.
- `business-advanced`: the small-business jobs many people are never taught
  (ABN, GST, BAS, invoices, tax, fees, refunds), plus companies, cash flow,
  pricing, grants and hiring. Not financial or tax advice.

### Upgrades
- **Autonomy dial.** Set each skill to `ask`, `suggest` or `act` in a shared
  `open-skills.local.yml` (example: `install/open-skills.example.yml`) or in
  the skill's own `config.local.yml`. `act` fixes small things itself, but no
  skill ever pushes, deletes, sends, spends or publishes on its own.
- **Hand-offs.** `brief-writer` numbers its rounds; on a REDO, `run-reviewer`
  writes the follow-up brief itself, capped at `max_rounds` (default 2), so
  there are no loops.
- **Self-improving lessons.** A lesson seen 3 or more times becomes a proposed
  rule diff for that skill's `SKILL.md`, applied only when you say yes.
- **Budget-aware token-saver.** Reads a usage snapshot (`~/.neech-usage/*.json`,
  the AI Usage overlay's `calibration.json`, or a small documented JSON format
  any tool can write) and tightens reads as limits near. If it can't check your
  usage, it saves tokens the usual way. Your plan limit always applies.
- **Self-building launch kit.** `before-after-shots` writes a `handoff.md` with
  its best pair and the round summary, and `social-launch-kit` drafts posts from
  it. Drafts only; nothing is posted.
- `token-lean-overseer` follows the round cap and the budget tiers.

### Other
- `open-skills-all.zip` now packs all thirteen skills and the shared example config.
- New explainer video covering all twelve skills and the five upgrades (warmer, faster narration, the original Neech Media sting), with per-skill clips in `docs/clips/`, a 9:16 social cut, and the renderer source in `video-src/`.

## v1.0.0

The first ten skills: `token-saver`, `lean-coding`, `lessons`, `brief-writer`,
`run-reviewer`, `no-loop-testing`, `before-after-shots`, `social-launch-kit`,
`keyboard-in-use-sign` and `token-lean-overseer`.
