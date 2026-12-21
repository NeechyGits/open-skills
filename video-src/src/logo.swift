// Logo layers and the NM-only tornado for the intro and outro stings.
import Foundation
import CoreGraphics
import ImageIO
import UniformTypeIdentifiers

var LOGO_DISC: CGImage!, LOGO_RINGS: CGImage!, LOGO_WORD: CGImage!, LOGO_NM: CGImage!
var NM_MID: [Double] = [], NM_HALF: [Double] = []
var NM_X0 = 0, NM_X1 = 0, LOGO_N = 0
var DUST: [(hx: Double, th: Double, rho: Double, r0: Double, ph: Double, s: Double, c: CGColor, star: Bool)] = []

func saveLayer(_ img: CGImage, _ path: String) {
    let dst = CGImageDestinationCreateWithURL(URL(fileURLWithPath: path) as CFURL, UTType.png.identifier as CFString, 1, nil)!
    CGImageDestinationAddImage(dst, img, nil); CGImageDestinationFinalize(dst)
}

func loadLogoLayers(_ path: String) {
    LOGO = loadImage(path)
    let w = LOGO.width, h = LOGO.height, bpr = w * 4
    LOGO_N = w
    var px = [UInt8](repeating: 0, count: bpr * h)
    let ctx = CGContext(data: &px, width: w, height: h, bitsPerComponent: 8, bytesPerRow: bpr, space: SRGB,
                        bitmapInfo: CGImageAlphaInfo.premultipliedFirst.rawValue | CGBitmapInfo.byteOrder32Little.rawValue)!
    // Buffer is CG-native y-up (y=0 at the bottom), so the CGImage stays upright.
    ctx.draw(LOGO, in: CGRect(x: 0, y: 0, width: w, height: h))
    let S = Double(w) / 1080.0, C = Double(w) / 2, R_IN = 455 * S
    let wordX = 515 * S, wordY = 535 * S   // buffer row 0 is the top; wordmark is lower-right
    func at(_ x: Int, _ y: Int) -> (Int, Int, Int, Int) {
        let o = y * bpr + x * 4; return (Int(px[o + 2]), Int(px[o + 1]), Int(px[o]), Int(px[o + 3]))  // BGRA
    }
    // lettering: on the disc, not the flat grey fill
    var letter = [UInt8](repeating: 0, count: w * h)
    for y in 0..<h {
        for x in 0..<w {
            let (r, g, b, a) = at(x, y)
            if a < 20 { continue }
            let rad = hypot(Double(x) + 0.5 - C, Double(y) + 0.5 - C)
            if rad >= R_IN { continue }
            let diff = abs(r - 51) + abs(g - 51) + abs(b - 51)
            if diff > 18 { letter[y * w + x] = 1 }
        }
    }
    // dilate one pixel so outlines stay with their layer
    var dil = letter
    for y in 1..<h-1 {
        for x in 1..<w-1 {
            if letter[y * w + x] != 0 { continue }
            if letter[y * w + x - 1] != 0 || letter[y * w + x + 1] != 0 || letter[(y - 1) * w + x] != 0 || letter[(y + 1) * w + x] != 0 { dil[y * w + x] = 1 }
        }
    }
    letter = dil
    func layer(_ pred: (Int, Int) -> Bool) -> CGImage {
        var out = [UInt8](repeating: 0, count: bpr * h)
        for y in 0..<h {
            for x in 0..<w where pred(x, y) {
                let o = y * bpr + x * 4
                out[o] = px[o]; out[o + 1] = px[o + 1]; out[o + 2] = px[o + 2]; out[o + 3] = px[o + 3]
            }
        }
        let c = CGContext(data: &out, width: w, height: h, bitsPerComponent: 8, bytesPerRow: bpr, space: SRGB,
                          bitmapInfo: CGImageAlphaInfo.premultipliedFirst.rawValue | CGBitmapInfo.byteOrder32Little.rawValue)!
        return c.makeImage()!
    }
    LOGO_DISC = layer { x, y in
        let rad = hypot(Double(x) + 0.5 - C, Double(y) + 0.5 - C)
        return rad < R_IN && letter[y * w + x] == 0 && at(x, y).3 > 20
    }
    LOGO_RINGS = layer { x, y in
        let rad = hypot(Double(x) + 0.5 - C, Double(y) + 0.5 - C)
        return rad >= R_IN && at(x, y).3 > 20
    }
    LOGO_WORD = layer { x, y in
        letter[y * w + x] != 0 && Double(x) > wordX && Double(y) > wordY
    }
    LOGO_NM = layer { x, y in
        letter[y * w + x] != 0 && !(Double(x) > wordX && Double(y) > wordY)
    }
    // spine of the NM
    var top = [Double](repeating: -1, count: w), bot = [Double](repeating: -1, count: w)
    NM_X0 = w; NM_X1 = 0
    for x in 0..<w {
        var t = -1, b = -1
        for y in 0..<h where letter[y * w + x] != 0 && !(Double(x) > wordX && Double(y) > wordY) {
            if t < 0 { t = y }; b = y
        }
        if t >= 0 { top[x] = Double(t); bot[x] = Double(b); if x < NM_X0 { NM_X0 = x }; if x > NM_X1 { NM_X1 = x } }
    }
    let sm = max(4, Int(55 * S))
    NM_MID = [Double](repeating: 0, count: w); NM_HALF = [Double](repeating: 0, count: w)
    for x in 0..<w {
        var st = 0.0, sb = 0.0, n = 0.0
        for k in -sm...sm {
            let xx = min(max(x + k, NM_X0), NM_X1)
            if top[xx] >= 0 { st += top[xx]; sb += bot[xx]; n += 1 }
        }
        if n > 0 { NM_MID[x] = (st + sb) / (2 * n); NM_HALF[x] = max(48 * S, (sb - st) / (2 * n) * 1.06) }
        else { NM_MID[x] = Double(h) / 2; NM_HALF[x] = 80 * S }
    }
    // dust that rides the NM spine
    var seed: UInt64 = 20261205
    func rnd() -> Double { seed = seed &* 6364136223846793005 &+ 1442695040888963407; return Double(seed >> 33) / Double(1 << 31) }
    let cols = [CYAN, SKY, RED, ORANGE, hex("#f58a3c"), hex("#fde0cb")]
    DUST = []
    for _ in 0..<420 {
        let hx = Double(NM_X0) + rnd() * Double(max(1, NM_X1 - NM_X0))
        DUST.append((hx: hx, th: rnd() * 2 * .pi, rho: 0.55 + 0.45 * rnd(), r0: 180 + rnd() * 520,
                     ph: rnd() * 2 * .pi, s: 1.8 + rnd() * 4.2, c: cols[Int(rnd() * 6) % 6], star: rnd() < 0.08))
    }
    let dir = (path as NSString).deletingLastPathComponent + "/_wip/logo-layers"
    try? FileManager.default.createDirectory(atPath: dir, withIntermediateDirectories: true)
    saveLayer(LOGO_DISC, dir + "/disc.png"); saveLayer(LOGO_RINGS, dir + "/rings.png")
    saveLayer(LOGO_WORD, dir + "/word.png"); saveLayer(LOGO_NM, dir + "/nm.png")
}

