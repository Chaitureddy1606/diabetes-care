//
//  MealContextDial.swift
//  diabete- care
//
//  Meal Context Selection Dial
//  Circadian rhythm-inspired dial for selecting measurement context
//
//  Features:
//  - 8 segmented zones for different meal contexts
//  - Rotatable selection with haptic feedback
//  - Color-coded segments with icons
//  - Glassmorphism styling
//

import SwiftUI
import CoreHaptics

// MARK: - Meal Context Enum

enum MealContext: String, CaseIterable, Identifiable {
    case fasting = "Fasting"
    case preBreakfast = "Pre-Breakfast"
    case postBreakfast = "Post-Breakfast"
    case preLunch = "Pre-Lunch"
    case postLunch = "Post-Lunch"
    case preDinner = "Pre-Dinner"
    case postDinner = "Post-Dinner"
    case bedtime = "Bedtime"
    
    var id: String { rawValue }
    
    var icon: String {
        switch self {
        case .fasting: return "moon.zzz.fill"
        case .preBreakfast: return "sunrise.fill"
        case .postBreakfast: return "cup.and.saucer.fill"
        case .preLunch: return "sun.max.fill"
        case .postLunch: return "fork.knife"
        case .preDinner: return "sunset.fill"
        case .postDinner: return "moon.fill"
        case .bedtime: return "bed.double.fill"
        }
    }
    
    var shortLabel: String {
        switch self {
        case .fasting: return "Fast"
        case .preBreakfast: return "Pre-B"
        case .postBreakfast: return "Post-B"
        case .preLunch: return "Pre-L"
        case .postLunch: return "Post-L"
        case .preDinner: return "Pre-D"
        case .postDinner: return "Post-D"
        case .bedtime: return "Bed"
        }
    }
    
    var color: Color {
        switch self {
        case .fasting: return DesignSystem.Colors.blue
        case .preBreakfast: return DesignSystem.Colors.warning
        case .postBreakfast: return DesignSystem.Colors.glucoseHigh
        case .preLunch: return DesignSystem.Colors.glucoseInRange
        case .postLunch: return DesignSystem.Colors.teal
        case .preDinner: return DesignSystem.Colors.purple
        case .postDinner: return DesignSystem.Colors.glucoseLow
        case .bedtime: return DesignSystem.Colors.indigo
        }
    }
    
    var typicalTimeRange: String {
        switch self {
        case .fasting: return "6:00 - 8:00 AM"
        case .preBreakfast: return "Before breakfast"
        case .postBreakfast: return "2hrs after breakfast"
        case .preLunch: return "Before lunch"
        case .postLunch: return "2hrs after lunch"
        case .preDinner: return "Before dinner"
        case .postDinner: return "2hrs after dinner"
        case .bedtime: return "Before sleep"
        }
    }
    
    var index: Int {
        MealContext.allCases.firstIndex(of: self) ?? 0
    }
    
    static func from(index: Int) -> MealContext {
        let safeIndex = index % allCases.count
        return allCases[safeIndex < 0 ? safeIndex + allCases.count : safeIndex]
    }
}

// MARK: - Meal Context Dial View

struct MealContextDial: View {
    @Binding var selectedContext: MealContext
    
    @State private var rotationAngle: Double = 0
    @State private var isDragging = false
    @State private var glowIntensity: Double = 0.3
    
    @Environment(\.colorScheme) var colorScheme
    
    private let dialSize: CGFloat = 200
    private let segmentCount = MealContext.allCases.count
    private let segmentAngle: Double = 360.0 / 8.0 // 45 degrees per segment
    
    var body: some View {
        VStack(spacing: 16) {
            // Section Title
            HStack {
                Text("Measurement Type")
                    .font(.system(size: 14, weight: .semibold))
                    .foregroundColor(colorScheme == .dark ? .white.opacity(0.6) : DesignSystem.Colors.gray60)
                
                Spacer()
            }
            .padding(.horizontal, 4)
            
            ZStack {
                // Background glow
                Circle()
                    .fill(
                        RadialGradient(
                            colors: [
                                selectedContext.color.opacity(glowIntensity * 0.5),
                                selectedContext.color.opacity(glowIntensity * 0.2),
                                Color.clear
                            ],
                            center: .center,
                            startRadius: dialSize * 0.2,
                            endRadius: dialSize * 0.6
                        )
                    )
                    .frame(width: dialSize * 1.2, height: dialSize * 1.2)
                    .blur(radius: 20)
                
                // Main dial
                dialCanvas
                
                // Center display
                centerDisplay
                
                // Selection indicator (top)
                selectionIndicator
            }
            .frame(width: dialSize + 40, height: dialSize + 40)
            .gesture(dragGesture)
            .onAppear {
                startGlowAnimation()
                // Set initial rotation based on selected context
                rotationAngle = -Double(selectedContext.index) * segmentAngle
            }
            
            // Context info card
            contextInfoCard
        }
    }
    
