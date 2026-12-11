import Foundation
import SwiftUI

@MainActor
final class JarvisModel: ObservableObject {
    @Published var messages: [ChatMessage] = [ChatMessage(role: .assistant, text: "Bonjour ! Je suis Jarvis. Je peux vous aider en français et traiter les demandes en bambara lorsque le service en ligne est disponible.")]
    @Published var apiKey = UserDefaults.standard.string(forKey: "jarvis.apiKey") ?? "" {
        didSet { UserDefaults.standard.set(apiKey, forKey: "jarvis.apiKey") }
    }
    @Published var baseURL = UserDefaults.standard.string(forKey: "jarvis.baseURL") ?? "https://api.groq.com/openai/v1" {
        didSet { UserDefaults.standard.set(baseURL, forKey: "jarvis.baseURL") }
    }
    @Published var modelName = UserDefaults.standard.string(forKey: "jarvis.model") ?? "openai/gpt-oss-120b" {
        didSet { UserDefaults.standard.set(modelName, forKey: "jarvis.model") }
    }
    @Published var voiceLanguage = "fr-FR"
    @Published var speakReplies = true
    @Published var isListening = false
    @Published var isOnline = false
    @Published var showSettings = false
    private let api = APIClient()
    private let speech = SpeechManager()
    private let offline = OfflineEngine()

    func send(_ raw: String) async {
        let text = raw.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !text.isEmpty else { return }
        messages.append(ChatMessage(role: .user, text: text))
        isOnline = await api.hasNetwork()
        var answer: String
        if isOnline && !apiKey.isEmpty {
            do {
                answer = try await api.ask(text: text, key: apiKey, baseURL: baseURL, model: modelName)
            } catch {
                answer = offline.respond(to: text) + "\n\n(Le service en ligne est momentanément indisponible.)"
                isOnline = false
            }
        } else {
            answer = offline.respond(to: text)
        }
        messages.append(ChatMessage(role: .assistant, text: answer))
        if speakReplies { speech.speak(answer, language: voiceLanguage) }
    }

    func toggleListening() {
        if isListening { speech.stopListening(); isListening = false; return }
        isListening = true
        speech.listen(language: voiceLanguage) { [weak self] result in
            Task { @MainActor in
                guard let self else { return }
                self.isListening = false
                if let result, !result.isEmpty { await self.send(result) }
            }
        }
    }
}

struct ChatMessage: Identifiable {
    enum Role { case user, assistant }
    let id = UUID()
    let role: Role
    let text: String
}
