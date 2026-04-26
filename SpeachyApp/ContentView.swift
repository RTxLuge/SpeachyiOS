import SwiftUI
import AVFoundation

struct ContentView: View {
    @Binding var showRecording: Bool
    @Binding var recordingMode: String
    @State private var presentedMode: String?
    @State private var apiKey: String = SharedSettings.shared.apiKey
    @State private var selectedModel: WhisperModel = SharedSettings.shared.whisperModel
    @State private var language: String = SharedSettings.shared.language
    @State private var showApiKey = false
    @State private var micPermission: AVAudioSession.RecordPermission = AVAudioSession.sharedInstance().recordPermission

    var body: some View {
        NavigationStack {
            List {
                Section {
                    HStack {
                        if showApiKey {
                            TextField("sk-...", text: $apiKey)
                                .textInputAutocapitalization(.never)
                                .autocorrectionDisabled()
                                .font(.system(.body, design: .monospaced))
                        } else {
                            SecureField("sk-...", text: $apiKey)
                                .textInputAutocapitalization(.never)
                                .autocorrectionDisabled()
                        }
                        Button {
                            showApiKey.toggle()
                        } label: {
                            Image(systemName: showApiKey ? "eye.slash" : "eye")
                                .foregroundStyle(.secondary)
                        }
                        .buttonStyle(.plain)
                    }
                    .onChange(of: apiKey) { _, newValue in
                        SharedSettings.shared.apiKey = newValue
                    }
                } header: {
                    Text("OpenAI API-Key")
                }

                Section {
                    Picker("Modell", selection: $selectedModel) {
                        ForEach(WhisperModel.allCases) { model in
                            Text(model.displayName).tag(model)
                        }
                    }
                    .onChange(of: selectedModel) { _, newValue in
                        SharedSettings.shared.whisperModel = newValue
                    }

                    Picker("Sprache", selection: $language) {
                        Text("Automatisch").tag("auto")
                        Text("Deutsch").tag("de")
                        Text("Englisch").tag("en")
                        Text("Französisch").tag("fr")
                        Text("Spanisch").tag("es")
                    }
                    .onChange(of: language) { _, newValue in
                        SharedSettings.shared.language = newValue
                    }
                } header: {
                    Text("Transkription")
                }

                Section {
                    HStack {
                        Label("Mikrofon", systemImage: "mic.fill")
                        Spacer()
                        switch micPermission {
                        case .granted:
                            Text("Erlaubt").foregroundStyle(.green)
                        case .denied:
                            Button("In Einstellungen öffnen") {
                                if let url = URL(string: UIApplication.openSettingsURLString) {
                                    UIApplication.shared.open(url)
                                }
                            }
                            .foregroundStyle(.red)
                        case .undetermined:
                            Button("Erlauben") {
                                AVAudioSession.sharedInstance().requestRecordPermission { granted in
                                    DispatchQueue.main.async {
                                        micPermission = granted ? .granted : .denied
                                    }
                                }
                            }
                        @unknown default:
                            Text("Unbekannt")
                        }
                    }
                } header: {
                    Text("Berechtigungen")
                }

                Section {
                    Button {
                        presentedMode = "normal"
                    } label: {
                        Label("Normal aufnehmen", systemImage: "mic.circle.fill")
                    }

                    Button {
                        presentedMode = "formal"
                    } label: {
                        Label("Formal aufnehmen", systemImage: "mic.badge.plus")
                    }
                    .tint(.purple)
                } header: {
                    Text("Aufnahme")
                }

                Section {
                    HStack {
                        Text("Version")
                        Spacer()
                        Text("1.0.0")
                            .foregroundStyle(.secondary)
                    }
                    Link(destination: URL(string: "https://github.com/luisgaertner/SpeachyiOS")!) {
                        HStack {
                            Text("GitHub")
                            Spacer()
                            Image(systemName: "arrow.up.right.square")
                                .foregroundStyle(.secondary)
                        }
                    }
                } header: {
                    Text("Info")
                }
            }
            .navigationTitle("Speachy")
            .fullScreenCover(item: $presentedMode) { mode in
                RecordingView(mode: mode)
            }
            .onAppear {
                apiKey = SharedSettings.shared.apiKey
                selectedModel = SharedSettings.shared.whisperModel
                language = SharedSettings.shared.language
                micPermission = AVAudioSession.sharedInstance().recordPermission
            }
        }
    }
}

extension String: @retroactive Identifiable {
    public var id: String { self }
}

#Preview {
    ContentView(showRecording: .constant(false), recordingMode: .constant("normal"))
}
