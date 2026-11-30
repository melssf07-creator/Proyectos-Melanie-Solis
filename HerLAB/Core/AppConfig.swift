import SwiftUI

// MARK: - AppTheme
// Ajustes de Tipografía (Equilibrada) y Colores (Soft High Contrast)

struct AppTheme {

    // MARK: Colors
    struct Colors {
        // Colores Vibrantes (Sin cambios)
        static let vibrantPink   = Color(red: 0.9,  green: 0.2,  blue: 0.5)
        static let vibrantLilac  = Color(red: 0.65, green: 0.35, blue: 0.9)
        static let vibrantMint   = Color(red: 0.2,  green: 0.8,  blue: 0.7)
        static let vibrantOrange = Color(red: 1.0,  green: 0.55, blue: 0.2)
        static let vibrantCyan   = Color(red: 0.2,  green: 0.7,  blue: 0.9)
        static let vibrantBlue   = Color(red: 0.2,  green: 0.4,  blue: 0.85)

        // Acentos
        static let deepPurple    = Color(red: 0.3,  green: 0.1,  blue: 0.5)
        static let neonPink      = Color(red: 0.9,  green: 0.1,  blue: 0.4)
        static let darkViolet    = Color(red: 0.15, green: 0.05, blue: 0.3)

        // CORRECCIÓN DE TEXTO (El punto medio perfecto)
        // No es negro puro (que se ve tosco), es un gris plomo muy oscuro.
        // Se lee perfecto pero se ve elegante.
        static let textPrimary   = Color(red: 0.12, green: 0.12, blue: 0.18)
        
        // Un gris medio-oscuro para subtítulos, con buen contraste
        static let textSecondary = Color(red: 0.35, green: 0.35, blue: 0.40)

        // Fondos
        static let backgroundGradient = LinearGradient(
            colors: [
                Color(red: 0.96, green: 0.92, blue: 1.0),
                Color(red: 0.90, green: 0.98, blue: 1.0),
            ],
            startPoint: .topLeading,
            endPoint: .bottomTrailing
        )

        // Glassmorphism
        static let glassWhite   = Color.white.opacity(0.3)
        static let glassBorder  = Color.white.opacity(0.5)
        static let glassShadow  = Color(red: 0.2, green: 0.0, blue: 0.4).opacity(0.12)
        static let glassCard    = Color.white.opacity(0.5)
    }

    struct Fonts {
        // Bajamos de .black/.heavy a .bold para que no se vea tosco
        static let largeTitle  = Font.system(size: 34, weight: .bold, design: .rounded)
        static let headerLarge = Font.system(size: 28, weight: .bold, design: .rounded)
        static let headerSmall = Font.system(size: 22, weight: .bold, design: .rounded)
        
        // Headline y Body ajustados
        static let headline    = Font.system(size: 17, weight: .semibold, design: .rounded)
        
        // Body en .medium es el estándar de oro de Apple (ni muy fino, ni muy gordo)
        static let body        = Font.system(size: 16, weight: .medium, design: .rounded)
        
        static let caption     = Font.system(size: 14, weight: .medium,  design: .rounded)
        static let caption2    = Font.system(size: 12, weight: .regular, design: .rounded)
        static let micro       = Font.system(size: 10, weight: .bold,  design: .rounded)
    }

    // MARK: Layout (Sin cambios)
    struct Layout {
        static let radius: CGFloat       = 24
        static let radiusSmall: CGFloat  = 14
        static let radiusLarge: CGFloat  = 32
        static let padding: CGFloat      = 24
        static let paddingSmall: CGFloat = 12
        
        static let nodeSize: CGFloat     = 100
        static let iconCornerRadius: CGFloat = 22
        static let nodeSpacing: CGFloat  = 75
    }

    struct Animations {
        static let bouncy    = Animation.spring(response: 0.5, dampingFraction: 0.7)
        static let smooth    = Animation.easeInOut(duration: 0.35)
        static let snappy    = Animation.spring(response: 0.3, dampingFraction: 0.8)
        static let slow      = Animation.easeInOut(duration: 0.8)
        static let elastic   = Animation.spring(response: 0.6, dampingFraction: 0.55)
    }
}
