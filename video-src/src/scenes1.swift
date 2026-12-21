// Timeline, background, stings, intro, what-a-skill-is, outro.
import Foundation
import CoreGraphics

let LEAD = 0.25, TAIL = 0.35
// Meaning cards run alongside the narration: about 1 s of reading per 3.5 words.
func cardNeed(_ means: String) -> Double { Double(means.split(separator: " ").count) / 3.5 }
func cardStart(_ means: String, _ dur: Double) -> Double { dur - min(dur * 0.55, cardNeed(means) * 0.8) }
func cardHold(_ means: String, _ dur: Double) -> Double { max(0.4, cardNeed(means) - (dur - cardStart(means, dur))) }
final class Scene {
    let id: String; let audio: String?; let narr: String; var start = 0.0; var len = 0.0; var dur = 0.0
    let fadeIn: Bool, fadeOut: Bool, chrome: String?
    let draw: (Double, Scene) -> Void
    init(_ id: String, audio: String?, narr: String = "", len: Double = 0, fadeIn: Bool = true, fadeOut: Bool = true, chrome: String? = nil, draw: @escaping (Double, Scene) -> Void) {
        self.id = id; self.audio = audio; self.narr = narr; self.len = len; self.fadeIn = fadeIn; self.fadeOut = fadeOut; self.chrome = chrome; self.draw = draw
    }
    /// seconds into the narration at which `key` is spoken (proportional to characters), minus a small lead
    func k(_ key: String) -> Double {
        guard let r = narr.range(of: key) else { FileHandle.standardError.write("missing key '\(key)' in \(id)\n".data(using: .utf8)!); return 0 }
        return max(0, Double(narr.distance(from: narr.startIndex, to: r.lowerBound)) / Double(narr.count) * dur - 0.25)
    }
}
var LOGO: CGImage!

// MARK: background and chrome
func radial(_ cx: Double, _ cy: Double, _ r: Double, _ c: CGColor, _ a: Double) {
    let g = gradient([(0, al(c, a)), (1, al(c, 0))])
    cg.drawRadialGradient(g, startCenter: CGPoint(x: cx, y: cy), startRadius: 0, endCenter: CGPoint(x: cx, y: cy), endRadius: r, options: [])
}
let BG = gradient([(0, hex("#090c1a")), (0.55, hex("#140f26")), (1, hex("#1b0f1d"))])
func background(_ t: Double) {
    cg.drawLinearGradient(BG, start: .zero, end: CGPoint(x: 1920, y: 1080), options: [])
    radial(180 + 60 * sin(t * 0.21), 90 + 40 * cos(t * 0.17), 820, CYAN, 0.34)
    radial(980 + 120 * sin(t * 0.13 + 1), 1060, 640, RED, 0.2)
    radial(1820, 60 + 50 * sin(t * 0.19 + 2), 640, ORANGE, 0.24)
    cg.setStrokeColor(al(WHITE, 0.035)); cg.setLineWidth(1)
    for x in stride(from: 0.0, through: 1920, by: 60) { cg.move(to: CGPoint(x: x, y: 0)); cg.addLine(to: CGPoint(x: x, y: 1080)) }
    for y in stride(from: 0.0, through: 1080, by: 60) { cg.move(to: CGPoint(x: 0, y: y)); cg.addLine(to: CGPoint(x: 1920, y: y)) }
    cg.strokePath()
    cg.saveGState(); cg.clip(to: CGRect(x: 0, y: 1072, width: 1920, height: 8))
    cg.drawLinearGradient(BRAND, start: CGPoint(x: 0, y: 0), end: CGPoint(x: 1920, y: 0), options: []); cg.restoreGState()
}
func logoAt(_ cx: Double, _ cy: Double, _ d: Double, a: Double = 1, halo: Double = 0.7) {
    if a <= 0 { return }
    if halo > 0 {
        cg.saveGState(); cg.setShadow(offset: .zero, blur: d * 0.12, color: al(CYAN, 0.8 * a * halo))
        cg.addEllipse(in: CGRect(x: cx - d * 0.505, y: cy - d * 0.505, width: d * 1.01, height: d * 1.01)); cg.setStrokeColor(al(CYAN, 0.6 * a * halo)); cg.setLineWidth(d * 0.02); cg.strokePath()
        cg.restoreGState()
    }
    image(LOGO, cx - d / 2, cy - d / 2, d, d, a: a)
}
func chrome(_ label: String, _ a: Double) {
    withAlpha(a) {
        logoAt(76, 64, 76, halo: 0.4)
        text("open-skills", 128, 76, 30, INK, w: .bold)
        text(label, 1850, 74, 22, SKY, w: .bold, align: 1, track: 4)
    }
}

