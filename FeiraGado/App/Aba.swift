enum Aba: String, CaseIterable, Identifiable {
    case inicio, buscar, anunciar, contatos, conta

    var id: Self { self }

    var titulo: String {
        switch self {
        case .inicio: "Início"
        case .buscar: "Buscar"
        case .anunciar: "Anunciar"
        case .contatos: "Contatos"
        case .conta: "Conta"
        }
    }

    var icone: String {
        switch self {
        case .inicio: "house"
        case .buscar: "magnifyingglass"
        case .anunciar: "plus.circle"
        case .contatos: "person.2"
        case .conta: "person.crop.circle"
        }
    }

    var avisoVazio: (titulo: String, descricao: String) {
        switch self {
        case .inicio: ("Nada por aqui ainda", "As feiras e os lotes vão aparecer nesta tela.")
        case .buscar: ("Busca em breve", "Você vai poder procurar feiras e lotes.")
        case .anunciar: ("Entre para anunciar", "Anunciar lote exige conta e autorização do dono da feira.")
        case .contatos: ("Entre para ver contatos", "Contatos só aparecem para quem está logado.")
        case .conta: ("Você não está logado", "A entrada com e-mail e senha chega em breve.")
        }
    }
}
