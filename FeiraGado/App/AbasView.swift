import SwiftUI

struct AbasView: View {
    let api: any APIProtocol
    let sessao: SessaoModelo

    @State private var selecionada = Aba.inicio
    @State private var feira: String?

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
        switch aba {
        case .inicio:
            // Trocar de conta recarrega a tela, que muda conforme a sessão.
            TelaView(nome: "home", api: api, abrirAba: { selecionada = $0 }, abrirFeira: { feira = $0 })
                .id(sessao.usuario?.id)
                .navigationDestination(item: $feira) { id in
                    TelaView(nome: "feira", feiraId: id, api: api, abrirAba: { selecionada = $0 })
                        .navigationTitle("Feira")
                        .navigationBarTitleDisplayMode(.inline)
                }
        case .conta:
            ContaView(sessao: sessao, api: api)
        case .buscar, .anunciar, .contatos:
            AvisoAbaView(aba: aba, logado: sessao.usuario != nil)
        }
    }
}

struct AvisoAbaView: View {
    let aba: Aba
    let logado: Bool

    var body: some View {
        let aviso = aba.avisoVazio(logado: logado)
        EstadoVazio(titulo: aviso.titulo, descricao: aviso.descricao, icone: aba.icone)
    }
}

#Preview {
    let api = ClienteAPI.novo()
    AbasView(api: api, sessao: SessaoModelo(api: api, cookies: .doSistema(url: Ambiente.atual.urlAPI)))
}
