import SwiftUI

/// Glassmorphism floating card — binary completion display.
/// Bar fills with module color when complete (like the old 5/5 style).
struct ProgressInfoCard: View {
    let module: LabModule
    let progress: LabProgress

    @State private var animatedFraction: Double = 0

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            // Label
            Text("PROGRESS")
                .font(AppTheme.Fonts.micro)
                .tracking(1.5)
                .foregroundStyle(AppTheme.Colors.textSecondary)

            // Stars
            HStack(spacing: 3) {
                ForEach(0..<3, id: \.self) { i in
                    Image(systemName: i < progress.stars ? "star.fill" : "star")
                        .font(.system(size: 12, weight: .bold))
                        .foregroundStyle(i < progress.stars ? .yellow : Color.white.opacity(0.2))
                        .shadow(color: i < progress.stars ? .orange.opacity(0.5) : .clear, radius: 2)
                }
            }

            // Status text (binary, but styled like old "5/5 Projects")
            Text(statusText)
                .font(AppTheme.Fonts.caption)
                .fontWeight(.bold)
                .foregroundStyle(AppTheme.Colors.textPrimary)

            // Progress bar — fills with MODULE COLOR when complete
            GeometryReader { geo in
                ZStack(alignment: .leading) {
                    Capsule()
                        .fill(Color.white.opacity(0.1))
                        .frame(height: 6)

                    Capsule()
                        .fill(
                            LinearGradient(
                                colors: [module.color, module.color.opacity(0.6)],
                                startPoint: .leading, endPoint: .trailing
                            )
                        )
                        .frame(width: max(0, geo.size.width * animatedFraction), height: 6)
                        .shadow(color: module.color.opacity(0.5), radius: 4)
                }
            }
            .frame(height: 6)
        }
        .padding(.horizontal, 14)
        .padding(.vertical, 12)
        .frame(width: 140)
        .background(
            RoundedRectangle(cornerRadius: AppTheme.Layout.radiusSmall, style: .continuous)
                .fill(.ultraThinMaterial)
                .background(
                    RoundedRectangle(cornerRadius: AppTheme.Layout.radiusSmall, style: .continuous)
                        .fill(AppTheme.Colors.glassCard)
                )
        )
        .overlay(
            RoundedRectangle(cornerRadius: AppTheme.Layout.radiusSmall, style: .continuous)
                .stroke(AppTheme.Colors.glassBorder, lineWidth: 1)
        )
        .shadow(color: AppTheme.Colors.glassShadow, radius: 10, y: 5)
        .onAppear {
            withAnimation(AppTheme.Animations.elastic.delay(0.3)) {
                animatedFraction = progress.fraction
            }
        }
    }

    private var statusText: String {
        if progress.isLocked {
            return "Locked"
        } else if progress.isCompleted {
            return "\(progress.completed)/\(progress.total) Complete!"
        } else {
            return "0/\(progress.total) Projects"
        }
    }
}
