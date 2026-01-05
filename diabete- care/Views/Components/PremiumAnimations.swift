//
//  PremiumAnimations.swift
//  diabete- care
//
//  Premium Animation Utilities using SpriteKit, SceneKit, and Core Haptics
//  For Bevel-level immersive UI/UX experience
//
//  Version 2.0 - Realistic Water Glass & Enhanced Particles
//

import SwiftUI
import SpriteKit
import SceneKit
import CoreHaptics
import QuartzCore
import UIKit

// MARK: - ═══════════════════════════════════════════════════════════════
// MARK: HAPTIC FEEDBACK MANAGER
// MARK: ═══════════════════════════════════════════════════════════════

/// Centralized haptic feedback system for premium tactile experience
class PremiumHaptics {
    static let shared = PremiumHaptics()

    private var engine: CHHapticEngine?
    private let impactLight = UIImpactFeedbackGenerator(style: .light)
    private let impactMedium = UIImpactFeedbackGenerator(style: .medium)
    private let impactHeavy = UIImpactFeedbackGenerator(style: .heavy)
    private let impactSoft = UIImpactFeedbackGenerator(style: .soft)
    private let impactRigid = UIImpactFeedbackGenerator(style: .rigid)
    private let selection = UISelectionFeedbackGenerator()
    private let notification = UINotificationFeedbackGenerator()

    private init() {
        prepareHaptics()
    }

    private func prepareHaptics() {
        // Prepare all generators
        impactLight.prepare()
        impactMedium.prepare()
        impactHeavy.prepare()
        impactSoft.prepare()
        impactRigid.prepare()
        selection.prepare()
        notification.prepare()

        guard CHHapticEngine.capabilitiesForHardware().supportsHaptics else { return }

        do {
            engine = try CHHapticEngine()
            try engine?.start()

            engine?.resetHandler = { [weak self] in
                do {
                    try self?.engine?.start()
                } catch {
                    print("Failed to restart haptic engine: \(error)")
                }
            }

            engine?.stoppedHandler = { reason in
                print("Haptic engine stopped: \(reason)")
            }
        } catch {
            print("Haptic engine creation error: \(error)")
        }
    }

    // MARK: - Simple Haptics

    func lightTap() {
        impactLight.impactOccurred()
    }

    func mediumTap() {
        impactMedium.impactOccurred()
    }

    func heavyTap() {
        impactHeavy.impactOccurred()
    }

    func softTap() {
        impactSoft.impactOccurred()
    }

    func rigidTap() {
        impactRigid.impactOccurred()
    }

    func selectionChanged() {
        selection.selectionChanged()
    }

    func success() {
        notification.notificationOccurred(.success)
    }

    func warning() {
        notification.notificationOccurred(.warning)
    }

    func error() {
        notification.notificationOccurred(.error)
    }

    // MARK: - Custom Haptic Patterns

    /// Water drop with ripple effect
    func waterDrop() {
        guard CHHapticEngine.capabilitiesForHardware().supportsHaptics,
              let engine = engine else {
            impactMedium.impactOccurred()
            return
        }

        var events: [CHHapticEvent] = []

        // Initial splash
        events.append(CHHapticEvent(
            eventType: .hapticTransient,
            parameters: [
                CHHapticEventParameter(parameterID: .hapticIntensity, value: 1.0),
                CHHapticEventParameter(parameterID: .hapticSharpness, value: 0.5)
            ],
            relativeTime: 0
        ))

        // Ripples
        for i in 1...4 {
            events.append(CHHapticEvent(
                eventType: .hapticTransient,
                parameters: [
                    CHHapticEventParameter(parameterID: .hapticIntensity, value: Float(0.6 - Double(i) * 0.12)),
                    CHHapticEventParameter(parameterID: .hapticSharpness, value: 0.2)
                ],
                relativeTime: Double(i) * 0.06
            ))
        }

        do {
            let pattern = try CHHapticPattern(events: events, parameters: [])
            let player = try engine.makePlayer(with: pattern)
            try player.start(atTime: 0)
        } catch {
            impactMedium.impactOccurred()
        }
    }

    /// Water flowing continuous haptic
    func waterFlow(duration: Double = 0.5) {
        guard CHHapticEngine.capabilitiesForHardware().supportsHaptics,
              let engine = engine else {
            impactSoft.impactOccurred()
            return
        }

        var events: [CHHapticEvent] = []

        // Continuous flowing sensation
        events.append(CHHapticEvent(
            eventType: .hapticContinuous,
            parameters: [
                CHHapticEventParameter(parameterID: .hapticIntensity, value: 0.4),
                CHHapticEventParameter(parameterID: .hapticSharpness, value: 0.1)
            ],
            relativeTime: 0,
            duration: duration
        ))

        // Add subtle bubbles
        let bubbleCount = Int(duration * 8)
        for i in 0..<bubbleCount {
            events.append(CHHapticEvent(
                eventType: .hapticTransient,
                parameters: [
                    CHHapticEventParameter(parameterID: .hapticIntensity, value: Float.random(in: 0.1...0.3)),
                    CHHapticEventParameter(parameterID: .hapticSharpness, value: 0.8)
                ],
                relativeTime: Double(i) * (duration / Double(bubbleCount))
            ))
        }

        do {
            let pattern = try CHHapticPattern(events: events, parameters: [])
            let player = try engine.makePlayer(with: pattern)
            try player.start(atTime: 0)
        } catch {
            impactSoft.impactOccurred()
        }
    }

