import SwiftUI

// ═══════════════════════════════════════════════════════════════
// MARK: - GlassCard (Cristalino para resaltar fondo)
// ═══════════════════════════════════════════════════════════════

struct GlassCard<Content: View>: View {
    var padding: CGFloat = AppTheme.Layout.padding
    let content: Content

    init(padding: CGFloat = AppTheme.Layout.padding, @ViewBuilder content: () -> Content) {
        self.padding = padding
        self.content = content()
    }

    var body: some View {
        content
            .padding(padding)
            .background(.ultraThinMaterial)
            .background(AppTheme.Colors.glassCard)
            .clipShape(RoundedRectangle(cornerRadius: AppTheme.Layout.radius, style: .continuous))
            .overlay(
                RoundedRectangle(cornerRadius: AppTheme.Layout.radius, style: .continuous)
                    .stroke(AppTheme.Colors.glassBorder, lineWidth: 1.5)
            )
            .shadow(color: AppTheme.Colors.glassShadow, radius: 15, y: 8)
    }
}

// ═══════════════════════════════════════════════════════════════
// MARK: - CleanBackgroundView (BOLITAS MUY CLARAS Y VIBRANTES)
// ═══════════════════════════════════════════════════════════════

struct CleanBackgroundView: View {
    var body: some View {
        ZStack {
            // 1. Fondo base suave
            AppTheme.Colors.backgroundGradient
                .ignoresSafeArea()

            // 2. Orbes de luz (ALTA VISIBILIDAD)
            GeometryReader { geo in
                // Orbe Cyan/Agua (Arriba Izquierda)
                Circle()
                    .fill(AppTheme.Colors.vibrantCyan.opacity(0.7)) // Opacidad MUY ALTA
                    .frame(width: geo.size.width * 0.9)
                    .blur(radius: 80) // Menos blur para que se vea más definido
                    .offset(x: -geo.size.width * 0.3, y: -geo.size.height * 0.2)

                // Orbe Rosa Fucsia (Abajo Derecha)
                Circle()
                    .fill(AppTheme.Colors.vibrantPink.opacity(0.65)) // Opacidad MUY ALTA
                    .frame(width: geo.size.width * 0.8)
                    .blur(radius: 90)
                    .offset(x: geo.size.width * 0.3, y: geo.size.height * 0.6)

                // Orbe Violeta (Centro Derecha)
                Circle()
                    .fill(AppTheme.Colors.vibrantLilac.opacity(0.6)) // Opacidad MUY ALTA
                    .frame(width: geo.size.width * 0.6)
                    .blur(radius: 70)
                    .offset(x: geo.size.width * 0.4, y: geo.size.height * 0.1)
                
                // Orbe Menta Neón (Abajo Izquierda)
                Circle()
                    .fill(AppTheme.Colors.vibrantMint.opacity(0.6)) // Opacidad MUY ALTA
                    .frame(width: geo.size.width * 0.7)
                    .blur(radius: 80)
                    .offset(x: -geo.size.width * 0.3, y: geo.size.height * 0.5)
            }
            .ignoresSafeArea()
        }
    }
}

// ═══════════════════════════════════════════════════════════════
// MARK: - StandardHeader (Sin cambios)
// ═══════════════════════════════════════════════════════════════
struct StandardHeader: View {
    let title: String
    var subtitle: String? = nil
    let color: Color
    let onBack: () -> Void

    var body: some View {
        HStack(spacing: 12) {
            Button {
                HapticManager.shared.playTap()
                onBack()
            } label: {
                Image(systemName: "arrow.left")
                    .font(.title3.bold())
                    .foregroundStyle(AppTheme.Colors.deepPurple)
                    .frame(width: 44, height: 44)
                    .background(.ultraThinMaterial)
                    .background(Color.white.opacity(0.9))
                    .clipShape(Circle())
                    .shadow(color: Color.black.opacity(0.1), radius: 5, y: 2)
            }

            VStack(alignment: .leading, spacing: 2) {
                Text(title)
                    .font(AppTheme.Fonts.headline)
                    .foregroundStyle(AppTheme.Colors.textPrimary)
                if let sub = subtitle {
                    Text(sub)
                        .font(AppTheme.Fonts.caption2)
                        .foregroundStyle(AppTheme.Colors.textSecondary)
                }
            }
            Spacer()
        }
        .padding(.horizontal, AppTheme.Layout.padding)
        .padding(.vertical, AppTheme.Layout.paddingSmall)
    }
}

