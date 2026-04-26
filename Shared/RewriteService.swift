import Foundation

class RewriteService {

    func rewriteFormal(text: String) async -> String {
        let apiKey = SharedSettings.shared.apiKey

        guard !apiKey.isEmpty else {
            return text
        }

        let url = URL(string: "https://api.openai.com/v1/chat/completions")!

        var request = URLRequest(url: url)
        request.httpMethod = "POST"
        request.setValue("Bearer \(apiKey)", forHTTPHeaderField: "Authorization")
        request.setValue("application/json", forHTTPHeaderField: "Content-Type")
        request.timeoutInterval = 30

        let body: [String: Any] = [
            "model": "gpt-4o-mini",
            "max_tokens": 1024,
            "temperature": 0.7,
            "messages": [
                [
                    "role": "system",
                    "content": "Du bist ein professioneller Schreibassistent. Schreibe den folgenden Text in formaler, professioneller Sprache um. Behalte die Bedeutung bei, aber mache den Text hoeflicher, professioneller und geschaeftlich angemessen. Antworte NUR mit dem umgeschriebenen Text, ohne Erklaerungen oder Anfuehrungszeichen."
                ],
                [
                    "role": "user",
                    "content": text
                ]
            ]
        ]

        do {
            request.httpBody = try JSONSerialization.data(withJSONObject: body)

            let (data, response) = try await URLSession.shared.data(for: request)

            guard let httpResponse = response as? HTTPURLResponse,
                  (200...299).contains(httpResponse.statusCode) else {
                return text
            }

            guard let json = try JSONSerialization.jsonObject(with: data) as? [String: Any],
                  let choices = json["choices"] as? [[String: Any]],
                  let firstChoice = choices.first,
                  let message = firstChoice["message"] as? [String: Any],
                  let content = message["content"] as? String else {
                return text
            }

            return content.trimmingCharacters(in: .whitespacesAndNewlines)

        } catch {
            return text
        }
    }
}
