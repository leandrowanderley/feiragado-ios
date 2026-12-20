import SwiftUI

struct TelaView: View {
    @State private var modelo: TelaModelo
    @Environment(\.openURL) private var abrirURL
    private let abrirAba: (Aba) -> Void

    init(nome: String, api: any APIProtocol, abrirAba: @escaping (Aba) -> Void) {
        _modelo = State(initialValue: TelaModelo(nome: nome, api: api))
        self.abrirAba = abrirAba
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
                EstadoErro(titulo: "Sem conexão", mensagem: mensagem, icone: "wifi.slash") {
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
        case .nenhum: break
        }
    }
}
