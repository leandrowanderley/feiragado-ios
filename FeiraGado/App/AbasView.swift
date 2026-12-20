import SwiftUI

struct AbasView: View {
    let api: any APIProtocol

    @State private var selecionada = Aba.inicio

    var body: some View {
        TabView(selection: $selecionada) {
            ForEach(Aba.allCases) { aba in
                NavigationStack {
                    conteudo(aba)
                        .navigationTitle(aba.titulo)
                }
                .tabItem { Label(aba.titulo, systemImage: aba.icone) }
                .tag(aba)
            }
        }
        .tint(Cor.destaque)
    }

    @ViewBuilder
    private func conteudo(_ aba: Aba) -> some View {
        if aba == .inicio {
            TelaView(nome: "home", api: api) { selecionada = $0 }
        } else {
            AvisoAbaView(aba: aba)
        }
    }
}

struct AvisoAbaView: View {
    let aba: Aba

    var body: some View {
        EstadoVazio(titulo: aba.avisoVazio.titulo, descricao: aba.avisoVazio.descricao, icone: aba.icone)
    }
}

#Preview {
    AbasView(api: ClienteAPI.novo())
}
