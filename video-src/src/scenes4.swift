// v1.2 scenes: fine-print, business-advanced and the five upgrades (autonomy dial, hand-offs, self-improving, budget-aware, launch kit).
import Foundation
import CoreGraphics

func arrow(_ x1: Double, _ y1: Double, _ x2: Double, _ y2: Double, _ c: CGColor, _ w: Double = 5, _ prog: Double = 1) {
    let q = clamp(prog); if q <= 0 { return }
    let ex = lerp(x1, x2, q), ey = lerp(y1, y2, q)
    line(x1, y1, ex, ey, c, w)
    if q > 0.85 {
        let ang = atan2(y2 - y1, x2 - x1), p = CGMutablePath(), s = w * 3.2
        p.move(to: CGPoint(x: ex, y: ey))
        p.addLine(to: CGPoint(x: ex - s * cos(ang - 0.45), y: ey - s * sin(ang - 0.45)))
        p.addLine(to: CGPoint(x: ex - s * cos(ang + 0.45), y: ey - s * sin(ang + 0.45))); p.closeSubpath(); fill(p, c)
    }
}
func lock(_ x: Double, _ y: Double, _ s: Double, _ c: CGColor) {
    fill(rr(x, y + s * 0.45, s, s * 0.62, s * 0.12), c)
    let p = CGMutablePath(); p.addArc(center: CGPoint(x: x + s / 2, y: y + s * 0.45), radius: s * 0.28, startAngle: .pi, endAngle: 2 * .pi, clockwise: false)
    stroke(p, c, s * 0.12)
}
func runner(_ x: Double, _ y: Double, _ s: Double, _ body: CGColor, a: Double = 1) {
    fill(rr(x, y, s, s, s * 0.12), al(body, a))
    circle(x + s * 0.64, y + s * 0.36, s * 0.17, al(WHITE, a)); circle(x + s * 0.7, y + s * 0.37, s * 0.08, al(BLACK, a))
}
func pwidth(_ s: String, _ size: Double, mono: Bool = false) -> Double { tw(s, size, w: .semibold, mono: mono) + 2 * size * 0.8 }

// 11 fine-print (on-screen name; Lily still says Ultimate Lawyer in the existing take)
let lawyer = skillScene(11, "fine-print", "A risk review before you sell. Not legal advice.", [
    ("Traces every asset to its licence", "traces every asset"), ("Flags look-alikes", "look-alikes"), ("Before you sell", "before you sell"),
    ("A risk check", "A risk check"), ("Not legal advice", "not legal advice")], RED, MEANS[11]!) { u, s in
    plabel("EVERY ASSET → ITS LICENCE")
    let rows: [(String, String, CGColor)] = [("logo.png", "own work", GREEN), ("font.ttf", "open licence", GREEN), ("jump.wav", "credit required", ORANGE), ("coin.png", "no source found", RED), ("physics-lib", "MIT", GREEN)]
    let t0 = s.k("traces every asset")
    for (i, r) in rows.enumerated() {
        let a = eOut(pr(u, t0 + 0.15 + Double(i) * 0.3, 0.4)), y = 86 + Double(i) * 62
        if a <= 0 { continue }
        withAlpha(a) {
            fill(rr(40, y, 770, 52, 12), al(WHITE, 0.06)); text(r.0, 62, y + 34, 24, INK, w: .medium, mono: true)
            let w = pwidth(r.1, 20); _ = pill(r.1, 790 - w, y + 26, 20, r.2)
        }
    }
    let la = eOut(pr(u, s.k("look-alikes"), 0.5))
    plabel("LOOK-ALIKE CHECK", 40, 462, a: la)
    withAlpha(la) {
        runner(60, 500, 120, BLUE); text("your runner", 120, 660, 22, MUTED, w: .semibold, align: 0.5)
        text("≈", 230, 580, 64, MUTED, w: .bold, align: 0.5)
        runner(280, 500, 120, BLUE); text("well-known game", 340, 660, 22, MUTED, w: .semibold, align: 0.5)
        let m = eInOut(pr(u, s.k("look-alikes") + 0.3, 1.0))
        text("similarity", 470, 530, 22, MUTED, w: .semibold)
        fill(rr(470, 548, 340, 30, 15), al(WHITE, 0.08)); fill(rr(470, 548, 340 * 0.84 * m, 30, 15), RED)
        text("\(Int(84 * m))%", 810, 530, 24, RED, w: .bold, mono: true, align: 1)
    }
    let st = pr(u, s.k("before you sell") - 0.1, 0.4)
    if st > 0 {
        cg.saveGState(); cg.translateBy(x: 640, y: 640); cg.rotate(by: -0.12); let sc = lerp(1.7, 1, eOut(st)); cg.scaleBy(x: sc, y: sc); cg.setAlpha(clamp(st * 2))
        stroke(rr(-170, -34, 340, 68, 12), RED, 6); text("LOOK-ALIKE FLAG", 0, 12, 34, RED, w: .heavy, align: 0.5, track: 2); cg.restoreGState()
    }
    let fx = eOut(pr(u, s.k("A risk check"), 0.5))
    _ = pill("fix: give it its own look", 470, 700, 22, GREEN, a: fx)
    let na = eOut(pr(u, s.k("not legal advice"), 0.5))
    _ = pill("risk check · not legal advice", 40, 740, 22, ORANGE, a: na)
}

