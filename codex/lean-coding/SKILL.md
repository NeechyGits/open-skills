---
name: lean-coding
description: Coding hygiene that cuts wasted tokens without lowering quality: find then ranged-read, trimmed test output, focused tests, feature guard.
---
# Lean coding
- Find with grep -n/glob, read only the line range. Over ~200 lines: never read in full. code-map skill handles navigation: query it first when the code location is unknown.
- Don't re-read files in context or files you just edited; don't repeat searches.
- Small targeted edits, not full-file rewrites. Batch independent calls. Subagents (Codex multi-agent) only to save main context.
- Build/test: compile first; pipe output through tail -40 or grep for errors. Read the failing assertion, not the log.
- Focused tests per change; the full suite once at the end, not after each small edit.
- Notes 1 line; final summary: changed, verified, left.
## Never cut
Design thinking, UX polish, accessibility, edge cases, real tests, careful commit messages, existing features.
## Feature guard
Never remove, hide or disable a feature, screen, setting or behaviour unless the instruction names it. For vague asks ("clean up", "simplify"), keep it, reorganise or restyle, and flag the ambiguity. Tokens never justify deleting code or tests. Quality beats token savings.
Autonomy: autonomy.lean-coding else default; missing = ask; act = also fix small in-scope slips and list them. Never push, delete, send, spend or publish unasked.

On a network or API drop, follow the network-drop-resilience skill (wait, retry 3 times, keep working offline, never change code for it).
