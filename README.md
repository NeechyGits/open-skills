<p align="center">
  <picture>
    <source media="(prefers-color-scheme: dark)" srcset="assets/banner-dark.svg">
    <source media="(prefers-color-scheme: light)" srcset="assets/banner-light.svg">
    <img src="assets/banner.svg" alt="open-skills: thirteen lean, careful skills for AI coding agents. Made by Neech Media." width="100%">
  </picture>
</p>

<p align="center">
  <a href="LICENSE"><img src="https://img.shields.io/badge/licence-MIT-2ea44f?style=for-the-badge" alt="Licence: MIT"></a>
  <a href="https://github.com/NeechyGits/open-skills/releases/tag/v1.2.0"><img src="https://img.shields.io/badge/release-v1.2.0-009bd3?style=for-the-badge" alt="Release v1.2.0"></a>
  <a href="skills"><img src="https://img.shields.io/badge/skills-13-d21f55?style=for-the-badge" alt="13 skills"></a>
  <a href="https://claude.com/claude-code"><img src="https://img.shields.io/badge/Claude_Code-ready-d97757?style=for-the-badge&logo=claude&logoColor=white" alt="Works with Claude Code"></a>
  <a href="https://cursor.com"><img src="https://img.shields.io/badge/Cursor-ready-1f2430?style=for-the-badge&logo=cursor&logoColor=white" alt="Works with Cursor"></a>
  <img src="assets/made-in-australia.svg" alt="Made in Australia" height="28">
</p>

<p align="center">
  A small set of <a href="https://claude.com/claude-code">Claude Code</a> skills for lean, careful coding sessions.<br>
  Free to use under the MIT licence. Made by Neech Media.
</p>

<p align="center">
  <a href="#-skill-gallery">Skills</a> ·
  <a href="#-one-click-install">Install</a> ·
  <a href="#-install-by-hand">By hand</a> ·
  <a href="#-local-config">Local config</a> ·
  <a href="#-licence-and-contributing">Licence</a>
</p>

## 🎬 Watch it in 5 minutes

<p align="center">
  <a href="docs/open-skills-explained.mp4"><img src="docs/teaser.gif" alt="Open Skills explainer: all thirteen skills and the five v1.2 upgrades" width="640"></a>
</p>