// 12 business-advanced
let business = skillScene(12, "business-advanced", "ABN, GST, tax, pricing and hiring, in plain English", [
    ("ABN and GST", "A B N"), ("Tax and pricing", "tax"), ("Hiring your first helper", "hiring"),
    ("Plain English", "plain English"), ("Official sources", "official sources")], ORANGE, MEANS[12]!) { u, s in
    plabel("THE BUSINESS BASICS")
    let tiles: [(String, String, String, CGColor)] = [("ABN", "your business number", "A B N", CYAN), ("GST", "when to register", "G S T", RED), ("TAX", "what you owe, and when", "tax", ORANGE),
                                                     ("PRICING", "after the store's cut", "pricing", CYAN), ("HIRING", "your first helper", "hiring", RED)]
    for (i, t) in tiles.enumerated() {
        let a = eOut(pr(u, s.k(t.2), 0.45)), x = 40 + Double(i % 3) * 265, y = 86 + Double(i / 3) * 170
        if a <= 0 { continue }
        moved(0, 22 * (1 - a)) {
            withAlpha(a) {
                fill(rr(x, y, 245, 150, 18), al(t.3, 0.14)); stroke(rr(x, y, 245, 150, 18), al(t.3, 0.85), 3)
                text(t.0, x + 122, y + 78, 44, INK, w: .heavy, align: 0.5, maxW: 215)
                text(t.1, x + 122, y + 118, 19, MUTED, w: .medium, align: 0.5, maxW: 215)
            }
        }
    }
    let pa = eOut(pr(u, s.k("plain English"), 0.5))
    plabel("JARGON → PLAIN ENGLISH", 40, 470, a: pa)
    withAlpha(pa) {
        let w = pwidth("PAYG instalments", 24, mono: true); _ = pill("PAYG instalments", 40, 520, 24, ORANGE, mono: true)
        arrow(40 + w + 14, 520, 40 + w + 70, 520, SKY, 5, pr(u, s.k("plain English") + 0.3, 0.4))
        text("tax in small chunks,", 40 + w + 90, 514, 24, INK, w: .semibold); text("not one big bill", 40 + w + 90, 546, 24, INK, w: .semibold)
    }
    let oa = eOut(pr(u, s.k("official sources"), 0.5))
    plabel("EVERY ITEM LINKS TO THE OFFICIAL PAGE", 40, 620, a: oa)
    var x = 40.0
    for l in ["ato.gov.au", "business.gov.au"] { x += pill(l, x, 672, 22, GREEN, a: oa, mono: true) + 16 }
    _ = pill("ends with a next-30-days to-do list", 40, 744, 22, CYAN, a: eOut(pr(u, s.k("official sources") + 0.6, 0.5)))
}

