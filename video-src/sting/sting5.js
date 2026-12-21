// Neech Media logo sting, drawn frame by frame with plain Node (no installs).
//
//   dust swirls in -> pulls into a sideways twister that follows the NM mark
//   -> the twister tightens onto the logo -> the logo fills with air and settles
//   -> the three rings draw themselves round, one after another.
//
// Run:  node sting.js            (all frames, into frames/ and frames-alpha/, plus check-sheet.png)
//       node sting.js --sheet    (only the check frames, into check-sheet.png)
const path = require('path'), fs = require('fs');
const { decode, encode } = require('./png.js');
// v5: the original sting, at native 4K and placed where the explainer's intro logo sits
// (centre 960,430, 560 wide in 1080p design space). Only the NM gets the twister and the dust;
// the NEECH MEDIA words and the rings arrive with the original pop and ring draw-on.

const S = +(process.env.SCALE || 2), W = 1920 * S, H = 1080 * S, FPS = 30, DUR = 3.6, NF = Math.round(DUR * FPS);
const LOGO = 560 * S, K = LOGO / 1080, OX = 960 * S - LOGO / 2, OY = 430 * S - LOGO / 2;   // logo size and place on screen
const DC = 800 / 560;                          // dust spread: same screen size as the original sting
const C = 540;                                   // logo centre, in logo pixels
const R_DISC = 470, R_RED = 492.5, R_CYAN = 510; // ring edges measured from the logo file
const SHEET = [4, 14, 24, 34, 42, 50, 57, 62, 66, 71, 77, 83, 90, 96, 101, 107];
const sheetOnly = process.argv.includes('--sheet');
const here = __dirname;

// ---------- helpers ----------
let seed = 20261204;
function rnd() { seed = (seed + 0x6d2b79f5) | 0; let t = Math.imul(seed ^ (seed >>> 15), 1 | seed); t = (t + Math.imul(t ^ (t >>> 7), 61 | t)) ^ t; return ((t ^ (t >>> 14)) >>> 0) / 4294967296; }
const clamp = (v, a = 0, b = 1) => v < a ? a : v > b ? b : v;
const smooth = (a, b, v) => { const x = clamp((v - a) / (b - a)); return x * x * (3 - 2 * x); };
const lerp = (a, b, k) => a + (b - a) * k;

// ---------- the logo, split into parts ----------
const L = decode(path.join(here, '..', '..', 'assets', 'neech-media-logo.png'));
const LW = L.width, ld = L.data;
const lp = new Float32Array(LW * LW * 4);        // colour times alpha, 0..1
const letterA = new Float32Array(LW * LW);       // 1 where lettering (and its outline and shadow) sits on the disc
const depth = new Float32Array(LW * LW);         // how far inside the lettering a pixel is, in pixels
for (let y = 0; y < LW; y++) for (let x = 0; x < LW; x++) {
  const i = y * LW + x, o = i * 4, a = ld[o + 3] / 255;
  lp[o] = ld[o] / 255 * a; lp[o + 1] = ld[o + 1] / 255 * a; lp[o + 2] = ld[o + 2] / 255 * a; lp[o + 3] = a;
  if (Math.hypot(x + 0.5 - C, y + 0.5 - C) < 466) {
    const diff = Math.abs(ld[o] - 51) + Math.abs(ld[o + 1] - 51) + Math.abs(ld[o + 2] - 51);
    letterA[i] = clamp((diff - 12) / 40);
  }
}
{ // two-pass distance map (3 for a step, 4 for a diagonal)
  const BIG = 1e6;
  for (let i = 0; i < LW * LW; i++) depth[i] = letterA[i] > 0.5 ? BIG : 0;
  for (let y = 1; y < LW - 1; y++) for (let x = 1; x < LW - 1; x++) {
    const i = y * LW + x; let d = depth[i]; if (!d) continue;
    d = Math.min(d, depth[i - 1] + 3, depth[i - LW] + 3, depth[i - LW - 1] + 4, depth[i - LW + 1] + 4); depth[i] = d;
  }
  for (let y = LW - 2; y > 0; y--) for (let x = LW - 2; x > 0; x--) {
    const i = y * LW + x; let d = depth[i]; if (!d) continue;
    d = Math.min(d, depth[i + 1] + 3, depth[i + LW] + 3, depth[i + LW + 1] + 4, depth[i + LW - 1] + 4); depth[i] = d;
  }
  for (let i = 0; i < LW * LW; i++) depth[i] /= 3;
}
// The twister's outline: middle line and half-height of the NM mark for each column.
const X0 = 195, X1 = 885;
const midY = new Float32Array(LW), halfH = new Float32Array(LW);
{
  const top = new Float32Array(LW), bot = new Float32Array(LW);
  for (let x = X0; x <= X1; x++) {
    let t = -1, b = -1;
    for (let y = 80; y < 1000; y++) {
      if (x > 515 && y > 535) break;             // the NEECH MEDIA words are not part of the twister
      if (letterA[y * LW + x] > 0.5) { if (t < 0) t = y; b = y; }
    }
    top[x] = t < 0 ? 400 : t; bot[x] = b < 0 ? 440 : b;
  }
  for (let x = 0; x < LW; x++) {
    let st = 0, sb = 0, n = 0;
    for (let k = -55; k <= 55; k++) { const xx = clamp(x + k, X0, X1); st += top[xx]; sb += bot[xx]; n++; }
    midY[x] = (st + sb) / (2 * n); halfH[x] = Math.max(48, (sb - st) / (2 * n) * 1.06);
  }
}

