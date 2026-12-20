import SwiftUI

struct CabecalhoFeiraView: View {
    let dados: DadosCabecalhoFeira
    let acao: Acao?
    let executar: (Acao) -> Void

    @Environment(\.dynamicTypeSize) private var tamanho

    var body: some View {
        Cartao {
            CapaFeira(caminho: dados.capaUrl)
            Text(dados.nome)
                .font(Fonte.titulo)
                .foregroundStyle(Cor.texto)
                .fixedSize(horizontal: false, vertical: true)
                .accessibilityAddTraits(.isHeader)
            informacao("mappin.and.ellipse", "\(dados.cidade)/\(dados.uf)", falado: "Local: \(dados.cidade), \(dados.uf)")
            informacao("map", dados.endereco, falado: "Endereço: \(dados.endereco)")
            informacao("clock", "Abre às \(dados.horario)", falado: "Horário: abre às \(dados.horario)")
            Text("Próximas datas")
                .font(Fonte.secao)
                .foregroundStyle(Cor.texto)
                .padding(.top, Espaco.pequeno)
                .accessibilityAddTraits(.isHeader)
            if dados.proximasDatas.isEmpty {
                Text("Sem datas marcadas")
                    .font(Fonte.corpo)
                    .foregroundStyle(Cor.textoSecundario)
            } else {
                ForEach(dados.proximasDatas.prefix(4), id: \.data) { linha($0) }
            }
            if let acao {
                BotaoDaSecao(acao: acao, executar: executar)
            }
        }
    }

    private func informacao(_ icone: String, _ texto: String, falado: String) -> some View {
        Label {
            Text(texto)
                .fixedSize(horizontal: false, vertical: true)
        } icon: {
            Image(systemName: icone)
                .foregroundStyle(Cor.destaque)
        }
        .font(Fonte.corpo)
        .foregroundStyle(Cor.textoSecundario)
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(falado)
    }

    private func linha(_ data: DataFeira) -> some View {
        let layout = tamanho.isAccessibilitySize
            ? AnyLayout(VStackLayout(alignment: .leading, spacing: Espaco.minimo))
            : AnyLayout(HStackLayout(spacing: Espaco.pequeno))
        return layout {
            Text(TextoData.curta(data.data))
                .font(Fonte.corpo)
                .strikethrough(data.cancelada)
                .foregroundStyle(data.cancelada ? Cor.textoSecundario : Cor.texto)
            if data.cancelada {
                Text("Cancelada")
                    .font(Fonte.apoio)
                    .foregroundStyle(Cor.erro)
            }
        }
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(TextoData.falada(data.data) + (data.cancelada ? ", cancelada" : ""))
    }
}

private func amostra(datas: String) -> some View {
    let json = #"{"feiraId":"1","nome":"Feira do Agreste (fictícia)","cidade":"Arapiraca","uf":"AL","endereco":"Parque de Exposições, s/n (fictício)","horario":"06:00","proximasDatas":"# + datas + "}"
    let dados = try? JSONDecoder().decode(DadosCabecalhoFeira.self, from: Data(json.utf8))
    return AmostraComponente {
        if let dados {
            CabecalhoFeiraView(dados: dados, acao: nil) { _ in }
        }
    }
}

private let datasDeExemplo = #"[{"data":"2026-12-21","cancelada":false},{"data":"2026-12-28","cancelada":true}]"#

#Preview("Cabeçalho, claro") {
    amostra(datas: datasDeExemplo)
}

#Preview("Cabeçalho sem datas, escuro") {
    amostra(datas: "[]").preferredColorScheme(.dark)
}

#Preview("Cabeçalho, texto grande") {
    amostra(datas: datasDeExemplo).dynamicTypeSize(.accessibility3)
}