    /// Insulin injection haptic
    func insulinInjection() {
        guard CHHapticEngine.capabilitiesForHardware().supportsHaptics,
              let engine = engine else {
            impactMedium.impactOccurred()
            return
        }

        var events: [CHHapticEvent] = []

        // Initial prick - sharp
        events.append(CHHapticEvent(
            eventType: .hapticTransient,
            parameters: [
                CHHapticEventParameter(parameterID: .hapticIntensity, value: 0.7),
                CHHapticEventParameter(parameterID: .hapticSharpness, value: 1.0)
            ],
            relativeTime: 0
        ))

        // Injection flow
        events.append(CHHapticEvent(
            eventType: .hapticContinuous,
            parameters: [
                CHHapticEventParameter(parameterID: .hapticIntensity, value: 0.35),
                CHHapticEventParameter(parameterID: .hapticSharpness, value: 0.15)
            ],
            relativeTime: 0.08,
            duration: 0.35
        ))

        // Completion click
        events.append(CHHapticEvent(
            eventType: .hapticTransient,
            parameters: [
                CHHapticEventParameter(parameterID: .hapticIntensity, value: 0.5),
                CHHapticEventParameter(parameterID: .hapticSharpness, value: 0.6)
            ],
            relativeTime: 0.45
        ))

        do {
            let pattern = try CHHapticPattern(events: events, parameters: [])
            let player = try engine.makePlayer(with: pattern)
            try player.start(atTime: 0)
        } catch {
            impactMedium.impactOccurred()
        }
    }

    /// Particle burst haptic
    func particleBurst() {
        guard CHHapticEngine.capabilitiesForHardware().supportsHaptics,
              let engine = engine else {
            impactLight.impactOccurred()
            return
        }

        var events: [CHHapticEvent] = []

        // Multiple rapid light taps for burst effect
        for i in 0..<5 {
            events.append(CHHapticEvent(
                eventType: .hapticTransient,
                parameters: [
                    CHHapticEventParameter(parameterID: .hapticIntensity, value: Float(0.5 - Double(i) * 0.08)),
                    CHHapticEventParameter(parameterID: .hapticSharpness, value: 0.9)
                ],
                relativeTime: Double(i) * 0.025
            ))
        }

        do {
            let pattern = try CHHapticPattern(events: events, parameters: [])
            let player = try engine.makePlayer(with: pattern)
            try player.start(atTime: 0)
        } catch {
            impactLight.impactOccurred()
        }
    }

    /// Heartbeat haptic for stress card
    func heartbeat() {
        guard CHHapticEngine.capabilitiesForHardware().supportsHaptics,
              let engine = engine else {
            impactHeavy.impactOccurred()
            return
        }

        var events: [CHHapticEvent] = []

        // Lub
        events.append(CHHapticEvent(
            eventType: .hapticTransient,
            parameters: [
                CHHapticEventParameter(parameterID: .hapticIntensity, value: 1.0),
                CHHapticEventParameter(parameterID: .hapticSharpness, value: 0.4)
            ],
            relativeTime: 0
        ))

        // Dub
        events.append(CHHapticEvent(
            eventType: .hapticTransient,
            parameters: [
                CHHapticEventParameter(parameterID: .hapticIntensity, value: 0.6),
                CHHapticEventParameter(parameterID: .hapticSharpness, value: 0.3)
            ],
            relativeTime: 0.12
        ))

        do {
            let pattern = try CHHapticPattern(events: events, parameters: [])
            let player = try engine.makePlayer(with: pattern)
            try player.start(atTime: 0)
        } catch {
            impactHeavy.impactOccurred()
        }
    }

    // MARK: - Card Interaction Haptics

    /// Light tap for card selection
    func cardSelected() {
        guard CHHapticEngine.capabilitiesForHardware().supportsHaptics,
              let engine = engine else {
            impactLight.impactOccurred()
            return
        }

        var events: [CHHapticEvent] = []

        // Quick, crisp tap
        events.append(CHHapticEvent(
            eventType: .hapticTransient,
            parameters: [
                CHHapticEventParameter(parameterID: .hapticIntensity, value: 0.6),
                CHHapticEventParameter(parameterID: .hapticSharpness, value: 0.8)
            ],
            relativeTime: 0
        ))

        do {
            let pattern = try CHHapticPattern(events: events, parameters: [])
            let player = try engine.makePlayer(with: pattern)
            try player.start(atTime: 0)
        } catch {
            impactLight.impactOccurred()
        }
    }

