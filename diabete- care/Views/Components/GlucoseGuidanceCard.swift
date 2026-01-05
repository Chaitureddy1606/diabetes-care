//
//  GlucoseGuidanceCard.swift
//  diabete- care
//
//  Real-Time Glucose Guidance Card with Glassmorphic Design
//  
//  Features:
//  - Dynamic guidance based on glucose state and patterns
//  - Calming, non-panic messaging
//  - Actionable steps with icons
//  - Collapsible/expandable states
//  - Color-coded severity levels
//  - Smooth animations
//  - Light/Dark mode adaptive
//
//  Design:
//  ┌─────────────────────────────────────────┐
//  │ ⚠️ GLUCOSE ALERT - ACTION NEEDED        │
//  │ ┌─────────────────────────────────────┐ │
//  │ │ Your glucose is rising rapidly (+45) │ │
//  │ │ Current: 245 mg/dL • High           │ │
//  │ │                                     │ │
//  │ │ 📋 WHAT TO DO NOW:                  │ │
//  │ │ • Check for ketones                 │ │
//  │ │ • Drink water                       │ │
//  │ │ • Take correction dose (X units)    │ │
//  │ │ • Wait 15 min, recheck              │ │
//  │ └─────────────────────────────────────┘ │
//  └─────────────────────────────────────────┘
//

import SwiftUI

// MARK: - Glucose Guidance Card

struct GlucoseGuidanceCard: View {
    let guidance: GuidanceResult
    let isExpanded: Bool
    let onToggleExpand: () -> Void
    
    @Environment(\.colorScheme) var colorScheme
    @State private var pulseAnimation: Bool = false
    
    private var shouldPulse: Bool {
        guidance.level == .urgent || guidance.level == .warning
    }
    
    var body: some View {
        VStack(spacing: 0) {
            // Header (always visible)
            headerSection
            
            // Expandable content
            if isExpanded {
                expandedContent
                    .transition(.opacity.combined(with: .move(edge: .top)))
            }
        }
        .background(cardBackground)
        .clipShape(RoundedRectangle(cornerRadius: 24))
        .overlay(cardBorder)
        .shadow(
            color: guidance.level.primaryColor.opacity(shouldPulse ? (pulseAnimation ? 0.3 : 0.15) : 0.1),
            radius: shouldPulse ? (pulseAnimation ? 16 : 8) : 8,
            x: 0,
            y: 4
        )
        .animation(.easeInOut(duration: 0.3), value: isExpanded)
        .onAppear {
            if shouldPulse {
                withAnimation(.easeInOut(duration: 1.2).repeatForever(autoreverses: true)) {
                    pulseAnimation = true
                }
            }
        }
    }
    
    // MARK: - Header Section
    
    private var headerSection: some View {
        Button(action: onToggleExpand) {
            HStack(spacing: 12) {
                // Status icon with glow
                ZStack {
                    // Glow effect
                    Circle()
                        .fill(guidance.level.primaryColor.opacity(0.3))
                        .frame(width: 44, height: 44)
                        .blur(radius: 8)
                    
                    // Icon background
                    Circle()
                        .fill(guidance.level.primaryColor.opacity(0.15))
                        .frame(width: 40, height: 40)
                    
                    Image(systemName: guidance.level.headerIcon)
                        .font(.system(size: 18, weight: .semibold))
                        .foregroundColor(guidance.level.primaryColor)
                }
                
                // Title and subtitle
                VStack(alignment: .leading, spacing: DesignSystem.Spacing.labelValueSpacing) {
                    Text(guidance.level.headerTitle)
                        .font(DesignSystem.Typography.statLabel)
                        .foregroundColor(DesignSystem.Colors.textPrimary)
                    
                    Text(guidance.subheadline)
                        .font(DesignSystem.Typography.listItemSubtitle)
                        .foregroundColor(guidance.level.primaryColor)
                }
                
                Spacer()
                
                // Expand/collapse indicator
                Image(systemName: isExpanded ? "chevron.up" : "chevron.down")
                    .font(DesignSystem.Typography.listItemSubtitle)
                    .foregroundColor(DesignSystem.Colors.textTertiary)
                    .rotationEffect(.degrees(isExpanded ? 0 : 0))
            }
            .padding(.horizontal, 16)
            .padding(.vertical, 14)
        }
        .buttonStyle(PlainButtonStyle())
    }
    
