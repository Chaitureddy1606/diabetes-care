//
//  HealthRingSystemCard.swift
//  diabete- care
//
//  Health Ring System - Apple Watch-Style Concentric Rings
//  Advanced UI with Core Graphics, Core Animation, and Core Haptics
//
//  Features:
//  - Concentric animated rings with gradient fills
//  - Particle systems for completed rings
//  - Bezier curve animations
//  - Shadow and glow effects using Core Graphics
//  - Advanced haptic patterns
//  - Gesture-driven interactions
//

import SwiftUI
import CoreHaptics
import QuartzCore

// MARK: - Health Ring Data Model

struct HealthRingData: Identifiable {
    let id = UUID()
    let title: String
    let icon: String
    let progress: CGFloat // 0.0 to 1.0
    let detail: String
    let colors: [Color]
    let isComplete: Bool
    
    var progressPercent: Int {
        Int(progress * 100)
    }
}

// MARK: - Health Ring System Card

struct HealthRingSystemCard: View {
    // Ring data
    @State private var glucoseRing = HealthRingData(
        title: "Glucose",
        icon: "drop.fill",
        progress: 0.89,
        detail: "89% in range",
        colors: [DesignSystem.Colors.glucoseInRange, DesignSystem.Colors.success, DesignSystem.Colors.teal],
        isComplete: false
    )
    
    @State private var mealsRing = HealthRingData(
        title: "Meals",
        icon: "fork.knife",
        progress: 1.0,
        detail: "3/3 logged",
        colors: [DesignSystem.Colors.glucoseHigh, DesignSystem.Colors.warning, DesignSystem.Colors.glucoseHigh],
        isComplete: true
    )
    
    @State private var medsRing = HealthRingData(
        title: "Meds",
        icon: "pills.fill",
        progress: 0.67,
        detail: "2/3 taken",
        colors: [DesignSystem.Colors.blue, DesignSystem.Colors.indigo, DesignSystem.Colors.blue],
        isComplete: false
    )
    
    @State private var activityRing = HealthRingData(
        title: "Activity",
        icon: "figure.walk",
        progress: 0.80,
        detail: "8,000 steps",
        colors: [DesignSystem.Colors.glucoseLow, DesignSystem.Colors.destructive, DesignSystem.Colors.glucoseLow],
        isComplete: false
    )
    
    // Animation states
    @State private var animatedProgress: [CGFloat] = [0, 0, 0, 0]
    @State private var pulseScale: CGFloat = 1.0
    @State private var glowIntensity: Double = 0.3
    @State private var rotationAngle: Double = 0
    @State private var selectedRing: Int? = nil
    @State private var showComparison = false
    @State private var hapticEngine: CHHapticEngine?
    @State private var particlePhase: Double = 0
    @State private var shimmerOffset: CGFloat = -200
    @State private var breathingScale: CGFloat = 1.0
    @State private var auroraPhase: Double = 0
    
    @Environment(\.colorScheme) var colorScheme
    
    // Computed daily score
    private var dailyScore: Int {
        let weights: [CGFloat] = [0.40, 0.30, 0.20, 0.10]
        let progresses = [glucoseRing.progress, mealsRing.progress, medsRing.progress, activityRing.progress]
        let weighted = zip(weights, progresses).map { $0 * $1 }
        return Int(weighted.reduce(0, +) * 100)
    }
    
    private var rings: [HealthRingData] {
        [glucoseRing, mealsRing, medsRing, activityRing]
    }
    
    var body: some View {
        VStack(spacing: 20) {
            // Header
            headerView
            
            // Rings visualization with advanced graphics
            advancedRingsVisualization
            
            // Ring legends
            ringLegends
            
            // Comparison toggle
            if showComparison {
                comparisonView
            }
        }
        .padding(20)
        .background(cardBackground)
        .onAppear {
            prepareHaptics()
            animateRingsIn()
            startContinuousAnimations()
        }
    }
    
    // MARK: - Header View
    
