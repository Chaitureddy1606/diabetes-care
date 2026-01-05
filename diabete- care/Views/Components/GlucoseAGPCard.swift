//
//  GlucoseAGPCard.swift
//  diabete- care
//
//  Ambulatory Glucose Profile (AGP) Card
//  Clinical Gold Standard Glucose Visualization
//
//  Features:
//  - 24-hour glucose profile with median line
//  - 10th-90th percentile shaded bands
//  - Target range overlay (70-180 mg/dL)
//  - Time-of-day analysis
//  - Swift Charts implementation
//  - Glassmorphic card design
//
//  Clinical Standards:
//  - AGP Report format per International Consensus
//  - 14-day data aggregation recommended
//  - Percentile bands for variability assessment
//

import SwiftUI
import Charts

// MARK: - AGP Data Point

struct AGPDataPoint: Identifiable {
    let id = UUID()
    let hour: Int
    let percentile10: Int
    let percentile25: Int
    let median: Int
    let percentile75: Int
    let percentile90: Int
}

// MARK: - Ambulatory Glucose Profile Card

struct GlucoseAGPCard: View {
    let readings: [GlucoseReading]
    
    @State private var selectedHour: Int?
    @State private var showDetailSheet: Bool = false
    @State private var animateChart: Bool = false
    
    @Environment(\.colorScheme) var colorScheme
    
    private var agpData: [AGPDataPoint] {
        calculateAGPData()
    }
    
    private var periodLabel: String {
        let days = min(14, Set(readings.map { Calendar.current.startOfDay(for: $0.timestamp) }).count)
        return "\(days) Days"
    }
    
    var body: some View {
        VStack(spacing: 0) {
            // Header
            agpHeader
            
            // AGP Chart
            agpChart
            
            // Legend
            agpLegend
            
            // Summary Stats
            summaryStats
        }
        .padding(16)
        .background(cardBackground)
        .onAppear {
            withAnimation(.easeOut(duration: 0.8)) {
                animateChart = true
            }
        }
        .sheet(isPresented: $showDetailSheet) {
            AGPDetailSheet(agpData: agpData, readings: readings)
                .presentationDetents([.medium, .large])
                .presentationDragIndicator(.visible)
        }
    }
    
    // MARK: - Header
    