// ---------- the dust ----------
const PAL = [[0, 155, 211, 0.30], [241, 90, 36, 0.28], [210, 31, 81, 0.20], [158, 16, 54, 0.08], [150, 222, 246, 0.08], [253, 204, 172, 0.06]];
const NP = 5200, P = [];
for (let n = 0; n < NP; n++) {
  let tx, ty;
  if (rnd() < 0.82) {                            // lands on the coloured lettering
    for (;;) {
      tx = 80 + rnd() * 920; ty = 80 + rnd() * 920;
      const i = (ty | 0) * LW + (tx | 0);
      if (tx > 515 && ty > 535) continue;           // v5: no dust on the NEECH MEDIA words
      if (letterA[i] > 0.6 && ld[i * 4] + ld[i * 4 + 1] + ld[i * 4 + 2] > 200) break;
    }
  } else { const a = rnd() * Math.PI * 2, r = 440 + rnd() * 26; tx = C + r * Math.cos(a); ty = C + r * Math.sin(a); }
  let pick = rnd(), col = PAL[0];
  for (const c of PAL) { if (pick < c[3]) { col = c; break; } pick -= c[3]; }
  const haze = rnd() < 0.05;
  P.push({
    tx, ty, col, haze,
    hx: clamp(tx, X0, X1) + (rnd() - 0.5) * 50,   // place along the twister
    // most specks ride one of three spiral arms, so the twister shows its turn
    rho: 1 - 0.5 * rnd() * rnd(), th: rnd() < 0.72 ? Math.floor(rnd() * 3) * 2.094 + (rnd() + rnd() - 1) * 0.55 : rnd() * Math.PI * 2,
    R0: 110 + 520 * Math.sqrt(rnd()), ph: rnd() * Math.PI * 2,
    a0: rnd() * 0.4, b0: 0.15 + rnd() * 0.45, c0: 1.55 + rnd() * 0.22, out: 2.4 + rnd() * 0.35,
    sig: haze ? 12 + rnd() * 9 : 1.3 + 2.6 * rnd() * rnd(), amp: haze ? 0.06 : 0.65 + 0.35 * rnd(),
    tf: 7 + rnd() * 14, tp: rnd() * 6.28, star: !haze && rnd() < 0.07,
  });
}

