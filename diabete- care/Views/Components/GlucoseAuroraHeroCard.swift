//
//  GlucoseAuroraHeroCard.swift
//  diabete- care
//
//  Exceptional Aurora Glucose Hero Card - Ultrahuman M1 Inspired
//  Features: Concentric dots, aurora glow, breathing animation, particles
//
//  Design Principles:
//  - Glassmorphism with 5% white overlay
//  - Status-driven color system (Green/Orange/Red)
//  - Breathing animation synchronized with status
//  - Floating particles for trend indication
//  - Light/Dark mode adaptive
//

import SwiftUI
import CoreGraphics
import MetalKit

// MARK: - Glucose Status Enum

enum GlucoseStatus {
    case low           // < 70 mg/dL
    case optimal       // 70-120 mg/dL
    case normal        // 120-180 mg/dL
    case high          // 180-250 mg/dL
    case veryHigh      // > 250 mg/dL
    
    init(value: Int) {
        switch value {
        case ..<70: self = .low
        case 70..<120: self = .optimal
        case 120..<180: self = .normal
        case 180..<250: self = .high
        default: self = .veryHigh
        }
    }
    
    var primaryColor: Color {
        switch self {
        case .low, .veryHigh: return DesignSystem.Colors.glucoseLow
        case .optimal, .normal: return DesignSystem.Colors.glucoseInRange
        case .high: return DesignSystem.Colors.glucoseHigh
        }
    }
    
    var secondaryColor: Color {
        switch self {
        case .low, .veryHigh: return DesignSystem.Colors.glucoseLow.opacity(0.7)
        case .optimal, .normal: return DesignSystem.Colors.glucoseInRange.opacity(0.7)
        case .high: return DesignSystem.Colors.glucoseHigh.opacity(0.7)
        }
    }
    
    var glowColor: Color {
        primaryColor.opacity(0.6)
    }
    
    var statusText: String {
        switch self {
        case .low: return "Low"
        case .optimal: return "Optimal"
        case .normal: return "In Range"
        case .high: return "High"
        case .veryHigh: return "Very High"
        }
    }
    
    var breathingIntensity: Double {
        switch self {
        case .low, .veryHigh: return 0.05 // More intense breathing for alerts
        case .optimal, .normal: return 0.02 // Calm breathing
        case .high: return 0.03 // Moderate breathing
        }
    }
    
    var particleSpeed: Double {
        switch self {
        case .low: return 2.0 // Fast inward
        case .veryHigh: return 2.5 // Fast outward
        case .optimal, .normal: return 0.5 // Slow gentle
        case .high: return 1.2 // Moderate outward
        }
    }
}

// MARK: - Glucose Trend Enum

enum GlucoseTrend {
    case risingFast
    case rising
    case stable
    case falling
    case fallingFast
    
    var icon: String {
        switch self {
        case .risingFast: return "arrow.up.right"
        case .rising: return "arrow.up.forward"
        case .stable: return "arrow.right"
        case .falling: return "arrow.down.forward"
        case .fallingFast: return "arrow.down.right"
        }
    }
    
    var text: String {
        switch self {
        case .risingFast: return "Rising Fast"
        case .rising: return "Rising"
        case .stable: return "Stable"
        case .falling: return "Falling"
        case .fallingFast: return "Falling Fast"
        }
    }
    
    var particleDirection: Double {
        switch self {
        case .risingFast, .rising: return 1.0 // Outward
        case .stable: return 0.0 // Stationary
        case .falling, .fallingFast: return -1.0 // Inward
        }
    }
}

// MARK: - Particle Model

struct AuroraParticle: Identifiable {
    let id = UUID()
    var position: CGPoint
    var size: CGFloat
    var opacity: Double
    var velocity: CGVector
    var angle: Double
}

// MARK: - Aurora Particle System View

struct AuroraParticleSystemView: View {
    let status: GlucoseStatus
    let trend: GlucoseTrend
    let circleRadius: CGFloat
    
    @State private var particles: [AuroraParticle] = []
    @State private var animationTimer: Timer?
    
    private let particleCount = 30
    
