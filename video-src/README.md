# video-src: the Open Skills explainer (v5)

Everything needed to rebuild the explainer film, minus the big intermediates (frames, segments, movs).

| Path | What |
|---|---|
| `src/*.swift` | The renderer (CoreGraphics, 1920x1080 design space drawn at 2x for 4K). `build.sh` compiles it. |
| `src/social.swift` | The 9:16 social cut (same scenes, panel zoomed, plain-English card). |
| `src/neechy-v3.json`, `src/logo-2048.png` | Neechy v3 glyph outlines and the logo used for titles and stings. |
| `sting/sting5.js` | The original Neech Media sting (dust swirl, NM twister, pop, rings) at native 4K. Writes `sting/frames4k/` (108 PNGs, ~250 MB, not tracked). `node sting5.js` |
| `sting/sting-*.wav` | Sting audio. |
| `narration/original/` | Lily's takes as generated (eleven_v3, voice `pFZP5JQG7iQjIQuC4Bku`). |
| `narration/warm/` | What the film uses: originals with warm EQ, light compression and 8% faster pace (no pitch shift). `CHAIN.txt` has the exact ffmpeg chain. |
| `narration/new-raw/` | The eight new Lily lines, raw (888 credits in total for the eight). |
| `narration/script.md` | Spoken text per scene (the renderer reads it for on-screen timing). |
| `tools/` | `render-all.sh` (4K in batches), `make-clips.sh` (per-skill clips), `vtool.swift` (re-encode, trim, resize; no ffmpeg on the Mac), `times.py`. |

Narration audio was generated on a paid ElevenLabs Creator plan (commercial licence included).

## Rebuild

```sh
cd video-src/sting && node sting5.js                # once, ~2 min
cd ../src && ./build.sh                              # swiftc
../tools/render-all.sh                               # out/master-4k.mov (nice 10, two batches at a time)
swiftc -O -o ../tools/vtool ../tools/vtool.swift
../tools/vtool ../out/master-4k.mov ../../release-assets/open-skills-explained.mp4 2400000   # release-asset copy, < 100 MiB
../tools/make-clips.sh ../out/master-4k.mov ../../docs/clips
./render social ../out/social.mov                    # then vtool it to mp4
```

Use `./render stills OUTDIR SCALE t1 t2 ...` to look at frames (SCALE 2 = 4K, 1 = 1080p, 0.3333 = 640).
