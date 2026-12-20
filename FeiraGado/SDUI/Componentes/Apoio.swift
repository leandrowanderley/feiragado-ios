import SwiftUI

extension Acao {
    var rotulo: String {
        switch self {
        case .recarregar: "Atualizar"
        case .abrirBusca: "Buscar"
        case .anunciar: "Anunciar lote"
        case .entrar: "Entrar"
        default: "Ver mais"
        }
    }
}

struct BotaoDaSecao: View {
    let acao: Acao
    let executar: (Acao) -> Void

    var body: some View {
        Button(acao.rotulo) { executar(acao) }
            .buttonStyle(.secundario)
    }
}

/// Ícone ao lado do texto; com texto de acessibilidade, o ícone vai para cima.
struct TextoComIcone: View {
    let icone: String
    let cor: Color
    let titulo: String?
    let texto: String
    var prefixoFalado: String?

    @Environment(\.dynamicTypeSize) private var tamanho

    var body: some View {
        let layout = tamanho.isAccessibilitySize
            ? AnyLayout(VStackLayout(alignment: .leading, spacing: Espaco.pequeno))
            : AnyLayout(HStackLayout(alignment: .top, spacing: Espaco.medio))
        layout {
            Image(systemName: icone)
                .font(Fonte.titulo)
                .foregroundStyle(cor)
                .accessibilityHidden(true)
            VStack(alignment: .leading, spacing: Espaco.minimo) {
                if let titulo {
                    Text(titulo)
                        .font(Fonte.secao)
                        .foregroundStyle(Cor.texto)
                }
                Text(texto)
                    .font(Fonte.corpo)
                    .foregroundStyle(Cor.textoSecundario)
            }
            .fixedSize(horizontal: false, vertical: true)
            .frame(maxWidth: .infinity, alignment: .leading)
            .accessibilityElement(children: .combine)
            .accessibilityLabel([prefixoFalado, titulo, texto].compactMap(\.self).joined(separator: ". "))
        }
    }
}

struct AmostraComponente<Conteudo: View>: View {
    @ViewBuilder let conteudo: Conteudo

    var body: some View {
        ScrollView {
            conteudo.padding(Espaco.grande)
        }
        .background(Cor.fundo)
    }
}

#Preview("Apoio, claro") {
    AmostraComponente {
        TextoComIcone(icone: "info.circle", cor: Cor.destaque, titulo: "Título fictício", texto: "Texto de exemplo.")
        BotaoDaSecao(acao: .recarregar) { _ in }
    }
}

#Preview("Apoio, escuro") {
    AmostraComponente {
        TextoComIcone(icone: "info.circle", cor: Cor.destaque, titulo: "Título fictício", texto: "Texto de exemplo.")
        BotaoDaSecao(acao: .recarregar) { _ in }
    }
    .preferredColorScheme(.dark)
}

#Preview("Apoio, texto grande") {
    AmostraComponente {
        TextoComIcone(icone: "info.circle", cor: Cor.destaque, titulo: "Título fictício", texto: "Texto de exemplo.")
        BotaoDaSecao(acao: .recarregar) { _ in }
    }
    .dynamicTypeSize(.accessibility3)
}
