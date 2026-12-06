import SwiftUI

/// Central color tokens for NEXORA. All colors adapt to Light / Dark.
enum NEXORAColors {
    static let brandPrimary = Color(light: Color(hex: 0x5B8CFF), dark: Color(hex: 0x7AA2FF))
    static let brandSecondary = Color(light: Color(hex: 0x8B7CFF), dark: Color(hex: 0xA99BFF))
    static let accent = brandPrimary
    static let background = Color(uiColor: .systemBackground)
    static let secondaryBackground = Color(uiColor: .secondarySystemBackground)
    static let tertiaryBackground = Color(uiColor: .tertiarySystemBackground)
    static let glassFill = Color(light: Color.white.opacity(0.55), dark: Color.white.opacity(0.08))
    static let glassFillStrong = Color(light: Color.white.opacity(0.72), dark: Color.white.opacity(0.12))
    static let glassStroke = Color(light: Color.white.opacity(0.65), dark: Color.white.opacity(0.18))
    static let glassStrokeSubtle = Color(light: Color.black.opacity(0.06), dark: Color.white.opacity(0.10))
    static let glassHighlight = Color(light: Color.white.opacity(0.85), dark: Color.white.opacity(0.22))
    static let glassShadow = Color.black.opacity(0.12)
    static let textPrimary = Color(uiColor: .label)
    static let textSecondary = Color(uiColor: .secondaryLabel)
    static let textTertiary = Color(uiColor: .tertiaryLabel)
    static let textOnGlass = Color(uiColor: .label)
    static let error = Color(light: Color(hex: 0xE5484D), dark: Color(hex: 0xFF6369))
    static let warning = Color(light: Color(hex: 0xF5A524), dark: Color(hex: 0xFFB224))
    static let success = Color(light: Color(hex: 0x30A46C), dark: Color(hex: 0x3DD68C))
    static let toolbarBackground = Color.clear
    static let separator = Color(uiColor: .separator)
    static let progress = brandPrimary
}

extension Color {
    init(light: Color, dark: Color) {
        self.init(uiColor: UIColor { traits in
            traits.userInterfaceStyle == .dark ? UIColor(dark) : UIColor(light)
        })
    }

    init(hex: UInt32, opacity: Double = 1) {
        let r = Double((hex >> 16) & 0xFF) / 255
        let g = Double((hex >> 8) & 0xFF) / 255
        let b = Double(hex & 0xFF) / 255
        self.init(.sRGB, red: r, green: g, blue: b, opacity: opacity)
    }
}
