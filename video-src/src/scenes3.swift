// Skill scenes 6-10 and the install scene.
import Foundation
import CoreGraphics

// 8 no-loop-testing
let noLoop = skillScene(6, "no-loop-testing", "Tests without retry loops", [
    ("Each test runs once", "runs each test once"), ("On failure: 2 attempts max", "at most two"), ("Record it, move on", "records the result"),
    ("Pass on retry → FLAKY.md", "Flaky"), ("Not counted as a clean pass", "not a clean pass")], ORANGE, MEANS[6]!) { u, s in
    plabel("NO RETRY LOOPS")
    // spinning loop, then crossed out
    let spin = u * 2.2 * (1 - pr(u, 1.4, 0.6))
    cg.saveGState(); cg.translateBy(x: 150, y: 220); cg.rotate(by: spin)
    ring(0, 0, 78, al(ORANGE, 0.9), 12, from: 0.3, sweep: 5.2)
    let ah = CGMutablePath(); ah.move(to: CGPoint(x: 78 * cos(5.5) + 22, y: 78 * sin(5.5) - 4)); ah.addLine(to: CGPoint(x: 78 * cos(5.5) - 6, y: 78 * sin(5.5) - 26)); ah.addLine(to: CGPoint(x: 78 * cos(5.5) - 10, y: 78 * sin(5.5) + 16)); ah.closeSubpath(); fill(ah, ORANGE)
    cg.restoreGState()
    cross(150, 220, 150, RED, pr(u, 1.2, 0.5), w: 14)
    text("retry until green", 150, 345, 22, MUTED, mono: true, align: 0.5)
    // run once
    let r1 = pr(u, s.k("runs each test once"), 1.2)
    text("test_login", 320, 160, 26, INK, w: .semibold, mono: true)
    fill(rr(320, 182, 480, 26, 13), al(WHITE, 0.08)); fill(rr(320, 182, 480 * eInOut(r1), 26, 13), al(CYAN, 0.8))
    _ = pill("run 1×", 320, 262, 20, CYAN, a: eOut(pr(u, s.k("runs each test once") + 0.8, 0.4)), mono: true)
    // attempts
    plabel("ON FAILURE", 40, 430, a: eOut(pr(u, s.k("On failure"), 0.4)))
    let atts: [(String, Double, CGColor, Bool)] = [("attempt 1", s.k("On failure"), RED, false), ("attempt 2", s.k("at most two"), GREEN, true)]
    for (i, at) in atts.enumerated() {
        let y = 470 + Double(i) * 70, a = eOut(pr(u, at.1, 0.4)), q = eInOut(pr(u, at.1 + 0.2, 1.0))
        if a <= 0 { continue }
        text(at.0, 40, y + 22, 24, INK, w: .semibold, mono: true, a: a)
        fill(rr(210, y, 420, 30, 15), al(WHITE, 0.08 * a)); fill(rr(210, y, 420 * q, 30, 15), al(at.2, 0.8 * a))
        if at.3 { check(670, y + 15, 30, GREEN, pr(u, at.1 + 1.2, 0.3)) } else { cross(670, y + 15, 26, RED, pr(u, at.1 + 1.2, 0.3), w: 6) }
    }
    _ = pill("recorded · move on", 40, 640, 22, CYAN, a: eOut(pr(u, s.k("records the result"), 0.5)))
    // FLAKY.md
    let fa = eOut(pr(u, s.k("Flaky") - 0.6, 0.5))
    withAlpha(fa) {
        fill(rr(370, 610, 440, 170, 16), al(BLACK, 0.35)); stroke(rr(370, 610, 440, 170, 16), al(ORANGE, 0.8), 2)
        text("FLAKY.md", 394, 652, 24, ORANGE, w: .bold, mono: true)
        let l = "test_login: passed on try 2,", l2 = "no code change"
        let q = pr(u, s.k("Flaky"), 1.4), n = Int(Double(l.count + l2.count) * q)
        text(String(l.prefix(n)), 394, 700, 20, INK, mono: true)
        if n > l.count { text(String(l2.prefix(n - l.count)), 394, 732, 20, INK, mono: true) }
        _ = pill("not a clean pass", 590, 652, 17, RED, a: eOut(pr(u, s.k("not a clean pass"), 0.4)))
    }
}

