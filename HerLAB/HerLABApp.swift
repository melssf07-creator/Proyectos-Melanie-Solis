import SwiftUI

@main
struct HerLABApp: App {
    @StateObject private var gameManager = GamificationManager()
    
    // 1. Controla si el Splash ya terminó su animación
    @State private var splashFinished = false
    
    // 2. Controla si la niña ya vio el Onboarding (se guarda para siempre)
    @AppStorage("hasCompletedOnboarding") var hasCompletedOnboarding: Bool = false

    var body: some Scene {
        WindowGroup {
            ZStack {
                // Estado 1: Splash Screen
                if !splashFinished {
                    SplashScreenView(isActive: $splashFinished)
                        .transition(.opacity)
                }
                // Estado 2: Home View + Onboarding Overlay
                else {
                    HomeView()
                        .environmentObject(gameManager)
                        .overlay {
                            // Si NO ha completado el onboarding, mostramos las tarjetas sobre el Home
                            if !hasCompletedOnboarding {
                                OnboardingOverlayView(hasCompleted: $hasCompletedOnboarding)
                                    .transition(.opacity.combined(with: .scale(scale: 1.05)))
                            }
                        }
                }
            }
            // Animación suave para la transición del Splash al Home
            .animation(.easeInOut(duration: 0.8), value: splashFinished)
            // Animación suave cuando desaparece el Onboarding
            .animation(.easeInOut(duration: 0.6), value: hasCompletedOnboarding)
        }
    }
}
