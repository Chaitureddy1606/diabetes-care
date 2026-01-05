//
//  GlucoseWaveOrbView.swift
//  diabete- care
//
//  Premium Floating Orb with Animated Waves - Glucose Visualization
//  
//  Features:
//  - Liquid glucose meter effect with sine wave mathematics
//  - Multiple wave layers for depth and realism
//  - Wave speed/amplitude reflects glucose trends
//  - Color indicates glucose status (in range/out of range)
//  - Breathing animation synchronized with wave intensity
//  - 60fps smooth animation using TimelineView
//  - Haptic feedback for critical values
//  - Tap interactions with spring animations
//  - Particle effects for critical glucose levels
//
//  Design Philosophy:
//  - Instantly shows stability vs. chaos without reading text
//  - Calming when stable, alerting when volatile
//  - Premium glassmorphism styling
//

import SwiftUI
import CoreGraphics
import UIKit

// MARK: - Haptic Feedback Manager

struct HapticManager {
    static func triggerCriticalAlert() {
        let generator = UINotificationFeedbackGenerator()
        generator.notificationOccurred(.warning)
    }
    
    static func triggerUrgentAlert() {
        let generator = UINotificationFeedbackGenerator()
        generator.notificationOccurred(.error)
    }
    
    static func triggerSuccessFeedback() {
        let generator = UINotificationFeedbackGenerator()
        generator.notificationOccurred(.success)
    }
    
    static func triggerLightImpact() {
        let generator = UIImpactFeedbackGenerator(style: .light)
        generator.impactOccurred()
    }
    
    static func triggerMediumImpact() {
        let generator = UIImpactFeedbackGenerator(style: .medium)
        generator.impactOccurred()
    }
    
    static func triggerHeavyImpact() {
        let generator = UIImpactFeedbackGenerator(style: .heavy)
        generator.impactOccurred()
    }
}

// MARK: - Critical Particle Model

struct CriticalParticle: Identifiable {
    let id = UUID()
    var position: CGPoint
    var velocity: CGVector
    var scale: CGFloat
    var opacity: Double
    var rotation: Double
    var color: Color
}

// MARK: - Critical Particle Emitter View

struct CriticalParticleEmitterView: View {
    let status: GlucoseStatus
    let size: CGFloat
    let isCritical: Bool  // true for very high/very low
    
    @State private var particles: [CriticalParticle] = []
    @State private var animationTimer: Timer?
    
    private let particleCount = 12
    
    var body: some View {
        ZStack {
            ForEach(particles) { particle in
                // Particle shape - small glowing circles
                Circle()
                    .fill(
                        RadialGradient(
                            colors: [
                                particle.color.opacity(particle.opacity),
                                particle.color.opacity(particle.opacity * 0.5),
                                Color.clear
                            ],
                            center: .center,
                            startRadius: 0,
                            endRadius: 6 * particle.scale
                        )
                    )
                    .frame(width: 12 * particle.scale, height: 12 * particle.scale)
                    .position(particle.position)
                    .rotationEffect(.degrees(particle.rotation))
                    .blur(radius: 2)
            }
        }
        .frame(width: size * 1.6, height: size * 1.6)
        .onAppear {
            if isCritical {
                initializeParticles()
                startAnimation()
            }
        }
        .onDisappear {
            animationTimer?.invalidate()
        }
        .onChange(of: isCritical) { _, newValue in
            if newValue {
                initializeParticles()
                startAnimation()
            } else {
                animationTimer?.invalidate()
                particles = []
            }
        }
    }
    
    private func initializeParticles() {
        let center = CGPoint(x: size * 0.8, y: size * 0.8)
        
        particles = (0..<particleCount).map { _ in
            let angle = Double.random(in: 0..<360) * .pi / 180
            let distance = CGFloat.random(in: size * 0.4...size * 0.6)
            let x = center.x + cos(angle) * distance
            let y = center.y + sin(angle) * distance
            
            // Velocity pointing outward from center
            let speed = CGFloat.random(in: 0.8...2.0)
            let vx = cos(angle) * speed
            let vy = sin(angle) * speed
            
            return CriticalParticle(
                position: CGPoint(x: x, y: y),
                velocity: CGVector(dx: vx, dy: vy),
                scale: CGFloat.random(in: 0.5...1.2),
                opacity: Double.random(in: 0.4...0.8),
                rotation: Double.random(in: 0...360),
                color: status.primaryColor
            )
        }
    }
    
