"""Neechy v3 text as SVG paths (outlined, no font needed). Data from neechy-v3.json (export_glyphs.py)."""
import json, os
D = json.load(open(os.path.join(os.path.dirname(os.path.abspath(__file__)), 'neechy-v3.json')))
STOPS = [(0, '#d3eef9'), (0.07, '#62c4ee'), (0.3, '#009bd3'), (0.37, '#1a94cc'), (0.425, '#7d7aa6'),
         (0.455, '#c81a4b'), (0.49, '#e2523c'), (0.56, '#f1701f'), (0.74, '#f58a3c'), (1, '#fde0cb')]
BLUE, ORANGE = '#019ad0', '#f37721'
def f(v): return ('%.1f' % v).rstrip('0').rstrip('.')
def pd(cmds, dx):
    out = []
    for c in cmds:
        op, pts = c[0], c[1:]
        if op == 'Q' and len(pts) > 2:   # implied on-curve points between off-curves
            for i in range(len(pts) - 1):
                p = pts[i]; q = pts[i + 1] if i + 1 == len(pts) - 1 else [(pts[i][0] + pts[i + 1][0]) / 2, (pts[i][1] + pts[i + 1][1]) / 2]
                out.append('Q%s %s %s %s' % (f(p[0] + dx), f(p[1]), f(q[0] + dx), f(q[1])))
        else:
            out.append(op + ' '.join('%s %s' % (f(p[0] + dx), f(p[1])) for p in pts))
    return ''.join(out)
def layout(s):
    """[(glyph, x)] in font units and total advance."""
    x, prev, out = 0, None, []
    for ch in s:
        g = D['cmap'].get(str(ord(ch)))
        if g is None: continue
        if prev: x += D['kern'].get(prev + ' ' + g, 0)
        out.append((g, x)); x += D['glyphs'][g]['adv']; prev = g
    return out, x
def word_paths(s, x0=0):
    lay, w = layout(s)
    dark = ''.join(pd(D['glyphs'][g]['dark'], x + x0) for g, x in lay)
    fill = ''.join(pd(D['glyphs'][g]['fill'], x + x0) for g, x in lay)
    return dark, fill, w