    var body: some View {
        GeometryReader { geometry in
            let center = CGPoint(x: geometry.size.width / 2, y: geometry.size.height / 2)
            
            ZStack {
                ForEach(particles) { particle in
                    Circle()
                        .fill(
                            RadialGradient(
                                colors: [
                                    status.primaryColor.opacity(particle.opacity),
                                    status.primaryColor.opacity(particle.opacity * 0.3)
                                ],
                                center: .center,
                                startRadius: 0,
                                endRadius: particle.size
                            )
                        )
                        .frame(width: particle.size, height: particle.size)
                        .position(particle.position)
                        .blur(radius: particle.size * 0.3)
                }
            }
            .onAppear {
                initializeParticles(center: center)
                startAnimation(center: center)
            }
            .onDisappear {
                animationTimer?.invalidate()
            }
            .onChange(of: status) { _, _ in
                // Reset particles when status changes
                initializeParticles(center: center)
            }
        }
    }
    
    private func initializeParticles(center: CGPoint) {
        particles = (0..<particleCount).map { _ in
            let angle = Double.random(in: 0..<360) * .pi / 180
            let distance = CGFloat.random(in: circleRadius * 0.8...circleRadius * 1.4)
            let x = center.x + cos(angle) * distance
            let y = center.y + sin(angle) * distance
            
            return AuroraParticle(
                position: CGPoint(x: x, y: y),
                size: CGFloat.random(in: 3...8),
                opacity: Double.random(in: 0.2...0.6),
                velocity: CGVector(dx: 0, dy: 0),
                angle: angle
            )
        }
    }
    
    private func startAnimation(center: CGPoint) {
        animationTimer = Timer.scheduledTimer(withTimeInterval: 0.05, repeats: true) { _ in
            updateParticles(center: center)
        }
    }
    
    private func updateParticles(center: CGPoint) {
        let direction = trend.particleDirection
        let speed = status.particleSpeed
        
        for i in particles.indices {
            var particle = particles[i]
            
            // Calculate movement based on trend direction
            let dx = cos(particle.angle) * speed * direction
            let dy = sin(particle.angle) * speed * direction
            
            particle.position.x += dx
            particle.position.y += dy
            
            // Calculate distance from center
            let distanceFromCenter = sqrt(
                pow(particle.position.x - center.x, 2) +
                pow(particle.position.y - center.y, 2)
            )
            
            // Reset particle if it goes too far or too close
            if distanceFromCenter > circleRadius * 1.6 || distanceFromCenter < circleRadius * 0.5 {
                let newAngle = Double.random(in: 0..<360) * .pi / 180
                let newDistance = CGFloat.random(in: circleRadius * 0.9...circleRadius * 1.2)
                particle.position = CGPoint(
                    x: center.x + cos(newAngle) * newDistance,
                    y: center.y + sin(newAngle) * newDistance
                )
                particle.angle = newAngle
                particle.opacity = Double.random(in: 0.2...0.6)
            }
            
            // Subtle opacity pulsing
            particle.opacity = max(0.1, min(0.7, particle.opacity + Double.random(in: -0.02...0.02)))
            
            particles[i] = particle
        }
    }
}

// MARK: - Aurora Glow Layer (with Metal Shader Option)

struct AuroraGlowLayer: View {
    let status: GlucoseStatus
    let size: CGFloat
    let glucoseValue: Int
    let useMetalShader: Bool

    @State private var glowIntensity: Double = 0.4

    init(status: GlucoseStatus, size: CGFloat, glucoseValue: Int = 100, useMetalShader: Bool = true) {
        self.status = status
        self.size = size
        self.glucoseValue = glucoseValue
        self.useMetalShader = useMetalShader
    }

