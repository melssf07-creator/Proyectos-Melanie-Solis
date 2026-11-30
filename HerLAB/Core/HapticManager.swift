import SwiftUI

// MARK: - HapticManager
// Singleton para retroalimentación háptica en toda la app.
// Uso: HapticManager.shared.impact(.medium)

final class HapticManager {
    static let shared = HapticManager()
    private init() {}

    // Impacto general (botones, selecciones)
    func impact(_ style: UIImpactFeedbackGenerator.FeedbackStyle) {
        let generator = UIImpactFeedbackGenerator(style: style)
        generator.prepare()
        generator.impactOccurred()
    }

    // Notificación (éxito, error, advertencia)
    func notification(_ type: UINotificationFeedbackGenerator.FeedbackType) {
        let generator = UINotificationFeedbackGenerator()
        generator.prepare()
        generator.notificationOccurred(type)
    }

    // Selección (tabs, pickers, toggles)
    func selection() {
        let generator = UISelectionFeedbackGenerator()
        generator.prepare()
        generator.selectionChanged()
    }

    // — Métodos de conveniencia para eventos del juego —

    func playSuccess() {
        notification(.success)
    }

    func playLevelUp() {
        // Patrón doble para sentir la "subida"
        DispatchQueue.main.async {
            self.impact(.heavy)
        }
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.15) {
            self.notification(.success)
        }
    }

    func playUnlock() {
        impact(.rigid)
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.1) {
            self.impact(.soft)
        }
    }

    func playError() {
        notification(.error)
    }

    func playTap() {
        impact(.light)
    }

    func playToggle() {
        selection()
    }
}
