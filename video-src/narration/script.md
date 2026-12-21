# Open Skills explainer narration

Voice: Lily — Velvety Actress (`pFZP5JQG7iQjIQuC4Bku`), model `eleven_v3`.
Narration audio was generated on a paid ElevenLabs Creator plan (commercial licence included).
Spoken as written. One take per section, consistent settings.

Total characters: 2688 (spoken). This install recut used 350 credits (349.97 billed). Remaining credits unknown (`account_get_usage` needs `user_read`).
Total duration (ffprobe, concatenated): 3:44.15 (224.15s).
The previous long install take is saved as `install-long.mp3` (48.43s).

## 01-intro — Intro

- Characters: 134
- Duration: 12.36s (12.36s)
- File: `01-intro.mp3`

Open Skills, by Neech Media. Twelve free skills for AI coding agents like Claude Code and Cursor, now with five upgrades.

## 02-what-a-skill-is — What a skill is

- Characters: 213
- Duration: 16.59s (16.59s)
- File: `02-what-a-skill-is.mp3`

A skill is a folder with a Skill M D file of plain markdown. The agent loads it when the work matches its description, or by name, like slash lean-coding. Install only copies folders; nothing runs at install time.

## 03-token-saver — Token saver

- Characters: 170
- Duration: 13.40s (13.40s)
- File: `03-token-saver.mp3`

Token saver applies throughout a session: focused context, bounded logs, no overlapping helpers, and one check over repeated polling, without skipping tests or approvals.

## 04-lean-coding — Lean coding

- Characters: 176
- Duration: 15.65s (15.65s)
- File: `04-lean-coding.mp3`

Lean coding: search first, then read only the line ranges you need. Small edits, focused tests, and a feature guard so clean-up never removes an existing behaviour by accident.

## 05-lessons — Lessons

- Characters: 195
- Duration: 16.20s (16.20s)
- File: `05-lessons.mp3`

Lessons keeps a local dated file in your home .claude folder. The agent reads only General and this repository first, then appends one to five bullets. Never committed, never filled with secrets.

## 06-brief-writer — Brief writer

- Characters: 191
- Duration: 17.24s (17.24s)
- File: `06-brief-writer.mp3`

Brief writer writes a one-screen brief: skills to load, a do-not-touch list, local commits only, each test once with at most two retries, a fresh evidence folder, and a Ready-for-review file.

## 07-run-reviewer — Run reviewer

- Characters: 176
- Duration: 14.84s (14.84s)
- File: `07-run-reviewer.mp3`

Run reviewer reads only the Ready file, git diff dash-dash stat, and the named screenshots, then gives Keep or Redo, three bullets, and leftovers. No re-running tests or edits.

## 08-no-loop-testing — No-loop testing

- Characters: 188
- Duration: 16.59s (16.59s)
- File: `08-no-loop-testing.mp3`

No-loop testing runs each test once. On failure, at most two attempts, then it records the result and moves on. A second-try pass with no code change goes into Flaky M D, not a clean pass.

## 09-before-after-shots — Before-after shots

- Characters: 185
- Duration: 15.15s (15.15s)
- File: `09-before-after-shots.mp3`

Before-after shots take matching screenshots at the same size, theme, and state, and keep the best two or three pairs with captions. No logs, secrets, or real customer data in an image.

## 10-social-launch-kit — Social launch kit

- Characters: 191
- Duration: 17.01s (17.01s)
- File: `10-social-launch-kit.mp3`

Social launch kit drafts posts from the evidence and the README: brand, personal, and a partner note, with a hook, a call to action, and a link placeholder. Drafts only. Never posts or sends.

## 11-keyboard-in-use-sign — Keyboard in use sign

- Characters: 234
- Duration: 19.33s (19.33s)
- File: `11-keyboard-in-use-sign.mp3`

