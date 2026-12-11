import Foundation

struct TutorExercise: Identifiable { let id=UUID(); let topic,domain,prompt,expected,explanation:String }
@MainActor final class OfflineTutor: ObservableObject {
 @Published private(set) var current: TutorExercise?
 @Published private(set) var correct=0
 @Published private(set) var answered=0
 @Published private(set) var streak=0
 private let bank:[TutorExercise] = [

 ]
 func next()->String {
  guard let e=bank.randomElement() else{return "Aucun exercice disponible."}
  current=e; return "Exercice de \(e.domain) — \(e.topic)\n\(e.prompt)\n\nRéponds directement. Dis « indice » si tu as besoin d'aide."
 }
 func respond(_ raw:String)->String? {
  guard let e=current else{return nil}
  let a=raw.lowercased().trimmingCharacters(in:.whitespacesAndNewlines)
  if a.contains("indice") {return "Indice : relis bien la question et cherche la règle étudiée.\n\(e.explanation)"}
  answered += 1
  let expected=e.expected.lowercased().replacingOccurrences(of:" ",with:"")
  let given=a.replacingOccurrences(of:" ",with:"")
  let ok = given == expected || (Double(given) != nil && Double(expected) != nil && abs(Double(given)!-Double(expected)!) < 0.0001)
  if ok {correct += 1; streak += 1} else {streak=0}
  current=nil
  return (ok ? "Bonne réponse !" : "Pas tout à fait. La réponse attendue est : \(e.expected).") + "\n\(e.explanation)\nScore : \(correct)/\(answered). Série : \(streak)."
 }
}
