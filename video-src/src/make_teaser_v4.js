// Builds docs/teaser.gif (640x360, silent) from frames drawn by `./render teaser _wip/teaser` (Neechy v3 titles).
// The colour reduction and GIF writer are the explainer-v3 ones (plain Node, no installs). Run: node make_teaser_v4.js
const fs = require('fs'), path = require('path');
const { decode } = require('../sting/png.js');
const here = __dirname, W = 640, H = 360, TRANS = 255, dir = path.join(here, '_wip', 'teaser');
const files = fs.readdirSync(dir).filter(f => /^f\d+\.png$/.test(f)).sort();
const shots = files.map((f, i) => [path.join(dir, f), i < 34 ? (i === 33 ? 40 : 10) : i < 36 ? 140 : (i === files.length - 1 ? 200 : 75)]);
const frames = shots.map(([file]) => {
  const img = decode(file), out = new Uint8Array(W * H * 3);
  if (img.width !== W || img.height !== H) throw new Error('size ' + file);
  for (let i = 0; i < W * H; i++) for (let c = 0; c < 3; c++) out[i * 3 + c] = img.data[i * 4 + c];
  return out;
});

// 255 colours for the whole film (median cut over a 32x32x32 colour count), one slot kept for "unchanged"
const count = new Float64Array(32768);
for (const f of frames) for (let i = 0; i < f.length; i += 3) count[(f[i] >> 3) << 10 | (f[i + 1] >> 3) << 5 | f[i + 2] >> 3]++;
let boxes = [[]];
for (let k = 0; k < 32768; k++) if (count[k]) boxes[0].push([k >> 10, (k >> 5) & 31, k & 31, Math.sqrt(count[k])]);
const span = (b, c) => { let lo = 99, hi = -1; for (const e of b) { if (e[c] < lo) lo = e[c]; if (e[c] > hi) hi = e[c]; } return hi - lo; };
while (boxes.length < 255) {
  let best = -1, score = 0, axis = 0;
  boxes.forEach((b, n) => {
    if (b.length < 2) return;
    const w = b.reduce((s, e) => s + e[3], 0);
    for (let c = 0; c < 3; c++) { const sc = span(b, c) * Math.sqrt(w); if (sc > score) { score = sc; best = n; axis = c; } }
  });
  if (best < 0) break;
  const b = boxes[best].sort((p, q) => p[axis] - q[axis]), half = b.reduce((s, e) => s + e[3], 0) / 2;
  let acc = 0, cut = 1;
  for (let i = 0; i < b.length - 1; i++) { acc += b[i][3]; cut = i + 1; if (acc >= half) break; }
  boxes.splice(best, 1, b.slice(0, cut), b.slice(cut));
}
const pal = new Uint8Array(768);
boxes.forEach((b, n) => {
  const w = b.reduce((s, e) => s + e[3], 0);
  for (let c = 0; c < 3; c++) pal[n * 3 + c] = Math.min(255, b.reduce((s, e) => s + (e[c] * 8 + 4) * e[3], 0) / w);
});
const nearest = new Uint8Array(32768);
for (let k = 0; k < 32768; k++) {
  if (!count[k]) continue;
  const r = (k >> 10) * 8 + 4, g = ((k >> 5) & 31) * 8 + 4, b = (k & 31) * 8 + 4;
  let bd = 1e9;
  for (let n = 0; n < boxes.length; n++) { const d = (pal[n * 3] - r) ** 2 + (pal[n * 3 + 1] - g) ** 2 + (pal[n * 3 + 2] - b) ** 2; if (d < bd) { bd = d; nearest[k] = n; } }
}
const indexed = frames.map(f => { const o = new Uint8Array(W * H); for (let i = 0; i < o.length; i++) o[i] = nearest[(f[i * 3] >> 3) << 10 | (f[i * 3 + 1] >> 3) << 5 | f[i * 3 + 2] >> 3]; return o; });

function lzw(px) {                                  // GIF's packing, 8-bit pixels
  const out = []; let cur = 0, bits = 0, size = 9, next = 258, table = new Map();
  const emit = code => { cur |= code << bits; bits += size; while (bits >= 8) { out.push(cur & 255); cur >>>= 8; bits -= 8; } };
  emit(256);
  let prefix = px[0];
  for (let i = 1; i < px.length; i++) {
    const key = prefix << 8 | px[i], hit = table.get(key);
    if (hit !== undefined) { prefix = hit; continue; }
    emit(prefix);
    if (next === 4096) { emit(256); next = 258; size = 9; table = new Map(); }
    else { if (next >= (1 << size)) size++; table.set(key, next++); }
    prefix = px[i];
  }
  emit(prefix); emit(257);
  if (bits > 0) out.push(cur & 255);
  return out;
}
const parts = [Buffer.from('GIF89a', 'latin1'), Buffer.from([W & 255, W >> 8, H & 255, H >> 8, 0xf7, 0, 0]), Buffer.from(pal),
  Buffer.from([0x21, 0xff, 11]), Buffer.from('NETSCAPE2.0', 'latin1'), Buffer.from([3, 1, 0, 0, 0])];
