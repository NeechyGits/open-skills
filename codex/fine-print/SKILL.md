---
name: fine-print
description: Fine Print is a risk review of a project, with a first-pass infringement scan for copyright, licences, look-alikes and AI assets (weighted highest for paid or for-sale work), plus privacy, store policy, contracts and a pre-launch legal gate. Use when reviewing an app, game or repo before sale or launch, drafting privacy/terms/attribution, or checking trademarks and takedowns. Not legal advice; never claims anything is sue-proof.
---

# Fine Print

**What this means for you:** This is a checklist an AI coding agent follows to look for the usual ways a project can get you into legal trouble, especially copying someone else's work by accident. It cannot make anything "sue-proof" and it cannot stop someone suing you. It flags problems in plain English and suggests concrete fixes. A real lawyer still has to review anything serious, and anything you are about to sell.

> **This is not legal advice.** It is a risk review and a set of draft templates. Laws change, and a clean report is not a guarantee. Never tell the person their project is "sue-proof", "safe to ship" or "cannot be sued".

## How to use this skill

1. Read this file. Open [`REFERENCES.md`](REFERENCES.md) when you need a figure, a rule or an official link. If a figure is missing, or the reference is more than about 12 months old, check the official page before quoting it. Do not invent numbers.
2. Work **read-only** on the project. Do not edit source, legal pages, listings or store metadata unless the person clearly asks you to apply a named fix.
3. You may write only: a report named `LEGAL-CHECK.md` (ask where; default is beside the project or a path they name) and draft templates from [`templates/`](templates/), each clearly marked **DRAFT**. Never overwrite an existing privacy policy, terms page or licence without asking.
4. Stay token-lean: inventory with search and file lists, then read only the relevant ranges. Run each check once. No loops.
5. Australia first, in plain English. Add a short "elsewhere" note (US, UK, EU, NZ) where the rule genuinely differs. Do not explain jargon without a plain sentence next to it.
6. If the project is **paid or for sale**, run the **Infringement scan first** and weight it highest.

## Is this project for sale?

Treat it as for sale (or heading there) if any of these are true: a price, paid app, in-app purchases, subscription, "buy", store listing, Paid Apps agreement, commercial licence, or a monetisation plan that is not "free, no paid upgrade". A "payments off for now" paid plan still counts as for sale.

## 1. Infringement scan (run first)

This scan asks: "Could this project be copying someone else's work?" For a paid project it is the most important section of the report, and it runs before privacy, terms or store policy.

### 1.1 Inventory every bundled asset

List what actually ships or will ship, not just what the README mentions. Search the repo (skip build folders, `.git` and caches) for:

- Images, icons, screenshots, textures, 3D models, shaders
- Fonts (`.ttf`, `.otf`, `.woff`, bundled font licences)
- Music, sound effects, voices, MIDI, soundfonts
- Video, motion graphics, Lottie or similar
- Code from packages, vendored libraries, copied snippets, generators
- Copied UI, distinctive characters, written text (story, marketing, tooltips)
- AI-generated anything (images, audio, voice, code, text)

For each item record: path, what it is, **source** (who made it / where it came from), **licence** (and any attribution or "no commercial use" rule), and whether it is in the built app or only in drafts.

Also read any `LICENSE`, `LICENCES.md`, `NOTICE`, `ATTRIBUTION`, package lockfiles (`Package.swift`, `package.json`, `Podfile`, `requirements.txt`, `Cargo.toml`, `go.mod`, and lockfiles), and comments that name a source.

### 1.2 Colour each finding

| Colour | Meaning |
| --- | --- |
| Red | Unknown origin; licence missing or forbids this use (for example no commercial use in a paid app); copyleft (GPL, AGPL and similar) inside a closed paid app without a clear strategy; a close copy of someone else's name, logo, characters, music, levels or distinctive look; a voice or likeness used without rights; other people's brands in marketing without permission. |
| Amber | Source or licence is incomplete; attribution may be required and is missing; a "inspired by" look that could confuse people; AI output whose tool terms or training rights are unclear; screenshots that may show other apps or brands; a planned asset that has not arrived yet. |
| Green | Known source, a licence that allows this use (including commercial use if the project is for sale), and any required attribution is in place (or clearly not required). |

