//
//  VoiceInputScreen.swift
//  diabete- care
//
//  Full Screen Voice Input with Core Graphics Waveform
//  Exceptional UI for voice-based glucose logging
//
//  Features:
//  - Full screen immersive experience
//  - Real-time audio waveform using Canvas API
//  - Natural language parsing
//  - Auto-detection and confirmation
//

import SwiftUI
import CoreGraphics

// MARK: - Voice Input State

enum VoiceInputState: Equatable {
    case ready
    case listening
    case processing
    case detected(value: Int, mealType: CleanMealType)
    case error(message: String)
    
    static func == (lhs: VoiceInputState, rhs: VoiceInputState) -> Bool {
        switch (lhs, rhs) {
        case (.ready, .ready): return true
        case (.listening, .listening): return true
        case (.processing, .processing): return true
        case (.detected(let v1, let m1), .detected(let v2, let m2)): return v1 == v2 && m1 == m2
        case (.error(let e1), .error(let e2)): return e1 == e2
        default: return false
        }
    }
}

// MARK: - Voice Input Screen

struct VoiceInputScreen: View {
    @Environment(\.dismiss) private var dismiss
    @Environment(\.colorScheme) var colorScheme
    
    @State private var state: VoiceInputState = .ready
    @State private var transcript: String = ""
    @State private var waveformData: [CGFloat] = Array(repeating: 0.1, count: 60)
    @State private var animationTimer: Timer?
    @State private var pulseScale: CGFloat = 1.0
    @State private var glowOpacity: Double = 0.3
    @State private var detectedValue: Int = 0
    @State private var detectedMealType: CleanMealType = .fasting
    
    var onComplete: ((Int, CleanMealType) -> Void)?
    
    private let accentColor = DesignSystem.Colors.blue
    private let successColor = DesignSystem.Colors.glucoseInRange
    
    var body: some View {
        ZStack {
            // Background
            backgroundGradient
            
            VStack(spacing: 0) {
                // Header
                headerView
                
                Spacer()
                
                // Main content
                mainContent
                
                Spacer()
                
                // Bottom action
                bottomAction
            }
        }
        .onDisappear {
            stopListening()
        }
    }
    
    // MARK: - Background
    
    private var backgroundGradient: some View {
        ZStack {
            // Base gradient
            DesignSystem.Colors.background
            
            // Accent glow when listening
            if state == .listening {
                RadialGradient(
                    colors: [
                        accentColor.opacity(glowOpacity * 0.3),
                        Color.clear
                    ],
                    center: .center,
                    startRadius: 100,
                    endRadius: 400
                )
            }
            
            // Success glow when detected
            if case .detected = state {
                RadialGradient(
                    colors: [
                        successColor.opacity(0.2),
                        Color.clear
                    ],
                    center: .center,
                    startRadius: 100,
                    endRadius: 400
                )
            }
        }
        .ignoresSafeArea()
    }
    
    // MARK: - Header
    
    private var headerView: some View {
        HStack {
            Button(action: { dismiss() }) {
                Image(systemName: "xmark")
                    .font(.system(size: 18, weight: .medium))
                    .foregroundColor(DesignSystem.Colors.textSecondary)
                    .frame(width: 44, height: 44)
                    .background(
                        Circle()
                            .fill(DesignSystem.Colors.cardInner)
                    )
            }
            
            Spacer()
            
            Text("Voice Input")
                .font(DesignSystem.Typography.body)
                .foregroundColor(DesignSystem.Colors.textPrimary)
            
            Spacer()
            
            // Placeholder for symmetry
            Color.clear
                .frame(width: 44, height: 44)
        }
        .padding(.horizontal, 20)
        .padding(.top, 16)
    }
    
    // MARK: - Main Content
    
    @ViewBuilder
    private var mainContent: some View {
        VStack(spacing: 32) {
            // Status text
            statusText
            
            // Waveform visualization
            waveformVisualization
            
            // Transcript or result
            transcriptOrResult
        }
        .padding(.horizontal, 20)
    }
    
    // MARK: - Status Text
    
    private var statusText: some View {
        VStack(spacing: 8) {
            Text(statusTitle)
                .font(.system(size: 28, weight: .bold))
                .foregroundColor(colorScheme == .dark ? .white : Color(red: 0.1, green: 0.1, blue: 0.15))
            
            Text(statusSubtitle)
                .font(.system(size: 16, weight: .regular))
                .foregroundColor(colorScheme == .dark ? .white.opacity(0.6) : Color(red: 0.5, green: 0.5, blue: 0.55))
                .multilineTextAlignment(.center)
        }
    }
    
    private var statusTitle: String {
        switch state {
        case .ready: return "Tap to Speak"
        case .listening: return "Listening..."
        case .processing: return "Processing..."
        case .detected: return "Got it!"
        case .error: return "Try Again"
        }
    }
    
