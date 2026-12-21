// Core drawing kit for the open-skills explainer v4: design space 1920x1080 (y down), rendered at any scale.
import Foundation
import AppKit
import CoreGraphics
import CoreText

func clamp(_ x: Double, _ a: Double = 0, _ b: Double = 1) -> Double { max(a, min(b, x)) }
func eOut(_ x: Double) -> Double { let t = clamp(x); return 1 - pow(1 - t, 3) }
func eInOut(_ x: Double) -> Double { let t = clamp(x); return t < 0.5 ? 4 * t * t * t : 1 - pow(-2 * t + 2, 3) / 2 }
func eBack(_ x: Double) -> Double { let t = clamp(x); let c1 = 1.70158, c3 = c1 + 1; return 1 + c3 * pow(t - 1, 3) + c1 * pow(t - 1, 2) }
func pr(_ t: Double, _ s: Double, _ d: Double) -> Double { d <= 0 ? (t >= s ? 1 : 0) : clamp((t - s) / d) }
func lerp(_ a: Double, _ b: Double, _ t: Double) -> Double { a + (b - a) * t }

let SRGB = CGColorSpace(name: CGColorSpace.sRGB)!
func hex(_ s: String, _ a: Double = 1) -> CGColor {
    var v: UInt64 = 0; Scanner(string: String(s.dropFirst())).scanHexInt64(&v)
    return CGColor(colorSpace: SRGB, components: [Double((v >> 16) & 255) / 255, Double((v >> 8) & 255) / 255, Double(v & 255) / 255, a])!
}
func al(_ c: CGColor, _ a: Double) -> CGColor { c.copy(alpha: c.alpha * a)! }
let CYAN = hex("#009bd3"), BLUE = hex("#019ad0"), RED = hex("#d21f55"), ORANGE = hex("#f37721"), INK = hex("#e8eef8")
let MUTED = hex("#9aa7c0"), SKY = hex("#6fd6ff"), GREEN = hex("#3ddc97"), WHITE = hex("#ffffff"), BLACK = hex("#000000"), PANEL = hex("#151a30")

var cg: CGContext!

// MARK: text
var fontCache: [String: CTFont] = [:]
func font(_ size: Double, _ w: NSFont.Weight, _ mono: Bool) -> CTFont {
    let k = "\(size)-\(w.rawValue)-\(mono)"
    if let f = fontCache[k] { return f }
    let f = (mono ? NSFont.monospacedSystemFont(ofSize: size, weight: w) : NSFont.systemFont(ofSize: size, weight: w)) as CTFont
    fontCache[k] = f; return f
}
func mkline(_ s: String, _ f: CTFont, _ c: CGColor, _ track: Double) -> CTLine {
    var a: [NSAttributedString.Key: Any] = [NSAttributedString.Key(kCTFontAttributeName as String): f,
                                            NSAttributedString.Key(kCTForegroundColorAttributeName as String): c]
    if track != 0 { a[NSAttributedString.Key(kCTKernAttributeName as String)] = track }
    return CTLineCreateWithAttributedString(NSAttributedString(string: s, attributes: a))
}
func tw(_ s: String, _ size: Double, w: NSFont.Weight = .medium, mono: Bool = false, track: Double = 0) -> Double {
    Double(CTLineGetTypographicBounds(mkline(s, font(size, w, mono), INK, track), nil, nil, nil))
}
/// Draws one line of text with its baseline at y. align 0 left, 0.5 centre, 1 right. Shrinks to maxW. Returns width.
@discardableResult
func text(_ s: String, _ x: Double, _ y: Double, _ size: Double, _ c: CGColor = INK, w: NSFont.Weight = .medium, mono: Bool = false,
          align: Double = 0, a: Double = 1, track: Double = 0, maxW: Double = 0) -> Double {
    if a <= 0.001 { return 0 }
    var sz = size
    if maxW > 0 { let w0 = tw(s, size, w: w, mono: mono, track: track); if w0 > maxW { sz = size * maxW / w0 } }
    let l = mkline(s, font(sz, w, mono), al(c, a), track)
    let width = Double(CTLineGetTypographicBounds(l, nil, nil, nil))
    cg.saveGState(); cg.translateBy(x: x - width * align, y: y); cg.scaleBy(x: 1, y: -1)
    cg.textPosition = .zero; CTLineDraw(l, cg); cg.restoreGState()
    return width
}

