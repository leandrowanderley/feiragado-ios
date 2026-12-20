import SwiftUI

struct BuscaTopoView: View {
    let dados: DadosBuscaTopo
    let acao: Acao?
    let executar: (Acao) -> Void

    var body: some View {
        Button {
            if let acao { executar(acao) }
        } label: {
            HStack(spacing: Espaco.pequeno) {
                Image(systemName: "magnifyingglass")
                    .accessibilityHidden(true)
                Text(dados.placeholder)
                    .multilineTextAlignment(.leading)
                    .fixedSize(horizontal: false, vertical: true)
                    .frame(maxWidth: .infinity, alignment: .leading)
            }
            .font(Fonte.corpo)
            .foregroundStyle(Cor.textoSecundario)
            .padding(.horizontal, Espaco.grande)
            .padding(.vertical, Espaco.medio)
            .frame(minHeight: Medida.toqueMinimo)
            .background(Cor.superficie, in: forma)
            .overlay { forma.strokeBorder(Cor.borda, lineWidth: Medida.borda) }
            .contentShape(forma)
        }
        .buttonStyle(.plain)
        .accessibilityLabel(dados.placeholder)
        .accessibilityAddTraits(.isSearchField)
    }

    private var forma: RoundedRectangle {
        RoundedRectangle(cornerRadius: Raio.controle, style: .continuous)
    }
}

private var amostra: some View {
    AmostraComponente {
        BuscaTopoView(dados: DadosBuscaTopo(placeholder: "Buscar boi, cidade, feira"), acao: .recarregar) { _ in }
    }
}

#Preview("Busca, claro") {
    amostra
}

#Preview("Busca, escuro") {
    amostra.preferredColorScheme(.dark)
}

#Preview("Busca, texto grande") {
    amostra.dynamicTypeSize(.accessibility3)
}