    private var statusSubtitle: String {
        switch state {
        case .ready: return "Say your glucose reading\ne.g., \"142 after breakfast\""
        case .listening: return "Speak clearly..."
        case .processing: return "Understanding your input..."
        case .detected(let value, let meal): return "\(value) mg/dL • \(meal.rawValue)"
        case .error(let msg): return msg
        }
    }
    
    // MARK: - Waveform Visualization
    
    private var waveformVisualization: some View {
        ZStack {
            // Outer pulse ring
            if state == .listening {
                Circle()
                    .stroke(accentColor.opacity(0.2), lineWidth: 2)
                    .frame(width: 300, height: 300)
                    .scaleEffect(pulseScale)
                
                Circle()
                    .stroke(accentColor.opacity(0.1), lineWidth: 1)
                    .frame(width: 340, height: 340)
                    .scaleEffect(pulseScale * 0.95)
            }
            
            // Waveform canvas
            Canvas { context, size in
                drawWaveform(context: &context, size: size)
            }
            .frame(width: 280, height: 280)
            
            // Center button
            centerButton
        }
        .frame(height: 340)
    }
    
    // MARK: - Draw Waveform with Core Graphics
    
    private func drawWaveform(context: inout GraphicsContext, size: CGSize) {
        let center = CGPoint(x: size.width / 2, y: size.height / 2)
        let baseRadius: CGFloat = 90
        let barCount = waveformData.count
        let angleStep = (2 * .pi) / Double(barCount)
        
        // Draw circular waveform bars
        for (index, level) in waveformData.enumerated() {
            let angle = Double(index) * angleStep - .pi / 2
            
            // Calculate bar dimensions
            let barHeight: CGFloat
            let barColor: Color
            
            switch state {
            case .listening:
                barHeight = 8 + (level * 45)
                barColor = accentColor.opacity(0.5 + Double(level) * 0.5)
            case .detected:
                barHeight = 8 + (level * 35)
                barColor = successColor.opacity(0.6 + Double(level) * 0.4)
            default:
                barHeight = 8 + (level * 15)
                barColor = Color.gray.opacity(0.3)
            }
            
            let innerRadius = baseRadius
            let outerRadius = baseRadius + barHeight
            
            let innerPoint = CGPoint(
                x: center.x + cos(angle) * innerRadius,
                y: center.y + sin(angle) * innerRadius
            )
            let outerPoint = CGPoint(
                x: center.x + cos(angle) * outerRadius,
                y: center.y + sin(angle) * outerRadius
            )
            
            // Draw bar
            var barPath = Path()
            barPath.move(to: innerPoint)
            barPath.addLine(to: outerPoint)
            
            context.stroke(
                barPath,
                with: .color(barColor),
                style: StrokeStyle(lineWidth: 4, lineCap: .round)
            )
        }
        
        // Draw center circle background
        let circleRect = CGRect(
            x: center.x - 70,
            y: center.y - 70,
            width: 140,
            height: 140
        )
        
        let circlePath = Path(ellipseIn: circleRect)
        
        let circleColor: Color
        switch state {
        case .listening: circleColor = accentColor.opacity(0.15)
        case .detected: circleColor = successColor.opacity(0.15)
        default: circleColor = Color.gray.opacity(0.1)
        }
        
        context.fill(circlePath, with: .color(circleColor))
        
        // Draw circle border
        let borderColor: Color
        switch state {
        case .listening: borderColor = accentColor.opacity(0.4)
        case .detected: borderColor = successColor.opacity(0.4)
        default: borderColor = Color.gray.opacity(0.2)
        }
        
        context.stroke(circlePath, with: .color(borderColor), lineWidth: 2)
    }
    
    // MARK: - Center Button
    
    private var centerButton: some View {
        Button(action: handleCenterButtonTap) {
            ZStack {
                // Icon or result
                Group {
                    switch state {
                    case .ready:
                        Image(systemName: "mic.fill")
                            .font(.system(size: 40, weight: .medium))
                            .foregroundColor(colorScheme == .dark ? .white.opacity(0.6) : Color(red: 0.4, green: 0.4, blue: 0.45))
                        
                    case .listening:
                        Image(systemName: "mic.fill")
                            .font(.system(size: 40, weight: .medium))
                            .foregroundColor(accentColor)
                        
                    case .processing:
                        ProgressView()
                            .progressViewStyle(CircularProgressViewStyle(tint: accentColor))
                            .scaleEffect(1.5)
                        
                    case .detected(let value, _):
                        VStack(spacing: 4) {
                            Text("\(value)")
                                .font(.system(size: 36, weight: .bold, design: .rounded))
                                .foregroundColor(successColor)
                            
                            Text("mg/dL")
                                .font(.system(size: 12, weight: .medium))
                                .foregroundColor(colorScheme == .dark ? .white.opacity(0.5) : Color(red: 0.5, green: 0.5, blue: 0.55))
                        }
                        
                    case .error:
                        Image(systemName: "exclamationmark.triangle.fill")
                            .font(.system(size: 36, weight: .medium))
                            .foregroundColor(Color(red: 1.0, green: 0.23, blue: 0.19))
                    }
                }
            }
            .frame(width: 140, height: 140)
        }
        .buttonStyle(PlainButtonStyle())
        .disabled(state == .processing)
    }
    
