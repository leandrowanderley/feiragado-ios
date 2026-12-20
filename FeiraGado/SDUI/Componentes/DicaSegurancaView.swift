import SwiftUI

struct DicaSegurancaView: View {
    let dados: DadosTexto
    let acao: Acao?
    let executar: (Acao) -> Void

    var body: some View {
        Cartao {
            TextoComIcone(icone: "checkmark.shield", cor: Cor.destaque, titulo: dados.titulo, texto: dados.texto)
            if let acao {
                BotaoDaSecao(acao: acao, executar: executar)
            }
        }
    }
}

private var amostra: some View {
    AmostraComponente {
        DicaSegurancaView(
            dados: DadosTexto(titulo: "Negocie com segurança", texto: "Veja os animais e os documentos antes de pagar."),
            acao: nil
        ) { _ in }
    }
}

#Preview("Dica, claro") {
    amostra
}

#Preview("Dica, escuro") {
    amostra.preferredColorScheme(.dark)
}

#Preview("Dica, texto grande") {
    amostra.dynamicTypeSize(.accessibility3)
}
