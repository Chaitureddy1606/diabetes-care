//
//  LogGlucoseButton.swift
//  diabete- care
//
//  Exceptional Log Glucose Button with Aurora Glow Effect
//  Features celebration animations and haptic feedback
//
//  Features:
//  - Aurora glow effect with status-based colors
//  - Pulse animation on hover/press
//  - Success celebration with confetti
//  - Haptic feedback
//  - Glassmorphism styling
//

import SwiftUI
import CoreHaptics

// MARK: - Log Glucose Button

struct LogGlucoseButton: View {
    let glucoseValue: Int
    let action: () -> Void
    
    @State private var isPressed = false
    @State private var glowIntensity: Double = 0.4
    @State private var showCelebration = false
    @State private var pulseScale: CGFloat = 1.0
    
    @Environment(\.colorScheme) var colorScheme
    
    private var statusColor: Color {
        GlucoseRange.color(for: glucoseValue)
    }
    
    private let buttonHeight: CGFloat = 56
    
    var body: some View {
        ZStack {
            // Celebration overlay
            if showCelebration {
                CelebrationEffectView()
                    .allowsHitTesting(false)
            }
            
            Button(action: {
                performLogAction()
            }) {
                ZStack {
                    // Aurora glow background
                    auroraGlowBackground
                    
                    // Button content
                    buttonContent
                }
                .frame(height: buttonHeight)
            }
            .buttonStyle(LogButtonStyle(isPressed: $isPressed))
            .scaleEffect(pulseScale)
        }
        .onAppear {
            startPulseAnimation()
            startGlowAnimation()
        }
    }
    
    // MARK: - Aurora Glow Background
    
    private var auroraGlowBackground: some View {
        ZStack {
            // Outer glow
            RoundedRectangle(cornerRadius: 16)
                .fill(
                    LinearGradient(
                        colors: [
                            statusColor.opacity(glowIntensity * 0.6),
                            statusColor.opacity(glowIntensity * 0.3)
                        ],
                        startPoint: .topLeading,
                        endPoint: .bottomTrailing
                    )
                )
                .blur(radius: 20)
                .offset(y: 4)
            
            // Main background
            RoundedRectangle(cornerRadius: 16)
                .fill(
                    LinearGradient(
                        colors: [
                            statusColor,
                            statusColor.opacity(0.8)
                        ],
                        startPoint: .topLeading,
                        endPoint: .bottomTrailing
                    )
                )
            
            // Glass overlay
            RoundedRectangle(cornerRadius: 16)
                .fill(
                    LinearGradient(
                        colors: [
                            Color.white.opacity(0.3),
                            Color.white.opacity(0.1),
                            Color.clear
                        ],
                        startPoint: .top,
                        endPoint: .bottom
                    )
                )
            
            // Border
            RoundedRectangle(cornerRadius: 16)
                .stroke(
                    LinearGradient(
                        colors: [
                            Color.white.opacity(0.4),
                            Color.white.opacity(0.1)
                        ],
                        startPoint: .topLeading,
                        endPoint: .bottomTrailing
                    ),
                    lineWidth: 1
                )
        }
    }
    
    // MARK: - Button Content
    
    private var buttonContent: some View {
        HStack(spacing: 12) {
            // Icon
            ZStack {
                Circle()
                    .fill(Color.white.opacity(0.2))
                    .frame(width: 36, height: 36)
                
                Image(systemName: "drop.fill")
                    .font(.system(size: 18, weight: .semibold))
                    .foregroundColor(.white)
            }
            
            // Text
            VStack(alignment: .leading, spacing: 2) {
                Text("Log Glucose Reading")
                    .font(.system(size: 16, weight: .semibold))
                    .foregroundColor(.white)
                
                Text("\(glucoseValue) mg/dL")
                    .font(.system(size: 12, weight: .medium))
                    .foregroundColor(.white.opacity(0.8))
            }
            
            Spacer()
            
            // Arrow
            Image(systemName: "arrow.right.circle.fill")
                .font(.system(size: 24))
                .foregroundColor(.white.opacity(0.9))
        }
        .padding(.horizontal, 20)
    }
    
    // MARK: - Actions
    
    private func performLogAction() {
        // Haptic feedback
        let generator = UINotificationFeedbackGenerator()
        generator.notificationOccurred(.success)
        
        // Show celebration
        withAnimation(.spring(response: 0.3, dampingFraction: 0.7)) {
            showCelebration = true
        }
        
        // Execute action
        action()
        
        // Hide celebration after delay
        DispatchQueue.main.asyncAfter(deadline: .now() + 2.0) {
            withAnimation {
                showCelebration = false
            }
        }
    }
    
    // MARK: - Animations
    