// ═══════════════════════════════════════════════════════════════
// MARK: - PrimaryButton (Sin cambios)
// ═══════════════════════════════════════════════════════════════

struct PrimaryButton: View {
    let title: String
    var icon: String? = nil
    let color: Color
    let action: () -> Void

    var body: some View {
        Button {
            HapticManager.shared.impact(.medium)
            action()
        } label: {
            HStack(spacing: 8) {
                Text(title).fontWeight(.bold)
                if let icon { Image(systemName: icon) }
            }
            .font(AppTheme.Fonts.headline)
            .foregroundStyle(.white)
            .frame(maxWidth: .infinity)
            .padding(.vertical, 18)
            .background(
                LinearGradient(
                    colors: [color, color.opacity(0.8)],
                    startPoint: .topLeading,
                    endPoint: .bottomTrailing
                )
            )
            .clipShape(RoundedRectangle(cornerRadius: AppTheme.Layout.radius, style: .continuous))
            .shadow(color: color.opacity(0.4), radius: 10, y: 5)
        }
        .buttonStyle(ScaleButtonStyle())
    }
}

// ═══════════════════════════════════════════════════════════════
// MARK: - ScaleButtonStyle (Sin cambios)
// ═══════════════════════════════════════════════════════════════

struct ScaleButtonStyle: ButtonStyle {
    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .scaleEffect(configuration.isPressed ? 0.95 : 1.0)
            .opacity(configuration.isPressed ? 0.9 : 1.0)
            .animation(.spring(response: 0.3, dampingFraction: 0.7), value: configuration.isPressed)
    }
}

// ═══════════════════════════════════════════════════════════════
// MARK: - BigIcon (Sin cambios)
// ═══════════════════════════════════════════════════════════════

struct BigIcon: View {
    let icon: String
    let color: Color

    var body: some View {
        Image(systemName: icon)
            .font(.system(size: 44))
            .foregroundStyle(.white)
            .frame(width: 88, height: 88)
            .background(
                Circle()
                    .fill(
                        LinearGradient(
                            colors: [color, color.opacity(0.6)],
                            startPoint: .topLeading,
                            endPoint: .bottomTrailing
                        )
                    )
            )
            .shadow(color: color.opacity(0.4), radius: 10, y: 5)
    }
}

// ═══════════════════════════════════════════════════════════════
// MARK: - AvatarView (Sin cambios)
// ═══════════════════════════════════════════════════════════════

struct AvatarView: View {
    let avatar: String
    let isEmoji: Bool
    var size: CGFloat = 44

    var body: some View {
        ZStack {
            Circle()
                .fill(Color.white)
                .frame(width: size, height: size)
                .overlay(
                    Circle()
                        .stroke(AppTheme.Colors.vibrantLilac.opacity(0.5), lineWidth: 2)
                )
                .shadow(color: Color.black.opacity(0.1), radius: 5)

            if isEmoji {
                Text(avatar)
                    .font(.system(size: size * 0.6))
            } else {
                Image(systemName: avatar)
                    .font(.system(size: size * 0.55))
                    .foregroundStyle(AppTheme.Colors.vibrantLilac)
            }
        }
    }
}

// ═══════════════════════════════════════════════════════════════
// MARK: - GlassTextField (Sin cambios)
// ═══════════════════════════════════════════════════════════════

struct GlassTextField: View {
    let placeholder: String
    @Binding var text: String
    var axis: Axis = .horizontal
    var lineLimit: ClosedRange<Int>? = nil

    var body: some View {
        Group {
            if let lineLimit, axis == .vertical {
                TextField(placeholder, text: $text, axis: .vertical)
                    .lineLimit(lineLimit)
            } else {
                TextField(placeholder, text: $text)
            }
        }
        .font(AppTheme.Fonts.headline)
        .foregroundStyle(AppTheme.Colors.textPrimary)
        .tint(AppTheme.Colors.vibrantPink)
        .padding()
        .background(Color.white)
        .clipShape(RoundedRectangle(cornerRadius: AppTheme.Layout.radius, style: .continuous))
        .overlay(
            RoundedRectangle(cornerRadius: AppTheme.Layout.radius, style: .continuous)
                .stroke(AppTheme.Colors.vibrantLilac.opacity(0.4), lineWidth: 1.5)
        )
        .shadow(color: Color.black.opacity(0.08), radius: 6, y: 3)
    }
}
