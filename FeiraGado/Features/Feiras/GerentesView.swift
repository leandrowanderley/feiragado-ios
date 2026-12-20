import SwiftUI

struct GerentesView: View {
    let api: any APIProtocol
    let feiraId: String

    @State private var gerentes: [Gerente]?
    @State private var falhaAoCarregar: String?
    @State private var erro: String?
    @State private var email = ""
    @State private var ocupado = false
    @State private var removendo: Gerente?

    private var servico: ServicoFeiras { ServicoFeiras(api: api) }

    private static let permissoes: [(String, WritableKeyPath<Permissoes, Bool>)] = [
        ("Editar dados da feira", \.editarFeira),
        ("Cancelar e reativar datas", \.datas),
        ("Convidar e aprovar pecuaristas", \.convidar),
        ("Remover pecuaristas", \.remover),
        ("Ver todos os lotes", \.verLotes),
        ("Tirar lote com motivo", \.bloquearLotes)
    ]

    var body: some View {
        Group {
            if let gerentes {
                conteudo(gerentes)
            } else if let falhaAoCarregar {
                EstadoErro(mensagem: falhaAoCarregar) { Task { await carregar() } }
            } else {
                EstadoCarregando()
            }
        }
        .background(Cor.fundo)
        .navigationTitle("Gerentes")
        .task { await carregar() }
    }

    private func conteudo(_ gerentes: [Gerente]) -> some View {
        ScrollView {
            VStack(alignment: .leading, spacing: Espaco.grande) {
                CampoTexto(rotulo: "E-mail do novo gerente", texto: $email)
                    .keyboardType(.emailAddress)
                    .textInputAutocapitalization(.never)
                    .autocorrectionDisabled()
                Button("Adicionar gerente") {
                    executar {
                        try await servico.adicionarGerente(feiraId, email: email.trimmingCharacters(in: .whitespaces))
                        email = ""
                    }
                }
                .buttonStyle(.primario)
                .disabled(email.isEmpty)

                if let erro {
                    MensagemDeErro(texto: erro)
                }
                if ocupado {
                    ProgressView().frame(maxWidth: .infinity)
                }
                if gerentes.isEmpty {
                    Text("Nenhum gerente nesta feira.")
                        .font(Fonte.corpo)
                        .foregroundStyle(Cor.textoSecundario)
                }
                ForEach(gerentes, id: \.usuarioId) { gerente in
                    Cartao {
                        Text(gerente.nome)
                            .font(Fonte.secao)
                            .foregroundStyle(Cor.texto)
                        ForEach(Self.permissoes, id: \.0) { nome, chave in
                            Toggle(nome, isOn: Binding(
                                get: { gerente.permissoes[keyPath: chave] },
                                set: { ligada in
                                    var novas = gerente.permissoes
                                    novas[keyPath: chave] = ligada
                                    executar { try await servico.configurarGerente(feiraId, gerente.usuarioId, novas) }
                                }
                            ))
                            .font(Fonte.corpo)
                            .tint(Cor.destaque)
                            .frame(minHeight: Medida.toqueMinimo)
                        }
                        Button("Remover gerente", role: .destructive) { removendo = gerente }
                            .frame(maxWidth: .infinity, minHeight: Medida.toqueMinimo)
                    }
                }
            }
            .padding(Espaco.grande)
            .disabled(ocupado)
        }
        .alert(
            "Remover gerente?",
            isPresented: Binding(get: { removendo != nil }, set: { if !$0 { removendo = nil } }),
            presenting: removendo
        ) { gerente in
            Button("Remover", role: .destructive) {
                executar { try await servico.removerGerente(feiraId, gerente.usuarioId) }
            }
            Button("Voltar", role: .cancel) {}
        } message: { gerente in
            Text("\(gerente.nome) deixa de ajudar nesta feira.")
        }
    }

    private func carregar() async {
        falhaAoCarregar = nil
        do {
            gerentes = try await servico.gerentes(feiraId)
        } catch {
            guard !Task.isCancelled else { return }
            if gerentes == nil {
                falhaAoCarregar = FalhaAPI.mensagem(error)
            } else {
                erro = FalhaAPI.mensagem(error)
            }
        }
    }

    private func executar(_ operacao: @escaping () async throws -> Void) {
        Task {
            ocupado = true
            erro = nil
            do {
                try await operacao()
                await carregar()
            } catch {
                erro = FalhaAPI.mensagem(error)
            }
            ocupado = false
        }
    }
}