// MARK: shapes
func rr(_ x: Double, _ y: Double, _ w: Double, _ h: Double, _ r: Double) -> CGPath {
    CGPath(roundedRect: CGRect(x: x, y: y, width: w, height: h), cornerWidth: min(r, w / 2, h / 2), cornerHeight: min(r, w / 2, h / 2), transform: nil)
}
func fill(_ p: CGPath, _ c: CGColor) { cg.addPath(p); cg.setFillColor(c); cg.fillPath() }
func stroke(_ p: CGPath, _ c: CGColor, _ w: Double, cap: CGLineCap = .round, dash: [CGFloat] = []) {
    cg.addPath(p); cg.setStrokeColor(c); cg.setLineWidth(w); cg.setLineCap(cap); cg.setLineJoin(.round)
    cg.setLineDash(phase: 0, lengths: dash); cg.strokePath(); cg.setLineDash(phase: 0, lengths: [])
}
func card(_ x: Double, _ y: Double, _ w: Double, _ h: Double, _ edge: CGColor = CYAN, a: Double = 1, r: Double = 22, bg: Double = 0.06) {
    if a <= 0 { return }
    cg.saveGState(); cg.setShadow(offset: CGSize(width: 0, height: 10), blur: 30, color: al(BLACK, 0.45 * a))
    fill(rr(x, y, w, h, r), al(PANEL, 0.92 * a)); cg.restoreGState()
    fill(rr(x, y, w, h, r), al(WHITE, bg * a))
    stroke(rr(x + 1, y + 1, w - 2, h - 2, r), al(edge, 0.75 * a), 2.5)
}
func line(_ x1: Double, _ y1: Double, _ x2: Double, _ y2: Double, _ c: CGColor, _ w: Double, dash: [CGFloat] = []) {
    let p = CGMutablePath(); p.move(to: CGPoint(x: x1, y: y1)); p.addLine(to: CGPoint(x: x2, y: y2)); stroke(p, c, w, dash: dash)
}
func circle(_ cx: Double, _ cy: Double, _ r: Double, _ c: CGColor) { fill(CGPath(ellipseIn: CGRect(x: cx - r, y: cy - r, width: 2 * r, height: 2 * r), transform: nil), c) }
func ring(_ cx: Double, _ cy: Double, _ r: Double, _ c: CGColor, _ w: Double, from: Double = -Double.pi / 2, sweep: Double = 2 * Double.pi) {
    if sweep <= 0.001 { return }
    let p = CGMutablePath(); p.addArc(center: CGPoint(x: cx, y: cy), radius: r, startAngle: from, endAngle: from + sweep, clockwise: false); stroke(p, c, w)
}
func check(_ cx: Double, _ cy: Double, _ s: Double, _ c: CGColor, _ prog: Double = 1) {
    if prog <= 0 { return }
    let p = CGMutablePath(); p.move(to: CGPoint(x: cx - s * 0.5, y: cy)); p.addLine(to: CGPoint(x: cx - s * 0.15, y: cy + s * 0.35)); p.addLine(to: CGPoint(x: cx + s * 0.55, y: cy - s * 0.4))
    cg.saveGState(); cg.clip(to: CGRect(x: cx - s, y: cy - s, width: 2 * s * prog, height: 2 * s)); stroke(p, c, s * 0.22); cg.restoreGState()
}
func cross(_ cx: Double, _ cy: Double, _ s: Double, _ c: CGColor, _ prog: Double = 1, w: Double = 0) {
    if prog <= 0 { return }
    let lw = w > 0 ? w : s * 0.2, q = clamp(prog * 2), q2 = clamp(prog * 2 - 1)
    line(cx - s / 2, cy - s / 2, cx - s / 2 + s * q, cy - s / 2 + s * q, c, lw)
    if q2 > 0 { line(cx + s / 2, cy - s / 2, cx + s / 2 - s * q2, cy - s / 2 + s * q2, c, lw) }
}
func strike(_ x: Double, _ y: Double, _ w: Double, _ c: CGColor, _ prog: Double) { if prog > 0 { line(x, y, x + w * clamp(prog), y, c, 4) } }
func pill(_ s: String, _ x: Double, _ cy: Double, _ size: Double, _ edge: CGColor, a: Double = 1, mono: Bool = false, fg: CGColor = INK, padX: Double = 0) -> Double {
    let px = padX > 0 ? padX : size * 0.8, w = tw(s, size, w: .semibold, mono: mono) + 2 * px, h = size * 1.9
    if a <= 0 { return w }
    fill(rr(x, cy - h / 2, w, h, h / 2), al(edge, 0.16 * a)); stroke(rr(x, cy - h / 2, w, h, h / 2), al(edge, 0.85 * a), 2)
    text(s, x + px, cy + size * 0.36, size, fg, w: .semibold, mono: mono, a: a)
    return w
}
func withAlpha(_ a: Double, _ body: () -> Void) {
    if a <= 0.002 { return }
    if a >= 0.998 { body(); return }
    cg.saveGState(); cg.setAlpha(a); cg.beginTransparencyLayer(auxiliaryInfo: nil); body(); cg.endTransparencyLayer(); cg.restoreGState()
}
func moved(_ dx: Double, _ dy: Double, scale: Double = 1, about: (Double, Double) = (0, 0), _ body: () -> Void) {
    cg.saveGState(); cg.translateBy(x: dx + about.0, y: dy + about.1); cg.scaleBy(x: scale, y: scale); cg.translateBy(x: -about.0, y: -about.1); body(); cg.restoreGState()
}
func gradient(_ cols: [(Double, CGColor)]) -> CGGradient {
    CGGradient(colorsSpace: SRGB, colors: cols.map { $0.1 } as CFArray, locations: cols.map { CGFloat($0.0) })!
}
let BRAND = gradient([(0, CYAN), (0.5, RED), (1, hex("#f15a24"))])
func brandBar(_ x: Double, _ y: Double, _ w: Double, _ h: Double, a: Double = 1) {
    cg.saveGState(); cg.setAlpha(a); cg.addPath(rr(x, y, w, h, h / 2)); cg.clip()
    cg.drawLinearGradient(BRAND, start: CGPoint(x: x, y: y), end: CGPoint(x: x + w, y: y), options: []); cg.restoreGState()
}

