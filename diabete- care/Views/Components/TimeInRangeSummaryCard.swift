//
//  TimeInRangeSummaryCard.swift
//  diabete- care
//
//  Time in Range Summary Card with Donut Chart
//  Visual breakdown of TIR, TBR, TAR metrics
//
//  Features:
//  - Donut chart using Swift Charts
//  - TIR/TBR/TAR percentage breakdown
//  - Target comparisons
//  - Average glucose and CV display
//  - Glassmorphic card design
//
//  Clinical Standards:
//  - TIR > 70% target (ADA/EASD)
//  - TBR < 4% target
//  - TAR < 25% target
//  - CV < 36% stability target
//

import SwiftUI
import Charts

// MARK: - Time Range Category

struct TimeRangeCategory: Identifiable {
    let id = UUID()
    let name: String
    let percentage: Double
    let color: Color
    let target: String
    let isOnTarget: Bool
}

// MARK: - Time in Range Summary Card

struct TimeInRangeSummaryCard: View {
    let readings: [GlucoseReading]
    
    @State private var animateChart: Bool = false
    @State private var showDetailSheet: Bool = false
    
    @Environment(\.colorScheme) var colorScheme
    
    private var tirMetrics: (tir: Double, tbr: Double, tar: Double, veryLow: Double, veryHigh: Double) {
        calculateTIRMetrics()
    }
    
    private var categories: [TimeRangeCategory] {
        [
            TimeRangeCategory(
                name: "In Range",
                percentage: tirMetrics.tir,
                color: DesignSystem.Colors.glucoseInRange,
                target: ">70%",
                isOnTarget: tirMetrics.tir >= 70
            ),
            TimeRangeCategory(
                name: "Above Range",
                percentage: tirMetrics.tar,
                color: DesignSystem.Colors.glucoseHigh,
                target: "<25%",
                isOnTarget: tirMetrics.tar <= 25
            ),
            TimeRangeCategory(
                name: "Below Range",
                percentage: tirMetrics.tbr,
                color: DesignSystem.Colors.glucoseLow,
                target: "<4%",
                isOnTarget: tirMetrics.tbr <= 4
            )
        ]
    }
    
    var body: some View {
        VStack(spacing: 0) {
            // Header
            cardHeader
            
            // Main Content
            HStack(spacing: 20) {
                // Donut Chart
                donutChart
                
                // Stats Column
                statsColumn
            }
            .padding(.bottom, 16)
            
            // Category Breakdown
            categoryBreakdown
        }
        .padding(16)
        .background(cardBackground)
        .onAppear {
            withAnimation(.easeOut(duration: 0.8)) {
                animateChart = true
            }
        }
        .sheet(isPresented: $showDetailSheet) {
            TIRDetailSheet(readings: readings, metrics: tirMetrics)
                .presentationDetents([.medium, .large])
                .presentationDragIndicator(.visible)
        }
    }
    
    // MARK: - Header
    
    private var cardHeader: some View {
        HStack {
            VStack(alignment: .leading, spacing: DesignSystem.Spacing.labelValueSpacing) {
                Text("Time in Range")
                    .font(DesignSystem.Typography.cardTitle)
                    .foregroundColor(DesignSystem.Colors.textPrimary)
                
                Text("Glucose Distribution Summary")
                    .font(DesignSystem.Typography.cardSubtitle)
                    .foregroundColor(DesignSystem.Colors.textSecondary)
            }
            
            Spacer()
            
            // Period badge
            Button(action: { showDetailSheet = true }) {
                HStack(spacing: DesignSystem.Spacing.xs) {
                    Image(systemName: "calendar")
                        .font(.system(size: 10))
                    
                    Text("7 Days")
                        .font(DesignSystem.Typography.badgeText)
                    
                    Image(systemName: "chevron.right")
                        .font(.system(size: 9, weight: .semibold))
                }
                .foregroundColor(DesignSystem.Colors.textTertiary)
                .padding(.horizontal, 10)
                .padding(.vertical, 5)
                .background(
                    Capsule()
                        .fill(colorScheme == .dark ? DesignSystem.Colors.cardInnerDark : DesignSystem.Colors.cardInnerLight)
                )
            }
        }
        .padding(.bottom, DesignSystem.Spacing.md)
    }
    
