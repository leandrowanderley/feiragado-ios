import SwiftUI

struct PrateleiraFeirasView: View {
    let dados: DadosPrateleiraFeiras
    let acao: Acao?
    let executar: (Acao) -> Void

    @Environment(\.dynamicTypeSize) private var tamanho

    var body: some View {
        VStack(alignment: .leading, spacing: Espaco.pequeno) {
            Text(dados.titulo)
                .font(Fonte.titulo)
                .foregroundStyle(Cor.texto)
                .accessibilityAddTraits(.isHeader)
            if tamanho.isAccessibilitySize {
                VStack(spacing: Espaco.medio) {
                    ForEach(dados.itens) { cartao($0) }
                }
            } else {
                ScrollView(.horizontal) {
                    HStack(alignment: .top, spacing: Espaco.medio) {
                        ForEach(dados.itens) { cartao($0).frame(width: Medida.cartaoFeira) }
                    }
                }
                .scrollIndicators(.hidden)
                .scrollBounceBehavior(.basedOnSize, axes: .horizontal)
            }
            if let acao {
                BotaoDaSecao(acao: acao, executar: executar)
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }

    private func cartao(_ item: ItemFeira) -> some View {
        Button {
            if let acao = item.acao { executar(acao) }
        } label: {
            Cartao {
                CapaFeira(caminho: item.capaUrl)
                Group {
                    Text(item.nome)
                        .font(Fonte.secao)
                        .foregroundStyle(Cor.texto)
                    Text("\(item.cidade)/\(item.uf)")
                        .font(Fonte.apoio)
                        .foregroundStyle(Cor.textoSecundario)
                    Text(item.proximaData.map { "Próxima: \(TextoData.curta($0))" } ?? "Sem datas marcadas")
                        .font(Fonte.apoio)
                        .foregroundStyle(Cor.destaque)
                }
                .multilineTextAlignment(.leading)
                .fixedSize(horizontal: false, vertical: true)
            }
            .contentShape(RoundedRectangle(cornerRadius: Raio.cartao, style: .continuous))
        }
        .buttonStyle(.plain)
        .accessibilityLabel(rotulo(item))
    }

    private func rotulo(_ item: ItemFeira) -> String {
        let data = item.proximaData.map { "próxima data \(TextoData.falada($0))" } ?? "sem datas marcadas"
        return "\(item.nome), \(item.cidade), \(item.uf), \(data)"
    }
}

private var amostra: some View {
    let json = #"{"titulo":"Feiras","itens":[{"feiraId":"1","nome":"Feira do Agreste (fictícia)","cidade":"Arapiraca","uf":"AL","proximaData":"2026-12-21","acao":{"tipo":"abrir_feira","feiraId":"1"}},{"feiraId":"2","nome":"Feira do Sertão (fictícia)","cidade":"Cidade Modelo","uf":"PE","acao":{"tipo":"abrir_feira","feiraId":"2"}}]}"#
    let dados = try? JSONDecoder().decode(DadosPrateleiraFeiras.self, from: Data(json.utf8))
    return AmostraComponente {
        if let dados {
            PrateleiraFeirasView(dados: dados, acao: nil) { _ in }
        }
    }
}

#Preview("Prateleira, claro") {
    amostra
}

#Preview("Prateleira, escuro") {
    amostra.preferredColorScheme(.dark)
}

#Preview("Prateleira, texto grande") {
    amostra.dynamicTypeSize(.accessibility3)
}