**Unknown origin is always red.** "We made it" is green only if you can point to evidence (this repo, a documented original, or the person's own files). "It was on the internet" or "the AI made it" without a source and terms is red.

### 1.3 Look-alike risk

A genre is not owned by anyone. A distinctive name, logo, character, piece of music, level, or the overall look and feel of a known product can be. Check:

- The project name and icon against obvious clashes (search guidance in REFERENCES: IP Australia, USPTO, UK IPO, EUIPO, and the relevant app stores). Do not pay for a search or file a trade mark unless asked.
- Characters, logos, UI chrome, colour-and-shape combinations that recall a specific game or app.
- Music, sound palettes, level layouts or story that appear copied, not just "in the same genre".
- Comments or briefs that say the work should look like a named product.

**Example:** a game "like The Impossible Game" may use the general idea of a hard auto-running obstacle course. It must not copy that game's art, music, name, characters, levels, or a character that is clearly their cube. If the code or art comments say it is drawn to look like that character, flag it.

Write a plain-English **"why this could get you sued"** line and a **concrete fix** (replace, attribute, licence, or rename) for each amber or red item.

### 1.4 AI-generated assets

For each AI asset, record the tool, the plan or account type if known, the tool's current commercial terms (see REFERENCES; re-check the official page), and whether the prompt used someone else's protected characters or brands. Purely AI-generated work may not have copyright in Australia; that does not give you the right to copy someone else's work into the prompt. Flag missing provenance as red if the asset will be sold.

### 1.5 Marketing and screenshots

Check store shots, icons and ads for other companies' logos, UI, copyrighted posters, or trademarks. A "fictional desktop" is safer than a live desktop that shows Safari, Photoshop or a movie still.

### 1.6 Copyleft in a paid closed app

If GPL, AGPL, or another strong copyleft licence is linked or vendored into a closed paid app, that is red until a lawyer or a genuine replacement plan exists. Permissive licences (MIT, BSD, Apache 2.0) are usually compatible if you keep their notices. Fonts under the SIL Open Font Licence may be bundled but not sold as fonts on their own, and Reserved Font Names have extra rules. See REFERENCES.

### 1.7 Patents

Only a light pointer: this skill does not search patents. If the project claims a novel mechanism, note that a patent search is a lawyer or patent attorney job.

### 1.8 The "for sale" gate

If the project is paid or for sale, **do not mark the overall report green** unless every bundled asset (and every asset planned for the sold build) has a **known source** and a **licence compatible with commercial use**, including attribution if required. One unknown font, sample, icon or music loop keeps the overall result amber or red. The gate never means "you cannot be sued". It only means "this review will not call a paid project green while an asset is unaccounted for".

## 2. Level 1 — the rest of the project review

After the infringement scan, walk these in order. Same red / amber / green table, same "why / fix" lines.

1. **Dependencies and attribution.** Licence compatibility; a third-party notice file if needed.
2. **Name and trade mark clashes.** Search guidance only (REFERENCES). Flag obviously similar names.
3. **Privacy.** What is collected, stored, or sent; whether a privacy policy is needed (Australia: Privacy Act and the APPs, including the small-business turnover test and its exceptions; App Store and Google Play rules can require a policy even when the Privacy Act may not). Privacy nutrition labels, analytics, crash reporters, on-device vs cloud, children's data.
4. **Terms of use or EULA, refunds, disclaimers.** Australian Consumer Law (ACL) consumer guarantees still apply to apps and other digital products. You cannot contract out of them with "no refunds". Change-of-mind refunds are optional unless you promised them. Keep limitation-of-liability language modest and marked draft.
5. **Age ratings, children's data, loot boxes and in-app purchases.** Disclose odds for randomised paid items. Virtual "bets" even with fake chips can affect age rating and store gambling rules.
6. **Accessibility.** Platform requirements and, for some public or government work, legal duties. Flag missing usage-description strings for camera, microphone, screen recording, Accessibility, or tracking.
7. **AI content and voice rights.** Tools' commercial terms; no real person's voice or likeness without rights; ElevenLabs free-plan output is not for commercial use (re-check REFERENCES).
8. **Open-source repo hygiene.** A licence file if the repo is or will be public; a contributor rule (for example DCO or CLA) if you take outside patches; a scan for secrets, tokens, private keys and personal data. Do not print secrets in the report; say the file and type only.
9. **Store-policy red flags.** Apple App Store Review Guidelines and Google Play policy: payments, account deletion, privacy links, medical or financial claims, scrapers, gambling, user-generated content.
10. **Export and encryption declarations.** For example Apple's `ITSAppUsesNonExemptEncryption` and similar questions. Do not invent an answer; flag if undeclared.

## 3. Level 2 — advanced (when asked, or before a paid launch)

Offer this after Level 1, or go straight here if they asked for the "ultimate" / advanced path.

- **IP strategy.** What you own (code, art, name, domain). Trade mark classes commonly relevant to apps and games: **9** (downloadable software and games), **41** (entertainment or education services), **42** (software design, SaaS, non-downloadable software). Confirm wording in IP Australia's classification search. Copyright notices. What should stay a trade secret (keys, unpublished roadmaps).
- **Contract drafts** from `templates/` (all DRAFT): contractor or IP assignment, collaboration, beta-tester NDA.
- **Dispute and takedown playbook.** How to send or answer a notice (Australia notice-and-takedown / US DMCA style), App Store or Play disputes, and a calm first response to a cease-and-desist. Do not file or send anything unless they clearly ask, and recommend a lawyer before they reply to a formal letter.
- **Liability shields.** Sole trader means the person and the business are the same legal person; a company (Pty Ltd in Australia) is a separate legal person, which can help ring-fence some risk but is not a magic shield, especially for personal guarantees or misleading conduct. Pointers only; a lawyer and accountant should advise on structure.
- **Insurance.** Public liability and professional indemnity as a "ask your broker" item, not a product pick.
- **Pre-launch legal gate.** A final checklist (infringement gate, privacy policy published, terms, store declarations, refunds wording, age rating, insurance, trade mark filed or accepted risk, lawyer review of anything red).

## Report shape

Write `LEGAL-CHECK.md` with:

1. Title, project path, date, region assumed (default Australia), and whether it is for sale.
2. The disclaimer (not legal advice, not sue-proof).
3. **Infringement scan** first, with an asset table and the for-sale gate result (pass / fail).
4. A single red / amber / green table for every other check.
5. Suggested fixes, in priority order.
6. Draft templates offered (not pasted in full unless they asked).
7. **See a lawyer for** — the items that need a human professional.
8. **What I could not verify** — searches not run, terms not re-checked, files not present.

Use the person's language. No jargon without a short explanation.

## See a lawyer for (always include)

- Any red infringement or look-alike finding on a project that will be sold
- A formal letter, invoice for damages, or takedown notice
- Filing a trade mark, or a name the scan flags as close to someone else
- Choosing or changing company structure, or any personal guarantee
- Children's products, health, finance, gambling, or collecting personal information at scale
- Anything you want to treat as "cleared" before a public launch

## Templates

Copies in [`templates/`](templates/) are starting points only. Each file says **DRAFT — not legal advice.** Fill in names and facts; do not invent an ABN, address or company number. Suggest they have a lawyer review before publishing or signing.

## Autonomy (optional)
Read `autonomy.fine-print` (else `autonomy.ultimate-lawyer` for older configs, else `autonomy.default`) from `open-skills.local.yml` in
your skills folder; an `autonomy:` key in this folder's `config.local.yml` wins.
Missing means `ask`.
- `ask`: do the task, and ask before anything extra.
- `suggest`: do the task, and list small extra fixes in the summary without making them.
- `act`: save the report and fill-in drafts without asking first. Never edit licences, terms, code or assets.
- At every level: never push, delete, send, spend, publish or skip an approval on
  your own. Those always ask.
