//
//  GlucoseRiskRadar.swift
//  diabete- care
//
//  Production-Grade Glucose Risk Radar
//  Comprehensive Risk Assessment with Spider Chart Visualization
//
//  Features:
//  - 5-axis radar/spider chart using SwiftUI Canvas
//  - Current state vs target overlay
//  - Risk scores with color coding
//  - Time-of-day risk breakdown
//  - Trend indicators
//  - Glassmorphic card design
//
//  Clinical Standards:
//  - ADA/EASD 2023 Guidelines compliant
//  - Time Below Range (TBR) < 4% target
//  - Time Above Range (TAR) < 25% target
//  - CV < 36% stability target
//  - TIR > 70% glycemic control target
//

import SwiftUI
import Foundation
import CoreGraphics

// MARK: - Risk Metrics Model

struct GlucoseRiskMetrics {
    let hypoglycemiaRisk: Double    // Time Below Range %
    let hyperglycemiaRisk: Double   // Time Above Range %
    let variability: Double         // CV %
    let timeInRange: Double         // TIR %
    let averageGlucose: Double      // mg/dL
    
    // Clinical targets
    static let targetHypoglycemia: Double = 4.0     // <4% TBR
    static let targetHyperglycemia: Double = 25.0   // <25% TAR
    static let targetVariability: Double = 36.0     // <36% CV
    static let targetTIR: Double = 70.0             // >70% TIR
    static let targetAverage: Double = 120.0        // ~120 mg/dL
    
    // Normalize values to 0-1 scale for radar chart
    var normalizedHypoglycemia: Double {
        min(1.0, hypoglycemiaRisk / 20.0)  // 20% = max risk
    }
    
    var normalizedHyperglycemia: Double {
        min(1.0, hyperglycemiaRisk / 50.0)  // 50% = max risk
    }
    
    var normalizedVariability: Double {
        min(1.0, variability / 60.0)  // 60% = max risk
    }
    
    var normalizedTIR: Double {
        1.0 - min(1.0, timeInRange / 100.0)  // Inverted: lower TIR = higher risk
    }
    
    var normalizedAverage: Double {
        let deviation = abs(averageGlucose - 120.0)
        return min(1.0, deviation / 100.0)  // 100 mg/dL deviation = max risk
    }
    
    // Target normalized values
    static var targetNormalizedHypoglycemia: Double { 4.0 / 20.0 }
    static var targetNormalizedHyperglycemia: Double { 25.0 / 50.0 }
    static var targetNormalizedVariability: Double { 36.0 / 60.0 }
    static var targetNormalizedTIR: Double { 1.0 - 70.0 / 100.0 }
    static var targetNormalizedAverage: Double { 0.0 }
    
    // Overall risk score (0-100)
    var overallRiskScore: Double {
        let weights = [0.25, 0.20, 0.20, 0.25, 0.10]  // Hypo, Hyper, CV, TIR, Avg
        let values = [normalizedHypoglycemia, normalizedHyperglycemia, normalizedVariability, normalizedTIR, normalizedAverage]
        return zip(weights, values).reduce(0) { $0 + $1.0 * $1.1 } * 100
    }
    
    var riskLevel: RiskLevel {
        switch overallRiskScore {
        case 0..<20: return .low
        case 20..<40: return .moderate
        case 40..<60: return .elevated
        case 60..<80: return .high
        default: return .critical
        }
    }
}

// MARK: - Risk Level Enum

enum RiskLevel: String, CaseIterable {
    case low = "Low"
    case moderate = "Moderate"
    case elevated = "Elevated"
    case high = "High"
    case critical = "Critical"
    
    var color: Color {
        switch self {
        case .low: return DesignSystem.Colors.glucoseInRange
        case .moderate: return DesignSystem.Colors.success
        case .elevated: return DesignSystem.Colors.warning
        case .high: return DesignSystem.Colors.glucoseHigh
        case .critical: return DesignSystem.Colors.glucoseLow
        }
    }
    
    var icon: String {
        switch self {
        case .low: return "checkmark.shield.fill"
        case .moderate: return "shield.fill"
        case .elevated: return "exclamationmark.shield.fill"
        case .high: return "exclamationmark.triangle.fill"
        case .critical: return "xmark.octagon.fill"
        }
    }
}

// MARK: - Time Period Risk

struct TimePeriodRisk: Identifiable {
    let id = UUID()
    let period: TimePeriod
    let riskScore: Double  // 0-100
    let primaryConcern: String?
    let recommendation: String?
    
    enum TimePeriod: String, CaseIterable {
        case night = "Night"
        case morning = "Morning"
        case afternoon = "Afternoon"
        case evening = "Evening"
        