// 9 before-after-shots
func mockUI(_ x: Double, _ y: Double, _ w: Double, _ h: Double, after: Bool) {
    fill(rr(x, y, w, h, 6), after ? hex("#1d2445") : hex("#2a2d36"))
    fill(rr(x + w * 0.08, y + h * 0.1, w * 0.5, h * 0.08, 4), after ? SKY : al(MUTED, 0.6))
    for i in 0..<3 { fill(rr(x + w * 0.08, y + h * (0.28 + Double(i) * 0.12), w * (0.84 - Double(i) * 0.15), h * 0.06, 3), al(after ? INK : MUTED, after ? 0.7 : 0.4)) }
    fill(rr(x + w * 0.08, y + h * 0.72, w * 0.42, h * 0.14, h * 0.07), after ? ORANGE : al(MUTED, 0.5))
}
let beforeAfter = skillScene(7, "before-after-shots", "Matching before and after screenshots of a UI change", [
    ("Same size, theme and state", "same size"), ("Best 2–3 pairs kept", "keep the best"), ("With captions", "captions"),
    ("No logs or secrets in images", "No logs"), ("No real customer data", "customer data")], CYAN, MEANS[7]!) { u, s in
    plabel("SAME SIZE · SAME THEME · SAME STATE")
    let frames: [(Double, Double, Double, Double, String)] = [(40, 110, 170, 300, "phone"), (240, 110, 250, 300, "tablet"), (520, 130, 290, 210, "desktop")]
    for (i, f) in frames.enumerated() {
        let a = eOut(pr(u, Double(i) * 0.3, 0.5))
        if a <= 0 { continue }
        withAlpha(a) {
            fill(rr(f.0 - 8, f.1 - 8, f.2 + 16, f.3 + 16, 16), hex("#0b0e1c")); stroke(rr(f.0 - 8, f.1 - 8, f.2 + 16, f.3 + 16, 16), al(INK, 0.5), 2)
            let pos = 0.5 + 0.38 * sin(u * 1.3 + Double(i) * 1.1), split = f.0 + f.2 * pos
            cg.saveGState(); cg.clip(to: CGRect(x: f.0, y: f.1, width: split - f.0, height: f.3)); mockUI(f.0, f.1, f.2, f.3, after: false); cg.restoreGState()
            cg.saveGState(); cg.clip(to: CGRect(x: split, y: f.1, width: f.0 + f.2 - split, height: f.3)); mockUI(f.0, f.1, f.2, f.3, after: true); cg.restoreGState()
            line(split, f.1 - 4, split, f.1 + f.3 + 4, WHITE, 4); circle(split, f.1 + f.3 / 2, 14, WHITE)
            text(f.4, f.0 + f.2 / 2, f.1 + f.3 + 46, 20, MUTED, w: .semibold, align: 0.5)
            fill(rr(f.0 + 6, f.1 + f.3 - 30, 64, 22, 6), al(BLACK, 0.6)); text("BEFORE", f.0 + 38, f.1 + f.3 - 14, 13, MUTED, w: .bold, align: 0.5, track: 1)
            fill(rr(f.0 + f.2 - 62, f.1 + f.3 - 30, 56, 22, 6), al(BLACK, 0.6)); text("AFTER", f.0 + f.2 - 34, f.1 + f.3 - 14, 13, SKY, w: .bold, align: 0.5, track: 1)
        }
    }
    // kept pairs
    let ka = eOut(pr(u, s.k("keep the best") - 0.2, 0.5))
    plabel("KEPT", 40, 530, a: ka)
    for j in 0..<3 {
        let a = eOut(pr(u, s.k("keep the best") + Double(j) * 0.3, 0.4)), x = 40 + Double(j) * 262
        if a <= 0 { continue }
        withAlpha(a) {
            mockUI(x, 550, 110, 70, after: false); mockUI(x + 120, 550, 110, 70, after: true)
            text(["login, 375 px", "menu, 768 px", "home, 1440 px"][j], x, 652, 19, INK, w: .medium, a: eOut(pr(u, s.k("captions") + Double(j) * 0.2, 0.4)))
        }
    }
    let na = eOut(pr(u, s.k("No logs"), 0.5))
    plabel("NEVER IN AN IMAGE", 40, 706, a: na)
    var x = 40.0
    for (lab, key) in [("logs", "No logs"), ("secrets", "secrets"), ("customer data", "customer data")] {
        let a = eOut(pr(u, s.k(key), 0.4)), w = pill(lab, x, 752, 22, RED, a: a)
        strike(x + 12, 752, w - 24, RED, pr(u, s.k(key) + 0.3, 0.4)); x += w + 18
    }
}