/// Draw a layer of the logo, size `d`, centred at (cx, cy).
func logoLayer(_ img: CGImage, _ cx: Double, _ cy: Double, _ d: Double, a: Double) {
    if a <= 0.002 { return }
    image(img, cx - d / 2, cy - d / 2, d, d, a: a)
}

/// Rings with a clockwise draw-on from the top.
func logoRingsSweep(_ cx: Double, _ cy: Double, _ d: Double, _ prog: Double, a: Double) {
    if a <= 0 || prog <= 0 { return }
    if prog >= 0.999 { logoLayer(LOGO_RINGS, cx, cy, d, a: a); return }
    cg.saveGState()
    let p = CGMutablePath()
    p.move(to: CGPoint(x: cx, y: cy))
    p.addArc(center: CGPoint(x: cx, y: cy), radius: d * 0.55, startAngle: -.pi / 2, endAngle: -.pi / 2 + 2 * .pi * min(1, prog), clockwise: false)
    p.closeSubpath(); cg.addPath(p); cg.clip()
    logoLayer(LOGO_RINGS, cx, cy, d, a: a)
    cg.restoreGState()
}

/// The NM monogram, optionally twisted as a sideways tornado along its own spine. twist is turns (0 = settled).
func logoNM(_ cx: Double, _ cy: Double, _ d: Double, twist: Double, inflate: Double, a: Double) {
    if a <= 0.002 { return }
    if twist < 0.012 && inflate > 0.985 { logoLayer(LOGO_NM, cx, cy, d, a: a); return }
    let N = Double(LOGO_N), k = d / N, x00 = cx - d / 2, y00 = cy - d / 2
    let step = max(2, LOGO_N / 360)
    cg.saveGState(); cg.setAlpha(a)
    for x in stride(from: NM_X0, through: NM_X1, by: step) {
        let u = Double(x - NM_X0) / Double(max(1, NM_X1 - NM_X0))
        let ang = twist * 2 * .pi * (1.15 - 0.55 * u) + 0.25 * sin(u * 6 + twist * 3)
        let cs = cos(ang)
        let mid = NM_MID[x], half = NM_HALF[x] * lerp(0.22, 1, inflate)
        let sx = x00 + (Double(x) + 0.5) * k, sy = y00 + mid * k
        let h = half * 2 * k * max(0.1, abs(cs))
        // source column of the NM image, in y-down logo pixels
        cg.saveGState()
        cg.translateBy(x: sx, y: sy)
        if cs < 0 { cg.scaleBy(x: 1, y: -1) }
        let dark = cs < 0 ? 0.55 : lerp(0.75, 1, abs(cs))
        cg.setAlpha(a * dark)
        // clip a vertical strip and draw the monogram image offset so this column is centred
        let sw = Double(step + 2) * k
        cg.clip(to: CGRect(x: -sw / 2, y: -h / 2, width: sw, height: h))
        // image() uses top-left; the monogram's (x, mid) should sit at origin
        image(LOGO_NM, -Double(x) * k - k * 0.5, -mid * k, d, d, a: 1)
        cg.restoreGState()
    }
    cg.restoreGState()
}

