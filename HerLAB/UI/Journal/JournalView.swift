import SwiftUI
import PhotosUI
import PencilKit
import Speech
import AVFoundation
import Combine

struct JournalView: View {
    @EnvironmentObject var gameManager: GamificationManager
    @Environment(\.dismiss) var dismiss

    @State private var currentStep = 0
    @State private var showSuccess = false
    @State private var title = ""
    @State private var discoveryText = ""
    @State private var resultText = ""
    @State private var selectedMood = "🤔"
    @State private var selectedItem: PhotosPickerItem? = nil
    @State private var selectedImage: Image? = nil
    @State private var hasPhoto = false
    @State private var canvasView = PKCanvasView()
    @State private var hasDrawing = false

    @StateObject private var speechManager = SpeechManager()

    private let totalSteps = 4

    private var progress: CGFloat {
        CGFloat(currentStep + 1) / CGFloat(totalSteps)
    }

    var body: some View {
        ZStack {
            CleanBackgroundView()

            VStack(spacing: 0) {
                journalHeader

                TabView(selection: $currentStep) {
                    discoveryStep.tag(0)
                    materialsStep.tag(1)
                    procedureStep.tag(2)
                    resultsStep.tag(3)
                }
                .tabViewStyle(.page(indexDisplayMode: .never))
                .animation(AppTheme.Animations.smooth, value: currentStep)

                navigationButtons
            }

            if showSuccess {
                JournalSuccessView {
                    dismiss()
                }
                .zIndex(2)
            }
        }
    }

    // MARK: - Header

    private var journalHeader: some View {
        HStack(spacing: 12) {
            Button {
                speechManager.stopTranscribing()
                HapticManager.shared.playTap()
                dismiss()
            } label: {
                Image(systemName: "xmark.circle.fill")
                    .font(.title2)
                    .foregroundStyle(Color.white.opacity(0.5))
            }

            GeometryReader { geo in
                ZStack(alignment: .leading) {
                    Capsule().fill(Color.white.opacity(0.15)).frame(height: 8)
                    Capsule()
                        .fill(LinearGradient(
                            colors: [AppTheme.Colors.vibrantPink, AppTheme.Colors.vibrantCyan],
                            startPoint: .leading, endPoint: .trailing
                        ))
                        .frame(width: geo.size.width * progress, height: 8)
                        .shadow(color: AppTheme.Colors.vibrantPink.opacity(0.5), radius: 4)
                        .animation(AppTheme.Animations.bouncy, value: progress)
                }
            }
            .frame(height: 8)

            HStack(spacing: 4) {
                Text("Step \(currentStep + 1)/\(totalSteps)")
                    .font(AppTheme.Fonts.caption2).fontWeight(.bold)
                    .foregroundStyle(AppTheme.Colors.vibrantCyan)
                Image(systemName: "flask.fill")
                    .font(.caption)
                    .foregroundStyle(AppTheme.Colors.vibrantMint)
            }
            .padding(.horizontal, 10).padding(.vertical, 6)
            .background(
                Capsule().fill(.ultraThinMaterial)
                    .background(Capsule().fill(AppTheme.Colors.glassCard))
            )
        }
        .padding(.horizontal, 20).padding(.top, 20).padding(.bottom, 10)
    }

    // MARK: - Step 1: Discovery

