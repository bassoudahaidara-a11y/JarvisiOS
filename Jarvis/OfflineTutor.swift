import Foundation
import Combine
struct TutorExercise:Identifiable{let id=UUID();let topic,domain,prompt,expected,explanation:String}
@MainActor final class OfflineTutor:ObservableObject{
 @Published private(set) var current:TutorExercise?
 @Published private(set) var correct=0
 @Published private(set) var answered=0
 @Published private(set) var streak=0
 private let bank:[TutorExercise]=[

 ]
 func next()->String{guard let e=bank.randomElement() else{return "Aucun exercice disponible."};current=e;return "Exercice de \(e.domain) — \(e.topic)\n\(e.prompt)\n\nRéponds directement ou demande un indice."}
 func respond(_ raw:String)->String?{guard let e=current else{return nil};let a=raw.lowercased().trimmingCharacters(in:.whitespacesAndNewlines);if a.contains("indice"){return "Indice : \(e.explanation)"};answered += 1;let x=a.replacingOccurrences(of:" ",with:"");let y=e.expected.lowercased().replacingOccurrences(of:" ",with:"");let ok=x==y || (Double(x) != nil && Double(y) != nil && abs(Double(x)!-Double(y)!)<0.0001);if ok{correct += 1;streak += 1}else{streak=0};current=nil;return (ok ? "Bonne réponse !" : "Réponse attendue : \(e.expected).")+"\n\(e.explanation)\nScore : \(correct)/\(answered). Série : \(streak)."}
}