// 10 social-launch-kit
let socialKit = skillScene(8, "social-launch-kit", "Draft launch posts from your evidence and README", [
    ("From evidence + README", "evidence"), ("Brand, personal, partner note", "brand, personal"), ("Hook, call to action, [link]", "hook"),
    ("Drafts only", "Drafts only"), ("Never posts or sends", "Never posts")], RED, MEANS[8]!) { u, s in
    plabel("IN")
    let e1 = eOut(pr(u, s.k("evidence"), 0.5)), e2 = eOut(pr(u, s.k("README"), 0.5))
    withAlpha(e1) { mockUI(40, 100, 200, 130, after: true); text("evidence/", 40, 262, 20, INK, w: .semibold, mono: true) }
    withAlpha(e2) { docIcon(40, 300, 160, 200, CYAN); text("README.md", 40, 540, 20, INK, w: .semibold, mono: true) }
    let fl = eOut(pr(u, s.k("brand, personal") - 0.4, 0.6))
    if fl > 0 { line(250, 320, 250 + 40 * fl, 320, al(SKY, fl), 5); let p = CGMutablePath(); p.move(to: CGPoint(x: 296, y: 320)); p.addLine(to: CGPoint(x: 280, y: 306)); p.addLine(to: CGPoint(x: 280, y: 334)); p.closeSubpath(); fill(p, al(SKY, fl)) }
    plabel("OUT · DRAFTS", 320, 62, a: fl)
    let brandLine = FOR_TEASER ? "Thirteen lean skills for AI agents." : "Twelve lean skills for AI agents."
    let posts: [(String, String, CGColor, String)] = [("Brand", brandLine, CYAN, "brand"), ("Personal", "I built these for my own runs.", ORANGE, "personal"), ("Partner note", "Thought this might help your team.", RED, "partner note")]
    let hk = eOut(pr(u, s.k("hook"), 0.4)), cta = eOut(pr(u, s.k("call to action"), 0.4)), lk = eOut(pr(u, s.k("link placeholder"), 0.4))
    for (i, p) in posts.enumerated() {
        let a = eOut(pr(u, s.k(p.3), 0.5)), y = 96 + Double(i) * 190, x = 320 + Double(i) * 8
        if a <= 0 { continue }
        moved(40 * (1 - a), 0) {
            withAlpha(a) {
                fill(rr(x, y, 480, 170, 16), al(hex("#0d1124"), 0.95)); stroke(rr(x, y, 480, 170, 16), al(p.2, 0.8), 2)
                circle(x + 36, y + 36, 18, p.2); text(p.0, x + 66, y + 44, 22, INK, w: .bold)
                if hk > 0 { fill(rr(x + 20, y + 66, 440 * hk, 36, 8), al(hex("#ffd166"), 0.18)) }
                text(p.1, x + 26, y + 92, 21, INK, w: .semibold, maxW: 430)
                _ = pill("Try it →", x + 22, y + 136, 17, GREEN, a: max(0.35, cta))
                text("[link]", x + 460, y + 142, 19, SKY, w: .semibold, mono: true, align: 1, a: max(0.35, lk))
            }
        }
    }
    let dr = pr(u, s.k("Drafts only"), 0.4)
    if dr > 0 {
        cg.saveGState(); cg.translateBy(x: 560, y: 380); cg.rotate(by: -0.28); let sc = lerp(1.8, 1, eOut(dr)); cg.scaleBy(x: sc, y: sc); cg.setAlpha(clamp(dr * 2) * 0.9)
        stroke(rr(-170, -56, 340, 112, 16), ORANGE, 8); text("DRAFT", 0, 28, 80, ORANGE, w: .heavy, align: 0.5, track: 10); cg.restoreGState()
    }
    let np = eOut(pr(u, s.k("Never posts"), 0.5))
    withAlpha(np) {
        let p = CGMutablePath(); p.move(to: CGPoint(x: 60, y: 700)); p.addLine(to: CGPoint(x: 150, y: 668)); p.addLine(to: CGPoint(x: 112, y: 750)); p.addLine(to: CGPoint(x: 100, y: 714)); p.closeSubpath()
        fill(p, al(SKY, 0.7)); cross(105, 708, 90, RED, pr(u, s.k("Never posts") + 0.3, 0.4), w: 10)
        text("never posts or sends", 190, 720, 30, INK, w: .semibold)
    }
}

