//
//  GlucoseWaveOrbCard.swift
//  diabete- care
//
//  Premium Floating Orb Card - Option C Implementation
//  
//  Features:
//  - Floating orb with animated waves (liquid glucose meter)
//  - Premium glassmorphism card styling
//  - Status badge with time and rate of change
//  - Breathing animation synchronized with trend
//  - Light/Dark mode adaptive
//
//  Design:
//  ┌─────────────────────────────────────────────────┐
//  │                                                 │
//  │              ╭─────────────────╮                │
//  │            ╭─│~~~~~~~~~~~~~~~~~│─╮              │
//  │           │  │~~~~~~~~~~~~~~~~ │  │             │
//  │           │  │    142          │  │             │
//  │           │  │   mg/dL         │  │             │
//  │           │  │  ↗ Rising       │  │             │
//  │           │  │~~~~~~~~~~~~~~~~ │  │             │
//  │            ╰─│~~~~~~~~~~~~~~~~~│─╯              │
//  │              ╰─────────────────╯                │
//  │                                                 │
//  │       ● Optimal  •  Just now  •  +8            │
//  └─────────────────────────────────────────────────┘
//

import SwiftUI
import UIKit

// MARK: - Wave Speed Indicator

struct WaveSpeedIndicator: View {
    let trend: GlucoseTrend
    
    @Environment(\.colorScheme) var colorScheme
    
    private var indicatorText: String {
        switch trend {
        case .risingFast, .fallingFast:
            return "Rapid change"
        case .rising, .falling:
            return "Moderate change"
        case .stable:
            return "Very stable"
        }
    }
    
    private var waveIcon: String {
        switch trend {
        case .risingFast, .fallingFast:
            return "waveform.path.ecg"
        case .rising, .falling:
            return "waveform"
        case .stable:
            return "waveform.path"
        }
    }
    
    var body: some View {
        HStack(spacing: 6) {
            Image(systemName: waveIcon)
                .font(DesignSystem.Typography.cardSubtitle)
                .foregroundColor(DesignSystem.Colors.textSecondary)
            
            Text(indicatorText)
                .font(DesignSystem.Typography.cardSubtitle)
                .foregroundColor(DesignSystem.Colors.textSecondary)
        }
    }
}

// MARK: - Status Info Row

struct OrbStatusInfoRow: View {
    let status: GlucoseStatus
    let timestamp: Date
    let changeValue: Int
    let changeTimeMinutes: Int
    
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
    
    private var changeText: String {
        let sign = changeValue >= 0 ? "+" : ""
        return "\(sign)\(changeValue)"
    }
    
    private var changeColor: Color {
        if changeValue > 15 {
            return DesignSystem.Colors.glucoseHigh
        } else if changeValue < -15 {
            return DesignSystem.Colors.blue
        } else {
            return DesignSystem.Colors.glucoseInRange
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
                    .font(.system(size: 14, weight: .semibold))
                    .foregroundColor(colorScheme == .dark ? .white.opacity(0.9) : DesignSystem.Colors.gray80)
            }
            
            // Separator
            Circle()
                .fill(colorScheme == .dark ? Color.white.opacity(0.3) : Color.black.opacity(0.2))
                .frame(width: 4, height: 4)
            
            // Timestamp
            HStack(spacing: 4) {
                Image(systemName: "clock")
                    .font(.system(size: 11))
                
                Text(timeAgoText)
                    .font(.system(size: 13, weight: .medium))
            }
            .foregroundColor(colorScheme == .dark ? .white.opacity(0.6) : DesignSystem.Colors.gray60)
            
            // Separator
            Circle()
                .fill(colorScheme == .dark ? Color.white.opacity(0.3) : Color.black.opacity(0.2))
                .frame(width: 4, height: 4)
            
            // Rate of change
            Text(changeText)
                .font(.system(size: 14, weight: .bold, design: .rounded))
                .foregroundColor(changeColor)
        }
    }
}

