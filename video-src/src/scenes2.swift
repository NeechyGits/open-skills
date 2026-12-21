// The ten skill scenes: title and timed key points on the left, an animated explainer panel on the right.
import Foundation
import AppKit
import CoreGraphics

let PX = 960.0, PY = 150.0, PW = 850.0, PH = 820.0

let MEANS = [
    1: "Claude reads only the parts of files it needs, so your Claude plan lasts longer.",
    2: "Tighter code edits, and it can never quietly remove or hide a feature you didn't ask it to touch.",
    3: "Claude keeps a notebook of mistakes and fixes and reads it first, so it doesn't repeat them.",
    4: "Turns a quick ask into a clear, safe job card, so fewer wasted runs.",
    5: "A cheap check that grades the run, giving you “passed, here's the proof” instead of logs.",
    6: "Each test runs once, twice at most, so no hours burned re-running a failing test.",
    7: "Matching before and after screenshots, so you can see what changed, plus ready-made social posts.",
    8: "Drafts your launch posts and captions from the results; you still post them yourself.",
    9: "A big sign on your Mac whenever an AI is about to click or type, so you know not to touch the mouse.",
    10: "The AI running Claude checks in briefly instead of constantly, so its usage stays low too.",
    11: "Catches copyright and look-alike problems before they cost you, and says when to see a real lawyer.",
    12: "The business stuff nobody teaches you, explained simply, with a to-do list.",
    13: "You choose how much it does on its own, and it never does anything risky without asking.",
    14: "Jobs check themselves and get one more go if something's wrong, without looping forever.",
    15: "The skills get smarter from their mistakes, but only change when you say yes.",
    16: "Your Claude plan stretches further when you're running low.",
    17: "Finish a feature and your launch posts are already drafted.",
]
func wrapLines(_ s: String, _ size: Double, _ maxW: Double, w: NSFont.Weight = .semibold) -> [String] {
    var lines: [String] = [], cur = ""
    for word in s.split(separator: " ") {
        let trial = cur.isEmpty ? String(word) : cur + " " + word
        if tw(trial, size, w: w) <= maxW { cur = trial }
        else { if !cur.isEmpty { lines.append(cur) }; cur = String(word) }
    }
    if !cur.isEmpty { lines.append(cur) }
    return lines
}
func meansCard(_ body: String, _ edge: CGColor, _ a: Double) {
    if a <= 0.002 || body.isEmpty { return }
    withAlpha(a) {
        fill(rr(70, 820, 1780, 230, 28), al(hex("#0b0e1c"), 0.94))
        stroke(rr(70, 820, 1780, 230, 28), al(edge, 0.85), 3)
        neechy("What it means for you", 110, 890, cap: 42, style: .split, maxW: 820)
        let lines = wrapLines(body, 34, 1680, w: .semibold)
        let startY: Double = lines.count == 1 ? 990 : 948
        for (i, ln) in lines.enumerated() {
            text(ln, 110, startY + Double(i) * 48, 34, INK, w: .semibold, maxW: 1680)
        }
    }
}
var PANELS: [String: (Double, Scene) -> Void] = [:]
/// Spoken time of `key`, or `key|0.4` for a delay (seconds) after that word.
func keyAt(_ s: Scene, _ spec: String) -> Double {
    if let bar = spec.firstIndex(of: "|"), let d = Double(spec[spec.index(after: bar)...]) {
        return s.k(String(spec[..<bar])) + d
    }
    return s.k(spec)
}
func skillScene(_ n: Int, _ name: String, _ tag: String, _ bullets: [(String, String)], _ edge: CGColor, _ means: String,
                _ panel: @escaping (Double, Scene) -> Void) -> (Double, Scene) -> Void {
    PANELS[name] = panel
    return { lt, s in
        let u = lt - LEAD
        let cardA = eOut(pr(u, cardStart(means, s.dur), 0.45))
        // Teaser says OF 13; film numbering stays 1-12 then the five v1.2 upgrades.
        let total = FOR_TEASER ? 13 : 12
        _ = pill(n <= 12 ? "SKILL \(n) OF \(total)" : "NEW IN V1.2 · \(n - 12) OF 5", 110, 160, 20, edge, a: eOut(pr(lt, 0, 0.5)))
        neechy(name, 110, 278, cap: 84, reveal: pr(lt, 0.02, 0.35), maxW: 760)
        text(tag, 112, 340, 30, MUTED, w: .medium, a: eOut(pr(lt, 0.4, 0.6)), maxW: 780)
        for (i, b) in bullets.enumerated() {
            let a = eOut(pr(u, keyAt(s, b.1), 0.5)), y = 440 + Double(i) * 92
            if a <= 0 { continue }
            moved(-30 * (1 - a), 0) {
                circle(132, y - 11, 20, al(edge, 0.25 * a)); ring(132, y - 11, 20, al(edge, a), 3)
                check(132, y - 11, 20, al(WHITE, a), a)
                text(b.0, 170, y, 32, INK, w: .semibold, a: a, maxW: 740)
            }
        }
        withAlpha(eOut(pr(lt, 0.15, 0.6))) {
            // the panel shrinks above the meaning card (scaled, not clipped, so late animations stay visible)
            moved(0, 0, scale: lerp(1, 0.76, cardA), about: (PX + PW / 2, PY)) {
                card(PX, PY, PW, PH, edge, r: 28)
                cg.saveGState(); cg.translateBy(x: PX, y: PY); cg.addPath(rr(0, 0, PW, PH, 28)); cg.clip()
                panel(u, s)
                cg.restoreGState()
            }
        }
        meansCard(means, edge, cardA)
    }
}
func plabel(_ s: String, _ x: Double = 40, _ y: Double = 62, a: Double = 1) { text(s, x, y, 20, SKY, w: .bold, a: a, track: 3) }
func bars(_ x: Double, _ y: Double, _ w: Double, _ n: Int, _ step: Double, _ c: CGColor, a: Double = 1, seed: Int = 1, h: Double = 9) {
    for i in 0..<n { let f = 0.45 + 0.5 * abs(sin(Double(i * 7 + seed) * 1.7)); fill(rr(x, y + Double(i) * step, w * f, h, h / 2), al(c, a)) }
}

