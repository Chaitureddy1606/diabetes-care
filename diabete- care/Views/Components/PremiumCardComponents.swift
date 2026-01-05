//
//  PremiumCardComponents.swift
//  diabete- care
//
//  Shared Premium Card Components - Aurora Style
//  Reusable components for premium home screen cards:
//  - PremiumCardBackground (Glassmorphism with gradient border)
//  - AnimatedProgressRing (Canvas-based with tick marks & glow)
//  - GlowingButton (Pulsing glow animation)
//  - ParticleEmitter (Timer-based particle animation)
//  - BreathingModifier (Scale/opacity pulsing)
//  - GlowModifier (Radial glow effect)
//

import SwiftUI

// MARK: - ═══════════════════════════════════════════════════════════════
// MARK: PREMIUM CARD BACKGROUND
// MARK: ═══════════════════════════════════════════════════════════════

struct PremiumCardBackground: View {
    let accentColor: Color
    var cornerRadius: CGFloat = 24
    var showGradientBorder: Bool = true
    var glowIntensity: Double = 0.3
    
    @Environment(\.colorScheme) var colorScheme
    @State private var glowAnimation: Bool = false
    
    var body: some View {
        ZStack {
            // Base card fill
            RoundedRectangle(cornerRadius: cornerRadius)
                .fill(
                    colorScheme == .dark
                        ? Color(red: 0.08, green: 0.08, blue: 0.10)
                        : Color.white
                )
            
            // Subtle gradient overlay for glass effect
            RoundedRectangle(cornerRadius: cornerRadius)
                .fill(
                    LinearGradient(
                        colors: [
                            accentColor.opacity(colorScheme == .dark ? 0.08 : 0.04),
                            Color.clear,
                            accentColor.opacity(colorScheme == .dark ? 0.04 : 0.02)
                        ],
                        startPoint: .topLeading,
                        endPoint: .bottomTrailing
                    )
                )
            
            // Gradient border
            if showGradientBorder {
                RoundedRectangle(cornerRadius: cornerRadius)
                    .stroke(
                        LinearGradient(
                            colors: [
                                colorScheme == .dark
                                    ? Color.white.opacity(0.15)
                                    : accentColor.opacity(0.2),
                                colorScheme == .dark
                                    ? accentColor.opacity(0.3)
                                    : accentColor.opacity(0.1),
                                colorScheme == .dark
                                    ? Color.white.opacity(0.05)
                                    : Color.clear
                            ],
                            startPoint: .topLeading,
                            endPoint: .bottomTrailing
                        ),
                        lineWidth: colorScheme == .dark ? 1 : 0.5
                    )
            }
        }
        .shadow(
            color: colorScheme == .dark
                ? accentColor.opacity(glowAnimation ? glowIntensity * 0.4 : glowIntensity * 0.2)
                : Color.black.opacity(0.08),
            radius: colorScheme == .dark ? 20 : 12,
            x: 0,
            y: colorScheme == .dark ? 0 : 4
        )
        .shadow(
            color: colorScheme == .dark
                ? Color.black.opacity(0.4)
                : Color.clear,
            radius: 10,
            x: 0,
            y: 5
        )
        .onAppear {
            withAnimation(
                .easeInOut(duration: 2.5)
                .repeatForever(autoreverses: true)
            ) {
                glowAnimation = true
            }
        }
    }
}

// MARK: - ═══════════════════════════════════════════════════════════════
// MARK: ANIMATED PROGRESS RING WITH CANVAS
// MARK: ═══════════════════════════════════════════════════════════════

struct AnimatedProgressRing: View {
    let progress: Double
    let accentColor: Color
    var size: CGFloat = 120
    var lineWidth: CGFloat = 10
    var tickCount: Int = 60
    var showGlow: Bool = true
    var showTicks: Bool = true
    
    @State private var animatedProgress: Double = 0
    @State private var glowIntensity: Double = 0.4
    @Environment(\.colorScheme) var colorScheme
    
    var body: some View {
        ZStack {
            glowLayer
            canvasLayer
        }
        .onAppear {
            withAnimation(.easeOut(duration: 1.0)) {
                animatedProgress = progress
            }
            withAnimation(
                .easeInOut(duration: 2.5)
                .repeatForever(autoreverses: true)
            ) {
                glowIntensity = 0.6
            }
        }
        .onChange(of: progress) { _, newValue in
            withAnimation(.easeOut(duration: 0.5)) {
                animatedProgress = newValue
            }
        }
    }
    
