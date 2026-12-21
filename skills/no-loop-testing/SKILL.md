---
name: no-loop-testing
description: Run tests without retry loops or output floods. Each test once, max 2 attempts, flakes to FLAKY.md, trimmed output, short summary.
---
# No-loop testing
- Compile first. Focused test per change; the full suite once at the end, not after small edits. Each test once.
- On failure read the failing assertion (grep it, don't dump the log). If it's your change, fix and rerun; max 2 attempts, then record and move on.
- Pipe all test/build output through tail -40 or grep -E "error|fail|FAIL" -m 30. Never paste full logs.
- Never edit a test, lower a threshold or skip a gate to get green.
- Passes on attempt 2 with no code change = flaky: append "- YYYY-MM-DD <test> — attempt 1 fail (<reason>), attempt 2 pass. <cause or unknown>" to repo-root FLAKY.md; don't call it a clean pass.
- Summary: "Tests: n pass, n fail, n flaky, n not run" plus one line per FAIL/NOT RUN. Never imply a pass; say if the full suite wasn't re-run after a fix.
