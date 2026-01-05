//
//  GradientInsightCard.swift
//  diabete- care
//
//  Gradient Insight Cards - Ultrahuman M1 Inspired
//  Type B cards with vibrant gradients for insights, predictions, and highlights
//
//  Features:
//  - Multiple gradient presets (Teal, Orange, Purple, Green, Blue)
//  - Optional embedded mini charts
//  - Light/Dark mode adaptive
//  - Shimmer animation effect
//

import SwiftUI

// MARK: - Gradient Presets

enum GradientPreset {
    case tealCyan       // Glucose positive, in-range
    case orangeYellow   // Meals, food-related
    case purplePink     // AI insights, patterns
    case greenEmerald   // Success, achievements
    case bluePurple     // Medications
    case redOrange      // Warnings, alerts
    case custom([Color])
    
    var colors: [Color] {
        switch self {
        case .tealCyan:
            return [DesignSystem.Colors.teal, DesignSystem.Colors.blue]
        case .orangeYellow:
            return [DesignSystem.Colors.glucoseHigh, DesignSystem.Colors.warning]
        case .purplePink:
            return [DesignSystem.Colors.purple, DesignSystem.Colors.destructive]
        case .greenEmerald:
            return [DesignSystem.Colors.glucoseInRange, DesignSystem.Colors.success]
        case .bluePurple:
            return [DesignSystem.Colors.blue, DesignSystem.Colors.purple]
        case .redOrange:
            return [DesignSystem.Colors.glucoseLow, DesignSystem.Colors.glucoseHigh]
        case .custom(let colors):
            return colors
        }
    }
    
    var lightModeColors: [Color] {
        // Slightly desaturated for light mode
        colors.map { $0.opacity(0.9) }
    }
}

// MARK: - Shimmer Effect Modifier

struct ShimmerEffect: ViewModifier {
    @State private var phase: CGFloat = 0
    let isEnabled: Bool
    
    func body(content: Content) -> some View {
        content
            .overlay(
                GeometryReader { geometry in
                    if isEnabled {
                        LinearGradient(
                            colors: [
                                Color.white.opacity(0),
                                Color.white.opacity(0.2),
                                Color.white.opacity(0)
                            ],
                            startPoint: .leading,
                            endPoint: .trailing
                        )
                        .frame(width: geometry.size.width * 0.5)
                        .offset(x: phase * geometry.size.width * 1.5 - geometry.size.width * 0.25)
                        .mask(content)
                    }
                }
            )
            .onAppear {
                if isEnabled {
                    withAnimation(
                        Animation
                            .linear(duration: 2.5)
                            .repeatForever(autoreverses: false)
                    ) {
                        phase = 1
                    }
                }
            }
    }
}

extension View {
    func shimmer(isEnabled: Bool = true) -> some View {
        modifier(ShimmerEffect(isEnabled: isEnabled))
    }
}

// MARK: - Mini Trend Chart for Insight Cards

struct MiniTrendChart: View {
    let dataPoints: [Double]
    let lineColor: Color
    
    var body: some View {
        GeometryReader { geometry in
            let width = geometry.size.width
            let height = geometry.size.height
            let maxValue = dataPoints.max() ?? 1
            let minValue = dataPoints.min() ?? 0
            let range = maxValue - minValue > 0 ? maxValue - minValue : 1
            
            Path { path in
                for (index, value) in dataPoints.enumerated() {
                    let x = width * CGFloat(index) / CGFloat(dataPoints.count - 1)
                    let y = height - (height * CGFloat((value - minValue) / range))
                    
                    if index == 0 {
                        path.move(to: CGPoint(x: x, y: y))
                    } else {
                        path.addLine(to: CGPoint(x: x, y: y))
                    }
                }
            }
            .stroke(lineColor, style: StrokeStyle(lineWidth: 2, lineCap: .round, lineJoin: .round))
            
            // Area fill
            Path { path in
                for (index, value) in dataPoints.enumerated() {
                    let x = width * CGFloat(index) / CGFloat(dataPoints.count - 1)
                    let y = height - (height * CGFloat((value - minValue) / range))
                    
                    if index == 0 {
                        path.move(to: CGPoint(x: x, y: height))
                        path.addLine(to: CGPoint(x: x, y: y))
                    } else {
                        path.addLine(to: CGPoint(x: x, y: y))
                    }
                }
                path.addLine(to: CGPoint(x: width, y: height))
                path.closeSubpath()
            }
            .fill(
                LinearGradient(
                    colors: [lineColor.opacity(0.3), lineColor.opacity(0.05)],
                    startPoint: .top,
                    endPoint: .bottom
                )
            )
        }
    }
}

