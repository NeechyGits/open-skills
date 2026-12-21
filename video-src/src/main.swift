// open-skills explainer v4 renderer.
//   render video OUT.mov            whole explainer, 3840x2160 30 fps, H.264 + narration (via mux)
//   render sting intro|outro OUT.mov
//   render stills OUTDIR SCALE t1 t2 ...   PNG stills (SCALE 2 = 3840x2160, 1 = 1920x1080, 0.3333 = 640x360)
//   render teaser OUTDIR             640x360 PNG frames for the README GIF
//   render timeline                  prints scene starts
import Foundation
import AVFoundation
import CoreGraphics
import ImageIO
import UniformTypeIdentifiers

let HERE = URL(fileURLWithPath: CommandLine.arguments[0]).deletingLastPathComponent().path
let SRC = FileManager.default.currentDirectoryPath
let NARR_ROOT = SRC + "/../narration/", NARR = SRC + "/../narration/warm/", STING = SRC + "/../sting/"
func narrFile(_ id: String) -> String {
    let aliases = ["13-fine-print": "13-ultimate-lawyer"]
    let base = aliases[id] ?? id
    for ext in ["m4a", "mp3", "wav", "aiff", "caf"] {
        let p = NARR + base + "." + ext
        if FileManager.default.fileExists(atPath: p) { return p }
    }
    return NARR + base + ".mp3"
}
loadNeechy(SRC + "/neechy-v3.json"); LOGO = loadImage(SRC + "/logo-2048.png")
let FPS = 30.0

func narrText(_ id: String) -> String {
    let md = try! String(contentsOfFile: NARR_ROOT + "script.md", encoding: .utf8)
    guard let r = md.range(of: "## " + id) else { return "" }
    let rest = md[r.upperBound...]
    let paras = rest.components(separatedBy: "\n\n")
    for p in paras.dropFirst() { let t = p.trimmingCharacters(in: .whitespacesAndNewlines); if !t.hasPrefix("-") && !t.isEmpty && !t.hasPrefix("ON SCREEN") { return t } }
    return ""
}
func audioDur(_ path: String) -> Double { let f = try! AVAudioFile(forReading: URL(fileURLWithPath: path)); return Double(f.length) / f.fileFormat.sampleRate }

func buildTimeline() -> [Scene] {
    // (id, draw, chrome label, means index; 0 = none)
    let defs: [(String, (Double, Scene) -> Void, String?, Int)] = [
        ("01-intro", intro, nil, 0), ("02-what-a-skill-is", whatSkill, "WHAT A SKILL IS", 0), ("03-token-saver", tokenSaver, "THE SKILLS", 1), ("04-lean-coding", leanCoding, "THE SKILLS", 2),
        ("05-lessons", lessons, "THE SKILLS", 3), ("06-brief-writer", briefWriter, "THE SKILLS", 4), ("07-run-reviewer", runReviewer, "THE SKILLS", 5),
        ("08-no-loop-testing", noLoop, "THE SKILLS", 6), ("09-before-after-shots", beforeAfter, "THE SKILLS", 7), ("10-social-launch-kit", socialKit, "THE SKILLS", 8),
        ("11-keyboard-in-use-sign", kbSign, "THE SKILLS", 9), ("12-token-lean-overseer", overseer, "THE SKILLS", 10),
        ("13-fine-print", lawyer, "THE SKILLS", 11), ("14-business-advanced", business, "THE SKILLS", 12),
        ("15-autonomy-dial", autonomy, "NEW IN V1.2", 13), ("16-hand-offs", handoffs, "NEW IN V1.2", 14), ("17-self-improving", selfImproving, "NEW IN V1.2", 15),
        ("18-budget-aware", budgetAware, "NEW IN V1.2", 16), ("19-launch-kit", launchKit, "NEW IN V1.2", 17),
        ("20-install", install, "INSTALL", 0), ("21-outro", outro, nil, 0)]
    var out: [Scene] = [Scene("sting-in", audio: STING + "sting-intro.wav", len: 3.6, fadeIn: false, fadeOut: false, draw: stingIn)]
    for d in defs {
        let sc = Scene(d.0, audio: narrFile(d.0), narr: narrText(d.0), fadeIn: d.0 != "01-intro", fadeOut: d.0 != "21-outro", chrome: d.2, draw: d.1)
        sc.dur = audioDur(sc.audio!)
        var hold = 0.0
        if d.3 > 0, let m = MEANS[d.3] { hold = cardHold(m, sc.dur) }
        sc.len = LEAD + sc.dur + hold + TAIL + (d.0 == "01-intro" ? 0.2 : 0)
        out.append(sc)
        if d.0 == "19-launch-kit" {
            out.append(Scene("works-together", audio: nil, len: 4.8, fadeIn: true, fadeOut: true, chrome: nil, draw: worksTogether))
            out.append(Scene("means-summary", audio: nil, len: 6.6, fadeIn: true, fadeOut: true, chrome: nil, draw: meansSummary))
        }
    }
    out.append(Scene("sting-out", audio: STING + "sting-outro.wav", len: STING_OUT_LEN, fadeIn: false, fadeOut: false, draw: stingOut))
    var t = 0.0
    for s in out { s.start = t; t += s.len }
    return out
}

