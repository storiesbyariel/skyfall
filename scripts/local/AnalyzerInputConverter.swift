@preconcurrency import AVFoundation
import Speech

// Compatibility for the macOS 26 SDK. Calls are serialized by AppleSpeechEngine.
final class AnalyzerInputConverter: @unchecked Sendable {
    let target: AVAudioFormat
    private var resampler: AVAudioConverter?
    private init(_ target: AVAudioFormat) { self.target = target }
    static func converter(compatibleWith modules: [any SpeechModule]) async throws -> AnalyzerInputConverter {
        guard let format = await SpeechAnalyzer.bestAvailableAudioFormat(compatibleWith: modules)
        else { throw CocoaError(.featureUnsupported) }
        return AnalyzerInputConverter(format)
    }
    func convert(_ buffer: AVAudioPCMBuffer, at time: CMTime?) throws -> [AnalyzerInput] {
        if buffer.format == target { return [AnalyzerInput(buffer: buffer)] }
        if resampler?.inputFormat != buffer.format {
            resampler = AVAudioConverter(from: buffer.format, to: target)
        }
        let frames = ceil(Double(buffer.frameLength) * target.sampleRate / buffer.format.sampleRate) + 64
        guard let resampler, let out = AVAudioPCMBuffer(pcmFormat: target, frameCapacity: AVAudioFrameCount(frames))
        else { throw CocoaError(.featureUnsupported) }
        var error: NSError?
        var used = false
        let status = resampler.convert(to: out, error: &error) { _, flag in
            if used { flag.pointee = .noDataNow; return nil }
            used = true
            flag.pointee = .haveData
            return buffer
        }
        if let error { throw error }
        guard status != .error else { throw CocoaError(.featureUnsupported) }
        return out.frameLength == 0 ? [] : [AnalyzerInput(buffer: out)]
    }
}