Watch it here: [`docs/open-skills-explained.mp4`](docs/open-skills-explained.mp4) (1080p web version). The full-quality cut and the 4K master are downloads on the [v1.2.0 release](https://github.com/NeechyGits/open-skills/releases/tag/v1.2.0). Every skill and upgrade has its own short clip:

<details>
<summary>Per-skill clips (1080p, under 6 MB each)</summary>

| Skill or upgrade | Clip |
|---|---|
| token-saver | [`03-token-saver.mp4`](docs/clips/03-token-saver.mp4) |
| lean-coding | [`04-lean-coding.mp4`](docs/clips/04-lean-coding.mp4) |
| lessons | [`05-lessons.mp4`](docs/clips/05-lessons.mp4) |
| brief-writer | [`06-brief-writer.mp4`](docs/clips/06-brief-writer.mp4) |
| run-reviewer | [`07-run-reviewer.mp4`](docs/clips/07-run-reviewer.mp4) |
| no-loop-testing | [`08-no-loop-testing.mp4`](docs/clips/08-no-loop-testing.mp4) |
| before-after-shots | [`09-before-after-shots.mp4`](docs/clips/09-before-after-shots.mp4) |
| social-launch-kit | [`10-social-launch-kit.mp4`](docs/clips/10-social-launch-kit.mp4) |
| keyboard-in-use-sign | [`11-keyboard-in-use-sign.mp4`](docs/clips/11-keyboard-in-use-sign.mp4) |
| token-lean-overseer | [`12-token-lean-overseer.mp4`](docs/clips/12-token-lean-overseer.mp4) |
| fine-print | [`13-fine-print.mp4`](docs/clips/13-fine-print.mp4) |
| business-advanced | [`14-business-advanced.mp4`](docs/clips/14-business-advanced.mp4) |
| v1.2: autonomy dial | [`15-autonomy-dial.mp4`](docs/clips/15-autonomy-dial.mp4) |
| v1.2: hand-offs | [`16-hand-offs.mp4`](docs/clips/16-hand-offs.mp4) |
| v1.2: self-improving lessons | [`17-self-improving.mp4`](docs/clips/17-self-improving.mp4) |
| v1.2: budget-aware token-saver | [`18-budget-aware.mp4`](docs/clips/18-budget-aware.mp4) |
| v1.2: self-building launch kit | [`19-launch-kit.mp4`](docs/clips/19-launch-kit.mp4) |

A 9:16 cut for social is at [`docs/open-skills-social-9x16.mp4`](docs/open-skills-social-9x16.mp4). The film's source is in [`video-src/`](video-src/).

> [!NOTE]
> The explainer video and the 9:16 social cut still say **twelve** skills;
> they were finished before `build-naming` was added to this v1.2.0 pack.
> This cut updates the budget-aware card and renames Ultimate Lawyer to Fine Print
> on screen. Lily still says “Ultimate Lawyer” in the existing take (not re-recorded).
> The teaser, banners and pack copy now say thirteen.

</details>

## 🧰 Skill gallery

| | Skill | What it does |
| :-: | --- | --- |
| 🪙 | [`token-saver`](skills/token-saver/SKILL.md) | Session-wide habits for spending fewer tokens: focused context, bounded output, coordinated helpers, sensible polling, without skipping tests or approvals. |
| 🎯 | [`lean-coding`](skills/lean-coding/SKILL.md) | Coding-specific token hygiene: find before you read, small edits, focused tests, short summaries, plus a "never cut" list and a feature guard so nothing gets removed by accident. |
| 📓 | [`lessons`](skills/lessons/SKILL.md) | A local, dated lessons file per repo: read relevant lessons at the start of a run, append 1-5 new ones at the end, keep it small. |
| 📝 | [`brief-writer`](skills/brief-writer/SKILL.md) | Turns a plan into a compact run brief: skills to load, do-not-touch list, local commits only, each test once (max 2 retries), READY file, evidence folder. |
| 🔍 | [`run-reviewer`](skills/run-reviewer/SKILL.md) | Cheap review of a finished run from its READY file, `git diff --stat` and screenshots only: KEEP or REDO, three bullets, leftovers. |
| 🧪 | [`no-loop-testing`](skills/no-loop-testing/SKILL.md) | Each test once, at most 2 attempts on failure, flaky tests logged to `FLAKY.md`, short honest pass/fail summary. |
| 📸 | [`before-after-shots`](skills/before-after-shots/SKILL.md) | Matching before/after screenshots at the same sizes and states; best 2-3 pairs kept with captions; never logs or secrets in images. |
| 🚀 | [`social-launch-kit`](skills/social-launch-kit/SKILL.md) | Draft launch posts from a round's evidence and README: brand, personal and partner-note variants with hook, CTA, link placeholder and hashtags. Drafts only. |
| ⌨️ | [`keyboard-in-use-sign`](skills/keyboard-in-use-sign/SKILL.md) | Shows an on-screen KEYBOARD IN USE sign, with a short what and why, before real keyboard or mouse automation, and takes it down after. The sign costs no tokens while it is up. |
| 🧭 | [`token-lean-overseer`](skills/token-lean-overseer/SKILL.md) | For the session that directs long runs or background work: targeted reads, compact briefs for helpers, one message per milestone, no duplicate polling, and a stop when nothing visible is happening. |
| ⚖️ | [`fine-print`](skills/fine-print/SKILL.md) | A risk review of a project. It starts with a thorough infringement scan (licences, copied assets, look-alikes, AI provenance), then checks privacy, terms, store rules and more, and can go on to contracts, trade marks and a pre-launch checklist. It is not legal advice and never claims anything is sue-proof. |
| 📈 | [`business-advanced`](skills/business-advanced/SKILL.md) | A plain-English walkthrough of the small-business jobs many people are never taught: ABN, GST, BAS, invoices, tax, app store fees, refunds and when to get an accountant, plus an advanced level on companies, cash flow, pricing, grants and hiring. It is not financial or tax advice. |
| 🏷️ | [`build-naming`](skills/build-naming/SKILL.md) | Keeps the current build under a clean name, renames older standalone copies with date and version, and records a local current-builds registry so agents always open the right copy. Never deletes. |

The skills are designed to work together but each stands alone.

## ✨ New in v1.2

| | Upgrade | What it means for you |
| :-: | --- | --- |
| 🎚️ | **Autonomy dial** | Set each skill to `ask`, `suggest` or `act`. On `act` it fixes small things itself, but it never pushes, deletes, sends, spends or publishes without asking. |
| 🔁 | **Hand-offs** | `brief-writer` → run → `run-reviewer`. On a fail the reviewer writes the follow-up brief itself, capped at 2 rounds, so nothing loops. |
| 🌱 | **Self-improving** | A lesson seen 3 times becomes a proposed rule for that skill's `SKILL.md`, applied only when you say yes. |
| 📉 | **Budget-aware token-saver** | Reads a usage snapshot and reads less as you near your limit. If it can't check your usage, it saves tokens the usual way. Your plan limit always applies. |
| 🧩 | **Self-building launch kit** | `before-after-shots` hands its best pair and the round summary to `social-launch-kit`, which drafts the posts. Never posts. |

See [`CHANGELOG.md`](CHANGELOG.md) for details.

> [!NOTE]
> `keyboard-in-use-sign` needs the Keyboard Sign app, which lives in a separate
> project. This repo ships only the skill (instructions and an example config),
> not the app binary. You need its `kbsign` command on your PATH, or set
> `kbsign_bin` in the skill's `config.local.yml`.

## 📦 One-click install

<p align="center">
  <a href="https://github.com/NeechyGits/open-skills/releases/download/v1.2.0/open-skills-all.zip"><img src="https://img.shields.io/badge/Download-open--skills--all.zip-f15a24?style=for-the-badge" alt="Download open-skills-all.zip" height="40"></a>
</p>

1. **Download** [`open-skills-all.zip`](https://github.com/NeechyGits/open-skills/releases/download/v1.2.0/open-skills-all.zip). It holds all thirteen skills, the shared example config and the installer.
2. **Unzip** it.
3. **Run the installer** for your computer:

### 🍎 Mac

Double-click `Install.command` and answer the two questions (press Return for
the defaults).

If macOS Gatekeeper blocks it, right-click the file, choose **Open**, then
**Open** again. On newer macOS, if there is no Open button, go to System
Settings > Privacy & Security and click **Open Anyway**, or use the terminal
line under Linux below.

### 🪟 Windows

Right-click `install.ps1` and choose **Run with PowerShell**, or run

```powershell
powershell -ExecutionPolicy Bypass -File install.ps1
```

### 🐧 Linux (or Mac, in a terminal)

In the unzipped folder, run

```sh
sh install.sh          # asks what to install and where
sh install.sh --yes    # everything into ~/.claude/skills, no questions
```

### What the installer does

The installer copies the skill(s) into `~/.claude/skills` (or
`~/.cursor/skills`, or a folder you pick). It needs no admin rights and no
network, and it is safe to run again: a skill that is already installed is
first moved to `~/.claude/skills-backups/<name>.bak-<date-time>`, never
deleted, and your `config.local.yml` is carried over.

Each skill also comes as its own zip (for example `token-saver.zip`), and
`open-skills-all.zip` holds all thirteen. Every pack includes its own installer.

From a copy of this repo, the same installer runs with
`sh install/install.sh`. To rebuild the zips into `dist-zips/`, run
`python3 scripts/build-zips.py`.

## 🔧 Install by hand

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

## 🧩 Local config

**Shared (v1.2):** copy [`install/open-skills.example.yml`](install/open-skills.example.yml)
to `open-skills.local.yml` in your skills folder (for example
`~/.claude/skills/open-skills.local.yml`) to set the autonomy dial, the hand-off
round cap and where token-saver finds usage snapshots.

**Per skill:** `brief-writer`, `before-after-shots`, `social-launch-kit` and
`keyboard-in-use-sign` can read an
optional `config.local.yml` in their folder for your own paths, names and
brand. Copy the commented `config.example.yml` to start. `config.local.yml`
is git-ignored so personal details never get committed.

## 📄 Licence and contributing

MIT. Free to use, copy, modify and share. See [`LICENSE`](LICENSE) for the
full text, [`CONTRIBUTING.md`](CONTRIBUTING.md) to suggest changes and
[`RELEASE-NOTES.md`](RELEASE-NOTES.md) for what is in each release.

---

<p align="center">
  <img src="assets/neech-media-logo.png" alt="Neech Media logo" width="96" height="96"><br>
  <b>Made by Neech Media</b><br><br>
  <img src="assets/made-in-australia.svg" alt="Made in Australia" height="36"><br>
  <sub>MIT licence · <a href="CONTRIBUTING.md">Contributing</a> · <a href="RELEASE-NOTES.md">Release notes</a></sub>
</p>