// 3 token-saver
let tokenSaver = skillScene(1, "token-saver", "Session-wide habits for spending fewer tokens", [
    ("Focused context", "focused context"), ("Bounded logs and output", "bounded logs"), ("No overlapping helpers", "no overlapping"),
    ("One check, not repeated polling", "one check"), ("Tests and approvals still run", "without skipping")], CYAN, MEANS[1]!) { u, s in
    plabel("ONE SESSION")
    let lvl = lerp(0.93, 0.34, eInOut(pr(u, s.k("focused context"), s.k("one check") - s.k("focused context") + 1.2)))
    text("context used", 40, 118, 24, MUTED)
    fill(rr(40, 136, 770, 44, 22), al(WHITE, 0.08))
    cg.saveGState(); cg.addPath(rr(40, 136, 770 * lvl, 44, 22)); cg.clip()
    cg.drawLinearGradient(BRAND, start: CGPoint(x: 40, y: 0), end: CGPoint(x: 810, y: 0), options: []); cg.restoreGState()
    let rows: [(String, String, String)] = [("read the whole file", "read lines 40–88", "focused context"), ("print the full build log", "errors + 20 lines", "bounded logs"),
                                            ("helper A + helper B, same job", "one helper", "no overlapping"), ("run the same search again", "reuse the result", "one check")]
    for (i, r) in rows.enumerated() {
        let y = 222 + Double(i) * 84, a = eOut(pr(u, 0.1 + Double(i) * 0.25, 0.5)), q = eInOut(pr(u, s.k(r.2), 0.9))
        if a <= 0 { continue }
        let w = lerp(770, 330, q)
        fill(rr(40, y, w, 64, 16), al(ORANGE, 0.3 * a * (1 - q))); fill(rr(40, y, w, 64, 16), al(CYAN, 0.3 * a * q))
        stroke(rr(40, y, w, 64, 16), al(q > 0.5 ? CYAN : ORANGE, 0.8 * a), 2)
        text(r.0, 64, y + 41, 24, INK, w: .medium, mono: true, a: a * (1 - q), maxW: 700)
        text(r.1, 64, y + 41, 24, INK, w: .semibold, mono: true, a: a * q, maxW: 290)
        check(410, y + 32, 26, GREEN, pr(u, s.k(r.2) + 0.7, 0.4))
    }
    // polling
    let pa = eOut(pr(u, s.k("no overlapping"), 0.5))
    plabel("CHECKING ON WORK", 40, 600, a: pa)
    for i in 0..<5 {
        let a = eOut(pr(u, s.k("no overlapping") + 0.2 + Double(i) * 0.25, 0.3))
        _ = pill("poll", 40 + Double(i) * 96, 650, 20, ORANGE, a: a * (1 - 0.6 * pr(u, s.k("one check") + 0.3, 0.4)), mono: true)
    }
    strike(30, 650, 480, RED, pr(u, s.k("one check") + 0.2, 0.4))
    _ = pill("one check when it's done", 540, 650, 20, GREEN, a: eOut(pr(u, s.k("one check") + 0.5, 0.5)))
    let ta = eOut(pr(u, s.k("without skipping"), 0.5))
    let w1 = pill("tests still run", 40, 750, 22, GREEN, a: ta)
    _ = pill("approvals kept", 40 + w1 + 20, 750, 22, GREEN, a: eOut(pr(u, s.k("approvals"), 0.5)))
}

