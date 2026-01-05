//
//  GlucoseVariabilityCard.swift
//  diabete- care
//
//  Created for Diabete-Care App
//  Glass Morphic Glucose Variability Visualization
//

import SwiftUI
import Combine

// MARK: - Variability Classification

enum VariabilityLevel: String, CaseIterable {
    case stable = "Stable"
    case moderate = "Moderate Swings"
    case high = "High Swings"
    
    var color: Color {
        switch self {
        case .stable: return DesignSystem.Colors.glucoseInRange
        case .moderate: return DesignSystem.Colors.warning
        case .high: return DesignSystem.Colors.glucoseLow
        }
    }
    
    var icon: String {
        switch self {
        case .stable: return "waveform.path"
        case .moderate: return "waveform.path.ecg"
        case .high: return "waveform.path.ecg.rectangle"
        }
    }
    
    var description: String {
        switch self {
        case .stable: return "Your glucose levels are consistent with minimal fluctuations."
        case .moderate: return "Some glucose fluctuations detected. Monitor meal timing."
        case .high: return "Significant glucose swings detected. Consider consulting your healthcare provider."
        }
    }
    
    static func level(for cv: Double) -> VariabilityLevel {
        switch cv {
        case ..<36: return .stable
        case 36..<50: return .moderate
        default: return .high
        }
    }
}

// MARK: - Daily Glucose Range Model

struct DailyGlucoseRange: Identifiable {
    let id = UUID()
    let date: Date
    let min: Int
    let max: Int
    let mean: Double
    let readings: Int
    
    var range: Int { max - min }
    
    var dayOfMonth: Int {
        Calendar.current.component(.day, from: date)
    }
}

// MARK: - Variability Calculator

struct GlucoseVariabilityCalculator {
    
    /// Calculate daily glucose ranges from readings
    static func calculateDailyRanges(from readings: [GlucoseReading], days: Int = 30) -> [DailyGlucoseRange] {
        guard !readings.isEmpty else { return [] }
        
        let calendar = Calendar.current
        let now = Date()
        let startDate = calendar.date(byAdding: .day, value: -days, to: now) ?? now
        
        // Filter readings within the time period
        let filteredReadings = readings.filter { $0.timestamp >= startDate }
        
        // Group by day
        var dailyGroups: [Date: [GlucoseReading]] = [:]
        
        for reading in filteredReadings {
            let dayStart = calendar.startOfDay(for: reading.timestamp)
            if dailyGroups[dayStart] == nil {
                dailyGroups[dayStart] = []
            }
            dailyGroups[dayStart]?.append(reading)
        }
        
        // Create daily ranges
        var ranges: [DailyGlucoseRange] = []
        
        for (date, dayReadings) in dailyGroups {
            let values = dayReadings.map { $0.value }
            guard let minVal = values.min(), let maxVal = values.max() else { continue }
            
            let mean = Double(values.reduce(0, +)) / Double(values.count)
            
            ranges.append(DailyGlucoseRange(
                date: date,
                min: minVal,
                max: maxVal,
                mean: mean,
                readings: values.count
            ))
        }
        
        return ranges.sorted { $0.date < $1.date }
    }
    
    /// Calculate Coefficient of Variation (CV%)
    static func calculateCV(from readings: [GlucoseReading]) -> Double {
        guard readings.count >= 2 else { return 0 }
        
        let values = readings.map { Double($0.value) }
        let mean = values.reduce(0, +) / Double(values.count)
        
        guard mean > 0 else { return 0 }
        
        let variance = values.reduce(0) { $0 + pow($1 - mean, 2) } / Double(values.count)
        let sd = sqrt(variance)
        
        return (sd / mean) * 100
    }
    
    /// Calculate Standard Deviation
    static func calculateSD(from readings: [GlucoseReading]) -> Double {
        guard readings.count >= 2 else { return 0 }
        
        let values = readings.map { Double($0.value) }
        let mean = values.reduce(0, +) / Double(values.count)
        
        let variance = values.reduce(0) { $0 + pow($1 - mean, 2) } / Double(values.count)
        return sqrt(variance)
    }
    
    /// Calculate Mean Glucose
    static func calculateMean(from readings: [GlucoseReading]) -> Double {
        guard !readings.isEmpty else { return 0 }
        let values = readings.map { Double($0.value) }
        return values.reduce(0, +) / Double(values.count)
    }
}