    private var headerView: some View {
        HStack {
            VStack(alignment: .leading, spacing: DesignSystem.Spacing.labelValueSpacing) {
                Text("Today's Health Overview")
                    .font(DesignSystem.Typography.cardTitle)
                    .foregroundColor(DesignSystem.Colors.textPrimary)
                
                Text("Close your rings to stay healthy")
                    .font(DesignSystem.Typography.listItemSubtitle)
                    .foregroundColor(DesignSystem.Colors.textSecondary)
            }
            
            Spacer()
            
            // Compare button with animation
            Button(action: {
                withAnimation(.spring(response: 0.3)) {
                    showComparison.toggle()
                }
                playSelectionHaptic()
            }) {
                ZStack {
                    Circle()
                        .fill(Color(red: 0.08, green: 0.72, blue: 0.65).opacity(0.15))
                        .frame(width: 40, height: 40)
                    
                    Image(systemName: showComparison ? "arrow.left.arrow.right.circle.fill" : "arrow.left.arrow.right.circle")
                        .font(.system(size: 22))
                        .foregroundColor(Color(red: 0.08, green: 0.72, blue: 0.65))
                }
            }
        }
    }
    
    // MARK: - Advanced Rings Visualization
    
    private var advancedRingsVisualization: some View {
        ZStack {
            // Layer 1: Aurora background effect
            auroraBackgroundLayer
            
            // Layer 2: Radial glow for each ring
            radialGlowLayer
            
            // Layer 3: Main rings drawn with Canvas
            mainRingsCanvas
            
            // Layer 4: Shimmer overlay effect
            shimmerOverlay
            
            // Layer 5: Particle system for completed rings
            particleSystemLayer
            
            // Layer 6: Center score with breathing animation
            centerScoreDisplay
        }
        .frame(height: 240)
        .scaleEffect(breathingScale)
        .gesture(
            DragGesture(minimumDistance: 50)
                .onEnded { value in
                    if abs(value.translation.width) > abs(value.translation.height) {
                        withAnimation(.spring(response: 0.3)) {
                            showComparison.toggle()
                        }
                        playSwipeHaptic()
                    }
                }
        )
    }
    
    // MARK: - Aurora Background Layer
    
    private var auroraBackgroundLayer: some View {
        Canvas { context, size in
            let center = CGPoint(x: size.width / 2, y: size.height / 2)
            
            // Create multiple aurora blobs
            for i in 0..<4 {
                let ring = rings[i]
                let angle = auroraPhase + Double(i) * 90
                let offsetX = cos(angle * .pi / 180) * 20
                let offsetY = sin(angle * .pi / 180) * 20
                
                let blobCenter = CGPoint(
                    x: center.x + CGFloat(offsetX),
                    y: center.y + CGFloat(offsetY)
                )
                
                // Draw aurora blob
                let blobRect = CGRect(
                    x: blobCenter.x - 80,
                    y: blobCenter.y - 80,
                    width: 160,
                    height: 160
                )
                
                let blobPath = Path(ellipseIn: blobRect)
                
                context.fill(
                    blobPath,
                    with: .radialGradient(
                        Gradient(colors: [
                            ring.colors[0].opacity(glowIntensity * 0.12),
                            ring.colors[1].opacity(glowIntensity * 0.06),
                            Color.clear
                        ]),
                        center: blobCenter,
                        startRadius: 0,
                        endRadius: 80
                    )
                )
            }
        }
        .blur(radius: 30)
    }
    
    // MARK: - Radial Glow Layer
    
