//
//  GlassCards.swift
//  diabete- care
//
//  DEPRECATED: Glass card styles - use .bevelCard() instead
//  These components are kept for backwards compatibility but should be
//  migrated to Bevel-style cards for consistent app-wide styling.
//
//  NOTE: All new components should use .bevelCard() modifier from DesignSystem.swift
//

import SwiftUI

// MARK: - Glass Intensity Levels

enum GlassIntensity {
    case subtle     // 3% opacity, 10px blur - for backgrounds
    case light      // 5% opacity, 15px blur - for stats cards
    case medium     // 8% opacity, 20px blur - for action cards
    case strong     // 12% opacity, 25px blur - for elevated cards
    case elevated   // 15% opacity, 30px blur - for modals
    
    var opacity: Double {
        switch self {
        case .subtle: return 0.03
        case .light: return 0.05
        case .medium: return 0.08
        case .strong: return 0.12
        case .elevated: return 0.15
        }
    }
    
    var blur: CGFloat {
        switch self {
        case .subtle: return 10
        case .light: return 15
        case .medium: return 20
        case .strong: return 25
        case .elevated: return 30
        }
    }
    
    var borderOpacity: Double {
        switch self {
        case .subtle: return 0.05
        case .light: return 0.08
        case .medium: return 0.10
        case .strong: return 0.12
        case .elevated: return 0.15
        }
    }
}

// MARK: - Glass Card Modifier

struct GlassCardModifier: ViewModifier {
    let intensity: GlassIntensity
    let cornerRadius: CGFloat
    let borderColor: Color?
    
    @Environment(\.colorScheme) var colorScheme
    
    init(intensity: GlassIntensity = .light, cornerRadius: CGFloat = 20, borderColor: Color? = nil) {
        self.intensity = intensity
        self.cornerRadius = cornerRadius
        self.borderColor = borderColor
    }
    
    func body(content: Content) -> some View {
        content
            .background(
                ZStack {
                    // Base background
                    RoundedRectangle(cornerRadius: cornerRadius)
                        .fill(
                            colorScheme == .dark
                                ? Color.white.opacity(intensity.opacity)
                                : Color.black.opacity(intensity.opacity * 0.5)
                        )
                    
                    // Blur effect simulation (using gradient)
                    RoundedRectangle(cornerRadius: cornerRadius)
                        .fill(DesignSystem.Colors.cardSurface)
                }
            )
            .overlay(
                RoundedRectangle(cornerRadius: cornerRadius)
                    .stroke(
                        borderColor ?? DesignSystem.Colors.divider,
                        lineWidth: 1
                    )
            )
            .shadow(
                color: DesignSystem.Colors.cardShadow,
                radius: DesignSystem.Shadows.medium.radius,
                x: 0,
                y: DesignSystem.Shadows.medium.y
            )
    }
}

extension View {
    /// DEPRECATED: Use .bevelCard() instead for consistent Bevel-style design
    @available(*, deprecated, message: "Use .bevelCard() instead for consistent Bevel-style design")
    func glassCard(
        intensity: GlassIntensity = .light,
        cornerRadius: CGFloat = 20,
        borderColor: Color? = nil
    ) -> some View {
        modifier(GlassCardModifier(intensity: intensity, cornerRadius: cornerRadius, borderColor: borderColor))
    }
}

// MARK: - Glass Stat Card

struct GlassStatCard: View {
    let title: String
    let value: String
    let subtitle: String?
    let icon: String?
    let accentColor: Color?
    
    @Environment(\.colorScheme) var colorScheme
    
    init(
        title: String,
        value: String,
        subtitle: String? = nil,
        icon: String? = nil,
        accentColor: Color? = nil
    ) {
        self.title = title
        self.value = value
        self.subtitle = subtitle
        self.icon = icon
        self.accentColor = accentColor
    }
    
    var body: some View {
        VStack(spacing: DesignSystem.Spacing.sm) {
            // Icon (optional)
            if let icon = icon {
                Image(systemName: icon)
                    .font(.system(size: 16, weight: .medium))
                    .foregroundColor(accentColor ?? DesignSystem.Colors.textSecondary)
            }
            
            // Value
            Text(value)
                .font(DesignSystem.Typography.statValueMedium)
                .foregroundColor(DesignSystem.Colors.textPrimary)
            
            // Title
            Text(title)
                .font(DesignSystem.Typography.cardSubtitle)
                .foregroundColor(DesignSystem.Colors.textSecondary)
            
            // Subtitle (optional)
            if let subtitle = subtitle {
                Text(subtitle)
                    .font(DesignSystem.Typography.smallCaption)
                    .foregroundColor(DesignSystem.Colors.textTertiary)
            }
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, DesignSystem.Spacing.md)
        .padding(.horizontal, DesignSystem.Spacing.listItemSpacing)
        .bevelCard()
    }
}

