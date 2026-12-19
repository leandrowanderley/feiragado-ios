import SwiftUI

struct InicioView: View {
    @State private var modelo: InicioModelo

    init(api: any APIProtocol) {
        _modelo = State(initialValue: InicioModelo(api: api))
    }

    var body: some View {
        Group {
            switch modelo.estado {
            case .carregando:
                ProgressView("Carregando")
            case .vazio:
                AvisoAbaView(aba: .inicio)
            case .erro(let mensagem):
                ScrollView {
                    ContentUnavailableView {
                        Label("Sem conexão", systemImage: "wifi.slash")
                    } description: {
                        Text(mensagem)
                    } actions: {
                        Button {
                            Task { await modelo.carregar() }
                        } label: {
                            Text("Tentar de novo")
                                .frame(minHeight: 44)
                        }
                        .buttonStyle(.borderedProminent)
                    }
                    .containerRelativeFrame(.vertical)
                }
            }
        }
        .task { await modelo.carregar() }
    }
}

#Preview {
    NavigationStack {
        InicioView(api: ClienteAPI.novo())
            .navigationTitle("Início")
    }
}