        var timeRange: String {
            switch self {
            case .night: return "12AM - 6AM"
            case .morning: return "6AM - 12PM"
            case .afternoon: return "12PM - 6PM"
            case .evening: return "6PM - 12AM"
            }
        }
        
        var icon: String {
            switch self {
            case .night: return "moon.zzz.fill"
            case .morning: return "sunrise.fill"
            case .afternoon: return "sun.max.fill"
            case .evening: return "sunset.fill"
            }
        }
        
        var hourRange: ClosedRange<Int> {
            switch self {
            case .night: return 0...5
            case .morning: return 6...11
            case .afternoon: return 12...17
            case .evening: return 18...23
            }
        }
    }
    
    var riskLevel: RiskLevel {
        switch riskScore {
        case 0..<20: return .low
        case 20..<40: return .moderate
        case 40..<60: return .elevated
        case 60..<80: return .high
        default: return .critical
        }
    }
}

// MARK: - Glucose Risk Radar Card

struct GlucoseRiskRadar: View {
    let readings: [GlucoseReading]
    
    @State private var showDetailSheet: Bool = false
    @State private var animateRadar: Bool = false
    @State private var selectedPeriod: TimePeriodRisk?
    
    @Environment(\.colorScheme) var colorScheme
    
    private var metrics: GlucoseRiskMetrics {
        calculateMetrics()
    }
    
    private var timePeriodRisks: [TimePeriodRisk] {
        calculateTimePeriodRisks()
    }
    
    private var weeklyTrend: Double {
        calculateWeeklyTrend()
    }
    
    var body: some View {
        VStack(spacing: 0) {
            // Header
            radarHeader
            
            // Radar Chart
            radarChart
                .frame(height: 220)
            
            // Risk Scores Summary
            riskScoresSummary
            
            // Trend Indicator
            trendIndicator
            
            // Tap for Details
            detailsButton
        }
        .padding(16)
        .background(cardBackground)
        .onAppear {
            withAnimation(.easeOut(duration: 0.8)) {
                animateRadar = true
            }
        }
        .sheet(isPresented: $showDetailSheet) {
            RiskDetailSheet(
                metrics: metrics,
                timePeriodRisks: timePeriodRisks,
                readings: readings
            )
            .presentationDetents([.medium, .large])
            .presentationDragIndicator(.visible)
        }
    }
    
    // MARK: - Header
    
    private var radarHeader: some View {
        HStack {
            VStack(alignment: .leading, spacing: DesignSystem.Spacing.labelValueSpacing) {
                Text("Risk Radar")
                    .font(DesignSystem.Typography.cardTitle)
                    .foregroundColor(DesignSystem.Colors.textPrimary)
                
                Text("Comprehensive Risk Assessment")
                    .font(DesignSystem.Typography.cardSubtitle)
                    .foregroundColor(DesignSystem.Colors.textSecondary)
            }
            
            Spacer()
            
            // Overall Risk Badge
            HStack(spacing: 6) {
                Image(systemName: metrics.riskLevel.icon)
                    .font(.system(size: 12))
                
                Text(metrics.riskLevel.rawValue)
                    .font(DesignSystem.Typography.buttonTextSmall)
            }
            .foregroundColor(metrics.riskLevel.color)
            .padding(.horizontal, 10)
            .padding(.vertical, 6)
            .background(
                Capsule()
                    .fill(metrics.riskLevel.color.opacity(0.15))
            )
        }
        .padding(.bottom, DesignSystem.Spacing.md)
    }
    
    // MARK: - Radar Chart
    
