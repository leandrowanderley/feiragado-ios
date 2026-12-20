import SwiftUI

/// Liga cada componente à sua view.
struct VistaDaSecao: View {
    let secao: Secao
    let executar: (Acao) -> Void

    var body: some View {
        switch secao.conteudo {
        case .buscaTopo(let dados):
            BuscaTopoView(dados: dados, acao: secao.acao, executar: executar)
        case .faixaTiposAnimal(let dados):
            FaixaTiposAnimalView(dados: dados, executar: executar)
        case .dicaSeguranca(let dados):
            DicaSegurancaView(dados: dados, acao: secao.acao, executar: executar)
        case .aviso(let dados):
            AvisoView(dados: dados, acao: secao.acao, executar: executar)
        case .blocoTexto(let dados):
            BlocoTextoView(dados: dados, acao: secao.acao, executar: executar)
        case .vazio(let dados):
            VazioView(dados: dados, acao: secao.acao, executar: executar)
        case .prateleiraFeiras(let dados):
            PrateleiraFeirasView(dados: dados, acao: secao.acao, executar: executar)
        case .cabecalhoFeira(let dados):
            CabecalhoFeiraView(dados: dados, acao: secao.acao, executar: executar)
        }
    }
}
