//
//  PremiumWaterGlass.swift
//  diabete- care
//
//  Ultra-Premium Realistic Water Glass Visualization
//
//  Features:
//  - Realistic tapered glass shape with proper curvature
//  - GPU-accelerated water rendering with realistic physics
//  - Sound effects for water pouring using AVFoundation
//  - Particle system for bubbles and splash effects
//  - Glass reflections, caustics, and depth effects
//  - Haptic feedback synchronized with animations
//

import SwiftUI
import AVFoundation
import UIKit
import Combine

// MARK: - ═══════════════════════════════════════════════════════════════
// MARK: SOUND MANAGER FOR WATER EFFECTS
// MARK: ═══════════════════════════════════════════════════════════════

@MainActor
final class WaterSoundManager: ObservableObject {
    static let shared = WaterSoundManager()

    private var audioEngine: AVAudioEngine?
    private var playerNode: AVAudioPlayerNode?
    private var audioFormat: AVAudioFormat?

    private init() {
        setupAudioEngine()
    }

    private func setupAudioEngine() {
        do {
            try AVAudioSession.sharedInstance().setCategory(.ambient, mode: .default, options: [.mixWithOthers])
            try AVAudioSession.sharedInstance().setActive(true)
        } catch {
            print("Audio session setup error: \(error)")
            return
        }

        audioEngine = AVAudioEngine()
        playerNode = AVAudioPlayerNode()

        guard let engine = audioEngine, let player = playerNode else { return }

        // Create a mono format that matches what we'll use for buffers
        guard let format = AVAudioFormat(standardFormatWithSampleRate: 44100, channels: 1) else {
            print("Failed to create audio format")
            return
        }
        self.audioFormat = format

        engine.attach(player)
        engine.connect(player, to: engine.mainMixerNode, format: format)

        do {
            try engine.start()
        } catch {
            print("Audio engine start error: \(error)")
        }
    }

    func playPourSound(duration: TimeInterval = 1.5, intensity: Float = 0.7) {
        guard let buffer = createPourSoundBuffer(duration: duration, intensity: intensity) else { return }
        playerNode?.scheduleBuffer(buffer, at: nil, options: [], completionHandler: nil)
        playerNode?.play()
    }

    private func createPourSoundBuffer(duration: TimeInterval, intensity: Float) -> AVAudioPCMBuffer? {
        guard let format = audioFormat else { return nil }

        let sampleRate = format.sampleRate
        let frameCount = Int(sampleRate * duration)

        guard let buffer = AVAudioPCMBuffer(pcmFormat: format, frameCapacity: AVAudioFrameCount(frameCount)),
              let floatData = buffer.floatChannelData?[0] else { return nil }

        buffer.frameLength = AVAudioFrameCount(frameCount)

        for i in 0..<frameCount {
            let t = Double(i) / sampleRate
            let progress = t / duration

            let envelope = Float(sin(progress * .pi)) * intensity
            let noise = Float.random(in: -1...1) * 0.3
            let lowFreq = Float(sin(t * 80 * 2 * .pi) * 0.15 * (1 - progress))
            let highFreq = Float(sin(t * 2000 * 2 * .pi)) * Float.random(in: 0...0.08)

            floatData[i] = envelope * (noise + lowFreq + highFreq)
        }

        return buffer
    }

    func playBubbleSound() {
        guard let buffer = createBubbleSoundBuffer() else { return }
        playerNode?.scheduleBuffer(buffer, at: nil, options: [], completionHandler: nil)
        playerNode?.play()
    }

    private func createBubbleSoundBuffer() -> AVAudioPCMBuffer? {
        guard let format = audioFormat else { return nil }

        let sampleRate = format.sampleRate
        let duration: Double = 0.15
        let frameCount = Int(sampleRate * duration)

        guard let buffer = AVAudioPCMBuffer(pcmFormat: format, frameCapacity: AVAudioFrameCount(frameCount)),
              let floatData = buffer.floatChannelData?[0] else { return nil }

        buffer.frameLength = AVAudioFrameCount(frameCount)

        let baseFreq = Double.random(in: 800...1500)

        for i in 0..<frameCount {
            let t = Double(i) / sampleRate
            let progress = t / duration
            let envelope = Float(pow(1 - progress, 3) * 0.4)
            let freq = baseFreq * (1 + progress * 2)
            let sample = Float(sin(t * freq * 2 * .pi))

            floatData[i] = envelope * sample
        }

        return buffer
    }

