import MapKit
import SwiftUI

/// Cadastro (feira nil) e edição dos dados da feira.
struct FeiraFormView: View {
    let api: any APIProtocol
    var feira: FeiraGestao?
    let salva: () -> Void

    @State private var formulario = FeiraFormulario()
    @State private var capa: Data?
    @State private var cidades: [Cidade]?
    @State private var erroCidades: String?
    @State private var abrindoMapa = false
    @State private var enviando = false
    @State private var erro: String?

    private static let dias = ["Segunda", "Terça", "Quarta", "Quinta", "Sexta", "Sábado", "Domingo"]

    var body: some View {
        Group {
            if let cidades {
                if cidades.isEmpty {
                    EstadoVazio(titulo: "Sem cidades", descricao: "Não há cidades disponíveis agora.")
                } else {
                    formularioView(cidades)
                }
            } else if let erroCidades {
                EstadoErro(mensagem: erroCidades) { Task { await carregar() } }
            } else {
                EstadoCarregando()
            }
        }
        .background(Cor.fundo)
        .navigationTitle(feira == nil ? "Cadastrar feira" : "Editar dados")
        .navigationBarTitleDisplayMode(.inline)
        .task {
            guard cidades == nil else { return }
            if let feira { formulario = FeiraFormulario(feira.value2) }
            await carregar()
        }
    }

    /// Mudar o dia exige a permissão de datas (nil é o cadastro, feito pelo dono). O valor atual segue no envio.
    nonisolated static func mostraDiaFixo(podeDatas: Bool?) -> Bool {
        podeDatas ?? true
    }

    private func formularioView(_ cidades: [Cidade]) -> some View {
        ScrollView {
            VStack(alignment: .leading, spacing: Espaco.grande) {
                titulo("Obrigatórios")
                CampoTexto(rotulo: "Nome da feira", texto: $formulario.nome)
                escolha("Cidade", selecao: $formulario.cidadeId) {
                    Text("Escolher").tag(Int?.none)
                    ForEach(cidades, id: \.id) { Text("\($0.nome), \($0.uf)").tag(Int?.some($0.id)) }
                }
                CampoTexto(rotulo: "Endereço", texto: $formulario.endereco)
                horario
                if feira == nil {
                    SeletorCapa(capa: $capa)
                }

                titulo("Opcionais")
                if Self.mostraDiaFixo(podeDatas: feira?.value1.permissoes.datas) {
                    escolha("Dia fixo da semana", selecao: $formulario.diaSemana) {
                        Text("Só pelo calendário").tag(Int?.none)
                        ForEach(1...7, id: \.self) { Text(Self.dias[$0 - 1]).tag(Int?.some($0)) }
                    }
                }
                ponto
                longo("Descrição", $formulario.descricao)
                longo("Como chegar", $formulario.comoChegar)
                longo("Estrutura (curral, embarque)", $formulario.estrutura)
                longo("Regras e taxas", $formulario.regrasTaxas)
                longo("Documentos exigidos", $formulario.documentos)

                if let erro {
                    MensagemDeErro(texto: erro)
                }
                Button(enviando ? "Salvando" : "Salvar", action: enviar)
                    .buttonStyle(.primario)
                    .disabled(!podeEnviar)
            }
            .padding(Espaco.grande)
        }
        .scrollDismissesKeyboard(.interactively)
        .sheet(isPresented: $abrindoMapa) {
            PontoNoMapaView(inicial: coordenada) {
                formulario.latitude = $0.latitude
                formulario.longitude = $0.longitude
            }
        }
    }

    private func titulo(_ texto: String) -> some View {
        Text(texto)
            .font(Fonte.secao)
            .foregroundStyle(Cor.texto)
            .accessibilityAddTraits(.isHeader)
    }

    private func escolha<V: Hashable>(
        _ rotulo: String,
        selecao: Binding<V>,
        @ViewBuilder opcoes: () -> some View
    ) -> some View {
        VStack(alignment: .leading, spacing: Espaco.minimo) {
            Text(rotulo)
                .font(Fonte.apoio)
                .foregroundStyle(Cor.textoSecundario)
            Picker(rotulo, selection: selecao, content: opcoes)
                .pickerStyle(.menu)
                .tint(Cor.destaque)
                .frame(maxWidth: .infinity, minHeight: Medida.toqueMinimo, alignment: .leading)
                .background(Cor.superficie, in: RoundedRectangle(cornerRadius: Raio.controle, style: .continuous))
        }
    }

    @ViewBuilder
    private var horario: some View {
        if let momento = FusoFeira.momento(formulario.horario) {
            VStack(alignment: .leading, spacing: Espaco.minimo) {
                Text("Horário de abertura")
                    .font(Fonte.apoio)
                    .foregroundStyle(Cor.textoSecundario)
                DatePicker(
                    "Horário de abertura",
                    selection: Binding(get: { momento }, set: { formulario.horario = FusoFeira.hora($0) }),
                    displayedComponents: .hourAndMinute
                )
                .labelsHidden()
                .environment(\.timeZone, FusoFeira.calendario.timeZone)
                .frame(minHeight: Medida.toqueMinimo)
            }
        } else {
            Button("Definir horário de abertura") { formulario.horario = "06:00" }
                .buttonStyle(.secundario)
        }
    }

    private var coordenada: CLLocationCoordinate2D? {
        guard let latitude = formulario.latitude, let longitude = formulario.longitude else { return nil }
        return CLLocationCoordinate2D(latitude: latitude, longitude: longitude)
    }

    @ViewBuilder
    private var ponto: some View {
        Button(coordenada == nil ? "Marcar ponto no mapa" : "Mudar ponto no mapa") { abrindoMapa = true }
            .buttonStyle(.secundario)
        if coordenada != nil {
            Button("Remover ponto do mapa", role: .destructive) {
                formulario.latitude = nil
                formulario.longitude = nil
            }
            .frame(maxWidth: .infinity, minHeight: Medida.toqueMinimo)
        }
    }

    private func longo(_ rotulo: String, _ texto: Binding<String>) -> some View {
        VStack(alignment: .leading, spacing: Espaco.minimo) {
            Text(rotulo)
                .font(Fonte.apoio)
                .foregroundStyle(Cor.textoSecundario)
                .accessibilityHidden(true)
            TextField("", text: texto, axis: .vertical)
                .lineLimit(2...8)
                .font(Fonte.corpo)
                .accessibilityLabel(rotulo)
                .padding(Espaco.medio)
                .frame(minHeight: Medida.toqueMinimo)
                .background(Cor.superficie, in: RoundedRectangle(cornerRadius: Raio.controle, style: .continuous))
                .overlay {
                    RoundedRectangle(cornerRadius: Raio.controle, style: .continuous)
                        .strokeBorder(Cor.borda, lineWidth: Medida.borda)
                        .allowsHitTesting(false)
                }
        }
    }

    private var podeEnviar: Bool {
        !enviando && formulario.dados != nil && (feira != nil || capa != nil)
    }

    private func carregar() async {
        erroCidades = nil
        do {
            cidades = try await ServicoFeiras(api: api).cidades()
        } catch {
            erroCidades = FalhaAPI.mensagem(error)
        }
    }

    private func enviar() {
        guard podeEnviar, let dados = formulario.dados else { return }
        enviando = true
        erro = nil
        Task {
            do {
                if let feira {
                    try await ServicoFeiras(api: api).editar(feira.value1.id, dados)
                } else if let capa {
                    try await ServicoFeiras(api: api).criar(dados, capa: capa)
                }
                salva()
            } catch {
                erro = FalhaAPI.mensagem(error)
            }
            enviando = false
        }
    }
}
