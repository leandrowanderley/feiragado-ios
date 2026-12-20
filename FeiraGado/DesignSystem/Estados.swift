import SwiftUI

struct EstadoCarregando: View {
    var mensagem = "Carregando"

    var body: some View {
        ProgressView {
            Text(mensagem)
                .font(Fonte.apoio)
                .foregroundStyle(Cor.textoSecundario)
        }
        .controlSize(.large)
        .padding(Espaco.grande)
        .frame(maxWidth: .infinity, maxHeight: .infinity)
    }
}

struct EstadoVazio: View {
    let titulo: String
    let descricao: String
    var icone = "tray"

    var body: some View {
        RolagemCentralizada {
            ContentUnavailableView {
                Label(titulo, systemImage: icone)
            } description: {
                Text(descricao)
                    .foregroundStyle(Cor.textoSecundario)
            }
        }
    }
}

struct EstadoErro: View {
    var titulo = "Algo deu errado"
    let mensagem: String
    var icone = "exclamationmark.triangle"
    let tentarNovamente: () -> Void

    var body: some View {
        RolagemCentralizada {
            ContentUnavailableView {
                Label(titulo, systemImage: icone)
            } description: {
                Text(mensagem)
                    .foregroundStyle(Cor.textoSecundario)
            } actions: {
                Button("Tentar de novo", action: tentarNovamente)
                    .buttonStyle(.primario)
                    .padding(.horizontal, Espaco.enorme)
            }
        }
    }
}

private struct RolagemCentralizada<Conteudo: View>: View {
    @ViewBuilder let conteudo: Conteudo

    var body: some View {
        GeometryReader { area in
            ScrollView {
                conteudo
                    .frame(maxWidth: .infinity, minHeight: area.size.height)
            }
            .scrollBounceBehavior(.basedOnSize)
        }
    }
}

#Preview("Carregando, claro") {
    EstadoCarregando().background(Cor.fundo)
}

#Preview("Carregando, escuro") {
    EstadoCarregando().background(Cor.fundo).preferredColorScheme(.dark)
}

#Preview("Carregando, texto grande") {
    EstadoCarregando().background(Cor.fundo).dynamicTypeSize(.accessibility3)
}

#Preview("Vazio, claro") {
    EstadoVazio(titulo: "Nenhum lote ainda", descricao: "Os lotes da próxima feira aparecem aqui.")
}

#Preview("Vazio, escuro") {
    EstadoVazio(titulo: "Nenhum lote ainda", descricao: "Os lotes da próxima feira aparecem aqui.")
        .preferredColorScheme(.dark)
}

#Preview("Vazio, texto grande") {
    EstadoVazio(titulo: "Nenhum lote ainda", descricao: "Os lotes da próxima feira aparecem aqui.")
        .dynamicTypeSize(.accessibility3)
}

#Preview("Erro, claro") {
    EstadoErro(mensagem: "Verifique a conexão e tente de novo.") {}
}

#Preview("Erro, escuro") {
    EstadoErro(mensagem: "Verifique a conexão e tente de novo.") {}
        .preferredColorScheme(.dark)
}

#Preview("Erro, texto grande") {
    EstadoErro(mensagem: "Verifique a conexão e tente de novo.") {}
        .dynamicTypeSize(.accessibility3)
}