    private func startPulseAnimation() {
        withAnimation(
            Animation
                .easeInOut(duration: 2.0)
                .repeatForever(autoreverses: true)
        ) {
            pulseScale = 1.02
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

// MARK: - Log Button Style

struct LogButtonStyle: ButtonStyle {
    @Binding var isPressed: Bool
    
    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .scaleEffect(configuration.isPressed ? 0.96 : 1.0)
            .opacity(configuration.isPressed ? 0.9 : 1.0)
            .animation(.spring(response: 0.2, dampingFraction: 0.7), value: configuration.isPressed)
            .onChange(of: configuration.isPressed) { _, newValue in
                isPressed = newValue
                if newValue {
                    let generator = UIImpactFeedbackGenerator(style: .medium)
                    generator.impactOccurred()
                }
            }
    }
}

// MARK: - Celebration Effect View

struct CelebrationEffectView: View {
    @State private var particles: [CelebrationParticle] = []
    @State private var isAnimating = false
    
    var body: some View {
        GeometryReader { geometry in
            ZStack {
                ForEach(particles) { particle in
                    Circle()
                        .fill(particle.color)
                        .frame(width: particle.size, height: particle.size)
                        .position(particle.position)
                        .opacity(particle.opacity)
                }
            }
            .onAppear {
                createParticles(in: geometry.size)
                animateParticles()
            }
        }
    }
    
    private func createParticles(in size: CGSize) {
        let colors: [Color] = [
            Color(red: 0.20, green: 0.78, blue: 0.35), // Green
            Color(red: 0.08, green: 0.72, blue: 0.65), // Teal
            Color(red: 1.0, green: 0.76, blue: 0.03),  // Yellow
            Color(red: 1.0, green: 0.58, blue: 0.0),   // Orange
            Color(red: 0.69, green: 0.32, blue: 0.87), // Purple
        ]
        
        particles = (0..<50).map { _ in
            CelebrationParticle(
                position: CGPoint(x: size.width / 2, y: size.height),
                velocity: CGVector(
                    dx: CGFloat.random(in: -150...150),
                    dy: CGFloat.random(in: (-400)...(-200))
                ),
                color: colors.randomElement() ?? .green,
                size: CGFloat.random(in: 4...12),
                opacity: 1.0
            )
        }
    }
    
    private func animateParticles() {
        Timer.scheduledTimer(withTimeInterval: 0.016, repeats: true) { timer in
            var allFaded = true
            
            for i in particles.indices {
                // Apply gravity
                particles[i].velocity.dy += 15
                
                // Update position
                particles[i].position.x += particles[i].velocity.dx * 0.016
                particles[i].position.y += particles[i].velocity.dy * 0.016
                
                // Fade out
                particles[i].opacity -= 0.015
                
                if particles[i].opacity > 0 {
                    allFaded = false
                }
            }
            
            if allFaded {
                timer.invalidate()
            }
        }
    }
}

// MARK: - Celebration Particle

struct CelebrationParticle: Identifiable {
    let id = UUID()
    var position: CGPoint
    var velocity: CGVector
    let color: Color
    let size: CGFloat
    var opacity: Double
}

// MARK: - Secondary Log Button (Compact)

struct CompactLogButton: View {
    let action: () -> Void
    
    @State private var isPressed = false
    
    @Environment(\.colorScheme) var colorScheme
    
    private let accentColor = Color(red: 0.08, green: 0.72, blue: 0.65)
    
    var body: some View {
        Button(action: {
            let generator = UIImpactFeedbackGenerator(style: .medium)
            generator.impactOccurred()
            action()
        }) {
            HStack(spacing: 8) {
                Image(systemName: "plus.circle.fill")
                    .font(.system(size: 20, weight: .semibold))
                
                Text("Log")
                    .font(.system(size: 16, weight: .semibold))
            }
            .foregroundColor(.white)
            .padding(.horizontal, 24)
            .padding(.vertical, 12)
            .background(
                Capsule()
                    .fill(accentColor)
                    .shadow(color: accentColor.opacity(0.4), radius: 8, x: 0, y: 4)
            )
        }
        .buttonStyle(LogButtonStyle(isPressed: $isPressed))
    }
}

// MARK: - Cancel Button

struct CancelButton: View {
    let action: () -> Void
    
    @Environment(\.colorScheme) var colorScheme
    
    var body: some View {
        Button(action: {
            let generator = UIImpactFeedbackGenerator(style: .light)
            generator.impactOccurred()
            action()
        }) {
            Text("Cancel")
                .font(.system(size: 16, weight: .medium))
                .foregroundColor(colorScheme == .dark ? .white.opacity(0.6) : DesignSystem.Colors.gray60)
                .padding(.horizontal, 24)
                .padding(.vertical, 12)
                .background(
                    Capsule()
                        .fill(colorScheme == .dark ? Color.white.opacity(0.1) : Color.black.opacity(0.05))
                )
        }
    }
}

// MARK: - Preview

#Preview("Log Glucose Button - Normal") {
    ZStack {
        Color(red: 0.05, green: 0.05, blue: 0.07)
            .ignoresSafeArea()
        
        VStack(spacing: 20) {
            LogGlucoseButton(glucoseValue: 120) {
                print("Logged!")
            }
            .padding(.horizontal, 20)
            
            LogGlucoseButton(glucoseValue: 85) {
                print("Logged!")
            }
            .padding(.horizontal, 20)
            
            LogGlucoseButton(glucoseValue: 220) {
                print("Logged!")
            }
            .padding(.horizontal, 20)
        }
    }
}

#Preview("Compact Buttons") {
    ZStack {
        Color(red: 0.05, green: 0.05, blue: 0.07)
            .ignoresSafeArea()
        
        HStack(spacing: 16) {
            CancelButton {
                print("Cancelled")
            }
            
            CompactLogButton {
                print("Logged!")
            }
        }
    }
}

#Preview("Light Mode") {
    ZStack {
        Color(red: 0.96, green: 0.96, blue: 0.98)
            .ignoresSafeArea()
        
        LogGlucoseButton(glucoseValue: 142) {
            print("Logged!")
        }
        .padding(.horizontal, 20)
    }
    .preferredColorScheme(.light)
}