    private var radarChart: some View {
        GeometryReader { geometry in
            let center = CGPoint(x: geometry.size.width / 2, y: geometry.size.height / 2)
            let radius = min(geometry.size.width, geometry.size.height) / 2 - 40
            
            ZStack {
                // Background grid
                ForEach(1...4, id: \.self) { level in
                    RadarGridShape(sides: 5, scale: Double(level) / 4.0)
                        .stroke(DesignSystem.Colors.divider, lineWidth: 1)
                        .frame(width: radius * 2, height: radius * 2)
                        .position(center)
                }
                
                // Axis lines
                ForEach(0..<5, id: \.self) { index in
                    let angle = (Double(index) * 72.0 - 90.0) * .pi / 180.0
                    let endPoint = CGPoint(
                        x: center.x + cos(angle) * radius,
                        y: center.y + sin(angle) * radius
                    )
                    
                    Path { path in
                        path.move(to: center)
                        path.addLine(to: endPoint)
                    }
                    .stroke(DesignSystem.Colors.divider, lineWidth: 1)
                }
                
                // Target area (ideal zone)
                RadarDataShape(
                    values: [
                        GlucoseRiskMetrics.targetNormalizedHypoglycemia,
                        GlucoseRiskMetrics.targetNormalizedHyperglycemia,
                        GlucoseRiskMetrics.targetNormalizedVariability,
                        GlucoseRiskMetrics.targetNormalizedTIR,
                        GlucoseRiskMetrics.targetNormalizedAverage
                    ]
                )
                .fill(DesignSystem.Colors.glucoseInRange.opacity(0.15))
                .frame(width: radius * 2, height: radius * 2)
                .position(center)
                
                RadarDataShape(
                    values: [
                        GlucoseRiskMetrics.targetNormalizedHypoglycemia,
                        GlucoseRiskMetrics.targetNormalizedHyperglycemia,
                        GlucoseRiskMetrics.targetNormalizedVariability,
                        GlucoseRiskMetrics.targetNormalizedTIR,
                        GlucoseRiskMetrics.targetNormalizedAverage
                    ]
                )
                .stroke(DesignSystem.Colors.glucoseInRange, style: StrokeStyle(lineWidth: 2, dash: [5, 5]))
                .frame(width: radius * 2, height: radius * 2)
                .position(center)
                
                // Current values
                RadarDataShape(
                    values: animateRadar ? [
                        metrics.normalizedHypoglycemia,
                        metrics.normalizedHyperglycemia,
                        metrics.normalizedVariability,
                        metrics.normalizedTIR,
                        metrics.normalizedAverage
                    ] : [0, 0, 0, 0, 0]
                )
                .fill(
                    LinearGradient(
                        colors: [
                            metrics.riskLevel.color.opacity(0.4),
                            metrics.riskLevel.color.opacity(0.1)
                        ],
                        startPoint: .top,
                        endPoint: .bottom
                    )
                )
                .frame(width: radius * 2, height: radius * 2)
                .position(center)
                .animation(.easeOut(duration: 0.8), value: animateRadar)
                
                RadarDataShape(
                    values: animateRadar ? [
                        metrics.normalizedHypoglycemia,
                        metrics.normalizedHyperglycemia,
                        metrics.normalizedVariability,
                        metrics.normalizedTIR,
                        metrics.normalizedAverage
                    ] : [0, 0, 0, 0, 0]
                )
                .stroke(metrics.riskLevel.color, lineWidth: 2)
                .frame(width: radius * 2, height: radius * 2)
                .position(center)
                .animation(.easeOut(duration: 0.8), value: animateRadar)
                
                // Data points
                ForEach(0..<5, id: \.self) { index in
                    let values = [
                        metrics.normalizedHypoglycemia,
                        metrics.normalizedHyperglycemia,
                        metrics.normalizedVariability,
                        metrics.normalizedTIR,
                        metrics.normalizedAverage
                    ]
                    let value = animateRadar ? values[index] : 0
                    let angle = (Double(index) * 72.0 - 90.0) * .pi / 180.0
                    let pointRadius = radius * value
                    let point = CGPoint(
                        x: center.x + cos(angle) * pointRadius,
                        y: center.y + sin(angle) * pointRadius
                    )
                    
                    Circle()
                        .fill(metrics.riskLevel.color)
                        .frame(width: 8, height: 8)
                        .position(point)
                        .animation(.easeOut(duration: 0.8).delay(Double(index) * 0.1), value: animateRadar)
                }
                
                // Axis labels
                ForEach(0..<5, id: \.self) { index in
                    let labels = ["Hypo Risk", "Hyper Risk", "Variability", "TIR Gap", "Avg Deviation"]
                    let angle = (Double(index) * 72.0 - 90.0) * .pi / 180.0
                    let labelRadius = radius + 25
                    let labelPoint = CGPoint(
                        x: center.x + cos(angle) * labelRadius,
                        y: center.y + sin(angle) * labelRadius
                    )
                    
                    Text(labels[index])
                        .font(DesignSystem.Typography.chartLabel)
                        .foregroundColor(DesignSystem.Colors.textSecondary)
                        .multilineTextAlignment(.center)
                        .frame(width: 60)
                        .position(labelPoint)
                }
            }
        }
    }
    
    // MARK: - Risk Scores Summary
    
