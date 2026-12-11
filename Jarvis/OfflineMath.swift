import Foundation
enum OfflineMath {
 static func solve(_ raw:String)->String? {
  var s=raw.lowercased().replacingOccurrences(of:",",with:".")
  for word in ["calcule","calculer","combien font","combien fait","combien vaut","jarvis","s'il te plaît","svp"]{s=s.replacingOccurrences(of:word,with:"")}
  s=s.trimmingCharacters(in:.whitespacesAndNewlines)
  if let m=s.range(of:#"(-?\d+(?:\.\d+)?)\s*%\s*(?:de|d')\s*(-?\d+(?:\.\d+)?)"#,options:.regularExpression){
   let parts=s[m].components(separatedBy:CharacterSet(charactersIn:" %de'")).filter{ !$0.isEmpty }
   if parts.count>=2,let p=Double(parts[0]),let n=Double(parts[1]){return "\(p)% de \(n) = \(fmt(p*n/100))"}
  }
  let pattern=#"^\s*(-?\d+(?:\.\d+)?)\s*([+*/x×-])\s*(-?\d+(?:\.\d+)?)\s*$"#
  guard let r=s.range(of:pattern,options:.regularExpression),let m=s.range(of:pattern,options:.regularExpression) else{return nil}
  let matched=String(s[m]);let nums=matched.matches(of: /-?\d+(?:\.\d+)?/).compactMap{Double($0.output)}
  guard nums.count==2,let op=matched.first(where:{"+-*/x×".contains($0)}) else{return nil}
  let a=nums[0],b=nums[1]
  let value:Double
  switch op{case "+":value=a+b;case "-":value=a-b;case "*","x","×":value=a*b;case "/":guard b != 0 else{return "La division par zéro est impossible."};value=a/b;default:return nil}
  return "\(a) \(op) \(b) = \(fmt(value))"
 }
 private static func fmt(_ n:Double)->String{n.isFinite ? String(format:"%.6g",n):"Résultat non défini."}
}
