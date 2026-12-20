import Foundation
import Observation

typealias Usuario = Components.Schemas.Usuario

extension Components.Schemas.Usuario {
    var nomeDoPapel: String {
        if papel == .admin { return "Admin" }
        return donoDeFeira ? "Dono de feira" : "Pecuarista"
    }
}

@MainActor @Observable
final class SessaoModelo {
    enum Estado: Equatable {
        case carregando
        case visitante
        case logado(Usuario)
        case erro(String)
    }

    static let mensagemInesperada = "O servidor não respondeu como esperado. Tente de novo."

    static let mensagemContaNaoExcluida = "Sua sessão expirou e a conta não foi excluída. Entre de novo para excluir."

    private(set) var estado = Estado.carregando
    /// Aviso que sobrevive à troca de tela, para quando a pessoa volta a visitante sem ter pedido.
    private(set) var aviso: String?
    private let api: any APIProtocol
    private let cache: CacheDeTelas
    private let cookies: CookiesDeSessao

    init(api: any APIProtocol, cache: CacheDeTelas = .padrao, cookies: CookiesDeSessao) {
        self.api = api
        self.cache = cache
        self.cookies = cookies
    }

    var usuario: Usuario? {
        if case .logado(let usuario) = estado { usuario } else { nil }
    }

    func restaurar() async {
        // Sem cookie não há o que perguntar, e o 401 apagaria o cache do visitante.
        guard cookies.existe() else {
            estado = .visitante
            return
        }
        estado = .carregando
        do {
            switch try await api.sessaoAtual() {
            case .ok(let resposta): estado = .logado(try resposta.body.json)
            case .unauthorized: encerrar()
            case .undocumented: estado = .erro(Self.mensagemInesperada)
            }
        } catch {
            estado = .erro(TelaModelo.mensagemSemConexao)
        }
    }

    /// Devolve a mensagem de erro, ou nil quando entrou.
    func entrar(email: String, senha: String) async -> String? {
        await mensagemDe {
            let corpo = Components.Schemas.Login(email: email.aparado, senha: senha)
            switch try await api.entrar(body: .json(corpo)) {
            case .ok(let resposta): abrir(try resposta.body.json)
            case .badRequest(let resposta): return try resposta.body.json.erro.mensagem
            case .unauthorized(let resposta): return try resposta.body.json.erro.mensagem
            case .tooManyRequests(let resposta): return try resposta.body.json.erro.mensagem
            case .undocumented: return Self.mensagemInesperada
            }
            return nil
        }
    }

    func criarConta(nome: String, email: String, senha: String) async -> String? {
        await mensagemDe {
            let corpo = Components.Schemas.Cadastro(nome: nome.aparado, email: email.aparado, senha: senha)
            switch try await api.cadastrar(body: .json(corpo)) {
            case .created(let resposta): abrir(try resposta.body.json)
            case .badRequest(let resposta): return try resposta.body.json.erro.mensagem
            case .conflict(let resposta): return try resposta.body.json.erro.mensagem
            case .tooManyRequests(let resposta): return try resposta.body.json.erro.mensagem
            case .undocumented: return Self.mensagemInesperada
            }
            return nil
        }
    }

    func resgatarCodigo(_ codigo: String) async -> String? {
        await mensagemDe {
            switch try await api.resgatarCodigoDono(body: .json(.init(codigo: codigo))) {
            case .ok(let resposta): abrir(try resposta.body.json)
            case .badRequest(let resposta): return try resposta.body.json.erro.mensagem
            case .unauthorized(let resposta):
                let mensagem = try resposta.body.json.erro.mensagem
                encerrar()
                return mensagem
            case .notFound(let resposta): return try resposta.body.json.erro.mensagem
            case .tooManyRequests(let resposta): return try resposta.body.json.erro.mensagem
            case .undocumented: return Self.mensagemInesperada
            }
            return nil
        }
    }

    /// Sai do aparelho mesmo sem rede.
    func sair() async {
        _ = try? await api.sair()
        encerrar()
    }

    func excluirConta() async -> String? {
        await mensagemDe {
            switch try await api.excluirConta() {
            case .noContent: encerrar()
            case .unauthorized:
                encerrar()
                aviso = Self.mensagemContaNaoExcluida
            case .undocumented: return Self.mensagemInesperada
            }
            return nil
        }
    }

    private func mensagemDe(_ operacao: () async throws -> String?) async -> String? {
        do {
            return try await operacao()
        } catch {
            return TelaModelo.mensagemSemConexao
        }
    }

    private func abrir(_ usuario: Usuario) {
        cache.apagar()
        aviso = nil
        estado = .logado(usuario)
    }

    private func encerrar() {
        cookies.apagar()
        cache.apagar()
        estado = .visitante
    }
}

private extension String {
    var aparado: String { trimmingCharacters(in: .whitespacesAndNewlines) }
}
