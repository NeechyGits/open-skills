---
name: before-after-shots
description: Capture matching before/after screenshots of a UI change at the same sizes and states, and keep the best 2-3 pairs with captions for review and social posts. Use when a run changes something visible.
---

# Before / after shots

## Config (optional)
Read `config.local.yml` next to this file if it exists (copy
`config.example.yml`). Keys: `evidence_root` (default `evidence`),
`social_dir` (default `evidence/social`), `sizes`.

## Capture
1. **Before**: capture the old state before changing code (or from the
   last commit / build). Note size, theme, route and data state.
2. **After**: capture the same screens at the exact same viewport size,
   zoom, theme, route, scroll and sample data.
3. Name pairs clearly: `<NN>-<screen>-before.png`, `<NN>-<screen>-after.png`.
4. Save new shots only in this round's folder. Never overwrite or
   recapture older evidence.

## Keep the best
- Pick the 2-3 pairs that show the change most clearly.
- Copy them to `evidence/social/` with new names (never replace files
  already there) and add `captions.md`: one plain line per pair saying
  what changed and why it helps.

## Never in an image
- Terminal output, raw logs, stack traces, file paths with user names.
- Secrets: keys, tokens, emails, phone numbers, account IDs, real
  customer data. Use sample data; crop or redo the shot if needed.
- Notifications, other apps or private tabs. Capture the app window only.

## Report
List the pair paths and captions in READY. If a shot could not be taken,
say why; do not fake a "before" from the new build.