    private var radialGlowLayer: some View {
        Canvas { context, size in
            let center = CGPoint(x: size.width / 2, y: size.height / 2)
            let ringWidths: [CGFloat] = [20, 20, 20, 20]
            let ringGaps: CGFloat = 6
            let baseRadius: CGFloat = 38
            
            // Draw glow for each ring based on progress
            for (index, ring) in rings.enumerated() {
                let ringIndex = 3 - index
                let radius = baseRadius + CGFloat(ringIndex) * (ringWidths[ringIndex] + ringGaps)
                let progress = animatedProgress[index]
                
                if progress > 0 {
                    // Calculate arc end point for glow
                    let endAngle = -90 + (360 * Double(progress))
                    let radians = endAngle * .pi / 180
                    
                    let glowCenter = CGPoint(
                        x: center.x + cos(radians) * radius,
                        y: center.y + sin(radians) * radius
                    )
                    
                    // Draw end glow
                    let glowRect = CGRect(
                        x: glowCenter.x - 15,
                        y: glowCenter.y - 15,
                        width: 30,
                        height: 30
                    )
                    
                    let glowPath = Path(ellipseIn: glowRect)
                    
                    context.fill(
                        glowPath,
                        with: .radialGradient(
                            Gradient(colors: [
                                ring.colors[0].opacity(0.8),
                                ring.colors[0].opacity(0.4),
                                Color.clear
                            ]),
                            center: glowCenter,
                            startRadius: 0,
                            endRadius: 15
                        )
                    )
                }
            }
        }
        .blur(radius: 8)
    }
    
    // MARK: - Main Rings Canvas
    
    private var mainRingsCanvas: some View {
        Canvas { context, size in
            let center = CGPoint(x: size.width / 2, y: size.height / 2)
            let ringWidths: [CGFloat] = [20, 20, 20, 20]
            let ringGaps: CGFloat = 6
            let baseRadius: CGFloat = 38
            
            // Draw rings from inside out (reversed for proper layering)
            for (index, ring) in rings.enumerated().reversed() {
                let ringIndex = 3 - index
                let radius = baseRadius + CGFloat(ringIndex) * (ringWidths[ringIndex] + ringGaps)
                let progress = animatedProgress[index]
                let lineWidth = ringWidths[ringIndex]
                
                // Draw background track with subtle gradient
                drawAdvancedRingTrack(
                    context: &context,
                    center: center,
                    radius: radius,
                    width: lineWidth
                )
                
                // Draw progress arc with advanced gradient
                if progress > 0 {
                    drawAdvancedProgressArc(
                        context: &context,
                        center: center,
                        radius: radius,
                        width: lineWidth,
                        progress: progress,
                        ring: ring,
                        isSelected: selectedRing == index
                    )
                    
                    // Draw end cap with 3D effect
                    draw3DEndCap(
                        context: &context,
                        center: center,
                        radius: radius,
                        progress: progress,
                        ring: ring
                    )
                    
                    // Draw start cap
                    drawStartCap(
                        context: &context,
                        center: center,
                        radius: radius,
                        ring: ring
                    )
                }
            }
        }
        .frame(width: 240, height: 240)
    }
    
    // MARK: - Advanced Drawing Functions
    
    private func drawAdvancedRingTrack(context: inout GraphicsContext, center: CGPoint, radius: CGFloat, width: CGFloat) {
        let trackPath = Path { path in
            path.addArc(
                center: center,
                radius: radius,
                startAngle: .degrees(0),
                endAngle: .degrees(360),
                clockwise: false
            )
        }
        
        // Draw with subtle inner shadow effect
        let trackColor = colorScheme == .dark
            ? Color.white.opacity(0.08)
            : Color.black.opacity(0.06)
        
        context.stroke(
            trackPath,
            with: .color(trackColor),
            style: StrokeStyle(lineWidth: width, lineCap: .round)
        )
    }
    
