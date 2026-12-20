import Foundation
import HTTPTypes
import OpenAPIRuntime
import Testing
import UIKit
@testable import FeiraGado

private struct Transporte: ClientTransport {
    let status: Int
    let corpo: String

    func send(_ request: HTTPRequest, body: HTTPBody?, baseURL: URL, operationID: String) async throws -> (HTTPResponse, HTTPBody?) {
        var resposta = HTTPResponse(status: .init(code: status))
        if corpo.isEmpty { return (resposta, nil) }
        resposta.headerFields[.contentType] = "application/json"
        return (resposta, HTTPBody(corpo))
    }
}

struct GestaoFeiraTests {
    @Test func codigoInvalidoTrazAMensagemDoServidor() async {
        let corpo = #"{"erro":{"codigo":"codigo_invalido","mensagem":"Código inválido."}}"#
        let api = Client(serverURL: Ambiente.atual.urlAPI, transport: Transporte(status: 404, corpo: corpo))
        await #expect(throws: FalhaAPI(mensagem: "Código inválido.")) {
            try await ServicoFeiras(api: api).validarCodigo("AAAA-AAAA-AAAA")
        }
    }

    @Test func formularioSoFicaProntoComOsObrigatorios() {
        var formulario = FeiraFormulario()
        formulario.nome = " Feira fictícia "
        formulario.endereco = "Rua de exemplo"
        formulario.horario = "06:30"
        #expect(formulario.dados == nil)
        formulario.cidadeId = 2704302
        #expect(formulario.dados?.nome == "Feira fictícia")
        #expect(formulario.dados?.descricao == nil)
    }

    @Test func diaFixoSoApareceComPermissaoDeDatas() {
        #expect(FeiraFormView.mostraDiaFixo(podeDatas: nil))
        #expect(FeiraFormView.mostraDiaFixo(podeDatas: true))
        #expect(!FeiraFormView.mostraDiaFixo(podeDatas: false))
        var formulario = FeiraFormulario()
        formulario.nome = "Feira fictícia"
        formulario.endereco = "Rua de exemplo"
        formulario.horario = "06:30"
        formulario.cidadeId = 2704302
        formulario.diaSemana = 3
        #expect(formulario.dados?.diaSemana == 3)
    }

    @Test func horaEDataNoFusoDaFeira() throws {
        let momento = try #require(FusoFeira.momento("23:30"))
        #expect(FusoFeira.hora(momento) == "23:30")
        #expect(FusoFeira.data(momento) == "2000-06-01")
    }

    @Test func capaViraJpegDentroDoLimite() throws {
        let formato = UIGraphicsImageRendererFormat()
        formato.scale = 1
        let png = UIGraphicsImageRenderer(size: CGSize(width: 3000, height: 2000), format: formato).pngData { contexto in
            for x in stride(from: 0, to: 3000, by: 10) {
                UIColor(hue: CGFloat(x % 97) / 97, saturation: 1, brightness: 1, alpha: 1).setFill()
                contexto.fill(CGRect(x: x, y: 0, width: 10, height: 2000))
            }
        }
        let jpeg = try #require(Foto.jpeg(png, limite: 60_000))
        #expect(jpeg.count <= 60_000)
        #expect(jpeg.starts(with: [0xFF, 0xD8]))
    }

    @Test func abrirFeiraTemDestino() {
        #expect(Acao.abrirFeira(feiraId: "f1").efeito == .abrirFeira("f1"))
    }
}
