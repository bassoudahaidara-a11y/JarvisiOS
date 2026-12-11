import Foundation
import Security
enum KeychainStore {
 static func set(_ value:String,for key:String){
  let data=Data(value.utf8)
  let query:[String:Any]=[kSecClass as String:kSecClassGenericPassword,kSecAttrService as String:"com.bassouda.jarvis.ios",kSecAttrAccount as String:key]
  SecItemDelete(query as CFDictionary)
  var item=query;item[kSecValueData as String]=data;item[kSecAttrAccessible as String]=kSecAttrAccessibleAfterFirstUnlockThisDeviceOnly
  SecItemAdd(item as CFDictionary,nil)
 }
 static func get(_ key:String)->String{
  let query:[String:Any]=[kSecClass as String:kSecClassGenericPassword,kSecAttrService as String:"com.bassouda.jarvis.ios",kSecAttrAccount as String:key,kSecReturnData as String:true,kSecMatchLimit as String:kSecMatchLimitOne]
  var result:CFTypeRef?
  guard SecItemCopyMatching(query as CFDictionary,&result)==errSecSuccess,let data=result as? Data else{return ""}
  return String(data:data,encoding:.utf8) ?? ""
 }
}