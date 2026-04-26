import SwiftUI
import AVFoundation

struct RecordingView: View {
    let mode: String
    @Environment(\.dismiss) private var dismiss
    @State private var isRecording = false
    @State private var isProcessing = false
    @State private var statusText = "Tippe zum Aufnehmen"
    @State private var resultText = ""
    @State private var showResult = false

    private let audioRecorder = AudioRecorderiOS()
    private let rewriteService = RewriteService()

    var body: some View {
        VStack(spacing: 30) {
            // Header
            HStack {
                Button("Abbrechen") {
                    if isRecording {
                        _ = audioRecorder.stopRecording()
                    }
                    dismiss()
                }
                Spacer()
                Text(mode == "formal" ? "Formal" : "Normal")
                    .font(.headline)
                    .foregroundStyle(mode == "formal" ? .purple : .blue)
                Spacer()
                Text("Abbrechen").opacity(0)
            }
            .padding(.horizontal)

            Spacer()

            if showResult {
                // Ergebnis anzeigen
                VStack(spacing: 20) {
                    Image(systemName: "checkmark.circle.fill")
                        .font(.system(size: 60))
                        .foregroundStyle(.green)

                    Text("In Zwischenablage kopiert!")
                        .font(.title3.bold())

                    Text(resultText)
                        .font(.body)
                        .padding()
                        .frame(maxWidth: .infinity)
                        .background(Color(uiColor: .secondarySystemBackground))
                        .clipShape(RoundedRectangle(cornerRadius: 12))
                        .padding(.horizontal)

                    Text("Gehe zurück zu deiner App und füge den Text ein")
                        .font(.subheadline)
                        .foregroundStyle(.secondary)

                    Button("Fertig") {
                        dismiss()
                    }
                    .font(.headline)
                    .padding(.horizontal, 40)
                    .padding(.vertical, 12)
                    .background(Color.accentColor)
                    .foregroundStyle(.white)
                    .clipShape(Capsule())
                }
            } else {
                // Aufnahme-UI
                Text(statusText)
                    .font(.title3)
                    .foregroundStyle(.secondary)

                Button {
                    if isRecording {
                        stopAndTranscribe()
                    } else {
                        startRecording()
                    }
                } label: {
                    ZStack {
                        Circle()
                            .fill(isRecording ? Color.red : Color.accentColor)
                            .frame(width: 120, height: 120)
                            .shadow(radius: isRecording ? 10 : 5)

                        if isProcessing {
                            ProgressView()
                                .scaleEffect(2)
                                .tint(.white)
                        } else {
                            Image(systemName: isRecording ? "stop.fill" : "mic.fill")
                                .font(.system(size: 44))
                                .foregroundStyle(.white)
                        }
                    }
                }
                .disabled(isProcessing)
            }

            Spacer()
        }
        .padding(.top)
        .animation(.easeInOut, value: isRecording)
        .animation(.easeInOut, value: showResult)
    }

    // MARK: - Aufnahme

    private func startRecording() {
        guard AVAudioSession.sharedInstance().recordPermission == .granted else {
            statusText = "Mikrofon-Berechtigung fehlt"
            return
        }

        audioRecorder.startRecording()
        isRecording = true
        statusText = "Aufnahme läuft..."
        UIImpactFeedbackGenerator(style: .medium).impactOccurred()
    }

    private func stopAndTranscribe() {
        isRecording = false
        isProcessing = true
        statusText = "Transkribiere..."
        UIImpactFeedbackGenerator(style: .light).impactOccurred()

        guard let audioURL = audioRecorder.stopRecording() else {
            statusText = "Fehler: Keine Aufnahme"
            isProcessing = false
            return
        }

        Task {
            do {
                let settings = SharedSettings.shared
                let lang: String? = (settings.language == "auto") ? nil : settings.language
                let service = WhisperService(apiKey: settings.apiKey, model: settings.whisperModel)
                let result = try await service.transcribe(audioFileURL: audioURL, language: lang)

                var finalText = result.text

                if mode == "formal" {
                    await MainActor.run { statusText = "Formalisiere..." }
                    finalText = await rewriteService.rewriteFormal(text: finalText)
                }

                // In Zwischenablage kopieren
                UIPasteboard.general.string = finalText

                await MainActor.run {
                    resultText = finalText
                    showResult = true
                    isProcessing = false
                    UINotificationFeedbackGenerator().notificationOccurred(.success)
                }
            } catch {
                await MainActor.run {
                    statusText = "Fehler: \(error.localizedDescription)"
                    isProcessing = false
                }
            }

            audioRecorder.cleanupRecording(at: audioURL)
        }
    }
}
