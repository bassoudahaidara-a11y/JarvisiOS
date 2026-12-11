import Foundation
import SwiftUI
@MainActor final class JarvisModel:ObservableObject {
 @Published var messages:[ChatMessage]=[ChatMessage(role:.assistant,text:"Bonjour ! Je suis Jarvis. Je peux vous aider en français et répondre aux demandes en bambara lorsque le service en ligne est disponible.")]
 @Published var apiKey=KeychainStore.get("apiKey"){didSet{KeychainStore.set(apiKey,for:"apiKey")}}
 @Published var baseURL=UserDefaults.standard.string(forKey:"jarvis.baseURL") ?? "https://api.groq.com/openai/v1"{didSet{UserDefaults.standard.set(baseURL,forKey:"jarvis.baseURL")}}
 @Published var modelName=UserDefaults.standard.string(forKey:"jarvis.model") ?? "openai/gpt-oss-120b"{didSet{UserDefaults.standard.set(modelName,forKey:"jarvis.model")}}
 @Published var voiceLanguage="fr-FR";@Published var speakReplies=true;@Published var isListening=false;@Published var isOnline=false;@Published var showSettings=false
 @Published var memory=PersonalMemoryStore();@Published var tutor=OfflineTutor()
 private let api=APIClient();private let speech=SpeechManager();private let offline=OfflineEngine();private let reminders=ReminderService()
 func send(_ raw:String) async {
  let text=raw.trimmingCharacters(in:.whitespacesAndNewlines);guard !text.isEmpty else{return}
  messages.append(ChatMessage(role:.user,text:text));let lower=text.lowercased();var local:String?=nil
  if lower.contains("rappelle-moi") || lower.contains("rappel dans"){if let parsed=ReminderService.parse(text){do{try await reminders.schedule(title:"Rappel Jarvis",body:parsed.1,after:parsed.0);local="D’accord. Je te rappellerai : "+parsed.1}catch{local="Je n’ai pas pu programmer le rappel. Vérifie les notifications dans Réglages iOS."}}else{local="Précise le délai, par exemple : rappelle-moi dans 15 minutes de réviser."}} else if lower.contains("exercice") || lower.contains("interroge-moi"){local=tutor.next()}
  else if let result=tutor.respond(text){local=result}
  else if lower.contains("mémorise") || lower.contains("souviens-toi") || lower.contains("retiens"){
   let cleaned=text.replacingOccurrences(of:"mémorise",with:"",options:.caseInsensitive).replacingOccurrences(of:"souviens-toi",with:"",options:.caseInsensitive).replacingOccurrences(of:"retiens",with:"",options:.caseInsensitive).trimmingCharacters(in:.whitespacesAndNewlines);local=memory.add(cleaned)
  } else if lower.contains("qu'as-tu mémorisé") || lower.contains("mes souvenirs") || lower.contains("ma mémoire"){
   let found=memory.search("");local=found.isEmpty ? "Ta mémoire locale est vide." : found.prefix(20).map{"• "+$0.text}.joined(separator:"\n")
  } else if lower.contains("oublie tout") || lower.contains("efface ma mémoire"){memory.clear();local="La mémoire locale sur cet iPhone a été effacée."}
  if let local{messages.append(ChatMessage(role:.assistant,text:local));if speakReplies{speech.speak(local,language:voiceLanguage)};return}
  isOnline=await api.hasNetwork();var answer:String
  if isOnline && !apiKey.isEmpty{do{answer=try await api.ask(text:text,key:apiKey,baseURL:baseURL,model:modelName)}catch{answer=offline.respond(to:text)+"\n\n(Le service en ligne est momentanément indisponible.)";isOnline=false}}
  else{answer=offline.respond(to:text)}
  messages.append(ChatMessage(role:.assistant,text:answer));if speakReplies{speech.speak(answer,language:voiceLanguage)}
 }
 func toggleListening(){if isListening{speech.stopListening();isListening=false;return};isListening=true;speech.listen(language:voiceLanguage){[weak self] result in Task{@MainActor in guard let self else{return};self.isListening=false;if let result,!result.isEmpty{await self.send(result)}}}}
}
struct ChatMessage:Identifiable{enum Role{case user,assistant};let id=UUID();let role:Role;let text:String}