// 11 keyboard-in-use-sign
let kbSign = skillScene(9, "keyboard-in-use-sign", "A notice before real keyboard or mouse automation", [
    ("Sign up before automation", "shows a notice"), ("Taken down afterwards", "takes it down"), ("Held by a flag file", "flag file"),
    ("Costs no tokens while up", "no tokens"), ("Needs the kbsign command", "k b sign")], ORANGE, MEANS[9]!) { u, s in
    let on1 = (u > 0.3 && u < s.k("takes it down") + 0.6), on2 = (u > s.k("flag file") && u < s.k("The pack"))
    var on = (on1 || on2) ? 1.0 : 0.0
    let st = on1 ? 0.3 : s.k("flag file")
    if on > 0 && u - st < 0.6 { on = [1, 0.2, 1, 0.4, 1, 1][min(5, Int((u - st) * 10))] }
    // monitor
    fill(rr(150, 250, 550, 340, 22), hex("#0b0e1c")); stroke(rr(150, 250, 550, 340, 22), al(INK, 0.55), 3)
    fill(rr(170, 270, 510, 280, 8), hex("#1d2445"))
    mockUI(190, 290, 300, 240, after: true)
    fill(rr(400, 590, 50, 60, 4), al(INK, 0.35)); fill(rr(330, 646, 190, 12, 6), al(INK, 0.45))
    // keyboard
    fill(rr(200, 680, 450, 100, 14), al(INK, 0.16)); stroke(rr(200, 680, 450, 100, 14), al(INK, 0.4), 2)
    let hot = on > 0 ? Int(u * 9) % 30 : -1
    for r in 0..<3 { for c in 0..<10 { let i = r * 10 + c
        fill(rr(215 + Double(c) * 43, 692 + Double(r) * 28, 37, 22, 5), i == hot || i == (hot * 7) % 30 && on > 0 ? ORANGE : al(INK, 0.3)) } }
    // cursor moving while on
    if on1 || on2 {
        let cx = 520 + 100 * sin(u * 1.7), cy = 380 + 80 * cos(u * 1.3), p = CGMutablePath()
        p.move(to: CGPoint(x: cx, y: cy)); p.addLine(to: CGPoint(x: cx, y: cy + 34)); p.addLine(to: CGPoint(x: cx + 9, y: cy + 26)); p.addLine(to: CGPoint(x: cx + 24, y: cy + 26)); p.closeSubpath()
        fill(p, WHITE); stroke(p, BLACK, 2)
    }
    // neon sign
    let sx = 160.0, sy = 80.0
    stroke(rr(sx, sy, 530, 120, 24), al(INK, 0.18), 4)
    if on > 0 {
        cg.saveGState(); cg.setShadow(offset: .zero, blur: 40, color: al(ORANGE, on)); stroke(rr(sx, sy, 530, 120, 24), al(ORANGE, on), 6); cg.restoreGState()
        cg.saveGState(); cg.setShadow(offset: .zero, blur: 30, color: al(hex("#ff9a4d"), on))
        text("KEYBOARD IN USE", sx + 265, sy + 78, 52, al(hex("#ffd2ad"), on), w: .heavy, align: 0.5, track: 3); cg.restoreGState()
    } else {
        text("KEYBOARD IN USE", sx + 265, sy + 78, 52, al(INK, 0.15), w: .heavy, align: 0.5, track: 3)
    }
    // right column notes
    let fa = eOut(pr(u, s.k("flag file"), 0.5))
    withAlpha(fa) {
        docIcon(730, 250, 80, 100, ORANGE)
        text("flag", 770, 380, 20, INK, w: .semibold, mono: true, align: 0.5)
        text(on2 ? "up" : "gone", 770, 410, 20, on2 ? ORANGE : MUTED, w: .bold, mono: true, align: 0.5)
    }
    let ta = eOut(pr(u, s.k("no tokens"), 0.5))
    withAlpha(ta) {
        text("tokens", 770, 470, 20, MUTED, w: .semibold, align: 0.5)
        fill(rr(745, 485, 50, 90, 10), al(WHITE, 0.08)); fill(rr(745, 571, 50, 4, 2), GREEN)
        text("0", 770, 610, 30, GREEN, w: .bold, mono: true, align: 0.5)
    }
    let ka = eOut(pr(u, s.k("k b sign"), 0.5))
    if ka > 0 {
        fill(rr(168, 268, 514, 284, 8), al(hex("#05070f"), ka))
        text("$ kbsign on \"typing\" \"form\"", 180, 330, 24, SKY, w: .semibold, mono: true, a: ka, maxW: 500)
        text("$ kbsign off", 180, 380, 24, SKY, w: .semibold, mono: true, a: ka)
        text("$ kbsign status", 180, 430, 24, SKY, w: .semibold, mono: true, a: ka)
        text("sign: off", 180, 470, 24, GREEN, w: .semibold, mono: true, a: ka)
        text("app not included · put kbsign on PATH", 425, 545, 19, ORANGE, w: .semibold, align: 0.5, a: eOut(pr(u, s.k("not the app"), 0.5)), maxW: 500)
    }
}