// MARK: - Glass Stats Row

struct GlassStatsRow: View {
    let stats: [(title: String, value: String, icon: String?, color: Color?)]
    
    var body: some View {
        HStack(spacing: 12) {
            ForEach(Array(stats.enumerated()), id: \.offset) { _, stat in
                GlassStatCard(
                    title: stat.title,
                    value: stat.value,
                    icon: stat.icon,
                    accentColor: stat.color
                )
            }
        }
    }
}

// MARK: - Glass Action Button

struct GlassActionButton: View {
    let icon: String
    let title: String
    let action: () -> Void
    
    @Environment(\.colorScheme) var colorScheme
    @State private var isPressed = false
    
    var body: some View {
        Button(action: {
            let impactFeedback = UIImpactFeedbackGenerator(style: .light)
            impactFeedback.impactOccurred()
            action()
        }) {
            VStack(spacing: DesignSystem.Spacing.iconTextSpacing) {
                ZStack {
                    Circle()
                        .fill(DesignSystem.Colors.cardInner)
                        .frame(width: 48, height: 48)
                    
                    Image(systemName: icon)
                        .font(.system(size: 20, weight: .semibold))
                        .foregroundColor(DesignSystem.Colors.textPrimary)
                }
                
                Text(title)
                    .font(DesignSystem.Typography.cardSubtitle)
                    .foregroundColor(DesignSystem.Colors.textSecondary)
            }
            .frame(maxWidth: .infinity)
            .padding(.vertical, DesignSystem.Spacing.md)
            .bevelCard()
            .scaleEffect(isPressed ? 0.95 : 1.0)
        }
        .buttonStyle(PlainButtonStyle())
        .pressEvents {
            withAnimation(.easeInOut(duration: 0.1)) {
                isPressed = true
            }
        } onRelease: {
            withAnimation(.easeInOut(duration: 0.1)) {
                isPressed = false
            }
        }
    }
}

// Press Events Modifier
struct PressEventsModifier: ViewModifier {
    var onPress: () -> Void
    var onRelease: () -> Void
    
    func body(content: Content) -> some View {
        content
            .simultaneousGesture(
                DragGesture(minimumDistance: 0)
                    .onChanged { _ in onPress() }
                    .onEnded { _ in onRelease() }
            )
    }
}

extension View {
    func pressEvents(onPress: @escaping () -> Void, onRelease: @escaping () -> Void) -> some View {
        modifier(PressEventsModifier(onPress: onPress, onRelease: onRelease))
    }
}

// MARK: - Glass Quick Actions Row

struct GlassQuickActionsRow: View {
    let actions: [(icon: String, title: String, action: () -> Void)]
    
    var body: some View {
        HStack(spacing: 12) {
            ForEach(Array(actions.enumerated()), id: \.offset) { _, actionItem in
                GlassActionButton(
                    icon: actionItem.icon,
                    title: actionItem.title,
                    action: actionItem.action
                )
            }
        }
    }
}

// MARK: - Glass Timeline Event Card

struct GlassTimelineEventCard: View {
    let icon: String
    let iconColor: Color
    let time: String
    let title: String
    let subtitle: String
    let impactValue: String?
    let impactIsPositive: Bool
    let accentBorderColor: Color?
    
    @Environment(\.colorScheme) var colorScheme
    
    init(
        icon: String,
        iconColor: Color,
        time: String,
        title: String,
        subtitle: String,
        impactValue: String? = nil,
        impactIsPositive: Bool = true,
        accentBorderColor: Color? = nil
    ) {
        self.icon = icon
        self.iconColor = iconColor
        self.time = time
        self.title = title
        self.subtitle = subtitle
        self.impactValue = impactValue
        self.impactIsPositive = impactIsPositive
        self.accentBorderColor = accentBorderColor
    }
    
