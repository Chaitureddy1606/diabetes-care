//
//  GlucoseValueDial.swift
//  diabete- care
//
//  Exceptional Circadian Rhythm Glucose Value Dial
//  Inspired by Apple's Sleep/Activity dials and Ultrahuman M1
//
//  Features:
//  - Core Graphics gradient arc with status-based colors
//  - Drag gesture for value selection (52-300 mg/dL)
//  - Tick marks with haptic feedback
//  - Breathing animation and aurora glow
//  - Light/Dark mode adaptive
//

import SwiftUI
import CoreGraphics
import CoreHaptics

// MARK: - Glucose Range Configuration

struct GlucoseRange {
    let min: Int
    let max: Int
    let color: Color
    let label: String
    
    static let ranges: [GlucoseRange] = [
        GlucoseRange(min: 52, max: 70, color: DesignSystem.Colors.glucoseLow, label: "Low"),
        GlucoseRange(min: 70, max: 100, color: DesignSystem.Colors.glucoseHigh, label: "Low Normal"),
        GlucoseRange(min: 100, max: 140, color: DesignSystem.Colors.glucoseInRange, label: "Optimal"),
        GlucoseRange(min: 140, max: 180, color: DesignSystem.Colors.warning, label: "Elevated"),
        GlucoseRange(min: 180, max: 250, color: DesignSystem.Colors.glucoseHigh, label: "High"),
        GlucoseRange(min: 250, max: 300, color: DesignSystem.Colors.glucoseLow, label: "Very High")
    ]
    
    static func color(for value: Int) -> Color {
        for range in ranges {
            if value >= range.min && value < range.max {
                return range.color
            }
        }
        return ranges.last?.color ?? .red
    }
    
    static func label(for value: Int) -> String {
        for range in ranges {
            if value >= range.min && value < range.max {
                return range.label
            }
        }
        return ranges.last?.label ?? "Very High"
    }
}

// MARK: - Glucose Value Dial View

struct GlucoseValueDial: View {
    @Binding var glucoseValue: Int
    
    @State private var isDragging = false
    @State private var glowIntensity: Double = 0.4
    @State private var breathingScale: CGFloat = 1.0
    @State private var hapticEngine: CHHapticEngine?
    
    @Environment(\.colorScheme) var colorScheme
    
    // Configuration
    private let minValue: Int = 52
    private let maxValue: Int = 300
    private let dialSize: CGFloat = 280
    private let arcStartAngle: Double = 135 // degrees
    private let arcEndAngle: Double = 405 // degrees (270 degree arc)
    private let arcSpan: Double = 270 // degrees
    
    private var currentColor: Color {
        GlucoseRange.color(for: glucoseValue)
    }
    
    private var statusLabel: String {
        GlucoseRange.label(for: glucoseValue)
    }
    
    var body: some View {
        ZStack {
            // Layer 1: Aurora Glow Background
            auroraGlowLayer
            
            // Layer 2: Main Dial Canvas
            dialCanvas
                .scaleEffect(breathingScale)
            
            // Layer 3: Center Value Display
            centerValueDisplay
            
            // Layer 4: Drag Thumb
            thumbIndicator
        }
        .frame(width: dialSize + 60, height: dialSize + 60)
        .gesture(dragGesture)
        .onAppear {
            setupHaptics()
            startBreathingAnimation()
            startGlowAnimation()
        }
    }
    
    // MARK: - Aurora Glow Layer
    
    private var auroraGlowLayer: some View {
        ZStack {
            // Outer glow
            Circle()
                .fill(
                    RadialGradient(
                        colors: [
                            currentColor.opacity(glowIntensity * 0.6),
                            currentColor.opacity(glowIntensity * 0.3),
                            currentColor.opacity(glowIntensity * 0.1),
                            Color.clear
                        ],
                        center: .center,
                        startRadius: dialSize * 0.3,
                        endRadius: dialSize * 0.7
                    )
                )
                .frame(width: dialSize * 1.3, height: dialSize * 1.3)
                .blur(radius: 25)
            
            // Inner glow
            Circle()
                .fill(
                    RadialGradient(
                        colors: [
                            currentColor.opacity(glowIntensity * 0.4),
                            currentColor.opacity(glowIntensity * 0.15),
                            Color.clear
                        ],
                        center: .center,
                        startRadius: dialSize * 0.2,
                        endRadius: dialSize * 0.5
                    )
                )
                .frame(width: dialSize * 1.1, height: dialSize * 1.1)
                .blur(radius: 15)
        }
    }
    
