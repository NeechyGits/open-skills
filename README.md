<p align="center">
  <picture>
    <source media="(prefers-color-scheme: dark)" srcset="assets/banner-dark.svg">
    <source media="(prefers-color-scheme: light)" srcset="assets/banner-light.svg">
    <img src="assets/banner.svg" alt="open-skills: nineteen lean, careful skills for AI coding agents. Made by Neech Media." width="100%">
  </picture>
</p>

<p align="center">
  <a href="LICENSE"><img src="https://img.shields.io/badge/licence-MIT-2ea44f?style=for-the-badge" alt="Licence: MIT"></a>
  <a href="https://github.com/NeechyGits/open-skills/releases/tag/v1.5.0"><img src="https://img.shields.io/badge/release-v1.5.0-009bd3?style=for-the-badge" alt="Release v1.5.0"></a>
  <a href="skills"><img src="https://img.shields.io/badge/skills-19-d21f55?style=for-the-badge" alt="19 skills"></a>
  <a href="https://claude.com/claude-code"><img src="https://img.shields.io/badge/Claude_Code-ready-d97757?style=for-the-badge&logo=claude&logoColor=white" alt="Works with Claude Code"></a>
  <a href="https://cursor.com"><img src="https://img.shields.io/badge/Cursor-ready-1f2430?style=for-the-badge&logo=cursor&logoColor=white" alt="Works with Cursor"></a>
  <a href="#-codex-and-chatgpt"><img src="https://img.shields.io/badge/Codex-ready-10a37f?style=for-the-badge" alt="Codex versions included"></a>
  <img src="assets/made-in-australia.svg" alt="Made in Australia" height="28">
</p>

<p align="center">
  A small set of <a href="https://claude.com/claude-code">Claude Code</a> skills for lean, careful coding sessions,<br>
  now also adapted for <a href="https://developers.openai.com/codex/skills">OpenAI Codex</a>.<br>
  Free to use under the MIT licence. Made by Neech Media.
</p>

<p align="center">
  <a href="#-skill-gallery">Skills</a> ·
  <a href="#-one-click-install">Install</a> ·
  <a href="#-codex-and-chatgpt">Codex</a> ·
  <a href="#-install-by-hand">By hand</a> ·
  <a href="#-local-config">Local config</a> ·
  <a href="#-licence-and-contributing">Licence</a>
</p>

## 🧰 Skill gallery