    var body: some View {
        ZStack {
            if useMetalShader {
                // Metal GPU-accelerated aurora effect
                MetalAuroraBackground(glucoseValue: glucoseValue)
                    .frame(width: size * 1.4, height: size * 1.4)
                    .clipShape(Circle())
                    .blur(radius: 8)
            } else {
                // Fallback: SwiftUI gradient glow
                // Outer glow
                Circle()
                    .fill(
                        RadialGradient(
                            colors: [
                                status.glowColor.opacity(glowIntensity * 0.8),
                                status.glowColor.opacity(glowIntensity * 0.4),
                                status.glowColor.opacity(glowIntensity * 0.1),
                                Color.clear
                            ],
                            center: .center,
                            startRadius: size * 0.3,
                            endRadius: size * 0.7
                        )
                    )
                    .frame(width: size * 1.4, height: size * 1.4)
                    .blur(radius: 20)

                // Inner glow
                Circle()
                    .fill(
                        RadialGradient(
                            colors: [
                                status.primaryColor.opacity(glowIntensity * 0.6),
                                status.secondaryColor.opacity(glowIntensity * 0.3),
                                Color.clear
                            ],
                            center: .center,
                            startRadius: size * 0.2,
                            endRadius: size * 0.5
                        )
                    )
                    .frame(width: size * 1.2, height: size * 1.2)
                    .blur(radius: 15)
            }
        }
        .onAppear {
            withAnimation(
                Animation
                    .easeInOut(duration: 2.5)
                    .repeatForever(autoreverses: true)
            ) {
                glowIntensity = status == .low || status == .veryHigh ? 0.7 : 0.5
            }
        }
    }
}

// MARK: - Concentric Dots Layer

struct ConcentricDotsLayer: View {
    let status: GlucoseStatus
    let size: CGFloat
    let ringCount: Int
    let dotsPerRing: Int
    
    @State private var dotScale: CGFloat = 1.0
    
    init(status: GlucoseStatus, size: CGFloat, ringCount: Int = 6, dotsPerRing: Int = 24) {
        self.status = status
        self.size = size
        self.ringCount = ringCount
        self.dotsPerRing = dotsPerRing
    }
    
    var body: some View {
        ZStack {
            ForEach(0..<ringCount, id: \.self) { ringIndex in
                ConcentricRing(
                    ringIndex: ringIndex,
                    totalRings: ringCount,
                    dotsPerRing: dotsPerRing,
                    size: size,
                    status: status,
                    dotScale: dotScale
                )
            }
        }
        .onAppear {
            withAnimation(
                Animation
                    .easeInOut(duration: 3.0)
                    .repeatForever(autoreverses: true)
            ) {
                dotScale = 1.0 + status.breathingIntensity
            }
        }
    }
}

struct ConcentricRing: View {
    let ringIndex: Int
    let totalRings: Int
    let dotsPerRing: Int
    let size: CGFloat
    let status: GlucoseStatus
    let dotScale: CGFloat
    
    private var ringRadius: CGFloat {
        // Original concentric circle layout - rings from 25% to 48% of circle size
        let minRadius = size * 0.25
        let maxRadius = size * 0.48
        let step = (maxRadius - minRadius) / CGFloat(totalRings - 1)
        return minRadius + step * CGFloat(ringIndex)
    }
    
    private var dotSize: CGFloat {
        // Dots get smaller as they go outward
        let baseDotSize = size * 0.035
        let reduction = CGFloat(ringIndex) * 0.1
        return baseDotSize * (1.0 - reduction)
    }
    
    private var ringOpacity: Double {
        // Inner rings are more opaque
        let baseOpacity = 1.0
        let reduction = Double(ringIndex) * 0.12
        return baseOpacity - reduction
    }
    
    var body: some View {
        ZStack {
            ForEach(0..<dotsPerRing, id: \.self) { dotIndex in
                let angle = (2 * .pi / Double(dotsPerRing)) * Double(dotIndex)
                let x = ringRadius * cos(angle)
                let y = ringRadius * sin(angle)
                
                Circle()
                    .fill(status.primaryColor.opacity(ringOpacity))
                    .frame(width: dotSize * dotScale, height: dotSize * dotScale)
                    .shadow(color: status.primaryColor.opacity(0.5), radius: 2, x: 0, y: 0)
                    .offset(x: x, y: y)
            }
        }
    }
}

// MARK: - Center Value Display

struct CenterValueDisplay: View {
    let value: Int
    let trend: GlucoseTrend
    let status: GlucoseStatus
    let timestamp: Date
    
    @Environment(\.colorScheme) var colorScheme
    
    private var timeAgoText: String {
        let seconds = Int(-timestamp.timeIntervalSinceNow)
        if seconds < 60 {
            return "Just now"
        } else if seconds < 3600 {
            let minutes = seconds / 60
            return "\(minutes) min ago"
        } else {
            let hours = seconds / 3600
            return "\(hours) hr ago"
        }
    }
    