    private var riskScoresSummary: some View {
        VStack(spacing: DesignSystem.Spacing.sm) {
            HStack(spacing: 0) {
                riskScoreItem(
                    label: "Hypoglycemia",
                    value: "\(Int(metrics.hypoglycemiaRisk))%",
                    target: "<\(Int(GlucoseRiskMetrics.targetHypoglycemia))%",
                    isGood: metrics.hypoglycemiaRisk < GlucoseRiskMetrics.targetHypoglycemia
                )
                
                Divider()
                    .frame(height: 30)
                    .background(DesignSystem.Colors.divider)
                
                riskScoreItem(
                    label: "Hyperglycemia",
                    value: "\(Int(metrics.hyperglycemiaRisk))%",
                    target: "<\(Int(GlucoseRiskMetrics.targetHyperglycemia))%",
                    isGood: metrics.hyperglycemiaRisk < GlucoseRiskMetrics.targetHyperglycemia
                )
                
                Divider()
                    .frame(height: 30)
                    .background(DesignSystem.Colors.divider)
                
                riskScoreItem(
                    label: "Variability",
                    value: "\(Int(metrics.variability))%",
                    target: "<\(Int(GlucoseRiskMetrics.targetVariability))%",
                    isGood: metrics.variability < GlucoseRiskMetrics.targetVariability
                )
            }
            
            HStack(spacing: 0) {
                riskScoreItem(
                    label: "Time in Range",
                    value: "\(Int(metrics.timeInRange))%",
                    target: ">\(Int(GlucoseRiskMetrics.targetTIR))%",
                    isGood: metrics.timeInRange >= GlucoseRiskMetrics.targetTIR
                )
                
                Divider()
                    .frame(height: 30)
                    .background(DesignSystem.Colors.divider)
                
                riskScoreItem(
                    label: "Average",
                    value: "\(Int(metrics.averageGlucose))",
                    target: "~\(Int(GlucoseRiskMetrics.targetAverage))",
                    isGood: abs(metrics.averageGlucose - GlucoseRiskMetrics.targetAverage) < 20
                )
                
                Divider()
                    .frame(height: 30)
                    .background(DesignSystem.Colors.divider)
                
                riskScoreItem(
                    label: "Risk Score",
                    value: "\(Int(metrics.overallRiskScore))",
                    target: "<20",
                    isGood: metrics.overallRiskScore < 20
                )
            }
        }
        .padding(.vertical, DesignSystem.Spacing.listItemSpacing)
        .background(
            RoundedRectangle(cornerRadius: DesignSystem.CornerRadius.innerCard)
                .fill(colorScheme == .dark ? DesignSystem.Colors.cardInnerDark : DesignSystem.Colors.cardInnerLight)
        )
        .padding(.top, DesignSystem.Spacing.sm)
    }
    
    private func riskScoreItem(label: String, value: String, target: String, isGood: Bool) -> some View {
        VStack(spacing: 2) {
            Text(value)
                .font(.system(size: 14, weight: .bold, design: .rounded))
                .foregroundColor(isGood ? DesignSystem.Colors.glucoseInRange : DesignSystem.Colors.glucoseHigh)
            
            Text(label)
                .font(DesignSystem.Typography.chartLabel)
                .foregroundColor(DesignSystem.Colors.textTertiary)
            
            Text(target)
                .font(.system(size: 8, weight: .regular))
                .foregroundColor(colorScheme == .dark ? .white.opacity(0.3) : DesignSystem.Colors.gray30)
        }
        .frame(maxWidth: .infinity)
    }
    
    // MARK: - Trend Indicator
    
    private var trendIndicator: some View {
        HStack(spacing: 8) {
            Image(systemName: weeklyTrend > 0 ? "arrow.up.right" : (weeklyTrend < 0 ? "arrow.down.right" : "arrow.right"))
                .font(.system(size: 12, weight: .semibold))
                .foregroundColor(weeklyTrend > 0 ? Color(red: 1.0, green: 0.23, blue: 0.19) : (weeklyTrend < 0 ? Color(red: 0.20, green: 0.78, blue: 0.35) : DesignSystem.Colors.gray40))
            
            Text(trendText)
                .font(.system(size: 12, weight: .medium))
                .foregroundColor(colorScheme == .dark ? .white.opacity(0.7) : DesignSystem.Colors.gray60)
            
            Spacer()
            
            // Legend
            HStack(spacing: 12) {
                HStack(spacing: 4) {
                    Circle()
                        .stroke(Color(red: 0.20, green: 0.78, blue: 0.35), style: StrokeStyle(lineWidth: 2, dash: [3, 3]))
                        .frame(width: 8, height: 8)
                    Text("Target")
                        .font(.system(size: 9, weight: .medium))
                        .foregroundColor(colorScheme == .dark ? .white.opacity(0.5) : DesignSystem.Colors.gray40)
                }
                
                HStack(spacing: 4) {
                    Circle()
                        .fill(metrics.riskLevel.color)
                        .frame(width: 8, height: 8)
                    Text("Current")
                        .font(.system(size: 9, weight: .medium))
                        .foregroundColor(colorScheme == .dark ? .white.opacity(0.5) : DesignSystem.Colors.gray40)
                }
            }
        }
        .padding(.top, 12)
    }
    