// 13 autonomy-dial
let autonomy = skillScene(13, "autonomy-dial", "Ask, suggest or act: you choose, per skill", [
    ("A dial on every skill", "autonomy dial"), ("ask: checks with you first", "ask"), ("suggest: lists small fixes", "suggest"),
    ("act: fixes small things itself", "act"), ("Never pushes, deletes, sends or spends", "never pushes")], CYAN, MEANS[13]!) { u, s in
    plabel("AUTONOMY DIAL")
    let cx = 425.0, cy = 330.0, R = 215.0
    let ks = [s.k("ask"), s.k("suggest"), s.k("act")]
    let angs = [Double.pi * (1 + 1.0 / 6), Double.pi * 1.5, Double.pi * (1 + 5.0 / 6)]
    let cols = [GREEN, ORANGE, RED]
    let da = eOut(pr(u, s.k("autonomy dial") - 0.1, 0.5))
    for i in 0..<3 {
        let f = Double.pi + Double(i) * Double.pi / 3
        ring(cx, cy, R, al(cols[i], 0.85 * da), 28, from: f + 0.03, sweep: Double.pi / 3 - 0.06)
    }
    var ang = Double.pi * 1.04
    ang += (angs[0] - Double.pi * 1.04) * eInOut(pr(u, ks[0] - 0.1, 0.5))
    ang += (angs[1] - angs[0]) * eInOut(pr(u, ks[1] - 0.1, 0.5)) + (angs[2] - angs[1]) * eInOut(pr(u, ks[2] - 0.1, 0.5))
    if da > 0 {
        line(cx, cy, cx + (R - 36) * cos(ang), cy + (R - 36) * sin(ang), al(INK, da), 10)
        circle(cx, cy, 24, al(INK, da)); circle(cx, cy, 10, al(PANEL, da))
    }
    let labs = ["ASK", "SUGGEST", "ACT"], desc = ["checks first", "lists small fixes", "fixes small things"]
    for i in 0..<3 {
        let act = pr(u, ks[i] - 0.1, 0.3) * (i < 2 ? 1 - pr(u, ks[i + 1] - 0.1, 0.3) : 1)
        let lx = i == 1 ? cx : cx + (R + 70) * cos(angs[i]), ly = i == 1 ? cy - R - 36 : cy - 20
        text(labs[i], lx, ly, 26, al(cols[i], 0.4 + 0.6 * act), w: .heavy, align: 0.5, a: da, track: 2)
        text(desc[i], cx, cy + 90, 30, cols[i], w: .semibold, align: 0.5, a: act)
    }
    let ka = s.k("never pushes")
    plabel("ALWAYS ASKS FIRST", 40, 520, a: eOut(pr(u, ka, 0.4)))
    for (i, w) in ["push", "delete", "send", "spend"].enumerated() {
        let a = eOut(pr(u, [ka, s.k("deletes"), s.k("sends"), s.k("spends")][i], 0.4)), x = 40 + Double(i) * 200
        if a <= 0 { continue }
        withAlpha(a) {
            fill(rr(x, 550, 180, 80, 16), al(RED, 0.14)); stroke(rr(x, 550, 180, 80, 16), al(RED, 0.85), 3)
            lock(x + 18, 566, 40, RED); text(w, x + 74, 602, 28, INK, w: .bold, mono: true)
        }
    }
    _ = pill("at every level", 40, 690, 22, SKY, a: eOut(pr(u, ka + 0.6, 0.4)))
}