const buf = new Float32Array(W * H * 4);
function splat(x, y, sig, r, g, b, A, core) {
  const R = Math.ceil(sig * 3), x0 = Math.max(0, Math.floor(x - R)), x1 = Math.min(W - 1, Math.ceil(x + R));
  const y0 = Math.max(0, Math.floor(y - R)), y1 = Math.min(H - 1, Math.ceil(y + R));
  const k = -1 / (2 * sig * sig), kc = -1 / (2 * sig * sig * 0.2);
  for (let py = y0; py <= y1; py++) for (let px = x0; px <= x1; px++) {
    const dx = px + 0.5 - x, dy = py + 0.5 - y, d2 = dx * dx + dy * dy;
    const gq = Math.exp(d2 * k) * A, w = core ? Math.exp(d2 * kc) * A * core : 0, o = (py * W + px) * 4;
    buf[o] += r * gq + w; buf[o + 1] += g * gq + w; buf[o + 2] += b * gq + w; buf[o + 3] += gq * 0.85 + w;
  }
}
function glint(x, y, len, r, g, b, A) {           // a small four-point sparkle
  for (let k = -len; k <= len; k++) {
    const f = A * (1 - Math.abs(k) / (len + 1)) ** 2;
    for (const [px, py] of [[Math.round(x + k), Math.round(y)], [Math.round(x), Math.round(y + k)]]) {
      if (px < 0 || py < 0 || px >= W || py >= H) continue;
      const o = (py * W + px) * 4;
      buf[o] += (r * 0.5 + 0.5) * f; buf[o + 1] += (g * 0.5 + 0.5) * f; buf[o + 2] += (b * 0.5 + 0.5) * f; buf[o + 3] += f;
    }
  }
}
function dustAt(p, t) {                           // where one speck is at time t: [x, y, front]
  const R = p.R0 * (1 - 0.22 * smooth(0, 1.4, t)), f = p.ph + 1.6 * t;
  const dx = OX + LOGO / 2 + 1.5 * R * S * Math.cos(f), dy = OY + LOGO / 2 + 0.82 * R * S * Math.sin(f);
  const xi = clamp(Math.round(p.hx), 0, LW - 1), rad = halfH[xi] * 1.2;
  const ang = p.th + 9.4 * t * (1 + 0.7 * (1 - rad / 340)) + 5 * (p.hx - X0) / 700 + 7 * smooth(1.5, 2.2, t) ** 2;
  const sway = 16 * Math.sin(6.28 * (1.3 * t - 1.5 * (p.hx - X0) / 700));
  const hx = OX + K * (p.hx + 0.17 * rad * p.rho * Math.cos(ang)), hy = OY + K * (midY[xi] + sway + rad * p.rho * Math.sin(ang));
  const w1 = smooth(p.b0, p.b0 + 0.65, t), w2 = smooth(p.c0, p.c0 + 0.5, t);
  return [lerp(lerp(dx, hx, w1), OX + K * p.tx, w2), lerp(lerp(dy, hy, w1), OY + K * p.ty, w2), 0.5 + 0.5 * Math.cos(ang) * w1 * (1 - w2)];
}