// MARK: - Gradient Insight Card

struct GradientInsightCard: View {
    let title: String
    let description: String
    let gradient: GradientPreset
    let icon: String?
    let chartData: [Double]?
    let actionText: String?
    let action: (() -> Void)?
    let showShimmer: Bool
    
    @Environment(\.colorScheme) var colorScheme
    
    init(
        title: String,
        description: String,
        gradient: GradientPreset = .tealCyan,
        icon: String? = nil,
        chartData: [Double]? = nil,
        actionText: String? = nil,
        action: (() -> Void)? = nil,
        showShimmer: Bool = false
    ) {
        self.title = title
        self.description = description
        self.gradient = gradient
        self.icon = icon
        self.chartData = chartData
        self.actionText = actionText
        self.action = action
        self.showShimmer = showShimmer
    }
    
    var body: some View {
        VStack(alignment: .leading, spacing: 16) {
            // Icon (optional)
            if let icon = icon {
                Image(systemName: icon)
                    .font(.system(size: 24, weight: .semibold))
                    .foregroundColor(.white.opacity(0.9))
            }
            
            // Title
            Text(title)
                .font(.system(size: 24, weight: .bold))
                .foregroundColor(.white)
                .lineLimit(2)
            
            // Description
            Text(description)
                .font(.system(size: 15, weight: .regular))
                .foregroundColor(.white.opacity(0.85))
                .lineSpacing(4)
                .fixedSize(horizontal: false, vertical: true)
            
            // Mini chart (optional)
            if let data = chartData, !data.isEmpty {
                MiniTrendChart(dataPoints: data, lineColor: .white.opacity(0.9))
                    .frame(height: 60)
                    .padding(.top, 8)
            }
            
            // Action button (optional)
            if let actionText = actionText, let action = action {
                Button(action: action) {
                    HStack(spacing: 6) {
                        Text(actionText)
                            .font(.system(size: 14, weight: .semibold))
                        
                        Image(systemName: "arrow.right")
                            .font(.system(size: 12, weight: .semibold))
                    }
                    .foregroundColor(.white)
                    .padding(.horizontal, 16)
                    .padding(.vertical, 10)
                    .background(Color.white.opacity(0.2))
                    .cornerRadius(20)
                }
                .padding(.top, 4)
            }
        }
        .padding(24)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(
            LinearGradient(
                colors: colorScheme == .dark ? gradient.colors : gradient.lightModeColors,
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            )
        )
        .cornerRadius(24)
        .shadow(
            color: gradient.colors.first?.opacity(0.4) ?? Color.black.opacity(0.2),
            radius: 20,
            x: 0,
            y: 10
        )
        .shimmer(isEnabled: showShimmer)
    }
}

// MARK: - Compact Gradient Card

struct CompactGradientCard: View {
    let title: String
    let value: String
    let subtitle: String
    let gradient: GradientPreset
    let icon: String
    
    @Environment(\.colorScheme) var colorScheme
    
