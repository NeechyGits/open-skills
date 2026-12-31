# Open Skills v1.5.0

Three new local safety skills, bringing Open Skills to nineteen skills:

- **skill-clash-guard** detects conflicts between skills and plugins, including overlaps with existing skills in the pack, and offers fixes that need your approval.
- **skill-safety-gate** checks skills, plugins, MCP servers, hooks and extensions before enabling them and returns Safe, Caution or Block.
- **untrusted-input-limits** adds guidance and helpers for safe archives, downloads, parsers, images and processes, and local servers.

For Claude Code, Cursor and Codex, with macOS, Windows, Linux, universal, individual and no-installer-script packs. Installers preserve existing skills in backups.

---

# Open Skills v1.4.0

Sixteen skills for lean, careful coding sessions, for Claude Code and Cursor,
plus the same sixteen adapted for OpenAI Codex. Free to use under the MIT
licence. Made by Neech Media.

## New in v1.4.0

- **Codex versions of all sixteen skills**, in the `codex/` folder.
  `codex-token-budget` replaces `claude-token-budget`. Claude-specific paths,
  commands and token advice are replaced with Codex equivalents: `codex exec`
  instead of `claude -p`, `AGENTS.md` instead of `CLAUDE.md`,
  `tool_output_token_limit` for long tool output, and
  `model_auto_compact_token_limit` for automatic compaction.
- **Codex packs** for each system: `codex-skills-macos.zip`,
  `codex-skills-windows.zip`, `codex-skills-linux.zip`, the script-free
  `codex-skills-no-scripts.zip`, and `codex-skills-all.zip` with every installer.
  They install into `~/.agents/skills`, the user-level folder in OpenAI's docs.
- **Where the Codex skills work:** Codex CLI, the Codex IDE extension and the
  ChatGPT desktop app. ChatGPT on the web and mobile only uses skills that come
  inside a plugin, so these folders are not for ChatGPT web.
- The Claude Code and Cursor packs are the same as in v1.3.0 and are attached
  again so this release is complete on its own.

## Install

- **Claude Code or Cursor:** download `open-skills-macos.zip`,
  `open-skills-windows.zip` or `open-skills-linux.zip`, unzip, and run the
  installer for your system (`Install.command`, `Install.cmd` or `sh install.sh`).
- **Codex:** download `codex-skills-macos.zip`, `codex-skills-windows.zip` or
  `codex-skills-linux.zip` and do the same. The skills go into `~/.agents/skills`.
- **No scripts:** use `open-skills-no-scripts.zip` or
  `codex-skills-no-scripts.zip` and copy the folders by hand as `INSTALL.txt`
  describes.

## Release assets

- Claude Code / Cursor: `open-skills-macos.zip`, `open-skills-windows.zip`,
  `open-skills-linux.zip`, `open-skills-no-scripts.zip`, `open-skills-all.zip`,
  and one zip per skill (sixteen).
- Codex: `codex-skills-macos.zip`, `codex-skills-windows.zip`,
  `codex-skills-linux.zip`, `codex-skills-no-scripts.zip`, `codex-skills-all.zip`.

Older releases stay available unchanged.

Made by Neech Media. MIT licence.

# Open Skills v1.3.0

