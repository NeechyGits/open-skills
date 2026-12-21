// Social cut: 1080x1920 (9:16), about 53 s, silent-first (captions on screen) with only the sting sounds. Built from the same scenes.
import Foundation
import AVFoundation
import CoreGraphics

let SOC_W = 1080.0, SOC_H = 1920.0
let SOC_BEAT = 2.75, SOC_INTRO = 3.2, SOC_OUTRO = 3.4
// (scene id prefix, display name, means index, edge)
let SOC_BEATS: [(String, String, Int, CGColor)] = [
    ("03", "token-saver", 1, CYAN), ("04", "lean-coding", 2, RED), ("05", "lessons", 3, ORANGE), ("06", "brief-writer", 4, CYAN), ("07", "run-reviewer", 5, RED),
    ("08", "no-loop-testing", 6, ORANGE), ("09", "before-after-shots", 7, CYAN), ("10", "social-launch-kit", 8, RED), ("11", "keyboard-in-use-sign", 9, ORANGE),
    ("12", "token-lean-overseer", 10, CYAN), ("13", "fine-print", 11, RED), ("14", "business-advanced", 12, ORANGE),
    ("15", "autonomy-dial", 13, CYAN), ("16", "hand-offs", 14, ORANGE), ("17", "self-improving", 15, RED), ("18", "budget-aware", 16, CYAN), ("19", "launch-kit", 17, RED)]
let SOC_TOTAL = SOC_INTRO + Double(SOC_BEATS.count) * SOC_BEAT + SOC_OUTRO

