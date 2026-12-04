# Open Skills

A small set of [Claude Code](https://claude.com/claude-code) skills for lean,
careful coding sessions. Free to use under the MIT licence (see `LICENSE`).

## Skills

| Skill | What it does |
| --- | --- |
| `token-saver` | Session-wide habits for spending fewer tokens: focused context, bounded output, coordinated helpers, sensible polling, without skipping tests or approvals. |
| `lean-coding` | Coding-specific token hygiene: find before you read, small edits, focused tests, short summaries, plus a "never cut" list and a feature guard so nothing gets removed by accident. |
| `lessons` | A local, dated lessons file per repo: read relevant lessons at the start of a run, append 1-5 new ones at the end, keep it small. |
| `brief-writer` | Turns a plan into a compact run brief: skills to load, do-not-touch list, local commits only, each test once (max 2 retries), READY file, evidence folder. |
| `run-reviewer` | Cheap review of a finished run from its READY file, `git diff --stat` and screenshots only: KEEP or REDO, three bullets, leftovers. |
| `no-loop-testing` | Each test once, at most 2 attempts on failure, flaky tests logged to `FLAKY.md`, short honest pass/fail summary. |
| `before-after-shots` | Matching before/after screenshots at the same sizes and states; best 2-3 pairs kept with captions; never logs or secrets in images. |
| `social-launch-kit` | Draft launch posts from a round's evidence and README: brand, personal and partner-note variants with hook, CTA, link placeholder and hashtags. Drafts only. |
| `keyboard-in-use-sign` | Shows an on-screen KEYBOARD IN USE sign, with a short what and why, before real keyboard or mouse automation, and takes it down after. The sign costs no tokens while it is up. |

The skills are designed to work together but each stands alone.

`keyboard-in-use-sign` needs the Keyboard Sign app, which lives in a separate
project. This repo ships only the skill (instructions and an example config),
not the app binary. You need its `kbsign` command on your PATH, or set
`kbsign_bin` in the skill's `config.local.yml`.

### Local config

`brief-writer`, `before-after-shots`, `social-launch-kit` and
`keyboard-in-use-sign` can read an
optional `config.local.yml` in their folder for your own paths, names and
brand. Copy the commented `config.example.yml` to start. `config.local.yml`
is git-ignored so personal details never get committed.

Made by Neech Media. MIT licence.

## Install

### From a zip pack (easiest)

Each skill comes as its own zip (for example `token-saver.zip`), and
`open-skills-all.zip` holds all nine. Every pack includes its own installer.

- **Mac:** unzip, then double-click `Install.command` and answer the two
  questions (press Return for the defaults). If macOS Gatekeeper blocks it,
  right-click the file, choose **Open**, then **Open** again. On newer macOS,
  if there is no Open button, go to System Settings > Privacy & Security and
  click **Open Anyway**, or use the terminal line below.
- **Mac or Linux, in a terminal:** in the unzipped folder, run

  ```sh
  sh install.sh          # asks what to install and where
  sh install.sh --yes    # everything into ~/.claude/skills, no questions
  ```

- **Windows:** unzip, then right-click `install.ps1` and choose **Run with
  PowerShell**, or run

  ```powershell
  powershell -ExecutionPolicy Bypass -File install.ps1
  ```

The installer copies the skill(s) into `~/.claude/skills` (or
`~/.cursor/skills`, or a folder you pick). It needs no admin rights and no
network, and it is safe to run again: a skill that is already installed is
first moved to `~/.claude/skills-backups/<name>.bak-<date-time>`, never
deleted, and your `config.local.yml` is carried over.

From a copy of this repo, the same installer runs with
`sh install/install.sh`. To rebuild the zips into `dist-zips/`, run
`python3 scripts/build-zips.py`.

### By hand

Each skill is a folder containing a `SKILL.md`.

- **For all your projects:** copy the folders you want into `~/.claude/skills/`

  ```sh
  cp -R skills/token-saver skills/lean-coding skills/lessons ~/.claude/skills/
  ```

- **For one project:** copy them into that project's `.claude/skills/` folder

  ```sh
  mkdir -p .claude/skills && cp -R /path/to/open-skills/skills/lean-coding .claude/skills/
  ```

Claude Code picks them up automatically; you can also invoke one by name,
for example `/lean-coding`.

For `lessons`, choose where your lessons file lives (the skill suggests
`~/.claude/LESSONS.md`) and edit the path in `SKILL.md` if you want another.

## Licence

MIT. Free to use, copy, modify and share. See `CONTRIBUTING.md` to suggest changes.
