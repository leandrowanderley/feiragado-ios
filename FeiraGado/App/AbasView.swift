import SwiftUI

struct AbasView: View {
    let api: any APIProtocol

    var body: some View {
        TabView {
            ForEach(Aba.allCases) { aba in
                NavigationStack {
                    conteudo(aba)
                        .navigationTitle(aba.titulo)
                }
                .tabItem { Label(aba.titulo, systemImage: aba.icone) }
            }
        }
    }

    @ViewBuilder
    private func conteudo(_ aba: Aba) -> some View {
        if aba == .inicio {
            InicioView(api: api)
        } else {
            AvisoAbaView(aba: aba)
        }
    }
}

struct AvisoAbaView: View {
    let aba: Aba

    var body: some View {
        ScrollView {
            ContentUnavailableView(
                aba.avisoVazio.titulo,
                systemImage: aba.icone,
                description: Text(aba.avisoVazio.descricao)
            )
            .containerRelativeFrame(.vertical)
        }
    }
}

#Preview {
    AbasView(api: ClienteAPI.novo())
}