// MARK: particles for the stings
struct Particle { let a: Double, r0: Double, s: Double, c: CGColor, f: Double }
var PARTS: [Particle] = {
    var seed: UInt64 = 7, out: [Particle] = []
    func rnd() -> Double { seed = seed &* 6364136223846793005 &+ 1442695040888963407; return Double(seed >> 33) / Double(1 << 31) }
    let cols = [CYAN, SKY, RED, ORANGE, hex("#f58a3c")]
    for _ in 0..<220 { out.append(Particle(a: rnd() * 2 * .pi, r0: 650 + rnd() * 750, s: 2.5 + rnd() * 6, c: cols[Int(rnd() * 5) % 5], f: rnd())) }
    return out
}()
func ringSweeps(_ cx: Double, _ cy: Double, _ d: Double, _ lt: Double, _ t0: Double, fade: Double) {
    for (i, c) in [CYAN, RED, ORANGE].enumerated() {
        let q = eInOut(pr(lt, t0 + Double(i) * 0.18, 0.75)), r = d * 0.5 + 18 + Double(i) * 16
        cg.saveGState(); cg.setShadow(offset: .zero, blur: 22, color: al(c, 0.9 * fade))
        ring(cx, cy, r, al(c, fade), 7, from: -Double.pi / 2 + Double(i) * 0.9, sweep: 2 * .pi * q); cg.restoreGState()
    }
}
// MARK: 01 intro
var FOR_TEASER = false
let SKILLS12 = ["token-saver", "lean-coding", "lessons", "brief-writer", "run-reviewer", "no-loop-testing", "before-after-shots", "social-launch-kit", "keyboard-in-use-sign", "token-lean-overseer", "fine-print", "business-advanced"]
var SKILLS: [String] { FOR_TEASER ? SKILLS12 + ["build-naming"] : SKILLS12 }
func intro(_ lt: Double, _ s: Scene) {
    let m = eInOut(pr(lt, 0.1, 1.0))
    logoAt(960, lerp(430, 250, m), lerp(560, 280, m), halo: 0.7)
    neechy("OPEN SKILLS", 960, lerp(930, 540, m), cap: lerp(120, 130, m), align: 0.5)
    let u = lt - LEAD
    let sa = eOut(pr(u, s.k("Twelve free"), 0.6))
    let headline = FOR_TEASER ? "Thirteen free skills for AI coding agents" : "Twelve free skills for AI coding agents"
    text(headline, 960, 625 + 20 * (1 - sa), 44, INK, w: .semibold, align: 0.5, a: sa)
    // chips
    let c1 = eOut(pr(u, s.k("Claude Code"), 0.5)), c2 = eOut(pr(u, s.k("Cursor"), 0.5)), c3 = eOut(pr(u, s.k("five upgrades"), 0.5))
    let w1 = tw("Claude Code", 26, w: .semibold) + 42, w2 = tw("Cursor", 26, w: .semibold) + 42, w3 = tw("+ 5 upgrades in v1.2", 26, w: .semibold) + 42, gap = 22.0
    let x0 = 960 - (w1 + w2 + w3 + 2 * gap) / 2
    _ = pill("Claude Code", x0, 700, 26, CYAN, a: c1)
    _ = pill("Cursor", x0 + w1 + gap, 700, 26, ORANGE, a: c2)
    _ = pill("+ 5 upgrades in v1.2", x0 + w1 + w2 + 2 * gap, 700, 26, GREEN, a: c3)
    // skill pills: 3x4 for the film, 4 rows when the teaser includes build-naming
    let cols = 4, nSkills = SKILLS.count, nRows = (nSkills + cols - 1) / cols
    let rowH = nRows > 3 ? 52.0 : 62.0, y0 = nRows > 3 ? 770.0 : 784.0
    for row in 0..<nRows {
        let start = row * cols, end = min(start + cols, nSkills)
        let names = Array(SKILLS[start..<end])
        let ws = names.map { tw($0, 22, w: .semibold, mono: true) + 36 }
        let g = 20.0, total = ws.reduce(0, +) + g * Double(max(0, names.count - 1))
        var x = 960 - total / 2
        for (i, n) in names.enumerated() {
            let idx = start + i, a = eOut(pr(u, s.k("Twelve free") + 0.5 + Double(idx) * 0.12, 0.4))
            let edge = [CYAN, RED, ORANGE][idx % 3]
            moved(0, 24 * (1 - a)) { _ = pill(n, x, y0 + Double(row) * rowH, 22, edge, a: a, mono: true, padX: 18) }
            x += ws[i] + g
        }
    }
    let tg = eOut(pr(u, s.k("five upgrades"), 0.7))
    if tg > 0 { brandBar(960 - 700 * tg, 985, 1400 * tg, 6, a: tg) }
}

