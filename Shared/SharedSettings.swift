import Foundation

class SharedSettings {
    static let shared = SharedSettings()

    private let defaults = UserDefaults.standard

    private enum Keys {
        static let apiKey = "openaiApiKey"
        static let whisperModel = "whisperModel"
        static let language = "language"
    }

    var apiKey: String {
        get { defaults.string(forKey: Keys.apiKey) ?? "" }
        set { defaults.set(newValue, forKey: Keys.apiKey) }
    }

    var whisperModelRawValue: String {
        get { defaults.string(forKey: Keys.whisperModel) ?? WhisperModel.gpt4oTranscribe.rawValue }
        set { defaults.set(newValue, forKey: Keys.whisperModel) }
    }

    var whisperModel: WhisperModel {
        get { WhisperModel(rawValue: whisperModelRawValue) ?? .gpt4oTranscribe }
        set { whisperModelRawValue = newValue.rawValue }
    }

    var language: String {
        get { defaults.string(forKey: Keys.language) ?? "auto" }
        set { defaults.set(newValue, forKey: Keys.language) }
    }
}
