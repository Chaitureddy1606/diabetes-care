//
//  TodaysGlucoseSummaryCard.swift
//  diabete- care
//
//  Today's Glucose Summary Card - Bevel Premium Style
//  Shows Highest, Lowest, Average glucose with tick mark gauge ring
//
//  Design Reference: Bevel "Today's stress" card (Apple Design Award 2025)
//  Features:
//  - Tick mark gauge ring using Canvas API
//  - Gradient from green→yellow→red based on TIR value
//  - Soft inner glow/shadow on ring
//  - Stat items with subtle icons (↑ ↓ =) instead of colored backgrounds
//  - Numbers 32pt bold rounded
//  - Proper animations with easeOut(0.8)
//

import SwiftUI
import UIKit

// MARK: - Today's Glucose Summary Card

struct TodaysGlucoseSummaryCard: View {
    @StateObject private var glucoseManager = GlucoseDataManager.shared
    @Environment(\.colorScheme) var colorScheme
    
    @State private var animateRing: Bool = false
    @State private var animateValue: Bool = false
    
    // MARK: - Computed Properties
    
    private var todaysReadings: [GlucoseReading] {
        let calendar = Calendar.current
        let today = calendar.startOfDay(for: Date())
        return glucoseManager.readings.filter { calendar.isDate($0.timestamp, inSameDayAs: today) }
    }
    
    private var highestGlucose: Int? {
        todaysReadings.map { $0.value }.max()
    }
    
    private var lowestGlucose: Int? {
        todaysReadings.map { $0.value }.min()
    }
    
    private var averageGlucose: Int? {
        guard !todaysReadings.isEmpty else { return nil }
        return todaysReadings.reduce(0) { $0 + $1.value } / todaysReadings.count
    }
    
    private var timeInRange: Double {
        guard !todaysReadings.isEmpty else { return 0 }
        let inRange = todaysReadings.filter { $0.value >= 70 && $0.value <= 180 }.count
        return Double(inRange) / Double(todaysReadings.count) * 100
    }
    
    private var lastUpdatedText: String {
        guard let latest = todaysReadings.first else { return "No readings today" }
        let formatter = DateFormatter()
        formatter.dateFormat = "HH:mm"
        return "Last updated at \(formatter.string(from: latest.timestamp))"
    }
    
    // MARK: - Body
    
    var body: some View {
        HStack(spacing: 0) {
            // Left side: Title, timestamp, and stats
            VStack(alignment: .leading, spacing: 12) {
                // Header
                headerSection
                
                // Stats row
                statsSection
            }
            
            Spacer()
            
            // Right side: Premium Tick Mark Gauge Ring
            premiumTIRGauge
        }
        .padding(16)
        .background(cardBackground)
        .onAppear {
            withAnimation(.easeOut(duration: 0.8)) {
                animateRing = true
            }
            withAnimation(.easeOut(duration: 0.6).delay(0.3)) {
                animateValue = true
            }
        }
    }
    
    // MARK: - Header Section
    
    private var headerSection: some View {
        VStack(alignment: .leading, spacing: 4) {
            HStack(spacing: 8) {
                // Status indicator dot with glow
                Circle()
                    .fill(statusColor)
                    .frame(width: 10, height: 10)
                    .shadow(color: statusColor.opacity(0.6), radius: 4, x: 0, y: 0)
                
                Text("Today's glucose")
                    .font(.system(size: 18, weight: .bold))
                    .foregroundColor(DesignSystem.Colors.gray80)
            }
            
            Text(lastUpdatedText)
                .font(.system(size: 13, weight: .medium))
                .foregroundColor(DesignSystem.Colors.gray40)
        }
    }
    
    // MARK: - Stats Section (Using DesignSystem Colors)

    private var statsSection: some View {
        HStack(spacing: 0) {
            // Highest - Orange/Warning (high glucose is a warning)
            colorfulStatItem(
                value: highestGlucose.map { String($0) } ?? "—",
                label: "Highest",
                valueColor: DesignSystem.Colors.statusFair // Orange - warning for high
            )

            // Divider
            Rectangle()
                .fill(DesignSystem.Colors.gray20)
                .frame(width: 1, height: 44)

            // Lowest - Red (low glucose is critical)
            colorfulStatItem(
                value: lowestGlucose.map { String($0) } ?? "—",
                label: "Lowest",
                valueColor: DesignSystem.Colors.statusBelow // Red - danger for low
            )

            // Divider
            Rectangle()
                .fill(DesignSystem.Colors.gray20)
                .frame(width: 1, height: 44)

            // Average - Green (target)
            colorfulStatItem(
                value: averageGlucose.map { String($0) } ?? "—",
                label: "Average",
                valueColor: DesignSystem.Colors.statusNormal // Green - in range
            )
        }
    }
    
