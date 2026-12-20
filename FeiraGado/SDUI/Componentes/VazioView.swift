import SwiftUI

struct VazioView: View {
    let dados: DadosVazio
    let acao: Acao?
    let executar: (Acao) -> Void

    var body: some View {
        VStack(spacing: Espaco.pequeno) {
            Image(systemName: "calendar")
                .font(Fonte.titulo)
                .foregroundStyle(Cor.textoSecundario)
                .accessibilityHidden(true)
            Text(dados.titulo)
                .font(Fonte.secao)
                .foregroundStyle(Cor.texto)
                .accessibilityAddTraits(.isHeader)
            if let texto = dados.texto {
                Text(texto)
                    .font(Fonte.corpo)
                    .foregroundStyle(Cor.textoSecundario)
            }
            if let acao {
                BotaoDaSecao(acao: acao, executar: executar)
                    .padding(.top, Espaco.pequeno)
            }
        }
        .multilineTextAlignment(.center)
        .fixedSize(horizontal: false, vertical: true)
        .frame(maxWidth: .infinity)
        .padding(.vertical, Espaco.enorme)
    }
}

private var amostra: some View {
    AmostraComponente {
        VazioView(dados: DadosVazio(titulo: "Ainda não há feiras", texto: "Volte em breve para ver as próximas feiras."), acao: .recarregar) { _ in }
    }
}

#Preview("Vazio, claro") {
    amostra
}

#Preview("Vazio, escuro") {
    amostra.preferredColorScheme(.dark)
}

#Preview("Vazio, texto grande") {
    amostra.dynamicTypeSize(.accessibility3)
}
