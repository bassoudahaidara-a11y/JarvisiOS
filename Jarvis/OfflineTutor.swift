import Foundation
import Combine
struct TutorExercise:Identifiable{let id=UUID();let topic,domain,prompt,expected,explanation:String}
@MainActor final class OfflineTutor:ObservableObject{
 @Published private(set) var current:TutorExercise?
 @Published private(set) var correct=0
 @Published private(set) var answered=0
 @Published private(set) var streak=0
 private let bank:[TutorExercise]=[
TutorExercise(topic:"fractions",domain:"Mathématiques",prompt:"Quelle fraction représente trois parts sur quatre ?",expected:"3/4",explanation:"Le dénominateur indique quatre parts et le numérateur les trois parts prises."),
TutorExercise(topic:"fractions",domain:"Mathématiques",prompt:"Simplifie 6/8.",expected:"3/4",explanation:"On divise le numérateur et le dénominateur par 2."),
TutorExercise(topic:"fractions",domain:"Mathématiques",prompt:"Combien font 1/2 + 1/2 ?",expected:"1",explanation:"Deux moitiés forment une unité."),
TutorExercise(topic:"pourcentages",domain:"Mathématiques",prompt:"Combien représentent 10 % de 200 ?",expected:"20",explanation:"200 × 10/100 = 20."),
TutorExercise(topic:"pourcentages",domain:"Mathématiques",prompt:"Combien représentent 25 % de 80 ?",expected:"20",explanation:"25 % est le quart : 80 ÷ 4 = 20."),
TutorExercise(topic:"équations",domain:"Mathématiques",prompt:"Résous x + 5 = 12.",expected:"7",explanation:"On soustrait 5 aux deux membres."),
TutorExercise(topic:"équations",domain:"Mathématiques",prompt:"Résous 3x = 21.",expected:"7",explanation:"On divise les deux membres par 3."),
TutorExercise(topic:"calcul",domain:"Mathématiques",prompt:"Combien font 8 × 7 ?",expected:"56",explanation:"Huit fois sept font cinquante-six."),
TutorExercise(topic:"calcul",domain:"Mathématiques",prompt:"Combien font 125 + 75 ?",expected:"200",explanation:"125 + 75 = 200."),
TutorExercise(topic:"calcul",domain:"Mathématiques",prompt:"Combien font 144 ÷ 12 ?",expected:"12",explanation:"12 × 12 = 144."),
TutorExercise(topic:"physique",domain:"Physique",prompt:"Quelle est l'unité SI de la force ?",expected:"newton",explanation:"La force se mesure en newtons, symbole N."),
TutorExercise(topic:"électricité",domain:"Physique",prompt:"Quelle relation relie U, R et I pour un conducteur ohmique ?",expected:"U = R × I",explanation:"C'est la loi d'Ohm."),
TutorExercise(topic:"électricité",domain:"Physique",prompt:"Quel instrument mesure l'intensité ?",expected:"ampèremètre",explanation:"L'ampèremètre se branche en série dans un circuit simple."),
TutorExercise(topic:"électricité",domain:"Physique",prompt:"Quel instrument mesure une tension ?",expected:"voltmètre",explanation:"Le voltmètre se branche en dérivation."),
TutorExercise(topic:"puissance",domain:"Physique",prompt:"Quelle est l'unité SI de puissance ?",expected:"watt",explanation:"Le watt correspond à un joule par seconde."),
TutorExercise(topic:"chimie",domain:"Chimie",prompt:"Quel est le symbole de l'oxygène ?",expected:"O",explanation:"Le symbole chimique de l'oxygène est O."),
TutorExercise(topic:"chimie",domain:"Chimie",prompt:"Combien d'atomes d'hydrogène contient H2O ?",expected:"2",explanation:"Le chiffre 2 après H indique deux atomes."),
TutorExercise(topic:"pH",domain:"Chimie",prompt:"Une solution de pH 3 est-elle acide, neutre ou basique ?",expected:"acide",explanation:"Un pH inférieur à 7 est acide dans les conditions usuelles."),
TutorExercise(topic:"photosynthèse",domain:"SVT",prompt:"Quel gaz les plantes absorbent-elles pour la photosynthèse ?",expected:"dioxyde de carbone",explanation:"La plante utilise le dioxyde de carbone et l'eau grâce à la lumière."),
TutorExercise(topic:"corps humain",domain:"SVT",prompt:"Quel organe propulse le sang ?",expected:"cœur",explanation:"Le cœur pompe le sang dans les vaisseaux."),
TutorExercise(topic:"cellule",domain:"SVT",prompt:"Comment appelle-t-on l'unité de base du vivant ?",expected:"cellule",explanation:"La cellule est l'unité structurale et fonctionnelle du vivant."),
TutorExercise(topic:"respiration",domain:"SVT",prompt:"Quel système permet les échanges gazeux avec l'air ?",expected:"système respiratoire",explanation:"Les poumons participent aux échanges gazeux."),
TutorExercise(topic:"grammaire",domain:"Français",prompt:"Dans « Le petit garçon court », quel est le verbe ?",expected:"court",explanation:"Le verbe exprime l'action du sujet."),
TutorExercise(topic:"grammaire",domain:"Français",prompt:"Dans « une grande maison », quel mot est l'adjectif ?",expected:"grande",explanation:"L'adjectif précise le nom maison."),
TutorExercise(topic:"orthographe",domain:"Français",prompt:"Quel est le pluriel de cheval ?",expected:"chevaux",explanation:"Le pluriel de cheval est chevaux."),
TutorExercise(topic:"grammaire",domain:"Français",prompt:"Dans « Awa mange une mangue », quel groupe est COD ?",expected:"une mangue",explanation:"On demande : Awa mange quoi ?"),
TutorExercise(topic:"géographie",domain:"Géographie",prompt:"Quelle ligne sépare la Terre en hémisphère Nord et Sud ?",expected:"équateur",explanation:"L'équateur correspond à la latitude zéro."),
TutorExercise(topic:"météo",domain:"Géographie",prompt:"Quel instrument mesure la température ?",expected:"thermomètre",explanation:"Le thermomètre mesure la température."),
TutorExercise(topic:"environnement",domain:"Géographie",prompt:"Comment appelle-t-on l'usure et le déplacement des matériaux du sol ?",expected:"érosion",explanation:"L'eau et le vent peuvent provoquer l'érosion."),
TutorExercise(topic:"institutions",domain:"Éducation civique",prompt:"Quel document fixe les règles fondamentales d'un État ?",expected:"constitution",explanation:"La constitution organise les pouvoirs publics."),
TutorExercise(topic:"informatique",domain:"Informatique",prompt:"Que signifie CPU ?",expected:"unité centrale de traitement",explanation:"CPU signifie Central Processing Unit, le processeur."),
TutorExercise(topic:"système",domain:"Informatique",prompt:"Quel est le rôle d'un système d'exploitation ?",expected:"gérer les ressources de l'appareil",explanation:"Il gère matériel, fichiers, mémoire et applications."),
TutorExercise(topic:"programmation",domain:"Informatique",prompt:"Que représente une boucle en programmation ?",expected:"répétition d'instructions",explanation:"Une boucle répète un bloc selon une condition."),
TutorExercise(topic:"économie",domain:"Économie",prompt:"Comment appelle-t-on la hausse générale et durable des prix ?",expected:"inflation",explanation:"L'inflation mesure la hausse générale du niveau des prix."),
TutorExercise(topic:"économie",domain:"Économie",prompt:"Comment appelle-t-on la part du revenu non dépensée immédiatement ?",expected:"épargne",explanation:"L'épargne peut financer un projet ou un imprévu."),
TutorExercise(topic:"méthode",domain:"Méthodologie",prompt:"Quelle est la première étape pour résoudre un problème ?",expected:"comprendre l'énoncé",explanation:"Il faut identifier les données et la question."),
TutorExercise(topic:"méthode",domain:"Méthodologie",prompt:"Après un calcul, que faut-il faire ?",expected:"vérifier le résultat",explanation:"On contrôle la cohérence ou on remplace l'inconnue."),
TutorExercise(topic:"méthode",domain:"Méthodologie",prompt:"Pourquoi écrire les unités en physique ?",expected:"préciser la grandeur mesurée",explanation:"Les unités permettent d'interpréter et contrôler le résultat."),
 ]
 func next()->String{guard let e=bank.randomElement() else{return "Aucun exercice disponible."};current=e;return "Exercice de \(e.domain) — \(e.topic)\n\(e.prompt)\n\nRéponds directement ou demande un indice."}
 func respond(_ raw:String)->String?{guard let e=current else{return nil};let a=raw.lowercased().trimmingCharacters(in:.whitespacesAndNewlines);if a.contains("indice"){return "Indice : \(e.explanation)"};answered += 1;let x=a.replacingOccurrences(of:" ",with:"");let y=e.expected.lowercased().replacingOccurrences(of:" ",with:"");let ok=x==y || (Double(x) != nil && Double(y) != nil && abs(Double(x)!-Double(y)!)<0.0001);if ok{correct += 1;streak += 1}else{streak=0};current=nil;return (ok ? "Bonne réponse !" : "Réponse attendue : \(e.expected).")+"\n\(e.explanation)\nScore : \(correct)/\(answered). Série : \(streak)."}
}