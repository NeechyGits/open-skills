"""Banner v7: OPEN SKILLS in Neechy v3, outlined as paths. Two looks:
  flat  = logo colours (OPEN #019ad0 blue, SKILLS #f37721 orange) with the thin black outline
  color = Neechy Color gradient, black outline
python3 make_banner.py preview   -> writes _wip/banner-{dark,light}-{flat,color}.svg
python3 make_banner.py apply LOOK -> patches assets/banner*.svg"""
import os, re, sys
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from neechy import word_paths, layout, STOPS, BLUE, ORANGE, f
HERE = os.path.dirname(os.path.abspath(__file__)); ASSETS = os.path.join(HERE, '..', '..', '..', 'assets')
X, TOP, CAP, MAXR = 346, 124, 92, 1035
def group(look, glow):
    d1, f1, w1 = word_paths('OPEN'); gap = 300
    d2, f2, w2 = word_paths('SKILLS', w1 + gap)
    W = w1 + gap + w2
    k = min(CAP / 698.0, (MAXR - X) / W)
    base = TOP + 698 * k
    grad = ''.join('<stop offset="%s" stop-color="%s"/>' % s for s in STOPS)
    g = ['  <g id="title-lettering" transform="translate(%s %s) scale(%s %s)">' % (X, f(base), round(k, 5), -round(k, 5)),
         '    <defs><linearGradient id="word" gradientUnits="userSpaceOnUse" x1="0" y1="700" x2="0" y2="-10">%s</linearGradient></defs>' % grad]
    if glow:
        g.append('    <g filter="url(#soft)" opacity="%s"><path fill="%s" d="%s"/><path fill="%s" d="%s"/></g>' % (
            glow, BLUE if look == 'flat' else 'url(#word)', f1, ORANGE if look == 'flat' else 'url(#word)', f2))
    g.append('    <path fill="#000000" fill-opacity="%s" transform="translate(-40 -55)" d="%s%s"/>' % (0.45 if glow > 0.2 else 0.22, d1, d2))
    g.append('    <path fill="#000000" d="%s%s"/>' % (d1, d2))
    if look == 'flat':
        g.append('    <path fill="%s" d="%s"/>\n    <path fill="%s" d="%s"/>' % (BLUE, f1, ORANGE, f2))
    else:
        g.append('    <path fill="url(#word)" d="%s%s"/>' % (f1, f2))
    g.append('  </g>')
    return '\n'.join(g) + '\n', X + W * k
def patch(src, dst, look, glow):
    s = open(src, encoding='utf-8').read()
    s = re.sub(r'<linearGradient id="word".*?</linearGradient>\n?', '', s, count=1, flags=re.S)
    grp, right = group(look, glow)
    s, n = re.subn(r'  <g id="title-lettering".*?\n  </g>\n', lambda m: grp, s, count=1, flags=re.S)
    assert n == 1, src
    open(dst, 'w', encoding='utf-8').write(s)
    print(os.path.basename(dst), look, 'right edge %.0f' % right)
if __name__ == '__main__':
    os.makedirs(os.path.join(HERE, '_wip'), exist_ok=True)
    if sys.argv[1] == 'preview':
        for look in ('flat', 'color'):
            for th, glow in (('dark', 0.35), ('light', 0.15)):
                patch(os.path.join(ASSETS, 'banner-%s.svg' % th), os.path.join(HERE, '_wip', 'banner-%s-%s.svg' % (th, look)), look, glow)
    else:
        look = sys.argv[2]
        for name, glow in (('banner.svg', 0.35), ('banner-dark.svg', 0.35), ('banner-light.svg', 0.15)):
            patch(os.path.join(ASSETS, name), os.path.join(ASSETS, name), look, glow)
