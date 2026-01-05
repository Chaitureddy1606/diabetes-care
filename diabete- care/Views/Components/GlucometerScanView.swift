//
//  GlucometerScanView.swift
//  diabete- care
//
//  Glucometer Scan View for Glucose Logging
//  Exceptional UI with camera guidance and OCR processing
//
//  Features:
//  - Camera viewfinder with guidance overlay
//  - Animated scan frame
//  - OCR processing visualization
//  - Bluetooth device list (future)
//  - Result confirmation UI
//

import SwiftUI
import AVFoundation

// MARK: - Glucometer Scan State

enum GlucometerScanState {
    case idle
    case scanning
    case processing
    case success(glucoseValue: Int)
    case error(message: String)
}

// MARK: - Glucometer Scan View

struct GlucometerScanView: View {
    @Binding var glucoseValue: Int
    @Binding var mealType: SimpleMealType
    let onComplete: () -> Void
    
    @State private var state: GlucometerScanState = .idle
    @State private var scanProgress: CGFloat = 0
    @State private var scanLineOffset: CGFloat = 0
    @State private var cornerPulse: CGFloat = 1.0
    @State private var showCameraPermissionAlert = false
    @State private var detectedValue: Int = 0
    
    @Environment(\.colorScheme) var colorScheme
    
    private let accentColor = DesignSystem.Colors.teal
    private let scanFrameSize: CGFloat = 260
    
    var body: some View {
        VStack(spacing: 24) {
            // Header
            scanHeader
            
            // Camera viewfinder / Demo area
            scanViewfinder
            
            // Instructions or result
            instructionsOrResult
            
            // Action button
            actionButton
        }
        .padding(.horizontal, 20)
        .padding(.vertical, 24)
    }
    
    // MARK: - Scan Header
    
