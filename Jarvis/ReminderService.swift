import Foundation
import UserNotifications
final class ReminderService {
 static func parse(_ text:String)->(TimeInterval,String)? {
  let pattern = #"dans\s+(\d+)\s*(seconde|secondes|minute|minutes|heure|heures|jour|jours)\s+(?:de\s+)?(.+)"#
  guard let regex=try? NSRegularExpression(pattern:pattern,options:.caseInsensitive),
   let m=regex.firstMatch(in:text,range:NSRange(text.startIndex...,in:text)),
   let nr=Range(m.range(at:1),in:text),let ur=Range(m.range(at:2),in:text),
   let br=Range(m.range(at:3),in:text),let n=Double(text[nr]) else{return nil}
  let unit=String(text[ur]).lowercased()
  let factor:Double=unit.hasPrefix("seconde") ? 1 : unit.hasPrefix("minute") ? 60 : unit.hasPrefix("heure") ? 3600 : 86400
  return (n*factor,String(text[br]).trimmingCharacters(in:.whitespacesAndNewlines))
 }
 func schedule(title:String,body:String,after seconds:TimeInterval) async throws {
  let center=UNUserNotificationCenter.current();let settings=await center.notificationSettings()
  if settings.authorizationStatus == .notDetermined {let granted=try await center.requestAuthorization(options:[.alert,.sound,.badge]);guard granted else{throw NSError(domain:"JarvisReminder",code:1,userInfo:[NSLocalizedDescriptionKey:"Autorisation de notification refusée."])}}
  else if settings.authorizationStatus == .denied{throw NSError(domain:"JarvisReminder",code:2,userInfo:[NSLocalizedDescriptionKey:"Active les notifications de Jarvis dans Réglages iOS."])}
  let content=UNMutableNotificationContent();content.title=title;content.body=body;content.sound = .default
  let trigger=UNTimeIntervalNotificationTrigger(timeInterval:max(5,seconds),repeats:false)
  try await center.add(UNNotificationRequest(identifier:UUID().uuidString,content:content,trigger:trigger))
 }
 func pending() async->[String]{await UNUserNotificationCenter.current().pendingNotificationRequests().map{$0.content.title}}
 func cancelAll(){UNUserNotificationCenter.current().removeAllPendingNotificationRequests()}
}