    /// Soft pulse for value changes
    func valueChanged(intensity: Float = 0.5) {
        guard CHHapticEngine.capabilitiesForHardware().supportsHaptics,
              let engine = engine else {
            impactSoft.impactOccurred()
            return
        }

        var events: [CHHapticEvent] = []

        // Soft pulsing sensation
        events.append(CHHapticEvent(
            eventType: .hapticContinuous,
            parameters: [
                CHHapticEventParameter(parameterID: .hapticIntensity, value: intensity * 0.5),
                CHHapticEventParameter(parameterID: .hapticSharpness, value: 0.2)
            ],
            relativeTime: 0,
            duration: 0.15
        ))

        events.append(CHHapticEvent(
            eventType: .hapticTransient,
            parameters: [
                CHHapticEventParameter(parameterID: .hapticIntensity, value: intensity),
                CHHapticEventParameter(parameterID: .hapticSharpness, value: 0.4)
            ],
            relativeTime: 0.08
        ))

        do {
            let pattern = try CHHapticPattern(events: events, parameters: [])
            let player = try engine.makePlayer(with: pattern)
            try player.start(atTime: 0)
        } catch {
            impactSoft.impactOccurred()
        }
    }

    /// Strong buzz for warnings (glucose high/low alerts)
    func warningAlert() {
        guard CHHapticEngine.capabilitiesForHardware().supportsHaptics,
              let engine = engine else {
            notification.notificationOccurred(.warning)
            return
        }

        var events: [CHHapticEvent] = []

        // Double strong buzz pattern
        for i in 0..<3 {
            events.append(CHHapticEvent(
                eventType: .hapticTransient,
                parameters: [
                    CHHapticEventParameter(parameterID: .hapticIntensity, value: 1.0),
                    CHHapticEventParameter(parameterID: .hapticSharpness, value: 0.8)
                ],
                relativeTime: Double(i) * 0.15
            ))

            events.append(CHHapticEvent(
                eventType: .hapticContinuous,
                parameters: [
                    CHHapticEventParameter(parameterID: .hapticIntensity, value: 0.8),
                    CHHapticEventParameter(parameterID: .hapticSharpness, value: 0.6)
                ],
                relativeTime: Double(i) * 0.15 + 0.02,
                duration: 0.08
            ))
        }

        do {
            let pattern = try CHHapticPattern(events: events, parameters: [])
            let player = try engine.makePlayer(with: pattern)
            try player.start(atTime: 0)
        } catch {
            notification.notificationOccurred(.warning)
        }
    }

    /// Double tap for success states
    func successConfirmation() {
        guard CHHapticEngine.capabilitiesForHardware().supportsHaptics,
              let engine = engine else {
            notification.notificationOccurred(.success)
            return
        }

        var events: [CHHapticEvent] = []

        // First tap
        events.append(CHHapticEvent(
            eventType: .hapticTransient,
            parameters: [
                CHHapticEventParameter(parameterID: .hapticIntensity, value: 0.7),
                CHHapticEventParameter(parameterID: .hapticSharpness, value: 0.6)
            ],
            relativeTime: 0
        ))

        // Second tap (slightly stronger)
        events.append(CHHapticEvent(
            eventType: .hapticTransient,
            parameters: [
                CHHapticEventParameter(parameterID: .hapticIntensity, value: 0.9),
                CHHapticEventParameter(parameterID: .hapticSharpness, value: 0.5)
            ],
            relativeTime: 0.12
        ))

        // Satisfying finish
        events.append(CHHapticEvent(
            eventType: .hapticContinuous,
            parameters: [
                CHHapticEventParameter(parameterID: .hapticIntensity, value: 0.3),
                CHHapticEventParameter(parameterID: .hapticSharpness, value: 0.2)
            ],
            relativeTime: 0.15,
            duration: 0.1
        ))

        do {
            let pattern = try CHHapticPattern(events: events, parameters: [])
            let player = try engine.makePlayer(with: pattern)
            try player.start(atTime: 0)
        } catch {
            notification.notificationOccurred(.success)
        }
    }

    /// Gauge needle movement haptic
    func gaugeValueChanged(intensity: Float) {
        guard CHHapticEngine.capabilitiesForHardware().supportsHaptics,
              let engine = engine else {
            if intensity > 0.5 {
                impactMedium.impactOccurred()
            } else {
                impactLight.impactOccurred()
            }
            return
        }

        var events: [CHHapticEvent] = []

        // Smooth movement sensation
        events.append(CHHapticEvent(
            eventType: .hapticContinuous,
            parameters: [
                CHHapticEventParameter(parameterID: .hapticIntensity, value: intensity * 0.6),
                CHHapticEventParameter(parameterID: .hapticSharpness, value: 0.3)
            ],
            relativeTime: 0,
            duration: 0.2
        ))

        // End click
        events.append(CHHapticEvent(
            eventType: .hapticTransient,
            parameters: [
                CHHapticEventParameter(parameterID: .hapticIntensity, value: intensity * 0.8),
                CHHapticEventParameter(parameterID: .hapticSharpness, value: 0.7)
            ],
            relativeTime: 0.2
        ))

        do {
            let pattern = try CHHapticPattern(events: events, parameters: [])
            let player = try engine.makePlayer(with: pattern)
            try player.start(atTime: 0)
        } catch {
            impactLight.impactOccurred()
        }
    }

