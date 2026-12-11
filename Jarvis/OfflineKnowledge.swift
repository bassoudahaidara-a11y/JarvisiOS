import Foundation
struct LessonEntry: Identifiable { let id=UUID(); let title,domain,definition,simple,example:String; let keywords:[String] }
enum OfflineKnowledge {
 static let entries:[LessonEntry]=[

 ]
 static func answer(_ query:String)->String? {
  let q=norm(query)
  let scored=entries.map{e -> (LessonEntry,Int) in
   let terms=[e.title]+e.keywords
   return (e,terms.reduce(0){$0 + (q.contains(norm($1)) ? max(1,norm($1).count):0)})
  }
  guard let e=scored.filter({$0.1>0}).max(by:{$0.1<$1.1})?.0 else{return nil}
  return "\(e.title.capitalized) (\(e.domain))\n\nDéfinition : \(e.definition)\n\nEn termes simples : \(e.simple)\n\nExemple : \(e.example)"
 }
 private static func norm(_ s:String)->String{s.folding(options:[.diacriticInsensitive,.caseInsensitive],locale:.current).replacingOccurrences(of:"’",with:"'")}
}