    private var discoveryStep: some View {
        StepContainer(color: AppTheme.Colors.vibrantPink) {
            VStack(spacing: 20) {
                BigIcon(icon: "lightbulb.max.fill", color: AppTheme.Colors.vibrantPink)
                Text("What do I want to discover?")
                    .font(AppTheme.Fonts.headerSmall)
                    .foregroundStyle(AppTheme.Colors.textPrimary)

                GlassTextField(placeholder: "E.g.: Why is the sky blue?", text: $title)

                VStack(spacing: 8) {
                    Button {
                        HapticManager.shared.impact(speechManager.isTranscribing ? .heavy : .light)
                        if speechManager.isTranscribing {
                            speechManager.stopTranscribing()
                        } else {
                            speechManager.startTranscribing { text in
                                title = text
                            }
                        }
                    } label: {
                        HStack(spacing: 10) {
                            Image(systemName: speechManager.isTranscribing ? "stop.circle.fill" : "mic.circle.fill")
                                .font(.system(size: 28))
                                .symbolEffect(.pulse, isActive: speechManager.isTranscribing)
                            Text(speechManager.isTranscribing ? "Recording..." : "Record my idea")
                                .font(AppTheme.Fonts.headline)
                        }
                        .frame(maxWidth: .infinity).padding()
                        .background(.ultraThinMaterial)
                        .background(speechManager.isTranscribing ? Color.red.opacity(0.15) : AppTheme.Colors.glassCard)
                        .foregroundStyle(speechManager.isTranscribing ? .red : AppTheme.Colors.textPrimary)
                        .clipShape(RoundedRectangle(cornerRadius: AppTheme.Layout.radius, style: .continuous))
                        .overlay(
                            RoundedRectangle(cornerRadius: AppTheme.Layout.radius, style: .continuous)
                                .stroke(speechManager.isTranscribing ? Color.red.opacity(0.5) : AppTheme.Colors.glassBorder, lineWidth: 1)
                        )
                    }
                    .disabled(speechManager.permissionStatus == .denied)

                    if speechManager.permissionStatus == .denied {
                        HStack(spacing: 6) {
                            Image(systemName: "mic.slash.fill").font(.caption)
                            Text("Microphone access needed. Enable in Settings → HerLAB.")
                                .font(AppTheme.Fonts.micro)
                        }
                        .foregroundStyle(.red.opacity(0.7))
                        .onTapGesture {
                            if let url = URL(string: UIApplication.openSettingsURLString) {
                                UIApplication.shared.open(url)
                            }
                        }
                    }

                    if speechManager.isTranscribing {
                        HStack(spacing: 6) {
                            WaveformIndicator()
                            Text("Listening...")
                                .font(AppTheme.Fonts.micro)
                                .foregroundStyle(AppTheme.Colors.vibrantPink)
                        }
                        .transition(.opacity.combined(with: .scale))
                    }
                }
                .animation(AppTheme.Animations.snappy, value: speechManager.isTranscribing)
                .animation(AppTheme.Animations.snappy, value: speechManager.permissionStatus)
            }
        }
    }

    // MARK: - Step 2: Materials

    private var materialsStep: some View {
        StepContainer(color: AppTheme.Colors.vibrantOrange) {
            VStack(spacing: 20) {
                BigIcon(icon: "camera.fill", color: AppTheme.Colors.vibrantOrange)
                Text("What do I need?")
                    .font(AppTheme.Fonts.headerSmall)
                    .foregroundStyle(AppTheme.Colors.textPrimary)

                PhotosPicker(selection: $selectedItem, matching: .images) {
                    ZStack {
                        if let selectedImage {
                            selectedImage.resizable().scaledToFill()
                                .frame(height: 240)
                                .clipShape(RoundedRectangle(cornerRadius: AppTheme.Layout.radius, style: .continuous))
                        } else {
                            RoundedRectangle(cornerRadius: AppTheme.Layout.radius, style: .continuous)
                                .fill(.ultraThinMaterial)
                                .background(
                                    RoundedRectangle(cornerRadius: AppTheme.Layout.radius, style: .continuous)
                                        .fill(AppTheme.Colors.glassCard)
                                )
                                .frame(height: 240)
                                .overlay(
                                    RoundedRectangle(cornerRadius: AppTheme.Layout.radius, style: .continuous)
                                        .stroke(AppTheme.Colors.glassBorder, lineWidth: 1)
                                )
                                .overlay(VStack(spacing: 12) {
                                    Image(systemName: "plus.viewfinder")
                                        .font(.system(size: 48))
                                        .foregroundStyle(AppTheme.Colors.vibrantOrange)
                                    Text("Take a photo of my materials")
                                        .font(AppTheme.Fonts.body)
                                        .foregroundStyle(AppTheme.Colors.textSecondary)
                                })
                        }
                    }
                }
                .onChange(of: selectedItem) { _, newItem in
                    Task {
                        if let data = try? await newItem?.loadTransferable(type: Data.self),
                           let uiImage = UIImage(data: data) {
                            selectedImage = Image(uiImage: uiImage)
                            hasPhoto = true
                            HapticManager.shared.playSuccess()
                        }
                    }
                }

                GlassTextField(
                    placeholder: "Describe your materials...",
                    text: $discoveryText,
                    axis: .vertical,
                    lineLimit: 2...4
                )
            }
        }
    }

    // MARK: - Step 3: Procedure (PencilKit)

