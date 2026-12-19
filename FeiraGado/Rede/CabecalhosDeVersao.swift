import Foundation
import HTTPTypes
import OpenAPIRuntime

struct CabecalhosDeVersao: ClientMiddleware {
    let versaoApp: String
    let versaoEsquema: Int

    func intercept(
        _ request: HTTPRequest,
        body: HTTPBody?,
        baseURL: URL,
        operationID: String,
        next: @Sendable (HTTPRequest, HTTPBody?, URL) async throws -> (HTTPResponse, HTTPBody?)
    ) async throws -> (HTTPResponse, HTTPBody?) {
        var request = request
        if let nome = HTTPField.Name("X-App-Versao") {
            request.headerFields[nome] = versaoApp
        }
        if let nome = HTTPField.Name("X-Esquema-Versao") {
            request.headerFields[nome] = String(versaoEsquema)
        }
        return try await next(request, body, baseURL)
    }
}
