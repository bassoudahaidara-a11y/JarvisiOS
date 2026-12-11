# Jarvis iOS

Version native iPhone de Jarvis, adaptée depuis le projet Android `JarvisAndroidFinal`.

- SwiftUI / Swift
- Français et bambara (texte selon la langue demandée)
- Réponses en ligne via API compatible OpenAI/Groq
- Mode local de secours (outils simples, contes français, connaissances embarquées)
- Synthèse vocale et reconnaissance vocale natives iOS

## Confidentialité

Ne jamais committer de clé API. Configurez-la dans les réglages de l'application ou via le trousseau iOS. Le dépôt est public : ne placez aucune donnée personnelle ni secret ici.

## Compilation

Ouvrir `Jarvis.xcodeproj` avec Xcode sur macOS, sélectionner une destination iPhone (iOS 16+), puis compiler. La signature et l'export IPA nécessitent un compte Apple et Xcode sur Mac.

## Portage

Les fichiers Kotlin, AndroidManifest et ressources Android ne sont pas copiés tels quels : leurs fonctions sont réimplémentées en Swift/SwiftUI et les ressources utiles sont adaptées.