// MARK: - Range Bar Shape

struct RangeBarShape: Shape {
    let minValue: CGFloat
    let maxValue: CGFloat
    let chartMin: CGFloat
    let chartMax: CGFloat
    let barWidth: CGFloat
    let cornerRadius: CGFloat
    
    func path(in rect: CGRect) -> Path {
        let range = chartMax - chartMin
        guard range > 0 else { return Path() }
        
        let normalizedMin = (minValue - chartMin) / range
        let normalizedMax = (maxValue - chartMin) / range
        
        let yMin = rect.height * (1 - normalizedMax)
        let yMax = rect.height * (1 - normalizedMin)
        let height = max(yMax - yMin, cornerRadius * 2)
        
        let barRect = CGRect(
            x: (rect.width - barWidth) / 2,
            y: yMin,
            width: barWidth,
            height: height
        )
        
        return Path(roundedRect: barRect, cornerRadius: cornerRadius)
    }
}

// MARK: - Animated Range Bar

struct AnimatedRangeBar: View {
    let range: DailyGlucoseRange
    let chartMin: CGFloat
    let chartMax: CGFloat
    let barWidth: CGFloat
    let index: Int
    let totalBars: Int
    
    @State private var animationProgress: CGFloat = 0
    @Environment(\.colorScheme) var colorScheme
    
    private var barColor: Color {
        // Color based on variability (range size)
        let rangeValue = range.range
        if rangeValue < 50 {
            return DesignSystem.Colors.teal // stable
        } else if rangeValue < 100 {
            return DesignSystem.Colors.warning // moderate
        } else {
            return DesignSystem.Colors.glucoseHigh // high
        }
    }
    
    var body: some View {
        GeometryReader { geometry in
            let animatedMin = chartMin + (CGFloat(range.min) - chartMin) * animationProgress
            let animatedMax = chartMin + (CGFloat(range.max) - chartMin) * animationProgress
            
            RangeBarShape(
                minValue: animatedMin,
                maxValue: animatedMax,
                chartMin: chartMin,
                chartMax: chartMax,
                barWidth: barWidth,
                cornerRadius: barWidth / 2
            )
            .fill(
                LinearGradient(
                    colors: [
                        barColor.opacity(0.9),
                        barColor.opacity(0.6)
                    ],
                    startPoint: .top,
                    endPoint: .bottom
                )
            )
            .overlay(
                RangeBarShape(
                    minValue: animatedMin,
                    maxValue: animatedMax,
                    chartMin: chartMin,
                    chartMax: chartMax,
                    barWidth: barWidth,
                    cornerRadius: barWidth / 2
                )
                .stroke(
                    barColor.opacity(0.3),
                    lineWidth: 1
                )
            )
        }
        .onAppear {
            withAnimation(
                .spring(response: 0.8, dampingFraction: 0.7)
                .delay(Double(index) * 0.02)
            ) {
                animationProgress = 1
            }
        }
    }
}

// MARK: - Target Zone Overlay

struct TargetZoneOverlay: View {
    let chartMin: CGFloat
    let chartMax: CGFloat
    let targetMin: CGFloat = 70
    let targetMax: CGFloat = 180
    
    @Environment(\.colorScheme) var colorScheme
    
    var body: some View {
        GeometryReader { geometry in
            let range = chartMax - chartMin
            guard range > 0 else { return AnyView(EmptyView()) }
            
            let normalizedMin = (targetMin - chartMin) / range
            let normalizedMax = (targetMax - chartMin) / range
            
            let yTop = geometry.size.height * (1 - normalizedMax)
            let yBottom = geometry.size.height * (1 - normalizedMin)
            let height = yBottom - yTop
            
            return AnyView(
                Rectangle()
                    .fill(
                        LinearGradient(
                            colors: [
                                Color.green.opacity(0.08),
                                Color.green.opacity(0.12),
                                Color.green.opacity(0.08)
                            ],
                            startPoint: .top,
                            endPoint: .bottom
                        )
                    )
                    .frame(height: height)
                    .offset(y: yTop)
                    .overlay(
                        VStack {
                            Rectangle()
                                .fill(Color.green.opacity(0.3))
                                .frame(height: 1)
                                .offset(y: yTop)
                            
                            Spacer()
                            
                            Rectangle()
                                .fill(Color.green.opacity(0.3))
                                .frame(height: 1)
                                .offset(y: yTop + height)
                        }
                    )
            )
        }
    }
}