    @ViewBuilder
    private var glowLayer: some View {
        if showGlow {
            Circle()
                .fill(
                    RadialGradient(
                        colors: [
                            accentColor.opacity(glowIntensity * 0.6),
                            accentColor.opacity(glowIntensity * 0.2),
                            Color.clear
                        ],
                        center: .center,
                        startRadius: size * 0.2,
                        endRadius: size * 0.6
                    )
                )
                .frame(width: size * 1.3, height: size * 1.3)
                .blur(radius: 15)
        }
    }
    
    private var canvasLayer: some View {
        Canvas { context, canvasSize in
            let center = CGPoint(x: canvasSize.width / 2, y: canvasSize.height / 2)
            let radius = min(canvasSize.width, canvasSize.height) / 2 - lineWidth
            
            drawTicks(context: context, center: center, radius: radius)
            drawBackgroundRing(context: context, center: center, radius: radius)
            drawProgressRing(context: context, center: center, radius: radius, canvasSize: canvasSize)
        }
        .frame(width: size, height: size)
    }
    
    private func drawTicks(context: GraphicsContext, center: CGPoint, radius: CGFloat) {
        guard showTicks else { return }
        
        for i in 0..<tickCount {
            let angle: Double = (Double(i) / Double(tickCount)) * 2 * .pi - .pi / 2
            let tickLength: CGFloat = i % 5 == 0 ? 8 : 4
            let innerRadius: CGFloat = radius - tickLength
            
            let cosAngle = Foundation.cos(angle)
            let sinAngle = Foundation.sin(angle)
            
            let startPoint = CGPoint(
                x: center.x + cosAngle * innerRadius,
                y: center.y + sinAngle * innerRadius
            )
            let endPoint = CGPoint(
                x: center.x + cosAngle * radius,
                y: center.y + sinAngle * radius
            )
            
            var tickPath = Path()
            tickPath.move(to: startPoint)
            tickPath.addLine(to: endPoint)
            
            let tickProgress = Double(i) / Double(tickCount)
            let isActive = tickProgress <= animatedProgress
            let tickColor: Color = isActive
                ? accentColor.opacity(0.8)
                : (colorScheme == .dark ? Color.white.opacity(0.15) : Color.gray.opacity(0.2))
            
            let tickWidth: CGFloat = i % 5 == 0 ? 2 : 1
            context.stroke(
                tickPath,
                with: .color(tickColor),
                style: StrokeStyle(lineWidth: tickWidth, lineCap: .round)
            )
        }
    }
    
    private func drawBackgroundRing(context: GraphicsContext, center: CGPoint, radius: CGFloat) {
        let bgRingPath = Path { path in
            path.addArc(
                center: center,
                radius: radius - lineWidth / 2,
                startAngle: .degrees(0),
                endAngle: .degrees(360),
                clockwise: false
            )
        }
        let bgColor: Color = colorScheme == .dark ? Color.white.opacity(0.1) : Color.gray.opacity(0.15)
        context.stroke(
            bgRingPath,
            with: .color(bgColor),
            style: StrokeStyle(lineWidth: lineWidth, lineCap: .round)
        )
    }
    
    private func drawProgressRing(context: GraphicsContext, center: CGPoint, radius: CGFloat, canvasSize: CGSize) {
        guard animatedProgress > 0 else { return }
        
        let progressPath = Path { path in
            path.addArc(
                center: center,
                radius: radius - lineWidth / 2,
                startAngle: .degrees(-90),
                endAngle: .degrees(-90 + 360 * animatedProgress),
                clockwise: false
            )
        }
        
        let gradient = Gradient(colors: [accentColor, accentColor.opacity(0.8)])
        
        context.stroke(
            progressPath,
            with: .linearGradient(
                gradient,
                startPoint: CGPoint(x: 0, y: 0),
                endPoint: CGPoint(x: canvasSize.width, y: canvasSize.height)
            ),
            style: StrokeStyle(lineWidth: lineWidth, lineCap: .round)
        )
        
        // End cap glow
        let endAngle: Double = -90 + 360 * animatedProgress
        let angleRadians: Double = endAngle * .pi / 180
        let ringRadius: CGFloat = radius - lineWidth / 2
        let endX: CGFloat = center.x + Foundation.cos(angleRadians) * ringRadius
        let endY: CGFloat = center.y + Foundation.sin(angleRadians) * ringRadius
        
        let glowRect = CGRect(
            x: endX - lineWidth / 2,
            y: endY - lineWidth / 2,
            width: lineWidth,
            height: lineWidth
        )
        context.fill(
            Path(ellipseIn: glowRect),
            with: .color(accentColor)
        )
    }
}

// MARK: - ═══════════════════════════════════════════════════════════════
// MARK: GLOWING BUTTON
// MARK: ═══════════════════════════════════════════════════════════════

struct GlowingButton: View {
    let title: String
    let icon: String
    let color: Color
    let action: () -> Void
    var style: ButtonStyle = .filled
    