/// Dust / sparkle that rides a sideways twister along the NM, then lands on it.
func nmDust(_ cx: Double, _ cy: Double, _ d: Double, _ t: Double, twistPhase: Double, land: Double, fade: Double) {
    if fade <= 0.004 { return }
    let N = Double(LOGO_N), k = d / N, x00 = cx - d / 2, y00 = cy - d / 2
    for p in DUST {
        let xi = min(max(Int(p.hx.rounded()), NM_X0), NM_X1)
        let mid = NM_MID[xi], rad = NM_HALF[xi] * 1.25 * lerp(2.4, 1, land)
        let ang = p.th + twistPhase * (1.2 + 0.5 * (1 - rad / (d * 0.4))) + 4.5 * (p.hx - Double(NM_X0)) / Double(max(1, NM_X1 - NM_X0))
        let hx = x00 + p.hx * k + 0.18 * rad * k * p.rho * cos(ang)
        let hy = y00 + mid * k + rad * k * p.rho * sin(ang) * 0.92
        // far swirl
        let farA = 1 - land
        let fx = cx + p.r0 * (1 - 0.3 * land) * cos(p.ph + t * 1.6)
        let fy = cy + p.r0 * 0.78 * (1 - 0.3 * land) * sin(p.ph + t * 1.6)
        let x = lerp(fx, hx, eInOut(max(0, land * 1.15)))
        let y = lerp(fy, hy, eInOut(max(0, land * 1.15)))
        let front = 0.55 + 0.45 * cos(ang) * land
        circle(x, y, p.s * (0.7 + 0.5 * front), al(p.c, fade * (0.55 + 0.5 * front)))
        if p.star && front > 0.7 && fade > 0.4 {
            line(x - 5, y, x + 5, y, al(WHITE, fade * 0.6), 1.2)
            line(x, y - 5, x, y + 5, al(WHITE, fade * 0.6), 1.2)
        }
        _ = farA
    }
}

// v5: the ORIGINAL Neech Media sting, pre-rendered at 4K by ../sting/sting5.js (dust swirl, NM twister, pop, rings).
let STING_FRAMES = SRC + "/../sting/frames4k/"
let STING_OUT_AT = 0.55, STING_OUT_PLAY = 2.16
let STING_OUT_LEN = STING_OUT_AT + STING_OUT_PLAY + 0.45, STING_OUT_AUDIO_AT = STING_OUT_AT
var stingCache: [Int: CGImage] = [:]
func stingFrame(_ i: Int) -> CGImage {
    let k = max(0, min(107, i))
    if let c = stingCache[k] { return c }
    if stingCache.count > 3 { stingCache.removeAll() }
    let img = loadImage(String(format: "%@intro-%03d.png", STING_FRAMES, k + 1)); stingCache[k] = img; return img
}
func stingIn(_ lt: Double, _ s: Scene) {
    image(stingFrame(Int(lt * 30)), 0, 0, 1920, 1080)
    neechy("OPEN SKILLS", 960, 930, cap: 120, align: 0.5, reveal: pr(lt, 2.15, 1.0))
}

func stingOut(_ lt: Double, _ s: Scene) {
    // the outro scene's logo glides to the sting position, then the sting plays backwards: pop undone, dust swirls away
    let m = eInOut(pr(lt, 0, STING_OUT_AT))
    let cx = 960.0, cy = lerp(300, 430, m), d = lerp(320, 560, m)
    let u = lt - STING_OUT_AT
    if u < 0.001 {
        logoAt(cx, cy, d, halo: 0.8)
    } else {
        image(stingFrame(107 - Int(min(u, STING_OUT_PLAY - 0.01) / STING_OUT_PLAY * 108)), 0, 0, 1920, 1080)
    }
    neechy("OPEN SKILLS", 960, lerp(610, 930, m), cap: lerp(110, 120, m), align: 0.5, reveal: 1 - pr(lt, STING_OUT_AT + 0.15, 1.2))
    let black = pr(lt, s.len - 0.7, 0.7)
    if black > 0 { cg.setFillColor(al(BLACK, eInOut(black))); cg.fill(CGRect(x: -10, y: -10, width: 1940, height: 1100)) }
}