    private func drawAdvancedProgressArc(context: inout GraphicsContext, center: CGPoint, radius: CGFloat, width: CGFloat, progress: CGFloat, ring: HealthRingData, isSelected: Bool) {
        let startAngle: Double = -90
        let endAngle: Double = startAngle + (360 * Double(progress))
        
        // Create arc path
        let arcPath = Path { path in
            path.addArc(
                center: center,
                radius: radius,
                startAngle: .degrees(startAngle),
                endAngle: .degrees(endAngle),
                clockwise: false
            )
        }
        
        // Draw shadow first (for depth)
        var shadowContext = context
        shadowContext.opacity = 0.3
        shadowContext.stroke(
            arcPath,
            with: .color(.black),
            style: StrokeStyle(lineWidth: width + 2, lineCap: .round)
        )
        shadowContext.blendMode = .multiply
        
        // Draw main gradient arc
        let gradient = Gradient(colors: ring.colors)
        
        // Calculate gradient points based on arc
        let gradientStart = CGPoint(
            x: center.x + cos(startAngle * .pi / 180) * radius,
            y: center.y + sin(startAngle * .pi / 180) * radius
        )
        let gradientEnd = CGPoint(
            x: center.x + cos(endAngle * .pi / 180) * radius,
            y: center.y + sin(endAngle * .pi / 180) * radius
        )
        
        context.stroke(
            arcPath,
            with: .linearGradient(
                gradient,
                startPoint: gradientStart,
                endPoint: gradientEnd
            ),
            style: StrokeStyle(lineWidth: width, lineCap: .round)
        )
        
        // Add highlight overlay for 3D effect
        let highlightPath = Path { path in
            path.addArc(
                center: center,
                radius: radius + (width * 0.25),
                startAngle: .degrees(startAngle),
                endAngle: .degrees(startAngle + (endAngle - startAngle) * 0.5),
                clockwise: false
            )
        }
        
        context.stroke(
            highlightPath,
            with: .color(Color.white.opacity(0.3)),
            style: StrokeStyle(lineWidth: width * 0.3, lineCap: .round)
        )
        
        // Selection glow
        if isSelected {
            context.stroke(
                arcPath,
                with: .color(ring.colors[0].opacity(0.4)),
                style: StrokeStyle(lineWidth: width + 8, lineCap: .round)
            )
        }
    }
    
    private func draw3DEndCap(context: inout GraphicsContext, center: CGPoint, radius: CGFloat, progress: CGFloat, ring: HealthRingData) {
        let angle = -90 + (360 * Double(progress))
        let radians = angle * .pi / 180
        
        let endPoint = CGPoint(
            x: center.x + CGFloat(cos(radians)) * radius,
            y: center.y + CGFloat(sin(radians)) * radius
        )
        
        // Outer glow
        let outerGlowRect = CGRect(
            x: endPoint.x - 16,
            y: endPoint.y - 16,
            width: 32,
            height: 32
        )
        let outerGlowPath = Path(ellipseIn: outerGlowRect)
        context.fill(
            outerGlowPath,
            with: .radialGradient(
                Gradient(colors: [
                    ring.colors[0].opacity(0.6),
                    ring.colors[0].opacity(0.2),
                    Color.clear
                ]),
                center: endPoint,
                startRadius: 0,
                endRadius: 16
            )
        )
        
        // Main cap
        let capRect = CGRect(
            x: endPoint.x - 8,
            y: endPoint.y - 8,
            width: 16,
            height: 16
        )
        let capPath = Path(ellipseIn: capRect)
        
        // Cap gradient for 3D effect
        context.fill(
            capPath,
            with: .radialGradient(
                Gradient(colors: [
                    ring.colors[1],
                    ring.colors[0]
                ]),
                center: CGPoint(x: endPoint.x - 2, y: endPoint.y - 2),
                startRadius: 0,
                endRadius: 10
            )
        )
        
        // Highlight dot
        let highlightRect = CGRect(
            x: endPoint.x - 3,
            y: endPoint.y - 5,
            width: 4,
            height: 4
        )
        let highlightPath = Path(ellipseIn: highlightRect)
        context.fill(highlightPath, with: .color(Color.white.opacity(0.7)))
    }
    
    private func drawStartCap(context: inout GraphicsContext, center: CGPoint, radius: CGFloat, ring: HealthRingData) {
        let startAngle: Double = -90
        let radians = startAngle * .pi / 180
        
        let startPoint = CGPoint(
            x: center.x + CGFloat(cos(radians)) * radius,
            y: center.y + CGFloat(sin(radians)) * radius
        )
        
        // Start cap (smaller, subtle)
        let capRect = CGRect(
            x: startPoint.x - 6,
            y: startPoint.y - 6,
            width: 12,
            height: 12
        )
        let capPath = Path(ellipseIn: capRect)
        
        context.fill(
            capPath,
            with: .color(ring.colors[2])
        )
    }
    
    // MARK: - Shimmer Overlay
    