    // MARK: - Dial Canvas (Core Graphics)
    
    private var dialCanvas: some View {
        Canvas { context, size in
            let center = CGPoint(x: size.width / 2, y: size.height / 2)
            let radius = min(size.width, size.height) / 2 - 30
            
            // Draw background arc
            drawBackgroundArc(context: &context, center: center, radius: radius)
            
            // Draw gradient arc
            drawGradientArc(context: &context, center: center, radius: radius)
            
            // Draw tick marks
            drawTickMarks(context: &context, center: center, radius: radius)
            
            // Draw value labels
            drawValueLabels(context: &context, center: center, radius: radius)
        }
        .frame(width: dialSize, height: dialSize)
    }
    
    // MARK: - Drawing Functions
    
    private func drawBackgroundArc(context: inout GraphicsContext, center: CGPoint, radius: CGFloat) {
        let arcPath = Path { path in
            path.addArc(
                center: center,
                radius: radius,
                startAngle: .degrees(arcStartAngle),
                endAngle: .degrees(arcEndAngle),
                clockwise: false
            )
        }
        
        context.stroke(
            arcPath,
            with: .color(colorScheme == .dark ? Color.white.opacity(0.1) : Color.black.opacity(0.1)),
            lineWidth: 24
        )
    }
    
    private func drawGradientArc(context: inout GraphicsContext, center: CGPoint, radius: CGFloat) {
        // Draw segmented gradient arc based on glucose ranges
        let totalRange = Double(maxValue - minValue)
        
        for range in GlucoseRange.ranges {
            let startValue = Double(range.min - minValue)
            let endValue = Double(min(range.max, maxValue) - minValue)
            
            let startAngle = arcStartAngle + (startValue / totalRange) * arcSpan
            let endAngle = arcStartAngle + (endValue / totalRange) * arcSpan
            
            // Only draw up to current value
            let currentValueAngle = arcStartAngle + (Double(glucoseValue - minValue) / totalRange) * arcSpan
            let actualEndAngle = min(endAngle, currentValueAngle)
            
            if startAngle < currentValueAngle {
                let arcPath = Path { path in
                    path.addArc(
                        center: center,
                        radius: radius,
                        startAngle: .degrees(startAngle),
                        endAngle: .degrees(actualEndAngle),
                        clockwise: false
                    )
                }
                
                context.stroke(
                    arcPath,
                    with: .color(range.color),
                    style: StrokeStyle(lineWidth: 20, lineCap: .round)
                )
            }
        }
    }
    
