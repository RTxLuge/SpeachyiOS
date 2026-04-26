import SwiftUI

@main
struct SpeachyApp: App {
    @State private var showRecording = false
    @State private var recordingMode: String = "normal"

    var body: some Scene {
        WindowGroup {
            ContentView(showRecording: $showRecording, recordingMode: $recordingMode)
                .onOpenURL { url in
                    if url.host == "record" {
                        recordingMode = "normal"
                        showRecording = true
                    } else if url.host == "formal" {
                        recordingMode = "formal"
                        showRecording = true
                    }
                }
        }
    }
}
