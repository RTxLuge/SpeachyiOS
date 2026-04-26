import Foundation

// MARK: - OpenAI Whisper API Response Models

struct WhisperResponse: Codable {
    let text: String
}

struct TranscriptionResult {
    let text: String
    let detectedLanguage: String?
    let duration: Double?
}

// MARK: - Verfügbare Whisper-Modelle

enum WhisperModel: String, CaseIterable, Identifiable {
    case gpt4oTranscribe = "gpt-4o-transcribe"
    case gpt4oMiniTranscribe = "gpt-4o-mini-transcribe"
    case whisper1 = "whisper-1"

    var id: String { rawValue }

    var displayName: String {
        switch self {
        case .gpt4oTranscribe: return "GPT-4o Transcribe (beste Qualität)"
        case .gpt4oMiniTranscribe: return "GPT-4o Mini Transcribe (schneller)"
        case .whisper1: return "Whisper-1 (klassisch)"
        }
    }
}

// MARK: - WhisperService

class WhisperService {
    private let apiKey: String
    private let model: WhisperModel
    private let session = URLSession.shared

    static let defaultEndpoint = "https://api.openai.com/v1/audio/transcriptions"

    init(apiKey: String, model: WhisperModel = .gpt4oTranscribe) {
        self.apiKey = apiKey
        self.model = model
    }

    convenience init() {
        let settings = SharedSettings.shared
        self.init(apiKey: settings.apiKey, model: settings.whisperModel)
    }

    func transcribe(audioFileURL: URL, language: String? = nil) async throws -> TranscriptionResult {
        guard !apiKey.isEmpty else {
            throw WhisperError.missingApiKey
        }

        let audioData = try Data(contentsOf: audioFileURL)
        let boundary = "Boundary-\(UUID().uuidString)"

        var request = URLRequest(url: URL(string: Self.defaultEndpoint)!)
        request.httpMethod = "POST"
        request.setValue("Bearer \(apiKey)", forHTTPHeaderField: "Authorization")
        request.setValue("multipart/form-data; boundary=\(boundary)", forHTTPHeaderField: "Content-Type")
        request.timeoutInterval = 60

        var body = Data()

        body.appendMultipart(boundary: boundary, name: "file",
                             filename: audioFileURL.lastPathComponent,
                             mimeType: mimeType(for: audioFileURL),
                             data: audioData)

        body.appendMultipart(boundary: boundary, name: "model",
                             value: model.rawValue)

        if let language = language {
            body.appendMultipart(boundary: boundary, name: "language",
                                 value: language)
        }

        body.appendMultipart(boundary: boundary, name: "response_format",
                             value: "json")

        body.append("--\(boundary)--\r\n".data(using: .utf8)!)
        request.httpBody = body

        let (data, response) = try await session.data(for: request)

        guard let httpResponse = response as? HTTPURLResponse else {
            throw WhisperError.invalidResponse
        }

        guard (200...299).contains(httpResponse.statusCode) else {
            let errorBody = String(data: data, encoding: .utf8) ?? "Unbekannter Fehler"
            throw WhisperError.httpError(statusCode: httpResponse.statusCode, message: errorBody)
        }

        let decoder = JSONDecoder()
        let whisperResponse = try decoder.decode(WhisperResponse.self, from: data)

        return TranscriptionResult(
            text: whisperResponse.text,
            detectedLanguage: nil,
            duration: nil
        )
    }

    private func mimeType(for url: URL) -> String {
        switch url.pathExtension.lowercased() {
        case "m4a": return "audio/m4a"
        case "mp4": return "audio/mp4"
        case "wav": return "audio/wav"
        case "mp3": return "audio/mpeg"
        default: return "audio/wav"
        }
    }
}

// MARK: - Fehler-Typen

enum WhisperError: LocalizedError {
    case missingApiKey
    case invalidResponse
    case httpError(statusCode: Int, message: String)

    var errorDescription: String? {
        switch self {
        case .missingApiKey:
            return "OpenAI API-Schlüssel nicht konfiguriert. Bitte in der Speachy App eintragen."
        case .invalidResponse:
            return "Ungültige Antwort vom Server."
        case .httpError(let statusCode, let message):
            switch statusCode {
            case 401: return "Ungültiger API-Schlüssel."
            case 429: return "Rate-Limit erreicht. Bitte kurz warten."
            case 413: return "Audio-Datei zu groß (max. 25 MB)."
            default: return "HTTP-Fehler \(statusCode): \(message)"
            }
        }
    }
}

// MARK: - Data Extension für Multipart

extension Data {
    mutating func appendMultipart(boundary: String, name: String, value: String) {
        append("--\(boundary)\r\n".data(using: .utf8)!)
        append("Content-Disposition: form-data; name=\"\(name)\"\r\n\r\n".data(using: .utf8)!)
        append("\(value)\r\n".data(using: .utf8)!)
    }

    mutating func appendMultipart(boundary: String, name: String, filename: String, mimeType: String, data: Data) {
        append("--\(boundary)\r\n".data(using: .utf8)!)
        append("Content-Disposition: form-data; name=\"\(name)\"; filename=\"\(filename)\"\r\n".data(using: .utf8)!)
        append("Content-Type: \(mimeType)\r\n\r\n".data(using: .utf8)!)
        append(data)
        append("\r\n".data(using: .utf8)!)
    }
}
