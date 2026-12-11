import Foundation
import Network

struct APIClient {
    func hasNetwork() async -> Bool {
        await withCheckedContinuation { continuation in
            let monitor = NWPathMonitor()
            let queue = DispatchQueue(label: "Jarvis.NetworkCheck")
            var finished = false
            monitor.pathUpdateHandler = { path in
                guard !finished else { return }
                finished = true
                monitor.cancel()
                continuation.resume(returning: path.status == .satisfied)
            }
            monitor.start(queue: queue)
            queue.asyncAfter(deadline: .now() + 2) {
                guard !finished else { return }
                finished = true
                monitor.cancel()
                continuation.resume(returning: false)
            }
        }
    }

    func ask(text: String, key: String, baseURL: String, model: String) async throws -> String {
        let root = baseURL.trimmingCharacters(in: CharacterSet(charactersIn: "/"))
        guard let url = URL(string: root + "/chat/completions") else { throw URLError(.badURL) }
        var request = URLRequest(url: url)
        request.httpMethod = "POST"
        request.timeoutInterval = 45
        request.setValue("Bearer \(key)", forHTTPHeaderField: "Authorization")
        request.setValue("application/json", forHTTPHeaderField: "Content-Type")
        let body: [String: Any] = [
            "model": model,
            "messages": [
                ["role": "system", "content": "Tu es J.A.R.V.I.S., assistant personnel. Réponds dans la langue demandée par l'utilisateur, notamment français ou bambara. Sois clair, précis et naturel. Ne prétends jamais contrôler une fonction iOS si elle n'est pas disponible."],
                ["role": "user", "content": text]
            ],
            "temperature": 0.7
        ]
        request.httpBody = try JSONSerialization.data(withJSONObject: body)
        let (data, response) = try await URLSession.shared.data(for: request)
        guard let http = response as? HTTPURLResponse, (200..<300).contains(http.statusCode) else { throw URLError(.badServerResponse) }
        let json = try JSONSerialization.jsonObject(with: data) as? [String: Any]
        let choices = json?["choices"] as? [[String: Any]]
        let message = choices?.first?["message"] as? [String: Any]
        guard let content = message?["content"] as? String else { throw URLError(.cannotParseResponse) }
        return content
    }
}