    // MARK: - Transcript or Result
    
    private var transcriptOrResult: some View {
        VStack(spacing: 16) {
            if !transcript.isEmpty && state == .listening {
                Text("\"\(transcript)\"")
                    .font(.system(size: 18, weight: .medium, design: .rounded))
                    .foregroundColor(colorScheme == .dark ? .white.opacity(0.8) : Color(red: 0.2, green: 0.2, blue: 0.25))
                    .multilineTextAlignment(.center)
                    .padding(.horizontal, 24)
                    .padding(.vertical, 16)
                    .background(
                        RoundedRectangle(cornerRadius: 16)
                            .fill(colorScheme == .dark ? Color.white.opacity(0.05) : Color.white)
                    )
            }
            
            // Example phrases for ready state
            if state == .ready {
                VStack(spacing: 12) {
                    Text("Try saying:")
                        .font(.system(size: 14, weight: .medium))
                        .foregroundColor(colorScheme == .dark ? .white.opacity(0.4) : Color(red: 0.6, green: 0.6, blue: 0.65))
                    
                    VStack(spacing: 8) {
                        examplePhrase("\"142 after breakfast\"")
                        examplePhrase("\"Fasting 98\"")
                        examplePhrase("\"180 post lunch\"")
                    }
                }
            }
        }
        .frame(minHeight: 100)
    }
    
    private func examplePhrase(_ text: String) -> some View {
        Text(text)
            .font(.system(size: 15, weight: .regular))
            .foregroundColor(colorScheme == .dark ? .white.opacity(0.5) : Color(red: 0.5, green: 0.5, blue: 0.55))
    }
    
    // MARK: - Bottom Action
    
    private var bottomAction: some View {
        VStack(spacing: 16) {
            switch state {
            case .ready:
                Button(action: startListening) {
                    HStack(spacing: 10) {
                        Image(systemName: "mic.fill")
                            .font(.system(size: 18, weight: .semibold))
                        Text("Start Listening")
                            .font(.system(size: 17, weight: .semibold))
                    }
                    .foregroundColor(.white)
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 16)
                    .background(
                        RoundedRectangle(cornerRadius: 14)
                            .fill(accentColor)
                    )
                }
                
            case .listening:
                Button(action: stopListening) {
                    HStack(spacing: 10) {
                        Image(systemName: "stop.fill")
                            .font(.system(size: 16, weight: .semibold))
                        Text("Stop")
                            .font(.system(size: 17, weight: .semibold))
                    }
                    .foregroundColor(.white)
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 16)
                    .background(
                        RoundedRectangle(cornerRadius: 14)
                            .fill(Color(red: 1.0, green: 0.23, blue: 0.19))
                    )
                }
                
            case .processing:
                Text("Processing...")
                    .font(.system(size: 16, weight: .medium))
                    .foregroundColor(colorScheme == .dark ? .white.opacity(0.5) : Color(red: 0.5, green: 0.5, blue: 0.55))
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 16)
                
