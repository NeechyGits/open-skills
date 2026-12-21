---
name: pre-publish-gate
description: MANDATORY before ANY public publish - GitHub repos, pushes to public repos, releases and release assets, GitHub Pages, websites, app downloads, social posts, shared zips, or any other public artifact. Run the Pre-Publish Verification Gate (secrets, personal data, ethics/legal/reputation, freshness/parity), log the result, and only publish if every check passes. No public publish proceeds without this gate passing and being logged.
---

# Pre-Publish Verification Gate (standing rule)

Applies to every agent that publishes on the owner's behalf: coding agents, assistants, and automation tools alike.

## 1. Trigger
Run this gate before ANY action that makes content public:
- pushing or creating a public GitHub repo, making a private repo public, or pushing commits to a public repo;
- creating or editing a GitHub release, uploading or replacing release assets or zips;
- deploying GitHub Pages, a website, or any app download;
- posting publicly (social posts, launch posts, forum posts, public comments);
- sharing zips, archives, or files with anyone outside the owner's own machines.

**No public publish proceeds without this gate passing and being logged.** Publishing itself still needs the owner's approval where their rules require it; this gate never replaces that approval.

## 2. Gate checks (ALL must pass)
Scan the working tree (including untracked and hidden files), every archive/zip/dmg to be published (list and extract to a temp folder to inspect), and the full git history (`git rev-list --all` objects, all branches and tags).

### 2a. Secrets & credentials
- Zero API keys, tokens (GitHub `ghp_`/`github_pat_`, OpenAI `sk-`, Anthropic, Stripe `sk_live_`/`sk_test_`/`rk_`, AWS `AKIA`, Google `AIza`, ElevenLabs, Slack `xox`), passwords, private keys (`-----BEGIN ... PRIVATE KEY-----`), JWTs (`eyJ...`), `.env`/`.env.*` files, credential files, keychains, or cookies.
- Decode and inspect long base64/hex strings and other obfuscated content for hidden secrets.
- Never print a suspected secret's value in reports or logs; report file, line, and type only.

### 2b. Personal & private data
- Zero unintended local paths (`/Users/...`, `/home/...`, `~/Developer/...` naming private projects).
- Zero personal or unannounced project names, client names, or internal codenames unless the owner explicitly intends them to be public.
- Zero private email addresses, phone numbers, home addresses, IP addresses, GPS/EXIF location in media, or Apple Developer Team IDs, unless explicitly intended (a public business contact address the owner chose is fine, but note it).
- Zero junk or hidden files: `.DS_Store`, `__MACOSX`, `._*`, editor swap files, `.git` internals inside zips.

### 2c. Ethics, legal & reputational review
- Zero hate speech, slurs, profanity, discriminatory wording, or political/culture-war content.
- Zero illegal or deceptive instructions, scam/fraud help, or unsafe misuse guidance.
- Zero defamatory or disparaging claims about people, companies, or products.
- Zero third-party copyrighted text, images, fonts, audio, or code used without a licence; confirm assets are original, licensed, or public domain.
- Where relevant, confirm clear disclaimers are present (e.g. "not legal, financial, or tax advice", templates marked DRAFT).
- For paid or generated media (e.g. narration made on a paid voice plan), confirm commercial-licence notes are present where the media is distributed.

### 2d. Freshness & parity
- Confirm the files, zips, READMEs, release notes, and release body being published match the latest intended local source (compare checksums of zip members against source files).
- No stale versions, no mismatched skill/file counts, names, or version numbers between README, release notes, and artifacts.
- No dead or wrong links; no leftover old names that were meant to be removed.
- After publishing, re-download or re-read the public artifacts and confirm they match what passed the gate.

## 3. Logging & sign-off
- Append one dated record per run to a local gate log, for example `~/.claude/pre-publish-gate.log` (create the file if missing; append only, never rewrite earlier lines). One line per run, fields separated by ` | `:
  `<YYYY-MM-DD HH:MM local time> | agent=<name> | target=<repo/release/post/file> | secrets=PASS/FAIL | personal=PASS/FAIL | ethics=PASS/FAIL | freshness=PASS/FAIL | verdict=PASS/FAIL | scrubbed=<items removed or fixed, or none> | notes=<short>`
- Report the gate result clearly to the owner (or the coordinating agent) before publishing: target, each check's result, verdict, and anything scrubbed.
- **If ANY check fails: STOP.** Do not publish. Fix the issue (locally, without publishing), rerun the full gate, and log both the failed and the passing run.
- If a check cannot be completed (e.g. an archive cannot be opened), treat it as a FAIL.
