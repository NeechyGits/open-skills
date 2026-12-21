#!/bin/sh
# Cut one 1080p clip per skill or upgrade from the finished 4K master: tools/make-clips.sh MASTER.mov|mp4 OUTDIR
# Each clip is H.264 + AAC at 2.6 Mbps (well under 25 MB). Needs src/render and tools/vtool built.
HERE="$(cd "$(dirname "$0")" && pwd)"; MASTER="$1"; OUT="$2"; mkdir -p "$OUT"
cd "$HERE/../src" || exit 1
./render timeline | awk 'NF==3 && $3 ~ /^(0[3-9]|1[0-9])-/ {print $1, $2, $3}' | while read S L ID; do
  END=$(python3 -c "print(round($S + $L, 2))")
  "$HERE/vtool" "$MASTER" "$OUT/$ID.mp4" 2600000 "$S" "$END" 1920 1080 || exit 1
done