    // MARK: - Donut Chart
    
    private var donutChart: some View {
        ZStack {
            // Donut segments
            Chart(categories) { category in
                SectorMark(
                    angle: .value("Percentage", animateChart ? category.percentage : 0),
                    innerRadius: .ratio(0.65),
                    angularInset: 2
                )
                .foregroundStyle(category.color)
                .cornerRadius(4)
            }
            .chartLegend(.hidden)
            .frame(width: 140, height: 140)
            .animation(.easeOut(duration: 0.8), value: animateChart)
            
            // Center label
            VStack(spacing: 2) {
                Text(String(format: "%.0f%%", tirMetrics.tir))
                    .font(DesignSystem.Typography.statValueLarge)
                    .foregroundColor(tirMetrics.tir >= 70 ? DesignSystem.Colors.glucoseInRange : DesignSystem.Colors.glucoseHigh)
                
                Text("TIR")
                    .font(DesignSystem.Typography.badgeText)
                    .fontWeight(.semibold)
                    .foregroundColor(DesignSystem.Colors.textTertiary)
            }
        }
    }
    
    // MARK: - Stats Column
    
    private var statsColumn: some View {
        VStack(alignment: .leading, spacing: DesignSystem.Spacing.listItemSpacing) {
            // TIR Status
            HStack(spacing: 6) {
                Image(systemName: tirMetrics.tir >= 70 ? "checkmark.circle.fill" : "exclamationmark.circle.fill")
                    .font(.system(size: 14))
                    .foregroundColor(tirMetrics.tir >= 70 ? DesignSystem.Colors.glucoseInRange : DesignSystem.Colors.glucoseHigh)
                
                Text(tirMetrics.tir >= 70 ? "On Target" : "Below Target")
                    .font(DesignSystem.Typography.buttonTextSmall)
                    .foregroundColor(tirMetrics.tir >= 70 ? DesignSystem.Colors.glucoseInRange : DesignSystem.Colors.glucoseHigh)
            }
            .padding(.horizontal, 10)
            .padding(.vertical, 6)
            .background(
                Capsule()
                    .fill((tirMetrics.tir >= 70 ? DesignSystem.Colors.glucoseInRange : DesignSystem.Colors.glucoseHigh).opacity(0.12))
            )
            
            // Average Glucose
            VStack(alignment: .leading, spacing: 2) {
                Text("Avg Glucose")
                    .font(DesignSystem.Typography.smallCaption)
                    .foregroundColor(DesignSystem.Colors.textTertiary)
                
                HStack(alignment: .lastTextBaseline, spacing: 2) {
                    Text("\(calculateAverageGlucose())")
                        .font(DesignSystem.Typography.statValueSmall)
                        .foregroundColor(DesignSystem.Colors.textPrimary)
                    
                    Text("mg/dL")
                        .font(DesignSystem.Typography.smallCaption)
                        .foregroundColor(DesignSystem.Colors.textQuaternary)
                }
            }
            
            // CV
            VStack(alignment: .leading, spacing: 2) {
                Text("Variability (CV)")
                    .font(DesignSystem.Typography.smallCaption)
                    .foregroundColor(DesignSystem.Colors.textTertiary)
                
                HStack(alignment: .lastTextBaseline, spacing: DesignSystem.Spacing.xs) {
                    Text(String(format: "%.0f%%", calculateCV()))
                        .font(DesignSystem.Typography.statValueSmall)
                        .foregroundColor(calculateCV() < 36 ? DesignSystem.Colors.glucoseInRange : DesignSystem.Colors.glucoseHigh)
                    
                    Image(systemName: calculateCV() < 36 ? "checkmark.circle.fill" : "exclamationmark.circle.fill")
                        .font(.system(size: 10))
                        .foregroundColor(calculateCV() < 36 ? DesignSystem.Colors.glucoseInRange : DesignSystem.Colors.glucoseHigh)
                }
            }
        }
    }
    
    // MARK: - Category Breakdown
    