    private var trendText: String {
        let absChange = abs(weeklyTrend)
        if absChange < 5 {
            return "Risk stable this week"
        } else if weeklyTrend > 0 {
            return "Risk increased \(Int(absChange))% this week"
        } else {
            return "Risk decreased \(Int(absChange))% this week"
        }
    }
    
    // MARK: - Details Button
    
    private var detailsButton: some View {
        Button(action: {
            showDetailSheet = true
            HapticManager.triggerLightImpact()
        }) {
            HStack {
                Text("View Detailed Breakdown")
                    .font(.system(size: 13, weight: .semibold))
                
                Image(systemName: "chevron.right")
                    .font(.system(size: 11, weight: .semibold))
            }
            .foregroundColor(Color(red: 0.08, green: 0.72, blue: 0.65))
            .frame(maxWidth: .infinity)
            .padding(.vertical, 12)
            .background(
                RoundedRectangle(cornerRadius: 10)
                    .fill(Color(red: 0.08, green: 0.72, blue: 0.65).opacity(0.12))
            )
        }
        .padding(.top, 12)
    }
    
    // MARK: - Background
    
    private var cardBackground: some View {
        RoundedRectangle(cornerRadius: 24)
            .fill(
                colorScheme == .dark
                    ? Color(red: 0.08, green: 0.08, blue: 0.10)
                    : Color.white
            )
            .overlay(
                RoundedRectangle(cornerRadius: 24)
                    .stroke(
                        LinearGradient(
                            colors: [
                                colorScheme == .dark ? Color.white.opacity(0.15) : Color.black.opacity(0.08),
                                colorScheme == .dark ? Color.white.opacity(0.05) : Color.black.opacity(0.02)
                            ],
                            startPoint: .topLeading,
                            endPoint: .bottomTrailing
                        ),
                        lineWidth: 1
                    )
            )
            .shadow(
                color: colorScheme == .dark ? Color.black.opacity(0.4) : Color.black.opacity(0.08),
                radius: 16,
                x: 0,
                y: 8
            )
    }
    
    // MARK: - Calculations
    
    private func calculateMetrics() -> GlucoseRiskMetrics {
        guard !readings.isEmpty else {
            return GlucoseRiskMetrics(
                hypoglycemiaRisk: 0,
                hyperglycemiaRisk: 0,
                variability: 0,
                timeInRange: 0,
                averageGlucose: 0
            )
        }
        
        let total = Double(readings.count)
        let belowRange = Double(readings.filter { $0.value < 70 }.count)
        let aboveRange = Double(readings.filter { $0.value > 180 }.count)
        let inRange = Double(readings.filter { $0.value >= 70 && $0.value <= 180 }.count)
        
        let avg = Double(readings.reduce(0) { $0 + $1.value }) / total
        let squaredDiffs = readings.map { pow(Double($0.value) - avg, 2) }
        let variance = squaredDiffs.reduce(0, +) / total
        let cv = (sqrt(variance) / avg) * 100
        
        return GlucoseRiskMetrics(
            hypoglycemiaRisk: (belowRange / total) * 100,
            hyperglycemiaRisk: (aboveRange / total) * 100,
            variability: cv,
            timeInRange: (inRange / total) * 100,
            averageGlucose: avg
        )
    }
    
    private func calculateTimePeriodRisks() -> [TimePeriodRisk] {
        let calendar = Calendar.current
        
        return TimePeriodRisk.TimePeriod.allCases.map { period in
            let periodReadings = readings.filter { reading in
                let hour = calendar.component(.hour, from: reading.timestamp)
                return period.hourRange.contains(hour)
            }
            
            guard !periodReadings.isEmpty else {
                return TimePeriodRisk(period: period, riskScore: 0, primaryConcern: nil, recommendation: nil)
            }
            
            let total = Double(periodReadings.count)
            let belowRange = Double(periodReadings.filter { $0.value < 70 }.count)
            let aboveRange = Double(periodReadings.filter { $0.value > 180 }.count)
            
            let hypoRisk = (belowRange / total) * 100
            let hyperRisk = (aboveRange / total) * 100
            let riskScore = (hypoRisk * 2 + hyperRisk) / 3 * 100 / 50  // Weighted risk
            
            var concern: String? = nil
            var recommendation: String? = nil
            
            if hypoRisk > 10 {
                concern = "Hypoglycemia risk"
                recommendation = period == .night ? "Consider reducing basal insulin" : "Check pre-meal glucose"
            } else if hyperRisk > 30 {
                concern = "Hyperglycemia risk"
                recommendation = period == .morning ? "Check dawn phenomenon" : "Review meal timing"
            }
            
            return TimePeriodRisk(
                period: period,
                riskScore: min(100, riskScore * 100),
                primaryConcern: concern,
                recommendation: recommendation
            )
        }
    }
    