    /// Scrolling tick haptic
    func scrollTick() {
        impactLight.impactOccurred(intensity: 0.4)
    }

    /// Button press with release
    func buttonPress() {
        impactMedium.impactOccurred(intensity: 0.7)
    }

    func buttonRelease() {
        impactLight.impactOccurred(intensity: 0.3)
    }
}

// MARK: - ═══════════════════════════════════════════════════════════════
// MARK: REALISTIC WATER GLASS VIEW (Canvas-based with proper physics)
// MARK: ═══════════════════════════════════════════════════════════════

/// Premium realistic water glass with fluid dynamics
struct RealisticWaterGlassView: View {
    let progress: CGFloat
    let isAnimating: Bool
    @Binding var shouldPour: Bool

    @State private var wavePhase: CGFloat = 0
    @State private var waveAmplitude: CGFloat = 4
    @State private var bubbles: [WaterBubble] = []
    @State private var pourProgress: CGFloat = 0
    @State private var displayProgress: CGFloat = 0
    @State private var splashParticles: [SplashParticle] = []

    private let waterColor = Color(red: 0.2, green: 0.6, blue: 0.95)
    private let glassColor = Color(white: 1.0, opacity: 0.25)

    var body: some View {
        GeometryReader { geometry in
            let size = geometry.size

            ZStack {
                // Glass highlight (left edge)
                glassHighlight(size: size)

                // Water with wave animation
                waterBody(size: size)

                // Bubbles
                bubblesLayer(size: size)

                // Pour stream (when adding water)
                if shouldPour {
                    pourStream(size: size)
                }

                // Splash particles
                splashLayer(size: size)

                // Glass outline
                glassOutline(size: size)

                // Glass shine
                glassShine(size: size)

                // Percentage display
                percentageDisplay(size: size)
            }
        }
        .onAppear {
            startAnimations()
            displayProgress = progress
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
                startPourAnimation()
            }
        }
    }

    // MARK: - Glass Components

    private func glassHighlight(size: CGSize) -> some View {
        Path { path in
            let glassWidth = size.width * 0.75
            let glassHeight = size.height * 0.85
            let xOffset = (size.width - glassWidth) / 2
            let yOffset = size.height * 0.08

            path.move(to: CGPoint(x: xOffset + 8, y: yOffset + 10))
            path.addLine(to: CGPoint(x: xOffset + 8, y: yOffset + glassHeight - 20))
        }
        .stroke(
            LinearGradient(
                colors: [Color.white.opacity(0.4), Color.white.opacity(0.1)],
                startPoint: .top,
                endPoint: .bottom
            ),
            style: StrokeStyle(lineWidth: 3, lineCap: .round)
        )
    }

    private func waterBody(size: CGSize) -> some View {
        Canvas { context, canvasSize in
            let glassWidth = size.width * 0.75
            let glassHeight = size.height * 0.85
            let xOffset = (size.width - glassWidth) / 2
            let yOffset = size.height * 0.08

            let waterHeight = glassHeight * displayProgress
            let waterTop = yOffset + glassHeight - waterHeight

            guard displayProgress > 0.01 else { return }

            var waterPath = Path()

            // Start from bottom left
            waterPath.move(to: CGPoint(x: xOffset + 6, y: yOffset + glassHeight - 10))

            // Left side up
            waterPath.addLine(to: CGPoint(x: xOffset + 6, y: waterTop + 10))

            // Wavy top surface
            let wavePoints = 30
            for i in 0...wavePoints {
                let xProgress = CGFloat(i) / CGFloat(wavePoints)
                let x = xOffset + 6 + (glassWidth - 12) * xProgress

                let wave1 = sin(xProgress * .pi * 3 + wavePhase * .pi * 2) * waveAmplitude
                let wave2 = sin(xProgress * .pi * 5 + wavePhase * .pi * 2 * 1.3) * (waveAmplitude * 0.5)
                let y = waterTop + 10 + wave1 + wave2

                if i == 0 {
                    waterPath.addLine(to: CGPoint(x: x, y: y))
                } else {
                    waterPath.addLine(to: CGPoint(x: x, y: y))
                }
            }

            // Right side down
            waterPath.addLine(to: CGPoint(x: xOffset + glassWidth - 6, y: yOffset + glassHeight - 10))

            // Bottom
            waterPath.addQuadCurve(
                to: CGPoint(x: xOffset + 6, y: yOffset + glassHeight - 10),
                control: CGPoint(x: xOffset + glassWidth / 2, y: yOffset + glassHeight)
            )

            waterPath.closeSubpath()

            // Water gradient
            let waterGradient = Gradient(colors: [
                Color(red: 0.3, green: 0.7, blue: 1.0).opacity(0.9),
                Color(red: 0.2, green: 0.55, blue: 0.95).opacity(0.85),
                Color(red: 0.15, green: 0.45, blue: 0.9).opacity(0.8)
            ])

            context.fill(
                waterPath,
                with: .linearGradient(
                    waterGradient,
                    startPoint: CGPoint(x: size.width / 2, y: waterTop),
                    endPoint: CGPoint(x: size.width / 2, y: yOffset + glassHeight)
                )
            )

            // Surface highlight
            var highlightPath = Path()
            highlightPath.move(to: CGPoint(x: xOffset + 15, y: waterTop + 12))
            for i in 0...20 {
                let xProgress = CGFloat(i) / 20
                let x = xOffset + 15 + (glassWidth - 40) * xProgress
                let wave = sin(xProgress * .pi * 3 + wavePhase * .pi * 2) * (waveAmplitude * 0.8)
                highlightPath.addLine(to: CGPoint(x: x, y: waterTop + 12 + wave))
            }

            context.stroke(
                highlightPath,
                with: .color(Color.white.opacity(0.4)),
                style: StrokeStyle(lineWidth: 2, lineCap: .round)
            )
        }
    }

    private func bubblesLayer(size: CGSize) -> some View {
        ForEach(bubbles) { bubble in
            Circle()
                .fill(
                    RadialGradient(
                        colors: [
                            Color.white.opacity(0.6),
                            Color.white.opacity(0.2),
                            Color.clear
                        ],
                        center: .topLeading,
                        startRadius: 0,
                        endRadius: bubble.size
                    )
                )
                .frame(width: bubble.size, height: bubble.size)
                .position(bubble.position)
                .opacity(bubble.opacity)
        }
    }

    private func pourStream(size: CGSize) -> some View {
        Canvas { context, _ in
            guard pourProgress > 0 else { return }

            let streamX = size.width / 2
            let glassTop = size.height * 0.08
            let waterTop = size.height * 0.08 + size.height * 0.85 * (1 - displayProgress)

            var streamPath = Path()
            streamPath.move(to: CGPoint(x: streamX - 8, y: 0))
            streamPath.addQuadCurve(
                to: CGPoint(x: streamX - 4, y: waterTop),
                control: CGPoint(x: streamX - 6, y: waterTop / 2)
            )
            streamPath.addLine(to: CGPoint(x: streamX + 4, y: waterTop))
            streamPath.addQuadCurve(
                to: CGPoint(x: streamX + 8, y: 0),
                control: CGPoint(x: streamX + 6, y: waterTop / 2)
            )
            streamPath.closeSubpath()

            context.fill(
                streamPath,
                with: .linearGradient(
                    Gradient(colors: [
                        waterColor.opacity(0.8),
                        waterColor.opacity(0.6),
                        waterColor.opacity(0.4)
                    ]),
                    startPoint: CGPoint(x: streamX, y: 0),
                    endPoint: CGPoint(x: streamX, y: waterTop)
                )
            )
        }
        .opacity(pourProgress)
    }

    private func splashLayer(size: CGSize) -> some View {
        ForEach(splashParticles) { particle in
            Circle()
                .fill(waterColor.opacity(particle.opacity))
                .frame(width: particle.size, height: particle.size)
                .position(particle.position)
        }
    }

    private func glassOutline(size: CGSize) -> some View {
        Canvas { context, _ in
            let glassWidth = size.width * 0.75
            let glassHeight = size.height * 0.85
            let xOffset = (size.width - glassWidth) / 2
            let yOffset = size.height * 0.08

            var glassPath = Path()

            // Glass shape (tapered)
            glassPath.move(to: CGPoint(x: xOffset, y: yOffset))
            glassPath.addLine(to: CGPoint(x: xOffset + 5, y: yOffset + glassHeight - 15))
            glassPath.addQuadCurve(
                to: CGPoint(x: xOffset + glassWidth - 5, y: yOffset + glassHeight - 15),
                control: CGPoint(x: xOffset + glassWidth / 2, y: yOffset + glassHeight + 5)
            )
            glassPath.addLine(to: CGPoint(x: xOffset + glassWidth, y: yOffset))

            context.stroke(
                glassPath,
                with: .linearGradient(
                    Gradient(colors: [
                        Color.white.opacity(0.5),
                        Color.white.opacity(0.2),
                        Color.white.opacity(0.3)
                    ]),
                    startPoint: CGPoint(x: xOffset, y: yOffset),
                    endPoint: CGPoint(x: xOffset + glassWidth, y: yOffset)
                ),
                style: StrokeStyle(lineWidth: 2.5, lineCap: .round, lineJoin: .round)
            )
        }
    }

    private func glassShine(size: CGSize) -> some View {
        Canvas { context, _ in
            let glassWidth = size.width * 0.75
            let xOffset = (size.width - glassWidth) / 2
            let yOffset = size.height * 0.08

            // Right edge shine
            var shinePath = Path()
            shinePath.move(to: CGPoint(x: xOffset + glassWidth - 12, y: yOffset + 15))
            shinePath.addLine(to: CGPoint(x: xOffset + glassWidth - 10, y: yOffset + size.height * 0.4))

            context.stroke(
                shinePath,
                with: .linearGradient(
                    Gradient(colors: [
                        Color.white.opacity(0.5),
                        Color.white.opacity(0.1)
                    ]),
                    startPoint: CGPoint(x: 0, y: yOffset + 15),
                    endPoint: CGPoint(x: 0, y: yOffset + size.height * 0.4)
                ),
                style: StrokeStyle(lineWidth: 2, lineCap: .round)
            )
        }
    }

    private func percentageDisplay(size: CGSize) -> some View {
        VStack(spacing: 0) {
            Text("\(Int(displayProgress * 100))")
                .font(.system(size: 32, weight: .bold, design: .rounded))
                .foregroundColor(.white)
                .shadow(color: .black.opacity(0.3), radius: 4, y: 2)

            Text("%")
                .font(.system(size: 14, weight: .semibold))
                .foregroundColor(.white.opacity(0.8))
        }
        .position(x: size.width / 2, y: size.height * 0.5)
    }

    // MARK: - Animations

    private func startAnimations() {
        // Wave animation
        withAnimation(.linear(duration: 3).repeatForever(autoreverses: false)) {
            wavePhase = 1
        }

        // Generate bubbles
        generateBubbles()

        // Bubble animation timer
        Timer.scheduledTimer(withTimeInterval: 0.5, repeats: true) { _ in
            updateBubbles()
        }
    }

    private func generateBubbles() {
        bubbles = (0..<8).map { _ in
            WaterBubble(
                position: randomBubblePosition(),
                size: CGFloat.random(in: 3...8),
                speed: CGFloat.random(in: 15...30),
                opacity: Double.random(in: 0.3...0.7)
            )
        }
    }

    private func randomBubblePosition() -> CGPoint {
        let x = CGFloat.random(in: 40...80)
        let baseY = 160 - (160 * displayProgress)
        let y = CGFloat.random(in: baseY...160)
        return CGPoint(x: x, y: y)
    }

    private func updateBubbles() {
        guard displayProgress > 0.1 else { return }

        for i in bubbles.indices {
            bubbles[i].position.y -= bubbles[i].speed * 0.1
            bubbles[i].position.x += CGFloat.random(in: -2...2)

            // Reset bubble if it reaches top
            let waterTop = 160 - (160 * displayProgress) + 20
            if bubbles[i].position.y < waterTop {
                bubbles[i].position = randomBubblePosition()
            }
        }
    }

    private func triggerPourAnimation(from: CGFloat, to: CGFloat) {
        shouldPour = true
        PremiumHaptics.shared.waterFlow(duration: 0.8)

        // Animate pour stream
        withAnimation(.easeIn(duration: 0.2)) {
            pourProgress = 1
        }

        // Animate water level
        withAnimation(.easeOut(duration: 0.8)) {
            displayProgress = to
            waveAmplitude = 12
        }

        // Create splash
        createSplash()

        // Return wave to normal
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.8) {
            withAnimation(.easeOut(duration: 0.5)) {
                waveAmplitude = 4
                pourProgress = 0
            }
            shouldPour = false
        }
    }

    private func startPourAnimation() {
        PremiumHaptics.shared.waterFlow(duration: 0.8)

        withAnimation(.easeIn(duration: 0.2)) {
            pourProgress = 1
            waveAmplitude = 12
        }

        createSplash()

        DispatchQueue.main.asyncAfter(deadline: .now() + 0.8) {
            withAnimation(.easeOut(duration: 0.5)) {
                waveAmplitude = 4
                pourProgress = 0
            }
            shouldPour = false
        }
    }

    private func createSplash() {
        let waterTop = 160 - (160 * displayProgress) + 20
        let centerX: CGFloat = 60

        splashParticles = (0..<12).map { _ in
            SplashParticle(
                position: CGPoint(x: centerX, y: waterTop),
                velocity: CGPoint(
                    x: CGFloat.random(in: -40...40),
                    y: CGFloat.random(in: (-60)...(-20))
                ),
                size: CGFloat.random(in: 2...6),
                opacity: 1.0
            )
        }

        // Animate splash particles
        Timer.scheduledTimer(withTimeInterval: 0.016, repeats: true) { timer in
            var allFaded = true

            for i in splashParticles.indices {
                splashParticles[i].position.x += splashParticles[i].velocity.x * 0.016
                splashParticles[i].position.y += splashParticles[i].velocity.y * 0.016
                splashParticles[i].velocity.y += 200 * 0.016 // Gravity
                splashParticles[i].opacity -= 0.03

                if splashParticles[i].opacity > 0 {
                    allFaded = false
                }
            }

            if allFaded {
                timer.invalidate()
                splashParticles.removeAll()
            }
        }
    }
}