// 14 hand-offs
let handoffs = skillScene(14, "hand-offs", "Brief, run, review, and a follow-up if it fails", [
    ("brief-writer plans the job", "brief writer"), ("The run does it", "the run"), ("run-reviewer checks it", "run reviewer"),
    ("A fail writes the next brief", "A fail"), ("Capped at two rounds", "capped at two")], ORANGE, MEANS[14]!) { u, s in
    plabel("A CHAIN, NOT A LOOP")
    let nodes: [(String, String, CGColor, String)] = [("brief-writer", "plans", CYAN, "brief writer"), ("the run", "does the work", ORANGE, "the run"), ("run-reviewer", "checks it", RED, "run reviewer")]
    for (i, n) in nodes.enumerated() {
        let a = eOut(pr(u, s.k(n.3), 0.45)), x = 40 + Double(i) * 275
        if a <= 0 { continue }
        moved(0, 18 * (1 - a)) {
            withAlpha(a) {
                fill(rr(x, 100, 230, 110, 18), al(n.2, 0.16)); stroke(rr(x, 100, 230, 110, 18), al(n.2, 0.9), 3)
                text(n.0, x + 115, 150, 25, INK, w: .bold, mono: true, align: 0.5, maxW: 205); text(n.1, x + 115, 186, 21, MUTED, w: .medium, align: 0.5)
            }
        }
        if i > 0 { arrow(x - 40, 155, x - 6, 155, SKY, 5, pr(u, s.k(n.3) - 0.1, 0.35)) }
    }
    let fa = pr(u, s.k("A fail"), 0.6)
    if fa > 0 {
        let p = CGMutablePath(); p.move(to: CGPoint(x: 705, y: 218)); p.addLine(to: CGPoint(x: 705, y: 320)); p.addLine(to: CGPoint(x: 155, y: 320)); p.addLine(to: CGPoint(x: 155, y: 226))
        cg.saveGState(); cg.setAlpha(eOut(fa)); stroke(p, RED, 5, dash: [14, 10]); cg.restoreGState()
        _ = pill("FAIL", 640, 250, 20, RED, a: eOut(fa))
        let fb = eOut(pr(u, s.k("follow-up brief"), 0.5))
        docIcon(130 + 560 * (1 - eInOut(pr(u, s.k("follow-up brief"), 1.0))) , 300, 50, 40, ORANGE, a: fb)
        text("follow-up brief, written for you", 425, 372, 24, INK, w: .semibold, align: 0.5, a: fb)
    }
    let ca = eOut(pr(u, s.k("capped at two"), 0.4))
    plabel("ROUNDS", 40, 450, a: ca)
    _ = pill("round 1", 40, 500, 24, CYAN, a: ca, mono: true)
    _ = pill("round 2", 190, 500, 24, ORANGE, a: eOut(pr(u, s.k("capped at two") + 0.3, 0.4)), mono: true)
    let sa = pr(u, s.k("capped at two") + 0.7, 0.5)
    if sa > 0 {
        withAlpha(eOut(sa)) {
            fill(rr(40, 560, 770, 130, 18), al(RED, 0.14)); stroke(rr(40, 560, 770, 130, 18), al(RED, 0.9), 3)
            text("STOP · round cap reached", 425, 616, 34, RED, w: .heavy, align: 0.5, track: 1)
            text("a person takes over. No endless loops.", 425, 660, 26, INK, w: .semibold, align: 0.5)
        }
    }
}