    private func calculateWeeklyTrend() -> Double {
        let calendar = Calendar.current
        let now = Date()
        
        guard let weekAgo = calendar.date(byAdding: .day, value: -7, to: now),
              let twoWeeksAgo = calendar.date(byAdding: .day, value: -14, to: now) else {
            return 0
        }
        
        let thisWeekReadings = readings.filter { $0.timestamp >= weekAgo }
        let lastWeekReadings = readings.filter { $0.timestamp >= twoWeeksAgo && $0.timestamp < weekAgo }
        
        guard !thisWeekReadings.isEmpty, !lastWeekReadings.isEmpty else { return 0 }
        
        let thisWeekTIR = Double(thisWeekReadings.filter { $0.value >= 70 && $0.value <= 180 }.count) / Double(thisWeekReadings.count) * 100
        let lastWeekTIR = Double(lastWeekReadings.filter { $0.value >= 70 && $0.value <= 180 }.count) / Double(lastWeekReadings.count) * 100
        
        // Negative means improvement (lower risk)
        return lastWeekTIR - thisWeekTIR
    }
}

// MARK: - Radar Grid Shape

struct RadarGridShape: Shape {
    let sides: Int
    let scale: Double
    
    func path(in rect: CGRect) -> Path {
        let center = CGPoint(x: rect.midX, y: rect.midY)
        let radius = min(rect.width, rect.height) / 2 * scale
        
        var path = Path()
        
        for i in 0..<sides {
            let angle = (Double(i) * 360.0 / Double(sides) - 90.0) * .pi / 180.0
            let point = CGPoint(
                x: center.x + cos(angle) * radius,
                y: center.y + sin(angle) * radius
            )
            
            if i == 0 {
                path.move(to: point)
            } else {
                path.addLine(to: point)
            }
        }
        
        path.closeSubpath()
        return path
    }
}

// MARK: - Radar Data Shape

struct RadarDataShape: Shape {
    let values: [Double]
    
    var animatableData: AnimatablePair<AnimatablePair<Double, Double>, AnimatablePair<AnimatablePair<Double, Double>, Double>> {
        get {
            AnimatablePair(
                AnimatablePair(values[0], values[1]),
                AnimatablePair(AnimatablePair(values[2], values[3]), values[4])
            )
        }
        set {
            // Not needed for this use case
        }
    }
    
    func path(in rect: CGRect) -> Path {
        let center = CGPoint(x: rect.midX, y: rect.midY)
        let maxRadius = min(rect.width, rect.height) / 2
        
        var path = Path()
        
        for (index, value) in values.enumerated() {
            let angle = (Double(index) * 360.0 / Double(values.count) - 90.0) * .pi / 180.0
            let radius = maxRadius * min(1.0, max(0.05, value))
            let point = CGPoint(
                x: center.x + cos(angle) * radius,
                y: center.y + sin(angle) * radius
            )
            
            if index == 0 {
                path.move(to: point)
            } else {
                path.addLine(to: point)
            }
        }
        
        path.closeSubpath()
        return path
    }
}

// MARK: - Risk Detail Sheet

struct RiskDetailSheet: View {
    let metrics: GlucoseRiskMetrics
    let timePeriodRisks: [TimePeriodRisk]
    let readings: [GlucoseReading]
    
    @Environment(\.colorScheme) var colorScheme
    @Environment(\.dismiss) var dismiss
    
