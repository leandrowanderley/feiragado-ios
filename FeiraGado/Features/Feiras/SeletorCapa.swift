import PhotosUI
import SwiftUI

struct SeletorCapa: View {
    @Binding var capa: Data?

    @State private var item: PhotosPickerItem?
    @State private var usandoCamera = false
    @State private var falhou = false

    var body: some View {
        VStack(spacing: Espaco.medio) {
            if let capa, let imagem = UIImage(data: capa) {
                Image(uiImage: imagem)
                    .resizable()
                    .scaledToFit()
                    .clipShape(RoundedRectangle(cornerRadius: Raio.controle, style: .continuous))
                    .accessibilityLabel("Capa escolhida")
            }
            PhotosPicker(selection: $item, matching: .images) {
                Text(capa == nil ? "Escolher foto de capa" : "Trocar foto")
            }
            .buttonStyle(.secundario)
            if UIImagePickerController.isSourceTypeAvailable(.camera) {
                Button("Tirar foto") { usandoCamera = true }
                    .buttonStyle(.secundario)
            }
            if falhou {
                MensagemDeErro(texto: "Não foi possível usar essa foto. Escolha outra.")
            }
        }
        .onChange(of: item) {
            guard let item else { return }
            Task {
                let dados = try? await item.loadTransferable(type: Data.self)
                usar(dados.flatMap { Foto.jpeg($0) })
                self.item = nil
            }
        }
        .fullScreenCover(isPresented: $usandoCamera) {
            Camera { usar(Foto.jpeg($0)) }
                .ignoresSafeArea()
        }
    }

    private func usar(_ jpeg: Data?) {
        falhou = jpeg == nil
        if let jpeg { capa = jpeg }
    }
}

private struct Camera: UIViewControllerRepresentable {
    let tirada: (UIImage) -> Void
    @Environment(\.dismiss) private var fechar

    func makeUIViewController(context: Context) -> UIImagePickerController {
        let controle = UIImagePickerController()
        controle.sourceType = .camera
        controle.delegate = context.coordinator
        return controle
    }

    func updateUIViewController(_ controle: UIImagePickerController, context: Context) {}

    func makeCoordinator() -> Coordenador {
        Coordenador(tirada: tirada) { fechar() }
    }

    final class Coordenador: NSObject, UIImagePickerControllerDelegate, UINavigationControllerDelegate {
        private let tirada: (UIImage) -> Void
        private let fechar: () -> Void

        init(tirada: @escaping (UIImage) -> Void, fechar: @escaping () -> Void) {
            self.tirada = tirada
            self.fechar = fechar
        }

        func imagePickerController(
            _ picker: UIImagePickerController,
            didFinishPickingMediaWithInfo info: [UIImagePickerController.InfoKey: Any]
        ) {
            if let imagem = info[.originalImage] as? UIImage { tirada(imagem) }
            fechar()
        }

        func imagePickerControllerDidCancel(_ picker: UIImagePickerController) {
            fechar()
        }
    }
}
