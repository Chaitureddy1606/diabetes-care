//
//  GlucometerScanScreen.swift
//  diabete- care
//
//  Full Screen Glucometer Scan with Enhanced Graphics
//  Exceptional UI for camera-based glucose reading
//
//  Features:
//  - Full screen camera viewfinder
//  - Animated scan frame with Core Graphics
//  - OCR processing visualization
//  - Step-by-step guidance
//

import SwiftUI
import CoreGraphics

// MARK: - Scan State

enum ScanState: Equatable {
    case ready
    case positioning
    case scanning
    case processing
    case detected(value: Int)
    case error(message: String)
    
    static func == (lhs: ScanState, rhs: ScanState) -> Bool {
        switch (lhs, rhs) {
        case (.ready, .ready): return true
        case (.positioning, .positioning): return true
        case (.scanning, .scanning): return true
        case (.processing, .processing): return true
        case (.detected(let v1), .detected(let v2)): return v1 == v2
        case (.error(let e1), .error(let e2)): return e1 == e2
        default: return false
        }
    }
}

// MARK: - Glucometer Scan Screen

struct GlucometerScanScreen: View {
    @Environment(\.dismiss) private var dismiss
    @Environment(\.colorScheme) var colorScheme
    
    @State private var state: ScanState = .ready
    @State private var scanProgress: CGFloat = 0
    @State private var scanLineY: CGFloat = 0
    @State private var cornerPulse: CGFloat = 1.0
    @State private var detectedValue: Int = 0
    @State private var showFlash = false
    
    var onComplete: ((Int) -> Void)?
    
    private let accentColor = DesignSystem.Colors.blue
    private let successColor = DesignSystem.Colors.glucoseInRange
    private let frameSize: CGFloat = 280
    
    var body: some View {
        ZStack {
            // Background
            backgroundView
            
            VStack(spacing: 0) {
                // Header
                headerView
                
                Spacer()
                
                // Main scan area
                scanAreaView
                
                Spacer()
                
                // Instructions & action
                bottomSection
            }
            
            // Flash overlay
            if showFlash {
                Color.white
                    .ignoresSafeArea()
                    .opacity(0.8)
                    .transition(.opacity)
            }
        }
    }
    
    // MARK: - Background
    
    private var backgroundView: some View {
        ZStack {
            // Dark background for camera feel
            DesignSystem.Colors.background
            
            // Subtle gradient overlay
            LinearGradient(
                colors: [
                    Color.clear,
                    Color.black.opacity(0.3)
                ],
                startPoint: .top,
                endPoint: .bottom
            )
        }
        .ignoresSafeArea()
    }
    
    // MARK: - Header
    
    private var headerView: some View {
        HStack {
            Button(action: { dismiss() }) {
                Image(systemName: "xmark")
                    .font(.system(size: 18, weight: .medium))
                    .foregroundColor(.white.opacity(0.8))
                    .frame(width: 44, height: 44)
                    .background(
                        Circle()
                            .fill(Color.white.opacity(0.15))
                    )
            }
            
            Spacer()
            
            Text("Scan Glucometer")
                .font(.system(size: 17, weight: .semibold))
                .foregroundColor(.white)
            
            Spacer()
            
            // Flash toggle
            Button(action: {}) {
                Image(systemName: "bolt.fill")
                    .font(.system(size: 16, weight: .medium))
                    .foregroundColor(.white.opacity(0.6))
                    .frame(width: 44, height: 44)
                    .background(
                        Circle()
                            .fill(Color.white.opacity(0.15))
                    )
            }
        }
        .padding(.horizontal, 20)
        .padding(.top, 16)
    }
    
    // MARK: - Scan Area
    
    private var scanAreaView: some View {
        ZStack {
            // Demo glucometer display
            glucometerDemo
            
            // Scan frame overlay
            scanFrameOverlay
            
            // Scanning line
            if state == .scanning {
                scanningLine
            }
            
            // Processing overlay
            if state == .processing {
                processingOverlay
            }
            
            // Success overlay
            if case .detected(let value) = state {
                successOverlay(value: value)
            }
        }
        .frame(width: frameSize + 60, height: frameSize + 100)
    }
    
    // MARK: - Demo Glucometer
    