// Teaser-only still. Not on the film timeline (the film still says twelve).
func teaserBuildNaming(_ lt: Double, _ s: Scene) {
    let edge = GREEN
    _ = pill("SKILL 13 OF 13", 110, 160, 20, edge, a: 1)
    neechy("build-naming", 110, 278, cap: 84, reveal: 1, maxW: 760)
    text("Keep the current build's name clean. File older copies clearly.", 112, 340, 30, MUTED, w: .medium, a: 1, maxW: 780)
    let bullets = [
        "The current standalone keeps the clean name",
        "Older standalones are renamed and filed, never deleted",
        "Repo outputs stay put; a registry points to current"
    ]
    for (i, b) in bullets.enumerated() {
        let y = 440 + Double(i) * 92
        circle(132, y - 11, 20, al(edge, 0.25)); ring(132, y - 11, 20, al(edge, 1), 3)
        check(132, y - 11, 20, al(WHITE, 1), 1)
        text(b, 170, y, 32, INK, w: .semibold, a: 1, maxW: 740)
    }
    withAlpha(1) {
        card(960, 150, 850, 820, edge, r: 28)
        plabel("CURRENT", 1000, 230)
        folderIcon(1020, 280, 36, 28, open: 1, al(GREEN, 1))
        text("App.app", 1072, 304, 28, INK, w: .semibold, mono: true)
        text("the clean name, the one to open", 1072, 344, 22, MUTED, maxW: 680)
        plabel("OLDER, FILED", 1000, 430)
        folderIcon(1020, 480, 36, 28, open: 0, al(ORANGE, 1))
        text("App (old · 1 Dec 2026 · v0.6.0).app", 1072, 504, 24, INK, w: .semibold, mono: true, maxW: 680)
        text("renamed and filed, never deleted", 1072, 544, 22, MUTED, maxW: 680)
        check(1020, 660, 28, GREEN, 1)
        text("A registry points agents at the current one", 1064, 670, 24, INK, w: .semibold, maxW: 680)
    }
}

