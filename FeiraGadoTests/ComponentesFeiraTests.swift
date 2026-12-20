import Foundation
import Testing
@testable import FeiraGado

struct ComponentesFeiraTests {
    @Test func decodificaPrateleiraDoExemploDaHome() throws {
        let json = #"""
        {"id":"feiras","tipo":"prateleira_feiras","dados":{"titulo":"Feiras","itens":[
          {"feiraId":"f1","nome":"Feira do Agreste (fictícia)","cidade":"Arapiraca","uf":"AL",
           "capaUrl":"/api/v1/fotos/capas/feira-agreste.jpg","proximaData":"2026-12-21",
           "acao":{"tipo":"abrir_feira","feiraId":"f1"}}]}}
        """#
        let secao = try JSONDecoder().decode(Secao.self, from: Data(json.utf8))
        guard case .prateleiraFeiras(let dados) = secao.conteudo else {
            Issue.record("prateleira não reconhecida")
            return
        }
        #expect(dados.itens.map(\.proximaData) == ["2026-12-21"])
        #expect(dados.itens.map(\.acao) == [.abrirFeira(feiraId: "f1")])
    }

    @Test func decodificaCabecalhoDoExemploDaFeira() throws {
        let json = #"""
        {"id":"cabecalho","tipo":"cabecalho_feira","dados":{"feiraId":"f1","nome":"Feira do Agreste (fictícia)",
         "cidade":"Arapiraca","uf":"AL","endereco":"Parque de Exposições, s/n (fictício)","horario":"06:00",
         "capaUrl":"/api/v1/fotos/capas/feira-agreste.jpg","proximasDatas":[
           {"data":"2026-12-21","cancelada":false},{"data":"2026-12-28","cancelada":true}]}}
        """#
        let secao = try JSONDecoder().decode(Secao.self, from: Data(json.utf8))
        guard case .cabecalhoFeira(let dados) = secao.conteudo else {
            Issue.record("cabeçalho não reconhecido")
            return
        }
        #expect(dados.proximasDatas.map(\.cancelada) == [false, true])
    }

    @Test func capaUsaOHostDaAPI() throws {
        let base = try #require(URL(string: "http://localhost:8080/api/v1"))
        #expect(CapaFeira.url("/api/v1/fotos/capas/a.jpg", base: base)?.absoluteString == "http://localhost:8080/api/v1/fotos/capas/a.jpg")
        #expect(CapaFeira.url(nil, base: base) == nil)
        #expect(CapaFeira.url("https://evil.example/a.jpg", base: base) == nil)
        #expect(CapaFeira.url("//evil.example/a.jpg", base: base) == nil)
        #expect(CapaFeira.url("/\\evil.example/a.jpg", base: base)?.host() != "evil.example")
    }

    @Test func dataNaoMudaComOFuso() {
        #expect(TextoData.falada("2026-12-21").contains("21 de dezembro"))
    }
}
