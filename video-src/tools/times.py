#!/usr/bin/env python3
"""times.py WHERE id... : print sample times from `render timeline` (WHERE = mid | end | early). Run from src/."""
import subprocess, sys
where, ids = sys.argv[1], sys.argv[2:]
rows = {}
for l in subprocess.run(["./render", "timeline"], capture_output=True, text=True).stdout.splitlines():
    p = l.split()
    if len(p) == 3 and p[2] != "": rows[p[2]] = (float(p[0]), float(p[1]))
out = []
for i in ids:
    for k, (s, n) in rows.items():
        if k.startswith(i):
            out.append(s + {"mid": n * 0.45, "end": n - 0.9, "early": min(3.0, n * 0.3)}[where])
print(" ".join("%.2f" % t for t in out))