    var body: some View {
        HStack(spacing: 0) {
            // Accent border (optional)
            if let accentColor = accentBorderColor {
                Rectangle()
                    .fill(accentColor)
                    .frame(width: 4)
            }
            
            HStack(spacing: 14) {
                // Icon
                ZStack {
                    Circle()
                        .fill(iconColor.opacity(0.15))
                        .frame(width: 40, height: 40)
                    
                    Image(systemName: icon)
                        .font(.system(size: 16, weight: .semibold))
                        .foregroundColor(iconColor)
                }
                
                // Content
                VStack(alignment: .leading, spacing: 4) {
                    Text(time)
                        .font(.system(size: 12, weight: .medium))
                        .foregroundColor(colorScheme == .dark ? .white.opacity(0.5) : DesignSystem.Colors.gray40)
                    
                    Text(title)
                        .font(.system(size: 16, weight: .semibold))
                        .foregroundColor(colorScheme == .dark ? .white : DesignSystem.Colors.gray80)
                    
                    Text(subtitle)
                        .font(.system(size: 14, weight: .regular))
                        .foregroundColor(colorScheme == .dark ? .white.opacity(0.7) : DesignSystem.Colors.gray60)
                }
                
                Spacer()
                
                // Impact value (optional)
                if let impact = impactValue {
                    VStack(alignment: .trailing, spacing: 2) {
                        HStack(spacing: 2) {
                            Image(systemName: impactIsPositive ? "arrow.up.right" : "arrow.down.right")
                                .font(.system(size: 12, weight: .semibold))
                            
                            Text(impact)
                                .font(.system(size: 14, weight: .semibold))
                        }
                        .foregroundColor(impactIsPositive ? Color(red: 1.0, green: 0.58, blue: 0.0) : Color(red: 0.20, green: 0.78, blue: 0.35))
                        
                        Text("mg/dL")
                            .font(.system(size: 10, weight: .regular))
                            .foregroundColor(colorScheme == .dark ? .white.opacity(0.4) : DesignSystem.Colors.gray40)
                    }
                }
            }
            .padding(16)
        }
        .background(
            RoundedRectangle(cornerRadius: accentBorderColor != nil ? 0 : 16)
                .fill(
                    colorScheme == .dark
                        ? Color.white.opacity(0.05)
                        : Color.white
                )
        )
        .clipShape(RoundedRectangle(cornerRadius: 16))
        .overlay(
            RoundedRectangle(cornerRadius: 16)
                .stroke(
                    colorScheme == .dark
                        ? Color.white.opacity(0.08)
                        : Color.black.opacity(0.05),
                    lineWidth: 1
                )
        )
        .shadow(
            color: colorScheme == .dark
                ? Color.black.opacity(0.2)
                : Color.black.opacity(0.05),
            radius: 8,
            x: 0,
            y: 4
        )
    }
}

// MARK: - Glass Next Up Card (Accent Border)

struct GlassNextUpCard: View {
    let icon: String
    let title: String
    let subtitle: String
    let timeRemaining: String
    let accentColor: Color
    let primaryAction: (title: String, action: () -> Void)
    let secondaryAction: (title: String, action: () -> Void)?
    
    @Environment(\.colorScheme) var colorScheme
    
    init(
        icon: String,
        title: String,
        subtitle: String,
        timeRemaining: String,
        accentColor: Color = Color(red: 0.23, green: 0.51, blue: 0.96),
        primaryAction: (title: String, action: () -> Void),
        secondaryAction: (title: String, action: () -> Void)? = nil
    ) {
        self.icon = icon
        self.title = title
        self.subtitle = subtitle
        self.timeRemaining = timeRemaining
        self.accentColor = accentColor
        self.primaryAction = primaryAction
        self.secondaryAction = secondaryAction
    }
    
    var body: some View {
        HStack(spacing: 0) {
            // Accent border
            Rectangle()
                .fill(accentColor)
                .frame(width: 4)
            
            VStack(alignment: .leading, spacing: 14) {
                // Header
                HStack(spacing: 10) {
                    Image(systemName: icon)
                        .font(.system(size: 20, weight: .semibold))
                        .foregroundColor(accentColor)
                    
                    VStack(alignment: .leading, spacing: 2) {
                        Text(title)
                            .font(.system(size: 18, weight: .bold))
                            .foregroundColor(colorScheme == .dark ? .white : DesignSystem.Colors.gray80)
                        
                        Text(subtitle)
                            .font(.system(size: 14, weight: .regular))
                            .foregroundColor(colorScheme == .dark ? .white.opacity(0.6) : DesignSystem.Colors.gray60)
                    }
                    
                    Spacer()
                }
                
                // Time remaining
                HStack(spacing: 6) {
                    Image(systemName: "clock")
                        .font(.system(size: 14, weight: .medium))
                    
                    Text(timeRemaining)
                        .font(.system(size: 14, weight: .semibold))
                }
                .foregroundColor(accentColor)
                
                // Action buttons
                HStack(spacing: 12) {
                    if let secondary = secondaryAction {
                        Button(action: secondary.action) {
                            Text(secondary.title)
                                .font(.system(size: 14, weight: .semibold))
                                .foregroundColor(colorScheme == .dark ? .white.opacity(0.8) : DesignSystem.Colors.gray60)
                                .frame(maxWidth: .infinity)
                                .padding(.vertical, 10)
                                .background(
                                    colorScheme == .dark
                                        ? Color.white.opacity(0.1)
                                        : Color.black.opacity(0.05)
                                )
                                .cornerRadius(10)
                        }
                    }
                    
                    Button(action: primaryAction.action) {
                        HStack(spacing: 6) {
                            Text(primaryAction.title)
                                .font(.system(size: 14, weight: .semibold))
                            
                            Circle()
                                .fill(Color.white)
                                .frame(width: 6, height: 6)
                        }
                        .foregroundColor(.white)
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 10)
                        .background(accentColor)
                        .cornerRadius(10)
                    }
                }
            }
            .padding(16)
        }
        .background(
            RoundedRectangle(cornerRadius: 16)
                .fill(
                    colorScheme == .dark
                        ? Color.white.opacity(0.05)
                        : Color.white
                )
        )
        .clipShape(RoundedRectangle(cornerRadius: 16))
        .overlay(
            RoundedRectangle(cornerRadius: 16)
                .stroke(
                    colorScheme == .dark
                        ? Color.white.opacity(0.08)
                        : Color.black.opacity(0.05),
                    lineWidth: 1
                )
        )
        .shadow(
            color: colorScheme == .dark
                ? Color.black.opacity(0.3)
                : Color.black.opacity(0.08),
            radius: 12,
            x: 0,
            y: 6
        )
    }
}