    private func startAnimation() {
        animationTimer?.invalidate()
        animationTimer = Timer.scheduledTimer(withTimeInterval: 0.03, repeats: true) { _ in
            updateParticles()
        }
    }
    
    private func updateParticles() {
        let center = CGPoint(x: size * 0.8, y: size * 0.8)
        
        for i in particles.indices {
            var particle = particles[i]
            
            // Move particle outward
            particle.position.x += particle.velocity.dx
            particle.position.y += particle.velocity.dy
            
            // Fade out as it moves away
            let distanceFromCenter = sqrt(
                pow(particle.position.x - center.x, 2) +
                pow(particle.position.y - center.y, 2)
            )
            
            particle.opacity = max(0, 0.8 - (distanceFromCenter / (size * 0.8)))
            particle.rotation += 5
            
            // Reset particle if it's too far or faded
            if distanceFromCenter > size * 0.75 || particle.opacity <= 0 {
                let angle = Double.random(in: 0..<360) * .pi / 180
                let distance = CGFloat.random(in: size * 0.35...size * 0.45)
                particle.position = CGPoint(
                    x: center.x + cos(angle) * distance,
                    y: center.y + sin(angle) * distance
                )
                particle.opacity = Double.random(in: 0.5...0.8)
                particle.scale = CGFloat.random(in: 0.5...1.2)
                
                let speed = CGFloat.random(in: 0.8...2.0)
                particle.velocity = CGVector(
                    dx: cos(angle) * speed,
                    dy: sin(angle) * speed
                )
            }
            
            particles[i] = particle
        }
    }
}

// MARK: - Spark Burst Effect (for tap interaction)

struct SparkBurstEffect: View {
    let color: Color
    let size: CGFloat
    @Binding var isActive: Bool
    
    @State private var sparkScale: CGFloat = 0.3
    @State private var sparkOpacity: Double = 1.0
    @State private var ringScale: CGFloat = 0.5
    @State private var ringOpacity: Double = 0.8
    
    var body: some View {
        ZStack {
            // Expanding ring
            Circle()
                .stroke(color.opacity(ringOpacity), lineWidth: 3)
                .frame(width: size * ringScale, height: size * ringScale)
            
            // Inner burst
            Circle()
                .fill(
                    RadialGradient(
                        colors: [
                            color.opacity(sparkOpacity * 0.6),
                            color.opacity(sparkOpacity * 0.3),
                            Color.clear
                        ],
                        center: .center,
                        startRadius: 0,
                        endRadius: size * sparkScale * 0.5
                    )
                )
                .frame(width: size * sparkScale, height: size * sparkScale)
        }
        .onChange(of: isActive) { _, newValue in
            if newValue {
                // Reset
                sparkScale = 0.3
                sparkOpacity = 1.0
                ringScale = 0.5
                ringOpacity = 0.8
                
                // Animate burst
                withAnimation(.easeOut(duration: 0.4)) {
                    sparkScale = 1.2
                    sparkOpacity = 0
                    ringScale = 1.4
                    ringOpacity = 0
                }
                
                // Reset state after animation
                DispatchQueue.main.asyncAfter(deadline: .now() + 0.5) {
                    isActive = false
                }
            }
        }
    }
}

// MARK: - Wave Configuration

struct WaveConfiguration {
    let amplitude: CGFloat      // Wave height
    let frequency: CGFloat      // Number of waves
    let speed: Double           // Animation speed multiplier
    let phase: CGFloat          // Phase offset for layering
    let opacity: Double         // Layer opacity
    let verticalOffset: CGFloat // Vertical position adjustment
    
    static func forTrend(_ trend: GlucoseTrend, layer: Int) -> WaveConfiguration {
        let baseAmplitude: CGFloat
        let baseSpeed: Double
        
        switch trend {
        case .risingFast:
            baseAmplitude = 18
            baseSpeed = 3.0
        case .rising:
            baseAmplitude = 14
            baseSpeed = 2.0
        case .stable:
            baseAmplitude = 6
            baseSpeed = 0.5
        case .falling:
            baseAmplitude = 14
            baseSpeed = 2.0
        case .fallingFast:
            baseAmplitude = 18
            baseSpeed = 3.0
        }
        
        // Layer-specific adjustments for depth
        let layerMultiplier = 1.0 - (CGFloat(layer) * 0.15)
        let phaseOffsets: [CGFloat] = [0, 0.33, 0.66, 1.0]
        let opacities: [Double] = [0.8, 0.5, 0.3, 0.15]
        let verticalOffsets: [CGFloat] = [0, 8, 16, 24]
        
        return WaveConfiguration(
            amplitude: baseAmplitude * layerMultiplier,
            frequency: 2.5 - (CGFloat(layer) * 0.3),
            speed: baseSpeed * (1.0 - Double(layer) * 0.1),
            phase: phaseOffsets[min(layer, 3)],
            opacity: opacities[min(layer, 3)],
            verticalOffset: verticalOffsets[min(layer, 3)]
        )
    }
}

