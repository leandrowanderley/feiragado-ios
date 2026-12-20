import Foundation
import OpenAPIRuntime

typealias FeiraResumo = Components.Schemas.FeiraResumo
typealias FeiraGestao = Components.Schemas.FeiraGestao
typealias FeiraDados = Components.Schemas.FeiraDados
typealias DataDaFeira = Components.Schemas.DataFeira
typealias Gerente = Components.Schemas.Gerente
typealias Permissoes = Components.Schemas.Permissoes
typealias Cidade = Components.Schemas.Cidade

struct FalhaAPI: Error, Equatable {
    let mensagem: String

    static let inesperada = FalhaAPI(mensagem: "O servidor não respondeu como esperado. Tente de novo.")

    static func mensagem(_ erro: any Error) -> String {
        (erro as? FalhaAPI)?.mensagem ?? "Não foi possível falar com o servidor. Verifique a conexão e tente de novo."
    }
}

struct ServicoFeiras: Sendable {
    let api: any APIProtocol

    func validarCodigo(_ codigo: String) async throws {
        switch try await api.validarCodigoDono(body: .json(.init(codigo: codigo))) {
        case .noContent: return
        case .badRequest(let r): throw try falha(r.body.json)
        case .notFound(let r): throw try falha(r.body.json)
        case .tooManyRequests(let r): throw try falha(r.body.json)
        case .undocumented: throw FalhaAPI.inesperada
        }
    }

    func gerarCodigo() async throws -> String {
        switch try await api.gerarCodigoDono(body: .json(.init())) {
        case .created(let r): return try r.body.json.codigo
        case .badRequest(let r): throw try falha(r.body.json)
        case .unauthorized(let r): throw try falha(r.body.json)
        case .forbidden(let r): throw try falha(r.body.json)
        case .undocumented: throw FalhaAPI.inesperada
        }
    }

    func cidades() async throws -> [Cidade] {
        switch try await api.listarCidades() {
        case .ok(let r): return try r.body.json.itens
        case .badRequest(let r): throw try falha(r.body.json)
        case .undocumented: throw FalhaAPI.inesperada
        }
    }

    func minhasFeiras() async throws -> [FeiraResumo] {
        switch try await api.listarMinhasFeiras() {
        case .ok(let r): return try r.body.json.itens
        case .unauthorized(let r): throw try falha(r.body.json)
        case .undocumented: throw FalhaAPI.inesperada
        }
    }

    func gestao(_ feiraId: String) async throws -> FeiraGestao {
        switch try await api.obterGestaoFeira(path: .init(feiraId: feiraId)) {
        case .ok(let r): return try r.body.json
        case .unauthorized(let r): throw try falha(r.body.json)
        case .notFound(let r): throw try falha(r.body.json)
        case .undocumented: throw FalhaAPI.inesperada
        }
    }

    func criar(_ dados: FeiraDados, capa: Data) async throws {
        let corpo: MultipartBody<Operations.CriarFeira.Input.Body.MultipartFormPayload> = [
            .dados(.init(payload: .init(body: dados))),
            .capa(.init(payload: .init(body: HTTPBody(capa))))
        ]
        switch try await api.criarFeira(body: .multipartForm(corpo)) {
        case .created: return
        case .badRequest(let r): throw try falha(r.body.json)
        case .unauthorized(let r): throw try falha(r.body.json)
        case .forbidden(let r): throw try falha(r.body.json)
        case .contentTooLarge(let r): throw try falha(r.body.json)
        case .undocumented: throw FalhaAPI.inesperada
        }
    }

    func editar(_ feiraId: String, _ dados: FeiraDados) async throws {
        switch try await api.editarFeira(path: .init(feiraId: feiraId), body: .json(dados)) {
        case .ok: return
        case .badRequest(let r): throw try falha(r.body.json)
        case .unauthorized(let r): throw try falha(r.body.json)
        case .forbidden(let r): throw try falha(r.body.json)
        case .notFound(let r): throw try falha(r.body.json)
        case .undocumented: throw FalhaAPI.inesperada
        }
    }

    func trocarCapa(_ feiraId: String, capa: Data) async throws {
        let corpo: MultipartBody<Operations.TrocarCapa.Input.Body.MultipartFormPayload> = [
            .capa(.init(payload: .init(body: HTTPBody(capa))))
        ]
        switch try await api.trocarCapa(path: .init(feiraId: feiraId), body: .multipartForm(corpo)) {
        case .ok: return
        case .badRequest(let r): throw try falha(r.body.json)
        case .unauthorized(let r): throw try falha(r.body.json)
        case .forbidden(let r): throw try falha(r.body.json)
        case .notFound(let r): throw try falha(r.body.json)
        case .contentTooLarge(let r): throw try falha(r.body.json)
        case .undocumented: throw FalhaAPI.inesperada
        }
    }