    var body: some View {
        VStack(spacing: 0) {
            // Main value - Compact size to fit within innermost ring
            Text("\(value)")
                .font(.system(size: 44, weight: .bold, design: .rounded))
                .foregroundColor(colorScheme == .dark ? .white : DesignSystem.Colors.gray80)
            
            // Unit - Tight to value
            Text("mg/dL")
                .font(.system(size: 13, weight: .medium))
                .foregroundColor(colorScheme == .dark ? .white.opacity(0.7) : DesignSystem.Colors.gray60)
                .offset(y: -4)
            
            // Trend indicator - Very compact
            HStack(spacing: 3) {
                Image(systemName: trend.icon)
                    .font(.system(size: 11, weight: .semibold))
                    .foregroundColor(status.primaryColor)
                
                Text(trend.text)
                    .font(.system(size: 11, weight: .medium))
                    .foregroundColor(status.primaryColor)
            }
            .offset(y: -4)
        }
    }
}

// MARK: - Status Badge

struct GlucoseStatusBadge: View {
    let status: GlucoseStatus
    let timestamp: Date
    
    @Environment(\.colorScheme) var colorScheme
    
    private var timeAgoText: String {
        let seconds = Int(-timestamp.timeIntervalSinceNow)
        if seconds < 60 {
            return "Just now"
        } else if seconds < 3600 {
            let minutes = seconds / 60
            return "\(minutes) min ago"
        } else {
            let hours = seconds / 3600
            return "\(hours) hr ago"
        }
    }
    
    var body: some View {
        HStack(spacing: 16) {
            // Status indicator
            HStack(spacing: 6) {
                Circle()
                    .fill(status.primaryColor)
                    .frame(width: 8, height: 8)
                
                Text(status.statusText)
                    .font(.system(size: 14, weight: .medium))
                    .foregroundColor(colorScheme == .dark ? .white.opacity(0.8) : DesignSystem.Colors.gray80)
            }
            
            // Timestamp
            HStack(spacing: 4) {
                Image(systemName: "clock")
                    .font(.system(size: 12))
                    .foregroundColor(colorScheme == .dark ? .white.opacity(0.5) : DesignSystem.Colors.gray60)
                
                Text(timeAgoText)
                    .font(.system(size: 12, weight: .regular))
                    .foregroundColor(colorScheme == .dark ? .white.opacity(0.5) : DesignSystem.Colors.gray60)
            }
        }
    }
}

// MARK: - Rate of Change Display

struct RateOfChangeDisplay: View {
    let changeValue: Int
    let timeMinutes: Int
    
    @Environment(\.colorScheme) var colorScheme
    
    var body: some View {
        let isPositive = changeValue >= 0
        let color = isPositive ? Color(red: 1.0, green: 0.58, blue: 0.0) : Color(red: 0.20, green: 0.78, blue: 0.35)
        
        HStack(spacing: 4) {
            Text(isPositive ? "+\(changeValue)" : "\(changeValue)")
                .font(.system(size: 14, weight: .semibold))
                .foregroundColor(color)
            
            Text("mg/dL in last \(timeMinutes) min")
                .font(.system(size: 14, weight: .regular))
                .foregroundColor(colorScheme == .dark ? .white.opacity(0.6) : DesignSystem.Colors.gray60)
        }
    }
}

// MARK: - Glass Card Background

struct GlassCardBackground: View {
    @Environment(\.colorScheme) var colorScheme
    
    var body: some View {
        RoundedRectangle(cornerRadius: 28)
            .fill(
                colorScheme == .dark
                    ? Color.white.opacity(0.05)
                    : Color.white.opacity(0.8)
            )
            .background(
                RoundedRectangle(cornerRadius: 28)
                    .fill(
                        colorScheme == .dark
                            ? Color(red: 0.1, green: 0.1, blue: 0.12)
                            : Color.white
                    )
            )
            .overlay(
                RoundedRectangle(cornerRadius: 28)
                    .stroke(
                        LinearGradient(
                            colors: [
                                colorScheme == .dark
                                    ? Color.white.opacity(0.15)
                                    : Color.black.opacity(0.08),
                                colorScheme == .dark
                                    ? Color.white.opacity(0.05)
                                    : Color.black.opacity(0.02)
                            ],
                            startPoint: .topLeading,
                            endPoint: .bottomTrailing
                        ),
                        lineWidth: 1
                    )
            )
            .shadow(
                color: colorScheme == .dark
                    ? Color.black.opacity(0.4)
                    : Color.black.opacity(0.08),
                radius: 20,
                x: 0,
                y: 10
            )
    }
}