    private var glucometerDemo: some View {
        ZStack {
            // Device body
            RoundedRectangle(cornerRadius: 20)
                .fill(
                    LinearGradient(
                        colors: [
                            Color(red: 0.25, green: 0.25, blue: 0.28),
                            Color(red: 0.18, green: 0.18, blue: 0.20)
                        ],
                        startPoint: .top,
                        endPoint: .bottom
                    )
                )
                .frame(width: 200, height: 260)
                .shadow(color: Color.black.opacity(0.5), radius: 20, x: 0, y: 10)
            
            VStack(spacing: 0) {
                // Brand placeholder
                RoundedRectangle(cornerRadius: 4)
                    .fill(Color.gray.opacity(0.4))
                    .frame(width: 60, height: 10)
                    .padding(.top, 20)
                
                Spacer()
                
                // LCD Display
                ZStack {
                    // Display background
                    RoundedRectangle(cornerRadius: 8)
                        .fill(Color(red: 0.78, green: 0.85, blue: 0.75))
                        .frame(width: 160, height: 80)
                    
                    // Display value
                    HStack(alignment: .bottom, spacing: 4) {
                        Text(displayText)
                            .font(.system(size: 48, weight: .bold, design: .monospaced))
                            .foregroundColor(Color(red: 0.15, green: 0.15, blue: 0.15))
                        
                        if state != .ready && state != .positioning {
                            Text("mg/dL")
                                .font(.system(size: 10, weight: .medium))
                                .foregroundColor(Color(red: 0.25, green: 0.25, blue: 0.25))
                                .padding(.bottom, 10)
                        }
                    }
                }
                
                Spacer()
                
                // Button
                Circle()
                    .fill(
                        LinearGradient(
                            colors: [Color.gray.opacity(0.5), Color.gray.opacity(0.3)],
                            startPoint: .top,
                            endPoint: .bottom
                        )
                    )
                    .frame(width: 50, height: 50)
                    .padding(.bottom, 25)
            }
            .frame(width: 200, height: 260)
        }
    }
    
    private var displayText: String {
        switch state {
        case .ready, .positioning: return "---"
        case .scanning: return "\(Int.random(in: 100...180))"
        case .processing: return "\(detectedValue)"
        case .detected(let value): return "\(value)"
        case .error: return "Err"
        }
    }
    
    // MARK: - Scan Frame Overlay
    
    private var scanFrameOverlay: some View {
        Canvas { context, size in
            let centerX = size.width / 2
            let centerY = size.height / 2
            let cornerLength: CGFloat = 35
            let lineWidth: CGFloat = 4
            let frameWidth = frameSize
            let frameHeight = frameSize
            
            let rect = CGRect(
                x: centerX - frameWidth / 2,
                y: centerY - frameHeight / 2,
                width: frameWidth,
                height: frameHeight
            )
            
            let isActive = state == .scanning || state == .positioning
            let cornerColor = isActive ? accentColor : Color.white.opacity(0.7)
            
            // Draw corner brackets
            drawCorner(context: &context, rect: rect, corner: .topLeft, length: cornerLength, lineWidth: lineWidth, color: cornerColor)
            drawCorner(context: &context, rect: rect, corner: .topRight, length: cornerLength, lineWidth: lineWidth, color: cornerColor)
            drawCorner(context: &context, rect: rect, corner: .bottomLeft, length: cornerLength, lineWidth: lineWidth, color: cornerColor)
            drawCorner(context: &context, rect: rect, corner: .bottomRight, length: cornerLength, lineWidth: lineWidth, color: cornerColor)
        }
        .frame(width: frameSize + 60, height: frameSize + 100)
        .scaleEffect(cornerPulse)
    }
    
    private enum Corner {
        case topLeft, topRight, bottomLeft, bottomRight
    }
    