    func playSplashSound(intensity: Float = 0.5) {
        guard let buffer = createSplashSoundBuffer(intensity: intensity) else { return }
        playerNode?.scheduleBuffer(buffer, at: nil, options: [], completionHandler: nil)
        playerNode?.play()
    }

    private func createSplashSoundBuffer(intensity: Float) -> AVAudioPCMBuffer? {
        guard let format = audioFormat else { return nil }

        let sampleRate = format.sampleRate
        let duration: Double = 0.3
        let frameCount = Int(sampleRate * duration)

        guard let buffer = AVAudioPCMBuffer(pcmFormat: format, frameCapacity: AVAudioFrameCount(frameCount)),
              let floatData = buffer.floatChannelData?[0] else { return nil }

        buffer.frameLength = AVAudioFrameCount(frameCount)

        for i in 0..<frameCount {
            let t = Double(i) / sampleRate
            let progress = t / duration
            let envelope = Float(pow(1 - progress, 2)) * intensity
            let noise = Float.random(in: -1...1)
            let filter = Float(sin(t * 1000 * 2 * .pi) * 0.3)

            floatData[i] = envelope * (noise * 0.5 + filter)
        }

        return buffer
    }

    func playGlassTouch() {
        guard let buffer = createGlassTouchBuffer() else { return }
        playerNode?.scheduleBuffer(buffer, at: nil, options: [], completionHandler: nil)
        playerNode?.play()
    }

    private func createGlassTouchBuffer() -> AVAudioPCMBuffer? {
        guard let format = audioFormat else { return nil }

        let sampleRate = format.sampleRate
        let duration: Double = 0.2
        let frameCount = Int(sampleRate * duration)

        guard let buffer = AVAudioPCMBuffer(pcmFormat: format, frameCapacity: AVAudioFrameCount(frameCount)),
              let floatData = buffer.floatChannelData?[0] else { return nil }

        buffer.frameLength = AVAudioFrameCount(frameCount)

        for i in 0..<frameCount {
            let t = Double(i) / sampleRate
            let progress = t / duration
            let envelope = Float(pow(1 - progress, 1.5) * 0.3)
            let fundamental = Float(sin(t * 2400 * 2 * .pi))
            let harmonic2 = Float(sin(t * 4800 * 2 * .pi)) * 0.3

            floatData[i] = envelope * (fundamental + harmonic2)
        }

        return buffer
    }
}

// MARK: - ═══════════════════════════════════════════════════════════════
// MARK: REALISTIC GLASS SHAPE PATH
// MARK: ═══════════════════════════════════════════════════════════════

struct RealisticGlassShape: Shape {
    // Glass parameters for realistic tumbler shape
    let topRadiusRatio: CGFloat = 0.42  // Top opening
    let bottomRadiusRatio: CGFloat = 0.32  // Base (narrower)
    let glassThickness: CGFloat = 4  // Wall thickness

