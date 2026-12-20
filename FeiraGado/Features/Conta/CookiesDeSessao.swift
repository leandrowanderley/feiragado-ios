import Foundation

struct CookiesDeSessao: Sendable {
    var existe: @Sendable () -> Bool
    var apagar: @Sendable () -> Void

    static func doSistema(url: URL) -> CookiesDeSessao {
        CookiesDeSessao(
            existe: { HTTPCookieStorage.shared.cookies(for: url)?.isEmpty == false },
            apagar: { HTTPCookieStorage.shared.cookies(for: url)?.forEach(HTTPCookieStorage.shared.deleteCookie) }
        )
    }
}