// MARK: - Y-Axis Labels

struct YAxisLabels: View {
    let chartMin: CGFloat
    let chartMax: CGFloat
    let steps: Int
    
    @Environment(\.colorScheme) var colorScheme
    
    var body: some View {
        GeometryReader { geometry in
            let stepValue = (chartMax - chartMin) / CGFloat(steps)
            
            ForEach(0...steps, id: \.self) { step in
                let value = chartMin + (stepValue * CGFloat(step))
                let normalizedY = CGFloat(step) / CGFloat(steps)
                let yPosition = geometry.size.height * (1 - normalizedY)
                
                Text("\(Int(value))")
                    .font(.system(size: 10, weight: .medium, design: .rounded))
                    .foregroundColor(colorScheme == .dark ? .white.opacity(0.5) : DesignSystem.Colors.gray40)
                    .position(x: 16, y: yPosition)
            }
        }
    }
}

// MARK: - Variability Chart

struct VariabilityChart: View {
    let dailyRanges: [DailyGlucoseRange]
    let chartMin: CGFloat = 40
    let chartMax: CGFloat = 280
    
    @Environment(\.colorScheme) var colorScheme
    
    var body: some View {
        GeometryReader { geometry in
            let chartWidth = geometry.size.width - 40 // Left padding for Y-axis
            let barSpacing: CGFloat = 2
            let totalBars = max(dailyRanges.count, 1)
            let barWidth = max((chartWidth - (barSpacing * CGFloat(totalBars - 1))) / CGFloat(totalBars), 4)
            
            ZStack(alignment: .leading) {
                // Y-Axis labels
                YAxisLabels(chartMin: chartMin, chartMax: chartMax, steps: 4)
                    .frame(width: 36)
                
                // Chart area
                ZStack {
                    // Grid lines
                    VStack(spacing: 0) {
                        ForEach(0..<5) { _ in
                            Rectangle()
                                .fill(colorScheme == .dark ? Color.white.opacity(0.05) : Color.black.opacity(0.05))
                                .frame(height: 1)
                            Spacer()
                        }
                    }
                    
                    // Target zone overlay
                    TargetZoneOverlay(chartMin: chartMin, chartMax: chartMax)
                    
                    // Range bars
                    HStack(alignment: .bottom, spacing: barSpacing) {
                        ForEach(Array(dailyRanges.enumerated()), id: \.element.id) { index, range in
                            AnimatedRangeBar(
                                range: range,
                                chartMin: chartMin,
                                chartMax: chartMax,
                                barWidth: barWidth,
                                index: index,
                                totalBars: totalBars
                            )
                        }
                    }
                }
                .padding(.leading, 40)
            }
        }
    }
}

// MARK: - Stats Row

struct VariabilityStatsRow: View {
    let cv: Double
    let sd: Double
    let mean: Double
    
    @Environment(\.colorScheme) var colorScheme
    
    var body: some View {
        HStack(spacing: 0) {
            VariabilityStatItem(
                title: "CV",
                value: String(format: "%.0f%%", cv),
                color: VariabilityLevel.level(for: cv).color
            )
            
            Divider()
                .frame(height: 32)
                .background(colorScheme == .dark ? Color.white.opacity(0.1) : Color.black.opacity(0.1))
            
            VariabilityStatItem(
                title: "SD",
                value: String(format: "%.0f", sd),
                subtitle: "mg/dL"
            )
            
            Divider()
                .frame(height: 32)
                .background(colorScheme == .dark ? Color.white.opacity(0.1) : Color.black.opacity(0.1))
            
            VariabilityStatItem(
                title: "Mean",
                value: String(format: "%.0f", mean),
                subtitle: "mg/dL"
            )
        }
        .padding(.vertical, 12)
        .background(
            RoundedRectangle(cornerRadius: 12)
                .fill(colorScheme == .dark ? Color.white.opacity(0.03) : Color.black.opacity(0.02))
        )
    }
}

