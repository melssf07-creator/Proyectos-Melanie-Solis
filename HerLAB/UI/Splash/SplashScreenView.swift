import SwiftUI

/// Splash Screen with floating particles, typewriter motivational quote,
/// and cinematic transition to Home.
struct SplashScreenView: View {
    @Binding var isActive: Bool

    // Animation phases
    @State private var showLogo = false
    @State private var showTitle = false
    @State private var showTagline = false
    @State private var showQuote = false
    @State private var pulseGlow = false
    @State private var particlesVisible = false

    // Typewriter
    @State private var displayedQuote = ""
    private let fullQuote = "The future belongs to those who believe in the beauty of their dreams."
    private let quoteAuthor = "— Eleanor Roosevelt"

    var body: some View {
        ZStack {
            // Animated gradient background
            backgroundLayer

            // Floating particles
            particlesLayer

            // Central content
            VStack(spacing: 16) {
                Spacer()

                // Main icon with glow
                logoView

                // Title
                if showTitle {
                    Text("HerLAB")
                        .font(.system(size: 42, weight: .bold, design: .rounded))
                        .foregroundStyle(
                            LinearGradient(
                                colors: [AppTheme.Colors.vibrantPink, AppTheme.Colors.vibrantLilac],
                                startPoint: .leading,
                                endPoint: .trailing
                            )
                        )
                        .transition(.asymmetric(
                            insertion: .scale(scale: 0.8).combined(with: .opacity),
                            removal: .opacity
                        ))
                }

                // Subtitle
                if showTagline {
                    Text("Science for brilliant girls")
                        .font(AppTheme.Fonts.headline)
                        .foregroundStyle(AppTheme.Colors.textSecondary)
                        .transition(.opacity.combined(with: .offset(y: 10)))
                }

                Spacer()

                // Motivational quote with typewriter
                if showQuote {
                    VStack(spacing: 8) {
                        Text("\"" + displayedQuote + "\"")
                            .font(AppTheme.Fonts.body)
                            .italic()
                            .foregroundStyle(AppTheme.Colors.textPrimary.opacity(0.8))
                            .multilineTextAlignment(.center)
                            .frame(minHeight: 50)

                        if displayedQuote.count == fullQuote.count {
                            Text(quoteAuthor)
                                .font(AppTheme.Fonts.caption2)
                                .foregroundStyle(AppTheme.Colors.vibrantLilac)
                                .transition(.opacity)
                        }
                    }
                    .padding(.horizontal, 40)
                    .transition(.opacity.combined(with: .offset(y: 20)))
                }

                Spacer()
                    .frame(height: 60)
            }
        }
        .onAppear(perform: startAnimationSequence)
    }

    // MARK: - Subviews

    private var backgroundLayer: some View {
        ZStack {
            AppTheme.Colors.backgroundGradient
                .ignoresSafeArea()

            // Decorative orbits
            Circle()
                .stroke(AppTheme.Colors.vibrantPink.opacity(0.08), lineWidth: 1)
                .frame(width: 300, height: 300)
                .rotationEffect(.degrees(pulseGlow ? 360 : 0))
                .animation(.linear(duration: 20).repeatForever(autoreverses: false), value: pulseGlow)

            Circle()
                .stroke(AppTheme.Colors.vibrantLilac.opacity(0.06), lineWidth: 1)
                .frame(width: 450, height: 450)
                .rotationEffect(.degrees(pulseGlow ? -360 : 0))
                .animation(.linear(duration: 30).repeatForever(autoreverses: false), value: pulseGlow)
        }
    }

    private var particlesLayer: some View {
        ZStack {
            if particlesVisible {
                ForEach(0..<18, id: \.self) { i in
                    FloatingParticle(index: i)
                }
            }
        }
    }

    private var logoView: some View {
        ZStack {
            // Glow behind icon
            Circle()
                .fill(
                    RadialGradient(
                        colors: [AppTheme.Colors.vibrantPink.opacity(0.3), Color.clear],
                        center: .center,
                        startRadius: 20,
                        endRadius: pulseGlow ? 80 : 60
                    )
                )
                .frame(width: 160, height: 160)
                .animation(.easeInOut(duration: 2).repeatForever(autoreverses: true), value: pulseGlow)

            // Icon
            Image(systemName: "atom")
                .font(.system(size: 72, weight: .light))
                .foregroundStyle(
                    LinearGradient(
                        colors: [AppTheme.Colors.vibrantPink, AppTheme.Colors.vibrantLilac],
                        startPoint: .topLeading,
                        endPoint: .bottomTrailing
                    )
                )
                .shadow(color: AppTheme.Colors.vibrantPink.opacity(0.3), radius: 20)
        }
        .scaleEffect(showLogo ? 1.0 : 0.3)
        .opacity(showLogo ? 1.0 : 0)
    }

    // MARK: - Animation Sequence

    private func startAnimationSequence() {
        // T = 0.0s: Particles and glow
        withAnimation(.easeOut(duration: 0.8)) {
            particlesVisible = true
            pulseGlow = true
        }

        // T = 0.3s: Logo appears
        withAnimation(AppTheme.Animations.elastic.delay(0.3)) {
            showLogo = true
        }

        // T = 0.8s: Title
        withAnimation(AppTheme.Animations.bouncy.delay(0.8)) {
            showTitle = true
        }

        // T = 1.2s: Subtitle
        withAnimation(AppTheme.Animations.smooth.delay(1.2)) {
            showTagline = true
        }

        // T = 1.6s: Motivational quote (typewriter)
        DispatchQueue.main.asyncAfter(deadline: .now() + 1.6) {
            withAnimation { showQuote = true }
            typewriterEffect()
        }

        // T = 4.5s: Transition to Home
        DispatchQueue.main.asyncAfter(deadline: .now() + 4.5) {
            HapticManager.shared.playSuccess()
            withAnimation(.easeInOut(duration: 0.6)) {
                isActive = true
            }
        }
    }

    private func typewriterEffect() {
        displayedQuote = ""
        for (index, char) in fullQuote.enumerated() {
            DispatchQueue.main.asyncAfter(deadline: .now() + Double(index) * 0.035) {
                displayedQuote += String(char)
            }
        }
    }
}

// MARK: - FloatingParticle

/// Individual floating particle with organic random movement.
private struct FloatingParticle: View {
    let index: Int

    @State private var isFloating = false

    private var size: CGFloat { CGFloat.random(in: 4...12) }
    private var xOffset: CGFloat { CGFloat.random(in: -180...180) }
    private var yStart: CGFloat { CGFloat.random(in: -350...350) }
    private var duration: Double { Double.random(in: 4...8) }
    private var delay: Double { Double.random(in: 0...2) }

    private var particleColor: Color {
        let colors: [Color] = [
            AppTheme.Colors.vibrantPink,
            AppTheme.Colors.vibrantLilac,
            AppTheme.Colors.vibrantMint,
            AppTheme.Colors.vibrantOrange
        ]
        return colors[index % colors.count]
    }

    var body: some View {
        Circle()
            .fill(particleColor.opacity(Double.random(in: 0.15...0.4)))
            .frame(width: size, height: size)
            .offset(
                x: xOffset + (isFloating ? CGFloat.random(in: -30...30) : 0),
                y: yStart + (isFloating ? -40 : 40)
            )
            .blur(radius: size > 8 ? 1 : 0)
            .onAppear {
                withAnimation(
                    .easeInOut(duration: duration)
                    .repeatForever(autoreverses: true)
                    .delay(delay)
                ) {
                    isFloating = true
                }
            }
    }
}
