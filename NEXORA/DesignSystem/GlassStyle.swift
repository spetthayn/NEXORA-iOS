import SwiftUI

/// Shared liquid-glass visual treatment.
struct GlassBackground: ViewModifier {
    var cornerRadius: CGFloat = NEXORARadius.lg
    var strong: Bool = false

    @Environment(\.accessibilityReduceTransparency) private var reduceTransparency
    @Environment(\.colorScheme) private var colorScheme

    func body(content: Content) -> some View {
        content
            .background {
                if reduceTransparency {
                    RoundedRectangle(cornerRadius: cornerRadius, style: .continuous)
                        .fill(NEXORAColors.secondaryBackground)
                } else {
                    RoundedRectangle(cornerRadius: cornerRadius, style: .continuous)
                        .fill(.ultraThinMaterial)
                        .overlay {
                            RoundedRectangle(cornerRadius: cornerRadius, style: .continuous)
                                .fill(strong ? NEXORAColors.glassFillStrong : NEXORAColors.glassFill)
                        }
                        .overlay {
                            RoundedRectangle(cornerRadius: cornerRadius, style: .continuous)
                                .strokeBorder(
                                    LinearGradient(
                                        colors: [
                                            NEXORAColors.glassHighlight,
                                            NEXORAColors.glassStroke.opacity(0.3),
                                            NEXORAColors.glassStrokeSubtle
                                        ],
                                        startPoint: .topLeading,
                                        endPoint: .bottomTrailing
                                    ),
                                    lineWidth: 0.8
                                )
                        }
                }
            }
    }
}

struct GlassCardBackground: ViewModifier {
    var cornerRadius: CGFloat = NEXORARadius.lg

    @Environment(\.accessibilityReduceTransparency) private var reduceTransparency

    func body(content: Content) -> some View {
        content
            .background {
                if reduceTransparency {
                    RoundedRectangle(cornerRadius: cornerRadius, style: .continuous)
                        .fill(NEXORAColors.secondaryBackground)
                } else {
                    RoundedRectangle(cornerRadius: cornerRadius, style: .continuous)
                        .fill(.thinMaterial)
                        .overlay {
                            RoundedRectangle(cornerRadius: cornerRadius, style: .continuous)
                                .strokeBorder(NEXORAColors.glassStrokeSubtle, lineWidth: 0.6)
                        }
                }
            }
            .clipShape(RoundedRectangle(cornerRadius: cornerRadius, style: .continuous))
            .shadow(color: NEXORAColors.glassShadow.opacity(0.35), radius: 12, y: 4)
    }
}

extension View {
    func glassPanel(cornerRadius: CGFloat = NEXORARadius.lg, strong: Bool = false) -> some View {
        modifier(GlassBackground(cornerRadius: cornerRadius, strong: strong))
    }

    func glassCard(cornerRadius: CGFloat = NEXORARadius.lg) -> some View {
        modifier(GlassCardBackground(cornerRadius: cornerRadius))
    }

    func glassPressable() -> some View {
        buttonStyle(GlassPressButtonStyle())
    }
}

struct GlassPressButtonStyle: ButtonStyle {
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .scaleEffect(configuration.isPressed && !reduceMotion ? 0.96 : 1)
            .opacity(configuration.isPressed ? 0.85 : 1)
            .animation(reduceMotion ? nil : .easeOut(duration: 0.12), value: configuration.isPressed)
    }
}