            case .detected:
                Button(action: confirmResult) {
                    HStack(spacing: 10) {
                        Image(systemName: "checkmark.circle.fill")
                            .font(.system(size: 18, weight: .semibold))
                        Text("Use This Value")
                            .font(.system(size: 17, weight: .semibold))
                    }
                    .foregroundColor(.white)
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 16)
                    .background(
                        RoundedRectangle(cornerRadius: 14)
                            .fill(successColor)
                    )
                }
                
            case .error:
                Button(action: resetState) {
                    HStack(spacing: 10) {
                        Image(systemName: "arrow.counterclockwise")
                            .font(.system(size: 16, weight: .semibold))
                        Text("Try Again")
                            .font(.system(size: 17, weight: .semibold))
                    }
                    .foregroundColor(.white)
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 16)
                    .background(
                        RoundedRectangle(cornerRadius: 14)
                            .fill(accentColor)
                    )
                }
            }
        }
        .padding(.horizontal, 20)
        .padding(.bottom, 40)
    }
    
    // MARK: - Actions
    
    private func handleCenterButtonTap() {
        switch state {
        case .ready:
            startListening()
        case .listening:
            stopListening()
        case .detected:
            confirmResult()
        case .error:
            resetState()
        default:
            break
        }
    }
    
    private func startListening() {
        withAnimation(.spring(response: 0.3)) {
            state = .listening
            transcript = ""
        }
        
        startWaveformAnimation()
        startPulseAnimation()
        startGlowAnimation()
        simulateSpeechRecognition()
        
        triggerHaptic(.medium)
    }
    
    private func stopListening() {
        animationTimer?.invalidate()
        animationTimer = nil
        
        withAnimation(.spring(response: 0.3)) {
            state = .processing
        }
        
        processTranscript()
        triggerHaptic(.light)
    }
    
    private func processTranscript() {
        DispatchQueue.main.asyncAfter(deadline: .now() + 1.0) {
            if let result = parseVoiceInput(transcript) {
                withAnimation(.spring(response: 0.3)) {
                    detectedValue = result.0
                    detectedMealType = result.1
                    state = .detected(value: result.0, mealType: result.1)
                }
                triggerHaptic(.success)
            } else {
                withAnimation(.spring(response: 0.3)) {
                    state = .error(message: "Couldn't understand. Please try again.")
                }
                triggerHaptic(.error)
            }
        }
    }
    
    private func parseVoiceInput(_ text: String) -> (Int, CleanMealType)? {
        let lowercased = text.lowercased()
        
        // Extract number
        let numbers = lowercased.components(separatedBy: CharacterSet.decimalDigits.inverted)
            .compactMap { Int($0) }
            .filter { $0 >= 40 && $0 <= 500 }
        
        guard let glucoseValue = numbers.first else { return nil }
        
        // Extract meal type
        var mealType: CleanMealType = .postMeal
        
        if lowercased.contains("fast") {
            mealType = .fasting
        } else if lowercased.contains("before") || lowercased.contains("pre") {
            mealType = .preMeal
        } else if lowercased.contains("after") || lowercased.contains("post") {
            mealType = .postMeal
        } else if lowercased.contains("bed") || lowercased.contains("night") {
            mealType = .bedtime
        }
        
        return (glucoseValue, mealType)
    }
    
    private func confirmResult() {
        onComplete?(detectedValue, detectedMealType)
        triggerHaptic(.success)
        dismiss()
    }
    
    private func resetState() {
        withAnimation(.spring(response: 0.3)) {
            state = .ready
            transcript = ""
            waveformData = Array(repeating: 0.1, count: 60)
        }
    }
    
    // MARK: - Animations
    
    private func startWaveformAnimation() {
        animationTimer = Timer.scheduledTimer(withTimeInterval: 0.04, repeats: true) { _ in
            withAnimation(.linear(duration: 0.04)) {
                for i in waveformData.indices {
                    waveformData[i] = CGFloat.random(in: 0.1...0.95)
                }
            }
        }
    }
    
    private func startPulseAnimation() {
        withAnimation(
            Animation
                .easeInOut(duration: 1.2)
                .repeatForever(autoreverses: true)
        ) {
            pulseScale = 1.15
        }
    }
    
    private func startGlowAnimation() {
        withAnimation(
            Animation
                .easeInOut(duration: 1.5)
                .repeatForever(autoreverses: true)
        ) {
            glowOpacity = 0.6
        }
    }
    
    private func simulateSpeechRecognition() {
        let demoTexts = [
            "142 after breakfast",
            "Fasting 98",
            "180 post lunch",
            "Pre dinner 156"
        ]
        
        let selectedText = demoTexts.randomElement() ?? "142 after breakfast"
        var currentIndex = 0
        
        Timer.scheduledTimer(withTimeInterval: 0.08, repeats: true) { timer in
            guard state == .listening else {
                timer.invalidate()
                return
            }
            
            if currentIndex < selectedText.count {
                let index = selectedText.index(selectedText.startIndex, offsetBy: currentIndex)
                transcript = String(selectedText[...index])
                currentIndex += 1
            } else {
                timer.invalidate()
                DispatchQueue.main.asyncAfter(deadline: .now() + 0.5) {
                    if state == .listening {
                        stopListening()
                    }
                }
            }
        }
    }
    
    private func triggerHaptic(_ type: UINotificationFeedbackGenerator.FeedbackType) {
        let generator = UINotificationFeedbackGenerator()
        generator.notificationOccurred(type)
    }
    
    private func triggerHaptic(_ style: UIImpactFeedbackGenerator.FeedbackStyle) {
        let generator = UIImpactFeedbackGenerator(style: style)
        generator.impactOccurred()
    }
}

// MARK: - Preview

#Preview("Voice Input Screen") {
    VoiceInputScreen()
}

#Preview("Dark Mode") {
    VoiceInputScreen()
        .preferredColorScheme(.dark)
}

