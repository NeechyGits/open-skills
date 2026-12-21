"""Export Neechy v3 glyph outlines (dark outline layer + fill layer), advances and kerning to neechy-v3.json.
Used by the banner script (SVG paths) and the Swift renderer. Run: python3 export_glyphs.py"""
import json, os
from fontTools.ttLib import TTFont
from fontTools.pens.recordingPen import RecordingPen
SRC = os.path.expanduser('~/Developer/neechy-font/dist-fonts-v3/NeechyFont-Blue.ttf')
f = TTFont(SRC); gs = f.getGlyphSet(); cmap = f.getBestCmap(); hm = f['hmtx']
def rec(name):
    p = RecordingPen(); gs[name].draw(p); out = []
    for op, pts in p.value:
        out.append([{'moveTo': 'M', 'lineTo': 'L', 'qCurveTo': 'Q', 'curveTo': 'C', 'closePath': 'Z', 'endPath': 'Z'}[op]] + [list(map(float, q)) for q in pts])
    return out
glyphs = {}
for cp, n in cmap.items():
    if n in glyphs: continue
    glyphs[n] = {'adv': hm[n][0], 'dark': rec(n), 'fill': rec(n + '.fill') if (n + '.fill') in gs else rec(n)}
kern = {}
for lk in f['GPOS'].table.LookupList.Lookup:
    for st in lk.SubTable:
        if getattr(st, 'Format', 0) == 1 and hasattr(st, 'PairSet'):
            for a, ps in zip(st.Coverage.glyphs, st.PairSet):
                for r in ps.PairValueRecord:
                    v = getattr(r.Value1, 'XAdvance', 0) or 0
                    if v: kern[a + ' ' + r.SecondGlyph] = v
        elif getattr(st, 'Format', 0) == 2:
            c1 = st.ClassDef1.classDefs; c2 = st.ClassDef2.classDefs
            for a in st.Coverage.glyphs:
                row = st.Class1Record[c1.get(a, 0)]
                for b in glyphs:
                    v = getattr(row.Class2Record[c2.get(b, 0)].Value1, 'XAdvance', 0) or 0
                    if v: kern[a + ' ' + b] = v
json.dump({'upm': 1000, 'cap': 698, 'asc': 830, 'desc': -240,
           'cmap': {str(k): v for k, v in cmap.items()}, 'glyphs': glyphs, 'kern': kern}, open('neechy-v3.json', 'w'))
print(len(glyphs), 'glyphs', len(kern), 'kern pairs')