// 4 lean-coding
func shield(_ cx: Double, _ cy: Double, _ s: Double, _ c: CGColor) {
    let p = CGMutablePath(); p.move(to: CGPoint(x: cx, y: cy - s)); p.addLine(to: CGPoint(x: cx + s * 0.8, y: cy - s * 0.65))
    p.addCurve(to: CGPoint(x: cx, y: cy + s), control1: CGPoint(x: cx + s * 0.8, y: cy + s * 0.2), control2: CGPoint(x: cx + s * 0.4, y: cy + s * 0.7))
    p.addCurve(to: CGPoint(x: cx - s * 0.8, y: cy - s * 0.65), control1: CGPoint(x: cx - s * 0.4, y: cy + s * 0.7), control2: CGPoint(x: cx - s * 0.8, y: cy + s * 0.2))
    p.closeSubpath(); fill(p, al(c, 0.25)); stroke(p, c, 4)
}
let leanCoding = skillScene(2, "lean-coding", "Find before you read. Small edits. Never cut quality.", [
    ("Search first", "search first"), ("Read only the lines you need", "line ranges"), ("Small, targeted edits", "Small edits"),
    ("Focused tests", "focused tests"), ("Feature guard", "feature guard")], RED, MEANS[2]!) { u, s in
    // left: the dump
    plabel("DUMP THE WHOLE FILE")
    fill(rr(40, 90, 360, 400, 16), al(BLACK, 0.3))
    let flood = pr(u, 0, 1.8)
    for i in 0..<24 { let f = 0.45 + 0.5 * abs(sin(Double(i * 7) * 1.7))
        fill(rr(62, 110 + Double(i) * 15.5, 310 * f, 8, 4), al(Double(i) / 24 < flood ? ORANGE : MUTED, Double(i) / 24 < flood ? 0.85 : 0.35)) }
    cross(220, 290, 170, al(RED, 0.9), pr(u, 2.0, 0.5), w: 14)
    // right: search then read a range
    plabel("SEARCH, THEN READ A RANGE", 450, 62)
    fill(rr(450, 90, 360, 400, 16), al(BLACK, 0.3))
    bars(472, 110, 310, 24, 15.5, al(MUTED, 0.35), seed: 3, h: 8)
    let sw = pr(u, s.k("search first"), 1.4)
    if sw > 0 && sw < 1 {
        let y = 100 + 380 * eInOut(sw)
        cg.saveGState(); cg.setShadow(offset: .zero, blur: 18, color: CYAN); fill(rr(456, y - 3, 348, 6, 3), SKY); cg.restoreGState()
    }
    let hi = eOut(pr(u, s.k("line ranges"), 0.5))
    if hi > 0 {
        fill(rr(458, 110 + 15.5 * 10 - 5, 344, 15.5 * 5, 8), al(CYAN, 0.28 * hi)); stroke(rr(458, 110 + 15.5 * 10 - 5, 344, 15.5 * 5, 8), al(SKY, hi), 2.5)
        bars(472, 110 + 15.5 * 10, 310, 5, 15.5, al(SKY, hi), seed: 13, h: 8)
    }
    let rgw = pill("rg \"handleLogin\"", 450, 520, 18, CYAN, a: eOut(pr(u, s.k("search first"), 0.4)), mono: true)
    _ = pill("lines 42–58", 450 + rgw + 10, 520, 18, CYAN, a: hi, mono: true)
    _ = pill("whole file", 40, 520, 20, ORANGE, a: eOut(pr(u, 0.3, 0.4)), mono: true)
    // bottom tiles
    let tiles: [(String, String, CGColor)] = [("small edit", "Small edits", GREEN), ("focused test", "focused tests", CYAN), ("feature guard", "feature guard", ORANGE)]
    for (i, t) in tiles.enumerated() {
        let a = eOut(pr(u, s.k(t.1), 0.5)), x = 40 + Double(i) * 262
        if a <= 0 { continue }
        withAlpha(a) {
            fill(rr(x, 580, 246, 200, 18), al(WHITE, 0.06)); stroke(rr(x, 580, 246, 200, 18), al(t.2, 0.8), 2)
            text(t.0, x + 123, 755, 24, INK, w: .semibold, align: 0.5)
            switch i {
            case 0:
                fill(rr(x + 28, 620, 190, 34, 8), al(RED, 0.3)); text("- if (user)", x + 40, 644, 19, hex("#ff8fa3"), mono: true)
                fill(rr(x + 28, 662, 190, 34, 8), al(GREEN, 0.3)); text("+ if (user?.ok)", x + 40, 686, 19, GREEN, mono: true)
            case 1:
                _ = pill("1 test", x + 60, 650, 22, CYAN, mono: true); check(x + 123, 698, 30, GREEN, pr(u, s.k(t.1) + 0.5, 0.4))
            default:
                shield(x + 123, 665, 52, ORANGE); check(x + 123, 662, 30, WHITE, pr(u, s.k(t.1) + 0.4, 0.4))
            }
        }
    }
}