    private var procedureStep: some View {
        StepContainer(color: AppTheme.Colors.vibrantMint) {
            VStack(spacing: 16) {
                BigIcon(icon: "pencil.and.scribble", color: AppTheme.Colors.vibrantMint)
                Text("What did I do?")
                    .font(AppTheme.Fonts.headerSmall)
                    .foregroundStyle(AppTheme.Colors.textPrimary)
                Text("Draw your experiment here")
                    .font(AppTheme.Fonts.caption)
                    .foregroundStyle(AppTheme.Colors.textSecondary)

                DrawingCanvasView(canvasView: $canvasView)
                    .frame(height: 300)
                    .clipShape(RoundedRectangle(cornerRadius: AppTheme.Layout.radius, style: .continuous))
                    .overlay(
                        RoundedRectangle(cornerRadius: AppTheme.Layout.radius, style: .continuous)
                            .stroke(AppTheme.Colors.vibrantMint.opacity(0.5), lineWidth: 2)
                    )
                    .shadow(color: AppTheme.Colors.vibrantMint.opacity(0.2), radius: 10, y: 4)

                HStack(spacing: 12) {
                    ToolButton(icon: "pencil.tip", label: "Pencil") {
                        canvasView.tool = PKInkingTool(.pen, color: .black, width: 3)
                    }
                    ToolButton(icon: "paintbrush.pointed", label: "Marker") {
                        canvasView.tool = PKInkingTool(.marker, color: .systemPurple, width: 10)
                    }
                    ToolButton(icon: "eraser", label: "Eraser") {
                        canvasView.tool = PKEraserTool(.bitmap)
                    }
                    Spacer()
                    Button {
                        canvasView.drawing = PKDrawing()
                        hasDrawing = false
                        HapticManager.shared.playTap()
                    } label: {
                        Label("Clear", systemImage: "trash")
                            .font(AppTheme.Fonts.caption2)
                            .foregroundStyle(.red.opacity(0.8))
                            .padding(.horizontal, 12).padding(.vertical, 8)
                            .background(.ultraThinMaterial)
                            .clipShape(Capsule())
                    }
                }
            }
        }
    }

    // MARK: - Step 4: Results

    private var resultsStep: some View {
        StepContainer(color: AppTheme.Colors.vibrantLilac) {
            VStack(spacing: 20) {
                BigIcon(icon: "sparkles", color: AppTheme.Colors.vibrantLilac)
                Text("What did I discover?")
                    .font(AppTheme.Fonts.headerSmall)
                    .foregroundStyle(AppTheme.Colors.textPrimary)

                GlassTextField(
                    placeholder: "Write your big discovery!",
                    text: $resultText,
                    axis: .vertical,
                    lineLimit: 3...5
                )

                Text("How did you feel?")
                    .font(AppTheme.Fonts.headline)
                    .foregroundStyle(AppTheme.Colors.textPrimary)

                HStack(spacing: 16) {
                    MoodSelector(emoji: "😱", label: "Wow",     isSelected: selectedMood == "😱") { selectedMood = "😱" }
                    MoodSelector(emoji: "😎", label: "Cool",    isSelected: selectedMood == "😎") { selectedMood = "😎" }
                    MoodSelector(emoji: "🤔", label: "Curious", isSelected: selectedMood == "🤔") { selectedMood = "🤔" }
                    MoodSelector(emoji: "🤩", label: "Amazing", isSelected: selectedMood == "🤩") { selectedMood = "🤩" }
                }

                if !showSuccess {
                    PrimaryButton(title: "COMPLETE MISSION!", icon: "trophy.fill", color: AppTheme.Colors.vibrantLilac) {
                        completeJournal()
                    }
                    .padding(.top, 10)
                }
            }
        }
    }

    // MARK: - Navigation

    private var navigationButtons: some View {
        HStack {
            if currentStep > 0 {
                Button {
                    withAnimation(AppTheme.Animations.snappy) { currentStep -= 1 }
                    HapticManager.shared.playTap()
                } label: {
                    Image(systemName: "arrow.left").font(.title3.bold())
                        .foregroundStyle(AppTheme.Colors.textPrimary)
                        .frame(width: 50, height: 50)
                        .background(.ultraThinMaterial)
                        .background(AppTheme.Colors.glassCard)
                        .clipShape(Circle())
                        .shadow(radius: 6)
                }
            }
            Spacer()
            if currentStep < totalSteps - 1 {
                Button {
                    speechManager.stopTranscribing()
                    withAnimation(AppTheme.Animations.snappy) { currentStep += 1 }
                    HapticManager.shared.impact(.light)
                } label: {
                    HStack(spacing: 6) {
                        Text("Next").font(AppTheme.Fonts.headline)
                        Image(systemName: "arrow.right")
                    }
                    .foregroundStyle(.white)
                    .padding(.horizontal, 28).padding(.vertical, 14)
                    .background(
                        Capsule()
                            .fill(LinearGradient(
                                colors: [AppTheme.Colors.deepPurple, AppTheme.Colors.vibrantLilac],
                                startPoint: .leading, endPoint: .trailing
                            ))
                            .shadow(color: AppTheme.Colors.vibrantLilac.opacity(0.5), radius: 10, y: 4)
                    )
                }
                .buttonStyle(ScaleButtonStyle())
            }
        }
        .padding(.horizontal, 24).padding(.bottom, 24)
    }