func socialBG(_ t: Double) {
    cg.drawLinearGradient(BG, start: .zero, end: CGPoint(x: SOC_W, y: SOC_H), options: [])
    radial(100 + 60 * sin(t * 0.21), 160, 900, CYAN, 0.34)
    radial(540, 1900, 800, RED, 0.2)
    radial(1020, 400 + 60 * sin(t * 0.19 + 2), 700, ORANGE, 0.24)
    cg.saveGState(); cg.clip(to: CGRect(x: 0, y: SOC_H - 8, width: SOC_W, height: 8))
    cg.drawLinearGradient(BRAND, start: .zero, end: CGPoint(x: SOC_W, y: 0), options: []); cg.restoreGState()
}
func socialFrame(_ t: Double) {
    socialBG(t)
    if t < SOC_INTRO {
        withAlpha(1 - eInOut(pr(t, SOC_INTRO - 0.25, 0.25))) {
            cg.saveGState(); let k = 0.82; cg.translateBy(x: 540 - 960 * k, y: 700 - 430 * k); cg.scaleBy(x: k, y: k)
            image(stingFrame(Int(t * 30 * 1.12)), 0, 0, 1920, 1080); cg.restoreGState()
            neechy("OPEN SKILLS", 540, 1130, cap: 104, align: 0.5, reveal: pr(t, 1.7, 0.9), maxW: 980)
            text("12 free skills for AI coding agents", 540, 1230, 40, INK, w: .semibold, align: 0.5, a: eOut(pr(t, 2.1, 0.6)), maxW: 980)
            _ = pill("+ 5 upgrades in v1.2", 540 - (tw("+ 5 upgrades in v1.2", 30, w: .semibold) + 48) / 2, 1320, 30, GREEN, a: eOut(pr(t, 2.4, 0.5)))
        }
        return
    }
    let bt = t - SOC_INTRO, bi = Int(bt / SOC_BEAT)
    if bi >= SOC_BEATS.count {
        let lt = bt - Double(SOC_BEATS.count) * SOC_BEAT
        withAlpha(eOut(pr(lt, 0, 0.35)) * (1 - eInOut(pr(lt, SOC_OUTRO - 0.3, 0.3)))) {
            logoAt(540, 560, 380, halo: 0.8)
            neechy("OPEN SKILLS", 540, 960, cap: 110, align: 0.5, maxW: 980)
            _ = pill("Free", 330, 1070, 30, GREEN); _ = pill("MIT licence", 330 + tw("Free", 30, w: .semibold) + 70, 1070, 30, CYAN)
            text("github.com/NeechyGits/open-skills", 540, 1190, 36, SKY, w: .semibold, mono: true, align: 0.5, a: eOut(pr(lt, 0.6, 0.5)), maxW: 1000)
            text("Made in Australia · Neech Media", 540, 1270, 34, INK, w: .semibold, align: 0.5, a: eOut(pr(lt, 0.9, 0.5)))
        }
        return
    }
    let b = SOC_BEATS[bi], lt = bt - Double(bi) * SOC_BEAT
    let s = scenes.first(where: { $0.id.hasPrefix(b.0) })!, means = MEANS[b.2]!
    let fade = min(eOut(pr(lt, 0, 0.2)), 1 - eInOut(pr(lt, SOC_BEAT - 0.18, 0.18)))
    withAlpha(fade) {
        let label = b.2 <= 12 ? "SKILL \(b.2) OF 12" : "NEW IN V1.2 · \(b.2 - 12) OF 5"
        _ = pill(label, 60, 120, 26, b.3, a: eOut(pr(lt, 0, 0.3)))
        neechy(b.1, 60, 270, cap: 98, reveal: pr(lt, 0.02, 0.3), maxW: 960)
        // the real animated panel, zoomed to fill the width
        let cs = cardStart(means, s.dur)
        // Budget-aware is a shorter scene after the VO trim; keep this beat on the "running low" part of the panel.
        let u0 = b.1 == "budget-aware" ? s.k("reads less") - 0.15 : cs * 0.5
        let u1 = b.1 == "budget-aware" ? s.dur - 0.15 : cs - 0.12
        let u = lerp(u0, u1, clamp(lt / (SOC_BEAT - 0.1)))
        withAlpha(eOut(pr(lt, 0.05, 0.3))) {
            cg.saveGState(); cg.addPath(rr(40, 330, 1000, 930, 28)); cg.clip()
            let k = 1000.0 / (PW + 16)
            cg.translateBy(x: 40, y: 330); cg.scaleBy(x: k, y: k); cg.translateBy(x: -(PX - 8), y: -(PY - 8))
            card(PX, PY, PW, PH, b.3, r: 28)
            cg.saveGState(); cg.translateBy(x: PX, y: PY); cg.addPath(rr(0, 0, PW, PH, 28)); cg.clip(); PANELS[b.1]!(u, s)
            cg.restoreGState(); cg.restoreGState()
        }
        // plain-English card
        let ca = eOut(pr(lt, 0.7, 0.4))
        withAlpha(ca) {
            fill(rr(40, 1300, 1000, 380, 28), al(hex("#0b0e1c"), 0.94)); stroke(rr(40, 1300, 1000, 380, 28), al(b.3, 0.85), 3)
            neechy("What it means for you", 80, 1380, cap: 46, style: .split, maxW: 920)
            let lines = wrapLines(means, 44, 920, w: .semibold)
            for (i, ln) in lines.enumerated() { text(ln, 80, 1470 + Double(i) * 62, 44, INK, w: .semibold, maxW: 920) }
        }
        text("open-skills · free on GitHub", 540, 1840, 28, MUTED, w: .medium, align: 0.5)
    }
}
func writeSocial(_ path: String) {
    let url = URL(fileURLWithPath: path); try? FileManager.default.removeItem(at: url)
    let w = try! AVAssetWriter(outputURL: url, fileType: .mov)
    let inp = AVAssetWriterInput(mediaType: .video, outputSettings: [AVVideoCodecKey: AVVideoCodecType.h264, AVVideoWidthKey: 1080, AVVideoHeightKey: 1920,
        AVVideoCompressionPropertiesKey: [AVVideoAverageBitRateKey: Int(ProcessInfo.processInfo.environment["BITRATE"] ?? "6000000")!, AVVideoProfileLevelKey: AVVideoProfileLevelH264HighAutoLevel, AVVideoMaxKeyFrameIntervalKey: 60]])
    inp.expectsMediaDataInRealTime = false
    let ad = AVAssetWriterInputPixelBufferAdaptor(assetWriterInput: inp, sourcePixelBufferAttributes: [kCVPixelBufferPixelFormatTypeKey as String: kCVPixelFormatType_32BGRA, kCVPixelBufferWidthKey as String: 1080, kCVPixelBufferHeightKey as String: 1920])
    w.add(inp); w.startWriting(); w.startSession(atSourceTime: .zero)
    let n = Int((SOC_TOTAL * FPS).rounded())
    for f in 0..<n {
        while !inp.isReadyForMoreMediaData { usleep(1000) }
        var pb: CVPixelBuffer?; CVPixelBufferPoolCreatePixelBuffer(nil, ad.pixelBufferPool!, &pb)
        CVPixelBufferLockBaseAddress(pb!, [])
        cg = makeContext(CVPixelBufferGetBaseAddress(pb!), 1080, 1920, CVPixelBufferGetBytesPerRow(pb!), 1)
        autoreleasepool { socialFrame(Double(f) / FPS) }
        cg = nil; CVPixelBufferUnlockBaseAddress(pb!, [])
        ad.append(pb!, withPresentationTime: CMTime(value: CMTimeValue(f), timescale: 30))
    }
    inp.markAsFinished(); let sem = DispatchSemaphore(value: 0); w.finishWriting { sem.signal() }; sem.wait()
    print("social video", path, w.status.rawValue)
}