    func path(in rect: CGRect) -> Path {
        var path = Path()

        let centerX = rect.midX
        let topRadius = rect.width * topRadiusRatio
        let bottomRadius = rect.width * bottomRadiusRatio
        let glassHeight = rect.height * 0.88
        let topY = rect.height * 0.06
        let bottomY = topY + glassHeight

        // Outer glass path (the visible glass)
        // Start from top left of glass rim
        let rimThickness: CGFloat = 3

        // Top rim - slight outward lip
        path.move(to: CGPoint(x: centerX - topRadius - rimThickness, y: topY))

        // Left rim curve
        path.addQuadCurve(
            to: CGPoint(x: centerX - topRadius, y: topY + 8),
            control: CGPoint(x: centerX - topRadius - rimThickness, y: topY + 4)
        )

        // Left side - subtle curve inward then outward (realistic glass)
        let controlOffset: CGFloat = 8
        path.addCurve(
            to: CGPoint(x: centerX - bottomRadius, y: bottomY - 15),
            control1: CGPoint(x: centerX - topRadius + controlOffset, y: topY + glassHeight * 0.3),
            control2: CGPoint(x: centerX - bottomRadius - controlOffset, y: bottomY - glassHeight * 0.3)
        )

        // Bottom curve
        path.addQuadCurve(
            to: CGPoint(x: centerX + bottomRadius, y: bottomY - 15),
            control: CGPoint(x: centerX, y: bottomY + 8)
        )

        // Right side
        path.addCurve(
            to: CGPoint(x: centerX + topRadius, y: topY + 8),
            control1: CGPoint(x: centerX + bottomRadius + controlOffset, y: bottomY - glassHeight * 0.3),
            control2: CGPoint(x: centerX + topRadius - controlOffset, y: topY + glassHeight * 0.3)
        )

        // Right rim curve
        path.addQuadCurve(
            to: CGPoint(x: centerX + topRadius + rimThickness, y: topY),
            control: CGPoint(x: centerX + topRadius + rimThickness, y: topY + 4)
        )

        // Top rim connection
        path.addLine(to: CGPoint(x: centerX - topRadius - rimThickness, y: topY))

        path.closeSubpath()

        return path
    }
}

// Inner glass path for water containment
struct GlassInteriorShape: Shape {
    func path(in rect: CGRect) -> Path {
        var path = Path()

        let centerX = rect.midX
        let topRadius = rect.width * 0.38
        let bottomRadius = rect.width * 0.28
        let glassHeight = rect.height * 0.82
        let topY = rect.height * 0.12
        let bottomY = topY + glassHeight

        path.move(to: CGPoint(x: centerX - topRadius, y: topY))

        // Left side
        let controlOffset: CGFloat = 6
        path.addCurve(
            to: CGPoint(x: centerX - bottomRadius, y: bottomY - 10),
            control1: CGPoint(x: centerX - topRadius + controlOffset, y: topY + glassHeight * 0.3),
            control2: CGPoint(x: centerX - bottomRadius - controlOffset, y: bottomY - glassHeight * 0.3)
        )

        // Bottom
        path.addQuadCurve(
            to: CGPoint(x: centerX + bottomRadius, y: bottomY - 10),
            control: CGPoint(x: centerX, y: bottomY + 4)
        )

        // Right side
        path.addCurve(
            to: CGPoint(x: centerX + topRadius, y: topY),
            control1: CGPoint(x: centerX + bottomRadius + controlOffset, y: bottomY - glassHeight * 0.3),
            control2: CGPoint(x: centerX + topRadius - controlOffset, y: topY + glassHeight * 0.3)
        )

        path.closeSubpath()

        return path
    }
}

// MARK: - ═══════════════════════════════════════════════════════════════
// MARK: WATER PARTICLE SYSTEM
// MARK: ═══════════════════════════════════════════════════════════════

struct WaterParticle: Identifiable {
    let id = UUID()
    var position: CGPoint
    var velocity: CGPoint
    var size: CGFloat
    var opacity: CGFloat
    var life: CGFloat  // 0 to 1
    var type: ParticleType

    enum ParticleType {
        case bubble
        case droplet
        case splash
    }
}

@MainActor
class WaterParticleSystem: ObservableObject {
    @Published var particles: [WaterParticle] = []

    private var timer: Timer?
    private var lastUpdate: CFTimeInterval = CACurrentMediaTime()

    func startSimulation() {
        timer = Timer.scheduledTimer(withTimeInterval: 1.0/60.0, repeats: true) { [weak self] _ in
            Task { @MainActor [weak self] in
                self?.update()
            }
        }
    }

    func stopSimulation() {
        timer?.invalidate()
        timer = nil
    }

    private func update() {
        let currentTime = CACurrentMediaTime()
        let deltaTime = currentTime - lastUpdate
        lastUpdate = currentTime

        guard deltaTime > 0 && deltaTime < 0.1 else { return }
        updateParticles(deltaTime: deltaTime)
    }