    // MARK: - Actions

    private func completeJournal() {
        speechManager.stopTranscribing()
        hasDrawing = !canvasView.drawing.bounds.isEmpty
        let entry = JournalEntry(
            title: title,
            discoveryText: discoveryText,
            resultText: resultText,
            mood: selectedMood,
            hasDrawing: hasDrawing,
            hasPhoto: hasPhoto
        )
        gameManager.addJournalEntry(entry)
        HapticManager.shared.playLevelUp()
        withAnimation(.spring(response: 0.5, dampingFraction: 0.75)) {
            showSuccess = true
        }
    }
}

// ═══════════════════════════════════════════════════════════════
// MARK: - JournalSuccessView
// ═══════════════════════════════════════════════════════════════

private struct JournalSuccessView: View {
    let onDismiss: () -> Void
    @State private var floatXP: CGFloat = 0
    @State private var currentPhrase: String = ""

    let sciencePhrases = [
        "OBSERVATION IS YOUR POWER",
        "DATA UNLOCKED!",
        "YOU ROCK, EXPLORER!",
        "SCIENCE INITIATED",
        "EVERY DATAPOINT COUNTS",
        "CURIOSITY REWARDED"
    ]

    var body: some View {
        ZStack {
            Color.black.opacity(0.45)
                .ignoresSafeArea()
                .onTapGesture { onDismiss() }

            VStack(spacing: 24) {
                VStack(spacing: 12) {
                    ZStack {
                        Circle()
                            .fill(AppTheme.Colors.vibrantPink.opacity(0.12))
                            .frame(width: 100, height: 100)
                            .blur(radius: 10)
                        Image(systemName: "checkmark.seal.fill")
                            .font(.system(size: 52, weight: .black))
                            .foregroundStyle(
                                LinearGradient(
                                    colors: [AppTheme.Colors.vibrantPink, AppTheme.Colors.vibrantLilac],
                                    startPoint: .topLeading, endPoint: .bottomTrailing
                                )
                            )
                            .shadow(color: AppTheme.Colors.vibrantPink.opacity(0.4), radius: 10)
                    }

                    Text(currentPhrase.isEmpty ? "OBSERVATION COMPLETE" : currentPhrase)
                        .font(.system(size: 16, weight: .black, design: .rounded))
                        .foregroundStyle(AppTheme.Colors.vibrantLilac)
                        .multilineTextAlignment(.center)
                        .padding(.horizontal, 10)
                }

                VStack(spacing: 6) {
                    Text("EXPERIENCE GAINED")
                        .font(AppTheme.Fonts.caption2)
                        .foregroundStyle(AppTheme.Colors.textSecondary)

                    HStack(spacing: 6) {
                        Text("+75")
                            .font(.system(size: 38, weight: .black, design: .rounded))
                            .foregroundStyle(AppTheme.Colors.vibrantCyan)
                        Text("XP")
                            .font(.system(size: 20, weight: .bold, design: .rounded))
                            .foregroundStyle(AppTheme.Colors.vibrantCyan)
                    }
                    .shadow(color: AppTheme.Colors.vibrantCyan.opacity(0.3), radius: floatXP)
                }
                .padding(.vertical, 6)

                Button {
                    HapticManager.shared.playTap()
                    onDismiss()
                } label: {
                    Text("Got it!")
                        .font(AppTheme.Fonts.headline)
                        .foregroundStyle(.white)
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 16)
                        .background(
                            LinearGradient(
                                colors: [AppTheme.Colors.vibrantMint, AppTheme.Colors.vibrantCyan],
                                startPoint: .topLeading, endPoint: .bottomTrailing
                            )
                        )
                        .clipShape(Capsule())
                        .shadow(color: AppTheme.Colors.vibrantCyan.opacity(0.3), radius: 8, y: 4)
                }
                .padding(.horizontal, 40)
            }
            .padding(.vertical, 32).padding(.horizontal, 22)
            .background(Color.white.opacity(0.85)).background(.ultraThinMaterial)
            .clipShape(RoundedRectangle(cornerRadius: 26, style: .continuous))
            .overlay(RoundedRectangle(cornerRadius: 26, style: .continuous).stroke(Color.white, lineWidth: 1.5))
            .shadow(color: Color.black.opacity(0.08), radius: 25, y: 15)
            .padding(.horizontal, 30)
            .transition(.scale.combined(with: .opacity))
        }
        .onAppear {
            currentPhrase = sciencePhrases.randomElement() ?? "Observation Complete!"
            withAnimation(.easeInOut(duration: 1).repeatForever(autoreverses: true)) {
                floatXP = 8
            }
        }
    }
}