    func marcarData(_ feiraId: String, data: String) async throws {
        switch try await api.marcarData(path: .init(feiraId: feiraId), body: .json(.init(data: data))) {
        case .created: return
        case .badRequest(let r): throw try falha(r.body.json)
        case .unauthorized(let r): throw try falha(r.body.json)
        case .forbidden(let r): throw try falha(r.body.json)
        case .notFound(let r): throw try falha(r.body.json)
        case .conflict(let r): throw try falha(r.body.json)
        case .undocumented: throw FalhaAPI.inesperada
        }
    }

    /// Motivo nil reativa a data.
    func mudarData(_ feiraId: String, _ dataId: String, cancelarPor motivo: String?) async throws {
        let corpo = Operations.MudarSituacaoData.Input.Body.JsonPayload(
            status: motivo == nil ? .agendada : .cancelada,
            motivo: motivo.flatMap { $0.isEmpty ? nil : $0 }
        )
        switch try await api.mudarSituacaoData(path: .init(feiraId: feiraId, dataId: dataId), body: .json(corpo)) {
        case .ok: return
        case .badRequest(let r): throw try falha(r.body.json)
        case .unauthorized(let r): throw try falha(r.body.json)
        case .forbidden(let r): throw try falha(r.body.json)
        case .notFound(let r): throw try falha(r.body.json)
        case .conflict(let r): throw try falha(r.body.json)
        case .undocumented: throw FalhaAPI.inesperada
        }
    }

    func apagarData(_ feiraId: String, _ dataId: String) async throws {
        switch try await api.apagarData(path: .init(feiraId: feiraId, dataId: dataId)) {
        case .noContent: return
        case .unauthorized(let r): throw try falha(r.body.json)
        case .forbidden(let r): throw try falha(r.body.json)
        case .notFound(let r): throw try falha(r.body.json)
        case .conflict(let r): throw try falha(r.body.json)
        case .undocumented: throw FalhaAPI.inesperada
        }
    }

    func gerentes(_ feiraId: String) async throws -> [Gerente] {
        switch try await api.listarGerentes(path: .init(feiraId: feiraId)) {
        case .ok(let r): return try r.body.json.itens
        case .unauthorized(let r): throw try falha(r.body.json)
        case .notFound(let r): throw try falha(r.body.json)
        case .undocumented: throw FalhaAPI.inesperada
        }
    }

    func adicionarGerente(_ feiraId: String, email: String) async throws {
        switch try await api.adicionarGerente(path: .init(feiraId: feiraId), body: .json(.init(email: email))) {
        case .created: return
        case .badRequest(let r): throw try falha(r.body.json)
        case .unauthorized(let r): throw try falha(r.body.json)
        case .forbidden(let r): throw try falha(r.body.json)
        case .notFound(let r): throw try falha(r.body.json)
        case .conflict(let r): throw try falha(r.body.json)
        case .tooManyRequests(let r): throw try falha(r.body.json)
        case .undocumented: throw FalhaAPI.inesperada
        }
    }

    func configurarGerente(_ feiraId: String, _ usuarioId: String, _ permissoes: Permissoes) async throws {
        let caminho = Operations.ConfigurarGerente.Input.Path(feiraId: feiraId, usuarioId: usuarioId)
        switch try await api.configurarGerente(path: caminho, body: .json(permissoes)) {
        case .ok: return
        case .badRequest(let r): throw try falha(r.body.json)
        case .unauthorized(let r): throw try falha(r.body.json)
        case .forbidden(let r): throw try falha(r.body.json)
        case .notFound(let r): throw try falha(r.body.json)
        case .undocumented: throw FalhaAPI.inesperada
        }
    }

    func removerGerente(_ feiraId: String, _ usuarioId: String) async throws {
        switch try await api.removerGerente(path: .init(feiraId: feiraId, usuarioId: usuarioId)) {
        case .noContent: return
        case .unauthorized(let r): throw try falha(r.body.json)
        case .forbidden(let r): throw try falha(r.body.json)
        case .notFound(let r): throw try falha(r.body.json)
        case .undocumented: throw FalhaAPI.inesperada
        }
    }

    private func falha(_ erro: Components.Schemas.Erro) -> FalhaAPI {
        FalhaAPI(mensagem: erro.erro.mensagem)
    }
}