    enum ButtonStyle {
        case filled
        case outlined
        case ghost
    }
    
    @State private var isGlowing: Bool = false
    @State private var isPressed: Bool = false
    @Environment(\.colorScheme) var colorScheme
    
    var body: some View {
        Button(action: {
            let impact = UIImpactFeedbackGenerator(style: .light)
            impact.impactOccurred()
            action()
        }) {
            HStack(spacing: 8) {
                Image(systemName: icon)
                    .font(.system(size: 14, weight: .semibold))
                
                Text(title)
                    .font(.system(size: 14, weight: .semibold))
            }
            .foregroundColor(foregroundColor)
            .padding(.horizontal, 20)
            .padding(.vertical, 12)
            .background(buttonBackground)
            .clipShape(Capsule())
            .shadow(
                color: color.opacity(isGlowing ? 0.4 : 0.2),
                radius: isGlowing ? 12 : 6,
                x: 0,
                y: isGlowing ? 4 : 2
            )
        }
        .buttonStyle(.plain)
        .scaleEffect(isPressed ? 0.96 : 1.0)
        .onAppear {
            withAnimation(
                .easeInOut(duration: 1.5)
                .repeatForever(autoreverses: true)
            ) {
                isGlowing = true
            }
        }
    }
    
    private var foregroundColor: Color {
        switch style {
        case .filled:
            return .white
        case .outlined, .ghost:
            return color
        }
    }
    
    @ViewBuilder
    private var buttonBackground: some View {
        switch style {
        case .filled:
            LinearGradient(
                colors: [color, color.opacity(0.85)],
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            )
        case .outlined:
            Capsule()
                .stroke(color, lineWidth: 1.5)
                .background(color.opacity(0.1))
        case .ghost:
            color.opacity(0.15)
        }
    }
}

// MARK: - ═══════════════════════════════════════════════════════════════
// MARK: PARTICLE EMITTER
// MARK: ═══════════════════════════════════════════════════════════════

struct Particle: Identifiable {
    let id = UUID()
    var position: CGPoint
    var size: CGFloat
    var opacity: Double
    var angle: Double
    var speed: Double
}

struct ParticleEmitter: View {
    let color: Color
    var particleCount: Int = 20
    var spread: CGFloat = 100
    var baseSize: CGFloat = 4
    var animationSpeed: Double = 0.05
    var orbitRadius: CGFloat = 60
    
    @State private var particles: [Particle] = []
    @State private var timer: Timer?
    
    var body: some View {
        GeometryReader { geometry in
            let center = CGPoint(x: geometry.size.width / 2, y: geometry.size.height / 2)
            
            ZStack {
                ForEach(particles) { particle in
                    Circle()
                        .fill(
                            RadialGradient(
                                colors: [
                                    color.opacity(particle.opacity),
                                    color.opacity(particle.opacity * 0.3)
                                ],
                                center: .center,
                                startRadius: 0,
                                endRadius: particle.size
                            )
                        )
                        .frame(width: particle.size, height: particle.size)
                        .position(particle.position)
                        .blur(radius: particle.size * 0.2)
                }
            }
            .onAppear {
                initializeParticles(center: center)
                startAnimation(center: center)
            }
            .onDisappear {
                timer?.invalidate()
            }
        }
    }
    
    private func initializeParticles(center: CGPoint) {
        particles = (0..<particleCount).map { _ in
            let angle = Double.random(in: 0..<360) * .pi / 180
            let distance = CGFloat.random(in: orbitRadius * 0.8...orbitRadius * 1.2)
            
            return Particle(
                position: CGPoint(
                    x: center.x + cos(angle) * distance,
                    y: center.y + sin(angle) * distance
                ),
                size: CGFloat.random(in: baseSize * 0.5...baseSize * 1.5),
                opacity: Double.random(in: 0.3...0.7),
                angle: angle,
                speed: Double.random(in: 0.005...0.015)
            )
        }
    }
    
    private func startAnimation(center: CGPoint) {
        timer = Timer.scheduledTimer(withTimeInterval: animationSpeed, repeats: true) { _ in
            updateParticles(center: center)
        }
    }
    
    private func updateParticles(center: CGPoint) {
        for i in particles.indices {
            var particle = particles[i]
            
            // Orbit around center
            particle.angle += particle.speed
            
            let distance = sqrt(
                pow(particle.position.x - center.x, 2) +
                pow(particle.position.y - center.y, 2)
            )
            
            particle.position = CGPoint(
                x: center.x + Foundation.cos(particle.angle) * distance,
                y: center.y + Foundation.sin(particle.angle) * distance
            )
            
            // Subtle opacity pulsing
            particle.opacity = max(0.2, min(0.8, particle.opacity + Double.random(in: -0.02...0.02)))
            
            particles[i] = particle
        }
    }
}