    // MARK: - Colorful Stat Item (No Icons, Bold Colors)
    
    private func colorfulStatItem(
        value: String,
        label: String,
        valueColor: Color
    ) -> some View {
        VStack(spacing: 4) {
            // Value - large bold colored text
            Text(value)
                .font(.system(size: 28, weight: .bold, design: .rounded))
                .foregroundColor(value == "—" ? DesignSystem.Colors.gray30 : valueColor)
                .scaleEffect(animateValue ? 1 : 0.8)
                .opacity(animateValue ? 1 : 0)
            
            // Label - gray text below
            Text(label)
                .font(.system(size: 12, weight: .medium))
                .foregroundColor(DesignSystem.Colors.gray60)
        }
        .frame(maxWidth: .infinity)
    }
    
    // MARK: - Premium TIR Gauge with Tick Marks (Colorful like Foods card)

    private var premiumTIRGauge: some View {
        ZStack {
            // Tick marks background ring - vibrant colorful gradient
            BevelTickMarkGaugeView(
                progress: animateRing ? timeInRange / 100 : 0,
                size: 95,
                lineWidth: 8,
                tickCount: 50,
                gradientColors: tirGradientColors
            )
            .shadow(color: Color.black.opacity(0.1), radius: 4, x: 0, y: 2)
            
            // Inner glow - more vibrant
            Circle()
                .fill(
                    RadialGradient(
                        colors: [
                            tirColor.opacity(0.18),
                            Color.clear
                        ],
                        center: .center,
                        startRadius: 12,
                        endRadius: 42
                    )
                )
                .frame(width: 82, height: 82)
                .opacity(animateRing ? 1 : 0)

            // Center content with colored percentage
            VStack(spacing: 0) {
                if timeInRange > 0 {
                    Text(String(format: "%.0f", animateRing ? timeInRange : 0))
                        .font(.system(size: 28, weight: .bold, design: .rounded))
                        .foregroundColor(tirColor)
                        .contentTransition(.numericText())
                        .animation(.easeOut(duration: 0.8), value: animateRing)

                    Text("%")
                        .font(.system(size: 12, weight: .semibold))
                        .foregroundColor(tirColor.opacity(0.8))
                } else {
                    Text("—")
                        .font(.system(size: 24, weight: .bold))
                        .foregroundColor(DesignSystem.Colors.gray40)
                }
            }
        }
        .frame(width: 95, height: 95)
    }
    
    // MARK: - TIR Gradient Colors (Clinical: Green for good → Yellow → Orange → Red for poor)

    private var tirGradientColors: [Color] {
        [
            DesignSystem.Colors.statusNormal,   // Green - excellent TIR
            Color(red: 0.40, green: 0.82, blue: 0.45),  // Light green
            Color(red: 0.75, green: 0.85, blue: 0.35),  // Yellow-green
            Color(red: 0.95, green: 0.80, blue: 0.25),  // Yellow
            DesignSystem.Colors.statusFair,     // Orange
            Color(red: 1.0, green: 0.50, blue: 0.35),   // Orange-red
            DesignSystem.Colors.statusBelow     // Red - poor TIR
        ]
    }

    // MARK: - TIR Color based on percentage (Using DesignSystem)

    private var tirColor: Color {
        if timeInRange >= 70 {
            return DesignSystem.Colors.statusNormal // Green - excellent
        } else if timeInRange >= 50 {
            return DesignSystem.Colors.statusFair // Orange - moderate
        } else {
            return DesignSystem.Colors.statusBelow // Red - needs improvement
        }
    }

    // MARK: - Status Color (Using DesignSystem)

    private var statusColor: Color {
        guard let avg = averageGlucose else { return DesignSystem.Colors.gray40 }

        if avg >= 70 && avg <= 180 {
            return DesignSystem.Colors.statusNormal // Green - in range
        } else if avg > 180 {
            return DesignSystem.Colors.statusFair // Orange - high
        } else {
            return DesignSystem.Colors.statusBelow // Red - low
        }
    }
    
    // MARK: - Card Background

    private var cardBackground: some View {
        RoundedRectangle(cornerRadius: 16)
            .fill(colorScheme == .dark
                ? Color(red: 0.11, green: 0.11, blue: 0.12)
                : Color.white)
            .shadow(
                color: Color.black.opacity(0.04),
                radius: 8,
                x: 0,
                y: 2
            )
    }
}