// ---------- one frame ----------
function logoPx(qx, qy, out) {                    // smooth lookup of colour, lettering and depth
  const x = clamp(qx - 0.5, 0, LW - 1.001), y = clamp(qy - 0.5, 0, LW - 1.001), xi = x | 0, yi = y | 0, fx = x - xi, fy = y - yi;
  const i = yi * LW + xi, w00 = (1 - fx) * (1 - fy), w10 = fx * (1 - fy), w01 = (1 - fx) * fy, w11 = fx * fy;
  for (let c = 0; c < 4; c++) out[c] = lp[i * 4 + c] * w00 + lp[i * 4 + 4 + c] * w10 + lp[(i + LW) * 4 + c] * w01 + lp[(i + LW) * 4 + 4 + c] * w11;
  out[4] = letterA[i] * w00 + letterA[i + 1] * w10 + letterA[i + LW] * w01 + letterA[i + LW + 1] * w11;
  out[5] = depth[i] * w00 + depth[i + 1] * w10 + depth[i + LW] * w01 + depth[i + LW + 1] * w11;
}
const RING_T = [[2.5, 2.98], [2.66, 3.14], [2.82, 3.3]];   // orange, red, cyan
const RING_MID = [481, 501, 521], RING_COL = [[241, 90, 36], [210, 31, 81], [0, 155, 211]];
function render(t) {
  buf.fill(0);
  const tau = t - 2.02, live = tau > 0 && tau < 1.15;
  const s = live ? 1 - 0.16 * Math.exp(-5.5 * tau) * Math.cos(11 * tau) : tau <= 0 ? 0.84 : 1;   // soft spring
  const q = live ? 0.03 * Math.exp(-5 * tau) * Math.sin(11 * tau) : 0;                              // jelly wobble
  const bulge = live ? 0.1 * Math.exp(-4.5 * tau) * Math.sin(9 * tau) : 0;                          // puffed middle
  const sx = s * (1 + q), sy = s * (1 - q);
  const thin = 46 * (1 - smooth(0, 0.55, tau)) ** 1.6;          // how much of the lettering is still "flat"
  const innerOp = smooth(1.72, 2.12, t), lettersOp = smooth(2.0, 2.14, t);
  const prog = RING_T.map(([a, b]) => { const x = clamp((t - a) / (b - a)); return x < 0.5 ? 4 * x * x * x : 1 - ((-2 * x + 2) ** 3) / 2; });
  const o6 = new Float32Array(6);
  if (innerOp > 0) for (let py = OY; py < OY + LOGO; py++) for (let px = OX; px < OX + LOGO; px++) {
    const lx = (px + 0.5 - OX) / K, ly = (py + 0.5 - OY) / K, dx = lx - C, dy = ly - C, r = Math.hypot(dx, dy);
    if (r > 536) continue;
    let cr = 0, cg = 0, cb = 0, ca = 0;
    let qx = dx / sx, qy = dy / sy;
    const rho2 = (qx * qx + qy * qy) / (R_DISC * R_DISC);
    if (rho2 < 1) { const f = 1 - bulge * (1 - rho2); qx *= f; qy *= f; }
    const disc = clamp(R_DISC + 0.5 - Math.hypot(qx, qy));
    if (disc > 0) {
      logoPx(C + qx, C + qy, o6);
      let la = o6[4] * lettersOp, r1 = o6[0], g1 = o6[1], b1 = o6[2];
      if (thin > 0.01) {
        const rim = smooth(thin + 2, thin + 5.5, o6[5]);        // a dark outline rides the growing edge
        r1 = lerp(0.043, r1, rim); g1 = lerp(0.043, g1, rim); b1 = lerp(0.055, b1, rim);
        la *= smooth(thin - 1.5, thin + 1.5, o6[5]);
      }
      const k = disc * innerOp;
      cr = lerp(0.2, r1, la) * k; cg = lerp(0.2, g1, la) * k; cb = lerp(0.2, b1, la) * k; ca = k;
    }
    if (r >= R_DISC - 1) {                                      // rings, drawn clockwise from the top
      const ring = r < R_RED ? 0 : r < R_CYAN ? 1 : 2, p = prog[ring];
      if (p > 0) {
        let ang = Math.atan2(dx, -dy); if (ang < 0) ang += Math.PI * 2;
        const vis = (p >= 1 ? 1 : clamp((p * Math.PI * 2 - ang) / 0.03)) * clamp(r - (R_DISC - 1));
        if (vis > 0) { logoPx(lx, ly, o6); const a = o6[3] * vis; cr = o6[0] * vis + cr * (1 - a); cg = o6[1] * vis + cg * (1 - a); cb = o6[2] * vis + cb * (1 - a); ca = a + ca * (1 - a); }
      }
    }
    const o = (py * W + px) * 4; buf[o] = cr; buf[o + 1] = cg; buf[o + 2] = cb; buf[o + 3] = ca;
  }
  for (let k = 0; k < 3; k++) {                                 // a bright head leads each ring round
    const p = prog[k]; if (p <= 0 || p >= 1) continue;
    const A = Math.sqrt(Math.sin(Math.PI * p)), [r, g, b] = RING_COL[k].map(v => v / 255);
    for (let j = 0; j < 7; j++) {
      const ang = p * Math.PI * 2 - j * 0.03 / 1, x = OX + K * (C + RING_MID[k] * Math.sin(ang)), y = OY + K * (C - RING_MID[k] * Math.cos(ang));
      splat(x, y, (j ? 5 - j * 0.5 : 9) * S * 0.8, r, g, b, A * (j ? 0.5 - j * 0.06 : 0.9), j ? 0.3 : 0.9);
    }
    const ang = p * Math.PI * 2; glint(OX + K * (C + RING_MID[k] * Math.sin(ang)), OY + K * (C - RING_MID[k] * Math.cos(ang)), Math.round(26 * S * 0.8), r, g, b, A * 0.8);
  }
  for (const p of P) {
    const fade = smooth(p.a0, p.a0 + 0.35, t) * (1 - smooth(2.1, p.out, t));
    if (fade <= 0.003) continue;
    const tw = 0.62 + 0.38 * Math.sin(t * p.tf + p.tp), [r, g, b] = p.col;
    const trail = p.haze ? 1 : 5;
    for (let j = 0; j < trail; j++) {
      const [x, y, front] = dustAt(p, t - j * 0.011);
      const A = fade * p.amp * tw * (0.55 + 0.6 * front) * [1, 0.6, 0.38, 0.22, 0.12][j];
      splat(x, y, p.sig * S * K / (800 / 1080) * 1.0 * (0.85 + 0.35 * front), r / 255, g / 255, b / 255, A, p.haze ? 0 : 0.55);
      if (p.star && j === 0) glint(x, y, Math.round((7 + 9 * tw) * S * 0.8), r / 255, g / 255, b / 255, fade * tw * tw * 0.9);
    }
  }
}