// MARK: - Premium Glass Background

struct PremiumOrbCardBackground: View {
    @Environment(\.colorScheme) var colorScheme
    
    var body: some View {
        RoundedRectangle(cornerRadius: 32)
            .fill(
                colorScheme == .dark
                    ? Color(red: 0.08, green: 0.08, blue: 0.10)
                    : Color.white
            )
            .overlay(
                RoundedRectangle(cornerRadius: 32)
                    .fill(
                        LinearGradient(
                            colors: [
                                colorScheme == .dark
                                    ? Color.white.opacity(0.08)
                                    : Color.white.opacity(0.9),
                                colorScheme == .dark
                                    ? Color.white.opacity(0.02)
                                    : Color.white.opacity(0.7)
                            ],
                            startPoint: .topLeading,
                            endPoint: .bottomTrailing
                        )
                    )
            )
            .overlay(
                RoundedRectangle(cornerRadius: 32)
                    .stroke(
                        LinearGradient(
                            colors: [
                                colorScheme == .dark
                                    ? Color.white.opacity(0.2)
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
                    ? Color.black.opacity(0.5)
                    : Color.black.opacity(0.08),
                radius: 24,
                x: 0,
                y: 12
            )
    }
}

// MARK: - Main Glucose Wave Orb Card

struct GlucoseWaveOrbCard: View {
    let glucoseValue: Int
    let trend: GlucoseTrend
    let timestamp: Date
    let changeValue: Int
    let changeTimeMinutes: Int
    var onOrbTap: (() -> Void)? = nil
    
    @Environment(\.colorScheme) var colorScheme
    
    private var status: GlucoseStatus {
        GlucoseStatus(value: glucoseValue)
    }
    
    private let orbSize: CGFloat = 200
    
    // Check if glucose is critical
    private var isCriticalLevel: Bool {
        glucoseValue > 300 || glucoseValue < 60
    }
    
    private var isWarningLevel: Bool {
        glucoseValue > 250 || glucoseValue < 70
    }
    
    var body: some View {
        VStack(spacing: 16) {
            // Header with critical alert indicator
            cardHeader
            
            // Critical alert banner (if applicable)
            if isCriticalLevel {
                criticalAlertBanner
            }
            
            // Floating Orb with Waves
            GlucoseWaveOrbView(
                glucoseValue: glucoseValue,
                trend: trend,
                size: orbSize,
                onTap: {
                    onOrbTap?()
                }
            )
            .padding(.vertical, 6)
            
            // Wave speed indicator
            WaveSpeedIndicator(trend: trend)
            
            // Status info row
            OrbStatusInfoRow(
                status: status,
                timestamp: timestamp,
                changeValue: changeValue,
                changeTimeMinutes: changeTimeMinutes
            )
            
            // Rate of change detail
            rateOfChangeDetail
        }
        .padding(.vertical, 20)
        .padding(.horizontal, 20)
        .background(PremiumOrbCardBackground())
    }
    
    // MARK: - Critical Alert Banner
    
    private var criticalAlertBanner: some View {
        HStack(spacing: 8) {
            Image(systemName: "exclamationmark.triangle.fill")
                .font(.system(size: 14, weight: .bold))
            
            Text(glucoseValue > 300 ? "CRITICAL HIGH" : "CRITICAL LOW")
                .font(.system(size: 12, weight: .bold))
            
            Spacer()
            
            Text("Seek attention")
                .font(.system(size: 11, weight: .medium))
        }
        .foregroundColor(.white)
        .padding(.horizontal, 16)
        .padding(.vertical, 10)
        .background(
            RoundedRectangle(cornerRadius: 12)
                .fill(status.primaryColor)
        )
        .overlay(
            RoundedRectangle(cornerRadius: 12)
                .stroke(Color.white.opacity(0.3), lineWidth: 1)
        )
    }
    
    // MARK: - Card Header
    
    private var cardHeader: some View {
        HStack {
            VStack(alignment: .leading, spacing: 4) {
                Text("Current Glucose")
                    .font(.system(size: 13, weight: .medium))
                    .foregroundColor(colorScheme == .dark ? .white.opacity(0.5) : DesignSystem.Colors.gray60)
                
                Text("Real-Time Monitor")
                    .font(.system(size: 11, weight: .regular))
                    .foregroundColor(colorScheme == .dark ? .white.opacity(0.35) : DesignSystem.Colors.gray40)
            }
            
            Spacer()
            
            // Live indicator with pulse animation
            LiveIndicatorBadge(isWarning: isWarningLevel, isCritical: isCriticalLevel)
        }
    }
    
    // MARK: - Rate of Change Detail
    
    private var rateOfChangeDetail: some View {
        HStack(spacing: 8) {
            Image(systemName: changeValue >= 0 ? "arrow.up.right" : "arrow.down.right")
                .font(.system(size: 12, weight: .semibold))
                .foregroundColor(changeValue >= 0 ? Color(red: 1.0, green: 0.58, blue: 0.0) : Color(red: 0.29, green: 0.53, blue: 0.91))
            
            Text("\(abs(changeValue)) mg/dL in last \(changeTimeMinutes) min")
                .font(.system(size: 13, weight: .medium))
                .foregroundColor(colorScheme == .dark ? .white.opacity(0.6) : DesignSystem.Colors.gray60)
        }
        .padding(.horizontal, 16)
        .padding(.vertical, 10)
        .background(
            Capsule()
                .fill(colorScheme == .dark ? Color.white.opacity(0.08) : Color.black.opacity(0.04))
        )
    }
}

// MARK: - Live Indicator Badge

struct LiveIndicatorBadge: View {
    let isWarning: Bool
    let isCritical: Bool
    
    @State private var pulseScale: CGFloat = 1.0
    @State private var pulseOpacity: Double = 0.4
    
    private var indicatorColor: Color {
        if isCritical {
            return Color(red: 1.0, green: 0.23, blue: 0.19) // Red
        } else if isWarning {
            return Color(red: 1.0, green: 0.58, blue: 0.0) // Orange
        } else {
            return Color(red: 0.20, green: 0.78, blue: 0.35) // Green
        }
    }
    
    private var labelText: String {
        if isCritical {
            return "ALERT"
        } else if isWarning {
            return "WATCH"
        } else {
            return "LIVE"
        }
    }
    
    var body: some View {
        HStack(spacing: 6) {
            ZStack {
                // Pulsing ring
                Circle()
                    .stroke(indicatorColor.opacity(pulseOpacity), lineWidth: 2)
                    .frame(width: 8 * pulseScale, height: 8 * pulseScale)
                
                // Core dot
                Circle()
                    .fill(indicatorColor)
                    .frame(width: 8, height: 8)
            }
            
            Text(labelText)
                .font(.system(size: 10, weight: .bold))
                .foregroundColor(indicatorColor)
        }
        .padding(.horizontal, 10)
        .padding(.vertical, 5)
        .background(
            Capsule()
                .fill(indicatorColor.opacity(0.15))
        )
        .overlay(
            Capsule()
                .stroke(indicatorColor.opacity(isCritical ? 0.5 : 0.2), lineWidth: 1)
        )
        .onAppear {
            let duration = isCritical ? 0.6 : (isWarning ? 1.0 : 1.5)
            withAnimation(
                .easeInOut(duration: duration)
                .repeatForever(autoreverses: true)
            ) {
                pulseScale = isCritical ? 2.5 : (isWarning ? 2.0 : 1.8)
                pulseOpacity = 0
            }
        }
    }
}

// MARK: - Compact Wave Orb Card (For smaller spaces)

struct CompactWaveOrbCard: View {
    let glucoseValue: Int
    let trend: GlucoseTrend
    let timestamp: Date
    
    @Environment(\.colorScheme) var colorScheme
    
    private var status: GlucoseStatus {
        GlucoseStatus(value: glucoseValue)
    }
    
    private let orbSize: CGFloat = 140
    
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
        HStack(spacing: 20) {
            // Compact Orb
            GlucoseWaveOrbView(
                glucoseValue: glucoseValue,
                trend: trend,
                size: orbSize
            )
            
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
                
                // Wave indicator
                WaveSpeedIndicator(trend: trend)
                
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
        .background(PremiumOrbCardBackground())
    }
}

// MARK: - Previews

#Preview("Wave Orb Card - Optimal") {
    ScrollView {
        VStack(spacing: 20) {
            GlucoseWaveOrbCard(
                glucoseValue: 95,
                trend: .stable,
                timestamp: Date().addingTimeInterval(-120),
                changeValue: 3,
                changeTimeMinutes: 30
            )
            .padding(.horizontal, 16)
        }
        .padding(.vertical, 20)
    }
    .background(Color(red: 0.05, green: 0.05, blue: 0.07))
}

#Preview("Wave Orb Card - Rising") {
    ScrollView {
        VStack(spacing: 20) {
            GlucoseWaveOrbCard(
                glucoseValue: 142,
                trend: .rising,
                timestamp: Date().addingTimeInterval(-180),
                changeValue: 18,
                changeTimeMinutes: 30
            )
            .padding(.horizontal, 16)
        }
        .padding(.vertical, 20)
    }
    .background(Color(red: 0.05, green: 0.05, blue: 0.07))
}

#Preview("Wave Orb Card - High Fast") {
    ScrollView {
        VStack(spacing: 20) {
            GlucoseWaveOrbCard(
                glucoseValue: 198,
                trend: .risingFast,
                timestamp: Date().addingTimeInterval(-60),
                changeValue: 32,
                changeTimeMinutes: 15
            )
            .padding(.horizontal, 16)
        }
        .padding(.vertical, 20)
    }
    .background(Color(red: 0.05, green: 0.05, blue: 0.07))
}