struct VariabilityStatItem: View {
    let title: String
    let value: String
    var subtitle: String? = nil
    var color: Color? = nil
    
    @Environment(\.colorScheme) var colorScheme
    
    var body: some View {
        VStack(spacing: 4) {
            Text(title)
                .font(.system(size: 11, weight: .medium))
                .foregroundColor(colorScheme == .dark ? .white.opacity(0.5) : DesignSystem.Colors.gray40)
            
            HStack(alignment: .firstTextBaseline, spacing: 2) {
                Text(value)
                    .font(.system(size: 18, weight: .bold, design: .rounded))
                    .foregroundColor(color ?? (colorScheme == .dark ? .white : DesignSystem.Colors.gray80))
                
                if let subtitle = subtitle {
                    Text(subtitle)
                        .font(.system(size: 10, weight: .medium))
                        .foregroundColor(colorScheme == .dark ? .white.opacity(0.4) : DesignSystem.Colors.gray40)
                }
            }
        }
        .frame(maxWidth: .infinity)
    }
}

// MARK: - Main Glucose Variability Card

struct GlucoseVariabilityCard: View {
    let readings: [GlucoseReading]
    
    @Environment(\.colorScheme) var colorScheme
    @State private var isExpanded = false
    
    private var dailyRanges: [DailyGlucoseRange] {
        GlucoseVariabilityCalculator.calculateDailyRanges(from: readings, days: 30)
    }
    
    private var cv: Double {
        GlucoseVariabilityCalculator.calculateCV(from: filteredReadings)
    }
    
    private var sd: Double {
        GlucoseVariabilityCalculator.calculateSD(from: filteredReadings)
    }
    
    private var mean: Double {
        GlucoseVariabilityCalculator.calculateMean(from: filteredReadings)
    }
    
    private var filteredReadings: [GlucoseReading] {
        let calendar = Calendar.current
        let thirtyDaysAgo = calendar.date(byAdding: .day, value: -30, to: Date()) ?? Date()
        return readings.filter { $0.timestamp >= thirtyDaysAgo }
    }
    
    private var variabilityLevel: VariabilityLevel {
        VariabilityLevel.level(for: cv)
    }
    
    private var totalReadings: Int {
        filteredReadings.count
    }
    