| | Skill | What it does |
| :-: | --- | --- |
| 🪙 | [`token-saver`](skills/token-saver/SKILL.md) | Session-wide habits for spending fewer tokens: focused context, bounded output, coordinated helpers, sensible polling, without skipping tests or approvals. |
| 🎯 | [`lean-coding`](skills/lean-coding/SKILL.md) | Coding-specific token hygiene: find before you read, small edits, focused tests, short summaries, plus a "never cut" list and a feature guard so nothing gets removed by accident. |
| 📓 | [`lessons`](skills/lessons/SKILL.md) | A tiny local lessons loop: at the start of a run read only the short lessons digest (plus your project's file), and at the end append 1-3 dated lessons to the lessons inbox. Never read the archive whole. |
| 📝 | [`brief-writer`](skills/brief-writer/SKILL.md) | Turns a plan into a compact run brief: what to read, do-not-touch list, local commits only, each test once (max 2 retries), READY file, evidence folder. |
| 🔍 | [`run-reviewer`](skills/run-reviewer/SKILL.md) | Cheap review of a finished run from its READY file, `git diff --stat` and screenshots only: KEEP or REDO, three bullets, leftovers. |
| 🧪 | [`no-loop-testing`](skills/no-loop-testing/SKILL.md) | Each test once, at most 2 attempts on failure, flaky tests logged to `FLAKY.md`, short honest pass/fail summary. |
| 📸 | [`before-after-shots`](skills/before-after-shots/SKILL.md) | Matching before/after screenshots at the same sizes and states; best 2-3 pairs kept with captions; never logs or secrets in images. |
| 🚀 | [`social-launch-kit`](skills/social-launch-kit/SKILL.md) | Draft launch posts from a round's evidence and README: brand, personal and partner-note variants with hook, CTA, link placeholder and hashtags. Drafts only. |
| ⌨️ | [`keyboard-in-use-sign`](skills/keyboard-in-use-sign/SKILL.md) | Shows an on-screen KEYBOARD IN USE sign, with a short what and why, before real keyboard or mouse automation, and takes it down after. The sign costs no tokens while it is up. |
| 🧭 | [`token-lean-overseer`](skills/token-lean-overseer/SKILL.md) | For the session that directs long runs or background work: targeted reads, compact briefs for helpers, one message per milestone, no duplicate polling, and a stop when nothing visible is happening. |
| ⚖️ | [`fine-print`](skills/fine-print/SKILL.md) | A risk review of a project. It starts with a thorough infringement scan (licences, copied assets, look-alikes, AI provenance), then checks privacy, terms, store rules and more, and can go on to contracts, trade marks and a pre-launch checklist. It is not legal advice and never claims anything is sue-proof. |
| 📈 | [`business-advanced`](skills/business-advanced/SKILL.md) | A plain-English walkthrough of the small-business jobs many people are never taught: ABN, GST, BAS, invoices, tax, app store fees, refunds and when to get an accountant, plus an advanced level on companies, cash flow, pricing, grants and hiring. It is not financial or tax advice. |
| 🏷️ | [`build-naming`](skills/build-naming/SKILL.md) | Keeps the current build under a clean name, renames older standalone copies with date and version, and records a local current-builds registry so agents always open the right copy. Never deletes. |
| 🛡️ | [`pre-publish-gate`](skills/pre-publish-gate/SKILL.md) | Mandatory check before anything is published publicly (repos, releases, downloads, sites, posts): scans for secrets and credentials, personal or private data, ethical, legal and reputational risks, and confirms the published files match the latest source. Logs every run, and nothing is published unless every check passes. |
| ⏱️ | [`claude-token-budget`](skills/claude-token-budget/SKILL.md) | Token budget rules for every project and every `claude -p` runner: context caps, lessons kept local, trimmed output, an empty MCP config, early auto-compact and a fresh session per round. Never lowers quality, tests or approvals. |
| 🗺️ | [`code-map`](skills/code-map/SKILL.md) | Builds a local, code-only map of the current repo so a session can find the few files and line ranges a task needs before reading code. Local only, no AI or network; falls back to normal search. |
| 🧩 | [`skill-clash-guard`](skills/skill-clash-guard/SKILL.md) | Warns when skills, plugins, tools or settings clash, including overlaps with the other skills in this pack, and offers a fix. Changes only after you approve. |
| 🔒 | [`skill-safety-gate`](skills/skill-safety-gate/SKILL.md) | Checks a skill, plugin, MCP server, hook or extension before you turn it on. Gives a Safe, Caution or Block verdict with reasons. |
| 🧱 | [`untrusted-input-limits`](skills/untrusted-input-limits/SKILL.md) | Sets limits for archives, downloads, parsers, images and processes, and protects local servers and webhooks against overload. |

The skills are designed to work together but each stands alone.

## 🛡️ New in v1.5

Three free safety skills with local helpers that use Python 3.9 or later and no extra Python packages:

- **skill-clash-guard** checks for conflicts and knows the triggers of the sixteen skills from earlier versions. It warns you and offers a fix, but never edits anything without your approval.
- **skill-safety-gate** scans extensions before they are enabled. Caution needs your explicit approval; Block stays blocked unless you explicitly override it.
- **untrusted-input-limits** helps you protect imports and services against decompression bombs, oversized downloads, complex documents, runaway processes and server overload.

The packs without installers retain these skills' Python helpers. The instructions also describe manual checks. Automated scans can miss problems or flag harmless behaviour, so review the reported reasons.

## ✨ New in v1.2

| | Upgrade | What it means for you |
| :-: | --- | --- |
| 🎚️ | **Autonomy dial** | Set each skill to `ask`, `suggest` or `act`. On `act` it fixes small things itself, but it never pushes, deletes, sends, spends or publishes without asking. |
| 🔁 | **Hand-offs** | `brief-writer` → run → `run-reviewer`. On a fail the reviewer writes the follow-up brief itself, capped at 2 rounds, so nothing loops. |
| 🛡️ | **Pre-publish gate** | `pre-publish-gate` checks anything about to go public (secrets, personal data, ethics and legal risk, freshness) and logs the result. Nothing is published unless every check passes. |
| 📉 | **Budget-aware token-saver** | Reads a usage snapshot and reads less as you near your limit. If it can't check your usage, it saves tokens the usual way. Your plan limit always applies. |
| 🧩 | **Self-building launch kit** | `before-after-shots` hands its best pair and the round summary to `social-launch-kit`, which drafts the posts. Never posts. |

See [`CHANGELOG.md`](CHANGELOG.md) for details.

> [!NOTE]
> `keyboard-in-use-sign` needs the Keyboard Sign app, which lives in a separate
> project. This repo ships only the skill (instructions and an example config),
> not the app binary. You need its `kbsign` command on your PATH, or set
> `kbsign_bin` in the skill's `config.local.yml`.

## 📦 One-click install

Pick the pack for your computer. Each one holds all nineteen skills, the shared
example config, the licence and an installer for that system.

| Your computer | Download | Then |
| --- | --- | --- |
| 🍎 Mac | [`open-skills-macos.zip`](https://github.com/NeechyGits/open-skills/releases/download/v1.5.0/open-skills-macos.zip) | Unzip, then double-click `Install.command`. |
| 🪟 Windows | [`open-skills-windows.zip`](https://github.com/NeechyGits/open-skills/releases/download/v1.5.0/open-skills-windows.zip) | Unzip, then double-click `Install.cmd`. |
| 🐧 Linux | [`open-skills-linux.zip`](https://github.com/NeechyGits/open-skills/releases/download/v1.5.0/open-skills-linux.zip) | Unzip, then run `sh install.sh` in the folder. |
| Any, no scripts | [`open-skills-no-scripts.zip`](https://github.com/NeechyGits/open-skills/releases/download/v1.5.0/open-skills-no-scripts.zip) | Copy the skill folders by hand (see `INSTALL.txt` inside). For email services that block scripts. |
| Any, all installers | [`open-skills-all.zip`](https://github.com/NeechyGits/open-skills/releases/download/v1.5.0/open-skills-all.zip) | The same nineteen skills with the Mac, Linux and Windows installers together. |

Each skill also comes as its own zip with every installer, for example
[`token-saver.zip`](https://github.com/NeechyGits/open-skills/releases/download/v1.5.0/token-saver.zip).

### 🍎 Mac

Double-click `Install.command` and answer the two questions (press Return for
the defaults).

If macOS Gatekeeper blocks it, right-click the file, choose **Open**, then
**Open** again. On newer macOS, if there is no Open button, go to System
Settings > Privacy & Security and click **Open Anyway**, or use the terminal
line under Linux below.

### 🪟 Windows

Double-click `Install.cmd`. Or right-click `install.ps1` and choose **Run with
PowerShell**, or run

```powershell
powershell -ExecutionPolicy Bypass -File install.ps1
```

Add `-Yes` to install everything into your Claude Code skills folder with no
questions.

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

`keyboard-in-use-sign` is for macOS only, because it needs the Mac Keyboard
Sign app. On Windows and Linux it is skipped. `code-map` works on all three
systems; it needs Python 3 and a local Graphify install, and without Graphify
it says so and normal search is used instead.

From a copy of this repo, the installer runs with `sh install/install.sh`
(macOS, Linux) or `powershell -ExecutionPolicy Bypass -File install/install.ps1`
(Windows). To rebuild the zips into `dist-zips/`, run
`python3 scripts/build-zips.py`.

## 🤖 Codex and ChatGPT

The same nineteen skills, adapted for OpenAI Codex, are in the [`codex/`](codex)
folder. They keep the same purpose and rules. Claude-specific parts are replaced
with Codex equivalents: `codex-token-budget` replaces `claude-token-budget`,
`codex exec` replaces `claude -p`, `AGENTS.md` replaces `CLAUDE.md`, and the
token limits use Codex settings (`tool_output_token_limit` and
`model_auto_compact_token_limit` in `~/.codex/config.toml`). The skills never
change your Codex settings themselves.

**Where they work.** According to [OpenAI's skills docs](https://developers.openai.com/codex/skills),
standalone skills work in Codex CLI, the Codex IDE extension and the ChatGPT
desktop app. ChatGPT on the web and mobile only uses skills that come inside a
plugin, so these folders are not for ChatGPT web. In Codex, mention a skill with
`$` and its name, for example `$token-saver`, or run `/skills`.

| Your computer | Download | Then |
| --- | --- | --- |
| 🍎 Mac | [`codex-skills-macos.zip`](https://github.com/NeechyGits/open-skills/releases/download/v1.5.0/codex-skills-macos.zip) | Unzip, then double-click `Install.command`. |
| 🪟 Windows | [`codex-skills-windows.zip`](https://github.com/NeechyGits/open-skills/releases/download/v1.5.0/codex-skills-windows.zip) | Unzip, then double-click `Install.cmd`. |
| 🐧 Linux | [`codex-skills-linux.zip`](https://github.com/NeechyGits/open-skills/releases/download/v1.5.0/codex-skills-linux.zip) | Unzip, then run `sh install.sh` in the folder. |
| Any, no scripts | [`codex-skills-no-scripts.zip`](https://github.com/NeechyGits/open-skills/releases/download/v1.5.0/codex-skills-no-scripts.zip) | Copy the skill folders by hand (see `INSTALL.txt` inside). |
| Any, all installers | [`codex-skills-all.zip`](https://github.com/NeechyGits/open-skills/releases/download/v1.5.0/codex-skills-all.zip) | The same nineteen Codex skills with every installer. |

The Codex installers copy the skills into `~/.agents/skills`, the user-level
folder in OpenAI's docs (`%USERPROFILE%\.agents\skills` on Windows), or into
the current project's `.agents/skills`, or a folder you choose. They never
delete: a skill that is already there is first moved to
`<skills folder>-backups/<name>.bak-<date-time>`. Codex picks up new skills
automatically; if one does not appear, restart Codex.

By hand, copy the folders from [`codex/`](codex) into `~/.agents/skills/`.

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

For `lessons`, choose where your lessons folder lives (the skill suggests
`~/.claude/lessons/`) and edit the path in `SKILL.md` if you want another.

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