    private var categoryBreakdown: some View {
        VStack(spacing: DesignSystem.Spacing.sm) {
            ForEach(categories) { category in
                HStack(spacing: 10) {
                    // Color indicator
                    Circle()
                        .fill(category.color)
                        .frame(width: 10, height: 10)
                    
                    // Name
                    Text(category.name)
                        .font(DesignSystem.Typography.statLabel)
                        .foregroundColor(DesignSystem.Colors.textPrimary)
                    
                    Spacer()
                    
                    // Percentage
                    Text(String(format: "%.0f%%", category.percentage))
                        .font(.system(size: 12, weight: .bold, design: .rounded))
                        .foregroundColor(category.color)
                    
                    // Target comparison
                    HStack(spacing: 3) {
                        Image(systemName: category.isOnTarget ? "checkmark" : "exclamationmark")
                            .font(.system(size: 8, weight: .bold))
                        
                        Text(category.target)
                            .font(DesignSystem.Typography.chartLabel)
                    }
                    .foregroundColor(category.isOnTarget ? DesignSystem.Colors.glucoseInRange : DesignSystem.Colors.glucoseHigh)
                    .padding(.horizontal, 6)
                    .padding(.vertical, 3)
                    .background(
                        Capsule()
                            .fill((category.isOnTarget ? DesignSystem.Colors.glucoseInRange : DesignSystem.Colors.glucoseHigh).opacity(0.12))
                    )
                }
            }
        }
        .padding(DesignSystem.Spacing.listItemSpacing)
        .background(
            RoundedRectangle(cornerRadius: DesignSystem.CornerRadius.innerCard)
                .fill(colorScheme == .dark ? DesignSystem.Colors.cardInnerDark : DesignSystem.Colors.cardInnerLight)
        )
    }
    
    // MARK: - Background
    
