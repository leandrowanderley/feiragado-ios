import SwiftUI

struct AvisoView: View {
    let dados: DadosAviso
    let acao: Acao?
    let executar: (Acao) -> Void

    var body: some View {
        Cartao {
            TextoComIcone(
                icone: alerta ? "exclamationmark.triangle.fill" : "info.circle.fill",
                cor: cor,
                titulo: dados.titulo,
                texto: dados.texto,
                prefixoFalado: alerta ? "Alerta" : "Aviso"
            )
            if let acao {
                BotaoDaSecao(acao: acao, executar: executar)
            }
        }
        .overlay {
            RoundedRectangle(cornerRadius: Raio.cartao, style: .continuous)
                .strokeBorder(cor, lineWidth: alerta ? Medida.bordaDestacada : Medida.borda)
        }
    }

    private var alerta: Bool { dados.estilo == .alerta }
    private var cor: Color { alerta ? Cor.erro : Cor.destaque }
}

private var amostra: some View {
    AmostraComponente {
        AvisoView(dados: DadosAviso(titulo: "Aviso fictício", texto: "A feira de exemplo mudou de local.", estilo: .info), acao: nil) { _ in }
        AvisoView(dados: DadosAviso(titulo: nil, texto: "A feira de exemplo foi cancelada.", estilo: .alerta), acao: .recarregar) { _ in }
    }
}

#Preview("Aviso, claro") {
    amostra
}

#Preview("Aviso, escuro") {
    amostra.preferredColorScheme(.dark)
}

#Preview("Aviso, texto grande") {
    amostra.dynamicTypeSize(.accessibility3)
}
