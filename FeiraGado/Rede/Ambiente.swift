import Foundation

struct Ambiente: Sendable, Equatable {
    static let versaoEsquema = 1

    let urlAPI: URL
    let versaoApp: String

    init(info: [String: Any]) {
        guard let texto = info["APIURL"] as? String, let url = URL(string: texto), url.host() != nil else {
            preconditionFailure("APIURL ausente ou inválida no Info.plist")
        }
        urlAPI = url
        versaoApp = info["CFBundleShortVersionString"] as? String ?? "0.0.0"
    }

    static var atual: Ambiente { Ambiente(info: Bundle.main.infoDictionary ?? [:]) }
}