    private func updateParticles(deltaTime: CFTimeInterval) {
        particles = particles.compactMap { particle in
            var p = particle

            // Update position based on velocity
            p.position.x += p.velocity.x * CGFloat(deltaTime)
            p.position.y += p.velocity.y * CGFloat(deltaTime)

            // Apply gravity for droplets and splash
            if p.type != .bubble {
                p.velocity.y += 200 * CGFloat(deltaTime)  // Gravity
            } else {
                // Bubbles float up
                p.velocity.y -= 30 * CGFloat(deltaTime)
                // Slight wobble
                p.velocity.x = sin(p.life * 20) * 10
            }

            // Update life
            p.life -= CGFloat(deltaTime) * (p.type == .bubble ? 0.5 : 2.0)

            // Fade based on life
            p.opacity = min(1.0, p.life * 2)

            // Remove dead particles
            if p.life <= 0 || p.opacity <= 0 {
                return nil
            }

            return p
        }
    }

    func addBubble(at position: CGPoint) {
        let bubble = WaterParticle(
            position: position,
            velocity: CGPoint(x: CGFloat.random(in: -5...5), y: CGFloat.random(in: -20...0)),
            size: CGFloat.random(in: 2...6),
            opacity: 0.6,
            life: CGFloat.random(in: 0.5...1.5),
            type: .bubble
        )
        particles.append(bubble)
    }

    func addSplash(at position: CGPoint, count: Int = 8) {
        for _ in 0..<count {
            let angle = CGFloat.random(in: -.pi...(-0.1))
            let speed = CGFloat.random(in: 50...150)
            let splash = WaterParticle(
                position: position,
                velocity: CGPoint(
                    x: cos(angle) * speed * (Bool.random() ? 1 : -1),
                    y: sin(angle) * speed
                ),
                size: CGFloat.random(in: 2...4),
                opacity: 0.8,
                life: CGFloat.random(in: 0.3...0.6),
                type: .splash
            )
            particles.append(splash)
        }
    }

    func addPourDroplets(at position: CGPoint, count: Int = 3) {
        for _ in 0..<count {
            let droplet = WaterParticle(
                position: CGPoint(
                    x: position.x + CGFloat.random(in: -5...5),
                    y: position.y
                ),
                velocity: CGPoint(
                    x: CGFloat.random(in: -20...20),
                    y: CGFloat.random(in: 100...200)
                ),
                size: CGFloat.random(in: 1...3),
                opacity: 0.7,
                life: CGFloat.random(in: 0.2...0.5),
                type: .droplet
            )
            particles.append(droplet)
        }
    }
}

// MARK: - ═══════════════════════════════════════════════════════════════
// MARK: PREMIUM WATER GLASS VIEW
// MARK: ═══════════════════════════════════════════════════════════════

struct PremiumWaterGlassView: View {
    let progress: CGFloat
    let isAnimating: Bool
    @Binding var shouldPour: Bool

    @Environment(\.colorScheme) var colorScheme

    @State private var wavePhase: CGFloat = 0
    @State private var wavePhase2: CGFloat = 0
    @State private var displayProgress: CGFloat = 0
    @State private var pourProgress: CGFloat = 0
    @State private var isPouringSound: Bool = false
    @State private var surfaceDisturbance: CGFloat = 0

    @StateObject private var particleSystem = WaterParticleSystem()
    @ObservedObject private var soundManager = WaterSoundManager.shared

    // Premium water colors
    private let waterColorTop = Color(red: 0.35, green: 0.75, blue: 1.0)
    private let waterColorMid = Color(red: 0.2, green: 0.6, blue: 0.95)
    private let waterColorBottom = Color(red: 0.15, green: 0.45, blue: 0.85)

    // Glass colors
    private let glassColor = Color(white: 1.0)
    private let glassEdge = Color(red: 0.9, green: 0.95, blue: 1.0)

