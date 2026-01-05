//
//  QuickLogButton.swift
//  diabete- care
//
//  Quick Log Button with Summary
//  Shows glucose value, meal type, and time in a single action button
//
//  Features:
//  - Aurora glow effect based on glucose status
//  - Summary display
//  - Celebration animation on success
//  - Haptic feedback
//

import SwiftUI

// MARK: - Quick Log Button View

struct QuickLogButton: View {
    let glucoseValue: Int
    let mealType: SimpleMealType
    let time: Date
    let action: () -> Void
    
    @State private var isPressed = false
    @State private var glowIntensity: Double = 0.4
    @State private var pulseScale: CGFloat = 1.0
    
    @Environment(\.colorScheme) var colorScheme
    
    private var statusColor: Color {
        GlucoseRange.color(for: glucoseValue)
    }
    
    private var statusLabel: String {
        GlucoseRange.label(for: glucoseValue)
    }
    
    private var formattedTime: String {
        let formatter = DateFormatter()
        formatter.dateFormat = "h:mm a"
        return formatter.string(from: time)
    }
    
    var body: some View {
        Button(action: {
            performLogAction()
        }) {
            ZStack {
                // Aurora glow background
                auroraBackground
                
                // Content
                buttonContent
            }
            .frame(height: 72)
        }
        .buttonStyle(QuickLogButtonStyle(isPressed: $isPressed))
        .scaleEffect(pulseScale)
        .onAppear {
            startPulseAnimation()
            startGlowAnimation()
        }
    }
    
    // MARK: - Aurora Background
    
    private var auroraBackground: some View {
        ZStack {
            // Outer glow
            RoundedRectangle(cornerRadius: 20)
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
            RoundedRectangle(cornerRadius: 20)
                .fill(
                    LinearGradient(
                        colors: [
                            statusColor,
                            statusColor.opacity(0.85)
                        ],
                        startPoint: .topLeading,
                        endPoint: .bottomTrailing
                    )
                )
            
            // Glass overlay
            RoundedRectangle(cornerRadius: 20)
                .fill(
                    LinearGradient(
                        colors: [
                            Color.white.opacity(0.25),
                            Color.white.opacity(0.1),
                            Color.clear
                        ],
                        startPoint: .top,
                        endPoint: .bottom
                    )
                )
            
            // Border
            RoundedRectangle(cornerRadius: 20)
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
        HStack(spacing: 16) {
            // Icon
            ZStack {
                Circle()
                    .fill(Color.white.opacity(0.2))
                    .frame(width: 48, height: 48)
                
                Image(systemName: "drop.fill")
                    .font(.system(size: 22, weight: .semibold))
                    .foregroundColor(.white)
            }
            
            // Text content
            VStack(alignment: .leading, spacing: 4) {
                HStack(spacing: 6) {
                    Text("Log")
                        .font(.system(size: 17, weight: .semibold))
                    
                    Text("\(glucoseValue)")
                        .font(.system(size: 17, weight: .bold))
                    
                    Text("mg/dL")
                        .font(.system(size: 14, weight: .medium))
                        .opacity(0.9)
                }
                .foregroundColor(.white)
                
                HStack(spacing: 6) {
                    Text(mealType.shortLabel)
                        .font(.system(size: 13, weight: .medium))
                    
                    Text("•")
                        .font(.system(size: 13))
                    
                    Text(formattedTime)
                        .font(.system(size: 13, weight: .regular))
                }
                .foregroundColor(.white.opacity(0.85))
            }
            
            Spacer()
            
            // Arrow
            ZStack {
                Circle()
                    .fill(Color.white.opacity(0.2))
                    .frame(width: 36, height: 36)
                
                Image(systemName: "arrow.right")
                    .font(.system(size: 16, weight: .semibold))
                    .foregroundColor(.white)
            }
        }
        .padding(.horizontal, 20)
    }
    
    // MARK: - Actions
    
    private func performLogAction() {
        // Haptic feedback
        let generator = UINotificationFeedbackGenerator()
        generator.notificationOccurred(.success)
        
        // Execute action
        action()
    }
    
    // MARK: - Animations
    
    private func startPulseAnimation() {
        withAnimation(
            Animation
                .easeInOut(duration: 2.0)
                .repeatForever(autoreverses: true)
        ) {
            pulseScale = 1.01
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

// MARK: - Quick Log Button Style

struct QuickLogButtonStyle: ButtonStyle {
    @Binding var isPressed: Bool
    
    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .scaleEffect(configuration.isPressed ? 0.97 : 1.0)
            .opacity(configuration.isPressed ? 0.95 : 1.0)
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

// MARK: - Compact Quick Log Button

struct CompactQuickLogButton: View {
    let glucoseValue: Int
    let action: () -> Void
    
    @Environment(\.colorScheme) var colorScheme
    
    private var statusColor: Color {
        GlucoseRange.color(for: glucoseValue)
    }
    
    var body: some View {
        Button(action: {
            let generator = UINotificationFeedbackGenerator()
            generator.notificationOccurred(.success)
            action()
        }) {
            HStack(spacing: 10) {
                Image(systemName: "plus.circle.fill")
                    .font(.system(size: 20, weight: .semibold))
                
                Text("Log \(glucoseValue)")
                    .font(.system(size: 16, weight: .semibold))
            }
            .foregroundColor(.white)
            .padding(.horizontal, 24)
            .padding(.vertical, 14)
            .background(
                Capsule()
                    .fill(statusColor)
                    .shadow(color: statusColor.opacity(0.4), radius: 10, x: 0, y: 4)
            )
        }
        .buttonStyle(ScaleButtonStyle())
    }
}

// MARK: - Preview

#Preview("Quick Log Button - Normal") {
    ZStack {
        Color(red: 0.96, green: 0.96, blue: 0.98)
            .ignoresSafeArea()
        
        VStack(spacing: 20) {
            QuickLogButton(
                glucoseValue: 118,
                mealType: .postBreakfast,
                time: Date()
            ) {
                print("Logged!")
            }
            
            QuickLogButton(
                glucoseValue: 85,
                mealType: .fasting,
                time: Date()
            ) {
                print("Logged!")
            }
            
            QuickLogButton(
                glucoseValue: 210,
                mealType: .postLunch,
                time: Date()
            ) {
                print("Logged!")
            }
        }
        .padding(.horizontal, 20)
    }
}

#Preview("Dark Mode") {
    ZStack {
        Color(red: 0.05, green: 0.05, blue: 0.07)
            .ignoresSafeArea()
        
        QuickLogButton(
            glucoseValue: 142,
            mealType: .postDinner,
            time: Date()
        ) {
            print("Logged!")
        }
        .padding(.horizontal, 20)
    }
    .preferredColorScheme(.dark)
}