let shown = null;
const rects = [];
indexed.forEach((f, n) => {
  let x0 = 0, y0 = 0, x1 = W - 1, y1 = H - 1, px = f, clear = false;
  if (shown) {                                     // only send the box that changed; same pixels become "unchanged"
    x0 = W; y0 = H; x1 = -1; y1 = -1;
    for (let y = 0; y < H; y++) for (let x = 0; x < W; x++) if (f[y * W + x] !== shown[y * W + x]) { if (x < x0) x0 = x; if (x > x1) x1 = x; if (y < y0) y0 = y; if (y > y1) y1 = y; }
    if (x1 < 0) { x0 = y0 = x1 = y1 = 0; }
    px = new Uint8Array((x1 - x0 + 1) * (y1 - y0 + 1)); clear = true;
    for (let y = y0; y <= y1; y++) for (let x = x0; x <= x1; x++) { const v = f[y * W + x]; px[(y - y0) * (x1 - x0 + 1) + x - x0] = v === shown[y * W + x] ? TRANS : v; }
  }
  const w = x1 - x0 + 1, h = y1 - y0 + 1, d = shots[n][1], data = lzw(px);
  parts.push(Buffer.from([0x21, 0xf9, 4, 4 | (clear ? 1 : 0), d & 255, d >> 8, TRANS, 0,
    0x2c, x0 & 255, x0 >> 8, y0 & 255, y0 >> 8, w & 255, w >> 8, h & 255, h >> 8, 0, 8]));
  for (let i = 0; i < data.length; i += 255) { const c = data.slice(i, i + 255); parts.push(Buffer.from([c.length, ...c])); }
  parts.push(Buffer.from([0]));
  rects.push([x0, y0, w, h, clear]);
  shown = f;
});
parts.push(Buffer.from([0x3b]));
const outFile = path.join(here, '..', '..', 'docs', 'teaser.gif');
fs.writeFileSync(outFile, Buffer.concat(parts));

// ---- read it back: unpack every frame and compare with what was meant to be shown ----
const g = fs.readFileSync(outFile);
let p = 13 + 768, canvas = new Uint8Array(W * H), n = 0, bad = 0, total = 0;
while (g[p] !== 0x3b) {
  if (g[p] === 0x21 && g[p + 1] === 0xff) { p += 2; while (g[p]) p += g[p] + 1; p++; continue; }
  const transparent = g[p + 3] & 1; total += g[p + 4] | g[p + 5] << 8; p += 8;
  const x0 = g[p + 1] | g[p + 2] << 8, y0 = g[p + 3] | g[p + 4] << 8, w = g[p + 5] | g[p + 6] << 8, h = g[p + 7] | g[p + 8] << 8; p += 11;
  const bytes = []; while (g[p]) { for (let i = 1; i <= g[p]; i++) bytes.push(g[p + i]); p += g[p] + 1; } p++;
  const px = []; let cur = 0, bits = 0, size = 9, next = 258, prev = null, bi = 0; const table = [];
  for (;;) {
    while (bits < size) { cur |= bytes[bi++] << bits; bits += 8; }
    const code = cur & ((1 << size) - 1); cur >>>= size; bits -= size;
    if (code === 256) { size = 9; next = 258; prev = null; continue; }
    if (code === 257) break;
    const str = code < 256 ? [code] : code < next ? table[code] : prev.concat(prev[0]);
    for (const v of str) px.push(v);
    if (prev && next < 4096) { table[next++] = prev.concat(str[0]); if (next >= (1 << size) && size < 12) size++; }
    prev = str;
  }
  if (px.length !== w * h) bad++;
  for (let y = 0; y < h; y++) for (let x = 0; x < w; x++) { const v = px[y * w + x]; if (!(transparent && v === TRANS)) canvas[(y0 + y) * W + x0 + x] = v; }
  for (let i = 0; i < W * H; i++) if (canvas[i] !== indexed[n][i]) { bad++; break; }
  n++;
}
console.log('teaser.gif', n, 'frames,', (total / 100).toFixed(1) + ' s,', (g.length / 1048576).toFixed(2) + ' MB,', bad ? bad + ' FRAMES WRONG' : 'read-back check: all frames match');