// MARK: - Bevel Tick Mark Gauge View (Reusable)

struct BevelTickMarkGaugeView: View {
    let progress: Double
    let size: CGFloat
    let lineWidth: CGFloat
    let tickCount: Int
    let gradientColors: [Color]
    
    var body: some View {
        Canvas { context, canvasSize in
            let center = CGPoint(x: canvasSize.width / 2, y: canvasSize.height / 2)
            let radius = (min(canvasSize.width, canvasSize.height) - lineWidth) / 2
            let innerRadius = radius - lineWidth * 0.6
            
            let startAngle: Double = -225 // Start from bottom-left
            let endAngle: Double = 45     // End at bottom-right
            let totalAngle = endAngle - startAngle // 270 degrees
            
            let filledTicks = Int(progress * Double(tickCount))
            
            // Draw tick marks
            for i in 0..<tickCount {
                let tickProgress = Double(i) / Double(tickCount)
                let angle = Angle(degrees: startAngle + tickProgress * totalAngle)
                
                let isFilled = i < filledTicks
                let isLongTick = i % 5 == 0
                
                let outerPoint = CGPoint(
                    x: center.x + CGFloat(cos(angle.radians)) * radius,
                    y: center.y + CGFloat(sin(angle.radians)) * radius
                )
                
                let tickLength: CGFloat = isLongTick ? lineWidth * 1.2 : lineWidth * 0.7
                let innerPoint = CGPoint(
                    x: center.x + CGFloat(cos(angle.radians)) * (radius - tickLength),
                    y: center.y + CGFloat(sin(angle.radians)) * (radius - tickLength)
                )
                
                var tickPath = Path()
                tickPath.move(to: innerPoint)
                tickPath.addLine(to: outerPoint)
                
                let tickColor: Color
                if isFilled {
                    tickColor = gradientColor(at: tickProgress)
                } else {
                    tickColor = Color.gray.opacity(0.2)
                }
                
                context.stroke(
                    tickPath,
                    with: .color(tickColor),
                    style: StrokeStyle(
                        lineWidth: isLongTick ? 2.5 : 1.8,
                        lineCap: .round
                    )
                )
            }
        }
        .frame(width: size, height: size)
    }
    
    private func gradientColor(at progress: Double) -> Color {
        guard gradientColors.count > 1 else {
            return gradientColors.first ?? .green
        }
        
        let scaledProgress = progress * Double(gradientColors.count - 1)
        let index = Int(scaledProgress)
        let fraction = scaledProgress - Double(index)
        
        let safeIndex = min(index, gradientColors.count - 2)
        let color1 = gradientColors[safeIndex]
        let color2 = gradientColors[safeIndex + 1]
        
        // Interpolate between colors
        return interpolateColor(from: color1, to: color2, fraction: fraction)
    }
    
    private func interpolateColor(from: Color, to: Color, fraction: Double) -> Color {
        // Convert to UIColor for component extraction
        let fromUIColor = UIColor(from)
        let toUIColor = UIColor(to)
        
        var r1: CGFloat = 0, g1: CGFloat = 0, b1: CGFloat = 0, a1: CGFloat = 0
        var r2: CGFloat = 0, g2: CGFloat = 0, b2: CGFloat = 0, a2: CGFloat = 0
        
        fromUIColor.getRed(&r1, green: &g1, blue: &b1, alpha: &a1)
        toUIColor.getRed(&r2, green: &g2, blue: &b2, alpha: &a2)
        
        let r = r1 + (r2 - r1) * fraction
        let g = g1 + (g2 - g1) * fraction
        let b = b1 + (b2 - b1) * fraction
        
        return Color(red: r, green: g, blue: b)
    }
}

// MARK: - Preview

#Preview("Today's Glucose Card") {
    VStack(spacing: 20) {
        TodaysGlucoseSummaryCard()
            .padding(.horizontal, 16)
    }
    .frame(maxWidth: .infinity, maxHeight: .infinity)
    .background(Color(red: 0.965, green: 0.965, blue: 0.973))
}

#Preview("Dark Mode") {
    VStack(spacing: 20) {
        TodaysGlucoseSummaryCard()
            .padding(.horizontal, 16)
    }
    .frame(maxWidth: .infinity, maxHeight: .infinity)
    .background(Color(red: 0.06, green: 0.06, blue: 0.08))
    .preferredColorScheme(.dark)
}
