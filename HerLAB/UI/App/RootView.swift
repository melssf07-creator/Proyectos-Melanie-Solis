
import SwiftUI

/// Vista raíz que controla la transición Splash → Home.
/// Única fuente de navegación de primer nivel.
struct RootView: View {
    @EnvironmentObject var gameManager: GamificationManager
    @State private var splashFinished = false

    var body: some View {
        ZStack {
            if splashFinished {
                HomeView()
                    .transition(.asymmetric(
                        insertion: .opacity.combined(with: .scale(scale: 1.02)),
                        removal: .opacity
                    ))
            } else {
                SplashScreenView(isActive: $splashFinished)
                    .transition(.opacity)
            }
        }
        .animation(.easeInOut(duration: 0.6), value: splashFinished)
    }
}
