import SwiftUI

struct AbasView: View {
    let api: any APIProtocol
    let sessao: SessaoModelo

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
        switch aba {
        case .inicio:
            // Trocar de conta recarrega a tela, que muda conforme a sessão.
            TelaView(nome: "home", api: api) { selecionada = $0 }
                .id(sessao.usuario?.id)
        case .conta:
            ContaView(sessao: sessao)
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
