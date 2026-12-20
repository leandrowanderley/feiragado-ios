import SwiftUI

struct FaixaTiposAnimalView: View {
    let dados: DadosFaixaTiposAnimal
    let executar: (Acao) -> Void

    @Environment(\.dynamicTypeSize) private var tamanho

    var body: some View {
        if tamanho.isAccessibilitySize {
            VStack(spacing: Espaco.pequeno) {
                ForEach(dados.itens) { botao($0) }
            }
        } else {
            ScrollView(.horizontal) {
                HStack(alignment: .top, spacing: Espaco.pequeno) {
                    ForEach(dados.itens) { botao($0) }
                }
            }
            .scrollIndicators(.hidden)
            .scrollBounceBehavior(.basedOnSize, axes: .horizontal)
        }
    }

    private func botao(_ item: ItemTipoAnimal) -> some View {
        Button {
            if let acao = item.acao { executar(acao) }
        } label: {
            VStack(spacing: Espaco.minimo) {
                Image(systemName: "pawprint.fill")
                    .font(Fonte.titulo)
                    .foregroundStyle(Cor.destaque)
                    .accessibilityHidden(true)
                Text(item.nome)
                    .font(Fonte.apoio)
                    .foregroundStyle(Cor.texto)
                    .multilineTextAlignment(.center)
            }
            .padding(Espaco.medio)
            .frame(minWidth: Medida.itemFaixa, maxWidth: tamanho.isAccessibilitySize ? .infinity : nil)
            .frame(minHeight: Medida.toqueMinimo)
            .background(Cor.superficie, in: forma)
            .contentShape(forma)
        }
        .buttonStyle(.plain)
        .accessibilityLabel("Buscar \(item.nome)")
    }

    private var forma: RoundedRectangle {
        RoundedRectangle(cornerRadius: Raio.controle, style: .continuous)
    }
}

private var amostra: some View {
    let json = #"{"itens":[{"slug":"bovino","nome":"Bovino"},{"slug":"equino","nome":"Equino"},{"slug":"caprino","nome":"Caprino"}]}"#
    let dados = try? JSONDecoder().decode(DadosFaixaTiposAnimal.self, from: Data(json.utf8))
    return AmostraComponente {
        if let dados {
            FaixaTiposAnimalView(dados: dados) { _ in }
        }
    }
}

#Preview("Tipos, claro") {
    amostra
}

#Preview("Tipos, escuro") {
    amostra.preferredColorScheme(.dark)
}

#Preview("Tipos, texto grande") {
    amostra.dynamicTypeSize(.accessibility3)
}
