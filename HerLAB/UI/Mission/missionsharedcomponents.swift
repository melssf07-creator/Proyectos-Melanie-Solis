import SwiftUI

// ═══════════════════════════════════════════════════════════════
// MARK: - MissionSharedComponents
// Single source of truth for components used across missions.
// DO NOT redeclare these in SpaceMissionIntroView or AdeleMissionIntroView.
// ═══════════════════════════════════════════════════════════════


// ── PulsingIcon ─────────────────────────────────────────────────

struct PulsingIcon: View {
    let icon: String
    let colors: [Color]
    @State private var pulse = false

    var body: some View {
        ZStack {
            Circle()
                .fill(colors.first?.opacity(0.12) ?? .clear)
                .frame(width: 110, height: 110)
                .blur(radius: 18)
                .scaleEffect(pulse ? 1.15 : 0.9)
            Image(systemName: icon)
                .font(.system(size: 52, weight: .medium))
                .foregroundStyle(
                    LinearGradient(colors: colors, startPoint: .topLeading, endPoint: .bottomTrailing)
                )
                .shadow(color: colors.first?.opacity(0.4) ?? .clear, radius: 12)
                .scaleEffect(pulse ? 1.04 : 1.0)
        }
        .fixedSize()
        .onAppear {
            withAnimation(.easeInOut(duration: 2).repeatForever(autoreverses: true)) {
                pulse = true
            }
        }
    }
}


// ── FloatingIconBubble ──────────────────────────────────────────

struct FloatingIconBubble: View {
    let icon: String
    let color: Color
    @State private var floatOffset: CGFloat = 0

    var body: some View {
        ZStack {
            Circle().fill(color.opacity(0.1)).frame(width: 80, height: 80).blur(radius: 12)
            Circle().fill(Color.white.opacity(0.85)).frame(width: 64, height: 64)
            Circle().stroke(color.opacity(0.35), lineWidth: 1.5).frame(width: 64, height: 64)
            Image(systemName: icon)
                .font(.system(size: 26, weight: .medium))
                .foregroundStyle(color)
                .shadow(color: color.opacity(0.5), radius: 6)
        }
        .fixedSize()
        .offset(y: floatOffset)
        .onAppear {
            withAnimation(.easeInOut(duration: 2.5).repeatForever(autoreverses: true)) {
                floatOffset = -6
            }
        }
    }
}


// ── CleanFactCard ───────────────────────────────────────────────

struct CleanFactCard: View {
    let label: String
    let icon: String
    let color: Color
    let text: String
    var source: String? = nil

    @State private var isFloating = false

    var body: some View {
        VStack(alignment: .leading, spacing: 14) {
            HStack(spacing: 6) {
                Image(systemName: icon).font(.system(size: 13, weight: .bold))
                Text(label)
                    .font(.system(size: 11, weight: .black, design: .rounded))
                    .tracking(1.5)
            }
            .foregroundStyle(color)
            .padding(.horizontal, 12).padding(.vertical, 6)
            .background(color.opacity(0.08))
            .clipShape(Capsule())

            Text(text)
                .font(AppTheme.Fonts.body)
                .foregroundStyle(AppTheme.Colors.textPrimary)
                .lineSpacing(4)
                .fixedSize(horizontal: false, vertical: true)

            if let source {
                HStack {
                    Spacer()
                    Text("— \(source)")
                        .font(AppTheme.Fonts.caption2).fontWeight(.bold)
                        .foregroundStyle(AppTheme.Colors.textSecondary)
                }
            }
        }
        .padding(20)
        .background(Color.white.opacity(0.75)).background(.ultraThinMaterial)
        .clipShape(RoundedRectangle(cornerRadius: AppTheme.Layout.radius, style: .continuous))
        .overlay(RoundedRectangle(cornerRadius: AppTheme.Layout.radius).stroke(Color.white.opacity(0.55), lineWidth: 1))
        .shadow(color: color.opacity(0.1), radius: 14, y: 6)
        .offset(y: isFloating ? -4 : 4)
        .frame(maxWidth: 360)
        .onAppear {
            withAnimation(.easeInOut(duration: 3).repeatForever(autoreverses: true)) {
                isFloating.toggle()
            }
        }
    }
}


// ── CinematicNarrativeModifier ──────────────────────────────────

struct CinematicNarrativeModifier: ViewModifier {
    let color: Color
    let slideEdge: Edge

    func body(content: Content) -> some View {
        content
            .frame(maxWidth: .infinity)
            .padding(.horizontal, AppTheme.Layout.padding)
            .scrollTransition { content, phase in
                content
                    .opacity(phase.isIdentity ? 1 : 0)
                    .scaleEffect(phase.isIdentity ? 1 : 0.94)
                    .offset(
                        x: slideEdge == .leading ? (phase.isIdentity ? 0 : -50) :
                           (slideEdge == .trailing ? (phase.isIdentity ? 0 : 50) : 0),
                        y: slideEdge == .bottom ? (phase.isIdentity ? 0 : 40) : 0
                    )
            }
    }
}