// ---------- output ----------
const bg = new Float32Array(W * H * 3);
for (let y = 0; y < H; y++) for (let x = 0; x < W; x++) {
  const d = (x / W + y / H) / 2, v = 1 - 0.55 * clamp(Math.hypot((x - W / 2) / W, (y - H / 2) / H) * 1.5) ** 2, o = (y * W + x) * 3;
  bg[o] = lerp(12, 30, d) * v / 255; bg[o + 1] = lerp(15, 16, d) * v / 255; bg[o + 2] = lerp(30, 32, d) * v / 255;
}
const sheet = { cols: 4, w: W / 4, h: H / 4, data: null, n: 0 };
sheet.data = new Uint8Array(sheet.w * sheet.cols * sheet.h * Math.ceil(SHEET.length / sheet.cols) * 4).fill(255);
const solid = new Uint8Array(W * H * 4), clear = new Uint8Array(W * H * 4);
const OUTD = process.env.OUT || path.join(here, 'frames4k'); fs.mkdirSync(OUTD, { recursive: true });
for (let f = 0; f < NF; f++) {
  const onSheet = SHEET.includes(f);
  if (sheetOnly && !onSheet) continue;
  render(f === NF - 1 ? DUR : f / FPS);
  for (let i = 0, j = 0; i < W * H * 4; i += 4, j += 3) {
    const a = Math.min(1, buf[i + 3]), inv = a > 0 ? 255 / a : 0;
    for (let c = 0; c < 3; c++) {
      solid[i + c] = Math.min(255, (buf[i + c] + bg[j + c] * (1 - a)) * 255 + 0.5);
      clear[i + c] = Math.min(255, buf[i + c] * inv + 0.5);
    }
    solid[i + 3] = 255; clear[i + 3] = a * 255 + 0.5;
  }
  if (!sheetOnly) {
    const name = 'intro-' + String(f + 1).padStart(3, '0') + '.png';
    encode(path.join(OUTD, name), W, H, clear, true);
  }
  if (onSheet) {
    const cx = (sheet.n % sheet.cols) * sheet.w, cy = Math.floor(sheet.n / sheet.cols) * sheet.h, sw = sheet.w * sheet.cols; sheet.n++;
    for (let y = 0; y < sheet.h; y++) for (let x = 0; x < sheet.w; x++) for (let c = 0; c < 3; c++) {
      let sum = 0;
      for (let v = 0; v < 4; v++) for (let u = 0; u < 4; u++) sum += solid[((y * 4 + v) * W + x * 4 + u) * 4 + c];
      sheet.data[((cy + y) * sw + cx + x) * 4 + c] = sum / 16;
    }
  }
  if (f % 12 === 0) console.log('frame', f + 1, 'of', NF);
}
encode(path.join(here, sheetOnly ? 'check-sheet-1.png' : 'check-sheet.png'), sheet.w * sheet.cols, sheet.h * Math.ceil(SHEET.length / sheet.cols), sheet.data, false);
console.log('done', sheetOnly ? 'sheet only' : NF + ' frames');