    var body: some View {
        HStack(spacing: 16) {
            // Icon
            ZStack {
                Circle()
                    .fill(Color.white.opacity(0.2))
                    .frame(width: 48, height: 48)
                
                Image(systemName: icon)
                    .font(.system(size: 20, weight: .semibold))
                    .foregroundColor(.white)
            }
            
            VStack(alignment: .leading, spacing: 4) {
                Text(title)
                    .font(.system(size: 14, weight: .medium))
                    .foregroundColor(.white.opacity(0.8))
                
                Text(value)
                    .font(.system(size: 24, weight: .bold))
                    .foregroundColor(.white)
                
                Text(subtitle)
                    .font(.system(size: 12, weight: .regular))
                    .foregroundColor(.white.opacity(0.7))
            }
            
            Spacer()
            
            Image(systemName: "chevron.right")
                .font(.system(size: 14, weight: .semibold))
                .foregroundColor(.white.opacity(0.6))
        }
        .padding(20)
        .background(
            LinearGradient(
                colors: colorScheme == .dark ? gradient.colors : gradient.lightModeColors,
                startPoint: .leading,
                endPoint: .trailing
            )
        )
        .cornerRadius(20)
        .shadow(
            color: gradient.colors.first?.opacity(0.3) ?? Color.black.opacity(0.15),
            radius: 12,
            x: 0,
            y: 6
        )
    }
}

// MARK: - AI Prediction Card

struct AIPredictionCard: View {
    let currentValue: Int
    let predictions: [(time: String, value: Int)]
    let insight: String
    
    @Environment(\.colorScheme) var colorScheme
    
    var body: some View {
        VStack(alignment: .leading, spacing: 16) {
            // Header
            HStack(spacing: 8) {
                Image(systemName: "brain.head.profile")
                    .font(.system(size: 18, weight: .semibold))
                    .foregroundColor(.white.opacity(0.9))
                
                Text("AI Prediction")
                    .font(.system(size: 16, weight: .semibold))
                    .foregroundColor(.white.opacity(0.9))
                
                Spacer()
            }
            
            // Prediction timeline
            HStack(spacing: 0) {
                ForEach(Array(predictions.enumerated()), id: \.offset) { index, prediction in
                    VStack(spacing: 8) {
                        Text(prediction.time)
                            .font(.system(size: 12, weight: .medium))
                            .foregroundColor(.white.opacity(0.7))
                        
                        Text("\(prediction.value)")
                            .font(.system(size: 24, weight: .bold))
                            .foregroundColor(.white)
                        
                        Text("mg/dL")
                            .font(.system(size: 10, weight: .medium))
                            .foregroundColor(.white.opacity(0.6))
                    }
                    .frame(maxWidth: .infinity)
                    
                    if index < predictions.count - 1 {
                        Image(systemName: "arrow.right")
                            .font(.system(size: 14, weight: .medium))
                            .foregroundColor(.white.opacity(0.5))
                    }
                }
            }
            .padding(.vertical, 8)
            
            // Insight
            HStack(spacing: 8) {
                Image(systemName: "lightbulb.fill")
                    .font(.system(size: 14))
                    .foregroundColor(.white.opacity(0.8))
                
                Text(insight)
                    .font(.system(size: 14, weight: .regular))
                    .foregroundColor(.white.opacity(0.85))
                    .lineLimit(2)
            }
            .padding(12)
            .background(Color.white.opacity(0.15))
            .cornerRadius(12)
        }
        .padding(20)
        .background(
            LinearGradient(
                colors: GradientPreset.tealCyan.colors,
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            )
        )
        .cornerRadius(24)
        .shadow(
            color: GradientPreset.tealCyan.colors.first?.opacity(0.4) ?? Color.black.opacity(0.2),
            radius: 16,
            x: 0,
            y: 8
        )
    }
}

// MARK: - Pattern Insight Card

struct PatternInsightCard: View {
    let title: String
    let patterns: [String]
    let recommendation: String
    
    @Environment(\.colorScheme) var colorScheme
    
