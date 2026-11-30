import SwiftUI
import ARKit
import SceneKit
import AVFoundation

// ═══════════════════════════════════════════════════════════════
// MARK: - SkyCaptureView v3.0 — Clean Lab HIG Overhaul
// ═══════════════════════════════════════════════════════════════
//
// HIG FIXES:
// ✅ Permission/loading screens use CleanBackgroundView (not black)
// ✅ AppTheme.Fonts everywhere
// ✅ PrimaryButton for settings CTA
// ✅ Glass overlays on AR view
// ✅ Same AR capture functionality (ARScannerRepresentable unchanged)

struct SkyCaptureView: View {
    @Environment(\.dismiss) var dismiss
    var onComplete: (() -> Void)? = nil

    @State private var cameraPermission: CameraPermission = .unknown
    @State private var hasCapturedPhoto = false
    @State private var capturedImage: UIImage? = nil
    @State private var triggerCapture = false
    @State private var captureScale: CGFloat = 0.5

    enum CameraPermission { case unknown, granted, denied }

    var body: some View {
        ZStack {
            // HIG FIX: Non-AR screens get Clean Lab, AR gets dark for contrast
            if cameraPermission == .granted {
                Color.black.ignoresSafeArea()
            } else {
                CleanBackgroundView()
            }

            switch cameraPermission {
            case .unknown: loadingView
            case .denied: permissionDeniedView
            case .granted:
                ARScannerRepresentable(triggerCapture: $triggerCapture) { image in
                    HapticManager.shared.playSuccess()
                    capturedImage = image
                    withAnimation(AppTheme.Animations.elastic) {
                        hasCapturedPhoto = true
                        captureScale = 1.0
                    }
                }
                .ignoresSafeArea()
                .accessibilityHidden(true)

                if hasCapturedPhoto {
                    Color.black.opacity(0.55).ignoresSafeArea().transition(.opacity)
                }

                captureOverlayUI
            }
        }
        .onAppear { requestCameraPermission() }
    }

    private func requestCameraPermission() {
        switch AVCaptureDevice.authorizationStatus(for: .video) {
        case .authorized:
            cameraPermission = .granted
        case .notDetermined:
            AVCaptureDevice.requestAccess(for: .video) { granted in
                DispatchQueue.main.async {
                    withAnimation(AppTheme.Animations.smooth) {
                        cameraPermission = granted ? .granted : .denied
                    }
                }
            }
        case .denied, .restricted:
            cameraPermission = .denied
        @unknown default:
            cameraPermission = .denied
        }
    }

    // ══════════════════════════════════════════════════════════
    // MARK: - Loading (Clean Lab)
    // ══════════════════════════════════════════════════════════

    private var loadingView: some View {
        VStack(spacing: 20) {
            ProgressView()
                .progressViewStyle(.circular)
                .tint(AppTheme.Colors.vibrantPink)
                .scaleEffect(1.3)
            Text("Preparing camera...")
                // HIG FIX: AppTheme font + textSecondary
                .font(AppTheme.Fonts.headline)
                .foregroundStyle(AppTheme.Colors.textSecondary)
        }
    }

    // ══════════════════════════════════════════════════════════
    // MARK: - Permission Denied (Clean Lab)
    // ══════════════════════════════════════════════════════════

    // HIG FIX: Uses CleanBackgroundView and AppTheme colors (not black/white)
    private var permissionDeniedView: some View {
        VStack(spacing: 24) {
            Spacer()

            ZStack {
                Circle()
                    .fill(AppTheme.Colors.vibrantPink.opacity(0.1))
                    .frame(width: 120, height: 120)
                Image(systemName: "camera.fill")
                    .font(.system(size: 48))
                    .foregroundStyle(AppTheme.Colors.vibrantPink)
            }

            Text("Camera Access")
                .font(AppTheme.Fonts.headerLarge)
                .foregroundStyle(AppTheme.Colors.textPrimary)

            Text("HerLAB needs camera access\nto capture the stars!")
                .font(AppTheme.Fonts.body)
                .foregroundStyle(AppTheme.Colors.textSecondary)
                .multilineTextAlignment(.center)

            Text("Enable it in Settings → HerLAB → Camera")
                .font(AppTheme.Fonts.caption)
                .foregroundStyle(AppTheme.Colors.textSecondary.opacity(0.7))
                .multilineTextAlignment(.center)

            // HIG FIX: PrimaryButton replaces custom gradient button
            PrimaryButton(
                title: "Open Settings",
                icon: "gear",
                color: AppTheme.Colors.vibrantPink
            ) {
                if let url = URL(string: UIApplication.openSettingsURLString) {
                    UIApplication.shared.open(url)
                }
            }
            .padding(.horizontal, 40)

            Spacer()

            Button {
                HapticManager.shared.playTap()
                dismiss()
            } label: {
                Text("Go back")
                    .font(AppTheme.Fonts.caption).fontWeight(.bold)
                    .foregroundStyle(AppTheme.Colors.textSecondary.opacity(0.45))
            }
            .padding(.bottom, 40)
        }
    }

    // ══════════════════════════════════════════════════════════
    // MARK: - Capture Overlay UI
    // ══════════════════════════════════════════════════════════

