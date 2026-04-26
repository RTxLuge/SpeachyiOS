import AVFoundation
import Foundation

class AudioRecorderiOS {
    private var audioEngine: AVAudioEngine?
    private var audioFile: AVAudioFile?
    private var currentURL: URL?
    private(set) var isRecording = false

    // MARK: - Berechtigung

    func requestPermission() async -> Bool {
        let status = AVAudioSession.sharedInstance().recordPermission

        switch status {
        case .granted:
            return true
        case .undetermined:
            return await withCheckedContinuation { continuation in
                AVAudioSession.sharedInstance().requestRecordPermission { granted in
                    continuation.resume(returning: granted)
                }
            }
        case .denied:
            return false
        @unknown default:
            return false
        }
    }

    // MARK: - Aufnahme

    func startRecording() {
        guard !isRecording else { return }

        let audioSession = AVAudioSession.sharedInstance()
        do {
            try audioSession.setCategory(.record, mode: .default)
            try audioSession.setActive(true)
        } catch {
            return
        }

        let engine = AVAudioEngine()
        let inputNode = engine.inputNode
        let inputFormat = inputNode.outputFormat(forBus: 0)

        let tempDir = FileManager.default.urls(for: .cachesDirectory, in: .userDomainMask).first ?? FileManager.default.temporaryDirectory
        let url = tempDir.appendingPathComponent("speachy_\(UUID().uuidString).wav")
        currentURL = url

        let outputSettings: [String: Any] = [
            AVFormatIDKey: Int(kAudioFormatLinearPCM),
            AVSampleRateKey: inputFormat.sampleRate,
            AVNumberOfChannelsKey: 1,
            AVLinearPCMBitDepthKey: 16,
            AVLinearPCMIsFloatKey: false,
            AVLinearPCMIsBigEndianKey: false
        ]

        do {
            let file = try AVAudioFile(forWriting: url, settings: outputSettings)
            audioFile = file

            inputNode.installTap(onBus: 0, bufferSize: 4096, format: inputFormat) { buffer, _ in
                try? file.write(from: buffer)
            }

            try engine.start()
            audioEngine = engine
            isRecording = true
        } catch {
            try? audioSession.setActive(false)
            return
        }
    }

    func stopRecording() -> URL? {
        guard isRecording else { return nil }

        isRecording = false

        audioEngine?.inputNode.removeTap(onBus: 0)
        audioEngine?.stop()
        audioEngine = nil
        audioFile = nil

        try? AVAudioSession.sharedInstance().setActive(false)

        if let url = currentURL {
            let size = (try? FileManager.default.attributesOfItem(atPath: url.path)[.size] as? Int) ?? 0
            if size > 44 {
                return url
            }
        }

        return nil
    }

    func cleanupRecording(at url: URL) {
        try? FileManager.default.removeItem(at: url)
    }
}