// MARK: images
func loadImage(_ path: String) -> CGImage {
    let src = CGImageSourceCreateWithURL(URL(fileURLWithPath: path) as CFURL, nil)!
    return CGImageSourceCreateImageAtIndex(src, 0, nil)!
}
func image(_ img: CGImage, _ x: Double, _ y: Double, _ w: Double, _ h: Double, a: Double = 1) {
    if a <= 0 { return }
    cg.saveGState(); cg.setAlpha(a); cg.interpolationQuality = .high; cg.translateBy(x: x, y: y + h); cg.scaleBy(x: 1, y: -1)
    cg.draw(img, in: CGRect(x: 0, y: 0, width: w, height: h)); cg.restoreGState()
}

// MARK: Neechy v3 (glyph outlines from neechy-v3.json: black outline layer + fill layer)
struct NGlyph { let adv: Double; let dark: CGPath; let fill: CGPath }
var NG: [String: NGlyph] = [:], NCMAP: [Int: String] = [:], NKERN: [String: Double] = [:]
func num(_ a: Any) -> Double { (a as? NSNumber)?.doubleValue ?? 0 }
func cgpath(_ cmds: [[Any]]) -> CGPath {
    let p = CGMutablePath()
    func pt(_ a: Any) -> CGPoint? { guard let v = a as? [Any], v.count == 2 else { return nil }; return CGPoint(x: num(v[0]), y: num(v[1])) }
    for c in cmds {
        let op = c[0] as! String, pts = c.dropFirst().compactMap(pt)
        switch op {
        case "M": p.move(to: pts[0])
        case "L": p.addLine(to: pts[0])
        case "C": p.addCurve(to: pts[2], control1: pts[0], control2: pts[1])
        case "Q":
            let n = pts.count
            if n == 1 { p.addLine(to: pts[0]); break }
            for i in 0..<(n - 1) {
                let end = i == n - 2 ? pts[n - 1] : CGPoint(x: (pts[i].x + pts[i + 1].x) / 2, y: (pts[i].y + pts[i + 1].y) / 2)
                p.addQuadCurve(to: end, control: pts[i])
            }
        default: p.closeSubpath()
        }
    }
    return p
}
func loadNeechy(_ path: String) {
    let d = try! JSONSerialization.jsonObject(with: Data(contentsOf: URL(fileURLWithPath: path))) as! [String: Any]
    for (k, v) in d["cmap"] as! [String: String] { NCMAP[Int(k)!] = v }
    for (k, v) in d["glyphs"] as! [String: [String: Any]] {
        NG[k] = NGlyph(adv: num(v["adv"]!), dark: cgpath(v["dark"] as! [[Any]]), fill: cgpath(v["fill"] as! [[Any]]))
    }
    for (k, v) in d["kern"] as! [String: Any] { NKERN[k] = num(v) }
}
let NSTOPS = gradient([(0, hex("#d3eef9")), (0.07, hex("#62c4ee")), (0.3, hex("#009bd3")), (0.37, hex("#1a94cc")), (0.425, hex("#7d7aa6")),
                       (0.455, hex("#c81a4b")), (0.49, hex("#e2523c")), (0.56, hex("#f1701f")), (0.74, hex("#f58a3c")), (1, hex("#fde0cb"))])