    private var captureOverlayUI: some View {
        VStack {
            // Close button
            HStack {
                Button {
                    HapticManager.shared.playTap()
                    dismiss()
                } label: {
                    Image(systemName: "xmark")
                        .font(.headline.bold())
                        .foregroundStyle(.white)
                        .frame(width: 44, height: 44)
                        .background(Circle().fill(.ultraThinMaterial))
                        .overlay(Circle().stroke(Color.white.opacity(0.3), lineWidth: 1.5))
                }
                Spacer()
            }
            .padding(.horizontal, 20).padding(.top, 10)

            Spacer()

            if hasCapturedPhoto, let img = capturedImage {
                // ── Success state ──
                VStack(spacing: 20) {
                    Text("Signal Captured!")
                        .font(AppTheme.Fonts.headerLarge)
                        .foregroundStyle(
                            LinearGradient(
                                colors: [AppTheme.Colors.vibrantPink, AppTheme.Colors.vibrantCyan],
                                startPoint: .leading, endPoint: .trailing
                            )
                        )
                        .shadow(color: AppTheme.Colors.vibrantPink.opacity(0.4), radius: 10)

                    Image(uiImage: img)
                        .resizable().scaledToFill()
                        .frame(width: 180, height: 260)
                        .clipShape(RoundedRectangle(cornerRadius: AppTheme.Layout.radius, style: .continuous))
                        .overlay(
                            RoundedRectangle(cornerRadius: AppTheme.Layout.radius, style: .continuous)
                                .stroke(AppTheme.Colors.vibrantCyan, lineWidth: 3)
                        )
                        .shadow(color: AppTheme.Colors.vibrantCyan.opacity(0.5), radius: 20)
                        .scaleEffect(captureScale)

                    Text("Your first observation is recorded.\nYou're officially a space explorer!")
                        .font(AppTheme.Fonts.headline)
                        .foregroundStyle(.white)
                        .multilineTextAlignment(.center)
                }
                .transition(.scale.combined(with: .opacity))

            } else {
                // ── Scan prompt ──
                VStack(spacing: 22) {
                    Image(systemName: "viewfinder")
                        .font(.system(size: 88, weight: .ultraLight))
                        .foregroundStyle(AppTheme.Colors.vibrantPink.opacity(0.75))
                        .shadow(color: AppTheme.Colors.vibrantPink.opacity(0.6), radius: 12)

                    Text("Point at the sky\nto catch the signal!")
                        .font(AppTheme.Fonts.headerSmall)
                        .foregroundStyle(.white)
                        .multilineTextAlignment(.center)
                        .shadow(radius: 4)
                }
            }

            Spacer()

            // Bottom controls
            VStack(spacing: 24) {
                if !hasCapturedPhoto {
                    Button {
                        HapticManager.shared.impact(.heavy)
                        triggerCapture = true
                    } label: {
                        ZStack {
                            Circle()
                                .fill(AppTheme.Colors.vibrantPink.opacity(0.25))
                                .frame(width: 86, height: 86)
                            Circle()
                                .fill(
                                    LinearGradient(
                                        colors: [AppTheme.Colors.vibrantPink, AppTheme.Colors.vibrantLilac],
                                        startPoint: .top, endPoint: .bottom
                                    )
                                )
                                .frame(width: 66, height: 66)
                            Image(systemName: "camera.fill")
                                .font(.title2)
                                .foregroundStyle(.white)
                        }
                        .shadow(color: AppTheme.Colors.vibrantPink.opacity(0.6), radius: 14)
                    }
                }

                // Next Mission button
                Button {
                    if hasCapturedPhoto {
                        HapticManager.shared.playSuccess()
                        dismiss()
                        DispatchQueue.main.asyncAfter(deadline: .now() + 0.4) {
                            onComplete?()
                        }
                    }
                } label: {
                    HStack(spacing: 10) {
                        Text("Next Mission")
                            .font(AppTheme.Fonts.headline)
                        Image(systemName: "arrow.right.circle.fill")
                            .font(.title3)
                    }
                    .foregroundStyle(hasCapturedPhoto ? .white : .white.opacity(0.3))
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 18)
                    .background(
                        Capsule().fill(
                            hasCapturedPhoto
                                ? LinearGradient(
                                    colors: [AppTheme.Colors.vibrantCyan, AppTheme.Colors.vibrantLilac],
                                    startPoint: .leading, endPoint: .trailing
                                  )
                                : LinearGradient(
                                    colors: [Color.white.opacity(0.08), Color.white.opacity(0.04)],
                                    startPoint: .leading, endPoint: .trailing
                                  )
                        )
                    )
                    .overlay(
                        Capsule()
                            .stroke(Color.white.opacity(hasCapturedPhoto ? 0 : 0.15), lineWidth: 1.5)
                    )
                    .shadow(
                        color: AppTheme.Colors.vibrantCyan.opacity(hasCapturedPhoto ? 0.5 : 0),
                        radius: 14, y: 6
                    )
                }
                .disabled(!hasCapturedPhoto)
                .padding(.horizontal, 36)
                .padding(.bottom, 36)
            }
        }
    }
}

// ═══════════════════════════════════════════════════════════════
// MARK: - ARScannerRepresentable (Logic unchanged)
// ═══════════════════════════════════════════════════════════════

struct ARScannerRepresentable: UIViewRepresentable {
    @Binding var triggerCapture: Bool
    var onCaptured: (UIImage) -> Void

    func makeUIView(context: Context) -> ARSCNView {
        let arView = ARSCNView(frame: .zero)
        let config = ARWorldTrackingConfiguration()
        config.planeDetection = [.horizontal, .vertical]
        config.environmentTexturing = .automatic
        arView.session.run(config)
        return arView
    }

    func updateUIView(_ uiView: ARSCNView, context: Context) {
        if triggerCapture {
            DispatchQueue.main.async {
                let snapshot = uiView.snapshot()
                onCaptured(snapshot)
                triggerCapture = false
            }
        }
    }

    func dismantleUIView(_ uiView: ARSCNView, coordinator: ()) {
        uiView.session.pause()
    }
}