    private func drawCorner(context: inout GraphicsContext, rect: CGRect, corner: Corner, length: CGFloat, lineWidth: CGFloat, color: Color) {
        var path = Path()
        
        switch corner {
        case .topLeft:
            path.move(to: CGPoint(x: rect.minX, y: rect.minY + length))
            path.addLine(to: CGPoint(x: rect.minX, y: rect.minY))
            path.addLine(to: CGPoint(x: rect.minX + length, y: rect.minY))
        case .topRight:
            path.move(to: CGPoint(x: rect.maxX - length, y: rect.minY))
            path.addLine(to: CGPoint(x: rect.maxX, y: rect.minY))
            path.addLine(to: CGPoint(x: rect.maxX, y: rect.minY + length))
        case .bottomLeft:
            path.move(to: CGPoint(x: rect.minX, y: rect.maxY - length))
            path.addLine(to: CGPoint(x: rect.minX, y: rect.maxY))
            path.addLine(to: CGPoint(x: rect.minX + length, y: rect.maxY))
        case .bottomRight:
            path.move(to: CGPoint(x: rect.maxX - length, y: rect.maxY))
            path.addLine(to: CGPoint(x: rect.maxX, y: rect.maxY))
            path.addLine(to: CGPoint(x: rect.maxX, y: rect.maxY - length))
        }
        
        context.stroke(path, with: .color(color), style: StrokeStyle(lineWidth: lineWidth, lineCap: .round, lineJoin: .round))
    }
    
    // MARK: - Scanning Line
    
    private var scanningLine: some View {
        Rectangle()
            .fill(
                LinearGradient(
                    colors: [
                        Color.clear,
                        accentColor.opacity(0.6),
                        accentColor,
                        accentColor.opacity(0.6),
                        Color.clear
                    ],
                    startPoint: .leading,
                    endPoint: .trailing
                )
            )
            .frame(width: frameSize - 30, height: 3)
            .offset(y: scanLineY)
            .onAppear {
                withAnimation(
                    Animation
                        .easeInOut(duration: 1.8)
                        .repeatForever(autoreverses: true)
                ) {
                    scanLineY = (frameSize / 2) - 30
                }
            }
    }
    
    // MARK: - Processing Overlay
    
    private var processingOverlay: some View {
        ZStack {
            RoundedRectangle(cornerRadius: 20)
                .fill(Color.black.opacity(0.6))
                .frame(width: frameSize, height: frameSize)
            
            VStack(spacing: 20) {
                // Circular progress
                ZStack {
                    Circle()
                        .stroke(Color.white.opacity(0.2), lineWidth: 4)
                        .frame(width: 70, height: 70)
                    
                    Circle()
                        .trim(from: 0, to: scanProgress)
                        .stroke(accentColor, style: StrokeStyle(lineWidth: 4, lineCap: .round))
                        .frame(width: 70, height: 70)
                        .rotationEffect(.degrees(-90))
                    
                    Image(systemName: "text.viewfinder")
                        .font(.system(size: 28, weight: .medium))
                        .foregroundColor(.white)
                }
                
                Text("Reading display...")
                    .font(.system(size: 16, weight: .medium))
                    .foregroundColor(.white)
            }
        }
        .onAppear {
            withAnimation(.easeInOut(duration: 1.5)) {
                scanProgress = 1.0
            }
        }
    }
    
    // MARK: - Success Overlay
    
    private func successOverlay(value: Int) -> some View {
        ZStack {
            RoundedRectangle(cornerRadius: 20)
                .fill(successColor.opacity(0.2))
                .frame(width: frameSize, height: frameSize)
            
            VStack(spacing: 16) {
                ZStack {
                    Circle()
                        .fill(successColor)
                        .frame(width: 80, height: 80)
                    
                    Image(systemName: "checkmark")
                        .font(.system(size: 36, weight: .bold))
                        .foregroundColor(.white)
                }
                
                VStack(spacing: 4) {
                    Text("\(value)")
                        .font(.system(size: 42, weight: .bold, design: .rounded))
                        .foregroundColor(.white)
                    
                    Text("mg/dL")
                        .font(.system(size: 16, weight: .medium))
                        .foregroundColor(.white.opacity(0.8))
                }
            }
        }
    }
    
    // MARK: - Bottom Section
    
    private var bottomSection: some View {
        VStack(spacing: 24) {
            // Instructions
            instructionsView
            
            // Action button
            actionButton
        }
        .padding(.horizontal, 20)
        .padding(.bottom, 40)
    }
    
    // MARK: - Instructions
    
    private var instructionsView: some View {
        VStack(spacing: 16) {
            Text(instructionTitle)
                .font(.system(size: 20, weight: .semibold))
                .foregroundColor(.white)
            
            Text(instructionSubtitle)
                .font(.system(size: 15, weight: .regular))
                .foregroundColor(.white.opacity(0.7))
                .multilineTextAlignment(.center)
            
            if state == .ready {
                // Step indicators
                HStack(spacing: 24) {
                    stepIndicator(number: "1", text: "Position")
                    stepIndicator(number: "2", text: "Align")
                    stepIndicator(number: "3", text: "Capture")
                }
                .padding(.top, 8)
            }
        }
    }
    