    private var agpHeader: some View {
        HStack {
            VStack(alignment: .leading, spacing: DesignSystem.Spacing.labelValueSpacing) {
                Text("Glucose Profile")
                    .font(DesignSystem.Typography.cardTitle)
                    .foregroundColor(DesignSystem.Colors.textPrimary)
                
                Text("Ambulatory Glucose Profile (AGP)")
                    .font(DesignSystem.Typography.cardSubtitle)
                    .foregroundColor(DesignSystem.Colors.textSecondary)
            }
            
            Spacer()
            
            // Period badge
            Button(action: { showDetailSheet = true }) {
                HStack(spacing: DesignSystem.Spacing.xs) {
                    Image(systemName: "calendar")
                        .font(.system(size: 10))
                    
                    Text(periodLabel)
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
    
    // MARK: - AGP Chart
    
    private var agpChart: some View {
        Chart {
            // Target range background (70-180 mg/dL)
            RectangleMark(
                xStart: .value("Start", 0),
                xEnd: .value("End", 24),
                yStart: .value("Low", 70),
                yEnd: .value("High", 180)
            )
            .foregroundStyle(DesignSystem.Colors.glucoseInRange.opacity(0.08))
            
            // 10th-90th percentile band (outer)
            ForEach(agpData) { point in
                AreaMark(
                    x: .value("Hour", point.hour),
                    yStart: .value("P10", animateChart ? point.percentile10 : 120),
                    yEnd: .value("P90", animateChart ? point.percentile90 : 120)
                )
                .foregroundStyle(DesignSystem.Colors.teal.opacity(0.15))
                .interpolationMethod(.catmullRom)
            }
            
            // 25th-75th percentile band (inner)
            ForEach(agpData) { point in
                AreaMark(
                    x: .value("Hour", point.hour),
                    yStart: .value("P25", animateChart ? point.percentile25 : 120),
                    yEnd: .value("P75", animateChart ? point.percentile75 : 120)
                )
                .foregroundStyle(DesignSystem.Colors.teal.opacity(0.25))
                .interpolationMethod(.catmullRom)
            }
            
            // Median line
            ForEach(agpData) { point in
                LineMark(
                    x: .value("Hour", point.hour),
                    y: .value("Median", animateChart ? point.median : 120)
                )
                .foregroundStyle(DesignSystem.Colors.teal)
                .lineStyle(StrokeStyle(lineWidth: 3, lineCap: .round, lineJoin: .round))
                .interpolationMethod(.catmullRom)
            }
            
            // Target range lines
            RuleMark(y: .value("Upper", 180))
                .foregroundStyle(DesignSystem.Colors.glucoseHigh.opacity(0.5))
                .lineStyle(StrokeStyle(lineWidth: 1, dash: [5, 5]))
            
            RuleMark(y: .value("Lower", 70))
                .foregroundStyle(DesignSystem.Colors.glucoseLow.opacity(0.5))
                .lineStyle(StrokeStyle(lineWidth: 1, dash: [5, 5]))
        }
        .chartXScale(domain: 0...24)
        .chartYScale(domain: 40...300)
        .chartXAxis {
            AxisMarks(values: [0, 6, 12, 18, 24]) { value in
                AxisGridLine(stroke: StrokeStyle(lineWidth: 0.5, dash: [4, 4]))
                    .foregroundStyle(DesignSystem.Colors.divider)
                AxisTick()
                    .foregroundStyle(DesignSystem.Colors.textQuaternary)
                AxisValueLabel {
                    if let intValue = value.as(Int.self) {
                        Text(hourLabel(intValue))
                            .font(DesignSystem.Typography.chartLabel)
                            .foregroundColor(DesignSystem.Colors.textTertiary)
                    }
                }
            }
        }
        .chartYAxis {
            AxisMarks(values: [70, 120, 180, 250]) { value in
                AxisGridLine(stroke: StrokeStyle(lineWidth: 0.5, dash: [4, 4]))
                    .foregroundStyle(DesignSystem.Colors.divider)
                AxisTick()
                    .foregroundStyle(DesignSystem.Colors.textQuaternary)
                AxisValueLabel {
                    if let intValue = value.as(Int.self) {
                        Text("\(intValue)")
                            .font(DesignSystem.Typography.chartLabel)
                            .foregroundColor(DesignSystem.Colors.textTertiary)
                    }
                }
            }
        }
        .chartPlotStyle { plotArea in
            plotArea
                .background(colorScheme == .dark ? DesignSystem.Colors.cardInnerDark.opacity(0.5) : DesignSystem.Colors.cardInnerLight.opacity(0.5))
                .cornerRadius(DesignSystem.CornerRadius.small)
        }
        .frame(height: 180)
        .animation(.easeOut(duration: 0.8), value: animateChart)
        .padding(.bottom, 12)
    }
    
    private func hourLabel(_ hour: Int) -> String {
        switch hour {
        case 0: return "12AM"
        case 6: return "6AM"
        case 12: return "12PM"
        case 18: return "6PM"
        case 24: return "12AM"
        default: return "\(hour)"
        }
    }
    
    // MARK: - Legend
    
    private var agpLegend: some View {
        HStack(spacing: DesignSystem.Spacing.md) {
            legendItem(color: DesignSystem.Colors.teal, label: "Median")
            legendItem(color: DesignSystem.Colors.teal.opacity(0.25), label: "25th-75th %")
            legendItem(color: DesignSystem.Colors.teal.opacity(0.15), label: "10th-90th %")
        }
        .padding(.bottom, DesignSystem.Spacing.listItemSpacing)
    }
    
    private func legendItem(color: Color, label: String) -> some View {
        HStack(spacing: DesignSystem.Spacing.xs) {
            RoundedRectangle(cornerRadius: 2)
                .fill(color)
                .frame(width: 12, height: 8)
            
            Text(label)
                .font(DesignSystem.Typography.legendText)
                .foregroundColor(DesignSystem.Colors.textTertiary)
        }
    }
    
    // MARK: - Summary Stats
    
    private var summaryStats: some View {
        HStack(spacing: 0) {
            statItem(
                label: "Avg Glucose",
                value: "\(calculateAverageGlucose())",
                unit: "mg/dL",
                color: DesignSystem.Colors.teal
            )
            
            Divider()
                .frame(height: 30)
                .background(DesignSystem.Colors.divider)
            
            statItem(
                label: "GMI",
                value: String(format: "%.1f", calculateGMI()),
                unit: "%",
                color: DesignSystem.Colors.textSecondary
            )
            
            Divider()
                .frame(height: 30)
                .background(DesignSystem.Colors.divider)
            
            statItem(
                label: "CV",
                value: String(format: "%.0f", calculateCV()),
                unit: "%",
                color: calculateCV() < 36 ? DesignSystem.Colors.glucoseInRange : DesignSystem.Colors.glucoseHigh
            )
            
            Divider()
                .frame(height: 30)
                .background(DesignSystem.Colors.divider)
            
            statItem(
                label: "Readings",
                value: "\(readings.count)",
                unit: "",
                color: DesignSystem.Colors.textSecondary
            )
        }
        .padding(.vertical, 10)
        .background(
            RoundedRectangle(cornerRadius: DesignSystem.CornerRadius.badge)
                .fill(colorScheme == .dark ? DesignSystem.Colors.cardInnerDark : DesignSystem.Colors.cardInnerLight)
        )
    }
    
    private func statItem(label: String, value: String, unit: String, color: Color) -> some View {
        VStack(spacing: 2) {
            HStack(spacing: 2) {
                Text(value)
                    .font(.system(size: 14, weight: .bold, design: .rounded))
                    .foregroundColor(color)
                
                if !unit.isEmpty {
                    Text(unit)
                        .font(DesignSystem.Typography.chartLabel)
                        .foregroundColor(DesignSystem.Colors.textQuaternary)
                }
            }
            
            Text(label)
                .font(DesignSystem.Typography.chartLabel)
                .foregroundColor(DesignSystem.Colors.textTertiary)
        }
        .frame(maxWidth: .infinity)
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
    
    // MARK: - Data Calculations
    
    private func calculateAGPData() -> [AGPDataPoint] {
        var hourlyReadings: [Int: [Int]] = [:]
        
        // Group readings by hour
        for reading in readings {
            let hour = Calendar.current.component(.hour, from: reading.timestamp)
            if hourlyReadings[hour] == nil {
                hourlyReadings[hour] = []
            }
            hourlyReadings[hour]?.append(reading.value)
        }
        
        // Calculate percentiles for each hour
        return (0...23).map { hour in
            let values = hourlyReadings[hour]?.sorted() ?? generateSampleHourlyData(for: hour)
            
            let p10 = percentile(values, 0.10)
            let p25 = percentile(values, 0.25)
            let median = percentile(values, 0.50)
            let p75 = percentile(values, 0.75)
            let p90 = percentile(values, 0.90)
            
            return AGPDataPoint(
                hour: hour,
                percentile10: p10,
                percentile25: p25,
                median: median,
                percentile75: p75,
                percentile90: p90
            )
        }
    }
    
    private func percentile(_ sortedValues: [Int], _ p: Double) -> Int {
        guard !sortedValues.isEmpty else { return 120 }
        let index = Int(Double(sortedValues.count - 1) * p)
        return sortedValues[min(index, sortedValues.count - 1)]
    }
    
    private func generateSampleHourlyData(for hour: Int) -> [Int] {
        // Generate realistic glucose patterns based on time of day
        let baseGlucose: Int
        let variability: Int
        
        switch hour {
        case 0...5:   // Night
            baseGlucose = 100
            variability = 20
        case 6...8:   // Dawn phenomenon
            baseGlucose = 130
            variability = 30
        case 9...11:  // Post-breakfast
            baseGlucose = 150
            variability = 40
        case 12...14: // Post-lunch
            baseGlucose = 145
            variability = 35
        case 15...17: // Afternoon
            baseGlucose = 120
            variability = 25
        case 18...20: // Post-dinner
            baseGlucose = 155
            variability = 40
        default:      // Evening
            baseGlucose = 125
            variability = 25
        }
        
        return (0..<10).map { _ in
            baseGlucose + Int.random(in: -variability...variability)
        }.sorted()
    }
    
    private func calculateAverageGlucose() -> Int {
        guard !readings.isEmpty else { return 120 }
        return readings.reduce(0) { $0 + $1.value } / readings.count
    }
    
    private func calculateGMI() -> Double {
        // GMI = 3.31 + 0.02392 × mean glucose (mg/dL)
        let avgGlucose = Double(calculateAverageGlucose())
        return 3.31 + 0.02392 * avgGlucose
    }
    
    private func calculateCV() -> Double {
        guard readings.count > 1 else { return 30.0 }
        
        let mean = Double(calculateAverageGlucose())
        let squaredDiffs = readings.map { pow(Double($0.value) - mean, 2) }
        let variance = squaredDiffs.reduce(0, +) / Double(readings.count - 1)
        let stdDev = sqrt(variance)
        
        return (stdDev / mean) * 100
    }
}

// MARK: - AGP Detail Sheet

struct AGPDetailSheet: View {
    let agpData: [AGPDataPoint]
    let readings: [GlucoseReading]
    
    @Environment(\.colorScheme) var colorScheme
    @Environment(\.dismiss) var dismiss
    
    var body: some View {
        NavigationStack {
            ScrollView(showsIndicators: false) {
                VStack(spacing: 20) {
                    // Time Period Analysis
                    timePeriodAnalysis
                    
                    // Glucose Distribution
                    glucoseDistribution
                    
                    // Clinical Metrics
                    clinicalMetrics
                }
                .padding(16)
            }
            .background(DesignSystem.Colors.appBackground)
            .navigationTitle("AGP Analysis")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button("Done") { dismiss() }
                        .font(DesignSystem.Typography.buttonText)
                        .foregroundColor(DesignSystem.Colors.teal)
                }
            }
        }
    }
    
    // MARK: - Time Period Analysis
    
    private var timePeriodAnalysis: some View {
        VStack(alignment: .leading, spacing: DesignSystem.Spacing.listItemSpacing) {
            Text("Time Period Analysis")
                .font(DesignSystem.Typography.sectionHeader)
                .foregroundColor(DesignSystem.Colors.textPrimary)
            
            ForEach(timePeriods, id: \.name) { period in
                HStack(spacing: DesignSystem.Spacing.listItemSpacing) {
                    Image(systemName: period.icon)
                        .font(.system(size: 14))
                        .foregroundColor(period.color)
                        .frame(width: 28, height: 28)
                        .background(
                            Circle()
                                .fill(period.color.opacity(0.15))
                        )
                    
                    VStack(alignment: .leading, spacing: 2) {
                        Text(period.name)
                            .font(DesignSystem.Typography.listItemTitle)
                            .foregroundColor(DesignSystem.Colors.textPrimary)
                        
                        Text(period.timeRange)
                            .font(DesignSystem.Typography.listItemSubtitle)
                            .foregroundColor(DesignSystem.Colors.textTertiary)
                    }
                    
                    Spacer()
                    
                    VStack(alignment: .trailing, spacing: 2) {
                        Text("\(period.avgGlucose) mg/dL")
                            .font(DesignSystem.Typography.listItemTitle)
                            .fontWeight(.semibold)
                            .foregroundColor(DesignSystem.Colors.glucoseColor(for: period.avgGlucose))
                        
                        Text("Avg")
                            .font(DesignSystem.Typography.smallCaption)
                            .foregroundColor(DesignSystem.Colors.textQuaternary)
                    }
                }
                .padding(DesignSystem.Spacing.listItemSpacing)
                .background(
                    RoundedRectangle(cornerRadius: DesignSystem.CornerRadius.badge)
                        .fill(colorScheme == .dark ? DesignSystem.Colors.cardInnerDark : DesignSystem.Colors.cardLight)
                )
            }
        }
        .padding(DesignSystem.Spacing.cardPadding)
        .background(
            RoundedRectangle(cornerRadius: DesignSystem.CornerRadius.large)
                .fill(colorScheme == .dark ? DesignSystem.Colors.cardInnerDark : DesignSystem.Colors.cardLight)
        )
    }
    
    private var timePeriods: [(name: String, timeRange: String, icon: String, color: Color, avgGlucose: Int)] {
        [
            ("Night", "12AM - 6AM", "moon.stars.fill", DesignSystem.Colors.indigo, avgForHours(0...5)),
            ("Morning", "6AM - 12PM", "sunrise.fill", DesignSystem.Colors.yellow, avgForHours(6...11)),
            ("Afternoon", "12PM - 6PM", "sun.max.fill", DesignSystem.Colors.glucoseHigh, avgForHours(12...17)),
            ("Evening", "6PM - 12AM", "moon.fill", DesignSystem.Colors.purple, avgForHours(18...23))
        ]
    }
    
    private func avgForHours(_ range: ClosedRange<Int>) -> Int {
        let relevantData = agpData.filter { range.contains($0.hour) }
        guard !relevantData.isEmpty else { return 120 }
        return relevantData.reduce(0) { $0 + $1.median } / relevantData.count
    }
    
    private func glucoseColor(_ value: Int) -> Color {
        DesignSystem.Colors.glucoseColor(for: value)
    }
    
    // MARK: - Glucose Distribution
    
    private var glucoseDistribution: some View {
        VStack(alignment: .leading, spacing: DesignSystem.Spacing.listItemSpacing) {
            Text("Glucose Distribution")
                .font(DesignSystem.Typography.sectionHeader)
                .foregroundColor(DesignSystem.Colors.textPrimary)
            
            let distribution = calculateDistribution()
            
            HStack(spacing: 0) {
                distributionBar(label: "Very Low", value: distribution.veryLow, color: DesignSystem.Colors.glucoseVeryLow)
                distributionBar(label: "Low", value: distribution.low, color: DesignSystem.Colors.glucoseLow)
                distributionBar(label: "In Range", value: distribution.inRange, color: DesignSystem.Colors.glucoseInRange)
                distributionBar(label: "High", value: distribution.high, color: DesignSystem.Colors.glucoseHigh)
                distributionBar(label: "Very High", value: distribution.veryHigh, color: DesignSystem.Colors.glucoseVeryHigh)
            }
            .frame(height: 24)
            .clipShape(RoundedRectangle(cornerRadius: DesignSystem.CornerRadius.chip))
            
            // Legend
            VStack(spacing: 6) {
                distributionLegendRow(label: "Very Low (<54)", value: distribution.veryLow, target: "<1%", color: DesignSystem.Colors.glucoseVeryLow)
                distributionLegendRow(label: "Low (54-69)", value: distribution.low, target: "<4%", color: DesignSystem.Colors.glucoseLow)
                distributionLegendRow(label: "In Range (70-180)", value: distribution.inRange, target: ">70%", color: DesignSystem.Colors.glucoseInRange)
                distributionLegendRow(label: "High (181-250)", value: distribution.high, target: "<25%", color: DesignSystem.Colors.glucoseHigh)
                distributionLegendRow(label: "Very High (>250)", value: distribution.veryHigh, target: "<5%", color: DesignSystem.Colors.glucoseVeryHigh)
            }
        }
        .padding(DesignSystem.Spacing.cardPadding)
        .background(
            RoundedRectangle(cornerRadius: DesignSystem.CornerRadius.large)
                .fill(colorScheme == .dark ? DesignSystem.Colors.cardInnerDark : DesignSystem.Colors.cardLight)
        )
    }
    
    private func distributionBar(label: String, value: Double, color: Color) -> some View {
        Rectangle()
            .fill(color)
            .frame(width: max(0, CGFloat(value) / 100 * (UIScreen.main.bounds.width - 64)))
    }
    
    private func distributionLegendRow(label: String, value: Double, target: String, color: Color) -> some View {
        HStack {
            Circle()
                .fill(color)
                .frame(width: 8, height: 8)
            
            Text(label)
                .font(DesignSystem.Typography.badgeText)
                .foregroundColor(DesignSystem.Colors.textSecondary)
            
            Spacer()
            
            Text(String(format: "%.0f%%", value))
                .font(DesignSystem.Typography.badgeText)
                .fontWeight(.semibold)
                .foregroundColor(DesignSystem.Colors.textPrimary)
            
            Text("Target: \(target)")
                .font(DesignSystem.Typography.smallCaption)
                .foregroundColor(DesignSystem.Colors.textQuaternary)
        }
    }
    
    private func calculateDistribution() -> (veryLow: Double, low: Double, inRange: Double, high: Double, veryHigh: Double) {
        guard !readings.isEmpty else {
            return (1, 3, 72, 20, 4) // Sample data
        }
        
        let total = Double(readings.count)
        let veryLow = Double(readings.filter { $0.value < 54 }.count) / total * 100
        let low = Double(readings.filter { $0.value >= 54 && $0.value < 70 }.count) / total * 100
        let inRange = Double(readings.filter { $0.value >= 70 && $0.value <= 180 }.count) / total * 100
        let high = Double(readings.filter { $0.value > 180 && $0.value <= 250 }.count) / total * 100
        let veryHigh = Double(readings.filter { $0.value > 250 }.count) / total * 100
        
        return (veryLow, low, inRange, high, veryHigh)
    }
    
    // MARK: - Clinical Metrics
    
    private var clinicalMetrics: some View {
        VStack(alignment: .leading, spacing: DesignSystem.Spacing.listItemSpacing) {
            Text("Clinical Metrics")
                .font(DesignSystem.Typography.sectionHeader)
                .foregroundColor(DesignSystem.Colors.textPrimary)
            
            LazyVGrid(columns: [GridItem(.flexible()), GridItem(.flexible())], spacing: DesignSystem.Spacing.listItemSpacing) {
                metricCard(title: "Average Glucose", value: "\(avgGlucose)", unit: "mg/dL", icon: "chart.line.uptrend.xyaxis")
                metricCard(title: "GMI (Est. A1C)", value: String(format: "%.1f", gmi), unit: "%", icon: "percent")
                metricCard(title: "CV (Variability)", value: String(format: "%.0f", cv), unit: "%", icon: "waveform.path.ecg")
                metricCard(title: "Std Deviation", value: String(format: "%.0f", stdDev), unit: "mg/dL", icon: "chart.bar.xaxis")
            }
        }
        .padding(DesignSystem.Spacing.cardPadding)
        .background(
            RoundedRectangle(cornerRadius: DesignSystem.CornerRadius.large)
                .fill(colorScheme == .dark ? DesignSystem.Colors.cardInnerDark : DesignSystem.Colors.cardLight)
        )
    }
    
    private func metricCard(title: String, value: String, unit: String, icon: String) -> some View {
        VStack(alignment: .leading, spacing: DesignSystem.Spacing.sm) {
            HStack {
                Image(systemName: icon)
                    .font(.system(size: 12))
                    .foregroundColor(DesignSystem.Colors.teal)
                
                Text(title)
                    .font(DesignSystem.Typography.badgeText)
                    .foregroundColor(DesignSystem.Colors.textTertiary)
            }
            
            HStack(alignment: .lastTextBaseline, spacing: 2) {
                Text(value)
                    .font(.system(size: 20, weight: .bold, design: .rounded))
                    .foregroundColor(DesignSystem.Colors.textPrimary)
                
                Text(unit)
                    .font(DesignSystem.Typography.badgeText)
                    .foregroundColor(DesignSystem.Colors.textTertiary)
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(DesignSystem.Spacing.listItemSpacing)
        .background(
            RoundedRectangle(cornerRadius: DesignSystem.CornerRadius.badge)
                .fill(colorScheme == .dark ? DesignSystem.Colors.cardInnerDark : DesignSystem.Colors.cardInnerLight)
        )
    }
    
    private var avgGlucose: Int {
        guard !readings.isEmpty else { return 128 }
        return readings.reduce(0) { $0 + $1.value } / readings.count
    }
    
    private var gmi: Double {
        3.31 + 0.02392 * Double(avgGlucose)
    }
    
    private var cv: Double {
        guard readings.count > 1 else { return 32.0 }
        let mean = Double(avgGlucose)
        let squaredDiffs = readings.map { pow(Double($0.value) - mean, 2) }
        let variance = squaredDiffs.reduce(0, +) / Double(readings.count - 1)
        return (sqrt(variance) / mean) * 100
    }
    
    private var stdDev: Double {
        guard readings.count > 1 else { return 38.0 }
        let mean = Double(avgGlucose)
        let squaredDiffs = readings.map { pow(Double($0.value) - mean, 2) }
        let variance = squaredDiffs.reduce(0, +) / Double(readings.count - 1)
        return sqrt(variance)
    }
}

// MARK: - Previews

#Preview("AGP Card - Dark") {
    ScrollView {
        GlucoseAGPCard(readings: [])
            .padding(DesignSystem.Spacing.cardPadding)
    }
    .background(DesignSystem.Colors.appBackground)
    .preferredColorScheme(.dark)
}

#Preview("AGP Card - Light") {
    ScrollView {
        GlucoseAGPCard(readings: [])
            .padding(DesignSystem.Spacing.cardPadding)
    }
    .background(DesignSystem.Colors.appBackground)
    .preferredColorScheme(.light)
}