// 5 lessons
let lessons = skillScene(3, "lessons", "A dated lessons file, read at the start, added to at the end", [
    ("Local file in ~/.claude/", "home .claude"), ("Reads General + this repo only", "reads only"), ("Appends 1–5 bullets", "appends"),
    ("Never committed", "Never committed"), ("Never holds secrets", "secrets")], ORANGE, MEANS[3]!) { u, s in
    plabel("LOCAL FILE")
    fill(rr(40, 90, 770, 560, 18), al(BLACK, 0.32))
    fill(rr(40, 90, 770, 54, 18), al(WHITE, 0.07))
    for (i, c) in [RED, ORANGE, GREEN].enumerated() { circle(70 + Double(i) * 26, 117, 8, c) }
    text("~/.claude/LESSONS.md", 425, 126, 24, INK, w: .semibold, mono: true, align: 0.5)
    let rd = eOut(pr(u, s.k("reads only"), 0.6)), ap = s.k("appends")
    let other = 1 - 0.7 * rd
    var y = 190.0
    func sec(_ h: String, _ lines: [String], _ a: Double, _ read: Bool) {
        if read && rd > 0 { fill(rr(52, y - 32, 746, 46 + Double(lines.count) * 36, 10), al(CYAN, 0.16 * rd)); fill(rr(52, y - 32, 6, 46 + Double(lines.count) * 36, 3), al(SKY, rd)) }
        text(h, 72, y, 24, ORANGE, w: .bold, mono: true, a: a); y += 38
        for l in lines { text(l, 72, y, 21, INK, mono: true, a: a * 0.85, maxW: 710); y += 36 }
        y += 12
    }
    sec("## General", ["- 2026-11-28: ask before deleting files"], 1, true)
    sec("## other-repo", ["- 2026-11-30: pin the node version"], other, false)
    let new = ["- 2026-12-05: run focused tests first", "- 2026-12-05: keep evidence in a new folder", "- 2026-12-05: check the port is free"]
    var shown: [String] = ["- 2026-12-02: the build needs Xcode 16"]
    for (i, l) in new.enumerated() {
        if pr(u, ap + 0.1 + Double(i) * 0.45, 0.2) > 0 { shown.append(l) }
    }
    sec("## this-repo", shown, 1, true)
    let ra = rd * (1 - pr(u, ap, 0.5))
    _ = pill("reads", 690, 182, 18, CYAN, a: ra)
    _ = pill("reads", 690, 354, 18, CYAN, a: ra)
    _ = pill("appends", 664, 354, 18, GREEN, a: eOut(pr(u, ap, 0.4)))
    let c1 = eOut(pr(u, s.k("Never committed"), 0.5)), c2 = eOut(pr(u, s.k("secrets"), 0.5))
    let w1 = pill("git commit", 40, 730, 24, RED, a: c1, mono: true)
    strike(52, 730, w1 - 24, RED, pr(u, s.k("Never committed") + 0.3, 0.4))
    let w2 = pill("API_KEY=…", 70 + w1, 730, 24, RED, a: c2, mono: true)
    strike(82 + w1, 730, w2 - 24, RED, pr(u, s.k("secrets") + 0.3, 0.4))
    _ = pill("local only", 100 + w1 + w2, 730, 24, GREEN, a: eOut(pr(u, s.k("home .claude"), 0.5)))
}