#Preview("Wave Orb Card - Low") {
    ScrollView {
        VStack(spacing: 20) {
            GlucoseWaveOrbCard(
                glucoseValue: 58,
                trend: .fallingFast,
                timestamp: Date().addingTimeInterval(-60),
                changeValue: -25,
                changeTimeMinutes: 15
            )
            .padding(.horizontal, 16)
        }
        .padding(.vertical, 20)
    }
    .background(Color(red: 0.05, green: 0.05, blue: 0.07))
}

#Preview("Wave Orb Card - Critical High") {
    ScrollView {
        VStack(spacing: 20) {
            GlucoseWaveOrbCard(
                glucoseValue: 320,
                trend: .risingFast,
                timestamp: Date().addingTimeInterval(-30),
                changeValue: 45,
                changeTimeMinutes: 15
            )
            .padding(.horizontal, 16)
        }
        .padding(.vertical, 20)
    }
    .background(Color(red: 0.05, green: 0.05, blue: 0.07))
}

#Preview("Wave Orb Card - Critical Low") {
    ScrollView {
        VStack(spacing: 20) {
            GlucoseWaveOrbCard(
                glucoseValue: 52,
                trend: .fallingFast,
                timestamp: Date().addingTimeInterval(-30),
                changeValue: -35,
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
            CompactWaveOrbCard(
                glucoseValue: 118,
                trend: .stable,
                timestamp: Date().addingTimeInterval(-300)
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
            GlucoseWaveOrbCard(
                glucoseValue: 112,
                trend: .stable,
                timestamp: Date().addingTimeInterval(-240),
                changeValue: 5,
                changeTimeMinutes: 30
            )
            .padding(.horizontal, 16)
            
            CompactWaveOrbCard(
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
