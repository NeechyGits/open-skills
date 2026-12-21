// vtool: re-encode a video (H.264 + AAC) with an optional time range and size.
//   vtool SRC DST BITRATE [START END [WIDTH HEIGHT]]
// No ffmpeg on the Mac, so this uses AVFoundation. Build: swiftc -O -o vtool vtool.swift
import AVFoundation
import Foundation
let a = CommandLine.arguments
let src = a[1], dst = a[2], bitrate = Int(a[3]) ?? 2_300_000
try? FileManager.default.removeItem(atPath: dst)
let asset = AVURLAsset(url: URL(fileURLWithPath: src))
let vTrack = asset.tracks(withMediaType: .video)[0]
let nat = vTrack.naturalSize
let t0 = a.count > 5 ? Double(a[4])! : 0, t1 = a.count > 5 ? Double(a[5])! : CMTimeGetSeconds(asset.duration)
let W = a.count > 7 ? Int(a[6])! : Int(nat.width), H = a.count > 7 ? Int(a[7])! : Int(nat.height)
let range = CMTimeRange(start: CMTime(seconds: t0, preferredTimescale: 600), end: CMTime(seconds: t1, preferredTimescale: 600))
let reader = try! AVAssetReader(asset: asset); reader.timeRange = range
let vc = AVMutableVideoComposition(); vc.renderSize = CGSize(width: W, height: H); vc.frameDuration = CMTime(value: 1, timescale: 30)
let ins = AVMutableVideoCompositionInstruction(); ins.timeRange = CMTimeRange(start: .zero, duration: asset.duration)
let li = AVMutableVideoCompositionLayerInstruction(assetTrack: vTrack)
li.setTransform(CGAffineTransform(scaleX: Double(W) / nat.width, y: Double(H) / nat.height), at: .zero)
ins.layerInstructions = [li]; vc.instructions = [ins]
let vOut = AVAssetReaderVideoCompositionOutput(videoTracks: [vTrack], videoSettings: [kCVPixelBufferPixelFormatTypeKey as String: kCVPixelFormatType_32BGRA])
vOut.videoComposition = vc; reader.add(vOut)
var aOut: AVAssetReaderTrackOutput?
if let at = asset.tracks(withMediaType: .audio).first {
    let o = AVAssetReaderTrackOutput(track: at, outputSettings: [AVFormatIDKey: kAudioFormatLinearPCM, AVLinearPCMIsFloatKey: false, AVLinearPCMBitDepthKey: 16, AVNumberOfChannelsKey: 1, AVLinearPCMIsNonInterleaved: false, AVSampleRateKey: 44100])
    reader.add(o); aOut = o
}
let writer = try! AVAssetWriter(outputURL: URL(fileURLWithPath: dst), fileType: .mp4)
let vIn = AVAssetWriterInput(mediaType: .video, outputSettings: [AVVideoCodecKey: AVVideoCodecType.h264, AVVideoWidthKey: W, AVVideoHeightKey: H,
    AVVideoCompressionPropertiesKey: [AVVideoAverageBitRateKey: bitrate, AVVideoProfileLevelKey: AVVideoProfileLevelH264HighAutoLevel, AVVideoMaxKeyFrameIntervalKey: 60]])
vIn.expectsMediaDataInRealTime = false; writer.add(vIn)
var aIn: AVAssetWriterInput?
if aOut != nil {
    let ai = AVAssetWriterInput(mediaType: .audio, outputSettings: [AVFormatIDKey: kAudioFormatMPEG4AAC, AVSampleRateKey: 44100, AVNumberOfChannelsKey: 1, AVEncoderBitRateKey: 96000])
    ai.expectsMediaDataInRealTime = false; writer.add(ai); aIn = ai
}
writer.startWriting(); reader.startReading(); writer.startSession(atSourceTime: range.start)
let group = DispatchGroup()
func pump(_ inp: AVAssetWriterInput, _ out: AVAssetReaderOutput, _ q: String) {
    group.enter()
    inp.requestMediaDataWhenReady(on: DispatchQueue(label: q)) {
        while inp.isReadyForMoreMediaData {
            if let sb = out.copyNextSampleBuffer() { inp.append(sb) } else { inp.markAsFinished(); group.leave(); break }
        }
    }
}
pump(vIn, vOut, "v"); if let aIn, let aOut { pump(aIn, aOut, "a") }
group.wait()
let sem = DispatchSemaphore(value: 0); writer.finishWriting { sem.signal() }; sem.wait()
let sz = (try? FileManager.default.attributesOfItem(atPath: dst)[.size] as? NSNumber)?.int64Value ?? 0
print("vtool", dst, writer.status.rawValue, writer.error?.localizedDescription ?? "", "bytes", sz)
if writer.status != .completed { exit(1) }
