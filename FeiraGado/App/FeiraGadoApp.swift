import SwiftUI

@main
struct FeiraGadoApp: App {
    var body: some Scene {
        WindowGroup {
            AbasView(api: ClienteAPI.novo())
        }
    }
}