// 15 self-improving
let selfImproving = skillScene(15, "self-improving", "Repeated lessons become proposed rules", [
    ("A lesson is noted", "lesson"), ("Seen three times", "three times"), ("Becomes a proposed rule", "proposed rule"),
    ("You review the change", "applied only"), ("Applied only on your yes", "say yes")], RED, MEANS[15]!) { u, s in
    plabel("LESSONS.md")
    let k1 = s.k("lesson"), k3 = s.k("three times")
    let a1 = eOut(pr(u, k1, 0.5))
    withAlpha(a1) {
        fill(rr(40, 80, 770, 200, 16), al(BLACK, 0.35)); stroke(rr(40, 80, 770, 200, 16), al(CYAN, 0.6), 2)
        text("- run each test once, then move on", 64, 130, 24, INK, w: .medium, mono: true, maxW: 500)
        text("- read only the lines you need", 64, 186, 24, MUTED, w: .medium, mono: true)
        text("- log the flaky test, don't retry it", 64, 242, 24, MUTED, w: .medium, mono: true)
        let n = u < k1 + (k3 - k1) * 0.5 ? 1 : (u < k3 ? 2 : 3)
        let col: CGColor = n == 3 ? ORANGE : CYAN
        _ = pill("seen \(n)", 690, 124, 22, col, mono: true)
    }
    let pa = eOut(pr(u, s.k("proposed rule"), 0.5))
    arrow(425, 296, 425, 346, SKY, 5, pr(u, s.k("proposed rule") - 0.1, 0.4))
    withAlpha(pa) {
        plabel("PROPOSED RULE (A DIFF)", 40, 372)
        fill(rr(40, 392, 770, 190, 16), al(BLACK, 0.4)); stroke(rr(40, 392, 770, 190, 16), al(ORANGE, 0.8), 2)
        text("skills/no-loop-testing/SKILL.md", 64, 436, 20, MUTED, w: .semibold, mono: true)
        text("  ## Rules", 64, 482, 24, MUTED, mono: true)
        fill(rr(52, 500, 746, 44, 8), al(GREEN, 0.2)); text("+ Run each test once; two tries at most.", 64, 532, 24, GREEN, w: .semibold, mono: true, maxW: 720)
    }
    let ka = eOut(pr(u, s.k("applied only"), 0.5)), yes = pr(u, s.k("say yes") + 0.1, 0.5)
    if yes <= 0 { _ = pill("waiting for your yes…", 40, 640, 24, ORANGE, a: ka) }
    else {
        fill(rr(40, 604, 150, 72, 36), al(GREEN, 0.9 * eOut(yes))); check(115, 640, 24, WHITE, yes)
        text("applied", 214, 650, 30, GREEN, w: .bold, a: eOut(yes))
    }
    text("never changes a skill on its own", 40, 740, 24, MUTED, w: .medium, a: ka)
}

// 16 budget-aware
let budgetAware = skillScene(16, "budget-aware", "token-saver reads less as your limit nears", [
    ("Knows how much you've used", "budget-aware"), ("Running low?", "near your limit"), ("Reads less, answers shorter", "reads less"),
    ("Your plan lasts longer", "reads less|0.4")], CYAN, MEANS[16]!) { u, s in
    let x0 = 40.0, W = 770.0, y0 = 160.0, barH = 52.0
    plabel("YOUR USAGE", x0, 80)
    let g = eOut(pr(u, s.k("budget-aware") - 0.1, 0.5))
    withAlpha(g) {
        fill(rr(x0, y0, W * 0.6, barH, 26), al(GREEN, 0.5)); fill(rr(x0 + W * 0.6, y0, W * 0.25, barH, 6), al(ORANGE, 0.5)); fill(rr(x0 + W * 0.85, y0, W * 0.15, barH, 26), al(RED, 0.5))
        text("normal", x0 + W * 0.3, y0 + 96, 24, GREEN, w: .semibold, align: 0.5)
        text("tight", x0 + W * 0.725, y0 + 96, 24, ORANGE, w: .semibold, align: 0.5)
        text("minimal", x0 + W * 0.925, y0 + 96, 24, RED, w: .semibold, align: 0.5)
    }
    let p = lerp(0.22, 0.93, eInOut(pr(u, s.k("near your limit") - 0.2, s.k("reads less") - s.k("near your limit") + 1.2)))
    if g > 0 {
        let mx = x0 + W * p
        line(mx, y0 - 22, mx, y0 + barH + 18, WHITE, 5); circle(mx, y0 - 26, 12, WHITE)
        text("\(Int(p * 100))%", mx, y0 - 52, 26, WHITE, w: .bold, mono: true, align: 0.5)
    }
    let tier = p < 0.6 ? 0 : (p < 0.85 ? 1 : 2)
    let ra = eOut(pr(u, s.k("near your limit"), 0.5))
    plabel("HOW MUCH IT READS", x0, 360, a: ra)
    withAlpha(ra) {
        fill(rr(x0, 392, W, 360, 18), al(WHITE, 0.05))
        let n = [9, 5, 2][tier], cols = [GREEN, ORANGE, RED]
        for i in 0..<9 { fill(rr(66, 430 + Double(i) * 28, 520 * (0.5 + 0.5 * abs(sin(Double(i) * 1.7))), 14, 7), al(cols[tier], i < n ? 0.8 : 0.12)) }
        text(["whole file", "just the lines", "only what's needed"][tier], 790, 600, 30, cols[tier], w: .bold, align: 1)
    }
}

