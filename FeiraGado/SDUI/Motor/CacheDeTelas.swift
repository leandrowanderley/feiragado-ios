import Foundation

struct CacheDeTelas: Sendable {
    let pasta: URL

    static let padrao = CacheDeTelas(pasta: URL.cachesDirectory.appending(path: "telas", directoryHint: .isDirectory))

    func guardar(_ dados: Data, tela: String) {
        guard let json = try? JSONSerialization.jsonObject(with: dados),
              let limpo = Self.semTelefone(json),
              let saida = try? JSONSerialization.data(withJSONObject: limpo)
        else { return }
        try? FileManager.default.createDirectory(at: pasta, withIntermediateDirectories: true)
        try? saida.write(to: arquivo(tela), options: [.atomic, .completeFileProtectionUntilFirstUserAuthentication])
    }

    func ler(tela: String) -> Data? {
        try? Data(contentsOf: arquivo(tela))
    }

    func apagar() {
        try? FileManager.default.removeItem(at: pasta)
    }

    private func arquivo(_ tela: String) -> URL {
        pasta.appending(path: "\(tela).json")
    }

    private static func semTelefone(_ valor: Any) -> Any? {
        if let objeto = valor as? [String: Any] {
            if objeto["tipo"] as? String == "abrir_whatsapp" || objeto["numero"] != nil || objeto["telefone"] != nil {
                return nil
            }
            return objeto.compactMapValues(semTelefone)
        }
        if let lista = valor as? [Any] {
            return lista.compactMap(semTelefone)
        }
        return valor
    }
}