// 12 token-lean-overseer
let overseer = skillScene(10, "token-lean-overseer", "For the session that directs long runs", [
    ("Targeted reads, compact briefs", "targeted reads"), ("One message per milestone", "one message"), ("No duplicate polling", "no duplicate"),
    ("Pause credit work when idle", "a stop")], CYAN, MEANS[10]!) { u, s in
    plabel("OVERSEER")
    let ox = 425.0, oy = 160.0
    let runs = [110.0, 320, 530, 740], speeds = [0.11, 0.075, 0.09, 0.06]
    let stopT = s.k("a stop") + 0.5
    for (i, rx) in runs.enumerated() {
        let a = eOut(pr(u, Double(i) * 0.25, 0.5))
        if a <= 0 { continue }
        line(ox, oy + 60, rx, 380, al(SKY, 0.45 * a), 3, dash: [10, 10])
        // brief packets travel down
        let bt = pr(u, s.k("compact briefs") + Double(i) * 0.2, 0.9)
        if bt > 0 && bt < 1 { let px = lerp(ox, rx, eInOut(bt)), py = lerp(oy + 60, 380, eInOut(bt)); fill(rr(px - 14, py - 18, 28, 36, 5), WHITE); fill(rr(px - 8, py - 8, 16, 4, 2), CYAN) }
        var prog = clamp(u * speeds[i])
        let paused = i == 3 && u > stopT
        if i == 3 { prog = clamp(min(u, stopT) * speeds[i]) }
        withAlpha(a) {
            fill(rr(rx - 90, 380, 180, 170, 16), al(WHITE, 0.07)); stroke(rr(rx - 90, 380, 180, 170, 16), al(paused ? MUTED : CYAN, 0.75), 2)
            text("run \(i + 1)", rx, 420, 22, INK, w: .bold, align: 0.5)
            fill(rr(rx - 70, 440, 140, 14, 7), al(WHITE, 0.1)); fill(rr(rx - 70, 440, 140 * prog, 14, 7), paused ? MUTED : GREEN)
            text("tokens", rx - 70, 488, 18, MUTED, w: .semibold)
            fill(rr(rx - 70, 496, 140, 8, 4), al(WHITE, 0.1)); fill(rr(rx - 70, 496, 140 * (0.12 + 0.18 * prog), 8, 4), SKY)
            if paused { fill(rr(rx - 16, 516, 10, 24, 3), ORANGE); fill(rr(rx + 6, 516, 10, 24, 3), ORANGE) }
        }
        // milestone message goes up once
        let mt = pr(u, s.k("one message") + Double(i) * 0.45, 1.0)
        if mt > 0 && mt < 1 && i < 3 {
            let px = lerp(rx, ox, eInOut(mt)), py = lerp(380, oy + 60, eInOut(mt))
            fill(rr(px - 18, py - 12, 36, 24, 4), ORANGE); let p = CGMutablePath(); p.move(to: CGPoint(x: px - 18, y: py - 12)); p.addLine(to: CGPoint(x: px, y: py + 2)); p.addLine(to: CGPoint(x: px + 18, y: py - 12)); stroke(p, WHITE, 2)
        }
    }
    // overseer node
    cg.saveGState(); cg.setShadow(offset: .zero, blur: 30, color: al(CYAN, 0.7)); circle(ox, oy, 60, al(CYAN, 0.3)); cg.restoreGState()
    ring(ox, oy, 60, CYAN, 4)
    cg.saveGState(); cg.translateBy(x: ox, y: oy); cg.rotate(by: 0.4 * sin(u * 0.9))
    let nd = CGMutablePath(); nd.move(to: CGPoint(x: 0, y: -42)); nd.addLine(to: CGPoint(x: 10, y: 0)); nd.addLine(to: CGPoint(x: -10, y: 0)); nd.closeSubpath(); fill(nd, ORANGE)
    let nd2 = CGMutablePath(); nd2.move(to: CGPoint(x: 0, y: 42)); nd2.addLine(to: CGPoint(x: 10, y: 0)); nd2.addLine(to: CGPoint(x: -10, y: 0)); nd2.closeSubpath(); fill(nd2, INK)
    cg.restoreGState()
    // duplicate polling
    let dp = eOut(pr(u, s.k("no duplicate"), 0.4))
    if dp > 0 {
        withAlpha(dp) {
            _ = pill("poll", 580, 250, 18, GREEN, mono: true)
            _ = pill("poll again", 580, 300, 18, RED, mono: true)
            strike(590, 300, 140, RED, pr(u, s.k("no duplicate") + 0.3, 0.3))
        }
    }
    let sa = eOut(pr(u, stopT, 0.5))
    text("nothing visible: credit work paused", 425, 600, 22, ORANGE, w: .semibold, align: 0.5, a: sa, maxW: 760)
    var x = 40.0
    for (lab, key) in [("targeted reads", "targeted reads"), ("compact briefs", "compact briefs"), ("1 message / milestone", "one message")] {
        x += pill(lab, x, 680, 20, CYAN, a: eOut(pr(u, s.k(key), 0.4))) + 14
    }
    x = 40
    for (lab, key) in [("no duplicate polling", "no duplicate"), ("stop idle credit work", "a stop")] {
        x += pill(lab, x, 750, 20, ORANGE, a: eOut(pr(u, s.k(key), 0.4))) + 14
    }
}

