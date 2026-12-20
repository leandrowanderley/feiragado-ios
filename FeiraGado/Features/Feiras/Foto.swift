import UIKit

enum Foto {
    static let limite = 4 * 1024 * 1024
    static let ladoMaximo: CGFloat = 2048

    /// Converte qualquer imagem (HEIC incluído) em JPEG dentro do limite.
    static func jpeg(_ dados: Data, limite: Int = limite) -> Data? {
        UIImage(data: dados).flatMap { jpeg($0, limite: limite) }
    }

    static func jpeg(_ imagem: UIImage, limite: Int = limite) -> Data? {
        var lado = min(ladoMaximo, max(imagem.size.width, imagem.size.height))
        while lado >= 64 {
            let escala = lado / max(imagem.size.width, imagem.size.height)
            let tamanho = CGSize(width: imagem.size.width * escala, height: imagem.size.height * escala)
            let formato = UIGraphicsImageRendererFormat()
            formato.scale = 1
            formato.opaque = true
            let menor = UIGraphicsImageRenderer(size: tamanho, format: formato).image { _ in
                imagem.draw(in: CGRect(origin: .zero, size: tamanho))
            }
            for qualidade in [0.85, 0.7, 0.55] {
                if let saida = menor.jpegData(compressionQuality: qualidade), saida.count <= limite {
                    return saida
                }
            }
            lado *= 0.75
        }
        return nil
    }
}