// MARK: - ═══════════════════════════════════════════════════════════════
// MARK: ORBITING PILLS (For Medication Card)
// MARK: ═══════════════════════════════════════════════════════════════

struct OrbitingPill: Identifiable {
    let id = UUID()
    var angle: Double
    var orbitRadius: CGFloat
    var size: CGFloat
    var color: Color
    var speed: Double
}

struct OrbitingPillsView: View {
    let pillCount: Int
    let orbitRadius: CGFloat
    let accentColor: Color
    
    @State private var pills: [OrbitingPill] = []
    @State private var timer: Timer?
    
    var body: some View {
        GeometryReader { geometry in
            let center = CGPoint(x: geometry.size.width / 2, y: geometry.size.height / 2)
            
            ZStack {
                ForEach(pills) { pill in
                    Capsule()
                        .fill(
                            LinearGradient(
                                colors: [pill.color, pill.color.opacity(0.6)],
                                startPoint: .top,
                                endPoint: .bottom
                            )
                        )
                        .frame(width: pill.size, height: pill.size * 0.5)
                        .shadow(color: pill.color.opacity(0.5), radius: 4, x: 0, y: 2)
                        .position(
                            x: center.x + cos(pill.angle) * pill.orbitRadius,
                            y: center.y + sin(pill.angle) * pill.orbitRadius
                        )
                        .rotationEffect(.radians(pill.angle + .pi / 2))
                }
            }
            .onAppear {
                initializePills()
                startAnimation()
            }
            .onDisappear {
                timer?.invalidate()
            }
        }
    }
    
    private func initializePills() {
        pills = (0..<pillCount).map { i in
            let angle = (Double(i) / Double(pillCount)) * 2 * .pi
            return OrbitingPill(
                angle: angle,
                orbitRadius: orbitRadius + CGFloat.random(in: -5...5),
                size: CGFloat.random(in: 10...14),
                color: accentColor.opacity(Double.random(in: 0.6...1.0)),
                speed: Double.random(in: 0.008...0.012)
            )
        }
    }
    
    private func startAnimation() {
        timer = Timer.scheduledTimer(withTimeInterval: 0.05, repeats: true) { _ in
            for i in pills.indices {
                pills[i].angle += pills[i].speed
            }
        }
    }
}

// MARK: - ═══════════════════════════════════════════════════════════════
// MARK: BREATHING MODIFIER
// MARK: ═══════════════════════════════════════════════════════════════

struct BreathingModifier: ViewModifier {
    let intensity: Double
    let duration: Double
    
    @State private var isBreathing: Bool = false
    
    func body(content: Content) -> some View {
        content
            .scaleEffect(isBreathing ? 1.0 + intensity : 1.0)
            .opacity(isBreathing ? 1.0 : 0.95)
            .onAppear {
                withAnimation(
                    .easeInOut(duration: duration)
                    .repeatForever(autoreverses: true)
                ) {
                    isBreathing = true
                }
            }
    }
}

extension View {
    func breathing(intensity: Double = 0.02, duration: Double = 2.5) -> some View {
        modifier(BreathingModifier(intensity: intensity, duration: duration))
    }
}

// MARK: - ═══════════════════════════════════════════════════════════════
// MARK: GLOW MODIFIER
// MARK: ═══════════════════════════════════════════════════════════════

struct GlowModifier: ViewModifier {
    let color: Color
    let radius: CGFloat
    let animated: Bool
    
    @State private var glowIntensity: Double = 0.5
    
    func body(content: Content) -> some View {
        content
            .shadow(color: color.opacity(glowIntensity), radius: radius, x: 0, y: 0)
            .shadow(color: color.opacity(glowIntensity * 0.5), radius: radius * 2, x: 0, y: 0)
            .onAppear {
                if animated {
                    withAnimation(
                        .easeInOut(duration: 2.0)
                        .repeatForever(autoreverses: true)
                    ) {
                        glowIntensity = 0.8
                    }
                }
            }
    }
}

extension View {
    func glow(color: Color, radius: CGFloat = 10, animated: Bool = true) -> some View {
        modifier(GlowModifier(color: color, radius: radius, animated: animated))
    }
}

// MARK: - ═══════════════════════════════════════════════════════════════
// MARK: SEMI-CIRCULAR GAUGE (For Ketone Card)
// MARK: ═══════════════════════════════════════════════════════════════

struct SemiCircularGauge: View {
    let value: Double
    let maxValue: Double
    let zones: [(range: ClosedRange<Double>, color: Color, label: String)]

    var size: CGFloat = 180
    var needleColor: Color = .white
    var showZoneLabels: Bool = true

