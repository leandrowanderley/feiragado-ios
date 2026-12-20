import SwiftUI

struct TelaView: View {
    @State private var modelo: TelaModelo
    @Environment(\.openURL) private var abrirURL
    private let abrirAba: (Aba) -> Void

    private let abrirFeira: (String) -> Void

    init(
        nome: String,
        feiraId: String? = nil,
        api: any APIProtocol,
        abrirAba: @escaping (Aba) -> Void,
        abrirFeira: @escaping (String) -> Void = { _ in }
    ) {
        _modelo = State(initialValue: TelaModelo(nome: nome, feiraId: feiraId, api: api))
        self.abrirAba = abrirAba
        self.abrirFeira = abrirFeira
    }

    var body: some View {
        Group {
            switch modelo.estado {
            case .carregando:
                EstadoCarregando()
            case .vazio:
                EstadoVazio(titulo: "Nada por aqui ainda", descricao: "As feiras e os lotes vão aparecer nesta tela.")
            case .conteudo(let tela):
                ScrollView {
                    LazyVStack(spacing: Espaco.grande) {
                        ForEach(tela.secoes) { secao in
                            VistaDaSecao(secao: secao, executar: executar)
                        }
                    }
                    .padding(Espaco.grande)
                }
                .refreshable { await modelo.carregar() }
            case .erro(let mensagem):
                let semRede = mensagem == TelaModelo.mensagemSemConexao
                EstadoErro(
                    titulo: semRede ? "Sem conexão" : "Algo deu errado",
                    mensagem: mensagem,
                    icone: semRede ? "wifi.slash" : "exclamationmark.triangle"
                ) {
                    Task { await modelo.carregar() }
                }
            }
        }
        .background(Cor.fundo)
        .task { await modelo.carregar() }
    }

    private func executar(_ acao: Acao) {
        switch acao.efeito {
        case .recarregar: Task { await modelo.carregar() }
        case .abrirAba(let aba): abrirAba(aba)
        case .abrirURL(let url): abrirURL(url)
        case .abrirFeira(let id): abrirFeira(id)
        case .nenhum: break
        }
    }
}
