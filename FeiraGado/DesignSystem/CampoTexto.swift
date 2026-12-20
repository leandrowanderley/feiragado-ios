import SwiftUI

struct CampoTexto: View {
    let rotulo: String
    @Binding var texto: String
    var exemplo = ""
    var seguro = false
    var erro: String?

    @FocusState private var focado: Bool

    var body: some View {
        VStack(alignment: .leading, spacing: Espaco.minimo) {
            Text(rotulo)
                .font(Fonte.apoio)
                .foregroundStyle(Cor.textoSecundario)
                .accessibilityHidden(true)

            entrada
                .font(Fonte.corpo)
                .focused($focado)
                .accessibilityLabel(rotuloAcessivel)
                .padding(.horizontal, Espaco.medio)
                .padding(.vertical, Espaco.medio)
                .frame(minHeight: Medida.toqueMinimo)
                .background {
                    forma
                        .fill(Cor.superficie)
                        .onTapGesture { focado = true }
                }
                .overlay {
                    forma
                        .strokeBorder(corDaBorda, lineWidth: erro != nil || focado ? Medida.bordaDestacada : Medida.borda)
                        .allowsHitTesting(false)
                }

            if let erro {
                Label(erro, systemImage: "exclamationmark.circle.fill")
                    .font(Fonte.legenda)
                    .foregroundStyle(Cor.erro)
                    .accessibilityHidden(true)
            }
        }
        .onChange(of: erro) { _, novo in
            guard let novo else { return }
            AccessibilityNotification.Announcement("Erro em \(rotulo): \(novo)").post()
        }
    }

    private var rotuloAcessivel: String {
        guard let erro else { return rotulo }
        return "\(rotulo), erro: \(erro)"
    }

    @ViewBuilder
    private var entrada: some View {
        if seguro {
            SecureField(exemplo, text: $texto)
        } else {
            TextField(exemplo, text: $texto)
        }
    }

    private var forma: RoundedRectangle {
        RoundedRectangle(cornerRadius: Raio.controle, style: .continuous)
    }

    private var corDaBorda: Color {
        if erro != nil { return Cor.erro }
        return focado ? Cor.destaque : Cor.borda
    }
}

private struct AmostraCampos: View {
    @State private var nome = ""
    @State private var email = "pessoa.ficticia"
    @State private var senha = "senha-ficticia"

    var body: some View {
        ScrollView {
            VStack(spacing: Espaco.grande) {
                CampoTexto(rotulo: "Nome", texto: $nome, exemplo: "Seu nome")
                CampoTexto(rotulo: "E-mail", texto: $email, erro: "Informe um e-mail válido.")
                CampoTexto(rotulo: "Senha", texto: $senha, seguro: true)
            }
            .padding(Espaco.grande)
        }
        .background(Cor.fundo)
    }
}

#Preview("Campos, claro") {
    AmostraCampos()
}

#Preview("Campos, escuro") {
    AmostraCampos().preferredColorScheme(.dark)
}

#Preview("Campos, texto grande") {
    AmostraCampos().dynamicTypeSize(.accessibility3)
}