    // MARK: - Dial Canvas
    
    private var dialCanvas: some View {
        Canvas { context, size in
            let center = CGPoint(x: size.width / 2, y: size.height / 2)
            let radius = min(size.width, size.height) / 2 - 20
            
            // Draw segments
            for (index, mealContext) in MealContext.allCases.enumerated() {
                let startAngle = Double(index) * segmentAngle - 90 + rotationAngle
                let endAngle = startAngle + segmentAngle
                
                // Segment arc
                let segmentPath = Path { path in
                    path.move(to: center)
                    path.addArc(
                        center: center,
                        radius: radius,
                        startAngle: .degrees(startAngle),
                        endAngle: .degrees(endAngle),
                        clockwise: false
                    )
                    path.closeSubpath()
                }
                
                // Check if this segment is at the top (selected)
                let normalizedAngle = (startAngle + segmentAngle / 2 + 90).truncatingRemainder(dividingBy: 360)
                let isSelected = abs(normalizedAngle) < segmentAngle / 2 || abs(normalizedAngle - 360) < segmentAngle / 2
                
                let opacity = isSelected ? 0.9 : 0.4
                context.fill(segmentPath, with: .color(mealContext.color.opacity(opacity)))
                
                // Segment border
                context.stroke(
                    segmentPath,
                    with: .color(colorScheme == .dark ? Color.white.opacity(0.1) : Color.black.opacity(0.1)),
                    lineWidth: 1
                )
                
                // Draw icon
                let iconAngle = (startAngle + segmentAngle / 2) * .pi / 180
                let iconRadius = radius * 0.65
                let iconPoint = CGPoint(
                    x: center.x + cos(iconAngle) * iconRadius,
                    y: center.y + sin(iconAngle) * iconRadius
                )
                
                // Draw icon using Text with SF Symbol
                let iconText = Text(Image(systemName: mealContext.icon))
                    .font(.system(size: isSelected ? 18 : 14, weight: .medium))
                    .foregroundColor(isSelected ? .white : (colorScheme == .dark ? .white.opacity(0.7) : .black.opacity(0.6)))
                
                let resolvedIcon = context.resolve(iconText)
                context.draw(resolvedIcon, at: iconPoint, anchor: .center)
            }
            
            // Inner circle (center mask)
            let innerRadius = radius * 0.4
            let innerCirclePath = Path { path in
                path.addEllipse(in: CGRect(
                    x: center.x - innerRadius,
                    y: center.y - innerRadius,
                    width: innerRadius * 2,
                    height: innerRadius * 2
                ))
            }
            context.fill(
                innerCirclePath,
                with: .color(colorScheme == .dark ? Color(red: 0.08, green: 0.08, blue: 0.10) : Color.white)
            )
            
            // Inner circle border
            context.stroke(
                innerCirclePath,
                with: .color(colorScheme == .dark ? Color.white.opacity(0.1) : Color.black.opacity(0.1)),
                lineWidth: 1
            )
        }
        .frame(width: dialSize, height: dialSize)
        .rotationEffect(.degrees(0)) // Canvas handles rotation internally
    }
    
    // MARK: - Selection Indicator
    
    private var selectionIndicator: some View {
        VStack(spacing: 0) {
            // Triangle pointer
            Triangle()
                .fill(selectedContext.color)
                .frame(width: 16, height: 12)
                .shadow(color: selectedContext.color.opacity(0.5), radius: 4, x: 0, y: 2)
            
            Spacer()
        }
        .frame(height: dialSize / 2 + 25)
    }
    
    // MARK: - Center Display
    
    private var centerDisplay: some View {
        VStack(spacing: 2) {
            Image(systemName: selectedContext.icon)
                .font(.system(size: 24, weight: .medium))
                .foregroundColor(selectedContext.color)
            
            Text(selectedContext.shortLabel)
                .font(.system(size: 12, weight: .bold))
                .foregroundColor(colorScheme == .dark ? .white : DesignSystem.Colors.gray80)
        }
    }
    
    // MARK: - Context Info Card
    