// MARK: 02 what a skill is
func folderIcon(_ x: Double, _ y: Double, _ w: Double, _ h: Double, open: Double, _ c: CGColor) {
    let tab = CGMutablePath(); tab.addPath(rr(x, y, w * 0.42, h * 0.3, 10)); fill(tab, al(c, 0.9))
    fill(rr(x, y + h * 0.14, w, h * 0.86, 14), al(c, 0.75))
    // front flap tilts open
    let f = CGMutablePath(), dy = h * 0.28 * open
    f.move(to: CGPoint(x: x + 10 * open, y: y + h * 0.3 + dy)); f.addLine(to: CGPoint(x: x + w - 10 * open, y: y + h * 0.3 + dy))
    f.addLine(to: CGPoint(x: x + w, y: y + h)); f.addLine(to: CGPoint(x: x, y: y + h)); f.closeSubpath()
    fill(f, c)
}
func docIcon(_ x: Double, _ y: Double, _ w: Double, _ h: Double, _ c: CGColor, a: Double = 1) {
    fill(rr(x, y, w, h, 10), al(WHITE, 0.92 * a))
    for i in 0..<4 { fill(rr(x + w * 0.16, y + h * (0.25 + Double(i) * 0.16), w * (i == 3 ? 0.4 : 0.68), h * 0.07, 3), al(c, 0.8 * a)) }
}
func whatSkill(_ lt: Double, _ s: Scene) {
    let u = lt - LEAD
    neechy("What a skill is", 110, 245, cap: 92, reveal: pr(lt, 0.1, 0.9))
    // stage A: the folder
    let a1 = eOut(pr(u, 0, 0.6)), op = eInOut(pr(u, s.k("Skill M D"), 0.7))
    withAlpha(a1) {
        card(110, 340, 470, 500, CYAN)
        text("THE FOLDER", 145, 392, 20, SKY, w: .bold, track: 3)
        folderIcon(210, 450, 270, 200, open: op, ORANGE)
        docIcon(290, 470 - 60 * op, 110, 140, CYAN, a: op)
        text("lean-coding/", 345, 720, 30, INK, w: .semibold, mono: true, align: 0.5)
        text("└ SKILL.md", 345, 770, 26, SKY, w: .medium, mono: true, align: 0.5, a: op)
    }
    // stage B: SKILL.md
    let a2 = eOut(pr(u, s.k("Skill M D"), 0.6)), ty = pr(u, s.k("Skill M D") + 0.3, 3.5)
    withAlpha(a2) {
        card(640, 340, 600, 500, RED)
        text("SKILL.md · PLAIN MARKDOWN", 675, 392, 20, SKY, w: .bold, track: 3)
        let lines = ["---", "name: lean-coding", "description: use for all", "  coding sessions to cut", "  wasted tokens ...", "---", "# Lean coding", "Find before you read ..."]
        let total = lines.reduce(0) { $0 + $1.count }
        var shown = Int(Double(total) * ty)
        let hi = eOut(pr(u, s.k("matches its description"), 0.5)) * (1 - pr(u, s.k("Install only"), 0.6))
        if hi > 0 { fill(rr(668, 500, 548, 138, 10), al(CYAN, 0.22 * hi)) }
        for (i, l) in lines.enumerated() {
            let n = min(shown, l.count); shown -= n
            if n <= 0 { break }
            let col: CGColor = l.hasPrefix("---") ? MUTED : l.hasPrefix("#") ? ORANGE : (l.hasPrefix("name") || l.hasPrefix("desc")) ? SKY : INK
            text(String(l.prefix(n)), 680, 450 + Double(i) * 46, 26, col, w: .medium, mono: true)
        }
    }
    // stage C: the agent
    let a3 = eOut(pr(u, s.k("The agent loads"), 0.6))
    withAlpha(a3) {
        card(1300, 340, 510, 500, ORANGE)
        text("THE AGENT", 1335, 392, 20, SKY, w: .bold, track: 3)
        let ld = eOut(pr(u, s.k("matches its description") + 0.6, 0.6))
        fill(rr(1340, 420, 430, 76, 16), al(WHITE, 0.08))
        text("task: “fix the login bug”", 1360, 468, 25, INK, w: .medium, maxW: 390)
        // agent core
        let pulse = 0.5 + 0.5 * sin(u * 4)
        cg.saveGState(); cg.setShadow(offset: .zero, blur: 30, color: al(CYAN, 0.6 * ld + 0.2 * pulse * ld)); circle(1555, 600, 62, al(CYAN, 0.25 + 0.5 * ld)); cg.restoreGState()
        ring(1555, 600, 62, CYAN, 4)
        text("agent", 1555, 610, 28, INK, w: .bold, align: 0.5)
        check(1640, 548, 34, GREEN, ld)
        text("loads lean-coding", 1555, 712, 26, GREEN, w: .semibold, align: 0.5, a: ld)
        let by = eOut(pr(u, s.k("by name"), 0.5)), typed = pr(u, s.k("slash lean-coding"), 1.0)
        fill(rr(1340, 750, 430, 66, 14), al(BLACK, 0.35 * by)); stroke(rr(1340, 750, 430, 66, 14), al(SKY, 0.6 * by), 2)
        let cmd = "/lean-coding"
        text("> " + String(cmd.prefix(Int(Double(cmd.count) * typed))), 1362, 793, 28, SKY, w: .semibold, mono: true, a: by)
    }
    // connectors
    let ca = eOut(pr(u, s.k("The agent loads"), 0.6))
    if ca > 0 {
        cg.saveGState(); cg.setAlpha(ca)
        line(582, 590, 636, 590, SKY, 4, dash: [8, 10]); line(1242, 590, 1296, 590, SKY, 4, dash: [8, 10]); cg.restoreGState()
    }
    // install only copies
    let ia = eOut(pr(u, s.k("Install only"), 0.6))
    withAlpha(ia) {
        fill(rr(110, 880, 1700, 110, 24), al(WHITE, 0.06)); stroke(rr(110, 880, 1700, 110, 24), al(GREEN, 0.7), 2.5)
        let fx = lerp(160, 260, eInOut(pr(u, s.k("Install only") + 0.3, 1.2)))
        folderIcon(fx, 905, 80, 60, open: 0, ORANGE)
        text("Install only copies folders", 400, 948, 36, INK, w: .semibold)
        let na = eOut(pr(u, s.k("nothing runs"), 0.5))
        text("nothing runs at install time", 1770, 948, 36, GREEN, w: .semibold, align: 1, a: na)
    }
}