// MARK: - Wave Path Generator

struct WavePathGenerator {
    
    /// Generates a sine wave path for the given parameters
    static func createWavePath(
        in rect: CGRect,
        amplitude: CGFloat,
        frequency: CGFloat,
        phase: CGFloat,
        time: Double,
        speed: Double,
        direction: Double,
        verticalOffset: CGFloat
    ) -> Path {
        var path = Path()
        
        let width = rect.width
        let height = rect.height
        let midY = height * 0.5 + verticalOffset
        
        // Animated phase based on time and direction
        let animatedPhase = phase + CGFloat(time * speed * direction)
        
        // Start from bottom-left
        path.move(to: CGPoint(x: 0, y: height))
        
        // Draw wave from left to right
        for x in stride(from: 0, through: width, by: 2) {
            let relativeX = x / width
            let sine = sin((relativeX * frequency * .pi * 2) + (animatedPhase * .pi * 2))
            let y = midY + (sine * amplitude)
            
            if x == 0 {
                path.addLine(to: CGPoint(x: x, y: y))
            } else {
                path.addLine(to: CGPoint(x: x, y: y))
            }
        }
        
        // Complete the path to fill below the wave
        path.addLine(to: CGPoint(x: width, y: height))
        path.addLine(to: CGPoint(x: 0, y: height))
        path.closeSubpath()
        
        return path
    }
    
    /// Creates a smooth curved wave using quadratic bezier curves
    static func createSmoothWavePath(
        in rect: CGRect,
        amplitude: CGFloat,
        frequency: CGFloat,
        phase: CGFloat,
        time: Double,
        speed: Double,
        direction: Double,
        verticalOffset: CGFloat,
        fillLevel: CGFloat = 0.5  // 0.0 = bottom, 1.0 = top (default 0.5 = center)
    ) -> Path {
        var path = Path()
        
        let width = rect.width
        let height = rect.height
        // Calculate wave center based on fill level (inverted: higher glucose = higher fill = lower Y)
        let fillY = height * (1.0 - fillLevel)  // 0.75 fill = 25% from bottom
        let midY = fillY + verticalOffset
        
        let animatedPhase = phase + CGFloat(time * speed * direction)
        let segments = 12
        let segmentWidth = width / CGFloat(segments)
        
        // Start from bottom-left
        path.move(to: CGPoint(x: 0, y: height))
        
        // Move to first wave point
        let firstY = midY + sin(animatedPhase * .pi * 2) * amplitude
        path.addLine(to: CGPoint(x: 0, y: firstY))
        
        // Draw smooth wave using quadratic curves
        for i in 0..<segments {
            let x1 = segmentWidth * CGFloat(i)
            let x2 = segmentWidth * CGFloat(i + 1)
            let midX = (x1 + x2) / 2
            
            let phase1 = animatedPhase + (CGFloat(i) / CGFloat(segments)) * frequency
            let phase2 = animatedPhase + (CGFloat(i + 1) / CGFloat(segments)) * frequency
            let phaseMid = (phase1 + phase2) / 2
            
            let y2 = midY + sin(phase2 * .pi * 2) * amplitude
            let controlY = midY + sin(phaseMid * .pi * 2) * amplitude * 1.2
            
            path.addQuadCurve(
                to: CGPoint(x: x2, y: y2),
                control: CGPoint(x: midX, y: controlY)
            )
        }
        
        // Complete the path
        path.addLine(to: CGPoint(x: width, y: height))
        path.addLine(to: CGPoint(x: 0, y: height))
        path.closeSubpath()
        
        return path
    }
}

// MARK: - Animated Wave Layer View

struct AnimatedWaveLayer: View {
    let status: GlucoseStatus
    let trend: GlucoseTrend
    let layerIndex: Int
    let time: Double
    let fillLevel: CGFloat  // Wave fill level based on glucose value
    
    private var config: WaveConfiguration {
        WaveConfiguration.forTrend(trend, layer: layerIndex)
    }
    