    var body: some View {
        GeometryReader { geometry in
            let size = geometry.size

            ZStack {
                // Background shadow for depth
                glassShadow(size: size)

                // Glass body with reflections
                glassBody(size: size)

                // Water content
                waterContent(size: size)
                    .clipShape(GlassInteriorShape())

                // Water surface caustics
                waterCaustics(size: size)
                    .clipShape(GlassInteriorShape())

                // Particles (bubbles, splash)
                particlesView(size: size)

                // Pour stream
                if shouldPour && pourProgress > 0 {
                    pourStream(size: size)
                }

                // Glass highlights and reflections
                glassHighlights(size: size)

                // Glass rim shine
                glassRimShine(size: size)

                // Percentage overlay
                percentageOverlay(size: size)
            }
        }
        .onAppear {
            displayProgress = progress
            particleSystem.startSimulation()
            startWaveAnimation()
        }
        .onDisappear {
            particleSystem.stopSimulation()
        }
        .onChange(of: progress) { oldValue, newValue in
            if newValue > oldValue {
                triggerPourAnimation(from: oldValue, to: newValue)
            } else {
                withAnimation(.easeOut(duration: 0.5)) {
                    displayProgress = newValue
                }
            }
        }
        .onChange(of: shouldPour) { _, newValue in
            if newValue {
                triggerManualPour()
            }
        }
        .onTapGesture {
            // Glass touch feedback
            WaterSoundManager.shared.playGlassTouch()
            HapticManager.triggerLightImpact()

            // Add surface ripple
            withAnimation(.easeOut(duration: 0.3)) {
                surfaceDisturbance = 1.0
            }
            withAnimation(.easeOut(duration: 0.8).delay(0.1)) {
                surfaceDisturbance = 0
            }

            // Add bubbles
            if displayProgress > 0.1 {
                for _ in 0..<3 {
                    DispatchQueue.main.asyncAfter(deadline: .now() + Double.random(in: 0...0.3)) {
                        WaterSoundManager.shared.playBubbleSound()
                    }
                }
            }
        }
    }

    // MARK: - Wave Animation

    private func startWaveAnimation() {
        // Primary wave
        withAnimation(.linear(duration: 3.0).repeatForever(autoreverses: false)) {
            wavePhase = 1.0
        }
        // Secondary wave (different speed for realism)
        withAnimation(.linear(duration: 4.5).repeatForever(autoreverses: false)) {
            wavePhase2 = 1.0
        }
    }

    // MARK: - Pour Animations

    private func triggerPourAnimation(from oldProgress: CGFloat, to newProgress: CGFloat) {
        // Play pour sound
        let pourDuration = 1.5
        WaterSoundManager.shared.playPourSound(duration: pourDuration, intensity: 0.6)

        // Haptic feedback
        PremiumHaptics.shared.waterDrop()

        // Pour stream animation
        pourProgress = 0
        withAnimation(.easeIn(duration: 0.2)) {
            shouldPour = true
            pourProgress = 1.0
        }

        // Water level rise
        withAnimation(.easeInOut(duration: pourDuration)) {
            displayProgress = newProgress
            surfaceDisturbance = 1.0
        }

        // Add splash particles at water surface
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.3) {
            WaterSoundManager.shared.playSplashSound(intensity: 0.4)
        }

