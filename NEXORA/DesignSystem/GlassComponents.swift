import SwiftUI

// MARK: - Glass Panel

struct GlassPanel<Content: View>: View {
    var cornerRadius: CGFloat = NEXORARadius.lg
    var strong: Bool = false
    var padding: CGFloat = NEXORASpacing.md
    @ViewBuilder var content: () -> Content

    var body: some View {
        content()
            .padding(padding)
            .glassPanel(cornerRadius: cornerRadius, strong: strong)
    }
}

// MARK: - Icon button

struct GlassIconButton: View {
    let systemName: String
    var enabled: Bool = true
    var size: CGFloat = NEXORASize.iconButton
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            Image(systemName: systemName)
                .font(.system(size: size * 0.42, weight: .semibold))
                .foregroundStyle(enabled ? NEXORAColors.textPrimary : NEXORAColors.textTertiary)
                .frame(width: size, height: size)
                .contentShape(Rectangle())
        }
        .buttonStyle(GlassPressButtonStyle())
        .disabled(!enabled)
        .accessibilityAddTraits(.isButton)
    }
}

// MARK: - Text button on glass

struct GlassButton: View {
    let title: String
    var systemImage: String? = nil
    var role: ButtonRole? = nil
    let action: () -> Void

    var body: some View {
        Button(role: role, action: action) {
            HStack(spacing: NEXORASpacing.xs) {
                if let systemImage {
                    Image(systemName: systemImage)
                }
                Text(title)
                    .font(NEXORATypography.buttonSmall)
            }
            .foregroundStyle(role == .destructive ? NEXORAColors.error : NEXORAColors.textPrimary)
            .padding(.horizontal, NEXORASpacing.md)
            .padding(.vertical, NEXORASpacing.sm)
            .glassPanel(cornerRadius: NEXORARadius.md, strong: true)
        }
        .buttonStyle(GlassPressButtonStyle())
    }
}

// MARK: - Search / address field chrome

struct GlassSearchFieldChrome<Content: View>: View {
    @ViewBuilder var content: () -> Content

    var body: some View {
        content()
            .padding(.horizontal, NEXORASpacing.sm)
            .padding(.vertical, NEXORASpacing.xs + 2)
            .frame(minHeight: NEXORASize.addressBarHeight)
            .glassPanel(cornerRadius: NEXORARadius.lg, strong: true)
    }
}

// MARK: - Floating toolbar container

struct GlassToolbar<Content: View>: View {
    @ViewBuilder var content: () -> Content

    var body: some View {
        content()
            .padding(.horizontal, NEXORASpacing.md)
            .padding(.vertical, NEXORASpacing.sm)
            .frame(maxWidth: .infinity)
            .background {
                Rectangle()
                    .fill(.ultraThinMaterial)
                    .overlay(alignment: .top) {
                        Rectangle()
                            .fill(NEXORAColors.glassStrokeSubtle)
                            .frame(height: 0.5)
                    }
                    .ignoresSafeArea(edges: .bottom)
            }
    }
}

// MARK: - Error / hint banner

struct GlassBanner: View {
    let message: String
    var icon: String = "exclamationmark.triangle.fill"
    var tint: Color = NEXORAColors.warning
    let onDismiss: () -> Void
    var onRetry: (() -> Void)? = nil

    var body: some View {
        HStack(alignment: .center, spacing: NEXORASpacing.sm) {
            Image(systemName: icon)
                .foregroundStyle(tint)
            Text(message)
                .font(NEXORATypography.caption)
                .foregroundStyle(NEXORAColors.textPrimary)
                .frame(maxWidth: .infinity, alignment: .leading)
            if let onRetry {
                Button("Retry", action: onRetry)
                    .font(NEXORATypography.buttonSmall)
                    .foregroundStyle(NEXORAColors.brandPrimary)
            }
            Button(action: onDismiss) {
                Image(systemName: "xmark.circle.fill")
                    .foregroundStyle(NEXORAColors.textSecondary)
            }
            .accessibilityLabel("Dismiss")
        }
        .padding(.horizontal, NEXORASpacing.md)
        .padding(.vertical, NEXORASpacing.sm)
        .background {
            Rectangle().fill(.thinMaterial)
        }
        .transition(.move(edge: .top).combined(with: .opacity))
    }
}

// MARK: - Section header for sheets

struct GlassSectionHeader: View {
    let title: String
    var body: some View {
        Text(title)
            .font(NEXORATypography.caption)
            .foregroundStyle(NEXORAColors.textSecondary)
            .textCase(.uppercase)
            .tracking(0.6)
    }
}
