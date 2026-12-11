# Jarvis iOS

Portage natif SwiftUI du projet Android Jarvis, destiné à l'iPhone XR et aux iPhone compatibles avec iOS 16 ou ultérieur.

## Fonctions portées dans cette version

- Interface de conversation native SwiftUI.
- Conversation en ligne via une API compatible OpenAI (par défaut Groq).
- Clé API stockée dans le Trousseau iOS (Keychain), jamais dans le dépôt.
- Détection de connectivité et réponses locales de secours.
- 84 fiches de cours hors ligne extraites de la bibliothèque Android.
- 38 exercices hors ligne avec correction et indice.
- Mémoire personnelle locale (jusqu'à 300 éléments).
- Calculs arithmétiques simples hors ligne et pourcentages.
- Catalogue de 100 thèmes de contes.
- Reconnaissance vocale Apple et synthèse vocale iOS.
- Service de notifications locales pour rappels.

## Différences importantes avec Android

Le portage n'est pas une copie binaire. iOS ne permet pas à une application ordinaire de reproduire toutes les actions Android. En particulier, Jarvis ne peut pas librement modifier le volume système, la luminosité, le mode silencieux, la lampe torche, envoyer des SMS sans interface de confirmation, lire les contacts ou piloter d'autres applications en arrière-plan. Certaines actions nécessitent une API Apple, une autorisation explicite, une feuille de partage ou un raccourci Siri. Elles ne sont pas présentées comme disponibles si iOS ne les autorise pas.

Le mode hors ligne est un moteur local à règles et une base de connaissances embarquée, pas un grand modèle génératif. Les demandes complexes nécessitent Internet et une clé API. La voix bambara dépend de la disponibilité d'une voix et d'un moteur de reconnaissance compatibles sur l'iPhone ; iOS peut revenir au français si la voix bambara n'est pas installée.

## Compilation

1. Installer Xcode et XcodeGen sur macOS.
2. Depuis ce dépôt, lancer `xcodegen generate`.
3. Ouvrir `Jarvis.xcodeproj` dans Xcode.
4. Sélectionner un simulateur iPhone ou un iPhone XR.
5. Compiler avec Xcode. Une installation réelle exige une signature Apple.

La CI GitHub Actions compile la cible simulateur. Elle ne produit pas à elle seule une IPA signée pour distribution.

## Confidentialité

Ce dépôt a été configuré en public. Rendez-le privé si vous souhaitez protéger le code source. Ne commitez jamais de clé API, mot de passe, certificat ou données personnelles. La clé API saisie dans l'application est enregistrée dans le Trousseau iOS.
