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

    func avisoVazio(logado: Bool) -> (titulo: String, descricao: String) {
        switch self {
        case .inicio: ("Nada por aqui ainda", "As feiras e os lotes vão aparecer nesta tela.")
        case .buscar: ("Busca em breve", "Você vai poder procurar feiras e lotes.")
        case .anunciar:
            logado
                ? ("Anúncio em breve", "Anunciar lote exige autorização do dono da feira.")
                : ("Entre para anunciar", "Anunciar lote exige conta e autorização do dono da feira.")
        case .contatos:
            logado
                ? ("Contatos em breve", "Os contatos vão aparecer nesta tela.")
                : ("Entre para ver contatos", "Contatos só aparecem para quem está logado.")
        case .conta: ("Conta", "Entre ou crie sua conta.")
        }
    }
}