    private var shimmerOverlay: some View {
        Canvas { context, size in
            let shimmerWidth: CGFloat = 60
            let shimmerRect = CGRect(
                x: shimmerOffset,
                y: 0,
                width: shimmerWidth,
                height: size.height
            )
            
            let shimmerPath = Path(shimmerRect)
            
            context.fill(
                shimmerPath,
                with: .linearGradient(
                    Gradient(colors: [
                        Color.clear,
                        Color.white.opacity(0.15),
                        Color.clear
                    ]),
                    startPoint: CGPoint(x: shimmerOffset, y: 0),
                    endPoint: CGPoint(x: shimmerOffset + shimmerWidth, y: 0)
                )
            )
        }
        .mask(mainRingsCanvas)
        .allowsHitTesting(false)
    }
    
    // MARK: - Particle System Layer
    
    private var particleSystemLayer: some View {
        ZStack {
            // Particles for completed rings
            ForEach(0..<20, id: \.self) { index in
                if mealsRing.isComplete {
                    AdvancedParticle(
                        index: index,
                        phase: particlePhase,
                        baseRadius: 85,
                        color: mealsRing.colors[0]
                    )
                }
            }
            
            // Sparkle effects
            ForEach(0..<8, id: \.self) { index in
                if mealsRing.isComplete {
                    SparkleEffect(
                        angle: Double(index) * 45 + particlePhase * 2,
                        distance: 90,
                        color: mealsRing.colors[1]
                    )
                }
            }
        }
    }
    
    // MARK: - Center Score Display
    
    private var centerScoreDisplay: some View {
        VStack(spacing: 2) {
            // Score with gradient text
            Text("\(dailyScore)")
                .font(.system(size: 48, weight: .bold, design: .rounded))
                .foregroundStyle(
                    LinearGradient(
                        colors: scoreGradientColors,
                        startPoint: .topLeading,
                        endPoint: .bottomTrailing
                    )
                )
            
            Text("Daily Score")
                .font(.system(size: 12, weight: .medium))
                .foregroundColor(colorScheme == .dark ? .white.opacity(0.5) : Color(red: 0.5, green: 0.5, blue: 0.55))
            
            // Mini trend indicator
            HStack(spacing: 4) {
                Image(systemName: "arrow.up.right")
                    .font(.system(size: 10, weight: .semibold))
                Text("+7")
                    .font(.system(size: 11, weight: .semibold))
            }
            .foregroundColor(Color(red: 0.20, green: 0.78, blue: 0.35))
            .padding(.top, 4)
        }
    }
    
    private var scoreGradientColors: [Color] {
        if dailyScore >= 80 {
            return [Color(red: 0.20, green: 0.78, blue: 0.35), Color(red: 0.10, green: 0.88, blue: 0.45)]
        } else if dailyScore >= 60 {
            return [Color(red: 1.0, green: 0.58, blue: 0.0), Color(red: 1.0, green: 0.72, blue: 0.2)]
        } else {
            return [Color(red: 0.91, green: 0.30, blue: 0.24), Color(red: 1.0, green: 0.45, blue: 0.40)]
        }
    }
    
    // MARK: - Ring Legends
    
    private var ringLegends: some View {
        VStack(spacing: 10) {
            ForEach(Array(rings.enumerated()), id: \.element.id) { index, ring in
                AdvancedRingLegendRow(
                    ring: ring,
                    progress: animatedProgress[index],
                    isSelected: selectedRing == index,
                    onTap: {
                        withAnimation(.spring(response: 0.3)) {
                            selectedRing = selectedRing == index ? nil : index
                        }
                        playSelectionHaptic()
                    }
                )
            }
        }
    }
    
    // MARK: - Comparison View
    
