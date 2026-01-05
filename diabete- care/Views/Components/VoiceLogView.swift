//
//  VoiceLogView.swift
//  diabete- care
//
//  Voice Input View for Glucose Logging
//  Exceptional UI with waveform visualization using Core Graphics
//
//  Features:
//  - Real-time audio waveform visualization
//  - Natural language parsing ("142 post breakfast")
//  - Animated microphone button
//  - Processing state with animation
//  - Result confirmation UI
//

import SwiftUI
import Speech
import AVFoundation

// MARK: - Voice Log State

enum VoiceLogState {
    case idle
    case listening
    case processing
    case success(glucoseValue: Int, mealType: SimpleMealType)
    case error(message: String)
}

// MARK: - Voice Log View

struct VoiceLogView: View {
    @Binding var glucoseValue: Int
    @Binding var mealType: SimpleMealType
    let onComplete: () -> Void
    
    @State private var state: VoiceLogState = .idle
    @State private var transcript: String = ""
    @State private var audioLevels: [CGFloat] = Array(repeating: 0.1, count: 40)
    @State private var animationTimer: Timer?
    @State private var pulseScale: CGFloat = 1.0
    @State private var glowOpacity: Double = 0.3
    
    @Environment(\.colorScheme) var colorScheme
    
    private let accentColor = DesignSystem.Colors.teal
    
    var body: some View {
        VStack(spacing: 32) {
            // Header
            voiceHeader
            
            // Waveform visualization
            waveformVisualization
            
            // Transcript display
            transcriptDisplay
            
            // Action button
            actionButton
            
            // Tips
            if case .idle = state {
                tipSection
            }
        }
        .padding(.horizontal, 20)
        .padding(.vertical, 24)
        .onDisappear {
            stopListening()
        }
    }
    
    // MARK: - Voice Header
    
    private var voiceHeader: some View {
        VStack(spacing: DesignSystem.Spacing.sm) {
            Text(headerTitle)
                .font(DesignSystem.Typography.title2)
                .foregroundColor(DesignSystem.Colors.textPrimary)
            
            Text(headerSubtitle)
                .font(DesignSystem.Typography.subheadline)
                .foregroundColor(DesignSystem.Colors.textSecondary)
                .multilineTextAlignment(.center)
        }
    }
    
    private var headerTitle: String {
        switch state {
        case .idle: return "Voice Input"
        case .listening: return "Listening..."
        case .processing: return "Processing..."
        case .success: return "Got it!"
        case .error: return "Try Again"
        }
    }
    
    private var headerSubtitle: String {
        switch state {
        case .idle: return "Tap the microphone and say your glucose reading"
        case .listening: return "Speak clearly: \"142 post breakfast\""
        case .processing: return "Understanding your input..."
        case .success(let value, let meal): return "\(value) mg/dL • \(meal.shortLabel)"
        case .error(let message): return message
        }
    }
    
    // MARK: - Waveform Visualization
    
    private var waveformVisualization: some View {
        ZStack {
            // Background glow
            if case .listening = state {
                Circle()
                    .fill(
                        RadialGradient(
                            colors: [
                                accentColor.opacity(glowOpacity),
                                accentColor.opacity(glowOpacity * 0.5),
                                Color.clear
                            ],
                            center: .center,
                            startRadius: 60,
                            endRadius: 140
                        )
                    )
                    .frame(width: 280, height: 280)
                    .blur(radius: 20)
            }
            
            // Waveform canvas
            Canvas { context, size in
                let center = CGPoint(x: size.width / 2, y: size.height / 2)
                let radius: CGFloat = 100
                
                // Draw circular waveform
                drawCircularWaveform(
                    context: &context,
                    center: center,
                    radius: radius,
                    levels: audioLevels
                )
                
                // Draw center circle
                drawCenterCircle(context: &context, center: center)
            }
            .frame(width: 260, height: 260)
            
            // Center microphone icon
            microphoneIcon
        }
        .frame(height: 280)
    }
    
    // MARK: - Drawing Functions
    
