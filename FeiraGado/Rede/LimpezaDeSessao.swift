import Foundation
import HTTPTypes
import OpenAPIRuntime

struct LimpezaDeSessao: ClientMiddleware {
    let cache: CacheDeTelas

    func intercept(
        _ request: HTTPRequest,
        body: HTTPBody?,
        baseURL: URL,
        operationID: String,
        next: @Sendable (HTTPRequest, HTTPBody?, URL) async throws -> (HTTPResponse, HTTPBody?)
    ) async throws -> (HTTPResponse, HTTPBody?) {
        let (resposta, corpo) = try await next(request, body, baseURL)
        if resposta.status == .unauthorized {
            cache.apagar()
        }
        return (resposta, corpo)
    }
}