    @State private var animatedValue: Double = 0
    @State private var needleAngle: Double = -90
    @Environment(\.colorScheme) var colorScheme

    private var normalizedValue: Double {
        min(max(value / maxValue, 0), 1)
    }

    var body: some View {
        ZStack {
            // Gauge arc with zones
            Canvas { context, canvasSize in
                let center = CGPoint(x: canvasSize.width / 2, y: canvasSize.height * 0.85)
                let radius = min(canvasSize.width, canvasSize.height) * 0.48
                let lineWidth: CGFloat = 22

                // Draw zone arcs
                var startAngle: Double = 180
                let totalAngle: Double = 180

                for (_, zone) in zones.enumerated() {
                    let zoneStart = zone.range.lowerBound / maxValue
                    let zoneEnd = zone.range.upperBound / maxValue
                    let zoneSweep = (zoneEnd - zoneStart) * totalAngle

                    let path = Path { p in
                        p.addArc(
                            center: center,
                            radius: radius,
                            startAngle: .degrees(startAngle),
                            endAngle: .degrees(startAngle + zoneSweep),
                            clockwise: false
                        )
                    }

                    context.stroke(
                        path,
                        with: .color(zone.color.opacity(0.8)),
                        style: StrokeStyle(lineWidth: lineWidth, lineCap: .butt)
                    )

                    startAngle += zoneSweep
                }

                // Draw tick marks
                let tickCount = 24
                for i in 0...tickCount {
                    let tickAngle = 180 + (Double(i) / Double(tickCount)) * 180
                    let tickRadians = tickAngle * .pi / 180
                    let innerRadius = radius - lineWidth / 2 - 4
                    let outerRadius = radius - lineWidth / 2 - (i % 6 == 0 ? 14 : 8)

                    var tickPath = Path()
                    tickPath.move(to: CGPoint(
                        x: center.x + cos(tickRadians) * innerRadius,
                        y: center.y + sin(tickRadians) * innerRadius
                    ))
                    tickPath.addLine(to: CGPoint(
                        x: center.x + cos(tickRadians) * outerRadius,
                        y: center.y + sin(tickRadians) * outerRadius
                    ))

                    context.stroke(
                        tickPath,
                        with: .color(colorScheme == .dark ? Color.white.opacity(0.4) : Color.gray.opacity(0.5)),
                        style: StrokeStyle(lineWidth: i % 6 == 0 ? 2 : 1, lineCap: .round)
                    )
                }
            }
            .frame(width: size, height: size * 0.6)

            // Zone labels (PLAN.md format: DANGER, HIGH, CAUTION, NORMAL)
            if showZoneLabels {
                zoneLabelsOverlay
            }

            // Needle
            VStack(spacing: 0) {
                ZStack {
                    // Needle shadow/glow
                    GaugeNeedleTriangle()
                        .fill(needleColor.opacity(0.3))
                        .frame(width: 12, height: size * 0.28)
                        .blur(radius: 4)
                        .rotationEffect(.degrees(needleAngle))

                    // Needle
                    GaugeNeedleTriangle()
                        .fill(
                            LinearGradient(
                                colors: [needleColor, needleColor.opacity(0.8)],
                                startPoint: .top,
                                endPoint: .bottom
                            )
                        )
                        .frame(width: 8, height: size * 0.26)
                        .shadow(color: .black.opacity(0.3), radius: 2, x: 0, y: 1)
                        .rotationEffect(.degrees(needleAngle))

                    // Center cap
                    Circle()
                        .fill(
                            RadialGradient(
                                colors: [Color.white, Color.gray.opacity(0.8)],
                                center: .center,
                                startRadius: 0,
                                endRadius: 10
                            )
                        )
                        .frame(width: 18, height: 18)
                        .shadow(color: .black.opacity(0.2), radius: 2, x: 0, y: 1)
                }
                .offset(y: size * 0.22)
            }
        }
        .onAppear {
            withAnimation(.spring(response: 1.0, dampingFraction: 0.6)) {
                needleAngle = -90 + (normalizedValue * 180)
            }
        }
        .onChange(of: value) { _, _ in
            withAnimation(.spring(response: 0.8, dampingFraction: 0.7)) {
                needleAngle = -90 + (normalizedValue * 180)
            }
        }
    }

