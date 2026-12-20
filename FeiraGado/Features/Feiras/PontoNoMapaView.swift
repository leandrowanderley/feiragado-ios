import MapKit
import SwiftUI

struct PontoNoMapaView: View {
    let usar: (CLLocationCoordinate2D) -> Void

    @Environment(\.dismiss) private var fechar
    @State private var centro: CLLocationCoordinate2D
    @State private var posicao: MapCameraPosition

    init(inicial: CLLocationCoordinate2D?, usar: @escaping (CLLocationCoordinate2D) -> Void) {
        self.usar = usar
        let ponto = inicial ?? CLLocationCoordinate2D(latitude: -9.66, longitude: -36.65)
        let graus = inicial == nil ? 2.5 : 0.02
        _centro = State(initialValue: ponto)
        _posicao = State(initialValue: .region(MKCoordinateRegion(
            center: ponto,
            span: MKCoordinateSpan(latitudeDelta: graus, longitudeDelta: graus)
        )))
    }

    var body: some View {
        NavigationStack {
            Map(position: $posicao)
                .onMapCameraChange { centro = $0.region.center }
                .overlay {
                    Image(systemName: "mappin")
                        .font(.largeTitle)
                        .foregroundStyle(Cor.erro)
                        .offset(y: -18)
                        .allowsHitTesting(false)
                        .accessibilityHidden(true)
                }
                .safeAreaInset(edge: .bottom) {
                    Button("Usar este ponto") {
                        usar(centro)
                        fechar()
                    }
                    .buttonStyle(.primario)
                    .padding(Espaco.grande)
                }
                .navigationTitle("Arraste o mapa")
                .navigationBarTitleDisplayMode(.inline)
                .toolbar {
                    ToolbarItem(placement: .cancellationAction) {
                        Button("Cancelar") { fechar() }
                    }
                }
        }
    }
}
