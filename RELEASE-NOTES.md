# Open Skills v1.0.0

Nine [Claude Code](https://claude.com/claude-code) skills for lean, careful
coding sessions. Each skill is a small folder of plain-text instructions. Free
to use under the MIT licence.

## The skills

- `token-saver`: session-wide habits for spending fewer tokens without skipping tests or approvals.
- `lean-coding`: find before you read, small edits, focused tests, short summaries, and a guard against removing features by accident.
- `lessons`: a local, dated lessons file per repo; read it at the start of a run, add to it at the end.
- `brief-writer`: turns a plan into a compact, safe brief for an unattended run.
- `run-reviewer`: a cheap KEEP or REDO review of a finished run.
- `no-loop-testing`: each test once, at most 2 attempts on a failure, flaky tests logged.
- `before-after-shots`: matching before/after screenshots of a UI change, with captions.
- `social-launch-kit`: draft launch posts from a round's evidence and README. Drafts only; it never posts.
- `keyboard-in-use-sign`: shows an on-screen KEYBOARD IN USE sign, with a short what and why, before real keyboard or mouse automation, and takes it down after.

## Install

Download a zip from this release's assets. `open-skills-all.zip` holds all
nine skills; each skill also has its own zip (for example `token-saver.zip`).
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

Made by Neech Media. MIT licence.
