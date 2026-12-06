import SwiftUI

/// Typography scale for NEXORA. Prefer these over ad-hoc fonts.
enum NEXORATypography {
    static let display = Font.system(.largeTitle, design: .rounded).weight(.bold)
    static let largeTitle = Font.system(.title, design: .rounded).weight(.bold)
    static let title = Font.system(.title2, design: .rounded).weight(.semibold)
    static let subtitle = Font.system(.title3, design: .rounded).weight(.medium)
    static let body = Font.system(.body, design: .default)
    static let bodyEmphasized = Font.system(.body, design: .default).weight(.semibold)
    static let secondary = Font.system(.subheadline, design: .default)
    static let caption = Font.system(.caption, design: .default)
    static let caption2 = Font.system(.caption2, design: .default)
    static let button = Font.system(.body, design: .rounded).weight(.semibold)
    static let buttonSmall = Font.system(.subheadline, design: .rounded).weight(.semibold)
    static let mono = Font.system(.body, design: .monospaced)
    static let brandMark = Font.system(size: 16, weight: .bold, design: .rounded)
    static let brandHero = Font.system(size: 40, weight: .bold, design: .rounded)
}