Sixteen [Claude Code](https://claude.com/claude-code) skills for lean, careful
coding sessions, now with separate packs for macOS, Windows and Linux. Each
skill is a small folder of plain-text instructions. Free to use under the MIT
licence. Made by Neech Media.

## New in v1.3.0

- **Packs for each system.** `open-skills-macos.zip`, `open-skills-windows.zip`
  and `open-skills-linux.zip` each hold all sixteen skills and the installer for
  that system.
  - macOS: double-click `Install.command`, or run `sh install.sh`.
  - Windows: double-click `Install.cmd` (new), or run `install.ps1` in
    PowerShell. Text files in the Windows pack use Windows line endings.
  - Linux: run `sh install.sh`.
- **Script-free pack.** `open-skills-no-scripts.zip` holds all sixteen skills
  with no installer scripts, for email services that block scripts. Its
  `INSTALL.txt` shows how to copy the skill folders by hand on each system.
- **All sixteen skills in the downloads.** `claude-token-budget` and `code-map`
  were only in the repo before; every pack now includes them.
- **Token-saving updates from 29 December 2026.** Sessions work through several
  items before a clean restart near about 90k context, and auto-compact is only
  a backup above that point. Adds hard limits on long command output and file
  reads, and moves finished to-do items to an archive file
  (`claude-token-budget`, `token-saver`). `lean-coding` checks the code map
  first when it does not know where the code is.
- **Windows and Linux support in skills.** `code-map` now handles Windows paths
  and no longer describes itself as Mac only; on Windows use `python` or
  `py -3` if `python3` is not found. `keyboard-in-use-sign` is marked macOS
  only, because it needs the Mac Keyboard Sign app; on Windows and Linux it is
  skipped.
- The Windows installer finds your home folder reliably, accepts `~` in a
  chosen folder path, and lists skills in alphabetical order.
- `open-skills-all.zip` and the sixteen single-skill zips are refreshed and
  include the installers for all three systems.

## The skills

- `token-saver`: session-wide habits for spending fewer tokens without skipping tests or approvals.
- `lean-coding`: find before you read, small edits, focused tests, short summaries, and a guard against removing features by accident.
- `lessons`: a tiny local lessons loop; read only the short digest at the start of a run, append 1-3 dated lessons to the inbox at the end.
- `brief-writer`: turns a plan into a compact, safe brief for an unattended run.
- `run-reviewer`: a cheap KEEP or REDO review of a finished run.
- `no-loop-testing`: each test once, at most 2 attempts on a failure, flaky tests logged.
- `before-after-shots`: matching before/after screenshots of a UI change, with captions.
- `social-launch-kit`: draft launch posts from a round's evidence and README. Drafts only; it never posts.
- `keyboard-in-use-sign`: shows an on-screen KEYBOARD IN USE sign, with a short what and why, before real keyboard or mouse automation, and takes it down after. macOS only.
- `token-lean-overseer`: for the session that directs long runs or background work; targeted reads, compact briefs, one message per milestone, no duplicate polling.
- `fine-print`: a risk review, starting with an infringement and look-alike scan. Not legal advice.
- `business-advanced`: plain-English small-business basics, then companies, cash flow, pricing, grants and hiring. Not financial or tax advice.
- `build-naming`: keeps the current build under a clean name, files older standalone copies with date and version, and records a local registry so agents open the right copy. Never deletes.
- `pre-publish-gate`: mandatory check before anything is published publicly; scans for secrets, personal data, ethical, legal and reputational risks, and confirms published files match the latest source.
- `claude-token-budget`: token budget rules for every project and every `claude -p` runner.
- `code-map`: a local, code-only map of the current repo, to find the few files and line ranges a task needs before reading code.

## Install

Download the pack for your system from this release's assets.

- **Mac:** unzip `open-skills-macos.zip`, then double-click `Install.command`.
- **Windows:** unzip `open-skills-windows.zip`, then double-click `Install.cmd`,
  or run `powershell -ExecutionPolicy Bypass -File install.ps1`.
- **Linux:** unzip `open-skills-linux.zip`, then run `sh install.sh`, or
  `sh install.sh --yes` to install everything with no questions.
- **No scripts:** unzip `open-skills-no-scripts.zip` and copy the skill folders
  into `~/.claude/skills` as `INSTALL.txt` describes.

## Release assets

- `open-skills-macos.zip`, `open-skills-windows.zip`, `open-skills-linux.zip`
- `open-skills-no-scripts.zip` (no installer scripts)
- `open-skills-all.zip` (all installers)
- one zip per skill: `before-after-shots.zip`, `brief-writer.zip`, `build-naming.zip`,
  `business-advanced.zip`, `claude-token-budget.zip`, `code-map.zip`, `fine-print.zip`,
  `keyboard-in-use-sign.zip`, `lean-coding.zip`, `lessons.zip`, `no-loop-testing.zip`,
  `pre-publish-gate.zip`, `run-reviewer.zip`, `social-launch-kit.zip`,
  `token-lean-overseer.zip`, `token-saver.zip`

Older releases stay available unchanged.

Made by Neech Media. MIT licence.

# Unreleased on main (22 December 2026)

`main` now has sixteen skills. `claude-token-budget` (token budget rules for
every project and every `claude -p` runner) and `code-map` (a local, code-only
map that finds the few files and line ranges a task needs) were added. The
v1.2.0 release below and its download zips are unchanged and hold fourteen
skills; install the two new ones from a copy of this repo.

# Open Skills v1.2.0

Fourteen [Claude Code](https://claude.com/claude-code) skills for lean, careful
coding sessions. Each skill is a small folder of plain-text instructions. Free
to use under the MIT licence.

## The skills

- `token-saver`: session-wide habits for spending fewer tokens without skipping tests or approvals.
- `lean-coding`: find before you read, small edits, focused tests, short summaries, and a guard against removing features by accident.
- `lessons`: a tiny local lessons loop; read only the short digest at the start of a run, append 1-3 dated lessons to the inbox at the end.
- `brief-writer`: turns a plan into a compact, safe brief for an unattended run.
- `run-reviewer`: a cheap KEEP or REDO review of a finished run.
- `no-loop-testing`: each test once, at most 2 attempts on a failure, flaky tests logged.
- `before-after-shots`: matching before/after screenshots of a UI change, with captions.
- `social-launch-kit`: draft launch posts from a round's evidence and README. Drafts only; it never posts.
- `keyboard-in-use-sign`: shows an on-screen KEYBOARD IN USE sign, with a short what and why, before real keyboard or mouse automation, and takes it down after.
- `token-lean-overseer`: for the session that directs long runs or background work; targeted reads, compact briefs, one message per milestone, no duplicate polling.
- `fine-print` (new): a risk review, starting with an infringement and look-alike scan. Not legal advice.
- `business-advanced` (new): plain-English small-business basics, then companies, cash flow, pricing, grants and hiring. Not financial or tax advice.
- `build-naming` (added to this pack): keeps the current build under a clean name, files older standalone copies with date and version, and records a local registry so agents open the right copy. Never deletes. Scans must recurse into company or group subfolders of the apps folder, not only the top level.
- `pre-publish-gate` (new): mandatory check before anything is published publicly; scans for secrets, personal data, ethical, legal and reputational risks, and confirms published files match the latest source. Logs every run; nothing is published unless every check passes.

## Updated in v1.2.0

- Nine skills (`brief-writer`, `build-naming`, `keyboard-in-use-sign`, `lean-coding`, `lessons`, `no-loop-testing`, `run-reviewer`, `token-lean-overseer`, `token-saver`) are now the shorter, token-trimmed versions, with the same rules and safety limits.
- `pre-publish-gate` added, bringing the pack to fourteen skills.

## New in v1.2

- **Autonomy dial**: `ask`, `suggest` or `act` per skill, in a shared `open-skills.local.yml`. No skill ever pushes, deletes, sends, spends or publishes on its own.
- **Hand-offs**: on a REDO, `run-reviewer` writes the follow-up brief, capped at 2 rounds.
- **Pre-publish gate**: `pre-publish-gate` (new) checks anything about to go public for secrets, personal data, ethics and legal risk, and freshness, and logs the result. Nothing is published unless every check passes.
- **Budget-aware token-saver**: reads less as your usage nears its limit. If it can't check your usage, it saves tokens the usual way. Your plan limit always applies.
- **Self-building launch kit**: `before-after-shots` hands its best pair to `social-launch-kit`, which drafts posts. Never posts.

Full details in `CHANGELOG.md`.

## Install

Download a zip from this release's assets. `open-skills-all.zip` holds all
fourteen skills and the shared example config; each skill also has its own zip (for example `token-saver.zip`).
Every zip includes its own installer.

- **Mac:** unzip, then double-click `Install.command` and answer the two
  questions (press Return for the defaults).
- **Mac or Linux, in a terminal:** in the unzipped folder, run
  `sh install.sh`, or `sh install.sh --yes` to install everything with no
  questions.
- **Windows:** unzip, then right-click `install.ps1` and choose **Run with
  PowerShell**, or run `powershell -ExecutionPolicy Bypass -File install.ps1`.

The installer copies the skills into `~/.claude/skills` (or
`~/.cursor/skills`, or a folder you pick). It needs no admin rights and no
network. It is safe to run again: a skill that is already installed is moved
to `~/.claude/skills-backups` first, never deleted, and your
`config.local.yml` is carried over.

### If macOS blocks the installer

The installer is not signed, so Gatekeeper may stop it the first time.
Right-click `Install.command`, choose **Open**, then **Open** again. On newer
macOS, if there is no Open button, go to System Settings > Privacy & Security
and click **Open Anyway**, or use the terminal line above.

## Not included

`keyboard-in-use-sign` needs the Keyboard Sign app, which is a separate
project and is not part of this release. This pack ships only the skill
(instructions and an example config), not the app binary. You need the app's
`kbsign` command on your PATH, or set `kbsign_bin` in the skill's
`config.local.yml`.

## Release assets

Attach these to the v1.2.0 GitHub release (they are not in the repo files):

- `open-skills-all.zip` (all fourteen skills, installer and example config)
- one zip per skill: `before-after-shots.zip`, `brief-writer.zip`, `build-naming.zip`,
  `business-advanced.zip`, `fine-print.zip`, `keyboard-in-use-sign.zip`,
  `lean-coding.zip`, `lessons.zip`, `no-loop-testing.zip`, `run-reviewer.zip`,
  `pre-publish-gate.zip`, `social-launch-kit.zip`, `token-lean-overseer.zip`, `token-saver.zip`

Made by Neech Media. MIT licence.