    private var direction: Double {
        switch trend {
        case .risingFast, .rising:
            return 1.0  // Waves move right/up
        case .stable:
            return 0.3  // Very slow movement
        case .falling, .fallingFast:
            return -1.0 // Waves move left/down
        }
    }
    
    var body: some View {
        Canvas { context, size in
            let rect = CGRect(origin: .zero, size: size)
            
            let wavePath = WavePathGenerator.createSmoothWavePath(
                in: rect,
                amplitude: config.amplitude,
                frequency: config.frequency,
                phase: config.phase,
                time: time,
                speed: config.speed,
                direction: direction,
                verticalOffset: config.verticalOffset,
                fillLevel: fillLevel
            )
            
            // Create gradient fill
            let gradient = Gradient(colors: [
                status.primaryColor.opacity(config.opacity),
                status.secondaryColor.opacity(config.opacity * 0.6)
            ])
            
            context.fill(
                wavePath,
                with: .linearGradient(
                    gradient,
                    startPoint: CGPoint(x: size.width / 2, y: 0),
                    endPoint: CGPoint(x: size.width / 2, y: size.height)
                )
            )
        }
    }
}

// MARK: - Wave Orb Container

struct WaveOrbContainer: View {
    let status: GlucoseStatus
    let trend: GlucoseTrend
    let glucoseValue: Int  // Added to calculate fill level and breathing
    let size: CGFloat
    
    @State private var breathScale: CGFloat = 1.0
    @State private var waveVerticalOffset: CGFloat = 0
    @Environment(\.accessibilityReduceMotion) var reduceMotion
    
    // Calculate wave fill level based on glucose value
    // Low: <70 mg/dL (10-30% fill)
    // Normal: 70-180 mg/dL (30-70% fill)
    // High: 180-250 mg/dL (70-75% fill)
    // Very High: >250 mg/dL (75-80% fill) - 279 mg/dL ≈ 77-78% fill
    private var waveFillLevel: CGFloat {
        let value = CGFloat(glucoseValue)
        
        if value < 70 {
            // Low: 0.1 to 0.3 fill (10-30%)
            return 0.1 + (value / 70.0) * 0.2
        } else if value <= 180 {
            // Normal range: 0.3 to 0.7 fill (30-70%)
            return 0.3 + ((value - 70) / 110.0) * 0.4
        } else if value <= 250 {
            // High: 0.7 to 0.75 fill (70-75%)
            return 0.7 + ((value - 180) / 70.0) * 0.05
        } else {
            // Very High: 0.75 to 0.80 fill (75-80%)
            // 250 = 75%, 300 = 80%, so 279 ≈ 77.9%
            return min(0.80, 0.75 + ((value - 250) / 50.0) * 0.05)
        }
    }
    
    private var breathingIntensity: CGFloat {
        // Base intensity from trend
        let trendIntensity: CGFloat
        switch trend {
        case .risingFast, .fallingFast:
            trendIntensity = 0.03
        case .rising, .falling:
            trendIntensity = 0.02
        case .stable:
            trendIntensity = 0.015
        }
        
        // Add intensity based on glucose value (higher = faster breathing)
        let valueIntensity: CGFloat
        if glucoseValue > 250 {
            valueIntensity = 0.02  // Very high = faster
        } else if glucoseValue > 180 {
            valueIntensity = 0.015
        } else if glucoseValue < 70 {
            valueIntensity = 0.02  // Low = faster (alert)
        } else {
            valueIntensity = 0.005  // Normal = calmer
        }
        
        // Ensure total intensity reaches 0.05 (1.0 → 1.05 scale)
        let total = trendIntensity + valueIntensity
        return min(0.05, total)  // Cap at 5% expansion
    }
    
    private var breathingDuration: Double {
        // Faster breathing for high/low glucose
        if glucoseValue > 250 || glucoseValue < 70 {
            return 1.8  // Fast breathing for dangerous values
        } else if glucoseValue > 180 {
            return 2.2
        } else {
            return 2.5  // Normal breathing
        }
    }
    
    // Vertical wave movement for rising/falling effect
    private var verticalMovementRange: CGFloat {
        switch trend {
        case .risingFast:
            return -25  // Waves rise up (negative = upward)
        case .rising:
            return -15
        case .stable:
            return 0
        case .falling:
            return 15   // Waves fall down (positive = downward)
        case .fallingFast:
            return 25
        }
    }
    
    private var verticalAnimationDuration: Double {
        switch trend {
        case .risingFast, .fallingFast:
            return 1.5
        case .rising, .falling:
            return 2.5
        case .stable:
            return 4.0
        }
    }
    