    // Zone labels positioned around the gauge arc
    private var zoneLabelsOverlay: some View {
        GeometryReader { geometry in
            let center = CGPoint(x: geometry.size.width / 2, y: geometry.size.height * 0.85)
            let labelRadius = min(geometry.size.width, geometry.size.height) * 0.7

            ForEach(Array(zones.enumerated()), id: \.offset) { index, zone in
                let zoneStart = zone.range.lowerBound / maxValue
                let zoneEnd = zone.range.upperBound / maxValue
                let zoneMidpoint = (zoneStart + zoneEnd) / 2
                let angle = 180 + zoneMidpoint * 180
                let radians = angle * .pi / 180

                Text(zone.label.uppercased())
                    .font(.system(size: 7, weight: .bold))
                    .foregroundColor(zone.color)
                    .fixedSize()
                    .position(
                        x: center.x + cos(radians) * labelRadius,
                        y: center.y + sin(radians) * labelRadius
                    )
            }
        }
        .frame(width: size, height: size * 0.6)
    }
}

struct GaugeNeedleTriangle: Shape {
    func path(in rect: CGRect) -> Path {
        var path = Path()
        path.move(to: CGPoint(x: rect.midX, y: rect.minY))
        path.addLine(to: CGPoint(x: rect.maxX, y: rect.maxY))
        path.addLine(to: CGPoint(x: rect.minX, y: rect.maxY))
        path.closeSubpath()
        return path
    }
}

// MARK: - ═══════════════════════════════════════════════════════════════
// MARK: ANIMATED TIMELINE (For Meal Card)
// MARK: ═══════════════════════════════════════════════════════════════

struct TimelineNode: Identifiable {
    let id = UUID()
    let time: String
    let label: String
    let status: NodeStatus
    let icon: String
    
    enum NodeStatus {
        case completed
        case current
        case upcoming
        case overdue
        
        var color: Color {
            switch self {
            case .completed: return DesignSystem.Colors.statusNormal
            case .current: return DesignSystem.Colors.statusFair
            case .upcoming: return DesignSystem.Colors.gray40
            case .overdue: return DesignSystem.Colors.statusBelow
            }
        }
    }
}

struct AnimatedTimeline: View {
    let nodes: [TimelineNode]
    let currentIndex: Int
    
    @State private var animatedProgress: CGFloat = 0
    @Environment(\.colorScheme) var colorScheme
    
    var body: some View {
        GeometryReader { geometry in
            let nodeSpacing = geometry.size.width / CGFloat(nodes.count)
            
            ZStack(alignment: .leading) {
                // Background line
                Rectangle()
                    .fill(colorScheme == .dark ? Color.white.opacity(0.15) : Color.gray.opacity(0.2))
                    .frame(height: 3)
                    .offset(y: -15)
                
                // Progress line
                Rectangle()
                    .fill(
                        LinearGradient(
                            colors: [
                                DesignSystem.Colors.statusNormal,
                                DesignSystem.Colors.statusFair
                            ],
                            startPoint: .leading,
                            endPoint: .trailing
                        )
                    )
                    .frame(width: animatedProgress, height: 3)
                    .offset(y: -15)
                
                // Nodes
                HStack(spacing: 0) {
                    ForEach(Array(nodes.enumerated()), id: \.element.id) { index, node in
                        VStack(spacing: 8) {
                            // Node circle
                            ZStack {
                                // Glow for current node
                                if node.status == .current {
                                    Circle()
                                        .fill(node.status.color.opacity(0.3))
                                        .frame(width: 24, height: 24)
                                        .blur(radius: 6)
                                }
                                
                                Circle()
                                    .fill(node.status == .upcoming ? Color.clear : node.status.color)
                                    .frame(width: 16, height: 16)
                                    .overlay(
                                        Circle()
                                            .stroke(node.status.color, lineWidth: 2)
                                    )
                                
                                if node.status == .completed {
                                    Image(systemName: "checkmark")
                                        .font(.system(size: 8, weight: .bold))
                                        .foregroundColor(.white)
                                }
                            }
                            .breathing(intensity: node.status == .current ? 0.1 : 0, duration: 1.5)
                            
                            // Time label
                            Text(node.time)
                                .font(.system(size: 10, weight: .medium))
                                .foregroundColor(node.status.color)
                            
                            // Icon/Label - use Image for SF Symbols
                            if !node.icon.isEmpty {
                                Image(systemName: node.icon)
                                    .font(.system(size: 14))
                                    .foregroundColor(node.status.color.opacity(0.8))
                            }
                            
                            Text(node.label)
                                .font(.system(size: 9, weight: .medium))
                                .foregroundColor(DesignSystem.Colors.gray60)
                                .lineLimit(1)
                        }
                        .frame(width: nodeSpacing)
                    }
                }
            }
            .onAppear {
                let progressWidth = CGFloat(currentIndex + 1) * nodeSpacing - nodeSpacing / 2
                withAnimation(.easeOut(duration: 1.0)) {
                    animatedProgress = progressWidth
                }
            }
        }
        .frame(height: 80)
    }
}