func drawFrame(_ t: Double, _ scenes: [Scene]) {
    background(t)
    guard let s = scenes.last(where: { $0.start <= t }) else { return }
    let lt = t - s.start
    var a = 1.0
    if s.fadeIn { a = min(a, eOut(pr(lt, 0, 0.4))) }
    if s.fadeOut { a = min(a, 1 - eInOut(pr(lt, s.len - 0.2, 0.2))) }
    withAlpha(a) {
        if let c = s.chrome { chrome(c, 1) }
        s.draw(lt, s)
    }
}
func makeContext(_ data: UnsafeMutableRawPointer?, _ w: Int, _ h: Int, _ bpr: Int, _ scale: Double) -> CGContext {
    let c = CGContext(data: data, width: w, height: h, bitsPerComponent: 8, bytesPerRow: bpr, space: SRGB,
                      bitmapInfo: CGImageAlphaInfo.premultipliedFirst.rawValue | CGBitmapInfo.byteOrder32Little.rawValue)!
    c.translateBy(x: 0, y: CGFloat(h)); c.scaleBy(x: scale, y: -scale)
    c.setShouldAntialias(true); c.setAllowsFontSmoothing(false); c.interpolationQuality = .high
    return c
}
func savePNG(_ path: String, _ scale: Double, _ t: Double, _ scenes: [Scene]) {
    let w = Int(1920 * scale), h = Int(1080 * scale)
    cg = makeContext(nil, w, h, 0, scale); drawFrame(t, scenes)
    let img = cg.makeImage()!, dst = CGImageDestinationCreateWithURL(URL(fileURLWithPath: path) as CFURL, UTType.png.identifier as CFString, 1, nil)!
    CGImageDestinationAddImage(dst, img, nil); CGImageDestinationFinalize(dst)
}