    var body: some View {
        TimelineView(.animation(minimumInterval: 1/60, paused: reduceMotion)) { timeline in
            let time = timeline.date.timeIntervalSinceReferenceDate
            
            ZStack {
                // Background liquid fill (up to fill level)
                GeometryReader { geometry in
                    let fillHeight = geometry.size.height * waveFillLevel
                    VStack {
                        Spacer()
                        Rectangle()
                            .fill(status.primaryColor.opacity(0.2))
                            .frame(height: fillHeight)
                    }
                }
                .clipShape(Circle())
                
                // Wave layers (back to front)
                ForEach((0..<4).reversed(), id: \.self) { layerIndex in
                    AnimatedWaveLayer(
                        status: status,
                        trend: trend,
                        layerIndex: layerIndex,
                        time: time,
                        fillLevel: waveFillLevel
                    )
                    .offset(y: waveVerticalOffset * CGFloat(layerIndex + 1) * 0.15)
                }
            }
            .clipShape(Circle())
            .frame(width: size, height: size)
            .scaleEffect(breathScale)
        }
        .onAppear {
            guard !reduceMotion else { return }
            
            // Breathing animation - scale to 1.05 (5% expansion)
            withAnimation(
                .easeInOut(duration: breathingDuration)
                .repeatForever(autoreverses: true)
            ) {
                breathScale = 1.0 + breathingIntensity
            }
            
            // Vertical wave movement animation (rising/falling effect)
            withAnimation(
                .easeInOut(duration: verticalAnimationDuration)
                .repeatForever(autoreverses: true)
            ) {
                waveVerticalOffset = verticalMovementRange
            }
        }
        .onChange(of: trend) { _, newTrend in
            // Reset and restart animations when trend changes
            waveVerticalOffset = 0
            withAnimation(
                .easeInOut(duration: verticalAnimationDuration)
                .repeatForever(autoreverses: true)
            ) {
                waveVerticalOffset = verticalMovementRange
            }
        }
        .onChange(of: glucoseValue) { _, _ in
            // Restart breathing animation when glucose value changes
            breathScale = 1.0
            withAnimation(
                .easeInOut(duration: breathingDuration)
                .repeatForever(autoreverses: true)
            ) {
                breathScale = 1.0 + breathingIntensity
            }
        }
    }
}

// MARK: - Orb Glow Effect

struct OrbGlowEffect: View {
    let status: GlucoseStatus
    let trend: GlucoseTrend
    let size: CGFloat
    
    @State private var glowPulse: Double = 0.4
    @State private var alertPulse: Double = 1.0
    
    // Glow intensity based on trend (more intense = more alert)
    private var glowIntensity: Double {
        switch trend {
        case .risingFast, .fallingFast:
            return 1.0  // Maximum glow for rapid changes
        case .rising, .falling:
            return 0.7
        case .stable:
            return 0.5  // Calm glow for stable
        }
    }
    
    // Pulse speed based on trend (faster = more urgent)
    private var pulseDuration: Double {
        switch trend {
        case .risingFast, .fallingFast:
            return 0.8  // Fast pulsing for alerts
        case .rising, .falling:
            return 1.5
        case .stable:
            return 3.0  // Slow, calm pulsing
        }
    }
    
