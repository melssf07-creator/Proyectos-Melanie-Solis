import SwiftUI

/// Squircle lab icon with binary completion states.
/// Locked → Available (empty ring, pulse) → Completed (full ring + checkmark + stars).
struct GamifiedLabIcon: View {
    let module: LabModule
    let progress: LabProgress
    let size: CGFloat

    @State private var isAppearing = false
    @State private var isPulsing = false
    @State private var ringProgress: CGFloat = 0
    @State private var starsVisible = false
    @State private var checkmarkScale: CGFloat = 0

    init(module: LabModule, progress: LabProgress, size: CGFloat = AppTheme.Layout.nodeSize) {
        self.module = module
        self.progress = progress
        self.size = size
    }

    private var iconShape: RoundedRectangle {
        RoundedRectangle(cornerRadius: size * 0.22, style: .continuous)
    }

    var body: some View {
        ZStack {
            // ── 1. Drop shadow ──
            if !progress.isLocked {
                iconShape
                    .fill(module.color.opacity(0.4))
                    .frame(width: size, height: size)
                    .blur(radius: 4).offset(y: 5)
            }

            // ── 2. Outer glow (available = pulse, completed = steady) ──
            if !progress.isLocked {
                iconShape
                    .fill(module.color.opacity(
                        progress.isCompleted ? 0.3 : (isPulsing ? 0.45 : 0.15)
                    ))
                    .frame(width: size + (progress.isCompleted ? 16 : 20), height: size + (progress.isCompleted ? 16 : 20))
                    .blur(radius: progress.isCompleted ? 10 : 12)
                    .scaleEffect(progress.isCompleted ? 1.0 : (isPulsing ? 1.05 : 1.0))
            }

            // ── 3. Base fill ──
            iconShape
                .fill(
                    progress.isLocked
                        ? LinearGradient(colors: [module.color.opacity(0.35), module.color.opacity(0.15)], startPoint: .topLeading, endPoint: .bottomTrailing)
                        : LinearGradient(colors: [module.color.opacity(0.8), module.color], startPoint: .topLeading, endPoint: .bottomTrailing)
                )
                .frame(width: size, height: size)

            // ── 4. Background ring track ──
            iconShape
                .stroke(Color.white.opacity(0.15), lineWidth: 6)
                .frame(width: size, height: size)

            // ── 5. Progress ring (0% or 100%) ──
            if !progress.isLocked {
                iconShape
                    .trim(from: 0, to: ringProgress)
                    .stroke(
                        LinearGradient(colors: [.white, .white.opacity(0.5)], startPoint: .top, endPoint: .bottom),
                        style: StrokeStyle(lineWidth: 6, lineCap: .round)
                    )
                    .frame(width: size, height: size)
                    .rotationEffect(.degrees(-90))
            }

            // ── 6. Inner border ──
            iconShape
                .strokeBorder(Color.white.opacity(progress.isLocked ? 0.2 : 0.4), lineWidth: 1.5)
                .frame(width: size, height: size)

            // ── 7. Gloss (unlocked only) ──
            if !progress.isLocked {
                iconShape
                    .fill(LinearGradient(colors: [Color.white.opacity(0.5), Color.clear], startPoint: .top, endPoint: .center))
                    .frame(width: size, height: size)
                    .mask(
                        Rectangle()
                            .padding(.top, -size / 2)
                            .frame(height: size / 2)
                            .offset(y: -size / 4)
                    )
            }

            // ── 8. Icon ──
            if progress.isLocked {
                Image(systemName: "lock.fill")
                    .font(.system(size: size * 0.35, weight: .bold))
                    .foregroundStyle(.white.opacity(0.6))
            } else {
                Image(systemName: module.icon)
                    .font(.system(size: size * 0.4, weight: .bold))
                    .foregroundStyle(.white)
                    .shadow(color: .black.opacity(0.15), radius: 2, y: 2)
            }

            // ── 9. Stars ──
            if !progress.isLocked {
                HStack(spacing: 2) {
                    ForEach(0..<3, id: \.self) { i in
                        Image(systemName: "star.fill")
                            .font(.system(size: 9, weight: .bold))
                            .foregroundStyle(i < progress.stars ? Color.yellow : Color.white.opacity(0.4))
                            .shadow(color: i < progress.stars ? .orange.opacity(0.5) : .clear, radius: 2)
                            .scaleEffect(starsVisible && i < progress.stars ? 1.0 : (i < progress.stars ? 0.3 : 1.0))
                            .animation(
                                AppTheme.Animations.elastic.delay(0.6 + Double(i) * 0.12),
                                value: starsVisible
                            )
                    }
                }
                .padding(.horizontal, 6).padding(.vertical, 3)
                .background(Capsule().fill(Color.white.opacity(0.9)))
                .shadow(radius: 1)
                .offset(y: size / 2 - 2)
            }

            // ── 10. Checkmark badge (completed) ──
            if progress.isCompleted {
                ZStack {
                    Circle()
                        .fill(AppTheme.Colors.vibrantMint)
                        .frame(width: 24, height: 24)
                        .overlay(Circle().stroke(.white, lineWidth: 2))
                    Image(systemName: "checkmark")
                        .font(.system(size: 12, weight: .bold))
                        .foregroundStyle(.white)
                }
                .shadow(color: AppTheme.Colors.vibrantMint.opacity(0.5), radius: 4)
                .offset(x: size / 2.3, y: -size / 2.3)
                .scaleEffect(checkmarkScale)
            }
        }
        .scaleEffect(isAppearing ? 1.0 : 0.5)
        .opacity(isAppearing ? 1.0 : 0)
        .onAppear {
            // Entrance
            withAnimation(AppTheme.Animations.bouncy.delay(0.1)) {
                isAppearing = true
            }

            // Ring fill (0% or 100%)
            withAnimation(AppTheme.Animations.elastic.delay(0.3)) {
                ringProgress = progress.fraction
            }

            // Stars pop
            withAnimation(AppTheme.Animations.bouncy.delay(0.5)) {
                starsVisible = true
            }

            // Checkmark bounces in
            if progress.isCompleted {
                withAnimation(AppTheme.Animations.elastic.delay(0.7)) {
                    checkmarkScale = 1.0
                }
            }

            // Pulse for available (not completed) missions
            if !progress.isLocked && !progress.isCompleted {
                withAnimation(.easeInOut(duration: 2.0).repeatForever(autoreverses: true)) {
                    isPulsing = true
                }
            }
        }
    }
}