    private var comparisonView: some View {
        VStack(spacing: 12) {
            Divider()
                .background(colorScheme == .dark ? Color.white.opacity(0.1) : Color.black.opacity(0.05))
            
            HStack {
                Text("Yesterday")
                    .font(.system(size: 14, weight: .medium))
                    .foregroundColor(colorScheme == .dark ? .white.opacity(0.6) : Color(red: 0.4, green: 0.4, blue: 0.45))
                
                Spacer()
                
                Text("78 pts")
                    .font(.system(size: 14, weight: .semibold))
                    .foregroundColor(colorScheme == .dark ? .white.opacity(0.8) : Color(red: 0.2, green: 0.2, blue: 0.25))
                
                HStack(spacing: 4) {
                    Image(systemName: dailyScore > 78 ? "arrow.up.right" : "arrow.down.right")
                        .font(.system(size: 12, weight: .semibold))
                    Text("+\(dailyScore - 78) pts")
                        .font(.system(size: 12, weight: .semibold))
                }
                .foregroundColor(dailyScore > 78 ? Color(red: 0.20, green: 0.78, blue: 0.35) : Color(red: 0.91, green: 0.30, blue: 0.24))
            }
            
            // Mini comparison rings
            HStack(spacing: 16) {
                MiniComparisonRing(label: "Yesterday", score: 78, colors: [.gray.opacity(0.5), .gray.opacity(0.3)])
                
                Image(systemName: "arrow.right")
                    .font(.system(size: 16))
                    .foregroundColor(colorScheme == .dark ? .white.opacity(0.3) : Color(red: 0.6, green: 0.6, blue: 0.65))
                
                MiniComparisonRing(label: "Today", score: dailyScore, colors: [Color(red: 0.08, green: 0.72, blue: 0.65), Color(red: 0.06, green: 0.55, blue: 0.50)])
            }
        }
        .transition(.asymmetric(
            insertion: .move(edge: .top).combined(with: .opacity),
            removal: .move(edge: .top).combined(with: .opacity)
        ))
    }
    
    // MARK: - Card Background
    
    private var cardBackground: some View {
        ZStack {
            // Base fill
            RoundedRectangle(cornerRadius: 24)
                .fill(colorScheme == .dark ? Color.white.opacity(0.05) : Color.white)
            
            // Subtle gradient overlay
            RoundedRectangle(cornerRadius: 24)
                .fill(
                    LinearGradient(
                        colors: [
                            Color.clear,
                            colorScheme == .dark ? Color.white.opacity(0.02) : Color.black.opacity(0.01)
                        ],
                        startPoint: .top,
                        endPoint: .bottom
                    )
                )
            
            // Border
            RoundedRectangle(cornerRadius: 24)
                .stroke(
                    LinearGradient(
                        colors: [
                            colorScheme == .dark ? Color.white.opacity(0.15) : Color.black.opacity(0.08),
                            colorScheme == .dark ? Color.white.opacity(0.05) : Color.black.opacity(0.03)
                        ],
                        startPoint: .topLeading,
                        endPoint: .bottomTrailing
                    ),
                    lineWidth: 1
                )
        }
        .shadow(color: Color.black.opacity(0.1), radius: 20, x: 0, y: 10)
        .shadow(color: Color.black.opacity(0.05), radius: 8, x: 0, y: 4)
    }
    
    // MARK: - Animations
    
    private func animateRingsIn() {
        let progresses = [glucoseRing.progress, mealsRing.progress, medsRing.progress, activityRing.progress]
        
        for (index, progress) in progresses.enumerated() {
            withAnimation(
                .spring(response: 1.0, dampingFraction: 0.7)
                .delay(Double(index) * 0.12)
            ) {
                animatedProgress[index] = progress
            }
        }
    }
    
    private func startContinuousAnimations() {
        // Breathing animation
        withAnimation(
            Animation
                .easeInOut(duration: 3.0)
                .repeatForever(autoreverses: true)
        ) {
            breathingScale = 1.015
        }
        
        // Glow intensity
        withAnimation(
            Animation
                .easeInOut(duration: 2.5)
                .repeatForever(autoreverses: true)
        ) {
            glowIntensity = 0.5
        }
        
        // Aurora phase rotation
        withAnimation(
            Animation
                .linear(duration: 20)
                .repeatForever(autoreverses: false)
        ) {
            auroraPhase = 360
        }
        
        // Shimmer animation
        withAnimation(
            Animation
                .linear(duration: 3.0)
                .repeatForever(autoreverses: false)
        ) {
            shimmerOffset = 300
        }
        
        // Particle phase
        withAnimation(
            Animation
                .linear(duration: 8)
                .repeatForever(autoreverses: false)
        ) {
            particlePhase = 360
        }
    }
    