// MARK: - Water Bubble Model
struct WaterBubble: Identifiable {
    let id = UUID()
    var position: CGPoint
    var size: CGFloat
    var speed: CGFloat
    var opacity: Double
}

// MARK: - Splash Particle Model
struct SplashParticle: Identifiable {
    let id = UUID()
    var position: CGPoint
    var velocity: CGPoint
    var size: CGFloat
    var opacity: Double
}

// MARK: - ═══════════════════════════════════════════════════════════════
// MARK: INSULIN PARTICLE SYSTEM (SpriteKit)
// MARK: ═══════════════════════════════════════════════════════════════

/// Enhanced SpriteKit scene for insulin decay particles
class InsulinParticleScene: SKScene {
    private var flowEmitter: SKEmitterNode?
    private var particleColor: UIColor = UIColor(red: 0.2, green: 0.78, blue: 0.45, alpha: 1.0)
    private var iobProgress: CGFloat = 1.0

    override func didMove(to view: SKView) {
        backgroundColor = .clear
        scaleMode = .resizeFill
        setupFlowParticles()
    }

    private func setupFlowParticles() {
        flowEmitter?.removeFromParent()

        let emitter = SKEmitterNode()

        // Particle texture - create a soft circle
        emitter.particleTexture = createSoftCircleTexture()
        emitter.particleBirthRate = 20 * iobProgress
        emitter.particleLifetime = 2.5
        emitter.particleLifetimeRange = 0.5

        // Size
        emitter.particleScale = 0.15
        emitter.particleScaleRange = 0.08
        emitter.particleScaleSpeed = -0.03

        // Color
        emitter.particleColor = particleColor
        emitter.particleColorBlendFactor = 1.0
        emitter.particleAlpha = 0.8
        emitter.particleAlphaSpeed = -0.25
        emitter.particleAlphaRange = 0.2

        // Movement - flow along curve path
        emitter.particleSpeed = 25
        emitter.particleSpeedRange = 15
        emitter.emissionAngle = 0 // Right
        emitter.emissionAngleRange = .pi / 6

        // Position spread
        emitter.particlePositionRange = CGVector(dx: 20, dy: 15)

        // Blend mode for glow
        emitter.particleBlendMode = .add

        emitter.position = CGPoint(x: 20, y: size.height * 0.4)

        addChild(emitter)
        flowEmitter = emitter
    }

