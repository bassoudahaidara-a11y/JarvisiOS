import Foundation

struct LessonEntry: Identifiable {
 let id = UUID()
 let title, domain, definition, simple, example: String
 let keywords: [String]
}
enum OfflineKnowledge {
 static let entries: [LessonEntry] = [

 ]
 static func answer(_ query: String) -> String? {
  let q = normalize(query)
  guard let e = entries.map({ entry -> (LessonEntry,Int) in
   let words = [entry.title] + entry.keywords
   let score = words.reduce(0) { $0 + (q.contains(normalize($1)) ? max(1,normalize($1).count) : 0) }
   return (entry,score)
  }.filter({$0.1 > 0}).max(by:{$0.1 < $1.1})?.0 else { return nil }
  return "\(e.title.capitalized) (\(e.domain))\n\nDéfinition : \(e.definition)\n\nEn termes simples : \(e.simple)\n\nExemple : \(e.example)"
 }
 static func normalize(_ s:String)->String {
  s.folding(options:[.diacriticInsensitive,.caseInsensitive],locale:.current).replacingOccurrences(of:"’",with:"'").trimmingCharacters(in:.whitespacesAndNewlines)
 }
}