        // End pour
        DispatchQueue.main.asyncAfter(deadline: .now() + pourDuration) {
            withAnimation(.easeOut(duration: 0.3)) {
                pourProgress = 0
                shouldPour = false
            }
            withAnimation(.easeOut(duration: 1.0)) {
                surfaceDisturbance = 0
            }
        }
    }

    private func triggerManualPour() {
        let pourDuration = 1.2
        WaterSoundManager.shared.playPourSound(duration: pourDuration, intensity: 0.7)
        PremiumHaptics.shared.waterDrop()

        pourProgress = 0
        withAnimation(.easeIn(duration: 0.15)) {
            pourProgress = 1.0
        }

        withAnimation(.easeOut(duration: 0.5)) {
            surfaceDisturbance = 1.0
        }

        // Splash sound
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.2) {
            WaterSoundManager.shared.playSplashSound(intensity: 0.5)
        }

        DispatchQueue.main.asyncAfter(deadline: .now() + pourDuration) {
            withAnimation(.easeOut(duration: 0.3)) {
                pourProgress = 0
                shouldPour = false
            }
            withAnimation(.easeOut(duration: 0.8)) {
                surfaceDisturbance = 0
            }
        }
    }

    // MARK: - Glass Components

    private func glassShadow(size: CGSize) -> some View {
        RealisticGlassShape()
            .fill(Color.black.opacity(0.1))
            .blur(radius: 8)
            .offset(x: 3, y: 6)
    }

    private func glassBody(size: CGSize) -> some View {
        ZStack {
            // Glass fill with subtle gradient
            RealisticGlassShape()
                .fill(
                    LinearGradient(
                        colors: [
                            glassEdge.opacity(0.15),
                            glassColor.opacity(0.08),
                            glassColor.opacity(0.05),
                            glassEdge.opacity(0.12)
                        ],
                        startPoint: .leading,
                        endPoint: .trailing
                    )
                )

            // Glass edge outline
            RealisticGlassShape()
                .stroke(
                    LinearGradient(
                        colors: [
                            Color.white.opacity(0.6),
                            Color.white.opacity(0.2),
                            Color.white.opacity(0.3)
                        ],
                        startPoint: .topLeading,
                        endPoint: .bottomTrailing
                    ),
                    lineWidth: 1.5
                )
        }
    }

    private func waterContent(size: CGSize) -> some View {
        Canvas { context, canvasSize in
            guard displayProgress > 0.01 else { return }

            let waterTop = canvasSize.height * 0.12 + canvasSize.height * 0.82 * (1 - displayProgress)

            // Create water path with animated waves
            var waterPath = Path()

            let leftX = canvasSize.width * 0.12
            let rightX = canvasSize.width * 0.88
            let bottomY = canvasSize.height * 0.92

            // Start from bottom left
            waterPath.move(to: CGPoint(x: leftX, y: bottomY))

            // Left edge up to water surface
            waterPath.addLine(to: CGPoint(x: leftX + 2, y: waterTop))

            // Animated water surface with multiple wave frequencies
            let wavePoints = 40
            let baseAmplitude: CGFloat = 3 + surfaceDisturbance * 8

            for i in 0...wavePoints {
                let xProgress = CGFloat(i) / CGFloat(wavePoints)
                let x = leftX + 2 + (rightX - leftX - 4) * xProgress

                // Multiple wave layers for realistic water
                let angle1 = Double(xProgress) * .pi * 3 + Double(wavePhase) * .pi * 2
                let wave1 = CGFloat(Darwin.sin(angle1)) * baseAmplitude

                let angle2 = Double(xProgress) * .pi * 5 + Double(wavePhase2) * .pi * 2
                let wave2 = CGFloat(Darwin.sin(angle2)) * (baseAmplitude * 0.4)

                let angle3 = Double(xProgress) * .pi * 7 + Double(wavePhase) * .pi * 4
                let wave3 = CGFloat(Darwin.sin(angle3)) * (baseAmplitude * 0.2)

                // Disturbance ripples (when pouring)
                let angle4 = Double(xProgress) * .pi * 10 + Double(wavePhase) * .pi * 6
                let disturbance = CGFloat(Darwin.sin(angle4)) * (surfaceDisturbance * 5)

                let y = waterTop + wave1 + wave2 + wave3 + disturbance

                waterPath.addLine(to: CGPoint(x: x, y: y))
            }

            // Right edge down
            waterPath.addLine(to: CGPoint(x: rightX - 2, y: bottomY))

            // Bottom
            waterPath.addLine(to: CGPoint(x: leftX, y: bottomY))
            waterPath.closeSubpath()

            // Multi-layer water gradient for depth
            let waterGradient = Gradient(colors: [
                waterColorTop.opacity(0.95),
                waterColorMid.opacity(0.9),
                waterColorBottom.opacity(0.85)
            ])

            context.fill(
                waterPath,
                with: .linearGradient(
                    waterGradient,
                    startPoint: CGPoint(x: canvasSize.width / 2, y: waterTop),
                    endPoint: CGPoint(x: canvasSize.width / 2, y: bottomY)
                )
            )

            // Surface highlight line
            var highlightPath = Path()
            highlightPath.move(to: CGPoint(x: leftX + 15, y: waterTop + 2))
            for i in 0...20 {
                let xProgress = CGFloat(i) / 20
                let x = leftX + 15 + (rightX - leftX - 40) * xProgress * 0.6
                let hlAngle = Double(xProgress) * .pi * 3 + Double(wavePhase) * .pi * 2
                let wave = CGFloat(Darwin.sin(hlAngle)) * baseAmplitude * 0.8
                highlightPath.addLine(to: CGPoint(x: x, y: waterTop + 2 + wave))
            }

            context.stroke(
                highlightPath,
                with: .color(Color.white.opacity(0.5)),
                style: StrokeStyle(lineWidth: 2.5, lineCap: .round)
            )
        }
    }

    private func waterCaustics(size: CGSize) -> some View {
        Canvas { context, canvasSize in
            guard displayProgress > 0.1 else { return }

            // Caustic light patterns at bottom of glass
            let causticY = canvasSize.height * 0.85
            let centerX = canvasSize.width / 2

            for i in 0..<5 {
                let offset = CGFloat(i - 2) * 15
                let phaseAngle = Double(wavePhase) * .pi * 2 + Double(i) * 0.5
                let sinPhase = CGFloat(Darwin.sin(phaseAngle))
                let x = centerX + offset + sinPhase * 8

                var causticPath = Path()
                causticPath.move(to: CGPoint(x: x - 5, y: causticY))
                causticPath.addQuadCurve(
                    to: CGPoint(x: x + 5, y: causticY),
                    control: CGPoint(x: x, y: causticY - 10 - sinPhase * 5)
                )

                context.stroke(
                    causticPath,
                    with: .color(Color.white.opacity(0.15 + Double(sinPhase) * 0.1)),
                    style: StrokeStyle(lineWidth: 2, lineCap: .round)
                )
            }
        }
    }

    private func particlesView(size: CGSize) -> some View {
        ForEach(particleSystem.particles) { particle in
            Circle()
                .fill(
                    RadialGradient(
                        colors: [
                            Color.white.opacity(particle.opacity * 0.8),
                            Color.white.opacity(particle.opacity * 0.3),
                            Color.clear
                        ],
                        center: particle.type == .bubble ? .topLeading : .center,
                        startRadius: 0,
                        endRadius: particle.size
                    )
                )
                .frame(width: particle.size * 2, height: particle.size * 2)
                .position(particle.position)
        }
    }

    private func pourStream(size: CGSize) -> some View {
        Canvas { context, canvasSize in
            let centerX = canvasSize.width / 2
            let streamTop: CGFloat = -10
            let waterTop = canvasSize.height * 0.12 + canvasSize.height * 0.82 * (1 - displayProgress)

            // Main pour stream
            var streamPath = Path()
            let streamWidth: CGFloat = 8

            // Animated wobble
            let wobbleAngle = Double(wavePhase) * .pi * 6
            let wobble = CGFloat(Darwin.sin(wobbleAngle)) * 3

            streamPath.move(to: CGPoint(x: centerX - streamWidth/2 + wobble, y: streamTop))

            // Stream narrows as it falls
            let segments = 20
            for i in 0...segments {
                let progress = CGFloat(i) / CGFloat(segments)
                let y = streamTop + (waterTop - streamTop) * progress
                let narrowing = 1 - progress * 0.3
                let sideAngle = Double(progress) * .pi * 4 + Double(wavePhase) * .pi * 8
                let sideWobble = CGFloat(Darwin.sin(sideAngle)) * (2 + progress * 3)

                let leftX = centerX - (streamWidth/2) * narrowing + sideWobble + wobble

                streamPath.addLine(to: CGPoint(x: leftX, y: y))
            }

            // Return on right side
            for i in (0...segments).reversed() {
                let progress = CGFloat(i) / CGFloat(segments)
                let y = streamTop + (waterTop - streamTop) * progress
                let narrowing = 1 - progress * 0.3
                let sideAngle2 = Double(progress) * .pi * 4 + Double(wavePhase) * .pi * 8 + .pi
                let sideWobble = CGFloat(Darwin.sin(sideAngle2)) * (2 + progress * 3)

                let rightX = centerX + (streamWidth/2) * narrowing + sideWobble + wobble

                streamPath.addLine(to: CGPoint(x: rightX, y: y))
            }

            streamPath.closeSubpath()

            // Stream gradient
            context.fill(
                streamPath,
                with: .linearGradient(
                    Gradient(colors: [
                        waterColorTop.opacity(0.9 * Double(pourProgress)),
                        waterColorMid.opacity(0.7 * Double(pourProgress))
                    ]),
                    startPoint: CGPoint(x: centerX, y: streamTop),
                    endPoint: CGPoint(x: centerX, y: waterTop)
                )
            )

            // Stream highlight
            var highlightPath = Path()
            highlightPath.move(to: CGPoint(x: centerX - 2 + wobble, y: streamTop + 5))
            highlightPath.addLine(to: CGPoint(x: centerX - 1 + wobble, y: waterTop - 10))

            context.stroke(
                highlightPath,
                with: .color(Color.white.opacity(0.4 * Double(pourProgress))),
                style: StrokeStyle(lineWidth: 1.5, lineCap: .round)
            )
        }
        .opacity(Double(pourProgress))
    }

    private func glassHighlights(size: CGSize) -> some View {
        ZStack {
            // Left edge highlight
            Path { path in
                let leftX = size.width * 0.15
                path.move(to: CGPoint(x: leftX, y: size.height * 0.15))
                path.addLine(to: CGPoint(x: leftX + 2, y: size.height * 0.85))
            }
            .stroke(
                LinearGradient(
                    colors: [
                        Color.white.opacity(0.0),
                        Color.white.opacity(0.5),
                        Color.white.opacity(0.3),
                        Color.white.opacity(0.0)
                    ],
                    startPoint: .top,
                    endPoint: .bottom
                ),
                style: StrokeStyle(lineWidth: 3, lineCap: .round)
            )

            // Secondary left highlight
            Path { path in
                let leftX = size.width * 0.22
                path.move(to: CGPoint(x: leftX, y: size.height * 0.25))
                path.addLine(to: CGPoint(x: leftX + 1, y: size.height * 0.65))
            }
            .stroke(
                Color.white.opacity(0.2),
                style: StrokeStyle(lineWidth: 1.5, lineCap: .round)
            )

            // Right subtle reflection
            Path { path in
                let rightX = size.width * 0.82
                path.move(to: CGPoint(x: rightX, y: size.height * 0.3))
                path.addLine(to: CGPoint(x: rightX - 1, y: size.height * 0.7))
            }
            .stroke(
                Color.white.opacity(0.15),
                style: StrokeStyle(lineWidth: 2, lineCap: .round)
            )
        }
    }

    private func glassRimShine(size: CGSize) -> some View {
        Ellipse()
            .trim(from: 0.1, to: 0.4)
            .stroke(
                LinearGradient(
                    colors: [
                        Color.white.opacity(0.0),
                        Color.white.opacity(0.7),
                        Color.white.opacity(0.0)
                    ],
                    startPoint: .leading,
                    endPoint: .trailing
                ),
                style: StrokeStyle(lineWidth: 2, lineCap: .round)
            )
            .frame(width: size.width * 0.75, height: 8)
            .position(x: size.width / 2, y: size.height * 0.08)
    }

    private func percentageOverlay(size: CGSize) -> some View {
        VStack(spacing: 2) {
            Text("\(Int(displayProgress * 100))")
                .font(.system(size: 28, weight: .bold, design: .rounded))
                .foregroundColor(.white)
            Text("%")
                .font(.system(size: 12, weight: .semibold))
                .foregroundColor(.white.opacity(0.8))
        }
        .shadow(color: waterColorBottom.opacity(0.5), radius: 4, y: 2)
        .position(x: size.width / 2, y: size.height * 0.55)
        .opacity(displayProgress > 0.2 ? 1 : 0)
    }
}

// MARK: - ═══════════════════════════════════════════════════════════════
// MARK: PREVIEW
// MARK: ═══════════════════════════════════════════════════════════════

#Preview("Premium Water Glass") {
    ZStack {
        Color(red: 0.95, green: 0.95, blue: 0.97)
            .ignoresSafeArea()

        VStack(spacing: 30) {
            Text("Premium Water Glass")
                .font(.title2.bold())

            PremiumWaterGlassView(
                progress: 0.65,
                isAnimating: true,
                shouldPour: .constant(false)
            )
            .frame(width: 140, height: 180)

            Text("Tap the glass!")
                .font(.caption)
                .foregroundColor(.gray)
        }
    }
}