    var body: some View {
        ZStack {
            // Outer glow (main aura)
            Circle()
                .fill(
                    RadialGradient(
                        colors: [
                            status.primaryColor.opacity(glowPulse * glowIntensity * 0.6),
                            status.primaryColor.opacity(glowPulse * glowIntensity * 0.3),
                            status.primaryColor.opacity(glowPulse * glowIntensity * 0.1),
                            Color.clear
                        ],
                        center: .center,
                        startRadius: size * 0.35,
                        endRadius: size * 0.85
                    )
                )
                .frame(width: size * 1.7, height: size * 1.7)
                .blur(radius: 25)
            
            // Alert pulse ring (visible for rapid changes)
            if trend == .risingFast || trend == .fallingFast {
                Circle()
                    .stroke(status.primaryColor.opacity(0.4 * alertPulse), lineWidth: 3)
                    .frame(width: size * alertPulse, height: size * alertPulse)
                    .blur(radius: 8)
            }
            
            // Inner glow ring
            Circle()
                .stroke(
                    LinearGradient(
                        colors: [
                            status.primaryColor.opacity(glowPulse * 0.7),
                            status.secondaryColor.opacity(glowPulse * 0.4)
                        ],
                        startPoint: .topLeading,
                        endPoint: .bottomTrailing
                    ),
                    lineWidth: 2.5
                )
                .frame(width: size + 6, height: size + 6)
                .blur(radius: 5)
            
            // Heartbeat-like inner glow
            Circle()
                .fill(
                    RadialGradient(
                        colors: [
                            status.primaryColor.opacity(glowPulse * 0.3),
                            Color.clear
                        ],
                        center: .center,
                        startRadius: 0,
                        endRadius: size * 0.3
                    )
                )
                .frame(width: size * 0.6, height: size * 0.6)
                .blur(radius: 15)
        }
        .onAppear {
            // Main glow pulse
            withAnimation(
                .easeInOut(duration: pulseDuration)
                .repeatForever(autoreverses: true)
            ) {
                glowPulse = 0.8
            }
            
            // Alert ring expansion (for rapid changes)
            if trend == .risingFast || trend == .fallingFast {
                withAnimation(
                    .easeOut(duration: 1.2)
                    .repeatForever(autoreverses: false)
                ) {
                    alertPulse = 1.4
                }
            }
        }
        .onChange(of: trend) { _, newTrend in
            // Reset animations when trend changes
            glowPulse = 0.4
            alertPulse = 1.0
            
            withAnimation(
                .easeInOut(duration: pulseDuration)
                .repeatForever(autoreverses: true)
            ) {
                glowPulse = 0.8
            }
            
            if newTrend == .risingFast || newTrend == .fallingFast {
                withAnimation(
                    .easeOut(duration: 1.2)
                    .repeatForever(autoreverses: false)
                ) {
                    alertPulse = 1.4
                }
            }
        }
    }
}

// MARK: - Orb Glass Overlay

struct OrbGlassOverlay: View {
    let size: CGFloat
    
    @Environment(\.colorScheme) var colorScheme
    
    var body: some View {
        ZStack {
            // Top highlight (glass reflection) - primary
            Ellipse()
                .fill(
                    LinearGradient(
                        colors: [
                            Color.white.opacity(colorScheme == .dark ? 0.3 : 0.5),
                            Color.white.opacity(0)
                        ],
                        startPoint: .top,
                        endPoint: .center
                    )
                )
                .frame(width: size * 0.65, height: size * 0.3)
                .offset(y: -size * 0.22)
            
            // Secondary smaller highlight (adds depth)
            Ellipse()
                .fill(
                    LinearGradient(
                        colors: [
                            Color.white.opacity(colorScheme == .dark ? 0.15 : 0.25),
                            Color.white.opacity(0)
                        ],
                        startPoint: .top,
                        endPoint: .bottom
                    )
                )
                .frame(width: size * 0.35, height: size * 0.15)
                .offset(x: -size * 0.12, y: -size * 0.28)
            
            // Bottom rim highlight (liquid surface reflection)
            Ellipse()
                .fill(
                    LinearGradient(
                        colors: [
                            Color.white.opacity(0),
                            Color.white.opacity(colorScheme == .dark ? 0.08 : 0.12)
                        ],
                        startPoint: .top,
                        endPoint: .bottom
                    )
                )
                .frame(width: size * 0.8, height: size * 0.15)
                .offset(y: size * 0.35)
            
            // Outer glass border
            Circle()
                .stroke(
                    LinearGradient(
                        colors: [
                            Color.white.opacity(colorScheme == .dark ? 0.35 : 0.6),
                            Color.white.opacity(colorScheme == .dark ? 0.1 : 0.2),
                            Color.white.opacity(colorScheme == .dark ? 0.05 : 0.1)
                        ],
                        startPoint: .topLeading,
                        endPoint: .bottomTrailing
                    ),
                    lineWidth: 2
                )
                .frame(width: size, height: size)
            
            // Inner subtle border for depth
            Circle()
                .stroke(
                    Color.white.opacity(colorScheme == .dark ? 0.05 : 0.1),
                    lineWidth: 1
                )
                .frame(width: size - 4, height: size - 4)
        }
    }
}

// MARK: - Liquid Surface Shimmer

struct LiquidSurfaceShimmer: View {
    let status: GlucoseStatus
    let size: CGFloat
    
    @State private var shimmerOffset: CGFloat = -1
    
    var body: some View {
        Rectangle()
            .fill(
                LinearGradient(
                    colors: [
                        Color.clear,
                        Color.white.opacity(0.15),
                        Color.clear
                    ],
                    startPoint: .leading,
                    endPoint: .trailing
                )
            )
            .frame(width: size * 0.3, height: size)
            .offset(x: shimmerOffset * size)
            .clipShape(Circle())
            .frame(width: size, height: size)
            .onAppear {
                withAnimation(
                    .easeInOut(duration: 3.0)
                    .repeatForever(autoreverses: false)
                    .delay(2.0)
                ) {
                    shimmerOffset = 1
                }
            }
    }
}

