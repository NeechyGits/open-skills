#!/bin/sh
# Smoke test for the installers, using the zips in dist-zips/ and a throwaway HOME.
# Never writes to your real home. Run python3 scripts/build-zips.py first.
# Usage: sh scripts/test-install.sh
set -u

root=$(cd "$(dirname "$0")/.." && pwd)
real_home=$HOME
tmp=$(mktemp -d)
HOME="$tmp/home"; export HOME
mkdir -p "$HOME" "$tmp/all" "$tmp/one"
[ "$HOME" != "$real_home" ] || { echo "refusing to run against the real home"; exit 1; }
touch "$tmp/marker"
echo "temp HOME: $HOME"

fails=0
check() { if eval "$2"; then echo "PASS  $1"; else echo "FAIL  $1"; fails=$((fails + 1)); fi; }
count() { ls -d $1 2>/dev/null | wc -l | tr -d ' '; }
sk="$HOME/.claude/skills"; bk="$HOME/.claude/skills-backups"

# 1-3: all-in-one zip, first install
unzip -q "$root/dist-zips/open-skills-all.zip" -d "$tmp/all"
all="$tmp/all/open-skills-all"
check "Install.command and install.sh are executable after unzip" '[ -x "$all/Install.command" ] && [ -x "$all/install.sh" ]'
check "zip has INSTALL.txt, LICENSE, install.ps1, shared example config" '[ -f "$all/open-skills.example.yml" ] && [ -f "$all/INSTALL.txt" ] && [ -f "$all/LICENSE" ] && [ -f "$all/install.ps1" ]'
NONINTERACTIVE=1 "$all/install.sh" >"$tmp/run1.log" 2>&1
check "first run exits 0" "[ $? = 0 ]"
check "14 skills landed, each with SKILL.md" '[ "$(count "$sk/*/SKILL.md")" = 14 ]'
check "first run made no backups" '[ ! -e "$bk" ]'

# 4: second run backs up, does not overwrite
echo "edited by test" >>"$sk/lessons/SKILL.md"
echo "mine: yes" >"$sk/brief-writer/config.local.yml"
sh "$all/install.sh" --yes >"$tmp/run2.log" 2>&1
check "second run exits 0" "[ $? = 0 ]"
check "second run: 14 backups beside the skills folder" '[ "$(count "$bk/*.bak-*/SKILL.md")" = 14 ]'
check "second run: still exactly 14 skills, no backups inside the skills folder" '[ "$(count "$sk/*/SKILL.md")" = 14 ]&& [ "$(count "$sk/*.bak-*")" = 0 ]'
check "edited copy kept in the backup, fresh copy installed" 'grep -q "edited by test" "$bk"/lessons.bak-*/SKILL.md && ! grep -q "edited by test" "$sk/lessons/SKILL.md"'
check "config.local.yml carried over" 'grep -q "mine: yes" "$sk/brief-writer/config.local.yml"'

# Single-skill zip through Install.command (no terminal: takes the defaults)
unzip -q "$root/dist-zips/token-saver.zip" -d "$tmp/one"
one="$tmp/one/open-skills-token-saver"
check "single zip: installers executable" '[ -x "$one/Install.command" ] && [ -x "$one/install.sh" ]'
"$one/Install.command" </dev/null >"$tmp/run3.log" 2>&1
check "single zip: Install.command exits 0" "[ $? = 0 ]"
check "single zip: token-saver reinstalled with a second backup" '[ -f "$sk/token-saver/SKILL.md" ] && [ "$(count "$bk/token-saver.bak-*")" = 2 ]'

# Answering the questions: skills 2 and "lessons", into a chosen folder
printf '2 lessons\n4\n%s\n' "$HOME/picked folder" | sh "$all/install.sh" >"$tmp/run4.log" 2>&1
check "prompts: picked skills go to the chosen folder" '[ "$(ls "$HOME/picked folder" | tr "\n" " ")" = "brief-writer lessons " ]'

# 5: nothing written to the real home
new=$(find "$real_home/.claude/skills/" "$real_home/.claude/skills-backups/" "$real_home/.cursor/skills/" -newer "$tmp/marker" 2>/dev/null)
check "real ~/.claude/skills and ~/.cursor/skills untouched" '[ -z "$new" ]'

echo "logs: $tmp/run*.log (temp dir left in place)"
[ "$fails" = 0 ] && echo "ALL PASS" || echo "$fails FAILED"
[ "$fails" = 0 ]
