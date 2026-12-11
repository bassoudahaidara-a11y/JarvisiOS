import Foundation
import Combine
import Combine
import Combine

struct PersonalMemory: Codable, Identifiable {
 var id: UUID = UUID()
 var text: String
 var category: String
 var createdAt: Date = Date()
 var updatedAt: Date = Date()
}
@MainActor final class PersonalMemoryStore: ObservableObject {
 @Published private(set) var items:[PersonalMemory]=[]
 private let key="jarvis.personal.memory.v1"
 init(){load()}
 private func load(){if let d=UserDefaults.standard.data(forKey:key),let x=try? JSONDecoder().decode([PersonalMemory].self,from:d){items=x}}
 private func save(){if let d=try? JSONEncoder().encode(items){UserDefaults.standard.set(d,forKey:key)}}
 func add(_ text:String,category:String="général")->String {
  let t=String(text.trimmingCharacters(in:.whitespacesAndNewlines).prefix(500))
  guard !t.isEmpty else{return "Je n'ai rien à mémoriser."}
  if let i=items.firstIndex(where:{$0.text.localizedCaseInsensitiveCompare(t) == .orderedSame}){items[i].updatedAt=Date();save();return "Cette information était déjà mémorisée."}
  items.insert(PersonalMemory(text:t,category:category),at:0);items=Array(items.prefix(300));save();return "Information enregistrée uniquement sur cet iPhone."
 }
 func search(_ q:String)->[PersonalMemory]{items.filter{$0.text.localizedCaseInsensitiveContains(q) || $0.category.localizedCaseInsensitiveContains(q)}}
 func remove(_ id:UUID){items.removeAll{$0.id==id};save()}
 func clear(){items.removeAll();save()}
}