    // MARK: - Expanded Content
    
    private var expandedContent: some View {
        VStack(alignment: .leading, spacing: 16) {
            // Divider
            Rectangle()
                .fill(DesignSystem.Colors.divider)
                .frame(height: 1)
                .padding(.horizontal, DesignSystem.Spacing.md)
            
            // Headline message
            if !guidance.headline.isEmpty {
                Text(guidance.headline)
                    .font(DesignSystem.Typography.body)
                    .foregroundColor(DesignSystem.Colors.textPrimary)
                    .padding(.horizontal, DesignSystem.Spacing.md)
            }
            
            // Predicted trend warning
            if let predictedTrend = guidance.predictedTrend {
                HStack(spacing: 8) {
                    Image(systemName: "waveform.path.ecg")
                        .font(.system(size: 12, weight: .medium))
                    
                    Text(predictedTrend)
                        .font(.system(size: 12, weight: .medium))
                }
                .foregroundColor(guidance.level.primaryColor)
                .padding(.horizontal, 12)
                .padding(.vertical, 8)
                .background(
                    RoundedRectangle(cornerRadius: 8)
                        .fill(guidance.level.primaryColor.opacity(0.1))
                )
                .padding(.horizontal, 16)
            }
            
            // Actions section
            if !guidance.actions.isEmpty {
                VStack(alignment: .leading, spacing: 12) {
                    // Section header
                    HStack(spacing: 6) {
                        Image(systemName: "list.bullet.clipboard.fill")
                            .font(.system(size: 12, weight: .semibold))
                        
                        Text("WHAT TO DO NOW")
                            .font(.system(size: 11, weight: .bold))
                            .tracking(0.5)
                    }
                    .foregroundColor(colorScheme == .dark ? .white.opacity(0.5) : DesignSystem.Colors.gray60)
                    .padding(.horizontal, 16)
                    
                    // Action items
                    VStack(spacing: 10) {
                        ForEach(guidance.actions) { action in
                            GuidanceActionRow(action: action)
                        }
                    }
                    .padding(.horizontal, 16)
                }
            }
            
            // Contextual note
            if let contextNote = guidance.contextualNote {
                HStack(spacing: 8) {
                    Image(systemName: "info.circle.fill")
                        .font(.system(size: 12))
                    
                    Text(contextNote)
                        .font(.system(size: 12, weight: .regular))
                }
                .foregroundColor(colorScheme == .dark ? .white.opacity(0.5) : DesignSystem.Colors.gray60)
                .padding(.horizontal, 16)
            }
            
            // Reassurance message
            reassuranceSection
                .padding(.horizontal, 16)
                .padding(.bottom, 16)
        }
    }
    
    // MARK: - Reassurance Section
    
    private var reassuranceSection: some View {
        HStack(spacing: 10) {
            Image(systemName: "heart.fill")
                .font(.system(size: 14))
                .foregroundColor(Color(red: 0.20, green: 0.78, blue: 0.35))
            
            Text(guidance.reassuranceMessage)
                .font(.system(size: 13, weight: .medium))
                .foregroundColor(colorScheme == .dark ? .white.opacity(0.7) : DesignSystem.Colors.gray60)
                .fixedSize(horizontal: false, vertical: true)
        }
        .padding(12)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(
            RoundedRectangle(cornerRadius: 12)
                .fill(Color(red: 0.20, green: 0.78, blue: 0.35).opacity(0.08))
        )
        .overlay(
            RoundedRectangle(cornerRadius: 12)
                .stroke(Color(red: 0.20, green: 0.78, blue: 0.35).opacity(0.2), lineWidth: 1)
        )
    }
    
    // MARK: - Card Background
    
