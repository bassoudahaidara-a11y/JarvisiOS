import Foundation
struct OfflineEngine {
 func respond(to input:String)->String {
  let s=input.folding(options:[.diacriticInsensitive,.caseInsensitive],locale:.current)
  if let story=StoryCatalog.request(input){return StoryCatalog.offline(story)}
  if let math=OfflineMath.solve(input){return math}
  if let lesson=OfflineKnowledge.answer(input){return lesson}
  if s.contains("bonjour") || s=="salut"{return "Bonjour ! Comment puis-je vous aider ?"}
  if s.contains("qui es-tu") || s.contains("qui es tu"){return "Je suis Jarvis, votre assistant personnel."}
  if s.contains("heure"){return "Il est "+DateFormatter.localizedString(from:Date(),dateStyle:.none,timeStyle:.short)+"."}
  if s.contains("date"){return "Nous sommes le "+DateFormatter.localizedString(from:Date(),dateStyle:.full,timeStyle:.none)+"."}
  if s.contains("rappel") || s.contains("rappelle-moi"){return "Je peux programmer un rappel local si tu précises une durée, par exemple : « rappelle-moi dans 10 minutes de réviser »."}
  if s.contains("aide") || s.contains("que peux-tu faire"){return "Hors ligne, je peux expliquer des notions parmi 84 cours embarqués, proposer 38 exercices, effectuer des calculs simples et raconter des contes en français. Les demandes complexes nécessitent une connexion Internet et une clé API."}
  return "Je suis en mode local. Pour répondre précisément, connectez-vous à Internet et configurez votre clé API. Je préfère ne pas inventer une réponse."
 }
}
