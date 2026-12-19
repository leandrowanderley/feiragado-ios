import SwiftUI

struct EstiloBotao: ButtonStyle {
    enum Tipo {
        case primario, secundario
    }

    let tipo: Tipo

    func makeBody(configuration: Configuration) -> some View {
        Corpo(tipo: tipo, configuration: configuration)
    }

    private struct Corpo: View {
        let tipo: Tipo
        let configuration: Configuration

        @Environment(\.isEnabled) private var habilitado
        @Environment(\.accessibilityReduceMotion) private var reduzirMovimento

        var body: some View {
            configuration.label
                .font(Fonte.botao)
                .multilineTextAlignment(.center)
                .padding(.horizontal, Espaco.grande)
                .padding(.vertical, Espaco.medio)
                .frame(maxWidth: .infinity, minHeight: Medida.toqueMinimo)
                .foregroundStyle(corDoTexto)
                .background(corDoFundo, in: forma)
                .overlay {
                    if tipo == .secundario {
                        forma.strokeBorder(habilitado ? Cor.destaque : Cor.borda, lineWidth: Medida.borda)
                    }
                }
                .contentShape(forma)
                .opacity(configuration.isPressed ? 0.8 : 1)
                .scaleEffect(configuration.isPressed && !reduzirMovimento ? 0.97 : 1)
                .animation(.snappy(duration: 0.2), value: configuration.isPressed)
        }

        private var forma: RoundedRectangle {
            RoundedRectangle(cornerRadius: Raio.controle, style: .continuous)
        }

        private var corDoTexto: Color {
            guard habilitado else { return Cor.textoSecundario }
            return tipo == .primario ? Cor.sobreMarca : Cor.destaque
        }

        private var corDoFundo: Color {
            guard tipo == .primario else { return Cor.superficie }
            return habilitado ? Cor.marca : Cor.desabilitado
        }
    }
}

extension ButtonStyle where Self == EstiloBotao {
    static var primario: EstiloBotao { EstiloBotao(tipo: .primario) }
    static var secundario: EstiloBotao { EstiloBotao(tipo: .secundario) }
}

private struct AmostraBotoes: View {
    var body: some View {
        ScrollView {
            VStack(spacing: Espaco.medio) {
                Button("Anunciar lote") {}.buttonStyle(.primario)
                Button("Ver feiras") {}.buttonStyle(.secundario)
                Button("Indisponível") {}.buttonStyle(.primario).disabled(true)
            }
            .padding(Espaco.grande)
        }
        .background(Cor.fundo)
    }
}

#Preview("Botões, claro") {
    AmostraBotoes()
}

#Preview("Botões, escuro") {
    AmostraBotoes().preferredColorScheme(.dark)
}

#Preview("Botões, texto grande") {
    AmostraBotoes().dynamicTypeSize(.accessibility3)
}
