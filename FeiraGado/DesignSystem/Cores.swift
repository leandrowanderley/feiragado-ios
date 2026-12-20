import SwiftUI
import UIKit

enum Cor {
    static let marca = Color(uiColor: UIColor(hex: 0xF8AF20))
    static let sobreMarca = Color(uiColor: UIColor(hex: 0x1C1608))
    static let destaque = dinamica(claro: 0x8A5A00, escuro: 0xF8AF20)
    static let erro = dinamica(claro: 0xB3261E, escuro: 0xFF8A80)
    static let borda = dinamica(claro: 0x8A8A8E, escuro: 0x7C7C80)
    static let fundo = Color(uiColor: .systemGroupedBackground)
    static let superficie = Color(uiColor: .secondarySystemGroupedBackground)
    static let texto = Color(uiColor: .label)
    static let textoSecundario = dinamica(claro: 0x5C5C61, escuro: 0xAEAEB2)
    static let desabilitado = Color(uiColor: .tertiarySystemFill)

    private static func dinamica(claro: UInt32, escuro: UInt32) -> Color {
        Color(uiColor: UIColor { UIColor(hex: $0.userInterfaceStyle == .dark ? escuro : claro) })
    }
}

private extension UIColor {
    convenience init(hex: UInt32) {
        self.init(
            red: CGFloat((hex >> 16) & 0xFF) / 255,
            green: CGFloat((hex >> 8) & 0xFF) / 255,
            blue: CGFloat(hex & 0xFF) / 255,
            alpha: 1
        )
    }
}
