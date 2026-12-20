import SwiftUI

struct MinhasFeirasView: View {
    let api: any APIProtocol
    let usuario: Usuario

    @State private var feiras: [FeiraResumo]?
    @State private var erro: String?
    @State private var cadastrando = false

    var body: some View {
        Group {
            if let feiras {
                lista(feiras)
            } else if let erro {
                EstadoErro(mensagem: erro) { Task { await carregar() } }
            } else {
                EstadoCarregando()
            }
        }
        .background(Cor.fundo)
        .navigationTitle("Minhas feiras")
        .task { await carregar() }
        .navigationDestination(isPresented: $cadastrando) {
            FeiraFormView(api: api) { cadastrando = false }
        }
    }

    private func lista(_ feiras: [FeiraResumo]) -> some View {
        ScrollView {
            VStack(spacing: Espaco.grande) {
                if feiras.isEmpty {
                    Text("Você ainda não tem feira cadastrada.")
                        .font(Fonte.corpo)
                        .foregroundStyle(Cor.textoSecundario)
                }
                ForEach(feiras, id: \.id) { feira in
                    NavigationLink {
                        GestaoFeiraView(api: api, usuario: usuario, feiraId: feira.id)
                    } label: {
                        Cartao {
                            CapaFeira(caminho: feira.capaUrl)
                            Text(feira.nome)
                                .font(Fonte.secao)
                                .foregroundStyle(Cor.texto)
                            Text("\(feira.cidade), \(feira.uf). \(feira.papel == .dono ? "Dono" : "Gerente")")
                                .font(Fonte.apoio)
                                .foregroundStyle(Cor.textoSecundario)
                            if feira.status == .suspensa {
                                Text("Suspensa")
                                    .font(Fonte.apoio)
                                    .foregroundStyle(Cor.erro)
                            }
                        }
                        .multilineTextAlignment(.leading)
                    }
                    .buttonStyle(.plain)
                }
                if usuario.donoDeFeira {
                    Button("Cadastrar feira") { cadastrando = true }
                        .buttonStyle(.secundario)
                }
            }
            .padding(Espaco.grande)
        }
        .refreshable { await carregar() }
    }

    private func carregar() async {
        erro = nil
        do {
            feiras = try await ServicoFeiras(api: api).minhasFeiras()
        } catch {
            guard !Task.isCancelled else { return }
            erro = FalhaAPI.mensagem(error)
        }
    }
}
