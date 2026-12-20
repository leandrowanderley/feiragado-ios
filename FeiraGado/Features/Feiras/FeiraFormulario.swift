import Foundation

struct FeiraFormulario: Equatable {
    var nome = ""
    var cidadeId: Int?
    var endereco = ""
    var horario = ""
    var descricao = ""
    var comoChegar = ""
    var estrutura = ""
    var regrasTaxas = ""
    var documentos = ""
    var diaSemana: Int?
    var latitude: Double?
    var longitude: Double?

    init() {}

    init(_ d: FeiraDados) {
        nome = d.nome
        cidadeId = d.cidadeId
        endereco = d.endereco
        horario = d.horarioAbertura
        descricao = d.descricao ?? ""
        comoChegar = d.comoChegar ?? ""
        estrutura = d.estrutura ?? ""
        regrasTaxas = d.regrasTaxas ?? ""
        documentos = d.documentosExigidos ?? ""
        diaSemana = d.diaSemana
        latitude = d.latitude
        longitude = d.longitude
    }

    var dados: FeiraDados? {
        let nome = aparado(nome), endereco = aparado(endereco)
        guard let nome, let cidadeId, let endereco, !horario.isEmpty else { return nil }
        return FeiraDados(
            nome: nome,
            cidadeId: cidadeId,
            endereco: endereco,
            horarioAbertura: horario,
            descricao: aparado(descricao),
            latitude: latitude,
            longitude: longitude,
            comoChegar: aparado(comoChegar),
            estrutura: aparado(estrutura),
            regrasTaxas: aparado(regrasTaxas),
            documentosExigidos: aparado(documentos),
            diaSemana: diaSemana
        )
    }

    private func aparado(_ texto: String) -> String? {
        let limpo = texto.trimmingCharacters(in: .whitespacesAndNewlines)
        return limpo.isEmpty ? nil : limpo
    }
}

/// Datas e horas da feira no fuso de Alagoas.
enum FusoFeira {
    static let calendario: Calendar = {
        var c = Calendar(identifier: .gregorian)
        c.timeZone = TimeZone(identifier: "America/Sao_Paulo") ?? .gmt
        return c
    }()

    static func data(_ dia: Date) -> String {
        let c = calendario.dateComponents([.year, .month, .day], from: dia)
        return String(format: "%04d-%02d-%02d", c.year ?? 0, c.month ?? 0, c.day ?? 0)
    }

    static func hora(_ momento: Date) -> String {
        let c = calendario.dateComponents([.hour, .minute], from: momento)
        return String(format: "%02d:%02d", c.hour ?? 0, c.minute ?? 0)
    }

    static func momento(_ hora: String) -> Date? {
        let partes = hora.split(separator: ":").compactMap { Int($0) }
        guard partes.count == 2 else { return nil }
        return calendario.date(from: DateComponents(year: 2000, month: 6, day: 1, hour: partes[0], minute: partes[1]))
    }
}