func writeVideo(_ path: String, _ scenes: [Scene], from t0: Double, to t1: Double) {
    let url = URL(fileURLWithPath: path); try? FileManager.default.removeItem(at: url)
    let w = try! AVAssetWriter(outputURL: url, fileType: .mov)
    let inp = AVAssetWriterInput(mediaType: .video, outputSettings: [AVVideoCodecKey: AVVideoCodecType.h264, AVVideoWidthKey: 3840, AVVideoHeightKey: 2160,
        AVVideoCompressionPropertiesKey: [AVVideoAverageBitRateKey: Int(ProcessInfo.processInfo.environment["BITRATE"] ?? "60000000")!, AVVideoProfileLevelKey: AVVideoProfileLevelH264HighAutoLevel, AVVideoMaxKeyFrameIntervalKey: 60]])
    inp.expectsMediaDataInRealTime = false
    let ad = AVAssetWriterInputPixelBufferAdaptor(assetWriterInput: inp, sourcePixelBufferAttributes: [kCVPixelBufferPixelFormatTypeKey as String: kCVPixelFormatType_32BGRA,
        kCVPixelBufferWidthKey as String: 3840, kCVPixelBufferHeightKey as String: 2160])
    w.add(inp); w.startWriting(); w.startSession(atSourceTime: .zero)
    let n = Int(((t1 - t0) * FPS).rounded()), clock = Date()
    for f in 0..<n {
        while !inp.isReadyForMoreMediaData { usleep(1000) }
        var pb: CVPixelBuffer?; CVPixelBufferPoolCreatePixelBuffer(nil, ad.pixelBufferPool!, &pb)
        CVPixelBufferLockBaseAddress(pb!, [])
        cg = makeContext(CVPixelBufferGetBaseAddress(pb!), 3840, 2160, CVPixelBufferGetBytesPerRow(pb!), 2)
        autoreleasepool { drawFrame(t0 + Double(f) / FPS, scenes) }
        cg = nil
        CVPixelBufferUnlockBaseAddress(pb!, [])
        ad.append(pb!, withPresentationTime: CMTime(value: CMTimeValue(f), timescale: 30))
        if f % 300 == 0 { print("frame \(f)/\(n)  \(Int(Date().timeIntervalSince(clock)))s"); fflush(stdout) }
    }
    inp.markAsFinished()
    let sem = DispatchSemaphore(value: 0); w.finishWriting { sem.signal() }; sem.wait()
    print("video", path, w.status.rawValue, w.error?.localizedDescription ?? "")
}
func writeAudio(_ path: String, _ scenes: [Scene], from t0: Double, to t1: Double) {
    let fmt = AVAudioFormat(standardFormatWithSampleRate: 44100, channels: 1)!
    let total = AVAudioFrameCount((t1 - t0) * 44100)
    let buf = AVAudioPCMBuffer(pcmFormat: fmt, frameCapacity: total)!; buf.frameLength = total
    let out = buf.floatChannelData![0]; for i in 0..<Int(total) { out[i] = 0 }
    for s in scenes {
        guard let a = s.audio else { continue }
        let off = s.start + (s.id == "sting-out" ? STING_OUT_AUDIO_AT : s.id.hasPrefix("sting") ? 0 : LEAD) - t0
        if off < -0.01 || off >= t1 - t0 { continue }
        let f = try! AVAudioFile(forReading: URL(fileURLWithPath: a))
        let inBuf = AVAudioPCMBuffer(pcmFormat: f.processingFormat, frameCapacity: AVAudioFrameCount(f.length))!
        try! f.read(into: inBuf)
        var src = inBuf
        if f.processingFormat.sampleRate != 44100 || f.processingFormat.channelCount != 1 || f.processingFormat.commonFormat != .pcmFormatFloat32 {
            let conv = AVAudioConverter(from: f.processingFormat, to: fmt)!
            let ob = AVAudioPCMBuffer(pcmFormat: fmt, frameCapacity: AVAudioFrameCount(Double(f.length) * 44100 / f.processingFormat.sampleRate) + 4096)!
            var done = false
            _ = conv.convert(to: ob, error: nil) { _, st in if done { st.pointee = .endOfStream; return nil }; done = true; st.pointee = .haveData; return inBuf }
            src = ob
        }
        let gain: Float = s.id.hasPrefix("sting") ? 0.55 : 1.0
        let o = max(0, Int(off * 44100)), d = src.floatChannelData![0]
        for i in 0..<Int(src.frameLength) where o + i < Int(total) { out[o + i] += d[i] * gain }
    }
    for i in 0..<Int(total) { out[i] = max(-1, min(1, out[i])) }
    try? FileManager.default.removeItem(atPath: path)
    let file = try! AVAudioFile(forWriting: URL(fileURLWithPath: path), settings: [AVFormatIDKey: kAudioFormatLinearPCM, AVSampleRateKey: 44100, AVNumberOfChannelsKey: 1,
        AVLinearPCMBitDepthKey: 16, AVLinearPCMIsFloatKey: false, AVLinearPCMIsBigEndianKey: false], commonFormat: .pcmFormatFloat32, interleaved: false)
    try! file.write(from: buf)
    print("audio", path, Double(total) / 44100)
}
func mux(_ video: String, _ audio: String, _ out: String) {
    let comp = AVMutableComposition()
    let va = AVURLAsset(url: URL(fileURLWithPath: video)), aa = AVURLAsset(url: URL(fileURLWithPath: audio))
    let vt = va.tracks(withMediaType: .video)[0], at = aa.tracks(withMediaType: .audio)[0]
    let cv = comp.addMutableTrack(withMediaType: .video, preferredTrackID: kCMPersistentTrackID_Invalid)!
    try! cv.insertTimeRange(CMTimeRange(start: .zero, duration: va.duration), of: vt, at: .zero)
    let ca = comp.addMutableTrack(withMediaType: .audio, preferredTrackID: kCMPersistentTrackID_Invalid)!
    try! ca.insertTimeRange(CMTimeRange(start: .zero, duration: min(aa.duration, va.duration)), of: at, at: .zero)
    try? FileManager.default.removeItem(atPath: out)
    let ex = AVAssetExportSession(asset: comp, presetName: AVAssetExportPresetPassthrough)!
    ex.outputURL = URL(fileURLWithPath: out); ex.outputFileType = .mov
    let sem = DispatchSemaphore(value: 0); ex.exportAsynchronously { sem.signal() }; sem.wait()
    print("mux", out, ex.status.rawValue, ex.error?.localizedDescription ?? "")
}