    private var cardBackground: some View {
        ZStack {
            // Base glassmorphic background
            RoundedRectangle(cornerRadius: 24)
                .fill(
                    colorScheme == .dark
                        ? Color(red: 0.08, green: 0.08, blue: 0.10)
                        : Color.white
                )
            
            // Gradient overlay based on level
            RoundedRectangle(cornerRadius: 24)
                .fill(
                    LinearGradient(
                        colors: [
                            guidance.level.primaryColor.opacity(colorScheme == .dark ? 0.15 : 0.08),
                            colorScheme == .dark ? Color.white.opacity(0.02) : Color.white.opacity(0.5)
                        ],
                        startPoint: .topLeading,
                        endPoint: .bottomTrailing
                    )
                )
        }
    }
    
    // MARK: - Card Border
    
    private var cardBorder: some View {
        RoundedRectangle(cornerRadius: 24)
            .stroke(
                LinearGradient(
                    colors: [
                        guidance.level.primaryColor.opacity(0.4),
                        guidance.level.primaryColor.opacity(0.1)
                    ],
                    startPoint: .topLeading,
                    endPoint: .bottomTrailing
                ),
                lineWidth: 1
            )
    }
}

// MARK: - Guidance Action Row

struct GuidanceActionRow: View {
    let action: GuidanceAction
    
    @Environment(\.colorScheme) var colorScheme
    
    var body: some View {
        HStack(alignment: .top, spacing: 12) {
            // Icon
            ZStack {
                Circle()
                    .fill(action.iconColor.opacity(0.12))
                    .frame(width: 32, height: 32)
                
                Image(systemName: action.icon)
                    .font(.system(size: 14, weight: .medium))
                    .foregroundColor(action.iconColor)
            }
            
            // Content
            VStack(alignment: .leading, spacing: 2) {
                Text(action.title)
                    .font(.system(size: 14, weight: .semibold))
                    .foregroundColor(colorScheme == .dark ? .white : DesignSystem.Colors.gray80)
                
                Text(action.description)
                    .font(.system(size: 12, weight: .regular))
                    .foregroundColor(colorScheme == .dark ? .white.opacity(0.6) : DesignSystem.Colors.gray60)
                    .fixedSize(horizontal: false, vertical: true)
            }
            
            Spacer()
        }
        .padding(10)
        .background(
            RoundedRectangle(cornerRadius: 12)
                .fill(colorScheme == .dark ? Color.white.opacity(0.05) : Color.black.opacity(0.02))
        )
    }
}

// MARK: - Compact Guidance Card (Collapsed State)

struct CompactGuidanceCard: View {
    let guidance: GuidanceResult
    let onTap: () -> Void
    
    @Environment(\.colorScheme) var colorScheme
    @State private var pulseAnimation: Bool = false
    
    private var shouldPulse: Bool {
        guidance.level == .urgent || guidance.level == .warning
    }
    
    var body: some View {
        Button(action: onTap) {
            HStack(spacing: 12) {
                // Status indicator
                ZStack {
                    if shouldPulse {
                        Circle()
                            .fill(guidance.level.primaryColor.opacity(pulseAnimation ? 0.4 : 0.2))
                            .frame(width: 36, height: 36)
                    }
                    
                    Circle()
                        .fill(guidance.level.primaryColor.opacity(0.15))
                        .frame(width: 32, height: 32)
                    
                    Image(systemName: guidance.level.headerIcon)
                        .font(.system(size: 14, weight: .semibold))
                        .foregroundColor(guidance.level.primaryColor)
                }
                
                // Message
                VStack(alignment: .leading, spacing: 2) {
                    Text(guidance.level.headerTitle)
                        .font(.system(size: 14, weight: .semibold))
                        .foregroundColor(colorScheme == .dark ? .white : DesignSystem.Colors.gray80)
                    
                    Text(guidance.subheadline)
                        .font(.system(size: 12, weight: .medium))
                        .foregroundColor(guidance.level.primaryColor)
                }
                
                Spacer()
                
                // Tap indicator
                Image(systemName: "chevron.right")
                    .font(.system(size: 12, weight: .semibold))
                    .foregroundColor(colorScheme == .dark ? .white.opacity(0.4) : DesignSystem.Colors.gray40)
            }
            .padding(14)
            .background(
                RoundedRectangle(cornerRadius: 16)
                    .fill(
                        colorScheme == .dark
                            ? Color.white.opacity(0.05)
                            : Color.white
                    )
            )
            .overlay(
                RoundedRectangle(cornerRadius: 16)
                    .stroke(guidance.level.primaryColor.opacity(0.2), lineWidth: 1)
            )
            .shadow(
                color: guidance.level.primaryColor.opacity(shouldPulse ? 0.15 : 0.05),
                radius: 8,
                x: 0,
                y: 4
            )
        }
        .buttonStyle(PlainButtonStyle())
        .onAppear {
            if shouldPulse {
                withAnimation(.easeInOut(duration: 1.0).repeatForever(autoreverses: true)) {
                    pulseAnimation = true
                }
            }
        }
    }
}

