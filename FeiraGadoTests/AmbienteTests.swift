import Foundation
import HTTPTypes
import OpenAPIRuntime
import Testing
@testable import FeiraGado

struct AmbienteTests {
    @Test func leOEnderecoDaConfiguracao() {
        let ambiente = Ambiente(info: ["APIURL": "http://localhost:3001/api/v1", "CFBundleShortVersionString": "1.2.3"])
        #expect(ambiente.urlAPI.port == 3001)
        #expect(ambiente.versaoApp == "1.2.3")
    }

    @Test func oAppTrazOEnderecoDoEsquema() {
        #expect([3001, 8080].contains(Ambiente.atual.urlAPI.port))
        #expect(Ambiente.atual.urlAPI.path() == "/api/v1")
    }

    @Test func enviaOsCabecalhosDeVersao() async throws {
        let middleware = CabecalhosDeVersao(versaoApp: "1.0.0", versaoEsquema: 1)
        let (resposta, _) = try await middleware.intercept(
            HTTPRequest(method: .get, scheme: "http", authority: "localhost", path: "/saude"),
            body: nil,
            baseURL: Ambiente.atual.urlAPI,
            operationID: "saude"
        ) { request, _, _ in
            let app = HTTPField.Name("X-App-Versao").flatMap { request.headerFields[$0] }
            let esquema = HTTPField.Name("X-Esquema-Versao").flatMap { request.headerFields[$0] }
            return (HTTPResponse(status: app == "1.0.0" && esquema == "1" ? .ok : .badRequest), nil)
        }
        #expect(resposta.status == .ok)
    }

    @Test func temAsCincoAbasNaOrdem() {
        #expect(Aba.allCases.map(\.titulo) == ["Início", "Buscar", "Anunciar", "Contatos", "Conta"])
    }
}