    private var contextInfoCard: some View {
        HStack(spacing: 12) {
            // Icon
            ZStack {
                Circle()
                    .fill(selectedContext.color.opacity(0.2))
                    .frame(width: 44, height: 44)
                
                Image(systemName: selectedContext.icon)
                    .font(.system(size: 20, weight: .medium))
                    .foregroundColor(selectedContext.color)
            }
            
            // Info
            VStack(alignment: .leading, spacing: 4) {
                Text(selectedContext.rawValue)
                    .font(.system(size: 16, weight: .semibold))
                    .foregroundColor(colorScheme == .dark ? .white : DesignSystem.Colors.gray80)
                
                Text(selectedContext.typicalTimeRange)
                    .font(.system(size: 13, weight: .regular))
                    .foregroundColor(colorScheme == .dark ? .white.opacity(0.6) : DesignSystem.Colors.gray60)
            }
            
            Spacer()
            
            // Checkmark
            Image(systemName: "checkmark.circle.fill")
                .font(.system(size: 24))
                .foregroundColor(selectedContext.color)
        }
        .padding(16)
        .background(
            RoundedRectangle(cornerRadius: 16)
                .fill(colorScheme == .dark ? Color.white.opacity(0.05) : Color.white)
                .overlay(
                    RoundedRectangle(cornerRadius: 16)
                        .stroke(
                            selectedContext.color.opacity(0.3),
                            lineWidth: 1
                        )
                )
        )
        .shadow(color: Color.black.opacity(0.05), radius: 8, x: 0, y: 4)
    }
    
    // MARK: - Drag Gesture
    
    private var dragGesture: some Gesture {
        DragGesture()
            .onChanged { value in
                if !isDragging {
                    isDragging = true
                    triggerHaptic(.light)
                }
                
                // Calculate delta from drag translation
                let delta = value.translation.width * 0.5
                rotationAngle += delta / 2
                
                // Snap to nearest segment
                let snappedRotation = round(rotationAngle / segmentAngle) * segmentAngle
                let segmentIndex = Int(-snappedRotation / segmentAngle).truncatingRemainder(dividingBy: segmentCount)
                let normalizedIndex = segmentIndex < 0 ? segmentIndex + segmentCount : segmentIndex
                
                let newContext = MealContext.from(index: normalizedIndex)
                if newContext != selectedContext {
                    selectedContext = newContext
                    triggerHaptic(.medium)
                }
            }
            .onEnded { _ in
                isDragging = false
                
                // Snap to nearest segment
                withAnimation(.spring(response: 0.3, dampingFraction: 0.7)) {
                    rotationAngle = -Double(selectedContext.index) * segmentAngle
                }
                
                triggerHaptic(.light)
            }
    }
    
    // MARK: - Haptic Feedback
    
    private func triggerHaptic(_ style: UIImpactFeedbackGenerator.FeedbackStyle) {
        let generator = UIImpactFeedbackGenerator(style: style)
        generator.impactOccurred()
    }
    
    // MARK: - Animations
    
    private func startGlowAnimation() {
        withAnimation(
            Animation
                .easeInOut(duration: 2.0)
                .repeatForever(autoreverses: true)
        ) {
            glowIntensity = 0.5
        }
    }
}

// MARK: - Triangle Shape

struct Triangle: Shape {
    func path(in rect: CGRect) -> Path {
        var path = Path()
        path.move(to: CGPoint(x: rect.midX, y: rect.maxY))
        path.addLine(to: CGPoint(x: rect.minX, y: rect.minY))
        path.addLine(to: CGPoint(x: rect.maxX, y: rect.minY))
        path.closeSubpath()
        return path
    }
}

// MARK: - Int Extension for Remainder

extension Int {
    func truncatingRemainder(dividingBy other: Int) -> Int {
        return self % other
    }
}

// MARK: - Preview

#Preview("Meal Context Dial") {
    ZStack {
        Color(red: 0.05, green: 0.05, blue: 0.07)
            .ignoresSafeArea()
        
        MealContextDial(selectedContext: .constant(.fasting))
            .padding()
    }
}

#Preview("Meal Context Dial - Post Lunch") {
    ZStack {
        Color(red: 0.05, green: 0.05, blue: 0.07)
            .ignoresSafeArea()
        
        MealContextDial(selectedContext: .constant(.postLunch))
            .padding()
    }
}

#Preview("Light Mode") {
    ZStack {
        Color(red: 0.96, green: 0.96, blue: 0.98)
            .ignoresSafeArea()
        
        MealContextDial(selectedContext: .constant(.preBreakfast))
            .padding()
    }
    .preferredColorScheme(.light)
}