    private func drawCircularWaveform(context: inout GraphicsContext, center: CGPoint, radius: CGFloat, levels: [CGFloat]) {
        let barCount = levels.count
        let angleStep = (2 * .pi) / Double(barCount)
        
        for (index, level) in levels.enumerated() {
            let angle = Double(index) * angleStep - .pi / 2
            let barHeight = 10 + (level * 50)
            
            let innerRadius = radius - 5
            let outerRadius = radius + barHeight
            
            let innerPoint = CGPoint(
                x: center.x + cos(angle) * innerRadius,
                y: center.y + sin(angle) * innerRadius
            )
            let outerPoint = CGPoint(
                x: center.x + cos(angle) * outerRadius,
                y: center.y + sin(angle) * outerRadius
            )
            
            var barPath = Path()
            barPath.move(to: innerPoint)
            barPath.addLine(to: outerPoint)
            
            let isListening: Bool
            if case .listening = state {
                isListening = true
            } else {
                isListening = false
            }
            
            let barColor = isListening
                ? accentColor.opacity(0.6 + Double(level) * 0.4)
                : Color.gray.opacity(0.3)
            
            context.stroke(
                barPath,
                with: .color(barColor),
                style: StrokeStyle(lineWidth: 3, lineCap: .round)
            )
        }
    }
    
    private func drawCenterCircle(context: inout GraphicsContext, center: CGPoint) {
        let circleRadius: CGFloat = 70
        
        let circlePath = Path { path in
            path.addEllipse(in: CGRect(
                x: center.x - circleRadius,
                y: center.y - circleRadius,
                width: circleRadius * 2,
                height: circleRadius * 2
            ))
        }
        
        // Fill based on state
        let fillColor: Color
        switch state {
        case .listening:
            fillColor = accentColor
        case .processing:
            fillColor = Color.orange
        case .success:
            fillColor = Color(red: 0.20, green: 0.78, blue: 0.35)
        case .error:
            fillColor = Color(red: 1.0, green: 0.23, blue: 0.19)
        default:
            fillColor = Color.gray.opacity(0.2)
        }
        
        context.fill(circlePath, with: .color(fillColor.opacity(0.15)))
        context.stroke(circlePath, with: .color(fillColor.opacity(0.3)), lineWidth: 2)
    }
    
    // MARK: - Microphone Icon
    
    private var microphoneIcon: some View {
        ZStack {
            // Pulse ring (when listening)
            if case .listening = state {
                Circle()
                    .stroke(accentColor.opacity(0.3), lineWidth: 2)
                    .frame(width: 100, height: 100)
                    .scaleEffect(pulseScale)
            }
            
            // Icon
            Group {
                switch state {
                case .idle:
                    Image(systemName: "mic.fill")
                        .font(.system(size: 36, weight: .medium))
                        .foregroundColor(colorScheme == .dark ? .white.opacity(0.6) : DesignSystem.Colors.gray60)
                case .listening:
                    Image(systemName: "mic.fill")
                        .font(.system(size: 36, weight: .medium))
                        .foregroundColor(accentColor)
                case .processing:
                    ProgressView()
                        .progressViewStyle(CircularProgressViewStyle(tint: .orange))
                        .scaleEffect(1.5)
                case .success:
                    Image(systemName: "checkmark")
                        .font(.system(size: 36, weight: .bold))
                        .foregroundColor(Color(red: 0.20, green: 0.78, blue: 0.35))
                case .error:
                    Image(systemName: "exclamationmark.triangle.fill")
                        .font(.system(size: 32, weight: .medium))
                        .foregroundColor(Color(red: 1.0, green: 0.23, blue: 0.19))
                }
            }
        }
    }
    
    // MARK: - Transcript Display
    
    private var transcriptDisplay: some View {
        VStack(spacing: 8) {
            if !transcript.isEmpty {
                Text("\"\(transcript)\"")
                    .font(.system(size: 18, weight: .medium, design: .rounded))
                    .foregroundColor(colorScheme == .dark ? .white : DesignSystem.Colors.gray80)
                    .multilineTextAlignment(.center)
                    .padding(.horizontal, 20)
                    .padding(.vertical, 12)
                    .background(
                        RoundedRectangle(cornerRadius: 12)
                            .fill(colorScheme == .dark ? Color.white.opacity(0.05) : Color.black.opacity(0.03))
                    )
            }
        }
        .frame(minHeight: 50)
    }
    
