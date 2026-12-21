---
name: lessons
description: Use at the start and end of any coding or planning run. Read past lessons for this repo before working, and add 1-5 new dated lessons before writing the final summary.
---

# Lessons

Keep one local lessons file shared across your runs, for example
`~/.claude/LESSONS.md` (pick a path and use it consistently). It is local only.
Apply it alongside token-saver and lean-coding; it never overrides the task brief,
a repo's own rules or an approval.

Suggested layout: a `## General` section, then one `## <repo name>` section per repo.

## At the start of a run
- Read the General section and the current repo's section of the lessons file.
- Find them by heading and read only those ranges. Do not read other repos' sections.
- If the repo has no section yet, read General only.
- Follow the lessons. If one conflicts with the brief, the brief wins; note the conflict in your final summary.
- If the file is missing, carry on and say so in your final summary (or create it with a General heading).

## Before the final summary
- Append 1 to 5 new lessons under the current repo's heading, or under General if they apply everywhere.
- Each is one short bullet starting with the date, like `- (4 Dec 2026) ...`.
- Say what worked, what broke, or what to avoid. Give the test name, command, number or error text.
- Record only what this run saw. Mark a guess as "(my reading)".
- Search the file for the same point first. If it is already there, do not add it again; update that bullet's date or detail.
- If the repo has no section, add one heading at the end of the file.

## Keep it small
- Keep the file under about 400 lines.
- If it is over, merge old entries in the section you are working in: join bullets on the same point, keep the newest date, drop ones a later bullet replaced.
- Never drop a gate rule, a "never do this" rule or a known flake that still happens.

## Never
- Do not rewrite the whole file. Append or merge only, with small edits.
- Do not edit other repos' sections except to add a General lesson.
- Do not put secrets, tokens, personal details or user data in it.
- Do not commit it to git, and do not copy it into an app repo.

## Repeated lessons become rules
- When a new lesson matches an existing bullet, update that bullet instead and
  add or bump a count: `(seen 2)`, `(seen 3)`.
- At `(seen 3)` or more, if the lesson is about how one skill should work,
  propose a rule: a unified diff adding one short bullet to that skill's
  `SKILL.md`, saved as `lesson-proposals/<skill>-<date>.diff` next to the
  lessons file. Name it in your final summary.
- Apply it only after the user says yes, and only to the copy they name. Then
  mark the lesson `(promoted <date>)` so it is not proposed again.
- Never propose a rule that removes a safety, test or approval step.

## Autonomy (optional)
Read `autonomy.lessons` (else `autonomy.default`) from `open-skills.local.yml` in
your skills folder; an `autonomy:` key in this folder's `config.local.yml` wins.
Missing means `ask`.
- `ask`: do the task, and ask before anything extra.
- `suggest`: do the task, and list small extra fixes in the summary without making them.
- `act`: merge duplicate bullets and bump `(seen N)` counts yourself. A rule diff still needs a yes.
- At every level: never push, delete, send, spend, publish or skip an approval on
  your own. Those always ask.