// MARK: - ═══════════════════════════════════════════════════════════════
// MARK: STREAK FLAME ANIMATION (For Foot Check Card)
// MARK: ═══════════════════════════════════════════════════════════════

struct StreakFlameView: View {
    let streakDays: Int
    
    @State private var flameScale: CGFloat = 1.0
    @State private var flameOpacity: Double = 1.0
    
    private var flameSize: CGFloat {
        switch streakDays {
        case 0: return 0
        case 1...6: return 24
        case 7...13: return 32
        case 14...29: return 40
        default: return 48
        }
    }
    
    private var flameColor: Color {
        switch streakDays {
        case 0: return .clear
        case 1...6: return DesignSystem.Colors.statusNormal
        case 7...13: return DesignSystem.Colors.statusFair
        case 14...29: return Color.orange
        default: return Color.red
        }
    }
    
    var body: some View {
        ZStack {
            if streakDays > 0 {
                // Glow
                Text("🔥")
                    .font(.system(size: flameSize * 1.2))
                    .blur(radius: 10)
                    .opacity(0.5)
                    .scaleEffect(flameScale)
                
                // Main flame
                Text("🔥")
                    .font(.system(size: flameSize))
                    .scaleEffect(flameScale)
                    .opacity(flameOpacity)
            }
        }
        .onAppear {
            if streakDays > 0 {
                withAnimation(
                    .easeInOut(duration: streakDays > 13 ? 0.5 : 1.0)
                    .repeatForever(autoreverses: true)
                ) {
                    flameScale = streakDays > 13 ? 1.15 : 1.08
                    flameOpacity = streakDays > 13 ? 0.9 : 1.0
                }
            }
        }
    }
}

// MARK: - ═══════════════════════════════════════════════════════════════
// MARK: ANIMATED BAR CHART (For Symptom Card)
// MARK: ═══════════════════════════════════════════════════════════════

struct AnimatedBarChart: View {
    let data: [(label: String, value: Double, color: Color)]
    let maxValue: Double
    
    @State private var animatedValues: [Double] = []
    @Environment(\.colorScheme) var colorScheme
    
    var body: some View {
        VStack(spacing: 12) {
            ForEach(Array(data.enumerated()), id: \.offset) { index, item in
                HStack(spacing: 12) {
                    Text(item.label)
                        .font(.system(size: 13, weight: .medium))
                        .foregroundColor(DesignSystem.Colors.gray80)
                        .frame(width: 70, alignment: .leading)
                    
                    GeometryReader { geometry in
                        ZStack(alignment: .leading) {
                            // Background
                            RoundedRectangle(cornerRadius: 4)
                                .fill(colorScheme == .dark ? Color.white.opacity(0.1) : Color.gray.opacity(0.15))
                            
                            // Animated bar
                            RoundedRectangle(cornerRadius: 4)
                                .fill(
                                    LinearGradient(
                                        colors: [item.color, item.color.opacity(0.7)],
                                        startPoint: .leading,
                                        endPoint: .trailing
                                    )
                                )
                                .frame(width: geometry.size.width * (animatedValues.indices.contains(index) ? animatedValues[index] / maxValue : 0))
                        }
                    }
                    .frame(height: 8)
                }
            }
        }
        .onAppear {
            animatedValues = Array(repeating: 0, count: data.count)
            
            for (index, item) in data.enumerated() {
                withAnimation(.easeOut(duration: 0.8).delay(Double(index) * 0.1)) {
                    if animatedValues.indices.contains(index) {
                        animatedValues[index] = item.value
                    }
                }
            }
        }
    }
}

// MARK: - ═══════════════════════════════════════════════════════════════
// MARK: WEEK CALENDAR VIEW (For Foot Check Card)
// MARK: ═══════════════════════════════════════════════════════════════

struct WeekCalendarView: View {
    let checkedDays: [Bool] // 7 days, starting from Monday
    
    @State private var animatedChecks: [Bool] = Array(repeating: false, count: 7)
    @Environment(\.colorScheme) var colorScheme
    
    private let dayLabels = ["M", "T", "W", "T", "F", "S", "S"]
    
    var body: some View {
        HStack(spacing: 8) {
            ForEach(0..<7, id: \.self) { index in
                VStack(spacing: 6) {
                    // Check circle
                    ZStack {
                        Circle()
                            .fill(
                                animatedChecks[index]
                                    ? DesignSystem.Colors.statusNormal
                                    : (colorScheme == .dark ? Color.white.opacity(0.1) : Color.gray.opacity(0.15))
                            )
                            .frame(width: 28, height: 28)
                        
                        if animatedChecks[index] {
                            Image(systemName: "checkmark")
                                .font(.system(size: 12, weight: .bold))
                                .foregroundColor(.white)
                        }
                    }
                    
                    // Day label
                    Text(dayLabels[index])
                        .font(.system(size: 10, weight: .medium))
                        .foregroundColor(
                            animatedChecks[index]
                                ? DesignSystem.Colors.statusNormal
                                : DesignSystem.Colors.gray60
                        )
                }
            }
        }
        .onAppear {
            for (index, checked) in checkedDays.enumerated() {
                withAnimation(.spring(response: 0.4, dampingFraction: 0.6).delay(Double(index) * 0.08)) {
                    animatedChecks[index] = checked
                }
            }
        }
    }
}