    var body: some View {
        VStack(alignment: .leading, spacing: 16) {
            // Header
            HStack(spacing: 8) {
                Image(systemName: "chart.line.uptrend.xyaxis")
                    .font(.system(size: 18, weight: .semibold))
                    .foregroundColor(.white.opacity(0.9))
                
                Text(title)
                    .font(.system(size: 16, weight: .semibold))
                    .foregroundColor(.white.opacity(0.9))
                
                Spacer()
            }
            
            // Patterns
            VStack(alignment: .leading, spacing: 10) {
                ForEach(patterns, id: \.self) { pattern in
                    HStack(alignment: .top, spacing: 10) {
                        Circle()
                            .fill(Color.white.opacity(0.8))
                            .frame(width: 6, height: 6)
                            .offset(y: 6)
                        
                        Text(pattern)
                            .font(.system(size: 14, weight: .regular))
                            .foregroundColor(.white.opacity(0.9))
                            .fixedSize(horizontal: false, vertical: true)
                    }
                }
            }
            
            // Recommendation
            HStack(spacing: 8) {
                Image(systemName: "hand.point.right.fill")
                    .font(.system(size: 14))
                    .foregroundColor(.white.opacity(0.8))
                
                Text(recommendation)
                    .font(.system(size: 14, weight: .medium))
                    .foregroundColor(.white)
                    .fixedSize(horizontal: false, vertical: true)
            }
            .padding(12)
            .background(Color.white.opacity(0.2))
            .cornerRadius(12)
            
            // Learn More Button
            Button(action: {}) {
                HStack(spacing: 6) {
                    Text("Learn More")
                        .font(.system(size: 14, weight: .semibold))
                    
                    Image(systemName: "arrow.right")
                        .font(.system(size: 12, weight: .semibold))
                }
                .foregroundColor(.white)
            }
        }
        .padding(20)
        .background(
            LinearGradient(
                colors: GradientPreset.purplePink.colors,
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            )
        )
        .cornerRadius(24)
        .shadow(
            color: GradientPreset.purplePink.colors.first?.opacity(0.4) ?? Color.black.opacity(0.2),
            radius: 16,
            x: 0,
            y: 8
        )
    }
}

// MARK: - Streak Celebration Card

struct StreakCelebrationCard: View {
    let streakDays: Int
    let adherencePercent: Int
    let message: String
    
    @State private var showConfetti = false
    
    var body: some View {
        VStack(alignment: .leading, spacing: 16) {
            // Header with fire emoji
            HStack(spacing: 8) {
                Text("🔥")
                    .font(.system(size: 28))
                
                Text("\(streakDays)-Day Streak!")
                    .font(.system(size: 24, weight: .bold))
                    .foregroundColor(.white)
                
                Spacer()
            }
            
            // Progress bar
            VStack(alignment: .leading, spacing: 8) {
                GeometryReader { geometry in
                    ZStack(alignment: .leading) {
                        // Background
                        RoundedRectangle(cornerRadius: 6)
                            .fill(Color.white.opacity(0.2))
                            .frame(height: 12)
                        
                        // Progress
                        RoundedRectangle(cornerRadius: 6)
                            .fill(Color.white)
                            .frame(width: geometry.size.width * CGFloat(adherencePercent) / 100, height: 12)
                    }
                }
                .frame(height: 12)
                
                Text("\(adherencePercent)% adherence")
                    .font(.system(size: 14, weight: .medium))
                    .foregroundColor(.white.opacity(0.8))
            }
            
            // Message
            Text(message)
                .font(.system(size: 15, weight: .regular))
                .foregroundColor(.white.opacity(0.9))
                .lineSpacing(4)
        }
        .padding(24)
        .background(
            LinearGradient(
                colors: GradientPreset.greenEmerald.colors,
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            )
        )
        .cornerRadius(24)
        .shadow(
            color: GradientPreset.greenEmerald.colors.first?.opacity(0.4) ?? Color.black.opacity(0.2),
            radius: 16,
            x: 0,
            y: 8
        )
    }
}