    private func createSoftCircleTexture() -> SKTexture {
        let size: CGFloat = 32
        let renderer = UIGraphicsImageRenderer(size: CGSize(width: size, height: size))

        let image = renderer.image { ctx in
            let center = CGPoint(x: size/2, y: size/2)
            let radius = size/2

            for i in stride(from: radius, through: 0, by: -1) {
                let alpha = 1.0 - (i / radius)
                ctx.cgContext.setFillColor(UIColor.white.withAlphaComponent(alpha * 0.8).cgColor)
                ctx.cgContext.fillEllipse(in: CGRect(
                    x: center.x - i,
                    y: center.y - i,
                    width: i * 2,
                    height: i * 2
                ))
            }
        }

        return SKTexture(image: image)
    }

    func updateIOB(_ progress: CGFloat, color: UIColor) {
        iobProgress = max(0.1, progress)
        particleColor = color

        flowEmitter?.particleBirthRate = 20 * iobProgress
        flowEmitter?.particleColor = color
        flowEmitter?.particleSpeed = 20 + 30 * iobProgress
    }

    func createBurstAt(point: CGPoint) {
        PremiumHaptics.shared.particleBurst()

        // Create burst emitter
        let burst = SKEmitterNode()
        burst.particleTexture = createSoftCircleTexture()
        burst.particleBirthRate = 200
        burst.numParticlesToEmit = 40
        burst.particleLifetime = 0.8
        burst.particleLifetimeRange = 0.3

        burst.particleScale = 0.12
        burst.particleScaleSpeed = -0.1

        burst.particleColor = particleColor
        burst.particleColorBlendFactor = 1.0
        burst.particleAlpha = 1.0
        burst.particleAlphaSpeed = -1.2

        burst.particleSpeed = 100
        burst.particleSpeedRange = 50
        burst.emissionAngleRange = .pi * 2

        burst.particleBlendMode = .add

        burst.position = point
        addChild(burst)

        // Remove after animation
        let wait = SKAction.wait(forDuration: 1.0)
        let remove = SKAction.removeFromParent()
        burst.run(SKAction.sequence([wait, remove]))

        // Create ring effect
        let ring = SKShapeNode(circleOfRadius: 5)
        ring.strokeColor = particleColor
        ring.lineWidth = 2
        ring.fillColor = .clear
        ring.position = point
        ring.alpha = 0.8
        addChild(ring)

        let expand = SKAction.scale(to: 4, duration: 0.4)
        let fade = SKAction.fadeOut(withDuration: 0.4)
        let group = SKAction.group([expand, fade])
        ring.run(SKAction.sequence([group, remove]))
    }