// MARK: - Previews

#Preview("Glass Stat Cards") {
    ScrollView {
        VStack(spacing: 20) {
            GlassStatsRow(stats: [
                (title: "In Range", value: "78%", icon: "target", color: Color(red: 0.20, green: 0.78, blue: 0.35)),
                (title: "Average", value: "132", icon: nil, color: nil),
                (title: "Lows", value: "24", icon: nil, color: Color(red: 1.0, green: 0.58, blue: 0.0)),
                (title: "CV", value: "4.2", icon: nil, color: nil)
            ])
        }
        .padding(16)
    }
    .background(Color(red: 0.05, green: 0.05, blue: 0.07))
}

#Preview("Glass Action Buttons") {
    ScrollView {
        VStack(spacing: 20) {
            GlassQuickActionsRow(actions: [
                (icon: "fork.knife", title: "Log Meal", action: {}),
                (icon: "pills.fill", title: "Log Dose", action: {}),
                (icon: "doc.text.fill", title: "Report", action: {})
            ])
        }
        .padding(16)
    }
    .background(Color(red: 0.05, green: 0.05, blue: 0.07))
}

#Preview("Glass Timeline Cards") {
    ScrollView {
        VStack(spacing: 12) {
            GlassTimelineEventCard(
                icon: "fork.knife",
                iconColor: Color(red: 1.0, green: 0.58, blue: 0.0),
                time: "8:30 AM",
                title: "Breakfast",
                subtitle: "Poha with peanuts — 45g carbs",
                impactValue: "+38",
                impactIsPositive: true
            )
            
            GlassTimelineEventCard(
                icon: "pills.fill",
                iconColor: Color(red: 0.23, green: 0.51, blue: 0.96),
                time: "8:35 AM",
                title: "NovoRapid",
                subtitle: "6 units",
                impactValue: "-52",
                impactIsPositive: false
            )
            
            GlassTimelineEventCard(
                icon: "figure.walk",
                iconColor: Color(red: 0.20, green: 0.78, blue: 0.35),
                time: "10:00 AM",
                title: "Morning Walk",
                subtitle: "30 min activity",
                impactValue: "-28",
                impactIsPositive: false
            )
        }
        .padding(16)
    }
    .background(Color(red: 0.05, green: 0.05, blue: 0.07))
}

#Preview("Glass Next Up Card") {
    ScrollView {
        VStack(spacing: 20) {
            GlassNextUpCard(
                icon: "syringe.fill",
                title: "NovoRapid",
                subtitle: "8 units before lunch",
                timeRemaining: "In 1 hour 15 min",
                accentColor: Color(red: 0.23, green: 0.51, blue: 0.96),
                primaryAction: (title: "Take Now", action: {}),
                secondaryAction: (title: "Remind Me", action: {})
            )
        }
        .padding(16)
    }
    .background(Color(red: 0.05, green: 0.05, blue: 0.07))
}

#Preview("Light Mode") {
    ScrollView {
        VStack(spacing: 20) {
            GlassStatsRow(stats: [
                (title: "In Range", value: "78%", icon: "target", color: Color(red: 0.20, green: 0.78, blue: 0.35)),
                (title: "Average", value: "132", icon: nil, color: nil)
            ])
            
            GlassQuickActionsRow(actions: [
                (icon: "fork.knife", title: "Log Meal", action: {}),
                (icon: "pills.fill", title: "Log Dose", action: {})
            ])
            
            GlassNextUpCard(
                icon: "syringe.fill",
                title: "NovoRapid",
                subtitle: "8 units before lunch",
                timeRemaining: "In 1 hour 15 min",
                accentColor: Color(red: 0.23, green: 0.51, blue: 0.96),
                primaryAction: (title: "Take Now", action: {})
            )
        }
        .padding(16)
    }
    .background(Color(red: 0.96, green: 0.96, blue: 0.98))
    .preferredColorScheme(.light)
}