// MARK: - Main Glucose Aurora Hero Card

struct GlucoseAuroraHeroCard: View {
    let glucoseValue: Int
    let trend: GlucoseTrend
    let timestamp: Date
    let changeValue: Int
    let changeTimeMinutes: Int
    
    @Environment(\.colorScheme) var colorScheme
    @State private var isBreathing = false
    
    private var status: GlucoseStatus {
        GlucoseStatus(value: glucoseValue)
    }
    
    private let circleSize: CGFloat = 240
    
    var body: some View {
        VStack(spacing: 16) {
            // Aurora Circle Section
            ZStack {
                // Layer 1: Aurora Glow (behind everything) - Original SwiftUI gradient
                AuroraGlowLayer(status: status, size: circleSize, glucoseValue: glucoseValue, useMetalShader: false)
                
                // Layer 2: Floating Particles
                AuroraParticleSystemView(
                    status: status,
                    trend: trend,
                    circleRadius: circleSize / 2
                )
                .frame(width: circleSize * 1.4, height: circleSize * 1.4)
                
                // Layer 3: Concentric Dots
                ConcentricDotsLayer(
                    status: status,
                    size: circleSize,
                    ringCount: 6,
                    dotsPerRing: 28
                )
                .scaleEffect(isBreathing ? 1.0 + status.breathingIntensity : 1.0)
                
                // Layer 4: Center Value Display
                CenterValueDisplay(
                    value: glucoseValue,
                    trend: trend,
                    status: status,
                    timestamp: timestamp
                )
            }
            .frame(height: circleSize * 1.2)
            
            // Status Badge
            GlucoseStatusBadge(status: status, timestamp: timestamp)
            
            // Rate of Change
            RateOfChangeDisplay(
                changeValue: changeValue,
                timeMinutes: changeTimeMinutes
            )
        }
        .padding(.vertical, 24)
        .padding(.horizontal, 20)
        .background(GlassCardBackground())
        .onAppear {
            withAnimation(
                Animation
                    .easeInOut(duration: 3.0)
                    .repeatForever(autoreverses: true)
            ) {
                isBreathing = true
            }
        }
    }
}

// MARK: - Compact Glucose Card (For Home Screen)

struct CompactGlucoseAuroraCard: View {
    let glucoseValue: Int
    let trend: GlucoseTrend
    let timestamp: Date
    
    @Environment(\.colorScheme) var colorScheme
    
    private var status: GlucoseStatus {
        GlucoseStatus(value: glucoseValue)
    }
    
    private let circleSize: CGFloat = 160
    
    var body: some View {
        HStack(spacing: 20) {
            // Mini Aurora Circle
            ZStack {
                // Glow
                Circle()
                    .fill(
                        RadialGradient(
                            colors: [
                                status.glowColor.opacity(0.4),
                                status.glowColor.opacity(0.1),
                                Color.clear
                            ],
                            center: .center,
                            startRadius: circleSize * 0.2,
                            endRadius: circleSize * 0.6
                        )
                    )
                    .frame(width: circleSize, height: circleSize)
                    .blur(radius: 10)
                
                // Dots (fewer rings for compact version)
                ConcentricDotsLayer(
                    status: status,
                    size: circleSize,
                    ringCount: 4,
                    dotsPerRing: 20
                )
                
                // Center value - Compact and centered
                VStack(spacing: 0) {
                    Text("\(glucoseValue)")
                        .font(.system(size: 30, weight: .bold, design: .rounded))
                        .foregroundColor(colorScheme == .dark ? .white : DesignSystem.Colors.gray80)
                    
                    Text("mg/dL")
                        .font(.system(size: 11, weight: .medium))
                        .foregroundColor(colorScheme == .dark ? .white.opacity(0.6) : DesignSystem.Colors.gray60)
                        .offset(y: -2)
                }
            }
            .frame(width: circleSize, height: circleSize)
            
            // Info Section
            VStack(alignment: .leading, spacing: 12) {
                // Status
                HStack(spacing: 6) {
                    Circle()
                        .fill(status.primaryColor)
                        .frame(width: 10, height: 10)
                    
                    Text(status.statusText)
                        .font(.system(size: 16, weight: .semibold))
                        .foregroundColor(colorScheme == .dark ? .white : DesignSystem.Colors.gray80)
                }
                
                // Trend
                HStack(spacing: 4) {
                    Image(systemName: trend.icon)
                        .font(.system(size: 14, weight: .semibold))
                        .foregroundColor(status.primaryColor)
                    
                    Text(trend.text)
                        .font(.system(size: 14, weight: .medium))
                        .foregroundColor(colorScheme == .dark ? .white.opacity(0.7) : DesignSystem.Colors.gray60)
                }
                
                // Timestamp
                HStack(spacing: 4) {
                    Image(systemName: "clock")
                        .font(.system(size: 12))
                    
                    Text(timeAgoText)
                        .font(.system(size: 12, weight: .regular))
                }
                .foregroundColor(colorScheme == .dark ? .white.opacity(0.5) : DesignSystem.Colors.gray40)
            }
            
            Spacer()
            
            Image(systemName: "chevron.right")
                .font(.system(size: 16, weight: .medium))
                .foregroundColor(colorScheme == .dark ? .white.opacity(0.4) : DesignSystem.Colors.gray40)
        }
        .padding(20)
        .background(GlassCardBackground())
    }
    
