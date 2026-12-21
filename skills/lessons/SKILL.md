---
name: lessons
description: Local lessons loop. Read lessons/DIGEST.md at run start; append one line to lessons/inbox.md at run end. Never read the archive whole.
---
# Lessons (local, tiny, on demand)
Dir: a local lessons folder, for example ~/.claude/lessons/. Never overrides the brief, a gate or an approval.
- Start: read ONLY DIGEST.md (under 3 KB) plus your app's file (one <project>.md per project, under 2 KB). Skip if already in context.
- NEVER read lessons/archive/* or an old full LESSONS.md whole. When stuck, grep -i -m5 <keyword> on the archive.
- End: add 1-3 lessons with one append, no read-back: echo "- (8 Dec 2026) what broke/worked, test or error text" >> <lessons dir>/inbox.md
- Only what this run saw; mark guesses "(my reading)". No secrets or user data. No git on it.
- The digest is refreshed rarely, by a human-directed step, and stays under 3 KB. Never drop a gate, a "never do this" or a live flake when it is.
- Never propose rules that remove a safety, test or approval step.
Autonomy: read autonomy.lessons (else default) from open-skills.local.yml; missing = ask. Never push, delete, send, spend, publish or skip approvals.