enum NStyle { case blue, orange, color, split }
func nlayout(_ s: String) -> ([(String, Double, Character)], Double) {
    var x = 0.0, prev: String? = nil, out: [(String, Double, Character)] = []
    for ch in s {
        guard let u = ch.unicodeScalars.first, let g = NCMAP[Int(u.value)] else { continue }
        if let p = prev { x += NKERN[p + " " + g] ?? 0 }
        out.append((g, x, ch)); x += NG[g]!.adv; prev = g
    }
    return (out, x)
}
func nwidth(_ s: String, cap: Double) -> Double { nlayout(s).1 * cap / 698 }
/// Neechy title, baseline at y, cap height `cap`. reveal 0..1 pops letters in one after another.
@discardableResult
func neechy(_ s: String, _ x: Double, _ y: Double, cap: Double, style: NStyle = .split, align: Double = 0, a: Double = 1,
            reveal: Double = 1, maxW: Double = 0, shadow: Double = 0.45) -> Double {
    var capH = cap
    if maxW > 0 { let w0 = nwidth(s, cap: cap); if w0 > maxW { capH = cap * maxW / w0 } }
    let (lay, W) = nlayout(s), k = capH / 698, x0 = x - W * k * align, n = Double(lay.count)
    if a <= 0 { return W * k }
    var splitAt = Int.max
    if style == .split { for (i, l) in lay.enumerated() where l.2 == " " || l.2 == "-" { splitAt = i; break } }
    for (i, l) in lay.enumerated() {
        let q = reveal >= 1 ? 1 : clamp((reveal * (n + 4) - Double(i)) / 4)
        if q <= 0 { continue }
        let g = NG[l.0]!, sc = lerp(0.7, 1, eOut(q)), la = a * clamp(q * 2)
        cg.saveGState()
        cg.translateBy(x: x0 + (l.1 + g.adv / 2) * k, y: y); cg.scaleBy(x: k * sc, y: -k * sc); cg.translateBy(x: -g.adv / 2, y: 0)
        cg.setAlpha(la)
        if shadow > 0 { cg.saveGState(); cg.translateBy(x: -35, y: -50); cg.addPath(g.dark); cg.setFillColor(al(BLACK, shadow)); cg.fillPath(); cg.restoreGState() }
        cg.addPath(g.dark); cg.setFillColor(BLACK); cg.fillPath()
        switch style {
        case .color:
            cg.addPath(g.fill); cg.clip(); cg.drawLinearGradient(NSTOPS, start: CGPoint(x: 0, y: 700), end: CGPoint(x: 0, y: -10), options: [.drawsBeforeStartLocation, .drawsAfterEndLocation])
        default:
            let c: CGColor = style == .blue ? BLUE : style == .orange ? ORANGE : (i < splitAt ? BLUE : ORANGE)
            cg.addPath(g.fill); cg.setFillColor(c); cg.fillPath()
        }
        cg.restoreGState()
    }
    return W * k
}
