import SwiftUI

/// Liga cada componente à sua view. As vistas daqui são provisórias até existirem em SDUI/Componentes.
struct VistaDaSecao: View {
    let secao: Secao
    let executar: (Acao) -> Void

    var body: some View {
        switch secao.conteudo {
        case .buscaTopo(let dados):
            botao(dados.placeholder, secao.acao)
        case .faixaTiposAnimal(let dados):
            VStack(spacing: Espaco.pequeno) {
                ForEach(dados.itens) { botao($0.nome, $0.acao) }
            }
        case .dicaSeguranca(let dados), .blocoTexto(let dados):
            cartao(dados.titulo, dados.texto)
        case .vazio(let dados):
            cartao(dados.titulo, dados.texto)
        case .aviso(let dados):
            cartao(dados.titulo, dados.texto)
        }
    }

    private func botao(_ titulo: String, _ acao: Acao?) -> some View {
        Button(titulo) {
            if let acao { executar(acao) }
        }
        .buttonStyle(.secundario)
    }

    private func cartao(_ titulo: String?, _ texto: String?) -> some View {
        Cartao {
            if let titulo {
                Text(titulo).font(Fonte.secao)
            }
            if let texto {
                Text(texto).font(Fonte.corpo)
            }
            if let acao = secao.acao {
                Button("Abrir") { executar(acao) }
                    .buttonStyle(.secundario)
            }
        }
    }
}
