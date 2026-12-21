---
name: social-launch-kit
description: Write draft launch posts from a round's evidence and README - brand account, creator's personal account and a partner promo note. Drafts only; never posts. Use when asked for launch posts, captions, a video script or a promo note.
---

# Social launch kit

Write posts people want to click. Drafts only: never post, upload,
schedule, DM or send anything.

## Config (optional)
Read `config.local.yml` next to this file if it exists (copy
`config.example.yml`). Keys: `brand_name`, `creator_name`,
`partner_name`, `link_placeholder`, `hashtags`, `voice`, `output_dir`.
Missing keys: use placeholders like `[BRAND]`, `[LINK]`.

## Sources (read only)
- If `handoff.md` exists in the social folder (from `before-after-shots`),
  start from it: lead with its best pair and round summary.
- README (what it is, who it is for), the round's READY highlights, and
  captions in `evidence/social/`. Do not read code or logs.
- Claim only what the sources show. No made-up numbers, users or quotes.

## Every post
- **Hook in the first line**: a benefit, a surprise or a question.
- **Benefit-led**: what the reader gets, not how it was built.
- **Clear call to action** and a link placeholder (`[LINK]`).
- **Hashtags**: 3-5 relevant, at the end.
- Plain words, short lines, no hype words that promise what isn't true.

## Variants
1. **Brand account**
   - X / Threads: under 280 chars.
   - Instagram / TikTok: caption + 15-30 s video script (timed beats:
     0-3 s hook, middle = 2-3 shots from evidence, last 3 s CTA; on-screen
     text and voiceover lines).
   - LinkedIn: 4-8 short lines, professional, one takeaway.
2. **Creator's personal account**: first person, behind the scenes (why
   it was made, one honest moment), same platforms as needed.
3. **Partner promo note**: 3-5 friendly lines a partner creator could
   adapt; what it is, why their audience may like it, the link. Never
   send it.

## Output
One markdown file (default `promo/<name>-launch.md`) with a heading per
variant, a "Shots to use" list pointing at evidence pairs, and a top line
`DRAFT - not posted`.

## Autonomy (optional)
Read `autonomy.social-launch-kit` (else `autonomy.default`) from `open-skills.local.yml` in
your skills folder; an `autonomy:` key in this folder's `config.local.yml` wins.
Missing means `ask`.
- `ask`: do the task, and ask before anything extra.
- `suggest`: do the task, and list small extra fixes in the summary without making them.
- `act`: write the draft file without asking first. It still never posts.
- At every level: never push, delete, send, spend, publish or skip an approval on
  your own. Those always ask.
