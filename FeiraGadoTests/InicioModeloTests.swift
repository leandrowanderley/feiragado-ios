import Foundation
import HTTPTypes
import OpenAPIRuntime
import Testing
@testable import FeiraGado

private struct TransporteFalso: ClientTransport {
    let status: Int
    let corpo: String

    func send(_ request: HTTPRequest, body: HTTPBody?, baseURL: URL, operationID: String) async throws -> (HTTPResponse, HTTPBody?) {
        guard status > 0 else { throw URLError(.cannotConnectToHost) }
        var resposta = HTTPResponse(status: .init(code: status))
        resposta.headerFields[.contentType] = "application/json"
        return (resposta, HTTPBody(corpo))
    }
}

@MainActor
struct InicioModeloTests {
    private func estado(status: Int, corpo: String = "") async -> InicioModelo.Estado {
        let api = Client(serverURL: Ambiente.atual.urlAPI, transport: TransporteFalso(status: status, corpo: corpo))
        let modelo = InicioModelo(api: api)
        await modelo.carregar()
        return modelo.estado
    }

    @Test func servidorNoArMostraVazio() async {
        #expect(await estado(status: 200, corpo: #"{"status":"ok","banco":"ok"}"#) == .vazio)
    }

    @Test func erroDaAPIMostraAMensagemDela() async {
        let corpo = #"{"erro":{"codigo":"banco_indisponivel","mensagem":"Banco fora do ar."}}"#
        #expect(await estado(status: 503, corpo: corpo) == .erro("Banco fora do ar."))
    }

    @Test(arguments: [0, 500])
    func falhaMostraSemConexao(status: Int) async {
        #expect(await estado(status: status) == .erro(InicioModelo.mensagemSemConexao))
    }
}
