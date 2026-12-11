import Foundation
import UserNotifications

final class ReminderService {
 func schedule(title:String,body:String,after seconds:TimeInterval) async throws {
  let center=UNUserNotificationCenter.current()
  let settings=await center.notificationSettings()
  if settings.authorizationStatus == .notDetermined {
   let granted=try await center.requestAuthorization(options:[.alert,.sound,.badge])
   guard granted else{throw NSError(domain:"JarvisReminder",code:1,userInfo:[NSLocalizedDescriptionKey:"Autorisation de notification refusée."])}
  } else if settings.authorizationStatus == .denied {
   throw NSError(domain:"JarvisReminder",code:2,userInfo:[NSLocalizedDescriptionKey:"Active les notifications de Jarvis dans Réglages iOS."])
  }
  let content=UNMutableNotificationContent();content.title=title;content.body=body;content.content.sound = .default
  let trigger=UNTimeIntervalNotificationTrigger(timeInterval:max(5,seconds),repeats:false)
  try await center.add(UNNotificationRequest(identifier:UUID().uuidString,content:content,trigger:trigger))
 }
 func pending() async -> [String] { await UNUserNotificationCenter.current().pendingNotificationRequests().map{$0.content.title} }
 func cancelAll(){UNUserNotificationCenter.current().removeAllPendingNotificationRequests()}
}
