import Foundation
import HTTPTypes
import OpenAPIRuntime
import Testing
@testable import FeiraGado

private final class Marcador {}

private struct TransporteFalso: ClientTransport {
    let status: Int
    var corpo = ""

    func send(_ request: HTTPRequest, body: HTTPBody?, baseURL: URL, operationID: String) async throws -> (HTTPResponse, HTTPBody?) {
        guard status > 0 else { throw URLError(.notConnectedToInternet) }
        let app = HTTPField.Name("X-App-Versao").flatMap { request.headerFields[$0] }
        let esquema = HTTPField.Name("X-Esquema-Versao").flatMap { request.headerFields[$0] }
        var resposta = HTTPResponse(status: .init(code: app != nil && esquema == "1" ? status : 418))
        resposta.headerFields[.contentType] = "application/json"
        return (resposta, HTTPBody(corpo))
    }
}

private let exemplo = #"""
{"versaoEsquema":1,"tela":{"id":"home","titulo":"Início","secoes":[
  {"id":"novo","tipo":"componente_do_futuro","dados":{"x":1}},
  {"id":"dica","tipo":"dica_seguranca","dados":{"titulo":"Fictícia","texto":"Texto"},"acao":{"tipo":"acao_do_futuro"}},
  {"id":"zap","tipo":"aviso","dados":{"texto":"Fictício","estilo":"info"},
   "acao":{"tipo":"abrir_whatsapp","loteId":"l1","numero":"5511900000000"}}
]}}
"""#

@MainActor
struct MotorSDUITests {
    private let cache = CacheDeTelas(pasta: URL.temporaryDirectory.appending(path: UUID().uuidString))

    private func modelo(_ status: Int, _ corpo: String = "") -> TelaModelo {
        let api = Client(
            serverURL: Ambiente.atual.urlAPI,
            transport: TransporteFalso(status: status, corpo: corpo),
            middlewares: [CabecalhosDeVersao(versaoApp: "1.0.0", versaoEsquema: 1), LimpezaDeSessao(cache: cache)]
        )
        return TelaModelo(nome: "home", api: api, cache: cache)
    }

    private func secoes(_ modelo: TelaModelo) -> [Secao] {
        guard case .conteudo(let tela) = modelo.estado else { return [] }
        return tela.secoes
    }

    @Test func ignoraComponenteEAcaoDesconhecidos() async {
        let modelo = modelo(200, exemplo)
        await modelo.carregar()
        #expect(secoes(modelo).map(\.id) == ["dica", "zap"])
        #expect(secoes(modelo).first?.acao == nil)
    }

    @Test func reconheceTodoOExemploDaHome() throws {
        let url = try #require(Bundle(for: Marcador.self).url(forResource: "home", withExtension: "json"))
        let tela = try Tela.decodificar(Data(contentsOf: url))
        #expect(tela.secoes.map(\.id) == ["busca", "tipos", "dica", "sem-feiras"])
        #expect(tela.secoes.map(\.acao) == [.abrirBusca(parametros: [:]), nil, nil, .recarregar])
        guard case .faixaTiposAnimal(let faixa) = tela.secoes[1].conteudo else {
            Issue.record("faixa não reconhecida")
            return
        }
        #expect(faixa.itens.map(\.acao) == [.abrirBusca(parametros: ["tipoAnimal": "bovino"])])
    }

    @Test func semRedeMostraOCacheSemTelefone() async throws {
        await modelo(200, exemplo).carregar()
        let gravado = String(decoding: try #require(cache.ler(tela: "home")), as: UTF8.self)
        #expect(!gravado.contains("5511900000000"))

        let offline = modelo(0)
        await offline.carregar()
        #expect(secoes(offline).map(\.id) == ["dica", "zap"])
        #expect(secoes(offline).last?.acao == nil)
    }

    @Test func semRedeESemCacheMostraErro() async {
        let modelo = modelo(0)
        await modelo.carregar()
        #expect(modelo.estado == .erro(TelaModelo.mensagemSemConexao))
    }

    @Test func sessaoInvalidaApagaOCache() async {
        await modelo(200, exemplo).carregar()
        await modelo(401).carregar()
        #expect(cache.ler(tela: "home") == nil)
    }

    @Test func acoesTemEfeitoFechado() {
        #expect(Acao.recarregar.efeito == .recarregar)
        #expect(Acao.entrar.efeito == .abrirAba(.conta))
        #expect(Acao.abrirLote(loteId: "l1").efeito == .nenhum)
        #expect(
            Acao.abrirWhatsApp(loteId: "l1", numero: "5511900000000", mensagem: "Olá").efeito
                == .abrirURL(URL(string: "https://wa.me/5511900000000?text=Ol%C3%A1")!)
        )
    }

    @Test func vazioSemTextoEValido() throws {
        let json = #"{"id":"v","tipo":"vazio","dados":{"titulo":"Nada por aqui"}}"#
        let secao = try JSONDecoder().decode(Secao.self, from: Data(json.utf8))
        #expect(secao.conteudo == .vazio(DadosVazio(titulo: "Nada por aqui", texto: nil)))
    }

    @Test func maisNaMensagemDoWhatsAppEPreservado() {
        #expect(
            Acao.abrirWhatsApp(loteId: "l1", numero: "5511900000000", mensagem: "2+2").efeito
                == .abrirURL(URL(string: "https://wa.me/5511900000000?text=2%2B2")!)
        )
    }
}