// 17 self-building launch kit
let launchKit = skillScene(17, "launch-kit", "Before-after shots hands its best pair to the launch kit", [
    ("Best before/after pair", "best pair"), ("Handed to social-launch-kit", "social launch kit"), ("Drafts the posts", "drafts the posts"),
    ("Nothing is posted", "Nothing is posted")], RED, MEANS[17]!) { u, s in
    plabel("BEFORE-AFTER SHOTS")
    let a1 = eOut(pr(u, s.k("best pair"), 0.5))
    withAlpha(a1) {
        mockUI(40, 90, 150, 105, after: false); mockUI(200, 90, 150, 105, after: true)
        _ = pill("best pair", 130, 232, 20, CYAN)
    }
    let a2 = pr(u, s.k("social launch kit"), 0.5)
    arrow(365, 142, 420, 142, SKY, 5, a2)
    withAlpha(eOut(a2)) {
        fill(rr(430, 96, 300, 92, 18), al(RED, 0.16)); stroke(rr(430, 96, 300, 92, 18), al(RED, 0.9), 3)
        text("social-launch-kit", 580, 152, 26, INK, w: .bold, mono: true, align: 0.5, maxW: 270)
    }
    let a3 = pr(u, s.k("drafts the posts"), 0.5)
    arrow(580, 196, 580, 262, SKY, 5, a3)
    let posts: [(String, CGColor)] = [("Brand", CYAN), ("Personal", ORANGE), ("Partner note", RED)]
    for (i, p) in posts.enumerated() {
        let a = eOut(pr(u, s.k("drafts the posts") + 0.2 + Double(i) * 0.25, 0.45)), x = 40 + Double(i) * 265
        if a <= 0 { continue }
        moved(0, 20 * (1 - a)) {
            withAlpha(a) {
                fill(rr(x, 280, 245, 170, 16), al(hex("#0d1124"), 0.95)); stroke(rr(x, 280, 245, 170, 16), al(p.1, 0.8), 2)
                circle(x + 32, 318, 16, p.1); text(p.0, x + 58, 326, 22, INK, w: .bold)
                fill(rr(x + 18, 350, 200, 12, 6), al(INK, 0.5)); fill(rr(x + 18, 376, 160, 12, 6), al(INK, 0.35)); _ = pill("Try it →", x + 18, 418, 16, GREEN)
            }
        }
    }
    let dr = pr(u, s.k("Nothing is posted") - 0.2, 0.4)
    if dr > 0 {
        cg.saveGState(); cg.translateBy(x: 425, y: 370); cg.rotate(by: -0.2); let sc = lerp(1.8, 1, eOut(dr)); cg.scaleBy(x: sc, y: sc); cg.setAlpha(clamp(dr * 2) * 0.92)
        stroke(rr(-150, -50, 300, 100, 16), ORANGE, 8); text("DRAFT", 0, 26, 72, ORANGE, w: .heavy, align: 0.5, track: 8); cg.restoreGState()
    }
    let np = eOut(pr(u, s.k("Nothing is posted"), 0.5))
    withAlpha(np) {
        let p = CGMutablePath(); p.move(to: CGPoint(x: 60, y: 560)); p.addLine(to: CGPoint(x: 150, y: 528)); p.addLine(to: CGPoint(x: 112, y: 610)); p.addLine(to: CGPoint(x: 100, y: 574)); p.closeSubpath()
        fill(p, al(SKY, 0.7)); cross(105, 568, 90, RED, pr(u, s.k("Nothing is posted") + 0.3, 0.4), w: 10)
        text("nothing is posted", 190, 580, 30, INK, w: .semibold)
    }
    withAlpha(eOut(pr(u, s.k("social launch kit") + 0.2, 0.6))) {
        text("Before-after shots hands its best pair to the launch kit,", 40, 690, 23, MUTED, w: .medium, maxW: 770)
        text("which drafts the posts. Nothing is posted.", 40, 724, 23, MUTED, w: .medium, maxW: 770)
    }
}