    private var cardBackground: some View {
        RoundedRectangle(cornerRadius: DesignSystem.CornerRadius.card)
            .fill(colorScheme == .dark ? DesignSystem.Colors.cardDark : DesignSystem.Colors.cardLight)
            .overlay(
                RoundedRectangle(cornerRadius: DesignSystem.CornerRadius.card)
                    .stroke(
                        LinearGradient(
                            colors: [
                                DesignSystem.Colors.glassBorderTop,
                                DesignSystem.Colors.glassBorderBottom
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
    
    private func calculateTIRMetrics() -> (tir: Double, tbr: Double, tar: Double, veryLow: Double, veryHigh: Double) {
        guard !readings.isEmpty else {
            // Sample data for demo
            return (72, 3, 25, 1, 4)
        }
        
        let total = Double(readings.count)
        let veryLow = Double(readings.filter { $0.value < 54 }.count) / total * 100
        let low = Double(readings.filter { $0.value >= 54 && $0.value < 70 }.count) / total * 100
        let inRange = Double(readings.filter { $0.value >= 70 && $0.value <= 180 }.count) / total * 100
        let high = Double(readings.filter { $0.value > 180 && $0.value <= 250 }.count) / total * 100
        let veryHigh = Double(readings.filter { $0.value > 250 }.count) / total * 100
        
        return (inRange, veryLow + low, high + veryHigh, veryLow, veryHigh)
    }
    
    private func calculateAverageGlucose() -> Int {
        guard !readings.isEmpty else { return 128 }
        return readings.reduce(0) { $0 + $1.value } / readings.count
    }
    
    private func calculateCV() -> Double {
        guard readings.count > 1 else { return 32.0 }
        
        let mean = Double(calculateAverageGlucose())
        let squaredDiffs = readings.map { pow(Double($0.value) - mean, 2) }
        let variance = squaredDiffs.reduce(0, +) / Double(readings.count - 1)
        let stdDev = sqrt(variance)
        
        return (stdDev / mean) * 100
    }
}

// MARK: - TIR Detail Sheet

struct TIRDetailSheet: View {
    let readings: [GlucoseReading]
    let metrics: (tir: Double, tbr: Double, tar: Double, veryLow: Double, veryHigh: Double)
    
    @Environment(\.colorScheme) var colorScheme
    @Environment(\.dismiss) var dismiss
    
    var body: some View {
        NavigationStack {
            ScrollView(showsIndicators: false) {
                VStack(spacing: 20) {
                    // Weekly Trend
                    weeklyTrendSection
                    
                    // Detailed Breakdown
                    detailedBreakdown
                    
                    // Recommendations
                    recommendationsSection
                }
                .padding(16)
            }
            .background(
                colorScheme == .dark
                    ? Color(red: 0.05, green: 0.05, blue: 0.07)
                    : Color(red: 0.96, green: 0.96, blue: 0.98)
            )
            .navigationTitle("Time in Range Details")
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
    
    // MARK: - Weekly Trend
    
    private var weeklyTrendSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("Weekly TIR Trend")
                .font(.system(size: 14, weight: .semibold))
                .foregroundColor(colorScheme == .dark ? .white : DesignSystem.Colors.gray80)
            
            Chart {
                ForEach(weeklyTIRData, id: \.day) { data in
                    BarMark(
                        x: .value("Day", data.day),
                        y: .value("TIR", data.tir)
                    )
                    .foregroundStyle(data.tir >= 70 ? Color(red: 0.20, green: 0.78, blue: 0.35) : Color(red: 1.0, green: 0.60, blue: 0.0))
                    .cornerRadius(4)
                }
                
                RuleMark(y: .value("Target", 70))
                    .foregroundStyle(Color(red: 0.20, green: 0.78, blue: 0.35).opacity(0.5))
                    .lineStyle(StrokeStyle(lineWidth: 1, dash: [5, 5]))
            }
            .chartYScale(domain: 0...100)
            .chartYAxis {
                AxisMarks(values: [0, 50, 70, 100]) { value in
                    AxisGridLine()
                        .foregroundStyle(colorScheme == .dark ? Color.white.opacity(0.1) : Color.black.opacity(0.08))
                    AxisValueLabel {
                        if let intValue = value.as(Int.self) {
                            Text("\(intValue)%")
                                .font(.system(size: 9, weight: .medium))
                                .foregroundColor(colorScheme == .dark ? .white.opacity(0.5) : DesignSystem.Colors.gray40)
                        }
                    }
                }
            }
            .chartXAxis {
                AxisMarks { value in
                    AxisValueLabel {
                        if let stringValue = value.as(String.self) {
                            Text(stringValue)
                                .font(.system(size: 9, weight: .medium))
                                .foregroundColor(colorScheme == .dark ? .white.opacity(0.5) : DesignSystem.Colors.gray40)
                        }
                    }
                }
            }
            .frame(height: 150)
        }
        .padding(16)
        .background(
            RoundedRectangle(cornerRadius: 16)
                .fill(colorScheme == .dark ? Color.white.opacity(0.05) : Color.white)
        )
    }
    
    private var weeklyTIRData: [(day: String, tir: Double)] {
        let days = ["Mon", "Tue", "Wed", "Thu", "Fri", "Sat", "Sun"]
        return days.enumerated().map { index, day in
            (day, Double.random(in: 60...85))
        }
    }
    
    // MARK: - Detailed Breakdown
    
    private var detailedBreakdown: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("Detailed Breakdown")
                .font(.system(size: 14, weight: .semibold))
                .foregroundColor(colorScheme == .dark ? .white : DesignSystem.Colors.gray80)
            
            VStack(spacing: 8) {
                breakdownRow(label: "Very Low (<54 mg/dL)", value: metrics.veryLow, target: "<1%", color: Color(red: 0.80, green: 0.0, blue: 0.0))
                breakdownRow(label: "Low (54-69 mg/dL)", value: metrics.tbr - metrics.veryLow, target: "<4%", color: Color(red: 1.0, green: 0.23, blue: 0.19))
                breakdownRow(label: "In Range (70-180 mg/dL)", value: metrics.tir, target: ">70%", color: Color(red: 0.20, green: 0.78, blue: 0.35))
                breakdownRow(label: "High (181-250 mg/dL)", value: metrics.tar - metrics.veryHigh, target: "<25%", color: Color(red: 1.0, green: 0.60, blue: 0.0))
                breakdownRow(label: "Very High (>250 mg/dL)", value: metrics.veryHigh, target: "<5%", color: Color(red: 0.80, green: 0.0, blue: 0.0))
            }
        }
        .padding(16)
        .background(
            RoundedRectangle(cornerRadius: 16)
                .fill(colorScheme == .dark ? Color.white.opacity(0.05) : Color.white)
        )
    }
    
    private func breakdownRow(label: String, value: Double, target: String, color: Color) -> some View {
        VStack(spacing: 6) {
            HStack {
                Circle()
                    .fill(color)
                    .frame(width: 8, height: 8)
                
                Text(label)
                    .font(.system(size: 12, weight: .medium))
                    .foregroundColor(colorScheme == .dark ? .white.opacity(0.7) : DesignSystem.Colors.gray60)
                
                Spacer()
                
                Text(String(format: "%.1f%%", value))
                    .font(.system(size: 12, weight: .bold))
                    .foregroundColor(color)
                
                Text("(\(target))")
                    .font(.system(size: 10, weight: .regular))
                    .foregroundColor(colorScheme == .dark ? .white.opacity(0.4) : DesignSystem.Colors.gray40)
            }
            
            // Progress bar
            GeometryReader { geometry in
                ZStack(alignment: .leading) {
                    RoundedRectangle(cornerRadius: 2)
                        .fill(colorScheme == .dark ? Color.white.opacity(0.1) : Color.black.opacity(0.05))
                    
                    RoundedRectangle(cornerRadius: 2)
                        .fill(color)
                        .frame(width: geometry.size.width * CGFloat(min(value, 100) / 100))
                }
            }
            .frame(height: 4)
        }
    }
    
    // MARK: - Recommendations
    
    private var recommendationsSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack {
                Image(systemName: "lightbulb.fill")
                    .font(.system(size: 14))
                    .foregroundColor(Color(red: 1.0, green: 0.80, blue: 0.0))
                
                Text("Recommendations")
                    .font(.system(size: 14, weight: .semibold))
                    .foregroundColor(colorScheme == .dark ? .white : DesignSystem.Colors.gray80)
            }
            
            ForEach(recommendations, id: \.self) { tip in
                HStack(alignment: .top, spacing: 8) {
                    Circle()
                        .fill(Color(red: 0.08, green: 0.72, blue: 0.65))
                        .frame(width: 6, height: 6)
                        .padding(.top, 6)
                    
                    Text(tip)
                        .font(.system(size: 12, weight: .regular))
                        .foregroundColor(colorScheme == .dark ? .white.opacity(0.7) : DesignSystem.Colors.gray60)
                        .lineSpacing(4)
                }
            }
        }
        .padding(16)
        .background(
            RoundedRectangle(cornerRadius: 16)
                .fill(colorScheme == .dark ? Color.white.opacity(0.05) : Color.white)
        )
    }
    
    private var recommendations: [String] {
        var tips: [String] = []
        
        if metrics.tir < 70 {
            tips.append("Your TIR is below the 70% target. Focus on reducing post-meal spikes and overnight variability.")
        }
        
        if metrics.tbr > 4 {
            tips.append("Time below range is elevated. Consider adjusting medication timing or reviewing carb intake before activities.")
        }
        
        if metrics.tar > 25 {
            tips.append("Time above range is high. Monitor carb portions and consider pre-bolusing for meals.")
        }
        
        if tips.isEmpty {
            tips.append("Great job! Your glucose control is meeting clinical targets. Keep up the consistent habits.")
        }
        
        return tips
    }
}

// MARK: - Previews

#Preview("TIR Summary - Dark") {
    ScrollView {
        TimeInRangeSummaryCard(readings: [])
            .padding(16)
    }
    .background(Color(red: 0.05, green: 0.05, blue: 0.07))
    .preferredColorScheme(.dark)
}

#Preview("TIR Summary - Light") {
    ScrollView {
        TimeInRangeSummaryCard(readings: [])
            .padding(16)
    }
    .background(Color(red: 0.96, green: 0.96, blue: 0.98))
    .preferredColorScheme(.light)
}