// MARK: - Stable State Card (Minimal)

struct StableGuidanceCard: View {
    let guidance: GuidanceResult
    var timeInRangePercent: Int = 70
    
    @Environment(\.colorScheme) var colorScheme
    
    var body: some View {
        HStack(spacing: 10) {
            // Green checkmark
            ZStack {
                Circle()
                    .fill(Color(red: 0.20, green: 0.78, blue: 0.35).opacity(0.15))
                    .frame(width: 28, height: 28)
                
                Image(systemName: "checkmark")
                    .font(.system(size: 12, weight: .bold))
                    .foregroundColor(Color(red: 0.20, green: 0.78, blue: 0.35))
            }
            
            Text(guidance.headline)
                .font(.system(size: 14, weight: .medium))
                .foregroundColor(colorScheme == .dark ? .white.opacity(0.8) : DesignSystem.Colors.gray80)
            
            Spacer()
            
            // Time in range badge
            HStack(spacing: 4) {
                Image(systemName: "chart.pie.fill")
                    .font(.system(size: 10))
                
                Text("\(timeInRangePercent)% TIR")
                    .font(.system(size: 11, weight: .semibold))
            }
            .foregroundColor(Color(red: 0.20, green: 0.78, blue: 0.35))
            .padding(.horizontal, 8)
            .padding(.vertical, 4)
            .background(
                Capsule()
                    .fill(Color(red: 0.20, green: 0.78, blue: 0.35).opacity(0.12))
            )
        }
        .padding(12)
        .background(
            RoundedRectangle(cornerRadius: 14)
                .fill(
                    colorScheme == .dark
                        ? Color.white.opacity(0.05)
                        : Color.white
                )
        )
        .overlay(
            RoundedRectangle(cornerRadius: 14)
                .stroke(Color(red: 0.20, green: 0.78, blue: 0.35).opacity(0.2), lineWidth: 1)
        )
    }
}

// MARK: - Previews

#Preview("Urgent - Critical High") {
    ScrollView {
        VStack(spacing: 20) {
            GlucoseGuidanceCard(
                guidance: GuidanceResult(
                    level: .urgent,
                    headline: "Your glucose needs attention",
                    subheadline: "Current: 285 mg/dL • Very High",
                    actions: [
                        GuidanceAction(priority: 1, icon: "testtube.2", title: "Check for ketones", description: "Use ketone strips if available", actionType: .immediate),
                        GuidanceAction(priority: 2, icon: "pills.fill", title: "Take correction dose", description: "If prescribed by your doctor", actionType: .immediate),
                        GuidanceAction(priority: 3, icon: "drop.fill", title: "Drink plenty of water", description: "Stay well hydrated", actionType: .immediate)
                    ],
                    reassuranceMessage: "Follow your care plan. Contact your doctor if no improvement in 2 hours.",
                    contextualNote: nil,
                    predictedTrend: "Rising rapidly - take action now"
                ),
                isExpanded: true,
                onToggleExpand: {}
            )
            .padding(.horizontal, 16)
        }
        .padding(.vertical, 20)
    }
    .background(Color(red: 0.05, green: 0.05, blue: 0.07))
}