// 6 brief-writer
let briefWriter = skillScene(4, "brief-writer", "Turns a plan into a compact, safe brief for an unattended run", [
    ("One screen, nothing more", "one-screen"), ("Skills to load, do-not-touch list", "skills to load"), ("Local commits only", "local commits"),
    ("Each test once, 2 retries max", "each test"), ("Fresh evidence folder + READY file", "fresh evidence")], CYAN, MEANS[4]!) { u, s in
    let m = eInOut(pr(u, s.k("one-screen") - 0.2, 1.4))
    plabel(m < 0.5 ? "THE PLAN" : "THE BRIEF")
    // messy notes fly in and compress
    for i in 0..<10 {
        let fx = 60 + Double((i * 173) % 620), fy = 110 + Double((i * 97) % 520), rot = (Double(i % 5) - 2) * 0.12
        let x = lerp(fx, 330, m), y = lerp(fy, 420, m), sc = lerp(1, 0.2, m), a = (1 - m) * eOut(pr(u, Double(i) * 0.12, 0.4))
        if a <= 0 { continue }
        cg.saveGState(); cg.translateBy(x: x + 90, y: y + 50); cg.rotate(by: rot * (1 - m)); cg.scaleBy(x: sc, y: sc)
        fill(rr(-90, -50, 180, 100, 10), al([ORANGE, CYAN, RED][i % 3], 0.35 * a)); stroke(rr(-90, -50, 180, 100, 10), al(INK, 0.4 * a), 1.5)
        for j in 0..<3 { let p = CGMutablePath(); p.move(to: CGPoint(x: -70, y: -24 + Double(j) * 22))
            for k in 1...7 { p.addLine(to: CGPoint(x: -70 + Double(k) * 20, y: -24 + Double(j) * 22 + (k % 2 == 0 ? -5 : 5))) }
            stroke(p, al(INK, 0.6 * a), 2.5) }
        cg.restoreGState()
    }
    let ca = eOut(pr(u, s.k("one-screen") + 0.6, 0.6))
    withAlpha(ca) {
        moved(0, 30 * (1 - ca)) {
            fill(rr(50, 100, 750, 680, 22), al(hex("#0d1124"), 0.95)); stroke(rr(50, 100, 750, 680, 22), al(SKY, 0.8), 2.5)
            text("BRIEF.md", 80, 152, 26, INK, w: .bold, mono: true)
            _ = pill("1 screen", 640, 142, 18, GREEN)
            let rows: [(String, String, String)] = [("SKILLS", "lean-coding, no-loop-testing", "skills to load"), ("DO NOT TOUCH", "live data, other repos", "do-not-touch"),
                                                    ("COMMITS", "local only, no push", "local commits"), ("TESTS", "each once, max 2 retries", "each test"),
                                                    ("EVIDENCE", "evidence/run-07/", "fresh evidence"), ("DONE WHEN", "READY-FOR-REVIEW.md", "Ready-for-review")]
            for (i, r) in rows.enumerated() {
                let a = eOut(pr(u, s.k(r.2), 0.45)), y = 230 + Double(i) * 88
                if a <= 0 { continue }
                fill(rr(72, y - 38, 706, 70, 12), al(WHITE, 0.05 * a))
                text(r.0, 92, y + 6, 19, SKY, w: .bold, a: a, track: 2)
                text(r.1, 300, y + 7, 24, INK, w: .medium, mono: true, a: a, maxW: 460)
            }
        }
    }
}