    private var scanHeader: some View {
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
        case .idle: return "Scan Glucometer"
        case .scanning: return "Scanning..."
        case .processing: return "Reading Value..."
        case .success: return "Value Detected!"
        case .error: return "Try Again"
        }
    }
    
    private var headerSubtitle: String {
        switch state {
        case .idle: return "Point your camera at the glucometer display"
        case .scanning: return "Hold steady, detecting numbers..."
        case .processing: return "Extracting glucose reading..."
        case .success(let value): return "\(value) mg/dL detected"
        case .error(let message): return message
        }
    }
    
    // MARK: - Scan Viewfinder
    
    private var scanViewfinder: some View {
        ZStack {
            // Background
            RoundedRectangle(cornerRadius: DesignSystem.CornerRadius.card)
                .fill(DesignSystem.Colors.cardSurface)
                .frame(width: scanFrameSize + 40, height: scanFrameSize + 80)
            
            // Demo glucometer image area
            demoGlucometerArea
            
            // Scan frame overlay
            scanFrameOverlay
            
            // Scanning line animation
            if case .scanning = state {
                scanningLine
            }
            
            // Processing overlay
            if case .processing = state {
                processingOverlay
            }
            
            // Success overlay
            if case .success = state {
                successOverlay
            }
        }
        .frame(height: scanFrameSize + 100)
    }
    
    // MARK: - Demo Glucometer Area
    
    private var demoGlucometerArea: some View {
        ZStack {
            // Glucometer device shape
            RoundedRectangle(cornerRadius: 16)
                .fill(
                    LinearGradient(
                        colors: [
                            Color(red: 0.2, green: 0.2, blue: 0.25),
                            Color(red: 0.15, green: 0.15, blue: 0.18)
                        ],
                        startPoint: .top,
                        endPoint: .bottom
                    )
                )
                .frame(width: 180, height: 220)
            
            // Screen area
            VStack(spacing: 0) {
                // Brand area
                RoundedRectangle(cornerRadius: 4)
                    .fill(Color.gray.opacity(0.3))
                    .frame(width: 60, height: 8)
                    .padding(.top, 12)
                
                Spacer()
                
                // Display screen
                ZStack {
                    RoundedRectangle(cornerRadius: 8)
                        .fill(Color(red: 0.75, green: 0.82, blue: 0.72))
                        .frame(width: 140, height: 70)
                    
                    // Display value
                    HStack(alignment: .bottom, spacing: 4) {
                        Text(displayValue)
                            .font(.system(size: 42, weight: .bold, design: .monospaced))
                            .foregroundColor(Color(red: 0.1, green: 0.1, blue: 0.1))
                        
                        Text("mg/dL")
                            .font(.system(size: 10, weight: .medium))
                            .foregroundColor(Color(red: 0.2, green: 0.2, blue: 0.2))
                            .padding(.bottom, 8)
                    }
                }
                
                Spacer()
                
                // Button area
                Circle()
                    .fill(Color.gray.opacity(0.4))
                    .frame(width: 40, height: 40)
                    .padding(.bottom, 16)
            }
            .frame(width: 180, height: 220)
        }
    }
    
    private var displayValue: String {
        switch state {
        case .success(let value):
            return "\(value)"
        case .processing, .scanning:
            return "\(detectedValue)"
        default:
            return "---"
        }
    }
    
    // MARK: - Scan Frame Overlay
    
    private var scanFrameOverlay: some View {
        Canvas { context, size in
            let frameWidth: CGFloat = scanFrameSize
            let frameHeight: CGFloat = scanFrameSize
            let centerX = size.width / 2
            let centerY = size.height / 2
            let cornerLength: CGFloat = 30
            let lineWidth: CGFloat = 4
            
            let rect = CGRect(
                x: centerX - frameWidth / 2,
                y: centerY - frameHeight / 2,
                width: frameWidth,
                height: frameHeight
            )
            
            let isScanning: Bool
            if case .scanning = state {
                isScanning = true
            } else {
                isScanning = false
            }
            
            let cornerColor = isScanning ? accentColor : Color.white.opacity(0.8)
            
            // Top-left corner
            var topLeft = Path()
            topLeft.move(to: CGPoint(x: rect.minX, y: rect.minY + cornerLength))
            topLeft.addLine(to: CGPoint(x: rect.minX, y: rect.minY))
            topLeft.addLine(to: CGPoint(x: rect.minX + cornerLength, y: rect.minY))
            context.stroke(topLeft, with: .color(cornerColor), style: StrokeStyle(lineWidth: lineWidth, lineCap: .round))
            
            // Top-right corner
            var topRight = Path()
            topRight.move(to: CGPoint(x: rect.maxX - cornerLength, y: rect.minY))
            topRight.addLine(to: CGPoint(x: rect.maxX, y: rect.minY))
            topRight.addLine(to: CGPoint(x: rect.maxX, y: rect.minY + cornerLength))
            context.stroke(topRight, with: .color(cornerColor), style: StrokeStyle(lineWidth: lineWidth, lineCap: .round))
            
            // Bottom-left corner
            var bottomLeft = Path()
            bottomLeft.move(to: CGPoint(x: rect.minX, y: rect.maxY - cornerLength))
            bottomLeft.addLine(to: CGPoint(x: rect.minX, y: rect.maxY))
            bottomLeft.addLine(to: CGPoint(x: rect.minX + cornerLength, y: rect.maxY))
            context.stroke(bottomLeft, with: .color(cornerColor), style: StrokeStyle(lineWidth: lineWidth, lineCap: .round))
            
            // Bottom-right corner
            var bottomRight = Path()
            bottomRight.move(to: CGPoint(x: rect.maxX - cornerLength, y: rect.maxY))
            bottomRight.addLine(to: CGPoint(x: rect.maxX, y: rect.maxY))
            bottomRight.addLine(to: CGPoint(x: rect.maxX, y: rect.maxY - cornerLength))
            context.stroke(bottomRight, with: .color(cornerColor), style: StrokeStyle(lineWidth: lineWidth, lineCap: .round))
        }
        .frame(width: scanFrameSize + 40, height: scanFrameSize + 80)
        .scaleEffect(cornerPulse)
    }
    
    // MARK: - Scanning Line
    
    private var scanningLine: some View {
        Rectangle()
            .fill(
                LinearGradient(
                    colors: [
                        Color.clear,
                        accentColor.opacity(0.8),
                        accentColor,
                        accentColor.opacity(0.8),
                        Color.clear
                    ],
                    startPoint: .leading,
                    endPoint: .trailing
                )
            )
            .frame(width: scanFrameSize - 20, height: 3)
            .offset(y: scanLineOffset)
            .onAppear {
                withAnimation(
                    Animation
                        .easeInOut(duration: 1.5)
                        .repeatForever(autoreverses: true)
                ) {
                    scanLineOffset = (scanFrameSize / 2) - 20
                }
            }
    }
    
    // MARK: - Processing Overlay
    
    private var processingOverlay: some View {
        ZStack {
            // Semi-transparent background
            RoundedRectangle(cornerRadius: 24)
                .fill(Color.black.opacity(0.5))
                .frame(width: scanFrameSize + 40, height: scanFrameSize + 80)
            
            // Processing indicator
            VStack(spacing: 16) {
                // Circular progress
                ZStack {
                    Circle()
                        .stroke(Color.white.opacity(0.2), lineWidth: 4)
                        .frame(width: 60, height: 60)
                    
                    Circle()
                        .trim(from: 0, to: scanProgress)
                        .stroke(accentColor, style: StrokeStyle(lineWidth: 4, lineCap: .round))
                        .frame(width: 60, height: 60)
                        .rotationEffect(.degrees(-90))
                    
                    Image(systemName: "text.viewfinder")
                        .font(.system(size: 24, weight: .medium))
                        .foregroundColor(.white)
                }
                
                Text("Reading digits...")
                    .font(.system(size: 14, weight: .medium))
                    .foregroundColor(.white)
            }
        }
        .onAppear {
            animateProcessing()
        }
    }
    
    // MARK: - Success Overlay
    
    private var successOverlay: some View {
        ZStack {
            // Success background
            RoundedRectangle(cornerRadius: 24)
                .fill(Color(red: 0.20, green: 0.78, blue: 0.35).opacity(0.2))
                .frame(width: scanFrameSize + 40, height: scanFrameSize + 80)
            
            // Checkmark
            VStack(spacing: 16) {
                ZStack {
                    Circle()
                        .fill(Color(red: 0.20, green: 0.78, blue: 0.35))
                        .frame(width: 70, height: 70)
                    
                    Image(systemName: "checkmark")
                        .font(.system(size: 32, weight: .bold))
                        .foregroundColor(.white)
                }
                
                if case .success(let value) = state {
                    Text("\(value) mg/dL")
                        .font(.system(size: 28, weight: .bold))
                        .foregroundColor(colorScheme == .dark ? .white : DesignSystem.Colors.gray80)
                }
            }
        }
    }
    
    // MARK: - Instructions or Result
    
    private var instructionsOrResult: some View {
        VStack(spacing: 12) {
            if case .idle = state {
                // Instructions
                HStack(spacing: 20) {
                    instructionStep(number: "1", text: "Position glucometer")
                    instructionStep(number: "2", text: "Align display")
                    instructionStep(number: "3", text: "Tap scan")
                }
            } else if case .success(let value) = state {
                // Result confirmation
                VStack(spacing: 8) {
                    Text("Detected Reading")
                        .font(.system(size: 14, weight: .medium))
                        .foregroundColor(colorScheme == .dark ? .white.opacity(0.6) : DesignSystem.Colors.gray60)
                    
                    HStack(alignment: .bottom, spacing: 4) {
                        Text("\(value)")
                            .font(.system(size: 36, weight: .bold))
                            .foregroundColor(GlucoseRange.color(for: value))
                        
                        Text("mg/dL")
                            .font(.system(size: 16, weight: .medium))
                            .foregroundColor(colorScheme == .dark ? .white.opacity(0.6) : DesignSystem.Colors.gray60)
                            .padding(.bottom, 4)
                    }
                    
                    Text(GlucoseRange.label(for: value))
                        .font(.system(size: 14, weight: .medium))
                        .foregroundColor(GlucoseRange.color(for: value))
                }
            }
        }
        .frame(minHeight: 60)
    }
    
    private func instructionStep(number: String, text: String) -> some View {
        VStack(spacing: 6) {
            ZStack {
                Circle()
                    .fill(accentColor.opacity(0.15))
                    .frame(width: 28, height: 28)
                
                Text(number)
                    .font(.system(size: 14, weight: .bold))
                    .foregroundColor(accentColor)
            }
            
            Text(text)
                .font(.system(size: 11, weight: .medium))
                .foregroundColor(colorScheme == .dark ? .white.opacity(0.6) : DesignSystem.Colors.gray60)
                .multilineTextAlignment(.center)
        }
    }
    
    // MARK: - Action Button
    
    private var actionButton: some View {
        Group {
            switch state {
            case .idle:
                Button(action: startScanning) {
                    HStack(spacing: 10) {
                        Image(systemName: "camera.viewfinder")
                            .font(.system(size: 18, weight: .semibold))
                        Text("Start Scanning")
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
                
            case .scanning:
                Button(action: cancelScanning) {
                    HStack(spacing: 10) {
                        Image(systemName: "xmark")
                            .font(.system(size: 16, weight: .semibold))
                        Text("Cancel")
                            .font(.system(size: 16, weight: .semibold))
                    }
                    .foregroundColor(.white)
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 16)
                    .background(
                        RoundedRectangle(cornerRadius: 14)
                            .fill(Color.gray.opacity(0.5))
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
    
    // MARK: - Actions
    
    private func startScanning() {
        withAnimation(.spring(response: 0.3)) {
            state = .scanning
            scanLineOffset = -(scanFrameSize / 2) + 20
        }
        
        // Start corner pulse animation
        withAnimation(
            Animation
                .easeInOut(duration: 0.8)
                .repeatForever(autoreverses: true)
        ) {
            cornerPulse = 1.02
        }
        
        // Simulate scanning detection
        simulateScanning()
        
        triggerHaptic(.medium)
    }
    
    private func cancelScanning() {
        resetState()
        triggerHaptic(.light)
    }
    
    private func simulateScanning() {
        // Simulate detecting digits over time
        var currentValue = 0
        
        Timer.scheduledTimer(withTimeInterval: 0.3, repeats: true) { timer in
            guard case .scanning = state else {
                timer.invalidate()
                return
            }
            
            // Simulate digit detection
            currentValue = Int.random(in: 100...200)
            detectedValue = currentValue
            
            // After some time, "detect" the value
            DispatchQueue.main.asyncAfter(deadline: .now() + 2.0) {
                if case .scanning = state {
                    timer.invalidate()
                    withAnimation(.spring(response: 0.3)) {
                        state = .processing
                    }
                    // Trigger processing
                    processScannedImage()
                }
            }
        }
    }
    
    private func processScannedImage() {
        // Simulate OCR processing
        DispatchQueue.main.asyncAfter(deadline: .now() + 1.5) {
            // Generate a realistic glucose value
            let detectedGlucose = Int.random(in: 85...180)
            
            withAnimation(.spring(response: 0.3)) {
                state = .success(glucoseValue: detectedGlucose)
                glucoseValue = detectedGlucose
            }
            
            triggerHaptic(.success)
        }
    }
    
    private func animateProcessing() {
        withAnimation(
            Animation
                .easeInOut(duration: 1.5)
        ) {
            scanProgress = 1.0
        }
    }
    
    private func confirmResult() {
        onComplete()
        triggerHaptic(.success)
    }
    
    private func resetState() {
        withAnimation(.spring(response: 0.3)) {
            state = .idle
            scanProgress = 0
            scanLineOffset = 0
            cornerPulse = 1.0
            detectedValue = 0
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

#Preview("Glucometer Scan View") {
    ZStack {
        Color(red: 0.96, green: 0.96, blue: 0.98)
            .ignoresSafeArea()
        
        GlucometerScanView(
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
        
        GlucometerScanView(
            glucoseValue: .constant(120),
            mealType: .constant(.fasting),
            onComplete: {}
        )
    }
    .preferredColorScheme(.dark)
}

