import SwiftUI

struct ContaView: View {
    let sessao: SessaoModelo
    let api: any APIProtocol

    @State private var criandoConta = false
    @State private var souDono = false

    var body: some View {
        Group {
            switch sessao.estado {
            case .carregando:
                EstadoCarregando()
            case .visitante:
                EntrarView(sessao: sessao, souDono: { souDono = true }) { criandoConta = true }
            case .logado(let usuario):
                PerfilView(sessao: sessao, api: api, usuario: usuario)
            case .erro(let mensagem):
                EstadoErro(mensagem: mensagem) {
                    Task { await sessao.restaurar() }
                }
            }
        }
        .background(Cor.fundo)
        .navigationDestination(isPresented: $criandoConta) {
            CriarContaView(sessao: sessao)
        }
        .onChange(of: sessao.usuario?.id) { criandoConta = false }
        .sheet(isPresented: $souDono) {
            DonoFluxoView(sessao: sessao, api: api)
        }
    }
}

private struct PerfilView: View {
    let sessao: SessaoModelo
    let api: any APIProtocol
    let usuario: Usuario

    @State private var confirmando = false
    @State private var ocupado = false
    @State private var erro: String?

    var body: some View {
        ScrollView {
            VStack(spacing: Espaco.grande) {
                Cartao {
                    Text(usuario.nome)
                        .font(Fonte.titulo)
                        .foregroundStyle(Cor.texto)
                    Text(usuario.nomeDoPapel)
                        .font(Fonte.secao)
                        .foregroundStyle(Cor.destaque)
                    Text(usuario.email)
                        .font(Fonte.apoio)
                        .foregroundStyle(Cor.textoSecundario)
                }
                .accessibilityElement(children: .combine)

                AcoesDeFeira(sessao: sessao, api: api, usuario: usuario)

                if let erro {
                    MensagemDeErro(texto: erro)
                }

                if ocupado {
                    ProgressView()
                }

                Button("Sair") {
                    executar {
                        await sessao.sair()
                        return nil
                    }
                }
                .buttonStyle(.secundario)

                Button("Excluir conta", role: .destructive) { confirmando = true }
                    .font(Fonte.botao)
                    .foregroundStyle(Cor.erro)
                    .frame(maxWidth: .infinity, minHeight: Medida.toqueMinimo)
                    .contentShape(.rect)
            }
            .padding(Espaco.grande)
            .disabled(ocupado)
        }
        .alert("Excluir sua conta?", isPresented: $confirmando) {
            Button("Excluir conta", role: .destructive) {
                executar { await sessao.excluirConta() }
            }
            Button("Cancelar", role: .cancel) {}
        } message: {
            Text("Sua conta e seus dados serão apagados. Não dá para desfazer.")
        }
    }

    private func executar(_ operacao: @escaping () async -> String?) {
        Task {
            ocupado = true
            erro = await operacao()
            ocupado = false
        }
    }
}

struct MensagemDeErro: View {
    let texto: String

    var body: some View {
        Label(texto, systemImage: "exclamationmark.circle.fill")
            .font(Fonte.apoio)
            .foregroundStyle(Cor.erro)
            .frame(maxWidth: .infinity, alignment: .leading)
            .onAppear { AccessibilityNotification.Announcement(texto).post() }
    }
}

#Preview {
    NavigationStack {
        let api = ClienteAPI.novo()
        ContaView(sessao: SessaoModelo(api: api, cookies: .doSistema(url: Ambiente.atual.urlAPI)), api: api)
    }
}