// 7 run-reviewer
let runReviewer = skillScene(5, "run-reviewer", "A cheap review of a finished run", [
    ("Reads the READY file", "Ready file"), ("…and git diff --stat", "git diff"), ("…and the named screenshots", "named screenshots"),
    ("KEEP or REDO, three bullets", "Keep or Redo"), ("No re-running, no edits", "No re-running")], RED, MEANS[5]!) { u, s in
    plabel("READS ONLY")
    let ins: [(String, String)] = [("READY-FOR-REVIEW.md", "Ready file"), ("git diff --stat", "git diff"), ("screenshots", "named screenshots")]
    for (i, r) in ins.enumerated() {
        let a = eOut(pr(u, s.k(r.1), 0.5)), y = 100 + Double(i) * 150
        if a <= 0 { continue }
        moved(-40 * (1 - a), 0) {
            withAlpha(a) {
                fill(rr(40, y, 330, 124, 16), al(WHITE, 0.07)); stroke(rr(40, y, 330, 124, 16), al(SKY, 0.7), 2)
                text(r.0, 60, y + 40, 21, INK, w: .semibold, mono: true, maxW: 290)
                switch i {
                case 0: bars(60, y + 62, 270, 3, 18, al(MUTED, 0.6), seed: 2, h: 8)
                case 1: for j in 0..<3 { let g = 60 + Double(j * 40); fill(rr(60, y + 60 + Double(j) * 18, g, 9, 4), GREEN); fill(rr(66 + g, y + 60 + Double(j) * 18, 90 - g / 2, 9, 4), RED) }
                default: for j in 0..<3 { fill(rr(60 + Double(j) * 96, y + 58, 84, 52, 6), al([CYAN, ORANGE, RED][j], 0.5)) }
                }
            }
        }
        line(378, y + 62, 420, y + 62, al(SKY, 0.7 * a), 3, dash: [6, 8])
    }
    let va = eOut(pr(u, s.k("Keep or Redo") - 0.6, 0.5))
    withAlpha(va) {
        fill(rr(430, 100, 380, 424, 18), al(hex("#0d1124"), 0.9)); stroke(rr(430, 100, 380, 424, 18), al(SKY, 0.8), 2)
        text("VERDICT", 460, 148, 20, SKY, w: .bold, track: 3)
        let st = pr(u, s.k("Keep or Redo"), 0.35)
        if st > 0 {
            let sc = lerp(2.2, 1, eOut(st))
            cg.saveGState(); cg.translateBy(x: 620, y: 230); cg.rotate(by: -0.12); cg.scaleBy(x: sc, y: sc); cg.setAlpha(clamp(st * 2))
            stroke(rr(-120, -44, 240, 88, 14), GREEN, 7); text("KEEP", 0, 24, 62, GREEN, w: .heavy, align: 0.5, track: 6)
            cg.restoreGState()
        }
        for j in 0..<3 {
            let a = eOut(pr(u, s.k("three bullets") + Double(j) * 0.35, 0.4)), y = 318 + Double(j) * 44
            circle(470, y - 7, 6, al(SKY, a)); fill(rr(490, y - 13, 260 - Double(j) * 40, 12, 6), al(INK, 0.7 * a))
        }
        text("leftovers: 1", 460, 490, 22, ORANGE, w: .semibold, mono: true, a: eOut(pr(u, s.k("leftovers"), 0.4)))
    }
    let na = eOut(pr(u, s.k("No re-running"), 0.5))
    plabel("NEVER", 40, 640, a: na)
    let w1 = pill("re-run the tests", 40, 700, 24, RED, a: na, mono: true)
    strike(52, 700, w1 - 24, RED, pr(u, s.k("No re-running") + 0.4, 0.4))
    let w2 = pill("edit the code", 64 + w1, 700, 24, RED, a: eOut(pr(u, s.k("edits"), 0.5)), mono: true)
    strike(76 + w1, 700, w2 - 24, RED, pr(u, s.k("edits") + 0.3, 0.4))
}
