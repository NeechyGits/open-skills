#!/bin/sh
# Open Skills installer for Codex on macOS and Linux. No sudo, no network.
# Usage: sh install.sh [--yes] [--dest FOLDER] [skill-name ...]
#   --yes (or NONINTERACTIVE=1)  install every skill here into ~/.agents/skills, no questions
#   --dest FOLDER                install into FOLDER instead
# A skill that is already installed is moved to <skills folder>-backups/ first, never deleted.
set -eu

here=$(cd "$(dirname "$0")" && pwd)
yes=${NONINTERACTIVE:-0}; dest_arg=""; picked=""
while [ $# -gt 0 ]; do
  case $1 in
    -y|--yes) yes=1 ;;
    --dest) [ $# -ge 2 ] || { echo "--dest needs a folder" >&2; exit 2; }; dest_arg=$2; shift ;;
    -h|--help) sed -n '2,6p' "$0" | sed 's/^# \{0,1\}//'; exit 0 ;;
    -*) echo "Unknown option: $1 (try --help)" >&2; exit 2 ;;
    *) picked="$picked $1" ;;
  esac
  shift
done

# Skill folders sit next to this file (single-skill zip), under skills/ (all-in-one zip),
# or under ../skills (a copy of the repo).
src=""
for r in "$here" "$here/skills" "$here/../skills"; do
  for f in "$r"/*/SKILL.md; do
    if [ -f "$f" ]; then src=$r; break 2; fi
  done
done
[ -n "$src" ] || { echo "No skill folders (with a SKILL.md) found next to this installer." >&2; exit 1; }
all=$(cd "$src" && for f in */SKILL.md; do if [ -f "$f" ]; then echo "${f%/SKILL.md}"; fi; done)
total=0; for s in $all; do total=$((total + 1)); done

if [ "$yes" != 1 ] && [ -z "$picked" ] && [ "$total" -gt 1 ]; then
  echo "Skills in this pack:"
  n=0; for s in $all; do n=$((n + 1)); echo "  $n) $s"; done
  printf 'Install which? Numbers or names, separated by spaces [all]: '
  read ans || ans=""
  for a in $ans; do
    case $a in
      all) picked=""; break ;;
      *[!0-9]*) picked="$picked $a" ;;
      *) s=$(echo "$all" | sed -n "${a}p" 2>/dev/null) || s=""
         [ -n "$s" ] || { echo "There is no skill number $a." >&2; exit 2; }
         picked="$picked $s" ;;
    esac
  done
fi
[ -n "$picked" ] || picked=$all
for s in $picked; do
  case $s in */*) ok=0 ;; *) [ -f "$src/$s/SKILL.md" ] && ok=1 || ok=0 ;; esac
  [ "$ok" = 1 ] || { echo "No such skill in this pack: $s" >&2; exit 2; }
done

stamp=$(date +%Y%m%d-%H%M%S)
install_to() {
  dest=${1%/}
  mkdir -p "$dest"
  echo "Installing into $dest"
  for s in $picked; do
    bak=""
    if [ -e "$dest/$s" ] || [ -L "$dest/$s" ]; then
      # Backups live beside the skills folder, so Codex never loads them as duplicate skills.
      mkdir -p "$dest-backups"
      bak="$dest-backups/$s.bak-$stamp"; n=1
      while [ -e "$bak" ]; do n=$((n + 1)); bak="$dest-backups/$s.bak-$stamp-$n"; done
      mv "$dest/$s" "$bak"
      echo "  backed up existing $s -> $bak"
    fi
    cp -R "$src/$s" "$dest/$s"
    # Carry over the user's personal config, if they had one.
    if [ -n "$bak" ] && [ -f "$bak/config.local.yml" ] && [ ! -e "$dest/$s/config.local.yml" ]; then
      cp "$bak/config.local.yml" "$dest/$s/"
      echo "  kept your $s/config.local.yml"
    fi
    echo "  installed $s"
  done
}

if [ -n "$dest_arg" ]; then
  install_to "$dest_arg"
elif [ "$yes" = 1 ]; then
  install_to "$HOME/.agents/skills"
else
  echo "Install where?"
  echo "  1) $HOME/.agents/skills  (Codex, user-level, default)"
  echo "  2) $PWD/.agents/skills  (Codex, this project)"
  echo "  3) both"
  echo "  4) another folder"
  printf 'Choice [1]: '
  read choice || choice=""
  case $choice in
    2) install_to "$PWD/.agents/skills" ;;
    3) install_to "$HOME/.agents/skills"; install_to "$PWD/.agents/skills" ;;
    4) printf 'Folder path: '
       read p || p=""
       [ -n "$p" ] || { echo "No folder given. Nothing installed." >&2; exit 2; }
       case $p in "~"*) p=$HOME${p#"~"} ;; esac
       install_to "$p" ;;
    *) install_to "$HOME/.agents/skills" ;;
  esac
fi

echo "Done. Codex picks up new skills automatically. If one does not appear, restart Codex, then mention it with $ and the skill name."