    var body: some View {
        VStack(spacing: 0) {
            // Header Section
            VStack(spacing: 12) {
                // Title row with badge
                HStack(alignment: .top) {
                    VStack(alignment: .leading, spacing: 4) {
                        Text("GLUCOSE VARIABILITY")
                            .font(.system(size: 13, weight: .bold))
                            .tracking(1.2)
                            .foregroundColor(colorScheme == .dark ? .white.opacity(0.7) : DesignSystem.Colors.gray60)
                        
                        Text("Last 30 Days (\(totalReadings) readings)")
                            .font(.system(size: 14, weight: .medium))
                            .foregroundColor(colorScheme == .dark ? .white.opacity(0.5) : DesignSystem.Colors.gray40)
                    }
                    
                    Spacer()
                    
                    // Period badge
                    Text("30 Days")
                        .font(.system(size: 11, weight: .semibold))
                        .foregroundColor(colorScheme == .dark ? .white.opacity(0.7) : DesignSystem.Colors.gray60)
                        .padding(.horizontal, 10)
                        .padding(.vertical, 5)
                        .background(
                            Capsule()
                                .fill(colorScheme == .dark ? Color.white.opacity(0.08) : Color.black.opacity(0.05))
                        )
                }
                
                // Pattern indicator
                HStack(spacing: 8) {
                    Text("Your Glucose Pattern:")
                        .font(.system(size: 14, weight: .medium))
                        .foregroundColor(colorScheme == .dark ? .white.opacity(0.6) : DesignSystem.Colors.gray60)
                    
                    Spacer()
                    
                    // Variability badge
                    HStack(spacing: 6) {
                        Image(systemName: variabilityLevel.icon)
                            .font(.system(size: 12, weight: .semibold))
                        
                        Text(variabilityLevel.rawValue)
                            .font(.system(size: 12, weight: .bold))
                    }
                    .foregroundColor(variabilityLevel.color)
                    .padding(.horizontal, 12)
                    .padding(.vertical, 6)
                    .background(
                        Capsule()
                            .fill(variabilityLevel.color.opacity(0.15))
                    )
                }
            }
            .padding(.horizontal, 20)
            .padding(.top, 20)
            .padding(.bottom, 16)
            
            // Chart Section
            VariabilityChart(dailyRanges: dailyRanges)
                .frame(height: 180)
                .padding(.horizontal, 16)
            
            // X-Axis label
            Text("Days of Month")
                .font(.system(size: 10, weight: .medium))
                .foregroundColor(colorScheme == .dark ? .white.opacity(0.4) : DesignSystem.Colors.gray40)
                .padding(.top, 8)
            
            // Stats Row
            VariabilityStatsRow(cv: cv, sd: sd, mean: mean)
                .padding(.horizontal, 20)
                .padding(.top, 16)
            
            // Interpretation footer
            HStack(spacing: 8) {
                Image(systemName: "info.circle.fill")
                    .font(.system(size: 12))
                    .foregroundColor(variabilityLevel.color.opacity(0.8))
                
                Text(variabilityLevel.description)
                    .font(.system(size: 12, weight: .regular))
                    .foregroundColor(colorScheme == .dark ? .white.opacity(0.5) : DesignSystem.Colors.gray40)
                    .lineLimit(2)
                    .fixedSize(horizontal: false, vertical: true)
            }
            .padding(.horizontal, 20)
            .padding(.top, 16)
            .padding(.bottom, 20)
        }
        .background(
            ZStack {
                // Glass morphic background
                RoundedRectangle(cornerRadius: 24)
                    .fill(
                        colorScheme == .dark
                            ? Color.white.opacity(0.05)
                            : Color.white.opacity(0.95)
                    )
                
                // Subtle gradient overlay
                RoundedRectangle(cornerRadius: 24)
                    .fill(
                        LinearGradient(
                            colors: [
                                variabilityLevel.color.opacity(0.03),
                                Color.clear
                            ],
                            startPoint: .topLeading,
                            endPoint: .bottomTrailing
                        )
                    )
            }
        )
        .overlay(
            RoundedRectangle(cornerRadius: 24)
                .stroke(
                    colorScheme == .dark
                        ? Color.white.opacity(0.1)
                        : Color.black.opacity(0.05),
                    lineWidth: 1
                )
        )
        .shadow(
            color: colorScheme == .dark
                ? Color.black.opacity(0.3)
                : Color.black.opacity(0.08),
            radius: 16,
            x: 0,
            y: 8
        )
    }
}

// MARK: - Preview

#Preview("Glucose Variability Card") {
    ScrollView {
        VStack(spacing: 20) {
            GlucoseVariabilityCard(readings: GlucoseVariabilityCard.sampleReadings)
                .padding(.horizontal, 16)
        }
        .padding(.vertical, 20)
    }
    .background(DesignSystem.Colors.appBackground)
}

// MARK: - Sample Data Extension

extension GlucoseVariabilityCard {
    static var sampleReadings: [GlucoseReading] {
        var readings: [GlucoseReading] = []
        let calendar = Calendar.current
        let now = Date()
        
        // Generate 89 sample readings over 30 days with variability
        for day in 0..<30 {
            guard let date = calendar.date(byAdding: .day, value: -day, to: now) else { continue }
            
            // 2-4 readings per day
            let readingsPerDay = Int.random(in: 2...4)
            
            for reading in 0..<readingsPerDay {
                let hour = [7, 12, 18, 22][min(reading, 3)]
                guard let timestamp = calendar.date(bySettingHour: hour, minute: Int.random(in: 0...59), second: 0, of: date) else { continue }
                
                // Create variability - some days have high swings
                let baseValue: Int
                if day % 5 == 0 {
                    // High variability day
                    baseValue = Int.random(in: 60...250)
                } else if day % 3 == 0 {
                    // Moderate variability
                    baseValue = Int.random(in: 80...200)
                } else {
                    // Stable day
                    baseValue = Int.random(in: 90...160)
                }
                
                let contexts: [MealContext] = [.fasting, .postBreakfast, .postLunch, .bedtime]
                readings.append(GlucoseReading(
                    value: baseValue,
                    mealContext: contexts[min(reading, 3)],
                    timestamp: timestamp,
                    notes: nil
                ))
            }
        }
        
        return readings
    }
}
