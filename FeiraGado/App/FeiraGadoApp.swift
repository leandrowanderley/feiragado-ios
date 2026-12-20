import SwiftUI

@main
struct FeiraGadoApp: App {
    private let api: any APIProtocol
    @State private var sessao: SessaoModelo

    init() {
        let ambiente = Ambiente.atual
        let api = ClienteAPI.novo(ambiente: ambiente)
        self.api = api
        _sessao = State(initialValue: SessaoModelo(api: api, cookies: .doSistema(url: ambiente.urlAPI)))
    }

    var body: some Scene {
        WindowGroup {
            AbasView(api: api, sessao: sessao)
                .task { await sessao.restaurar() }
        }
    }
}
