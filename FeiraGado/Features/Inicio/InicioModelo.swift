import Observation

@MainActor @Observable
final class InicioModelo {
    enum Estado: Equatable {
        case carregando
        case vazio
        case erro(String)
    }

    static let mensagemSemConexao = "Não foi possível falar com o servidor. Verifique a conexão e tente de novo."

    private(set) var estado = Estado.carregando
    private let api: any APIProtocol

    init(api: any APIProtocol) {
        self.api = api
    }

    func carregar() async {
        estado = .carregando
        do {
            switch try await api.saude() {
            case .ok:
                estado = .vazio
            case .serviceUnavailable(let resposta):
                estado = .erro(try resposta.body.json.erro.mensagem)
            case .undocumented:
                estado = .erro(Self.mensagemSemConexao)
            }
        } catch {
            guard !Task.isCancelled else { return }
            estado = .erro(Self.mensagemSemConexao)
        }
    }
}