    private func drawTickMarks(context: inout GraphicsContext, center: CGPoint, radius: CGFloat) {
        let totalRange = Double(maxValue - minValue)
        
        // Major ticks every 50 mg/dL
        for value in stride(from: minValue, through: maxValue, by: 50) {
            let angle = arcStartAngle + (Double(value - minValue) / totalRange) * arcSpan
            let angleRad = angle * .pi / 180
            
            let innerRadius = radius - 35
            let outerRadius = radius - 15
            
            let innerPoint = CGPoint(
                x: center.x + cos(angleRad) * innerRadius,
                y: center.y + sin(angleRad) * innerRadius
            )
            let outerPoint = CGPoint(
                x: center.x + cos(angleRad) * outerRadius,
                y: center.y + sin(angleRad) * outerRadius
            )
            
            var tickPath = Path()
            tickPath.move(to: innerPoint)
            tickPath.addLine(to: outerPoint)
            
            context.stroke(
                tickPath,
                with: .color(colorScheme == .dark ? Color.white.opacity(0.6) : Color.black.opacity(0.4)),
                lineWidth: 2
            )
        }
        
        // Minor ticks every 10 mg/dL
        for value in stride(from: minValue, through: maxValue, by: 10) {
            if value % 50 != 0 { // Skip major tick positions
                let angle = arcStartAngle + (Double(value - minValue) / totalRange) * arcSpan
                let angleRad = angle * .pi / 180
                
                let innerRadius = radius - 30
                let outerRadius = radius - 20
                
                let innerPoint = CGPoint(
                    x: center.x + cos(angleRad) * innerRadius,
                    y: center.y + sin(angleRad) * innerRadius
                )
                let outerPoint = CGPoint(
                    x: center.x + cos(angleRad) * outerRadius,
                    y: center.y + sin(angleRad) * outerRadius
                )
                
                var tickPath = Path()
                tickPath.move(to: innerPoint)
                tickPath.addLine(to: outerPoint)
                
                context.stroke(
                    tickPath,
                    with: .color(colorScheme == .dark ? Color.white.opacity(0.3) : Color.black.opacity(0.2)),
                    lineWidth: 1
                )
            }
        }
    }
    
    private func drawValueLabels(context: inout GraphicsContext, center: CGPoint, radius: CGFloat) {
        let totalRange = Double(maxValue - minValue)
        let labelRadius = radius + 20
        
        let labelValues = [52, 100, 150, 200, 250, 300]
        
        for value in labelValues {
            let angle = arcStartAngle + (Double(value - minValue) / totalRange) * arcSpan
            let angleRad = angle * .pi / 180
            
            let labelPoint = CGPoint(
                x: center.x + cos(angleRad) * labelRadius,
                y: center.y + sin(angleRad) * labelRadius
            )
            
            // Use resolved text for Canvas drawing
            let text = Text("\(value)")
                .font(.system(size: 11, weight: .medium))
                .foregroundColor(colorScheme == .dark ? Color.white.opacity(0.6) : Color.black.opacity(0.5))
            
            let resolvedText = context.resolve(text)
            context.draw(resolvedText, at: labelPoint, anchor: .center)
        }
    }
    
    // MARK: - Center Value Display
    
    private var centerValueDisplay: some View {
        VStack(spacing: 4) {
            // Main value
            Text("\(glucoseValue)")
                .font(.system(size: 56, weight: .bold, design: .rounded))
                .foregroundColor(colorScheme == .dark ? .white : DesignSystem.Colors.gray80)
                .contentTransition(.numericText())
                .animation(.spring(response: 0.3, dampingFraction: 0.8), value: glucoseValue)
            
            // Unit
            Text("mg/dL")
                .font(.system(size: 16, weight: .medium))
                .foregroundColor(colorScheme == .dark ? .white.opacity(0.6) : DesignSystem.Colors.gray60)
            
            // Status label
            HStack(spacing: 6) {
                Circle()
                    .fill(currentColor)
                    .frame(width: 8, height: 8)
                
                Text(statusLabel)
                    .font(.system(size: 14, weight: .semibold))
                    .foregroundColor(currentColor)
            }
            .padding(.top, 8)
        }
    }
    
    // MARK: - Thumb Indicator
    
    private var thumbIndicator: some View {
        let totalRange = Double(maxValue - minValue)
        let angle = arcStartAngle + (Double(glucoseValue - minValue) / totalRange) * arcSpan
        let angleRad = angle * .pi / 180
        let radius = (dialSize / 2) - 30
        
        let thumbX = cos(angleRad) * radius
        let thumbY = sin(angleRad) * radius
        
        return ZStack {
            // Outer glow
            Circle()
                .fill(currentColor.opacity(0.4))
                .frame(width: 36, height: 36)
                .blur(radius: 8)
            
            // Main thumb
            Circle()
                .fill(
                    RadialGradient(
                        colors: [
                            Color.white,
                            Color.white.opacity(0.9)
                        ],
                        center: .center,
                        startRadius: 0,
                        endRadius: 14
                    )
                )
                .frame(width: 28, height: 28)
                .overlay(
                    Circle()
                        .stroke(currentColor, lineWidth: 3)
                )
                .shadow(color: currentColor.opacity(0.5), radius: 8, x: 0, y: 0)
                .shadow(color: Color.black.opacity(0.2), radius: 4, x: 0, y: 2)
        }
        .offset(x: thumbX, y: thumbY)
        .scaleEffect(isDragging ? 1.2 : 1.0)
        .animation(.spring(response: 0.3, dampingFraction: 0.7), value: isDragging)
    }
    