// 13 install
func zipIcon(_ x: Double, _ y: Double, _ w: Double, _ h: Double) {
    fill(rr(x, y, w, h, 10), al(ORANGE, 0.9)); for i in 0..<5 { fill(rr(x + w / 2 - 5, y + 8 + Double(i) * 14, 10, 8, 2), al(BLACK, 0.5)) }
    fill(rr(x + w / 2 - 10, y + h * 0.62, 20, 18, 4), al(WHITE, 0.9))
}
func install(_ lt: Double, _ s: Scene) {
    let u = lt - LEAD
    neechy("Install", 110, 232, cap: 92, reveal: pr(lt, 0.05, 0.6))
    text("No admin rights · no network · nothing runs at install time", 112, 292, 28, MUTED, w: .medium, a: eOut(pr(lt, 0.4, 0.6)), maxW: 800)
    // step 1
    let a1 = eOut(pr(u, s.k("grab a zip"), 0.5))
    withAlpha(a1) {
        zipIcon(112, 340, 64, 84)
        text("open-skills-all.zip", 200, 376, 32, INK, w: .semibold, mono: true)
        text("from the GitHub release, or a single-skill zip", 200, 414, 24, MUTED, maxW: 680)
    }
    // step 2 installers
    let rows: [(String, String, String?)] = [("Mac", "double-click Install.command", nil), ("Windows", "run install.ps1", nil), ("Terminal", "sh install.sh", "sh install.sh --yes  → all into ~/.claude/skills")]
    for (i, r) in rows.enumerated() {
        let a = eOut(pr(u, s.k("run the installer") + Double(i) * 0.35, 0.45)), y = 478 + Double(i) * 74
        if a <= 0 { continue }
        moved(-30 * (1 - a), 0) {
            withAlpha(a) {
                _ = pill(r.0, 112, y, 22, [CYAN, RED, ORANGE][i], padX: 0)
                text(r.1, 290, y + 9, 26, INK, w: .semibold, mono: true, maxW: 600)
            }
        }
    }
    let ya = eOut(pr(u, s.k("copies the skills") + 0.8, 0.5))
    text("sh install.sh --yes  copies everything, no questions", 290, 690, 23, SKY, mono: true, a: ya, maxW: 600)
    let n1 = eOut(pr(u, s.k("no admin"), 0.4)), n2 = eOut(pr(u, s.k("no network"), 0.4))
    let w1 = pill("no admin rights", 112, 762, 22, GREEN, a: n1)
    _ = pill("no network", 112 + w1 + 16, 762, 22, GREEN, a: n2)
    let ha = eOut(pr(u, s.k("by hand"), 0.5))
    text("Or copy folders by hand into ~/.claude/skills/ or <project>/.claude/skills/", 112, 838, 24, INK, w: .medium, a: ha, maxW: 790)
    // prompt
    let pa = eOut(pr(u, s.k("new session"), 0.5)), typed = pr(u, s.k("type slash"), 1.2)
    withAlpha(pa) {
        fill(rr(112, 880, 600, 66, 14), al(BLACK, 0.4)); stroke(rr(112, 880, 600, 66, 14), al(SKY, 0.7), 2)
        let c = "/lean-coding"; text("> " + String(c.prefix(Int(Double(c.count) * typed))), 136, 923, 28, SKY, w: .semibold, mono: true)
        if Int(u * 2.5) % 2 == 0 { fill(rr(136 + tw("> " + String(c.prefix(Int(Double(c.count) * typed))), 28, w: .semibold, mono: true) + 4, 898, 14, 32, 2), al(SKY, 0.8)) }
    }
    // right: destination tree
    withAlpha(eOut(pr(lt, 0.2, 0.6))) {
        card(960, 150, 850, 820, CYAN, r: 28)
        plabel("WHERE THEY GO", 1000, 212)
        let da = eOut(pr(u, s.k("copies the skills") - 0.3, 0.5))
        var x = 1000.0
        for (i, d) in ["~/.claude/skills", "~/.cursor/skills", "both", "a folder you pick"].enumerated() {
            x += pill(d, x, 262, 19, i == 0 ? GREEN : CYAN, a: da * (i == 0 ? 1 : 0.85), mono: i < 2) + 12
        }
        text("~/.claude/skills/", 1000, 340, 26, INK, w: .bold, mono: true, a: da)
        let cp = s.k("copies the skills")
        let perCol = FOR_TEASER ? 7 : 6, rowH = FOR_TEASER ? 36.0 : 43.0
        for (i, n) in SKILLS.enumerated() {
            let a = eOut(pr(u, cp + 0.1 + Double(i) * 0.16, 0.35)), col = i / perCol, row = i % perCol
            if a <= 0 { continue }
            let x = 1020 + Double(col) * 390, y = 386 + Double(row) * rowH
            moved(0, -16 * (1 - a)) {
                folderIcon(x, y - 22, 30, 24, open: 0, al(ORANGE, a))
                text(n + "/", x + 42, y, 21, INK, w: .medium, mono: true, a: a, maxW: 330)
            }
        }
        // backup
        let ba = eOut(pr(u, s.k("backed up"), 0.5)), mv = eInOut(pr(u, s.k("backed up") + 0.4, 1.0))
        withAlpha(ba) {
            plabel("ALREADY THERE? BACKED UP, NEVER DELETED", 1000, 650)
            fill(rr(1000, 672, 770, 120, 14), al(WHITE, 0.05))
            text("lean-coding/  (your old copy)", 1024, 708, 21, al(ORANGE, 1 - 0.5 * mv), mono: true)
            text("→ ~/.claude/skills-backups/lean-coding.bak-<date-time>", 1024, 760, 20, SKY, w: .semibold, mono: true, a: mv, maxW: 730)
        }
        let ca = eOut(pr(u, s.k("local config"), 0.5))
        withAlpha(ca) {
            check(1020, 850, 28, GREEN, ca)
            text("config.local.yml carried over", 1052, 860, 24, INK, w: .semibold, mono: true)
        }
        text("then in a new session: /skill-name", 1000, 930, 22, MUTED, w: .medium, a: pa)
    }
}