// MARK: - Glucose Value Overlay

struct GlucoseOrbValueOverlay: View {
    let value: Int
    let trend: GlucoseTrend
    let status: GlucoseStatus
    
    @Environment(\.colorScheme) var colorScheme
    
    var body: some View {
        VStack(spacing: 2) {
            // Glucose value with glow
            Text("\(value)")
                .font(.system(size: 48, weight: .bold, design: .rounded))
                .foregroundColor(.white)
                .shadow(color: status.primaryColor.opacity(0.8), radius: 10, x: 0, y: 0)
                .shadow(color: Color.black.opacity(0.3), radius: 2, x: 0, y: 1)
            
            // Unit
            Text("mg/dL")
                .font(.system(size: 14, weight: .semibold))
                .foregroundColor(.white.opacity(0.9))
                .shadow(color: Color.black.opacity(0.3), radius: 2, x: 0, y: 1)
            
            // Trend indicator
            HStack(spacing: 4) {
                Image(systemName: trend.icon)
                    .font(.system(size: 12, weight: .bold))
                
                Text(trend.text)
                    .font(.system(size: 12, weight: .semibold))
            }
            .foregroundColor(.white.opacity(0.95))
            .shadow(color: Color.black.opacity(0.3), radius: 2, x: 0, y: 1)
            .padding(.top, 4)
        }
    }
}

// MARK: - Main Glucose Wave Orb View

struct GlucoseWaveOrbView: View {
    let glucoseValue: Int
    let trend: GlucoseTrend
    let size: CGFloat
    var onTap: (() -> Void)? = nil  // Optional tap callback
    
    @Environment(\.colorScheme) var colorScheme
    @State private var previousGlucoseValue: Int = 0
    
    private var status: GlucoseStatus {
        GlucoseStatus(value: glucoseValue)
    }
    
    // Check if glucose is at critical level (very high or very low)
    private var isCriticalLevel: Bool {
        glucoseValue > 300 || glucoseValue < 60
    }
    
    // Check if glucose is at warning level
    private var isWarningLevel: Bool {
        glucoseValue > 250 || glucoseValue < 70
    }
    
    var body: some View {
        ZStack {
            // Layer 0: Critical particle effects (for glucose > 300 or < 60)
            if isCriticalLevel {
                CriticalParticleEmitterView(
                    status: status,
                    size: size,
                    isCritical: isCriticalLevel
                )
            }
            
            // Layer 1: Glow effect (behind orb) - intensity based on trend
            OrbGlowEffect(status: status, trend: trend, size: size)
            
            // Layer 2: Wave container (clipped to circle) - liquid meter effect
            WaveOrbContainer(
                status: status,
                trend: trend,
                glucoseValue: glucoseValue,
                size: size
            )
            
            // Layer 3: Liquid surface shimmer (subtle moving highlight)
            LiquidSurfaceShimmer(status: status, size: size)
            
            // Layer 4: Glass overlay (reflections) - premium glassmorphism
            OrbGlassOverlay(size: size)
            
            // Layer 5: Value display with glow
            GlucoseOrbValueOverlay(
                value: glucoseValue,
                trend: trend,
                status: status
            )
        }
        .frame(width: size * 1.6, height: size * 1.6)
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(accessibilityDescription)
        .accessibilityAddTraits(.isButton)
        .accessibilityHint("Double tap to view detailed glucose information")
        // Tap interaction with spring animation
        .onTapGesture {
            handleTap()
        }
        // Long press for more details
        .onLongPressGesture(minimumDuration: 0.5) {
            handleLongPress()
        }
        // Haptic feedback when glucose value changes to critical
        .onChange(of: glucoseValue) { oldValue, newValue in
            handleGlucoseValueChange(from: oldValue, to: newValue)
        }
        .onAppear {
            previousGlucoseValue = glucoseValue
            // Initial haptic for critical values
            if isCriticalLevel {
                HapticManager.triggerUrgentAlert()
            } else if isWarningLevel {
                HapticManager.triggerCriticalAlert()
            }
        }
    }
    
    // MARK: - Interaction Handlers
    
    private func handleTap() {
        // Trigger haptic feedback only (no visual effect)
        HapticManager.triggerLightImpact()
        
        // Call optional tap handler
        onTap?()
    }
    
