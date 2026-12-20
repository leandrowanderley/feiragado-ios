import Foundation
import OpenAPIURLSession

enum ClienteAPI {
    static func novo(ambiente: Ambiente = .atual) -> Client {
        Client(
            serverURL: ambiente.urlAPI,
            transport: URLSessionTransport(),
            middlewares: [
                CabecalhosDeVersao(versaoApp: ambiente.versaoApp, versaoEsquema: Ambiente.versaoEsquema),
                LimpezaDeSessao(cache: .padrao)
            ]
        )
    }
}