    // MARK: - Drag Gesture
    
    private var dragGesture: some Gesture {
        DragGesture(minimumDistance: 0)
            .onChanged { value in
                if !isDragging {
                    isDragging = true
                    triggerHaptic(.light)
                }
                
                let center = CGPoint(x: (dialSize + 60) / 2, y: (dialSize + 60) / 2)
                let dragPoint = value.location
                
                // Calculate angle from center to drag point
                let dx = dragPoint.x - center.x
                let dy = dragPoint.y - center.y
                var angle = atan2(dy, dx) * 180 / .pi
                
                // Normalize angle to 0-360
                if angle < 0 { angle += 360 }
                
                // Convert angle to value
                let normalizedAngle = angle - arcStartAngle
                let clampedAngle = max(0, min(arcSpan, normalizedAngle < 0 ? normalizedAngle + 360 : normalizedAngle))
                
                let newValue = Int(Double(minValue) + (clampedAngle / arcSpan) * Double(maxValue - minValue))
                let clampedValue = max(minValue, min(maxValue, newValue))
                
                // Haptic feedback at tick marks
                if clampedValue != glucoseValue {
                    if clampedValue % 50 == 0 {
                        triggerHaptic(.medium)
                    } else if clampedValue % 10 == 0 {
                        triggerHaptic(.light)
                    }
                    
                    glucoseValue = clampedValue
                }
            }
            .onEnded { _ in
                isDragging = false
                triggerHaptic(.light)
            }
    }
    
    // MARK: - Haptic Feedback
    
    private func setupHaptics() {
        guard CHHapticEngine.capabilitiesForHardware().supportsHaptics else { return }
        
        do {
            hapticEngine = try CHHapticEngine()
            try hapticEngine?.start()
        } catch {
            print("Haptic engine failed: \(error.localizedDescription)")
        }
    }
    
    private func triggerHaptic(_ style: UIImpactFeedbackGenerator.FeedbackStyle) {
        let generator = UIImpactFeedbackGenerator(style: style)
        generator.impactOccurred()
    }
    
    // MARK: - Animations
    
    private func startBreathingAnimation() {
        withAnimation(
            Animation
                .easeInOut(duration: 3.0)
                .repeatForever(autoreverses: true)
        ) {
            breathingScale = 1.02
        }
    }
    
    private func startGlowAnimation() {
        withAnimation(
            Animation
                .easeInOut(duration: 2.5)
                .repeatForever(autoreverses: true)
        ) {
            glowIntensity = 0.6
        }
    }
}

// MARK: - Preview

#Preview("Glucose Value Dial - Normal") {
    ZStack {
        Color(red: 0.05, green: 0.05, blue: 0.07)
            .ignoresSafeArea()
        
        GlucoseValueDial(glucoseValue: .constant(120))
    }
}

#Preview("Glucose Value Dial - High") {
    ZStack {
        Color(red: 0.05, green: 0.05, blue: 0.07)
            .ignoresSafeArea()
        
        GlucoseValueDial(glucoseValue: .constant(220))
    }
}

#Preview("Glucose Value Dial - Low") {
    ZStack {
        Color(red: 0.05, green: 0.05, blue: 0.07)
            .ignoresSafeArea()
        
        GlucoseValueDial(glucoseValue: .constant(65))
    }
}

#Preview("Light Mode") {
    ZStack {
        Color(red: 0.96, green: 0.96, blue: 0.98)
            .ignoresSafeArea()
        
        GlucoseValueDial(glucoseValue: .constant(142))
    }
    .preferredColorScheme(.light)
}

