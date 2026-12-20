import Foundation

struct Tela: Decodable, Equatable, Sendable {
    let id: String
    let titulo: String
    let secoes: [Secao]

    private enum Raiz: String, CodingKey { case tela }
    private enum Chave: String, CodingKey { case id, titulo, secoes }

    init(from decoder: any Decoder) throws {
        let c = try decoder.container(keyedBy: Raiz.self).nestedContainer(keyedBy: Chave.self, forKey: .tela)
        id = try c.decode(String.self, forKey: .id)
        titulo = try c.decode(String.self, forKey: .titulo)
        secoes = try c.decode([Tolerante<Secao>].self, forKey: .secoes).compactMap(\.valor)
    }

    static func decodificar(_ dados: Data) throws -> Tela {
        try JSONDecoder().decode(Tela.self, from: dados)
    }
}

/// Vira nil em vez de falhar quando o conteúdo não é reconhecido.
struct Tolerante<Valor: Decodable>: Decodable {
    let valor: Valor?

    init(from decoder: any Decoder) {
        valor = try? Valor(from: decoder)
    }
}

struct Secao: Decodable, Equatable, Identifiable, Sendable {
    let id: String
    let conteudo: Conteudo
    let acao: Acao?

    private enum Chave: String, CodingKey { case id, tipo, dados, acao }

    init(from decoder: any Decoder) throws {
        let c = try decoder.container(keyedBy: Chave.self)
        id = try c.decode(String.self, forKey: .id)
        acao = try c.decodeIfPresent(Tolerante<Acao>.self, forKey: .acao)?.valor
        switch try c.decode(String.self, forKey: .tipo) {
        case "busca_topo": conteudo = .buscaTopo(try c.decode(DadosBuscaTopo.self, forKey: .dados))
        case "faixa_tipos_animal": conteudo = .faixaTiposAnimal(try c.decode(DadosFaixaTiposAnimal.self, forKey: .dados))
        case "dica_seguranca": conteudo = .dicaSeguranca(try c.decode(DadosTexto.self, forKey: .dados))
        case "aviso": conteudo = .aviso(try c.decode(DadosAviso.self, forKey: .dados))
        case "bloco_texto": conteudo = .blocoTexto(try c.decode(DadosTexto.self, forKey: .dados))
        case "vazio": conteudo = .vazio(try c.decode(DadosVazio.self, forKey: .dados))
        case "prateleira_feiras": conteudo = .prateleiraFeiras(try c.decode(DadosPrateleiraFeiras.self, forKey: .dados))
        case "cabecalho_feira": conteudo = .cabecalhoFeira(try c.decode(DadosCabecalhoFeira.self, forKey: .dados))
        default:
            throw DecodingError.dataCorruptedError(forKey: .tipo, in: c, debugDescription: "componente desconhecido")
        }
    }
}

enum Conteudo: Equatable, Sendable {
    case buscaTopo(DadosBuscaTopo)
    case faixaTiposAnimal(DadosFaixaTiposAnimal)
    case dicaSeguranca(DadosTexto)
    case aviso(DadosAviso)
    case blocoTexto(DadosTexto)
    case vazio(DadosVazio)
    case prateleiraFeiras(DadosPrateleiraFeiras)
    case cabecalhoFeira(DadosCabecalhoFeira)
}

struct DadosBuscaTopo: Decodable, Equatable, Sendable {
    let placeholder: String
}

struct DadosFaixaTiposAnimal: Decodable, Equatable, Sendable {
    let itens: [ItemTipoAnimal]
}

struct ItemTipoAnimal: Decodable, Equatable, Identifiable, Sendable {
    let slug: String
    let nome: String
    let icone: String?
    let acao: Acao?

    var id: String { slug }

    private enum Chave: String, CodingKey { case slug, nome, icone, acao }

    init(from decoder: any Decoder) throws {
        let c = try decoder.container(keyedBy: Chave.self)
        slug = try c.decode(String.self, forKey: .slug)
        nome = try c.decode(String.self, forKey: .nome)
        icone = try c.decodeIfPresent(String.self, forKey: .icone)
        acao = try c.decodeIfPresent(Tolerante<Acao>.self, forKey: .acao)?.valor
    }
}

struct DadosTexto: Decodable, Equatable, Sendable {
    let titulo: String?
    let texto: String
}

struct DadosVazio: Decodable, Equatable, Sendable {
    let titulo: String
    let texto: String?
}

struct DadosAviso: Decodable, Equatable, Sendable {
    let titulo: String?
    let texto: String
    let estilo: Estilo

    enum Estilo: String, Decodable, Sendable {
        case info, alerta
    }
}

struct DadosPrateleiraFeiras: Decodable, Equatable, Sendable {
    let titulo: String
    let itens: [ItemFeira]
}

struct ItemFeira: Decodable, Equatable, Identifiable, Sendable {
    let feiraId: String
    let nome: String
    let cidade: String
    let uf: String
    let capaUrl: String?
    let proximaData: String?
    let acao: Acao?

    var id: String { feiraId }

    private enum Chave: String, CodingKey { case feiraId, nome, cidade, uf, capaUrl, proximaData, acao }

    init(from decoder: any Decoder) throws {
        let c = try decoder.container(keyedBy: Chave.self)
        feiraId = try c.decode(String.self, forKey: .feiraId)
        nome = try c.decode(String.self, forKey: .nome)
        cidade = try c.decode(String.self, forKey: .cidade)
        uf = try c.decode(String.self, forKey: .uf)
        capaUrl = try c.decodeIfPresent(String.self, forKey: .capaUrl)
        proximaData = try c.decodeIfPresent(String.self, forKey: .proximaData)
        acao = try c.decodeIfPresent(Tolerante<Acao>.self, forKey: .acao)?.valor
    }
}

struct DadosCabecalhoFeira: Decodable, Equatable, Sendable {
    let feiraId: String
    let nome: String
    let cidade: String
    let uf: String
    let endereco: String
    let horario: String
    let capaUrl: String?
    let proximasDatas: [DataFeira]
}

struct DataFeira: Decodable, Equatable, Sendable {
    let data: String
    let cancelada: Bool
}