    // MARK: - Haptics
    
    private func prepareHaptics() {
        guard CHHapticEngine.capabilitiesForHardware().supportsHaptics else { return }
        
        do {
            hapticEngine = try CHHapticEngine()
            try hapticEngine?.start()
        } catch {
            print("Haptic engine error: \(error)")
        }
    }
    
    private func playSelectionHaptic() {
        let generator = UIImpactFeedbackGenerator(style: .light)
        generator.impactOccurred()
    }
    
    private func playSwipeHaptic() {
        let generator = UIImpactFeedbackGenerator(style: .medium)
        generator.impactOccurred()
    }
    
    private func playCompletionHaptic() {
        let generator = UINotificationFeedbackGenerator()
        generator.notificationOccurred(.success)
    }
}

// MARK: - Advanced Ring Legend Row

struct AdvancedRingLegendRow: View {
    let ring: HealthRingData
    let progress: CGFloat
    let isSelected: Bool
    let onTap: () -> Void
    
    @Environment(\.colorScheme) var colorScheme
    
    var body: some View {
        Button(action: onTap) {
            HStack(spacing: 12) {
                // Animated progress indicator
                ZStack {
                    // Background track
                    Circle()
                        .stroke(
                            colorScheme == .dark ? Color.white.opacity(0.1) : Color.black.opacity(0.08),
                            lineWidth: 3
                        )
                        .frame(width: 24, height: 24)
                    
                    // Progress arc
                    Circle()
                        .trim(from: 0, to: progress)
                        .stroke(
                            LinearGradient(colors: ring.colors, startPoint: .topLeading, endPoint: .bottomTrailing),
                            style: StrokeStyle(lineWidth: 3, lineCap: .round)
                        )
                        .frame(width: 24, height: 24)
                        .rotationEffect(.degrees(-90))
                    
                    // Icon
                    Image(systemName: ring.icon)
                        .font(.system(size: 10, weight: .semibold))
                        .foregroundColor(ring.colors[0])
                }
                
                // Title
                Text(ring.title)
                    .font(.system(size: 14, weight: .medium))
                    .foregroundColor(colorScheme == .dark ? .white.opacity(0.8) : Color(red: 0.2, green: 0.2, blue: 0.25))
                
                Spacer()
                
                // Progress percentage
                Text("\(ring.progressPercent)%")
                    .font(.system(size: 13, weight: .semibold, design: .rounded))
                    .foregroundColor(ring.colors[0])
                
                // Detail
                Text(ring.detail)
                    .font(.system(size: 13, weight: .regular))
                    .foregroundColor(colorScheme == .dark ? .white.opacity(0.5) : Color(red: 0.5, green: 0.5, blue: 0.55))
                
                // Completion indicator
                if ring.isComplete {
                    Image(systemName: "checkmark.circle.fill")
                        .font(.system(size: 18))
                        .foregroundStyle(
                            LinearGradient(colors: ring.colors, startPoint: .topLeading, endPoint: .bottomTrailing)
                        )
                }
            }
            .padding(.horizontal, 14)
            .padding(.vertical, 12)
            .background(
                RoundedRectangle(cornerRadius: 14)
                    .fill(
                        isSelected
                            ? ring.colors[0].opacity(0.12)
                            : (colorScheme == .dark ? Color.white.opacity(0.03) : Color.black.opacity(0.02))
                    )
                    .overlay(
                        RoundedRectangle(cornerRadius: 14)
                            .stroke(
                                isSelected ? ring.colors[0].opacity(0.3) : Color.clear,
                                lineWidth: 1
                            )
                    )
            )
        }
        .buttonStyle(PlainButtonStyle())
    }
}

// MARK: - Advanced Particle

struct AdvancedParticle: View {
    let index: Int
    let phase: Double
    let baseRadius: CGFloat
    let color: Color
    
