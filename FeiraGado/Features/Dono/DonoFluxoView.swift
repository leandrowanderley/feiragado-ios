import SwiftUI

/// Código, conta e cadastro da feira, nessa ordem.
struct DonoFluxoView: View {
    let sessao: SessaoModelo
    let api: any APIProtocol

    private enum Passo {
        case codigo, conta, cadastro
    }

    @Environment(\.dismiss) private var fechar
    @State private var passo = Passo.codigo
    @State private var codigo = ""
    @State private var criandoConta = false
    @State private var enviando = false
    @State private var erro: String?

    var body: some View {
        NavigationStack {
            Group {
                switch passo {
                case .codigo: passoCodigo
                case .conta: passoConta
                case .cadastro: FeiraFormView(api: api) { fechar() }
                }
            }
            .background(Cor.fundo)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Fechar") { fechar() }
                }
            }
            .navigationDestination(isPresented: $criandoConta) {
                CriarContaView(sessao: sessao)
            }
        }
        .interactiveDismissDisabled(passo == .cadastro)
        .onChange(of: sessao.usuario?.id) { _, id in
            guard id != nil, passo == .conta else { return }
            criandoConta = false
            Task { await resgatar() }
        }
    }

    private var passoCodigo: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: Espaco.grande) {
                Text("Digite o código de dono que você recebeu da nossa equipe.")
                    .font(Fonte.corpo)
                    .foregroundStyle(Cor.textoSecundario)
                CampoTexto(rotulo: "Código", texto: $codigo, exemplo: "XXXX-XXXX-XXXX")
                    .textInputAutocapitalization(.characters)
                    .autocorrectionDisabled()
                if let erro {
                    MensagemDeErro(texto: erro)
                }
                Button(enviando ? "Conferindo" : "Continuar") { Task { await validar() } }
                    .buttonStyle(.primario)
                    .disabled(enviando || codigo.isEmpty)
            }
            .padding(Espaco.grande)
        }
        .navigationTitle("Sou dono de feira")
        .navigationBarTitleDisplayMode(.inline)
    }

    @ViewBuilder
    private var passoConta: some View {
        if sessao.usuario == nil {
            EntrarView(sessao: sessao) { criandoConta = true }
                .navigationTitle("Entre ou crie a conta")
                .navigationBarTitleDisplayMode(.inline)
        } else if let erro {
            EstadoErro(mensagem: erro) { Task { await resgatar() } }
        } else {
            EstadoCarregando()
        }
    }

    private func validar() async {
        enviando = true
        erro = nil
        do {
            try await ServicoFeiras(api: api).validarCodigo(codigo)
            passo = .conta
            if sessao.usuario != nil { await resgatar() }
        } catch {
            erro = FalhaAPI.mensagem(error)
        }
        enviando = false
    }

    private func resgatar() async {
        erro = nil
        erro = await sessao.resgatarCodigo(codigo)
        if erro == nil { passo = .cadastro }
    }
}