    override func touchesBegan(_ touches: Set<UITouch>, with event: UIEvent?) {
        guard let touch = touches.first else { return }
        let location = touch.location(in: self)
        createBurstAt(point: location)
    }
}

/// SwiftUI wrapper for insulin particles
struct InsulinParticleView: UIViewRepresentable {
    let iobProgress: CGFloat
    let accentColor: Color

    func makeUIView(context: Context) -> SKView {
        let view = SKView()
        view.backgroundColor = .clear
        view.allowsTransparency = true
        view.ignoresSiblingOrder = true

        let scene = InsulinParticleScene()
        scene.size = CGSize(width: 150, height: 100)
        scene.scaleMode = .resizeFill
        scene.backgroundColor = .clear
        view.presentScene(scene)

        return view
    }

    func updateUIView(_ uiView: SKView, context: Context) {
        if let scene = uiView.scene as? InsulinParticleScene {
            scene.updateIOB(iobProgress, color: UIColor(accentColor))
        }
    }
}

// MARK: - ═══════════════════════════════════════════════════════════════
// MARK: PREMIUM VIEW MODIFIERS
// MARK: ═══════════════════════════════════════════════════════════════

/// Spring press effect with haptic feedback
struct PremiumPressEffect: ViewModifier {
    @State private var isPressed = false
    let hapticStyle: HapticStyle