// ═══════════════════════════════════════════════════════════════
// MARK: - SpeechManager
// ═══════════════════════════════════════════════════════════════

final class SpeechManager: ObservableObject {
    @Published var isTranscribing = false
    @Published var permissionStatus: PermissionState = .unknown

    enum PermissionState { case unknown, granted, denied }

    private let speechRecognizer = SFSpeechRecognizer(locale: Locale(identifier: "en-US"))
    private let audioEngine = AVAudioEngine()
    private var recognitionRequest: SFSpeechAudioBufferRecognitionRequest?
    private var recognitionTask: SFSpeechRecognitionTask?
    private var onTranscription: ((String) -> Void)?

    func requestPermissions(completion: @escaping (Bool) -> Void) {
        AVAudioApplication.requestRecordPermission { [weak self] micGranted in
            guard micGranted else {
                DispatchQueue.main.async { self?.permissionStatus = .denied; completion(false) }
                return
            }
            SFSpeechRecognizer.requestAuthorization { status in
                DispatchQueue.main.async {
                    let granted = status == .authorized
                    self?.permissionStatus = granted ? .granted : .denied
                    completion(granted)
                }
            }
        }
    }

    func startTranscribing(onResult: @escaping (String) -> Void) {
        if isTranscribing { stopTranscribing() }
        onTranscription = onResult
        if permissionStatus == .unknown {
            requestPermissions { [weak self] granted in if granted { self?.beginRecognition() } }
        } else if permissionStatus == .granted {
            beginRecognition()
        }
    }

    func stopTranscribing() {
        audioEngine.stop()
        audioEngine.inputNode.removeTap(onBus: 0)
        recognitionRequest?.endAudio()
        recognitionTask?.cancel()
        recognitionRequest = nil
        recognitionTask = nil
        DispatchQueue.main.async { self.isTranscribing = false }
    }

    private func beginRecognition() {
        guard let speechRecognizer, speechRecognizer.isAvailable else { return }
        let audioSession = AVAudioSession.sharedInstance()
        do {
            try audioSession.setCategory(.record, mode: .measurement, options: .duckOthers)
            try audioSession.setActive(true, options: .notifyOthersOnDeactivation)
        } catch { return }

        recognitionRequest = SFSpeechAudioBufferRecognitionRequest()
        guard let recognitionRequest else { return }
        if speechRecognizer.supportsOnDeviceRecognition {
            recognitionRequest.requiresOnDeviceRecognition = true
        }
        recognitionRequest.shouldReportPartialResults = true

        recognitionTask = speechRecognizer.recognitionTask(with: recognitionRequest) { [weak self] result, error in
            if let result {
                let text = result.bestTranscription.formattedString
                DispatchQueue.main.async { self?.onTranscription?(text) }
            }
            if error != nil || (result?.isFinal ?? false) { self?.stopTranscribing() }
        }

        let inputNode = audioEngine.inputNode
        let format = inputNode.outputFormat(forBus: 0)
        inputNode.installTap(onBus: 0, bufferSize: 1024, format: format) { buffer, _ in
            self.recognitionRequest?.append(buffer)
        }
        audioEngine.prepare()
        do {
            try audioEngine.start()
            DispatchQueue.main.async { self.isTranscribing = true }
        } catch { stopTranscribing() }
    }
}

// ═══════════════════════════════════════════════════════════════
// MARK: - WaveformIndicator
// ═══════════════════════════════════════════════════════════════

