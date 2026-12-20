import SwiftUI

/// Capa em proporção fixa; enquanto carrega ou se falhar, mostra um substituto do mesmo tamanho.
struct CapaFeira: View {
    let caminho: String?

    var body: some View {
        Cor.desabilitado
            .aspectRatio(Medida.proporcaoCapa, contentMode: .fit)
            .overlay {
                AsyncImage(url: Self.url(caminho, base: Ambiente.atual.urlAPI)) { fase in
                    if let imagem = fase.image {
                        imagem.resizable().scaledToFill()
                    } else {
                        Image(systemName: "photo")
                            .font(Fonte.titulo)
                            .foregroundStyle(Cor.textoSecundario)
                    }
                }
            }
            .clipShape(RoundedRectangle(cornerRadius: Raio.controle, style: .continuous))
            .accessibilityHidden(true)
    }

    nonisolated static func url(_ caminho: String?, base: URL) -> URL? {
        // Só caminho do próprio servidor: URL completa ou "//host" levaria a imagem a outro lugar.
        guard let caminho, caminho.hasPrefix("/"), !caminho.hasPrefix("//"),
              let url = URL(string: caminho, relativeTo: base)?.absoluteURL,
              url.scheme == base.scheme, url.host() == base.host(), url.port == base.port
        else { return nil }
        return url
    }
}

/// Datas do contrato (aaaa-mm-dd), sem conversão de fuso.
enum TextoData {
    static func curta(_ iso: String) -> String {
        formatar(iso, Date.FormatStyle().weekday(.abbreviated).day().month(.abbreviated))
    }

    static func falada(_ iso: String) -> String {
        formatar(iso, Date.FormatStyle().weekday(.wide).day().month(.wide))
    }

    private static func formatar(_ iso: String, _ estilo: Date.FormatStyle) -> String {
        guard let data = try? Date(iso, strategy: Date.ISO8601FormatStyle().year().month().day()) else { return iso }
        var estilo = estilo.locale(Locale(identifier: "pt_BR"))
        estilo.timeZone = .gmt
        return data.formatted(estilo)
    }
}

private var amostra: some View {
    AmostraComponente {
        CapaFeira(caminho: nil)
    }
}

#Preview("Capa, claro") {
    amostra
}

#Preview("Capa, escuro") {
    amostra.preferredColorScheme(.dark)
}

#Preview("Capa, texto grande") {
    amostra.dynamicTypeSize(.accessibility3)
}