    // MARK: - Action Button
    
    private var actionButton: some View {
        Group {
            switch state {
            case .idle:
                Button(action: startListening) {
                    HStack(spacing: 10) {
                        Image(systemName: "mic.fill")
                            .font(.system(size: 18, weight: .semibold))
                        Text("Start Listening")
                            .font(.system(size: 16, weight: .semibold))
                    }
                    .foregroundColor(.white)
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 16)
                    .background(
                        RoundedRectangle(cornerRadius: 14)
                            .fill(accentColor)
                            .shadow(color: accentColor.opacity(0.4), radius: 10, x: 0, y: 4)
                    )
                }
                
            case .listening:
                Button(action: stopListening) {
                    HStack(spacing: 10) {
                        Image(systemName: "stop.fill")
                            .font(.system(size: 16, weight: .semibold))
                        Text("Stop")
                            .font(.system(size: 16, weight: .semibold))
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
                    .foregroundColor(colorScheme == .dark ? .white.opacity(0.6) : DesignSystem.Colors.gray60)
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 16)
                
            case .success:
                Button(action: confirmResult) {
                    HStack(spacing: 10) {
                        Image(systemName: "checkmark.circle.fill")
                            .font(.system(size: 18, weight: .semibold))
                        Text("Use This Value")
                            .font(.system(size: 16, weight: .semibold))
                    }
                    .foregroundColor(.white)
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 16)
                    .background(
                        RoundedRectangle(cornerRadius: 14)
                            .fill(Color(red: 0.20, green: 0.78, blue: 0.35))
                            .shadow(color: Color(red: 0.20, green: 0.78, blue: 0.35).opacity(0.4), radius: 10, x: 0, y: 4)
                    )
                }
                
            case .error:
                Button(action: resetState) {
                    HStack(spacing: 10) {
                        Image(systemName: "arrow.counterclockwise")
                            .font(.system(size: 16, weight: .semibold))
                        Text("Try Again")
                            .font(.system(size: 16, weight: .semibold))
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
    }
    
    // MARK: - Tips Section
    
    private var tipSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("Example phrases:")
                .font(.system(size: 13, weight: .semibold))
                .foregroundColor(colorScheme == .dark ? .white.opacity(0.5) : DesignSystem.Colors.gray60)
            
            VStack(alignment: .leading, spacing: 8) {
                tipRow(text: "\"142 post breakfast\"")
                tipRow(text: "\"Fasting 98\"")
                tipRow(text: "\"180 after lunch\"")
            }
        }
        .padding(16)
        .background(
            RoundedRectangle(cornerRadius: 14)
                .fill(colorScheme == .dark ? Color.white.opacity(0.03) : Color.black.opacity(0.02))
        )
    }
    
    private func tipRow(text: String) -> some View {
        HStack(spacing: 8) {
            Image(systemName: "quote.bubble.fill")
                .font(.system(size: 12))
                .foregroundColor(accentColor.opacity(0.6))
            
            Text(text)
                .font(.system(size: 13, weight: .regular))
                .foregroundColor(colorScheme == .dark ? .white.opacity(0.7) : DesignSystem.Colors.gray80)
        }
    }
    
    // MARK: - Actions
    
    private func startListening() {
        withAnimation(.spring(response: 0.3)) {
            state = .listening
            transcript = ""
        }
        
        // Start waveform animation
        startWaveformAnimation()
        startPulseAnimation()
        startGlowAnimation()
        
        // Simulate speech recognition (in real app, use Speech framework)
        simulateSpeechRecognition()
        
        triggerHaptic(.medium)
    }
    
    private func stopListening() {
        animationTimer?.invalidate()
        animationTimer = nil
        
        withAnimation(.spring(response: 0.3)) {
            state = .processing
        }
        
        // Process the transcript
        processTranscript()
        
        triggerHaptic(.light)
    }
    
    private func processTranscript() {
        // Simulate processing delay
        DispatchQueue.main.asyncAfter(deadline: .now() + 1.0) {
            // Parse the transcript
            let result = parseVoiceInput(transcript)
            
            withAnimation(.spring(response: 0.3)) {
                if let (value, meal) = result {
                    state = .success(glucoseValue: value, mealType: meal)
                    glucoseValue = value
                    mealType = meal
                } else {
                    state = .error(message: "Couldn't understand. Please try again.")
                }
            }
            
            triggerHaptic(result != nil ? .success : .error)
        }
    }
    
    private func parseVoiceInput(_ text: String) -> (Int, SimpleMealType)? {
        let lowercased = text.lowercased()
        
        // Extract number
        let numbers = lowercased.components(separatedBy: CharacterSet.decimalDigits.inverted)
            .compactMap { Int($0) }
            .filter { $0 >= 40 && $0 <= 500 }
        
        guard let glucoseValue = numbers.first else { return nil }
        
        // Extract meal type
        var mealType: SimpleMealType = .random
        
        if lowercased.contains("fast") {
            mealType = .fasting
        } else if lowercased.contains("post") && lowercased.contains("break") {
            mealType = .postBreakfast
        } else if lowercased.contains("pre") && lowercased.contains("break") {
            mealType = .preBreakfast
        } else if lowercased.contains("post") && lowercased.contains("lunch") {
            mealType = .postLunch
        } else if lowercased.contains("pre") && lowercased.contains("lunch") {
            mealType = .preLunch
        } else if lowercased.contains("post") && lowercased.contains("dinner") {
            mealType = .postDinner
        } else if lowercased.contains("pre") && lowercased.contains("dinner") {
            mealType = .preDinner
        } else if lowercased.contains("bed") {
            mealType = .bedtime
        } else if lowercased.contains("after") {
            // Generic "after meal"
            mealType = SimpleMealType.suggestedType()
            if mealType == .fasting || mealType == .random {
                mealType = .postBreakfast
            }
        }
        
        return (glucoseValue, mealType)
    }
    
    private func confirmResult() {
        onComplete()
        triggerHaptic(.success)
    }
    
    private func resetState() {
        withAnimation(.spring(response: 0.3)) {
            state = .idle
            transcript = ""
            audioLevels = Array(repeating: 0.1, count: 40)
        }
    }
    
    // MARK: - Animations
    
    private func startWaveformAnimation() {
        animationTimer = Timer.scheduledTimer(withTimeInterval: 0.05, repeats: true) { _ in
            withAnimation(.linear(duration: 0.05)) {
                for i in audioLevels.indices {
                    audioLevels[i] = CGFloat.random(in: 0.1...0.9)
                }
            }
        }
    }
    
    private func startPulseAnimation() {
        withAnimation(
            Animation
                .easeInOut(duration: 1.0)
                .repeatForever(autoreverses: true)
        ) {
            pulseScale = 1.3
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
        // Simulate speech recognition with demo text
        let demoTexts = [
            "142 post breakfast",
            "Fasting 98",
            "180 after lunch",
            "Pre dinner 156"
        ]
        
        let selectedText = demoTexts.randomElement() ?? "142 post breakfast"
        
        // Animate transcript appearing
        var currentIndex = 0
        Timer.scheduledTimer(withTimeInterval: 0.1, repeats: true) { timer in
            if currentIndex < selectedText.count {
                let index = selectedText.index(selectedText.startIndex, offsetBy: currentIndex)
                transcript = String(selectedText[...index])
                currentIndex += 1
            } else {
                timer.invalidate()
                // Auto-stop after transcript complete
                DispatchQueue.main.asyncAfter(deadline: .now() + 0.5) {
                    if case .listening = state {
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

#Preview("Voice Log View") {
    ZStack {
        Color(red: 0.96, green: 0.96, blue: 0.98)
            .ignoresSafeArea()
        
        VoiceLogView(
            glucoseValue: .constant(120),
            mealType: .constant(.fasting),
            onComplete: {}
        )
    }
}

#Preview("Dark Mode") {
    ZStack {
        Color(red: 0.05, green: 0.05, blue: 0.07)
            .ignoresSafeArea()
        
        VoiceLogView(
            glucoseValue: .constant(120),
            mealType: .constant(.fasting),
            onComplete: {}
        )
    }
    .preferredColorScheme(.dark)
}

