import SwiftUI

/// Entradas da Conta para quem cuida de feira e para o admin.
struct AcoesDeFeira: View {
    let sessao: SessaoModelo
    let api: any APIProtocol
    let usuario: Usuario

    private enum Feiras: Equatable {
        case carregando, nenhuma, algumas
        case erro(String)
    }

    @State private var feiras = Feiras.carregando
    @State private var codigo: String?
    @State private var gerando = false
    @State private var erro: String?

    var body: some View {
        VStack(spacing: Espaco.medio) {
            if usuario.donoDeFeira || feiras == .algumas {
                NavigationLink {
                    MinhasFeirasView(api: api, usuario: usuario)
                } label: {
                    Text("Minhas feiras")
                }
                .buttonStyle(.primario)
            } else if case .erro(let mensagem) = feiras {
                MensagemDeErro(texto: mensagem)
                Button("Procurar minhas feiras de novo") { Task { await carregar() } }
                    .buttonStyle(.secundario)
            } else if feiras == .carregando {
                ProgressView()
            }

            if usuario.papel == .admin {
                Button(gerando ? "Gerando" : "Gerar código de dono", action: gerar)
                    .buttonStyle(.secundario)
                    .disabled(gerando)
                if let codigo {
                    Cartao {
                        Text(codigo)
                            .font(Fonte.titulo)
                            .foregroundStyle(Cor.texto)
                            .textSelection(.enabled)
                        ShareLink(item: "Seu código de dono de feira no Feira Gado: \(codigo)") {
                            Label("Compartilhar código", systemImage: "square.and.arrow.up")
                                .frame(maxWidth: .infinity, minHeight: Medida.toqueMinimo)
                        }
                    }
                }
                if let erro {
                    MensagemDeErro(texto: erro)
                }
            }
        }
        .task { await carregar() }
    }

    private func carregar() async {
        do {
            feiras = try await ServicoFeiras(api: api).minhasFeiras().isEmpty ? .nenhuma : .algumas
        } catch {
            guard !Task.isCancelled else { return }
            feiras = .erro(FalhaAPI.mensagem(error))
        }
    }

    private func gerar() {
        gerando = true
        erro = nil
        Task {
            do {
                codigo = try await ServicoFeiras(api: api).gerarCodigo()
            } catch {
                erro = FalhaAPI.mensagem(error)
            }
            gerando = false
        }
    }
}