    var body: some View {
        NavigationStack {
            ScrollView(showsIndicators: false) {
                VStack(spacing: 20) {
                    // Overall Risk Summary
                    overallRiskSummary
                    
                    // Time Period Breakdown
                    timePeriodBreakdown
                    
                    // Primary Concerns
                    primaryConcerns
                    
                    // Recommendations
                    recommendations
                }
                .padding(16)
            }
            .background(
                colorScheme == .dark
                    ? Color(red: 0.05, green: 0.05, blue: 0.07)
                    : Color(red: 0.96, green: 0.96, blue: 0.98)
            )
            .navigationTitle("Risk Breakdown")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button("Done") { dismiss() }
                        .font(.system(size: 16, weight: .semibold))
                        .foregroundColor(Color(red: 0.08, green: 0.72, blue: 0.65))
                }
            }
        }
    }
    
    // MARK: - Overall Risk Summary
    
    private var overallRiskSummary: some View {
        HStack(spacing: 16) {
            // Risk Score Circle
            ZStack {
                Circle()
                    .stroke(metrics.riskLevel.color.opacity(0.3), lineWidth: 10)
                    .frame(width: 90, height: 90)
                
                Circle()
                    .trim(from: 0, to: metrics.overallRiskScore / 100)
                    .stroke(metrics.riskLevel.color, style: StrokeStyle(lineWidth: 10, lineCap: .round))
                    .frame(width: 90, height: 90)
                    .rotationEffect(.degrees(-90))
                
                VStack(spacing: 0) {
                    Text("\(Int(metrics.overallRiskScore))")
                        .font(.system(size: 24, weight: .bold, design: .rounded))
                        .foregroundColor(metrics.riskLevel.color)
                    
                    Text("Risk")
                        .font(.system(size: 10, weight: .medium))
                        .foregroundColor(colorScheme == .dark ? .white.opacity(0.5) : DesignSystem.Colors.gray40)
                }
            }
            
            VStack(alignment: .leading, spacing: 8) {
                HStack {
                    Image(systemName: metrics.riskLevel.icon)
                        .foregroundColor(metrics.riskLevel.color)
                    
                    Text("\(metrics.riskLevel.rawValue) Risk")
                        .font(.system(size: 16, weight: .semibold))
                        .foregroundColor(colorScheme == .dark ? .white : DesignSystem.Colors.gray80)
                }
                
                Text(riskDescription)
                    .font(.system(size: 12, weight: .regular))
                    .foregroundColor(colorScheme == .dark ? .white.opacity(0.6) : DesignSystem.Colors.gray60)
                    .lineLimit(3)
            }
            
            Spacer()
        }
        .padding(16)
        .background(
            RoundedRectangle(cornerRadius: 16)
                .fill(colorScheme == .dark ? Color.white.opacity(0.05) : Color.white)
        )
    }
    
    private var riskDescription: String {
        switch metrics.riskLevel {
        case .low: return "Your glucose control is excellent. Keep up the great work!"
        case .moderate: return "Minor adjustments could improve your control further."
        case .elevated: return "Some areas need attention. Review the breakdown below."
        case .high: return "Multiple risk factors detected. Consider consulting your healthcare provider."
        case .critical: return "Urgent attention needed. Please consult your healthcare provider."
        }
    }
    
    // MARK: - Time Period Breakdown
    
    private var timePeriodBreakdown: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("Risk by Time of Day")
                .font(.system(size: 14, weight: .semibold))
                .foregroundColor(colorScheme == .dark ? .white : DesignSystem.Colors.gray80)
            
            ForEach(timePeriodRisks) { risk in
                HStack(spacing: 12) {
                    // Period icon
                    Image(systemName: risk.period.icon)
                        .font(.system(size: 14))
                        .foregroundColor(risk.riskLevel.color)
                        .frame(width: 28, height: 28)
                        .background(
                            Circle()
                                .fill(risk.riskLevel.color.opacity(0.15))
                        )
                    
                    VStack(alignment: .leading, spacing: 2) {
                        Text(risk.period.rawValue)
                            .font(.system(size: 13, weight: .medium))
                            .foregroundColor(colorScheme == .dark ? .white : DesignSystem.Colors.gray80)
                        
                        Text(risk.period.timeRange)
                            .font(.system(size: 10, weight: .regular))
                            .foregroundColor(colorScheme == .dark ? .white.opacity(0.5) : DesignSystem.Colors.gray40)
                    }
                    
                    Spacer()
                    
                    // Risk bar
                    HStack(spacing: 2) {
                        ForEach(0..<10, id: \.self) { index in
                            Circle()
                                .fill(index < Int(risk.riskScore / 10) ? risk.riskLevel.color : (colorScheme == .dark ? Color.white.opacity(0.1) : Color.black.opacity(0.1)))
                                .frame(width: 8, height: 8)
                        }
                    }
                    
                    Text(risk.riskLevel.rawValue)
                        .font(.system(size: 10, weight: .semibold))
                        .foregroundColor(risk.riskLevel.color)
                        .frame(width: 55, alignment: .trailing)
                }
                .padding(10)
                .background(
                    RoundedRectangle(cornerRadius: 10)
                        .fill(risk.riskLevel.color.opacity(0.05))
                )
            }
        }
        .padding(16)
        .background(
            RoundedRectangle(cornerRadius: 16)
                .fill(colorScheme == .dark ? Color.white.opacity(0.05) : Color.white)
        )
    }
    
    // MARK: - Primary Concerns
    
    private var primaryConcerns: some View {
        let concerns = timePeriodRisks.compactMap { risk -> (TimePeriodRisk, String)? in
            guard let concern = risk.primaryConcern else { return nil }
            return (risk, concern)
        }
        
        return Group {
            if !concerns.isEmpty {
                VStack(alignment: .leading, spacing: 12) {
                    Text("Primary Concerns")
                        .font(.system(size: 14, weight: .semibold))
                        .foregroundColor(colorScheme == .dark ? .white : DesignSystem.Colors.gray80)
                    
                    ForEach(concerns, id: \.0.id) { (risk, concern) in
                        HStack(spacing: 10) {
                            Image(systemName: "exclamationmark.triangle.fill")
                                .font(.system(size: 12))
                                .foregroundColor(Color(red: 1.0, green: 0.58, blue: 0.0))
                            
                            Text("\(risk.period.rawValue): \(concern)")
                                .font(.system(size: 13, weight: .medium))
                                .foregroundColor(colorScheme == .dark ? .white : DesignSystem.Colors.gray80)
                            
                            Spacer()
                        }
                    }
                }
                .padding(16)
                .background(
                    RoundedRectangle(cornerRadius: 16)
                        .fill(colorScheme == .dark ? Color.white.opacity(0.05) : Color.white)
                )
            }
        }
    }
    
    // MARK: - Recommendations
    
    private var recommendations: some View {
        let recs = timePeriodRisks.compactMap { risk -> (TimePeriodRisk, String)? in
            guard let rec = risk.recommendation else { return nil }
            return (risk, rec)
        }
        
        return Group {
            if !recs.isEmpty {
                VStack(alignment: .leading, spacing: 12) {
                    Text("Recommendations")
                        .font(.system(size: 14, weight: .semibold))
                        .foregroundColor(colorScheme == .dark ? .white : DesignSystem.Colors.gray80)
                    
                    ForEach(recs, id: \.0.id) { (risk, rec) in
                        HStack(spacing: 10) {
                            Image(systemName: "lightbulb.fill")
                                .font(.system(size: 12))
                                .foregroundColor(Color(red: 0.08, green: 0.72, blue: 0.65))
                            
                            VStack(alignment: .leading, spacing: 2) {
                                Text(risk.period.rawValue)
                                    .font(.system(size: 11, weight: .medium))
                                    .foregroundColor(colorScheme == .dark ? .white.opacity(0.5) : DesignSystem.Colors.gray40)
                                
                                Text(rec)
                                    .font(.system(size: 13, weight: .medium))
                                    .foregroundColor(colorScheme == .dark ? .white : DesignSystem.Colors.gray80)
                            }
                            
                            Spacer()
                        }
                        .padding(10)
                        .background(
                            RoundedRectangle(cornerRadius: 10)
                                .fill(Color(red: 0.08, green: 0.72, blue: 0.65).opacity(0.08))
                        )
                    }
                }
                .padding(16)
                .background(
                    RoundedRectangle(cornerRadius: 16)
                        .fill(colorScheme == .dark ? Color.white.opacity(0.05) : Color.white)
                )
            }
        }
    }
}