private struct WaveformIndicator: View {
    @State private var animating = false

    var body: some View {
        HStack(spacing: 3) {
            ForEach(0..<5, id: \.self) { i in
                RoundedRectangle(cornerRadius: 2)
                    .fill(AppTheme.Colors.vibrantPink)
                    .frame(width: 3, height: animating ? CGFloat.random(in: 8...20) : 6)
                    .animation(
                        .easeInOut(duration: 0.4).repeatForever(autoreverses: true).delay(Double(i) * 0.1),
                        value: animating
                    )
            }
        }
        .onAppear { animating = true }
    }
}

// ═══════════════════════════════════════════════════════════════
// MARK: - Supporting Views
// ═══════════════════════════════════════════════════════════════

struct StepContainer<Content: View>: View {
    let color: Color
    let content: Content
    init(color: Color, @ViewBuilder content: () -> Content) {
        self.color = color
        self.content = content()
    }
    var body: some View {
        ScrollView(showsIndicators: false) {
            VStack { content }
                .padding(24)
                .background(
                    RoundedRectangle(cornerRadius: AppTheme.Layout.radiusLarge, style: .continuous)
                        .fill(.ultraThinMaterial)
                        .background(
                            RoundedRectangle(cornerRadius: AppTheme.Layout.radiusLarge, style: .continuous)
                                .fill(AppTheme.Colors.glassCard)
                        )
                        .overlay(
                            RoundedRectangle(cornerRadius: AppTheme.Layout.radiusLarge, style: .continuous)
                                .stroke(AppTheme.Colors.glassBorder, lineWidth: 1)
                        )
                )
                .padding(20)
                .shadow(color: color.opacity(0.2), radius: 16, y: 8)
        }
        .scrollDismissesKeyboard(.interactively)
    }
}

struct MoodSelector: View {
    let emoji: String
    let label: String
    let isSelected: Bool
    let action: () -> Void

    var body: some View {
        Button {
            action()
            HapticManager.shared.selection()
        } label: {
            VStack(spacing: 4) {
                Text(emoji).font(.system(size: 36))
                    .scaleEffect(isSelected ? 1.2 : 1.0)
                Text(label).font(AppTheme.Fonts.micro)
                    .foregroundStyle(isSelected ? AppTheme.Colors.textPrimary : AppTheme.Colors.textSecondary)
            }
            .padding(10)
            .background(
                RoundedRectangle(cornerRadius: 16, style: .continuous)
                    .fill(isSelected ? AppTheme.Colors.vibrantLilac.opacity(0.2) : Color.clear)
            )
            .overlay(
                RoundedRectangle(cornerRadius: 16, style: .continuous)
                    .stroke(isSelected ? AppTheme.Colors.vibrantCyan.opacity(0.5) : Color.clear, lineWidth: 2)
            )
            .animation(AppTheme.Animations.snappy, value: isSelected)
        }
    }
}

struct ToolButton: View {
    let icon: String
    let label: String
    let action: () -> Void

    var body: some View {
        Button {
            action()
            HapticManager.shared.selection()
        } label: {
            VStack(spacing: 4) {
                Image(systemName: icon).font(.system(size: 18))
                Text(label).font(AppTheme.Fonts.micro)
            }
            .foregroundStyle(AppTheme.Colors.vibrantMint)
            .padding(.horizontal, 12).padding(.vertical, 8)
            .background(.ultraThinMaterial)
            .background(AppTheme.Colors.glassCard)
            .clipShape(RoundedRectangle(cornerRadius: 12, style: .continuous))
        }
    }
}

struct DrawingCanvasView: UIViewRepresentable {
    @Binding var canvasView: PKCanvasView

    func makeUIView(context: Context) -> PKCanvasView {
        canvasView.drawingPolicy = .anyInput
        canvasView.tool = PKInkingTool(.pen, color: .black, width: 3)
        canvasView.backgroundColor = UIColor.white.withAlphaComponent(0.9)
        canvasView.isOpaque = false
        canvasView.layer.cornerRadius = 20
        canvasView.clipsToBounds = true
        return canvasView
    }

    func updateUIView(_ uiView: PKCanvasView, context: Context) {}
}

// ─────────────────────────────────────────────────────────────
// NOTE: ScaleButtonStyle and BigIcon are defined globally
// elsewhere in the project (e.g. AppComponents.swift).
// They have been removed from this file to avoid redeclaration.
// ─────────────────────────────────────────────────────────────