Keyboard in use sign shows a notice before real keyboard or mouse automation, then takes it down. A flag file holds it, so it costs no tokens while up. The pack ships the skill, not the app; you need the k b sign command on your path.

## 12-token-lean-overseer — Token-lean overseer

- Characters: 207
- Duration: 15.23s (15.23s)
- File: `12-token-lean-overseer.mp3`

Token-lean overseer is for the session directing long runs: targeted reads, compact briefs, one message per milestone, no duplicate polling, and a stop to credit-using work when nothing visible is happening.

## 20-install — Install

- Characters: 350 (spoken)
- Duration: 26.59s
- File: `13-install.mp3`
- Previous take: `install-long.mp3` (48.43s)

To install, grab a zip from the release, run the installer, and it copies the skills into your Claude or Cursor skills folder. Anything already there is backed up first, never deleted, and your local config is kept. It needs no admin rights and no network. You can also copy the folders by hand. Then, in a new session, type slash and the skill name.

ON SCREEN (for the slides; not spoken):

- Download `open-skills-all.zip` from the GitHub release (or a single-skill zip). Every pack includes its own installer.
- Mac: double-click `Install.command`. Windows: run `install.ps1`. Terminal: `sh install.sh`, or `sh install.sh --yes` to copy everything into `~/.claude/skills` with no questions.
- Destination: `~/.claude/skills` (default), `~/.cursor/skills`, both, or a folder you pick.
- If a skill is already there, it is moved to `~/.claude/skills-backups/<name>.bak-<date-time>` (or `<skills-folder>-backups/…`), never deleted. Any `config.local.yml` is carried over.
- You can also copy skill folders by hand into `~/.claude/skills/` or a project's `.claude/skills/`.

## 21-outro — Outro

- Characters: 78
- Duration: 7.97s (7.97s)
- File: `14-outro.mp3`

Open Skills is free, under the MIT licence. Made in Australia, by Neech Media.

## 13-fine-print — Fine Print

- Characters: 120
- File: `13-ultimate-lawyer.mp3` (not re-recorded; Lily still says “Ultimate Lawyer”)

Ultimate Lawyer traces every asset to its licence and flags look-alikes before you sell. A risk check, not legal advice.

## 14-business-advanced — Business Advanced

- Characters: 104
- File: `14-business-advanced.mp3`

Business Advanced covers A B N, G S T, tax, pricing and hiring, in plain English, with official sources.

## 15-autonomy-dial — Autonomy dial (v1.2)

- Characters: 119
- File: `15-autonomy-dial.mp3`

New in one point two: an autonomy dial. Each skill can ask, suggest or act, and never pushes, deletes, sends or spends.

## 16-hand-offs — Hand-offs (v1.2)

- Characters: 119
- File: `16-hand-offs.mp3`

Skills hand off: brief writer, the run, then run reviewer. A fail writes its own follow-up brief, capped at two rounds.

## 17-self-improving — Self-improving (v1.2)

- Characters: 96
- File: `17-self-improving.mp3`

A lesson seen three times becomes a proposed rule for that skill, applied only when you say yes.

## 18-budget-aware — Budget-aware (v1.2)

- Characters: 71
- File: `18-budget-aware.m4a` (trimmed from the existing warm take; not re-recorded)

Token saver is now budget-aware: as you near your limit, it reads less.

The warm take originally continued "No usage data? It works as normal." That sounded as if you could keep using Claude after running out of usage. It was cut at the pause after "it reads less." The full take is in `narration/new-raw/18-budget-aware.mp3`. The film no longer mentions a missing usage file on screen; that detail is only in the README and the token-saver notes.

## 19-launch-kit — Self-building launch kit (v1.2)

- Characters: 103
- File: `19-launch-kit.mp3`

Before-after shots hands its best pair to social launch kit, which drafts the posts. Nothing is posted.

Note: the eight new lines (01-intro and 13 to 19) were generated with Lily (eleven_v3): 888 credits in total.
