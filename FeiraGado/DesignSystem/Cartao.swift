import SwiftUI

struct Cartao<Conteudo: View>: View {
    @ViewBuilder let conteudo: Conteudo

    var body: some View {
        VStack(alignment: .leading, spacing: Espaco.pequeno) {
            conteudo
        }
        .padding(Espaco.grande)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(Cor.superficie, in: RoundedRectangle(cornerRadius: Raio.cartao, style: .continuous))
    }
}

private struct AmostraCartao: View {
    var body: some View {
        ScrollView {
            Cartao {
                Text("Feira de exemplo (fictícia)")
                    .font(Fonte.secao)
                    .foregroundStyle(Cor.texto)
                Text("Cidade Modelo, segunda-feira")
                    .font(Fonte.apoio)
                    .foregroundStyle(Cor.textoSecundario)
            }
            .padding(Espaco.grande)
        }
        .background(Cor.fundo)
    }
}

#Preview("Cartão, claro") {
    AmostraCartao()
}

#Preview("Cartão, escuro") {
    AmostraCartao().preferredColorScheme(.dark)
}

#Preview("Cartão, texto grande") {
    AmostraCartao().dynamicTypeSize(.accessibility3)
}