#Preview("Warning - High") {
    ScrollView {
        VStack(spacing: 20) {
            GlucoseGuidanceCard(
                guidance: GuidanceResult(
                    level: .warning,
                    headline: "Your glucose is high",
                    subheadline: "Current: 198 mg/dL • Needs attention",
                    actions: [
                        GuidanceAction(priority: 1, icon: "pills.fill", title: "Check medication", description: "Ensure you haven't missed a dose", actionType: .immediate),
                        GuidanceAction(priority: 2, icon: "drop.fill", title: "Drink water", description: "Hydration helps lower glucose", actionType: .immediate),
                        GuidanceAction(priority: 3, icon: "figure.walk", title: "Light walk", description: "10-15 minutes of gentle activity", actionType: .lifestyle)
                    ],
                    reassuranceMessage: "With these steps, you'll see improvement soon.",
                    contextualNote: nil,
                    predictedTrend: nil
                ),
                isExpanded: true,
                onToggleExpand: {}
            )
            .padding(.horizontal, 16)
        }
        .padding(.vertical, 20)
    }
    .background(Color(red: 0.05, green: 0.05, blue: 0.07))
}

#Preview("Stable - Optimal") {
    ScrollView {
        VStack(spacing: 20) {
            GlucoseGuidanceCard(
                guidance: GuidanceResult(
                    level: .stable,
                    headline: "You're doing great!",
                    subheadline: "Current: 105 mg/dL • Optimal range",
                    actions: [
                        GuidanceAction(priority: 1, icon: "checkmark.seal.fill", title: "Keep up the good work", description: "Your current routine is working well", actionType: .reassurance)
                    ],
                    reassuranceMessage: "Your glucose is in a healthy range. Keep it up!",
                    contextualNote: "Stable and steady",
                    predictedTrend: nil
                ),
                isExpanded: true,
                onToggleExpand: {}
            )
            .padding(.horizontal, 16)
            
            StableGuidanceCard(
                guidance: GuidanceResult(
                    level: .stable,
                    headline: "You're doing great!",
                    subheadline: "Current: 105 mg/dL • Optimal range",
                    actions: [],
                    reassuranceMessage: "Your glucose is in a healthy range.",
                    contextualNote: nil,
                    predictedTrend: nil
                )
            )
            .padding(.horizontal, 16)
        }
        .padding(.vertical, 20)
    }
    .background(Color(red: 0.05, green: 0.05, blue: 0.07))
}

#Preview("Watch - Elevated") {
    ScrollView {
        VStack(spacing: 20) {
            GlucoseGuidanceCard(
                guidance: GuidanceResult(
                    level: .watch,
                    headline: "Slightly elevated",
                    subheadline: "Current: 155 mg/dL • Above target",
                    actions: [
                        GuidanceAction(priority: 1, icon: "drop.fill", title: "Stay hydrated", description: "Drink water to help process glucose", actionType: .lifestyle),
                        GuidanceAction(priority: 2, icon: "figure.walk", title: "Light activity helps", description: "A short walk can lower glucose", actionType: .lifestyle)
                    ],
                    reassuranceMessage: "This often returns to normal within 2 hours after meals.",
                    contextualNote: "Normal after Post-Lunch",
                    predictedTrend: nil
                ),
                isExpanded: true,
                onToggleExpand: {}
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
            GlucoseGuidanceCard(
                guidance: GuidanceResult(
                    level: .warning,
                    headline: "Your glucose is high",
                    subheadline: "Current: 198 mg/dL • Needs attention",
                    actions: [
                        GuidanceAction(priority: 1, icon: "pills.fill", title: "Check medication", description: "Ensure you haven't missed a dose", actionType: .immediate),
                        GuidanceAction(priority: 2, icon: "drop.fill", title: "Drink water", description: "Hydration helps lower glucose", actionType: .immediate)
                    ],
                    reassuranceMessage: "With these steps, you'll see improvement soon.",
                    contextualNote: nil,
                    predictedTrend: nil
                ),
                isExpanded: true,
                onToggleExpand: {}
            )
            .padding(.horizontal, 16)
        }
        .padding(.vertical, 20)
    }
    .background(Color(red: 0.96, green: 0.96, blue: 0.98))
    .preferredColorScheme(.light)
}
