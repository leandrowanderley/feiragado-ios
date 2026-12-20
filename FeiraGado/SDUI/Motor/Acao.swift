import Foundation

enum Acao: Decodable, Equatable, Sendable {
    case abrirTela(tela: String, parametros: [String: String])
    case abrirFeira(feiraId: String)
    case abrirLote(loteId: String)
    case abrirBusca(parametros: [String: String])
    case abrirWhatsApp(loteId: String, numero: String, mensagem: String?)
    case tenhoInteresse(loteId: String)
    case favoritar(alvo: Alvo, id: String)
    case desfavoritar(alvo: Alvo, id: String)
    case anunciar(feiraId: String?)
    case entrar
    case recarregar

    enum Alvo: String, Decodable, Sendable {
        case lote, feira
    }

    private enum Chave: String, CodingKey {
        case tipo, tela, parametros, feiraId, loteId, numero, mensagem, alvo, id
    }

    init(from decoder: any Decoder) throws {
        let c = try decoder.container(keyedBy: Chave.self)
        func texto(_ chave: Chave) throws -> String { try c.decode(String.self, forKey: chave) }
        func parametros() throws -> [String: String] {
            try c.decodeIfPresent([String: String].self, forKey: .parametros) ?? [:]
        }
        switch try texto(.tipo) {
        case "abrir_tela": self = .abrirTela(tela: try texto(.tela), parametros: try parametros())
        case "abrir_feira": self = .abrirFeira(feiraId: try texto(.feiraId))
        case "abrir_lote": self = .abrirLote(loteId: try texto(.loteId))
        case "abrir_busca": self = .abrirBusca(parametros: try parametros())
        case "abrir_whatsapp":
            let numero = try texto(.numero)
            guard numero.wholeMatch(of: /[1-9][0-9]{9,14}/) != nil else {
                throw DecodingError.dataCorruptedError(forKey: .numero, in: c, debugDescription: "número inválido")
            }
            self = .abrirWhatsApp(
                loteId: try texto(.loteId),
                numero: numero,
                mensagem: try c.decodeIfPresent(String.self, forKey: .mensagem)
            )
        case "tenho_interesse": self = .tenhoInteresse(loteId: try texto(.loteId))
        case "favoritar": self = .favoritar(alvo: try c.decode(Alvo.self, forKey: .alvo), id: try texto(.id))
        case "desfavoritar": self = .desfavoritar(alvo: try c.decode(Alvo.self, forKey: .alvo), id: try texto(.id))
        case "anunciar": self = .anunciar(feiraId: try c.decodeIfPresent(String.self, forKey: .feiraId))
        case "entrar": self = .entrar
        case "recarregar": self = .recarregar
        default:
            throw DecodingError.dataCorruptedError(forKey: .tipo, in: c, debugDescription: "ação desconhecida")
        }
    }

    enum Efeito: Equatable {
        case recarregar
        case abrirAba(Aba)
        case abrirURL(URL)
        case abrirFeira(String)
        case nenhum
    }

    /// Ações sem destino no app ainda não fazem nada.
    var efeito: Efeito {
        switch self {
        case .recarregar: return .recarregar
        case .abrirBusca: return .abrirAba(.buscar)
        case .anunciar: return .abrirAba(.anunciar)
        case .entrar: return .abrirAba(.conta)
        case .abrirWhatsApp(_, let numero, let mensagem):
            var url = URLComponents()
            url.scheme = "https"
            url.host = "wa.me"
            url.path = "/\(numero)"
            url.queryItems = mensagem.map { [URLQueryItem(name: "text", value: $0)] }
            url.percentEncodedQuery = url.percentEncodedQuery?.replacingOccurrences(of: "+", with: "%2B")
            return url.url.map(Efeito.abrirURL) ?? .nenhum
        case .abrirFeira(let id): return .abrirFeira(id)
        case .abrirTela, .abrirLote, .tenhoInteresse, .favoritar, .desfavoritar:
            return .nenhum
        }
    }
}