func meansSummary(_ lt: Double, _ s: Scene) {
    neechy("What it means for you", 960, 250, cap: 92, style: .split, align: 0.5, reveal: pr(lt, 0.05, 0.6), maxW: 1700)
    let lines = [
        "Your limits go further.",
        "Your apps don't get broken by accident.",
        "You see proof of every change.",
        "You get marketing material along the way.",
        "Skills that check, learn and draft for you.",
        "Free for anyone on GitHub.",
    ]
    for (i, ln) in lines.enumerated() {
        let a = eOut(pr(lt, 0.3 + Double(i) * 0.55, 0.35))
        if a <= 0 { continue }
        moved(0, 16 * (1 - a)) {
            text(ln, 960, 390 + Double(i) * 96, 44, i == 4 ? SKY : INK, w: .semibold, align: 0.5, a: a, maxW: 1700)
        }
    }
}

// v5.1: caption-only card before the summary (no narration)
func worksTogether(_ lt: Double, _ s: Scene) {
    neechy("They work together", 960, 250, cap: 92, style: .split, align: 0.5, reveal: pr(lt, 0.05, 0.6), maxW: 1700)
    let lines = [
        "All 12 skills stack. None of them clash.",
        "Each one handles a different part of a run:",
        "saving tokens, testing once, keeping lessons, briefs, legal checks…",
        "Where two overlap, the stricter rule wins.",
        "And no skill ever removes or hides a feature.",
    ]
    for (i, ln) in lines.enumerated() {
        let a = eOut(pr(lt, 0.3 + Double(i) * 0.5, 0.35))
        if a <= 0 { continue }
        moved(0, 16 * (1 - a)) {
            text(ln, 960, 400 + Double(i) * 96, i == 2 ? 38 : 44, i == 2 ? MUTED : (i == 4 ? SKY : INK), w: .semibold, align: 0.5, a: a, maxW: 1700)
        }
    }
}
