import SwiftUI

struct EntrarView: View {
    let sessao: SessaoModelo
    let criarConta: () -> Void

    @State private var email = ""
    @State private var senha = ""
    @State private var enviando = false
    @State private var erro: String?

    var body: some View {
        ScrollView {
            VStack(spacing: Espaco.grande) {
                if let aviso = sessao.aviso {
                    MensagemDeErro(texto: aviso)
                }

                Text("Entre para anunciar lotes e falar com outros pecuaristas.")
                    .font(Fonte.corpo)
                    .foregroundStyle(Cor.textoSecundario)
                    .frame(maxWidth: .infinity, alignment: .leading)

                CampoTexto(rotulo: "E-mail", texto: $email)
                    .textContentType(.username)
                    .keyboardType(.emailAddress)
                    .textInputAutocapitalization(.never)
                    .autocorrectionDisabled()

                CampoTexto(rotulo: "Senha", texto: $senha, seguro: true)
                    .textContentType(.password)
                    .submitLabel(.go)
                    .onSubmit(enviar)

                if let erro {
                    MensagemDeErro(texto: erro)
                }

                Button(enviando ? "Entrando" : "Entrar", action: enviar)
                    .buttonStyle(.primario)
                    .disabled(!podeEnviar)

                Button("Criar conta", action: criarConta)
                    .buttonStyle(.secundario)
            }
            .padding(Espaco.grande)
        }
        .scrollDismissesKeyboard(.interactively)
    }

    private var podeEnviar: Bool {
        !enviando && !email.isEmpty && !senha.isEmpty
    }

    private func enviar() {
        guard podeEnviar else { return }
        enviando = true
        Task {
            erro = await sessao.entrar(email: email, senha: senha)
            enviando = false
        }
    }
}
