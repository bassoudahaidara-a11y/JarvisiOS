import Foundation

struct StoryRequest { let title: String; let language: String }
enum StoryCatalog {
    static let titles = [
      "Le lièvre et le baobab","La calebasse perdue","Le petit cultivateur patient","La hyène et le tambour","La tortue qui voulait voler","Le secret de la rivière","L'enfant et la vieille femme","Le marché des animaux","Le griot et la parole donnée","Le lion qui avait peur du noir","La graine de mil","Le forgeron généreux","Le chien et la chèvre","La fille aux trois souhaits","Le village sans pluie","Le singe et le miel","Le pêcheur et le génie du fleuve","La jarre de sagesse","Le petit berger courageux","Le baobab aux fruits d'or","Le caméléon et la vérité","La fourmi et le grain de riz","Le chasseur qui écoutait","La calebasse magique","Le vieux baobab et l'orage","La promesse du jeune roi","Le secret de la termitière","Le hibou et la lune","La chèvre qui voulait être reine","Le pont de l'amitié","Le tambour qui parlait","Le champ partagé","La mare aux crocodiles","Le lièvre et les étoiles","La petite fille et le vent","Le voyage du calao","Le roi et le paysan","La poule aux œufs de mil","Le singe qui oubliait","Le puits de la solidarité","Le serpent et le forgeron","La lanterne du voyageur","La rivière qui chantait","Le cadeau inattendu","Le jeune apprenti griot","La tortue et le scorpion","Le grand arbre et les enfants","La dernière mangue","Le chacal et le mouton","Le village des menteurs","Le panier de patience","La femme qui parlait aux oiseaux","Le secret du vieux pêcheur","Le baobab généreux","Le petit tambour cassé","La savane après la pluie","Le lion et la souris","Le lièvre partageur","La calebasse de grand-mère","Le chemin des lucioles","Le roi qui voulait tout savoir","La danse du caméléon","Le champ de l'orphelin","Le marchand honnête","La source cachée","Le garçon et le grand fromager","La hyène et la pintade","Le collier de coquillages","La sagesse de la tortue","Le feu et la pluie","Le village qui avait oublié de rire","Le petit cheval du Sahel","La flûte du berger","Le masque mystérieux","La récolte miraculeuse","La promesse du baobab","Le vieux et le jeune lion","La fourmi courageuse","La rivière et le rocher","Le panier de mangues","Le singe et la calebasse","Le griot sans mémoire","Le grand marché de la savane","Le petit oiseau blessé","Le secret du fromager","La jarre fissurée","Le chasseur et l'antilope","La nuit des étoiles filantes","Le mil du voisin","La tortue et le grand vent","Le roi qui apprit à écouter","La chèvre et le champ de mil","Le pont construit ensemble","La dernière goutte d'eau","Le baobab et le jeune pousse","La parole qui répare","Le cadeau du fleuve","Le lièvre et le vieux sage","La savane en fête","L'enfant qui partageait la lumière"
    ]

    static func request(_ raw: String) -> StoryRequest? {
        let s = raw.folding(options: [.diacriticInsensitive, .caseInsensitive], locale: .current)
        guard ["raconte","histoire","conte","fable","lis-moi"].contains(where: s.contains) else { return nil }
        let lang = (s.contains("bambara") || s.contains("bamanankan")) ? "bm" : "fr"
        let title = titles.first(where: { s.localizedCaseInsensitiveContains($0) }) ?? titles.randomElement()!
        return StoryRequest(title: title, language: lang)
    }

    static func offline(_ request: StoryRequest) -> String {
        if request.language == "bm" {
            return "N b'a fɔ ko n tɛ se ka kuma bamanankan na ɲɛnamaya la ka taa ten. Aw ye Internet di Jarvis ma walasa a ka sɔrɔ kuma bamanankan na. N tɛna da kuma min ma ɲɛ."
        }
        return """
        Le conte du jour : \(request.title).

        Il était une fois, dans un village du Mali entouré de champs de mil et de grands baobabs, un enfant curieux qui aimait écouter les anciens. Un jour, un mystère troubla le village : personne ne savait pourquoi la source avait cessé de couler.

        L'enfant interrogea les habitants. Il écouta la vieille cultivatrice, observa les traces près du marigot et demanda conseil au forgeron. Au lieu de partir seul, il réunit ses amis. Ensemble, ils découvrirent que des branches et de la terre bloquaient le passage de l'eau.

        Ils travaillèrent avec patience. Les plus grands déplacèrent les pierres, les plus jeunes ramassèrent les branches, et les anciens montrèrent où creuser sans abîmer les berges. Lorsque l'eau recommença à couler, tout le village poussa un cri de joie !

        Le soir, autour du feu, l'enfant comprit que le vrai courage n'est pas de tout faire seul. Il consiste aussi à écouter, demander de l'aide et partager ses forces. Depuis ce jour, les habitants protégèrent la source ensemble.

        Morale : la patience, l'écoute et la solidarité permettent de résoudre les problèmes les plus difficiles.
        """
    }
}
