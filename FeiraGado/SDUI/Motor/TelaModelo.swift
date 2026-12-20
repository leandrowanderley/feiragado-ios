import Foundation
import Observation

@MainActor @Observable
final class TelaModelo {
    enum Estado: Equatable {
        case carregando
        case vazio
        case conteudo(Tela)
        case erro(String)
    }

    static let mensagemSemConexao = "Não foi possível falar com o servidor. Verifique a conexão e tente de novo."

    private(set) var estado = Estado.carregando
    private let nome: String
    private let api: any APIProtocol
    private let cache: CacheDeTelas
    private let feiraId: String?

    private var chave: String { feiraId.map { "\(nome)_\($0)" } ?? nome }

    init(nome: String, feiraId: String? = nil, api: any APIProtocol, cache: CacheDeTelas = .padrao) {
        self.nome = nome
        self.feiraId = feiraId
        self.api = api
        self.cache = cache
    }

    func carregar() async {
        if case .conteudo = estado {} else { estado = .carregando }
        do {
            switch try await api.obterTela(path: .init(tela: nome), query: .init(feiraId: feiraId)) {
            case .ok(let resposta):
                let dados = try JSONEncoder().encode(try resposta.body.json)
                mostrar(try Tela.decodificar(dados))
                cache.guardar(dados, tela: chave)
            case .badRequest(let resposta):
                estado = .erro(try resposta.body.json.erro.mensagem)
            case .notFound(let resposta):
                estado = .erro(try resposta.body.json.erro.mensagem)
            case .undocumented:
                usarCache()
            }
        } catch {
            guard !Task.isCancelled else { return }
            usarCache()
        }
    }

    private func usarCache() {
        if let dados = cache.ler(tela: chave), let tela = try? Tela.decodificar(dados) {
            mostrar(tela)
        } else {
            estado = .erro(Self.mensagemSemConexao)
        }
    }

    private func mostrar(_ tela: Tela) {
        estado = tela.secoes.isEmpty ? .vazio : .conteudo(tela)
    }
}
