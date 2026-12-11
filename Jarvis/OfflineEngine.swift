import Foundation

struct OfflineEngine {
    func respond(to input: String) -> String {
        let s = input.folding(options: [.diacriticInsensitive, .caseInsensitive], locale: .current)
        if let story = StoryCatalog.request(input) { return StoryCatalog.offline(story) }
        if s.contains("bonjour") || s == "salut" { return "Bonjour ! Comment puis-je vous aider ?" }
        if s.contains("qui es-tu") || s.contains("qui es tu") { return "Je suis Jarvis, votre assistant personnel." }
        if s.contains("heure") { return "Je peux vous aider avec l'heure locale : " + DateFormatter.localizedString(from: Date(), dateStyle: .none, timeStyle: .short) }
        if s.contains("date") { return "Nous sommes le " + DateFormatter.localizedString(from: Date(), dateStyle: .full, timeStyle: .none) + "." }
        if s.contains("aide") || s.contains("que peux-tu faire") { return "Hors ligne, je peux répondre à quelques questions simples et raconter un conte en français. Pour les questions complexes, activez Internet et configurez votre clé API." }
        return "Je suis en mode local. Pour répondre précisément à cette demande, connectez-vous à Internet et configurez votre clé API. Je ne vais pas inventer une réponse."
    }
}