    private var timeAgoText: String {
        let seconds = Int(-timestamp.timeIntervalSinceNow)
        if seconds < 60 {
            return "Just now"
        } else if seconds < 3600 {
            let minutes = seconds / 60
            return "\(minutes) min ago"
        } else {
            let hours = seconds / 3600
            return "\(hours) hr ago"
        }
    }
}

// MARK: - Preview

#Preview("Aurora Hero Card - Optimal") {
    ScrollView {
        VStack(spacing: 20) {
            GlucoseAuroraHeroCard(
                glucoseValue: 95,
                trend: .stable,
                timestamp: Date().addingTimeInterval(-120),
                changeValue: 5,
                changeTimeMinutes: 30
            )
            .padding(.horizontal, 16)
        }
        .padding(.vertical, 20)
    }
    .background(Color(red: 0.05, green: 0.05, blue: 0.07))
}

#Preview("Aurora Hero Card - High") {
    ScrollView {
        VStack(spacing: 20) {
            GlucoseAuroraHeroCard(
                glucoseValue: 198,
                trend: .rising,
                timestamp: Date().addingTimeInterval(-300),
                changeValue: 28,
                changeTimeMinutes: 30
            )
            .padding(.horizontal, 16)
        }
        .padding(.vertical, 20)
    }
    .background(Color(red: 0.05, green: 0.05, blue: 0.07))
}

#Preview("Aurora Hero Card - Low") {
    ScrollView {
        VStack(spacing: 20) {
            GlucoseAuroraHeroCard(
                glucoseValue: 58,
                trend: .fallingFast,
                timestamp: Date().addingTimeInterval(-60),
                changeValue: -22,
                changeTimeMinutes: 15
            )
            .padding(.horizontal, 16)
        }
        .padding(.vertical, 20)
    }
    .background(Color(red: 0.05, green: 0.05, blue: 0.07))
}

#Preview("Compact Card") {
    ScrollView {
        VStack(spacing: 20) {
            CompactGlucoseAuroraCard(
                glucoseValue: 142,
                trend: .rising,
                timestamp: Date().addingTimeInterval(-180)
            )
            .padding(.horizontal, 16)
        }
        .padding(.vertical, 20)
    }
    .background(Color(red: 0.05, green: 0.05, blue: 0.07))
}

#Preview("Light Mode") {
    ScrollView {
        VStack(spacing: 20) {
            GlucoseAuroraHeroCard(
                glucoseValue: 112,
                trend: .stable,
                timestamp: Date().addingTimeInterval(-240),
                changeValue: 3,
                changeTimeMinutes: 30
            )
            .padding(.horizontal, 16)
            
            CompactGlucoseAuroraCard(
                glucoseValue: 142,
                trend: .rising,
                timestamp: Date().addingTimeInterval(-180)
            )
            .padding(.horizontal, 16)
        }
        .padding(.vertical, 20)
    }
    .background(Color(red: 0.96, green: 0.96, blue: 0.98))
    .preferredColorScheme(.light)
}

