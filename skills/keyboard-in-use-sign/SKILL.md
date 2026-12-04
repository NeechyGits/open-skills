---
name: keyboard-in-use-sign
description: Show the on-screen KEYBOARD IN USE sign, with a short what and why, before any real keyboard or mouse automation (XCUITest, CGEvent, AppleScript keystrokes, any HID-style input), and take it down after. Use whenever a run will type, click or move the pointer on the person's Mac.
---

# Keyboard in use sign

Real input automation takes over the person's keyboard and mouse. To them it
looks broken. Put the sign up first, so they know a robot is typing, what it is
doing and why. The sign costs no tokens while it is up: it is held by a flag
file, not by a chat turn.

## What you need
The Keyboard Sign app is a separate project and is not included with this
skill. This skill only documents how to use its `kbsign` command. Install the
app yourself, then make sure `kbsign` is on the PATH or set `kbsign_bin` below.

## Config (optional)
Read `config.local.yml` next to this file if it exists. To make one, copy
`config.example.yml` to `config.local.yml` and set the keys you need.
- `kbsign_bin`: path to the `kbsign` tool. Default: `kbsign` on the PATH.
- `flag_file`: flag-file path. Default: the tool's own default, for example
  `~/.cache/kbsign/KEYBOARD-BUSY`.
  If you set it, pass it to the tool as the `KBSIGN_FLAG` environment variable.

## Rules
1. Before the first real key press, click or pointer move, run:
   `kbsign on "<what>" "<why>"`
2. As soon as the input is finished, run: `kbsign off`
3. Better, wrap the command so the sign always comes down, even on failure:
   `kbsign wrap "<what>" "<why>" -- <command>`
4. Keep the sign up only while input is really being sent. Batch the input into
   one short window. Do not leave it up while you think, build or read.
5. Always turn it off: on success, on failure, and before you stop. Then run
   `kbsign status` and check it says `sign: off`.
6. If the sign was already on when you started (`kbsign status` says `sign: on`),
   another run owns it. Wait, or leave it alone. Never turn off a sign you did
   not turn on.
7. Do not use the sign for work that sends no real input (builds, file edits,
   in-process or accessibility-action checks). Prefer those quieter methods
   when they can do the job.
8. If `kbsign` is missing or fails, say so in your report and carry on with the
   rest of your safety rules. Do not skip the warning silently.

## Writing the what and the why
- Two short, plain lines. Aim for under 60 characters each.
- What = the thing being done right now. Why = how it helps the person.
- Tone: calm, a little sci-fi, a little zen. Kind, never alarming.
- No names, paths, secrets, ticket numbers or jargon. It is shown on screen.

Good:
- `kbsign on "Calibrating the Video tab…" "Testing every button so you don't have to."`
- `kbsign on "Drifting through the menus…" "So nothing hides from you later."`
- `kbsign wrap "Aligning the export panel…" "One quiet check before you ship." -- ./run-ui-audit.sh`

Avoid:
- `kbsign on "Running XCUITest target 3 of 7 (retry)" "CI"` (jargon, no reason given)

## What the person sees
- On: a glowing sign, KEYBOARD IN USE, "It's not broken — a robot's typing!",
  then your what and why.
- Off: the sign floats away, then "All yours, captain! 🫡" for a moment.
- It never takes focus, never blocks clicks and needs no reply.

## Flag file
`kbsign` only writes and removes one small text file. Line 1 is the what, line 2
is the why; an empty file shows the default sign. Use the tool rather than
writing the file yourself, because the tool also starts the sign app.