// MARK: - Previews

#Preview("Risk Radar - Dark") {
    ScrollView {
        GlucoseRiskRadar(readings: generateSampleRiskReadings())
            .padding(16)
    }
    .background(Color(red: 0.05, green: 0.05, blue: 0.07))
    .preferredColorScheme(.dark)
}

#Preview("Risk Radar - Light") {
    ScrollView {
        GlucoseRiskRadar(readings: generateSampleRiskReadings())
            .padding(16)
    }
    .background(Color(red: 0.96, green: 0.96, blue: 0.98))
    .preferredColorScheme(.light)
}

private func generateSampleRiskReadings() -> [GlucoseReading] {
    var readings: [GlucoseReading] = []
    let calendar = Calendar.current
    let now = Date()
    
    for dayOffset in 0..<14 {
        guard let date = calendar.date(byAdding: .day, value: -dayOffset, to: now) else { continue }
        
        for hour in stride(from: 0, to: 24, by: 3) {
            guard let readingDate = calendar.date(bySettingHour: hour, minute: Int.random(in: 0...59), second: 0, of: date) else { continue }
            
            var baseValue: Int
            switch hour {
            case 0...5: baseValue = Int.random(in: 60...100)  // Night - some lows
            case 6...8: baseValue = Int.random(in: 120...180) // Dawn phenomenon
            case 9...11: baseValue = Int.random(in: 100...160)
            case 12...17: baseValue = Int.random(in: 90...140) // Best control
            case 18...23: baseValue = Int.random(in: 110...200) // Evening variability
            default: baseValue = Int.random(in: 90...140)
            }
            
            let contexts: [MealContext] = [.fasting, .preBreakfast, .postBreakfast, .preLunch, .postLunch, .preDinner, .postDinner, .bedtime]
            let context = contexts.randomElement() ?? .fasting
            
            readings.append(GlucoseReading(value: baseValue, mealContext: context, timestamp: readingDate, notes: nil))
        }
    }
    
    return readings.sorted { $0.timestamp > $1.timestamp }
}
