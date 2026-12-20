import SwiftUI

struct GestaoFeiraView: View {
    let api: any APIProtocol
    let usuario: Usuario
    let feiraId: String

    @Environment(\.dismiss) private var voltar
    @State private var feira: FeiraGestao?
    @State private var falhaAoCarregar: String?
    @State private var erro: String?
    @State private var ocupado = false
    @State private var capa: Data?
    @State private var novaData = Date.now
    @State private var editando = false
    @State private var cancelando: DataDaFeira?
    @State private var motivo = ""
    @State private var apagando: DataDaFeira?
    @State private var saindo = false

    private var servico: ServicoFeiras { ServicoFeiras(api: api) }

    var body: some View {
        Group {
            if let feira {
                conteudo(feira)
            } else if let falhaAoCarregar {
                EstadoErro(mensagem: falhaAoCarregar) { Task { await carregar() } }
            } else {
                EstadoCarregando()
            }
        }
        .background(Cor.fundo)
        .navigationTitle("Gestão da feira")
        .navigationBarTitleDisplayMode(.inline)
        .task { await carregar() }
        .navigationDestination(isPresented: $editando) {
            if let feira {
                FeiraFormView(api: api, feira: feira) { editando = false }
            }
        }
    }

    private func conteudo(_ feira: FeiraGestao) -> some View {
        let resumo = feira.value1
        return ScrollView {
            VStack(alignment: .leading, spacing: Espaco.grande) {
                CapaFeira(caminho: resumo.capaUrl)
                Text(resumo.nome)
                    .font(Fonte.titulo)
                    .foregroundStyle(Cor.texto)
                if let erro {
                    MensagemDeErro(texto: erro)
                }
                if ocupado {
                    ProgressView().frame(maxWidth: .infinity)
                }
                if resumo.permissoes.editarFeira {
                    Button("Editar dados") { editando = true }
                        .buttonStyle(.secundario)
                    SeletorCapa(capa: $capa)
                    if let capa {
                        Button("Salvar capa") {
                            executar {
                                try await servico.trocarCapa(feiraId, capa: capa)
                                self.capa = nil
                            }
                        }
                        .buttonStyle(.primario)
                    }
                }

                datas(feira)

                if resumo.papel == .dono {
                    NavigationLink("Gerentes") {
                        GerentesView(api: api, feiraId: feiraId)
                    }
                    .buttonStyle(.secundario)
                } else {
                    Button("Sair da gestão desta feira", role: .destructive) { saindo = true }
                        .frame(maxWidth: .infinity, minHeight: Medida.toqueMinimo)
                }
            }
            .padding(Espaco.grande)
            .disabled(ocupado)
        }
        .refreshable { await carregar() }
        .alert("Cancelar data", isPresented: presente($cancelando), presenting: cancelando) { data in
            TextField("Motivo", text: $motivo)
            Button("Cancelar data", role: .destructive) {
                executar { try await servico.mudarData(feiraId, data.id, cancelarPor: motivo) }
            }
            Button("Voltar", role: .cancel) {}
        } message: { data in
            Text("Informe o motivo para \(TextoData.falada(data.data)).")
        }
        .alert("Apagar data?", isPresented: presente($apagando), presenting: apagando) { data in
            Button("Apagar", role: .destructive) {
                executar { try await servico.apagarData(feiraId, data.id) }
            }
            Button("Voltar", role: .cancel) {}
        } message: { data in
            Text(TextoData.falada(data.data))
        }
        .alert("Sair da gestão?", isPresented: $saindo) {
            Button("Sair", role: .destructive) {
                Task {
                    do {
                        try await servico.removerGerente(feiraId, usuario.id)
                        voltar()
                    } catch {
                        erro = FalhaAPI.mensagem(error)
                    }
                }
            }
            Button("Voltar", role: .cancel) {}
        } message: {
            Text("Você deixa de ajudar nesta feira.")
        }
    }

    @ViewBuilder
    private func datas(_ feira: FeiraGestao) -> some View {
        let pode = feira.value1.permissoes.datas
        Text("Datas")
            .font(Fonte.secao)
            .foregroundStyle(Cor.texto)
            .accessibilityAddTraits(.isHeader)
        if feira.value3.datas.isEmpty {
            Text("Nenhuma data marcada.")
                .font(Fonte.corpo)
                .foregroundStyle(Cor.textoSecundario)
        }
        ForEach(feira.value3.datas, id: \.id) { data in
            Cartao {
                Text(TextoData.curta(data.data))
                    .font(Fonte.secao)
                    .foregroundStyle(Cor.texto)
                if data.status == .cancelada {
                    Text(["Cancelada", data.motivoCancelamento].compactMap(\.self).joined(separator: ": "))
                        .font(Fonte.apoio)
                        .foregroundStyle(Cor.erro)
                }
                if pode {
                    if data.status == .cancelada {
                        Button("Reativar") {
                            executar { try await servico.mudarData(feiraId, data.id, cancelarPor: nil) }
                        }
                        .buttonStyle(.secundario)
                    } else {
                        Button("Cancelar data") {
                            motivo = ""
                            cancelando = data
                        }
                        .buttonStyle(.secundario)
                    }
                    if data.origem == .calendario {
                        Button("Apagar", role: .destructive) { apagando = data }
                            .frame(maxWidth: .infinity, minHeight: Medida.toqueMinimo)
                    }
                }
            }
        }
        if pode {
            DatePicker("Nova data", selection: $novaData, in: Date.now..., displayedComponents: .date)
                .environment(\.timeZone, FusoFeira.calendario.timeZone)
                .environment(\.locale, Locale(identifier: "pt_BR"))
                .frame(minHeight: Medida.toqueMinimo)
            Button("Marcar data") {
                executar { try await servico.marcarData(feiraId, data: FusoFeira.data(novaData)) }
            }
            .buttonStyle(.secundario)
        }
    }

    private func presente(_ item: Binding<DataDaFeira?>) -> Binding<Bool> {
        Binding(get: { item.wrappedValue != nil }, set: { if !$0 { item.wrappedValue = nil } })
    }

    private func carregar() async {
        falhaAoCarregar = nil
        do {
            feira = try await servico.gestao(feiraId)
        } catch {
            guard !Task.isCancelled else { return }
            if feira == nil {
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
