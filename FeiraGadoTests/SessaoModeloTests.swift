import Foundation
import HTTPTypes
import OpenAPIRuntime
import Testing
@testable import FeiraGado

private struct TransporteDeConta: ClientTransport {
    let status: Int
    var corpo = ""

    func send(_ request: HTTPRequest, body: HTTPBody?, baseURL: URL, operationID: String) async throws -> (HTTPResponse, HTTPBody?) {
        guard status > 0 else { throw URLError(.notConnectedToInternet) }
        var resposta = HTTPResponse(status: .init(code: status))
        if corpo.isEmpty { return (resposta, nil) }
        resposta.headerFields[.contentType] = "application/json"
        return (resposta, HTTPBody(corpo))
    }
}

private func usuario(papel: String = "usuario", dono: Bool = false) -> String {
    """
    {"id":"00000000-0000-4000-8000-000000000010","nome":"Pessoa Fictícia","email":"pessoa@exemplo.invalid","papel":"\(papel)","donoDeFeira":\(dono)}
    """
}

@MainActor
struct SessaoModeloTests {
    private let cache = CacheDeTelas(pasta: URL.temporaryDirectory.appending(path: UUID().uuidString))

    private func modelo(_ status: Int, _ corpo: String = "", temCookie: Bool = true) -> SessaoModelo {
        let api = Client(serverURL: Ambiente.atual.urlAPI, transport: TransporteDeConta(status: status, corpo: corpo))
        return SessaoModelo(api: api, cache: cache, cookies: CookiesDeSessao(existe: { temCookie }, apagar: {}))
    }

    private func guardarTela() {
        cache.guardar(Data("{}".utf8), tela: "home")
    }

    @Test(arguments: [("admin", true, "Admin"), ("usuario", true, "Dono de feira"), ("usuario", false, "Pecuarista")])
    func entraEMostraOPapel(papel: String, dono: Bool, esperado: String) async {
        let sessao = modelo(200, usuario(papel: papel, dono: dono))
        let erro = await sessao.entrar(email: "pessoa@exemplo.invalid", senha: "senha-ficticia")
        #expect(erro == nil)
        #expect(sessao.usuario?.nomeDoPapel == esperado)
    }

    @Test func senhaErradaMostraAMensagemDaAPI() async {
        let sessao = modelo(401, #"{"erro":{"codigo":"credenciais_invalidas","mensagem":"E-mail ou senha incorretos."}}"#)
        let erro = await sessao.entrar(email: "pessoa@exemplo.invalid", senha: "errada")
        #expect(erro == "E-mail ou senha incorretos.")
        #expect(sessao.usuario == nil)
    }

    @Test func restauraASessaoGuardada() async {
        let sessao = modelo(200, usuario())
        await sessao.restaurar()
        #expect(sessao.usuario?.nome == "Pessoa Fictícia")
    }

    @Test func semCookieViraVisitanteSemApagarOCache() async {
        guardarTela()
        let sessao = modelo(0, temCookie: false)
        await sessao.restaurar()
        #expect(sessao.estado == .visitante)
        #expect(cache.ler(tela: "home") != nil)
    }

    @Test func semRedeAoRestaurarMostraErro() async {
        let sessao = modelo(0)
        await sessao.restaurar()
        #expect(sessao.estado == .erro(TelaModelo.mensagemSemConexao))
    }

    @Test(arguments: [204, 0])
    func sairViraVisitanteEApagaOCache(status: Int) async {
        guardarTela()
        let sessao = modelo(status)
        await sessao.sair()
        #expect(sessao.estado == .visitante)
        #expect(cache.ler(tela: "home") == nil)
    }

    @Test func excluirContaViraVisitanteEApagaOCache() async {
        guardarTela()
        let sessao = modelo(204)
        #expect(await sessao.excluirConta() == nil)
        #expect(sessao.estado == .visitante)
        #expect(cache.ler(tela: "home") == nil)
    }

    @Test func falhaAoExcluirMantemOCache() async {
        guardarTela()
        #expect(await modelo(0).excluirConta() == TelaModelo.mensagemSemConexao)
        #expect(cache.ler(tela: "home") != nil)
    }

    @Test func excluirComSessaoVencidaAvisaQueAContaContinua() async {
        let sessao = modelo(401, #"{"erro":{"codigo":"nao_autenticado","mensagem":"Entre de novo."}}"#)
        #expect(await sessao.excluirConta() == nil)
        #expect(sessao.estado == .visitante)
        #expect(sessao.aviso == SessaoModelo.mensagemContaNaoExcluida)
    }

    @Test func criarContaEntraNaConta() async {
        let sessao = modelo(201, usuario())
        #expect(await sessao.criarConta(nome: "Pessoa Fictícia", email: "pessoa@exemplo.invalid", senha: "senha-ficticia") == nil)
        #expect(sessao.usuario?.nome == "Pessoa Fictícia")
    }

    @Test func criarContaComEmailRepetidoMostraAMensagemDaAPI() async {
        let sessao = modelo(409, #"{"erro":{"codigo":"email_em_uso","mensagem":"Este e-mail já tem conta."}}"#)
        let erro = await sessao.criarConta(nome: "Pessoa Fictícia", email: "pessoa@exemplo.invalid", senha: "senha-ficticia")
        #expect(erro == "Este e-mail já tem conta.")
        #expect(sessao.usuario == nil)
    }
}
