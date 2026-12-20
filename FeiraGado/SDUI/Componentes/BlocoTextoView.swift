import SwiftUI

struct BlocoTextoView: View {
    let dados: DadosTexto
    let acao: Acao?
    let executar: (Acao) -> Void

    var body: some View {
        VStack(alignment: .leading, spacing: Espaco.pequeno) {
            if let titulo = dados.titulo {
                Text(titulo)
                    .font(Fonte.secao)
                    .foregroundStyle(Cor.texto)
                    .accessibilityAddTraits(.isHeader)
            }
            Text(dados.texto)
                .font(Fonte.corpo)
                .foregroundStyle(Cor.texto)
            if let acao {
                BotaoDaSecao(acao: acao, executar: executar)
            }
        }
        .fixedSize(horizontal: false, vertical: true)
        .frame(maxWidth: .infinity, alignment: .leading)
    }
}

private var amostra: some View {
    AmostraComponente {
        BlocoTextoView(dados: DadosTexto(titulo: "Como funciona", texto: "Texto fictício sobre a feira."), acao: nil) { _ in }
    }
}

#Preview("Texto, claro") {
    amostra
}

#Preview("Texto, escuro") {
    amostra.preferredColorScheme(.dark)
}

#Preview("Texto, texto grande") {
    amostra.dynamicTypeSize(.accessibility3)
}