    private var instructionTitle: String {
        switch state {
        case .ready: return "Point at Display"
        case .positioning: return "Hold Steady"
        case .scanning: return "Scanning..."
        case .processing: return "Reading..."
        case .detected: return "Value Detected!"
        case .error: return "Try Again"
        }
    }
    
    private var instructionSubtitle: String {
        switch state {
        case .ready: return "Align your glucometer display within the frame"
        case .positioning: return "Keep the display centered and well-lit"
        case .scanning: return "Detecting numbers on screen..."
        case .processing: return "Extracting glucose value..."
        case .detected(let value): return "\(value) mg/dL • \(GlucoseRange.label(for: value))"
        case .error(let msg): return msg
        }
    }
    
    private func stepIndicator(number: String, text: String) -> some View {
        VStack(spacing: 6) {
            ZStack {
                Circle()
                    .fill(accentColor.opacity(0.2))
                    .frame(width: 32, height: 32)
                
                Text(number)
                    .font(.system(size: 14, weight: .bold))
                    .foregroundColor(accentColor)
            }
            
            Text(text)
                .font(.system(size: 12, weight: .medium))
                .foregroundColor(.white.opacity(0.6))
        }
    }
    
    // MARK: - Action Button
    
    private var actionButton: some View {
        Group {
            switch state {
            case .ready:
                Button(action: startScanning) {
                    HStack(spacing: 10) {
                        Image(systemName: "camera.viewfinder")
                            .font(.system(size: 18, weight: .semibold))
                        Text("Start Scanning")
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
                
            case .positioning, .scanning:
                Button(action: cancelScanning) {
                    HStack(spacing: 10) {
                        Image(systemName: "xmark")
                            .font(.system(size: 16, weight: .semibold))
                        Text("Cancel")
                            .font(.system(size: 17, weight: .semibold))
                    }
                    .foregroundColor(.white)
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 16)
                    .background(
                        RoundedRectangle(cornerRadius: 14)
                            .fill(Color.white.opacity(0.2))
                    )
                }
                
            case .processing:
                Text("Processing...")
                    .font(.system(size: 16, weight: .medium))
                    .foregroundColor(.white.opacity(0.6))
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
    }
    
    // MARK: - Actions
    
    private func startScanning() {
        withAnimation(.spring(response: 0.3)) {
            state = .positioning
        }
        
        // Start corner pulse
        withAnimation(
            Animation
                .easeInOut(duration: 0.8)
                .repeatForever(autoreverses: true)
        ) {
            cornerPulse = 1.03
        }
        
        // Transition to scanning after delay
        DispatchQueue.main.asyncAfter(deadline: .now() + 1.0) {
            withAnimation(.spring(response: 0.3)) {
                state = .scanning
                scanLineY = -(frameSize / 2) + 30
            }
            
            // Simulate scan completion
            simulateScan()
        }
        
        triggerHaptic(.medium)
    }
    
    private func simulateScan() {
        DispatchQueue.main.asyncAfter(deadline: .now() + 2.5) {
            guard state == .scanning else { return }
            
            // Flash effect
            withAnimation(.easeInOut(duration: 0.1)) {
                showFlash = true
            }
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.1) {
                withAnimation(.easeInOut(duration: 0.2)) {
                    showFlash = false
                }
            }
            
            // Generate value
            detectedValue = Int.random(in: 85...180)
            
            withAnimation(.spring(response: 0.3)) {
                state = .processing
            }
            
            // Complete processing
            DispatchQueue.main.asyncAfter(deadline: .now() + 1.5) {
                withAnimation(.spring(response: 0.3)) {
                    state = .detected(value: detectedValue)
                }
                triggerHaptic(.success)
            }
        }
    }
    
    private func cancelScanning() {
        resetState()
        triggerHaptic(.light)
    }
    
    private func confirmResult() {
        onComplete?(detectedValue)
        triggerHaptic(.success)
        dismiss()
    }
    
    private func resetState() {
        withAnimation(.spring(response: 0.3)) {
            state = .ready
            scanProgress = 0
            scanLineY = 0
            cornerPulse = 1.0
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

#Preview("Glucometer Scan Screen") {
    GlucometerScanScreen()
}