    enum HapticStyle {
        case light, medium, heavy, soft, none
    }

    func body(content: Content) -> some View {
        content
            .scaleEffect(isPressed ? 0.96 : 1.0)
            .brightness(isPressed ? -0.02 : 0)
            .animation(.spring(response: 0.25, dampingFraction: 0.6), value: isPressed)
            .simultaneousGesture(
                DragGesture(minimumDistance: 0)
                    .onChanged { _ in
                        if !isPressed {
                            isPressed = true
                            triggerHaptic()
                        }
                    }
                    .onEnded { _ in
                        isPressed = false
                    }
            )
    }

    private func triggerHaptic() {
        switch hapticStyle {
        case .light: PremiumHaptics.shared.lightTap()
        case .medium: PremiumHaptics.shared.mediumTap()
        case .heavy: PremiumHaptics.shared.heavyTap()
        case .soft: PremiumHaptics.shared.softTap()
        case .none: break
        }
    }
}

extension View {
    func premiumPress(haptic: PremiumPressEffect.HapticStyle = .light) -> some View {
        modifier(PremiumPressEffect(hapticStyle: haptic))
    }
}

/// Glow pulse animation
struct GlowPulse: ViewModifier {
    let color: Color
    let radius: CGFloat
    let duration: Double

    @State private var isPulsing = false

    func body(content: Content) -> some View {
        content
            .shadow(color: color.opacity(isPulsing ? 0.6 : 0.2), radius: isPulsing ? radius : radius * 0.5)
            .onAppear {
                withAnimation(.easeInOut(duration: duration).repeatForever(autoreverses: true)) {
                    isPulsing = true
                }
            }
    }
}

extension View {
    func glowPulse(color: Color, radius: CGFloat = 10, duration: Double = 1.5) -> some View {
        modifier(GlowPulse(color: color, radius: radius, duration: duration))
    }
}

// MARK: - ═══════════════════════════════════════════════════════════════
// MARK: LEGACY COMPATIBILITY VIEWS
// MARK: ═══════════════════════════════════════════════════════════════

// Keep these for backward compatibility

struct WaterGlass3DView: UIViewRepresentable {
    let waterLevel: CGFloat
    @Binding var shouldPulse: Bool

    func makeUIView(context: Context) -> UIView {
        // Return empty view - using Canvas-based water glass instead
        let view = UIView()
        view.backgroundColor = .clear
        return view
    }

    func updateUIView(_ uiView: UIView, context: Context) {
        // No-op - using Canvas-based implementation
    }
}

struct WaterBubblesView: UIViewRepresentable {
    let waterLevel: CGFloat

    func makeUIView(context: Context) -> UIView {
        // Return empty view - bubbles are now part of RealisticWaterGlassView
        let view = UIView()
        view.backgroundColor = .clear
        return view
    }

    func updateUIView(_ uiView: UIView, context: Context) {
        // No-op
    }
}

// MARK: - ═══════════════════════════════════════════════════════════════
// MARK: PREVIEWS
// MARK: ═══════════════════════════════════════════════════════════════

#Preview("Realistic Water Glass") {
    struct PreviewWrapper: View {
        @State private var progress: CGFloat = 0.6
        @State private var shouldPour = false

        var body: some View {
            VStack(spacing: 30) {
                RealisticWaterGlassView(
                    progress: progress,
                    isAnimating: true,
                    shouldPour: $shouldPour
                )
                .frame(width: 120, height: 180)
                .background(Color(red: 0.15, green: 0.4, blue: 0.7).opacity(0.3))
                .cornerRadius(20)

                Slider(value: $progress, in: 0...1)
                    .padding(.horizontal, 40)

                Button("Add Water") {
                    progress = min(1.0, progress + 0.15)
                }
                .buttonStyle(.borderedProminent)
            }
            .padding()
            .background(Color(white: 0.95))
        }
    }

    return PreviewWrapper()
}

#Preview("Insulin Particles") {
    ZStack {
        Color.black

        VStack {
            Text("Tap for burst effect")
                .foregroundColor(.white)
                .padding(.bottom, 20)

            InsulinParticleView(
                iobProgress: 0.8,
                accentColor: Color(red: 0.2, green: 0.78, blue: 0.45)
            )
            .frame(width: 200, height: 120)
            .background(Color.white.opacity(0.1))
            .cornerRadius(16)
        }
    }
}
