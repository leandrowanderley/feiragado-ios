import SwiftUI

struct CriarContaView: View {
    let sessao: SessaoModelo

    @State private var nome = ""
    @State private var email = ""
    @State private var senha = ""
    @State private var enviando = false
    @State private var erro: String?

    var body: some View {
        ScrollView {
            VStack(spacing: Espaco.grande) {
                CampoTexto(rotulo: "Nome", texto: $nome)
                    .textContentType(.name)
                    .textInputAutocapitalization(.words)

                CampoTexto(rotulo: "E-mail", texto: $email)
                    .textContentType(.username)
                    .keyboardType(.emailAddress)
                    .textInputAutocapitalization(.never)
                    .autocorrectionDisabled()

                CampoTexto(rotulo: "Senha (8 caracteres ou mais)", texto: $senha, seguro: true)
                    .textContentType(.newPassword)
                    .submitLabel(.go)
                    .onSubmit(enviar)

                if let erro {
                    MensagemDeErro(texto: erro)
                }

                Button(enviando ? "Criando" : "Criar conta", action: enviar)
                    .buttonStyle(.primario)
                    .disabled(!podeEnviar)
            }
            .padding(Espaco.grande)
        }
        .scrollDismissesKeyboard(.interactively)
        .background(Cor.fundo)
        .navigationTitle("Criar conta")
    }

    private var podeEnviar: Bool {
        !enviando && !nome.isEmpty && !email.isEmpty && !senha.isEmpty
    }

    private func enviar() {
        guard podeEnviar else { return }
        enviando = true
        Task {
            erro = await sessao.criarConta(nome: nome, email: email, senha: senha)
            enviando = false
        }
    }
}