// MARK: - Previews

#Preview("Gradient Insight Card") {
    ScrollView {
        VStack(spacing: 20) {
            GradientInsightCard(
                title: "Your glucose is looking great",
                description: "You've maintained 78% time in range today. Keep up the excellent work!",
                gradient: .tealCyan,
                icon: "checkmark.circle.fill",
                chartData: [95, 102, 98, 110, 105, 112, 108, 115, 110, 105],
                actionText: "View Details",
                action: {}
            )
            
            GradientInsightCard(
                title: "Meal Impact Analysis",
                description: "Your lunch typically causes a 45 mg/dL spike. Consider a pre-meal walk.",
                gradient: .orangeYellow,
                icon: "fork.knife"
            )
            
            GradientInsightCard(
                title: "Pattern Detected",
                description: "Your glucose tends to rise after 9 PM. This might be related to late snacking.",
                gradient: .purplePink,
                icon: "brain.head.profile",
                showShimmer: true
            )
        }
        .padding(16)
    }
    .background(Color(red: 0.05, green: 0.05, blue: 0.07))
}

#Preview("Compact Gradient Cards") {
    ScrollView {
        VStack(spacing: 16) {
            CompactGradientCard(
                title: "Time in Range",
                value: "78%",
                subtitle: "Today",
                gradient: .tealCyan,
                icon: "target"
            )
            
            CompactGradientCard(
                title: "Carbs Consumed",
                value: "120g",
                subtitle: "of 180g target",
                gradient: .orangeYellow,
                icon: "leaf.fill"
            )
            
            CompactGradientCard(
                title: "Next Dose",
                value: "1:15",
                subtitle: "NovoRapid 8 units",
                gradient: .bluePurple,
                icon: "pills.fill"
            )
        }
        .padding(16)
    }
    .background(Color(red: 0.05, green: 0.05, blue: 0.07))
}

#Preview("AI Prediction Card") {
    ScrollView {
        VStack(spacing: 20) {
            AIPredictionCard(
                currentValue: 142,
                predictions: [
                    (time: "Now", value: 142),
                    (time: "+1hr", value: 158),
                    (time: "+2hr", value: 145)
                ],
                insight: "Stable trend expected. No action needed."
            )
        }
        .padding(16)
    }
    .background(Color(red: 0.05, green: 0.05, blue: 0.07))
}

#Preview("Pattern Insight Card") {
    ScrollView {
        VStack(spacing: 20) {
            PatternInsightCard(
                title: "Pattern Detected",
                patterns: [
                    "Your glucose tends to spike after rice-heavy lunches",
                    "Evening readings are 15% higher on weekends"
                ],
                recommendation: "Consider smaller rice portions or a 10-min walk after lunch"
            )
        }
        .padding(16)
    }
    .background(Color(red: 0.05, green: 0.05, blue: 0.07))
}

#Preview("Streak Card") {
    ScrollView {
        VStack(spacing: 20) {
            StreakCelebrationCard(
                streakDays: 12,
                adherencePercent: 85,
                message: "Amazing consistency! You're building great habits."
            )
        }
        .padding(16)
    }
    .background(Color(red: 0.05, green: 0.05, blue: 0.07))
}

#Preview("Light Mode") {
    ScrollView {
        VStack(spacing: 20) {
            GradientInsightCard(
                title: "Your glucose is stable",
                description: "Great job maintaining your levels today!",
                gradient: .tealCyan,
                icon: "checkmark.circle.fill"
            )
            
            CompactGradientCard(
                title: "Time in Range",
                value: "78%",
                subtitle: "Today",
                gradient: .greenEmerald,
                icon: "target"
            )
        }
        .padding(16)
    }
    .background(Color(red: 0.96, green: 0.96, blue: 0.98))
    .preferredColorScheme(.light)
}