    private func handleLongPress() {
        // Trigger stronger haptic for long press (no visual effect)
        HapticManager.triggerMediumImpact()
        
        // Call optional tap handler (could be different for long press)
        onTap?()
    }
    
    private func handleGlucoseValueChange(from oldValue: Int, to newValue: Int) {
        // Check if transitioning to/from critical levels
        let wasWarning = oldValue > 250 || oldValue < 70
        let isNowWarning = newValue > 250 || newValue < 70
        let wasCritical = oldValue > 300 || oldValue < 60
        let isNowCritical = newValue > 300 || newValue < 60
        
        // Entering critical zone
        if isNowCritical && !wasCritical {
            HapticManager.triggerUrgentAlert()
            // Double haptic for emphasis
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.3) {
                HapticManager.triggerHeavyImpact()
            }
        }
        // Entering warning zone
        else if isNowWarning && !wasWarning {
            HapticManager.triggerCriticalAlert()
        }
        // Leaving warning zone (back to normal)
        else if wasWarning && !isNowWarning {
            HapticManager.triggerSuccessFeedback()
        }
        // Normal fluctuations - light feedback for significant changes
        else if abs(newValue - oldValue) >= 20 {
            HapticManager.triggerLightImpact()
        }
    }
    
    private var accessibilityDescription: String {
        let trendDescription: String
        switch trend {
        case .risingFast: trendDescription = "rising rapidly"
        case .rising: trendDescription = "rising"
        case .stable: trendDescription = "stable"
        case .falling: trendDescription = "falling"
        case .fallingFast: trendDescription = "falling rapidly"
        }
        
        var alertPrefix = ""
        if isCriticalLevel {
            alertPrefix = "Critical alert! "
        } else if isWarningLevel {
            alertPrefix = "Warning! "
        }
        
        return "\(alertPrefix)Glucose \(glucoseValue) milligrams per deciliter, \(trendDescription), \(status.statusText)"
    }
}

// MARK: - Preview

#Preview("Wave Orb - Optimal Stable") {
    ZStack {
        Color(red: 0.05, green: 0.05, blue: 0.07)
            .ignoresSafeArea()
        
        GlucoseWaveOrbView(
            glucoseValue: 95,
            trend: .stable,
            size: 220,
            onTap: { print("Orb tapped!") }
        )
    }
}

#Preview("Wave Orb - Rising") {
    ZStack {
        Color(red: 0.05, green: 0.05, blue: 0.07)
            .ignoresSafeArea()
        
        GlucoseWaveOrbView(
            glucoseValue: 142,
            trend: .rising,
            size: 220,
            onTap: { print("Orb tapped!") }
        )
    }
}

#Preview("Wave Orb - High Rising Fast") {
    ZStack {
        Color(red: 0.05, green: 0.05, blue: 0.07)
            .ignoresSafeArea()
        
        GlucoseWaveOrbView(
            glucoseValue: 198,
            trend: .risingFast,
            size: 220,
            onTap: { print("Orb tapped!") }
        )
    }
}

#Preview("Wave Orb - Critical High (Particles)") {
    ZStack {
        Color(red: 0.05, green: 0.05, blue: 0.07)
            .ignoresSafeArea()
        
        GlucoseWaveOrbView(
            glucoseValue: 320,
            trend: .risingFast,
            size: 220,
            onTap: { print("Critical orb tapped!") }
        )
    }
}

#Preview("Wave Orb - Critical Low (Particles)") {
    ZStack {
        Color(red: 0.05, green: 0.05, blue: 0.07)
            .ignoresSafeArea()
        
        GlucoseWaveOrbView(
            glucoseValue: 52,
            trend: .fallingFast,
            size: 220,
            onTap: { print("Critical orb tapped!") }
        )
    }
}

#Preview("Wave Orb - Low Falling") {
    ZStack {
        Color(red: 0.05, green: 0.05, blue: 0.07)
            .ignoresSafeArea()
        
        GlucoseWaveOrbView(
            glucoseValue: 62,
            trend: .fallingFast,
            size: 220,
            onTap: { print("Orb tapped!") }
        )
    }
}

#Preview("Light Mode") {
    ZStack {
        Color(red: 0.96, green: 0.96, blue: 0.98)
            .ignoresSafeArea()
        
        GlucoseWaveOrbView(
            glucoseValue: 118,
            trend: .stable,
            size: 220,
            onTap: { print("Orb tapped!") }
        )
    }
    .preferredColorScheme(.light)
}