let args = CommandLine.arguments, scenes = buildTimeline()
let END = scenes.last!.start + scenes.last!.len
switch args[1] {
case "timeline":
    for s in scenes { print(String(format: "%7.2f  %6.2f  %@", s.start, s.len, s.id)) }
    print("total", END)
case "stills":
    let dir = args[2], sc = Double(args[3])!
    for a in args[4...] { let t = Double(a)!; savePNG(dir + "/t" + String(format: "%06.2f", t) + ".png", sc, t, scenes) }
case "teaser":
    FOR_TEASER = true
    let dir = args[2]; var i = 0
    // logo sting, then intro holds, each skill (plus a teaser-only build-naming card), then install
    var times: [Double] = stride(from: 0.2, to: 3.6, by: 0.1).map { $0 }
    for s in scenes where s.id == "01-intro" { times += [s.start + 6, s.start + 11] }
    for t in times { savePNG(dir + "/f" + String(format: "%03d", i) + ".png", 1.0 / 3.0, t, scenes); i += 1 }
    for s in scenes where s.id.first!.isNumber && s.id != "01-intro" && s.id != "21-outro" && s.id != "02-what-a-skill-is" {
        if s.id == "15-autonomy-dial" {
            let bn = Scene("teaser-build-naming", audio: nil, len: 4, fadeIn: false, fadeOut: false, chrome: "THE SKILLS", draw: teaserBuildNaming)
            bn.start = 0
            savePNG(dir + "/f" + String(format: "%03d", i) + ".png", 1.0 / 3.0, 1.6, [bn]); i += 1
        }
        let frac = s.id == "18-budget-aware" ? 0.90 : 0.72
        savePNG(dir + "/f" + String(format: "%03d", i) + ".png", 1.0 / 3.0, s.start + s.len * frac, scenes); i += 1
    }
    print("teaser frames", i)
case "video":
    let out = args[2], tmpV = out + ".video.mov", tmpA = out + ".wav"
    let t0 = args.count > 3 ? Double(args[3])! : 0, t1 = args.count > 4 ? Double(args[4])! : END
    writeAudio(tmpA, scenes, from: t0, to: t1); writeVideo(tmpV, scenes, from: t0, to: t1); mux(tmpV, tmpA, out)
case "sting":
    let s = scenes.first(where: { $0.id == (args[2] == "intro" ? "sting-in" : "sting-out") })!, out = args[3]
    writeAudio(out + ".wav", [s], from: s.start, to: s.start + s.len); writeVideo(out + ".video.mov", scenes, from: s.start, to: s.start + s.len); mux(out + ".video.mov", out + ".wav", out)
case "social":
    // social OUT.mov  (video + sting sounds, muxed)
    let out = args[2]
    let a1 = Scene("sting-social-in", audio: STING + "sting-intro.wav", len: 3.6, draw: stingIn); a1.start = 0
    let a2 = Scene("sting-social-out", audio: STING + "sting-outro.wav", len: 2.16, draw: stingIn); a2.start = SOC_TOTAL - 2.4
    writeAudio(out + ".wav", [a1, a2], from: 0, to: SOC_TOTAL); writeSocial(out + ".video.mov"); mux(out + ".video.mov", out + ".wav", out)
case "socialstills":
    let dir = args[2]
    for a in args[3...] { let t = Double(a)!
        cg = makeContext(nil, 1080, 1920, 0, 1); socialFrame(t)
        let img = cg.makeImage()!, dst = CGImageDestinationCreateWithURL(URL(fileURLWithPath: dir + "/s" + String(format: "%06.2f", t) + ".png") as CFURL, UTType.png.identifier as CFString, 1, nil)!
        CGImageDestinationAddImage(dst, img, nil); CGImageDestinationFinalize(dst) }
case "audio":
    writeAudio(args[2], scenes, from: 0, to: END)
case "segment":
    writeVideo(args[2], scenes, from: Double(args[3])!, to: args[4] == "end" ? END : Double(args[4])!)
case "assemble":
    let comp = AVMutableComposition()
    let cv = comp.addMutableTrack(withMediaType: .video, preferredTrackID: kCMPersistentTrackID_Invalid)!
    var at = CMTime.zero
    for p in args[4...] { let a = AVURLAsset(url: URL(fileURLWithPath: p)); let vt = a.tracks(withMediaType: .video)[0]
        try! cv.insertTimeRange(CMTimeRange(start: .zero, duration: vt.timeRange.duration), of: vt, at: at); at = at + vt.timeRange.duration }
    let aa = AVURLAsset(url: URL(fileURLWithPath: args[3])), ca = comp.addMutableTrack(withMediaType: .audio, preferredTrackID: kCMPersistentTrackID_Invalid)!
    try! ca.insertTimeRange(CMTimeRange(start: .zero, duration: min(aa.duration, at)), of: aa.tracks(withMediaType: .audio)[0], at: .zero)
    try? FileManager.default.removeItem(atPath: args[2])
    let ex = AVAssetExportSession(asset: comp, presetName: AVAssetExportPresetPassthrough)!
    ex.outputURL = URL(fileURLWithPath: args[2]); ex.outputFileType = .mov
    let sem = DispatchSemaphore(value: 0); ex.exportAsynchronously { sem.signal() }; sem.wait()
    print("assemble", args[2], ex.status.rawValue, CMTimeGetSeconds(at))
case "grab":
    let g = AVAssetImageGenerator(asset: AVURLAsset(url: URL(fileURLWithPath: args[2]))); g.requestedTimeToleranceBefore = .zero; g.requestedTimeToleranceAfter = .zero
    let img = try! g.copyCGImage(at: CMTime(seconds: Double(args[3])!, preferredTimescale: 600), actualTime: nil)
    let dst = CGImageDestinationCreateWithURL(URL(fileURLWithPath: args[4]) as CFURL, UTType.png.identifier as CFString, 1, nil)!
    CGImageDestinationAddImage(dst, img, nil); CGImageDestinationFinalize(dst)
default: print("?")
}