// MARK: - ═══════════════════════════════════════════════════════════════
// MARK: CORRELATION DOTS (For Symptom Card)
// MARK: ═══════════════════════════════════════════════════════════════

struct CorrelationDots: View {
    let count: Int
    let maxCount: Int
    let activeColor: Color
    
    @State private var animatedCount: Int = 0
    @Environment(\.colorScheme) var colorScheme
    
    var body: some View {
        HStack(spacing: 4) {
            ForEach(0..<maxCount, id: \.self) { index in
                Circle()
                    .fill(
                        index < animatedCount
                            ? activeColor
                            : (colorScheme == .dark ? Color.white.opacity(0.2) : Color.gray.opacity(0.25))
                    )
                    .frame(width: 8, height: 8)
                    .scaleEffect(index < animatedCount ? 1.0 : 0.8)
            }
        }
        .onAppear {
            for i in 0..<count {
                withAnimation(.spring(response: 0.3, dampingFraction: 0.6).delay(Double(i) * 0.1)) {
                    animatedCount = i + 1
                }
            }
        }
    }
}

// MARK: - ═══════════════════════════════════════════════════════════════
// MARK: PREVIEWS
// MARK: ═══════════════════════════════════════════════════════════════

#Preview("Premium Card Background") {
    VStack(spacing: 20) {
        Text("Premium Card")
            .foregroundColor(.white)
            .padding(40)
            .background(PremiumCardBackground(accentColor: DesignSystem.Colors.teal))
        
        Text("Premium Card")
            .foregroundColor(.black)
            .padding(40)
            .background(PremiumCardBackground(accentColor: DesignSystem.Colors.statusNormal))
    }
    .padding()
    .background(Color(red: 0.05, green: 0.05, blue: 0.07))
}

#Preview("Animated Progress Ring") {
    VStack(spacing: 30) {
        AnimatedProgressRing(
            progress: 0.75,
            accentColor: DesignSystem.Colors.statusNormal,
            size: 150
        )
        
        AnimatedProgressRing(
            progress: 0.5,
            accentColor: DesignSystem.Colors.statusFair,
            size: 120,
            showTicks: false
        )
    }
    .padding()
    .background(Color(red: 0.05, green: 0.05, blue: 0.07))
}

#Preview("Glowing Button") {
    VStack(spacing: 20) {
        GlowingButton(
            title: "Take Now",
            icon: "checkmark.circle.fill",
            color: DesignSystem.Colors.teal,
            action: {}
        )
        
        GlowingButton(
            title: "Log Symptom",
            icon: "plus.circle.fill",
            color: DesignSystem.Colors.purple,
            action: {},
            style: .outlined
        )
        
        GlowingButton(
            title: "Skip",
            icon: "xmark.circle",
            color: DesignSystem.Colors.gray60,
            action: {},
            style: .ghost
        )
    }
    .padding()
    .background(Color(red: 0.05, green: 0.05, blue: 0.07))
}

#Preview("Semi-Circular Gauge") {
    SemiCircularGauge(
        value: 0.8,
        maxValue: 4.0,
        zones: [
            (0...0.6, DesignSystem.Colors.statusNormal, "Normal"),
            (0.6...1.5, DesignSystem.Colors.statusFair, "Caution"),
            (1.5...3.0, DesignSystem.Colors.statusWarning, "High"),
            (3.0...4.0, DesignSystem.Colors.statusBelow, "Danger")
        ]
    )
    .frame(width: 200, height: 150)
    .padding()
    .background(Color(red: 0.05, green: 0.05, blue: 0.07))
}

#Preview("Week Calendar") {
    WeekCalendarView(checkedDays: [true, true, true, true, true, true, false])
        .padding()
        .background(Color(red: 0.05, green: 0.05, blue: 0.07))
}

#Preview("Streak Flame") {
    HStack(spacing: 30) {
        StreakFlameView(streakDays: 3)
        StreakFlameView(streakDays: 10)
        StreakFlameView(streakDays: 20)
        StreakFlameView(streakDays: 35)
    }
    .padding()
    .background(Color(red: 0.05, green: 0.05, blue: 0.07))
}