// MARK: 14 outro
func southernCross(_ cx: Double, _ cy: Double, _ sc: Double, _ prog: Double) {
    let stars: [(Double, Double, Double)] = [(0, -60, 1), (0, 66, 1), (-36, 0, 0.9), (34, -12, 0.9), (16, 30, 0.55)]
    for (i, st) in stars.enumerated() {
        let q = eBack(pr(prog, Double(i) * 0.15, 0.4)); if q <= 0 { continue }
        let r = 13 * st.2 * sc * q, p = CGMutablePath()
        for j in 0..<14 { let ang = Double(j) * .pi / 7 - .pi / 2, rr = j % 2 == 0 ? r : r * 0.45
            let pt = CGPoint(x: cx + st.0 * sc + cos(ang) * rr, y: cy + st.1 * sc + sin(ang) * rr); if j == 0 { p.move(to: pt) } else { p.addLine(to: pt) } }
        p.closeSubpath(); fill(p, WHITE)
    }
}
func outro(_ lt: Double, _ s: Scene) {
    let u = lt - LEAD
    logoAt(960, 300, 320, a: eOut(pr(lt, 0, 0.6)), halo: 0.8)
    neechy("OPEN SKILLS", 960, 610, cap: 110, align: 0.5, reveal: pr(lt, 0.1, 0.9))
    let f1 = eOut(pr(u, s.k("free"), 0.5)), f2 = eOut(pr(u, s.k("MIT"), 0.5))
    let w1 = tw("Free", 28, w: .semibold) + 45, w2 = tw("MIT licence", 28, w: .semibold) + 45
    let x0 = 960 - (w1 + w2 + 24) / 2
    _ = pill("Free", x0, 700, 28, GREEN, a: f1); _ = pill("MIT licence", x0 + w1 + 24, 700, 28, CYAN, a: f2)
    let au = pr(u, s.k("Made in Australia"), 1.0)
    let mw = tw("Made in Australia", 38, w: .semibold)
    southernCross(960 - mw / 2 - 62, 790, 0.85, au)
    text("Made in Australia", 960 - mw / 2 + 10, 802, 38, INK, w: .semibold, a: eOut(au * 2))
    text("github.com/NeechyGits/open-skills", 960, 890, 32, SKY, w: .semibold, mono: true, align: 0.5, a: eOut(pr(u, s.k("by Neech Media"), 0.6)))
}