    @State private var localPhase: Double = 0
    
    private var angle: Double {
        Double(index) * 18 + phase + localPhase
    }
    
    private var distance: CGFloat {
        baseRadius + CGFloat(sin((phase + Double(index) * 30) * .pi / 180)) * 15
    }
    
    private var size: CGFloat {
        CGFloat(3 + sin((phase + Double(index) * 45) * .pi / 180) * 2)
    }
    
    private var opacity: Double {
        0.4 + sin((phase + Double(index) * 60) * .pi / 180) * 0.4
    }
    
    var body: some View {
        Circle()
            .fill(color)
            .frame(width: size, height: size)
            .opacity(opacity)
            .offset(
                x: cos(angle * .pi / 180) * distance,
                y: sin(angle * .pi / 180) * distance
            )
            .blur(radius: 0.5)
            .onAppear {
                withAnimation(
                    Animation
                        .linear(duration: Double.random(in: 3...6))
                        .repeatForever(autoreverses: false)
                ) {
                    localPhase = 360
                }
            }
    }
}

// MARK: - Sparkle Effect

struct SparkleEffect: View {
    let angle: Double
    let distance: CGFloat
    let color: Color
    
    @State private var scale: CGFloat = 0.5
    @State private var opacity: Double = 0
    @State private var rotation: Double = 0
    
    var body: some View {
        Image(systemName: "sparkle")
            .font(.system(size: 8, weight: .medium))
            .foregroundColor(color)
            .scaleEffect(scale)
            .opacity(opacity)
            .rotationEffect(.degrees(rotation))
            .offset(
                x: cos(angle * .pi / 180) * distance,
                y: sin(angle * .pi / 180) * distance
            )
            .onAppear {
                withAnimation(
                    Animation
                        .easeInOut(duration: Double.random(in: 1.0...2.0))
                        .repeatForever(autoreverses: true)
                        .delay(Double.random(in: 0...1))
                ) {
                    scale = CGFloat.random(in: 0.8...1.3)
                    opacity = Double.random(in: 0.5...1.0)
                    rotation = Double.random(in: -30...30)
                }
            }
    }
}

// MARK: - Mini Comparison Ring

struct MiniComparisonRing: View {
    let label: String
    let score: Int
    let colors: [Color]
    
    @Environment(\.colorScheme) var colorScheme
    
    var body: some View {
        VStack(spacing: 6) {
            ZStack {
                // Background
                Circle()
                    .stroke(
                        colorScheme == .dark ? Color.white.opacity(0.1) : Color.black.opacity(0.08),
                        lineWidth: 6
                    )
                    .frame(width: 50, height: 50)
                
                // Progress
                Circle()
                    .trim(from: 0, to: CGFloat(score) / 100)
                    .stroke(
                        LinearGradient(colors: colors, startPoint: .topLeading, endPoint: .bottomTrailing),
                        style: StrokeStyle(lineWidth: 6, lineCap: .round)
                    )
                    .frame(width: 50, height: 50)
                    .rotationEffect(.degrees(-90))
                
                // Score
                Text("\(score)")
                    .font(.system(size: 14, weight: .bold, design: .rounded))
                    .foregroundColor(colorScheme == .dark ? .white : Color(red: 0.1, green: 0.1, blue: 0.15))
            }
            
            Text(label)
                .font(.system(size: 11, weight: .medium))
                .foregroundColor(colorScheme == .dark ? .white.opacity(0.5) : Color(red: 0.5, green: 0.5, blue: 0.55))
        }
    }
}

// MARK: - Preview

#Preview("Health Ring System") {
    ZStack {
        Color(red: 0.96, green: 0.96, blue: 0.98)
            .ignoresSafeArea()
        
        HealthRingSystemCard()
            .padding(.horizontal, 20)
    }
}

#Preview("Dark Mode") {
    ZStack {
        Color(red: 0.05, green: 0.05, blue: 0.07)
            .ignoresSafeArea()
        
        HealthRingSystemCard()
            .padding(.horizontal, 20)
    }
    .preferredColorScheme(.dark)
}
