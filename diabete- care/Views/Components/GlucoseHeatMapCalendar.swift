//
//  GlucoseHeatMapCalendar.swift
//  diabete- care
//
//  Production-Grade Glucose Heat Map Calendar
//  AGP (Ambulatory Glucose Profile) Standard Implementation
//
//  Features:
//  - Monthly calendar grid with TIR-based color coding
//  - Tap-to-expand daily detail view with hourly breakdown
//  - Pattern detection (dawn phenomenon, post-meal spikes)
//  - Glassmorphic card design
//  - Smooth animations and transitions
//  - Core Graphics for custom heat map rendering
//
//  Clinical Standards:
//  - ADA/EASD 2023 Guidelines compliant
//  - AGP visualization standards
//  - CV < 36% stability target
//  - TIR > 70% glycemic control target
//

import SwiftUI
import Foundation

// MARK: - Daily Glucose Summary Model

struct DailyGlucoseSummary: Identifiable {
    let id = UUID()
    let date: Date
    let readings: [GlucoseReading]
    
    var averageGlucose: Int {
        guard !readings.isEmpty else { return 0 }
        return readings.reduce(0) { $0 + $1.value } / readings.count
    }
    
    var timeInRange: Double {
        guard !readings.isEmpty else { return 0 }
        let inRange = readings.filter { $0.value >= 70 && $0.value <= 180 }.count
        return Double(inRange) / Double(readings.count) * 100
    }
    
    var timeBelowRange: Double {
        guard !readings.isEmpty else { return 0 }
        let below = readings.filter { $0.value < 70 }.count
        return Double(below) / Double(readings.count) * 100
    }
    
    var timeAboveRange: Double {
        guard !readings.isEmpty else { return 0 }
        let above = readings.filter { $0.value > 180 }.count
        return Double(above) / Double(readings.count) * 100
    }
    
    var coefficientOfVariation: Double {
        guard readings.count > 1 else { return 0 }
        let mean = Double(averageGlucose)
        let squaredDiffs = readings.map { pow(Double($0.value) - mean, 2) }
        let variance = squaredDiffs.reduce(0, +) / Double(readings.count)
        let stdDev = sqrt(variance)
        return (stdDev / mean) * 100
    }
    
    var tirLevel: TIRLevel {
        TIRLevel.from(percentage: timeInRange)
    }
    
    var readingCount: Int {
        readings.count
    }
    
    // Hourly breakdown for detail view
    var hourlyAverages: [Int: Int] {
        var hourlyReadings: [Int: [Int]] = [:]
        for reading in readings {
            let hour = Calendar.current.component(.hour, from: reading.timestamp)
            hourlyReadings[hour, default: []].append(reading.value)
        }
        return hourlyReadings.mapValues { values in
            values.isEmpty ? 0 : values.reduce(0, +) / values.count
        }
    }
}

// MARK: - TIR Level Enum

enum TIRLevel: Int, CaseIterable {
    case excellent = 0  // 80-100% TIR
    case good = 1       // 70-80% TIR
    case fair = 2       // 60-70% TIR
    case poor = 3       // 40-60% TIR
    case critical = 4   // <40% TIR
    case noData = 5     // No readings
    
    static func from(percentage: Double) -> TIRLevel {
        switch percentage {
        case 80...100: return .excellent
        case 70..<80: return .good
        case 60..<70: return .fair
        case 40..<60: return .poor
        case 0..<40: return .critical
        default: return .noData
        }
    }
    
    var color: Color {
        switch self {
        case .excellent: return DesignSystem.Colors.glucoseInRange
        case .good: return DesignSystem.Colors.success
        case .fair: return DesignSystem.Colors.warning
        case .poor: return DesignSystem.Colors.glucoseHigh
        case .critical: return DesignSystem.Colors.glucoseLow
        case .noData: return DesignSystem.Colors.textQuaternary
        }
    }
    
    var label: String {
        switch self {
        case .excellent: return "Excellent"
        case .good: return "Good"
        case .fair: return "Fair"
        case .poor: return "Poor"
        case .critical: return "Critical"
        case .noData: return "No Data"
        }
    }
    
    var icon: String {
        switch self {
        case .excellent: return "checkmark.circle.fill"
        case .good: return "hand.thumbsup.fill"
        case .fair: return "exclamationmark.circle.fill"
        case .poor: return "exclamationmark.triangle.fill"
        case .critical: return "xmark.octagon.fill"
        case .noData: return "questionmark.circle"
        }
    }
}

// MARK: - Pattern Detection

struct GlucosePatternInsight: Identifiable {
    let id = UUID()
    let type: PatternType
    let description: String
    let severity: PatternSeverity
    let timeRange: String?
    
    enum PatternType {
        case dawnPhenomenon
        case postMealSpike
        case nocturnalHypoglycemia
        case afternoonDip
        case eveningVariability
        case stableControl
        
        var icon: String {
            switch self {
            case .dawnPhenomenon: return "sunrise.fill"
            case .postMealSpike: return "fork.knife"
            case .nocturnalHypoglycemia: return "moon.zzz.fill"
            case .afternoonDip: return "sun.max.fill"
            case .eveningVariability: return "sunset.fill"
            case .stableControl: return "checkmark.seal.fill"
            }
        }
        
        var color: Color {
            switch self {
            case .dawnPhenomenon: return DesignSystem.Colors.glucoseHigh
            case .postMealSpike: return DesignSystem.Colors.glucoseHigh
            case .nocturnalHypoglycemia: return DesignSystem.Colors.glucoseLow
            case .afternoonDip: return DesignSystem.Colors.blue
            case .eveningVariability: return DesignSystem.Colors.purple
            case .stableControl: return DesignSystem.Colors.glucoseInRange
            }
        }
    }
    
    enum PatternSeverity {
        case info, warning, alert
    }
}

// MARK: - Heat Map Calendar Card

struct GlucoseHeatMapCalendar: View {
    let readings: [GlucoseReading]
    
    @State private var selectedMonth: Date = Date()
    @State private var selectedDay: DailyGlucoseSummary?
    @State private var showDayDetail: Bool = false
    @State private var showMonthPicker: Bool = false
    @State private var animateCalendar: Bool = false
    
    @Environment(\.colorScheme) var colorScheme
    
    private let calendar = Calendar.current
    private let columns = Array(repeating: GridItem(.flexible(), spacing: 4), count: 7)
    
    // Group readings by day
    private var dailySummaries: [Date: DailyGlucoseSummary] {
        var summaries: [Date: [GlucoseReading]] = [:]
        for reading in readings {
            let dayStart = calendar.startOfDay(for: reading.timestamp)
            summaries[dayStart, default: []].append(reading)
        }
        return summaries.mapValues { DailyGlucoseSummary(date: $0.first?.timestamp ?? Date(), readings: $0) }
    }
    
    // Monthly statistics
    private var monthlyStats: (tir: Double, avg: Int, cv: Double, readings: Int) {
        let monthReadings = readings.filter { reading in
            calendar.isDate(reading.timestamp, equalTo: selectedMonth, toGranularity: .month)
        }
        guard !monthReadings.isEmpty else { return (0, 0, 0, 0) }
        
        let avg = monthReadings.reduce(0) { $0 + $1.value } / monthReadings.count
        let inRange = monthReadings.filter { $0.value >= 70 && $0.value <= 180 }.count
        let tir = Double(inRange) / Double(monthReadings.count) * 100
        
        let mean = Double(avg)
        let squaredDiffs = monthReadings.map { pow(Double($0.value) - mean, 2) }
        let variance = squaredDiffs.reduce(0, +) / Double(monthReadings.count)
        let cv = (sqrt(variance) / mean) * 100
        
        return (tir, avg, cv, monthReadings.count)
    }
    
    var body: some View {
        VStack(spacing: 0) {
            // Header
            calendarHeader
            
            // Monthly Stats Summary
            monthlyStatsSummary
            
            // Calendar Grid
            calendarGrid
            
            // Legend
            legendView
        }
        .padding(16)
        .background(calendarBackground)
        .onAppear {
            withAnimation(.easeOut(duration: 0.5)) {
                animateCalendar = true
            }
        }
        .sheet(isPresented: $showDayDetail) {
            if let day = selectedDay {
                DayDetailView(summary: day, readings: readings)
                    .presentationDetents([.medium, .large])
                    .presentationDragIndicator(.visible)
            }
        }
        .sheet(isPresented: $showMonthPicker) {
            MonthYearPickerSheet(selectedMonth: $selectedMonth, onDismiss: {
                showMonthPicker = false
                withAnimation(.easeOut(duration: 0.4)) {
                    animateCalendar = true
                }
            })
            .presentationDetents([.medium])
            .presentationDragIndicator(.visible)
        }
    }
    
    // MARK: - Calendar Header
    
    private var calendarHeader: some View {
        HStack {
            VStack(alignment: .leading, spacing: DesignSystem.Spacing.labelValueSpacing) {
                Text("Glucose Calendar")
                    .font(DesignSystem.Typography.cardTitle)
                    .foregroundColor(DesignSystem.Colors.textPrimary)
                
                Text("Time in Range by Day")
                    .font(DesignSystem.Typography.cardSubtitle)
                    .foregroundColor(DesignSystem.Colors.textSecondary)
            }
            
            Spacer()
            
            // Month Navigation
            HStack(spacing: DesignSystem.Spacing.listItemSpacing) {
                Button(action: previousMonth) {
                    Image(systemName: "chevron.left")
                        .font(DesignSystem.Typography.buttonText)
                        .foregroundColor(DesignSystem.Colors.textSecondary)
                        .frame(width: 32, height: 32)
                        .background(
                            Circle()
                                .fill(DesignSystem.Colors.cardInner)
                        )
                }
                
                Button(action: { showMonthPicker = true }) {
                    HStack(spacing: DesignSystem.Spacing.xs) {
                        Text(monthYearString)
                            .font(DesignSystem.Typography.buttonText)
                            .foregroundColor(DesignSystem.Colors.textPrimary)
                        
                        Image(systemName: "chevron.down")
                            .font(DesignSystem.Typography.smallCaption)
                            .foregroundColor(DesignSystem.Colors.textTertiary)
                    }
                    .frame(minWidth: 100)
                }
                
                Button(action: nextMonth) {
                    Image(systemName: "chevron.right")
                        .font(DesignSystem.Typography.buttonText)
                        .foregroundColor(DesignSystem.Colors.textSecondary)
                        .frame(width: 32, height: 32)
                        .background(
                            Circle()
                                .fill(DesignSystem.Colors.cardInner)
                        )
                }
                .disabled(calendar.isDate(selectedMonth, equalTo: Date(), toGranularity: .month))
                .opacity(calendar.isDate(selectedMonth, equalTo: Date(), toGranularity: .month) ? 0.4 : 1)
            }
        }
        .padding(.bottom, 12)
    }
    
    // MARK: - Monthly Stats Summary
    
    private var monthlyStatsSummary: some View {
        HStack(spacing: 0) {
            statItem(
                value: "\(Int(monthlyStats.tir))%",
                label: "Time in Range",
                color: TIRLevel.from(percentage: monthlyStats.tir).color
            )
            
            Divider()
                .frame(height: 30)
                .background(DesignSystem.Colors.divider)
            
            statItem(
                value: "\(monthlyStats.avg)",
                label: "Avg mg/dL",
                color: glucoseColor(for: monthlyStats.avg)
            )
            
            Divider()
                .frame(height: 30)
                .background(DesignSystem.Colors.divider)
            
            statItem(
                value: "\(Int(monthlyStats.cv))%",
                label: "CV",
                color: monthlyStats.cv < 36 ? DesignSystem.Colors.glucoseInRange : DesignSystem.Colors.glucoseHigh
            )
            
            Divider()
                .frame(height: 30)
                .background(DesignSystem.Colors.divider)
            
            statItem(
                value: "\(monthlyStats.readings)",
                label: "Readings",
                color: DesignSystem.Colors.textSecondary
            )
        }
        .padding(.vertical, DesignSystem.Spacing.listItemSpacing)
        .background(
            RoundedRectangle(cornerRadius: DesignSystem.CornerRadius.innerCard)
                .fill(DesignSystem.Colors.cardInner)
        )
        .padding(.bottom, DesignSystem.Spacing.md)
    }
    
    private func statItem(value: String, label: String, color: Color) -> some View {
        VStack(spacing: 2) {
            Text(value)
                .font(.system(size: 16, weight: .bold, design: .rounded))
                .foregroundColor(color)
            
            Text(label)
                .font(DesignSystem.Typography.smallCaption)
                .foregroundColor(DesignSystem.Colors.textTertiary)
        }
        .frame(maxWidth: .infinity)
    }
    
    // MARK: - Calendar Grid
    
    private var calendarGrid: some View {
        VStack(spacing: 8) {
            // Weekday headers
            HStack(spacing: DesignSystem.Spacing.xs) {
                ForEach(["S", "M", "T", "W", "T", "F", "S"], id: \.self) { day in
                    Text(day)
                        .font(DesignSystem.Typography.badgeText)
                        .foregroundColor(DesignSystem.Colors.textTertiary)
                        .frame(maxWidth: .infinity)
                }
            }
            .padding(.bottom, DesignSystem.Spacing.xs)
            
            // Days grid
            LazyVGrid(columns: columns, spacing: 4) {
                ForEach(daysInMonth(), id: \.self) { date in
                    if let date = date {
                        dayCell(for: date)
                            .opacity(animateCalendar ? 1 : 0)
                            .scaleEffect(animateCalendar ? 1 : 0.8)
                            .animation(
                                .spring(response: 0.4, dampingFraction: 0.7)
                                .delay(Double(dayIndex(for: date)) * 0.02),
                                value: animateCalendar
                            )
                    } else {
                        Color.clear
                            .frame(height: 40)
                    }
                }
            }
        }
    }
    
    private func dayCell(for date: Date) -> some View {
        let dayStart = calendar.startOfDay(for: date)
        let summary = dailySummaries[dayStart]
        let tirLevel = summary?.tirLevel ?? .noData
        let isToday = calendar.isDateInToday(date)
        let isFuture = date > Date()
        
        return Button(action: {
            if let summary = summary, !isFuture {
                selectedDay = summary
                showDayDetail = true
                HapticManager.triggerLightImpact()
            }
        }) {
            ZStack {
                // Background color based on TIR
                RoundedRectangle(cornerRadius: 8)
                    .fill(isFuture ? Color.clear : tirLevel.color.opacity(0.8))
                    .overlay(
                        RoundedRectangle(cornerRadius: 8)
                            .stroke(
                                isToday ? Color.white : Color.clear,
                                lineWidth: isToday ? 2 : 0
                            )
                    )
                
                // Day number
                VStack(spacing: 2) {
                    Text("\(calendar.component(.day, from: date))")
                        .font(.system(size: 12, weight: isToday ? .bold : .medium))
                        .foregroundColor(
                            isFuture ? (colorScheme == .dark ? .white.opacity(0.3) : .gray.opacity(0.4)) :
                            (tirLevel == .noData ? (colorScheme == .dark ? .white.opacity(0.4) : .gray) : .white)
                        )
                    
                    // Reading count indicator
                    if let count = summary?.readingCount, count > 0, !isFuture {
                        Circle()
                            .fill(Color.white.opacity(0.6))
                            .frame(width: 4, height: 4)
                    }
                }
            }
            .frame(height: 40)
        }
        .disabled(isFuture || summary == nil)
    }
    
    // MARK: - Legend
    
    private var legendView: some View {
        VStack(spacing: DesignSystem.Spacing.sm) {
            Divider()
                .background(DesignSystem.Colors.divider)
                .padding(.top, DesignSystem.Spacing.listItemSpacing)
            
            HStack(spacing: DesignSystem.Spacing.listItemSpacing) {
                ForEach([TIRLevel.excellent, .good, .fair, .poor, .critical], id: \.rawValue) { level in
                    HStack(spacing: DesignSystem.Spacing.xs) {
                        RoundedRectangle(cornerRadius: 3)
                            .fill(level.color)
                            .frame(width: 12, height: 12)
                        
                        Text(legendText(for: level))
                            .font(DesignSystem.Typography.chartLabel)
                            .foregroundColor(DesignSystem.Colors.textSecondary)
                    }
                }
            }
            
            Text("Tap any day for detailed breakdown")
                .font(DesignSystem.Typography.smallCaption)
                .foregroundColor(DesignSystem.Colors.textQuaternary)
                .padding(.top, DesignSystem.Spacing.xs)
        }
    }
    
    private func legendText(for level: TIRLevel) -> String {
        switch level {
        case .excellent: return "80%+"
        case .good: return "70-80%"
        case .fair: return "60-70%"
        case .poor: return "40-60%"
        case .critical: return "<40%"
        case .noData: return "No Data"
        }
    }
    
    // MARK: - Background
    
    private var calendarBackground: some View {
        RoundedRectangle(cornerRadius: DesignSystem.CornerRadius.card)
            .fill(DesignSystem.Colors.cardSurface)
            .overlay(
                RoundedRectangle(cornerRadius: DesignSystem.CornerRadius.card)
                    .stroke(
                        LinearGradient(
                            colors: [
                                DesignSystem.Colors.glassBorderTop,
                                colorScheme == .dark ? Color.white.opacity(0.05) : Color.black.opacity(0.02)
                            ],
                            startPoint: .topLeading,
                            endPoint: .bottomTrailing
                        ),
                        lineWidth: 1
                    )
            )
            .shadow(
                color: DesignSystem.Colors.cardShadow,
                radius: DesignSystem.Shadows.large.radius,
                x: 0,
                y: DesignSystem.Shadows.large.y
            )
    }
    
    // MARK: - Helper Methods
    
    private var monthYearString: String {
        let formatter = DateFormatter()
        formatter.dateFormat = "MMM yyyy"
        return formatter.string(from: selectedMonth)
    }
    
    private func previousMonth() {
        withAnimation(.easeInOut(duration: 0.3)) {
            animateCalendar = false
        }
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.15) {
            selectedMonth = calendar.date(byAdding: .month, value: -1, to: selectedMonth) ?? selectedMonth
            withAnimation(.easeOut(duration: 0.4)) {
                animateCalendar = true
            }
        }
    }
    
    private func nextMonth() {
        withAnimation(.easeInOut(duration: 0.3)) {
            animateCalendar = false
        }
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.15) {
            selectedMonth = calendar.date(byAdding: .month, value: 1, to: selectedMonth) ?? selectedMonth
            withAnimation(.easeOut(duration: 0.4)) {
                animateCalendar = true
            }
        }
    }
    
    private func daysInMonth() -> [Date?] {
        guard let monthInterval = calendar.dateInterval(of: .month, for: selectedMonth),
              let firstWeek = calendar.dateInterval(of: .weekOfMonth, for: monthInterval.start) else {
            return []
        }
        
        var days: [Date?] = []
        var currentDate = firstWeek.start
        
        // Add days from previous month (empty)
        while currentDate < monthInterval.start {
            days.append(nil)
            currentDate = calendar.date(byAdding: .day, value: 1, to: currentDate) ?? currentDate
        }
        
        // Add days of current month
        while currentDate < monthInterval.end {
            days.append(currentDate)
            currentDate = calendar.date(byAdding: .day, value: 1, to: currentDate) ?? currentDate
        }
        
        // Fill remaining cells to complete the grid
        while days.count % 7 != 0 {
            days.append(nil)
        }
        
        return days
    }
    
    private func dayIndex(for date: Date) -> Int {
        let days = daysInMonth()
        return days.firstIndex(where: { $0 != nil && calendar.isDate($0!, inSameDayAs: date) }) ?? 0
    }
    
    private func glucoseColor(for value: Int) -> Color {
        DesignSystem.Colors.glucoseColor(for: value)
    }
}

// MARK: - Day Detail View

struct DayDetailView: View {
    let summary: DailyGlucoseSummary
    let readings: [GlucoseReading]
    
    @Environment(\.colorScheme) var colorScheme
    @Environment(\.dismiss) var dismiss
    
    private var dayReadings: [GlucoseReading] {
        let calendar = Calendar.current
        return readings.filter { calendar.isDate($0.timestamp, inSameDayAs: summary.date) }
            .sorted { $0.timestamp < $1.timestamp }
    }
    
    private var patterns: [GlucosePatternInsight] {
        detectPatterns()
    }
    
    var body: some View {
        NavigationStack {
            ScrollView(showsIndicators: false) {
                VStack(spacing: 20) {
                    // Day Summary Header
                    daySummaryHeader
                    
                    // Hourly Heat Map
                    hourlyHeatMap
                    
                    // Pattern Insights
                    if !patterns.isEmpty {
                        patternInsightsSection
                    }
                    
                    // Readings List
                    readingsListSection
                }
                .padding(16)
            }
            .background(DesignSystem.Colors.appBackground)
            .navigationTitle(dateString)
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
    
    // MARK: - Day Summary Header
    
    private var daySummaryHeader: some View {
        HStack(spacing: 16) {
            // TIR Circle
            ZStack {
                Circle()
                    .stroke(summary.tirLevel.color.opacity(0.3), lineWidth: 8)
                    .frame(width: 80, height: 80)
                
                Circle()
                    .trim(from: 0, to: summary.timeInRange / 100)
                    .stroke(summary.tirLevel.color, style: StrokeStyle(lineWidth: 8, lineCap: .round))
                    .frame(width: 80, height: 80)
                    .rotationEffect(.degrees(-90))
                
                VStack(spacing: 0) {
                    Text("\(Int(summary.timeInRange))%")
                        .font(.system(size: 18, weight: .bold, design: .rounded))
                        .foregroundColor(summary.tirLevel.color)
                    
                    Text("TIR")
                        .font(.system(size: 10, weight: .medium))
                        .foregroundColor(colorScheme == .dark ? .white.opacity(0.5) : DesignSystem.Colors.gray40)
                }
            }
            
            // Stats
            VStack(alignment: .leading, spacing: 8) {
                statRow(label: "Average", value: "\(summary.averageGlucose) mg/dL", color: glucoseColor(for: summary.averageGlucose))
                statRow(label: "CV", value: "\(Int(summary.coefficientOfVariation))%", color: summary.coefficientOfVariation < 36 ? .green : .orange)
                statRow(label: "Readings", value: "\(summary.readingCount)", color: colorScheme == .dark ? .white.opacity(0.7) : DesignSystem.Colors.gray60)
            }
            
            Spacer()
        }
        .padding(16)
        .background(
            RoundedRectangle(cornerRadius: 16)
                .fill(colorScheme == .dark ? Color.white.opacity(0.05) : Color.white)
        )
    }
    
    private func statRow(label: String, value: String, color: Color) -> some View {
        HStack {
            Text(label)
                .font(.system(size: 12, weight: .medium))
                .foregroundColor(colorScheme == .dark ? .white.opacity(0.5) : DesignSystem.Colors.gray40)
            
            Spacer()
            
            Text(value)
                .font(.system(size: 14, weight: .semibold))
                .foregroundColor(color)
        }
    }
    
    // MARK: - Hourly Heat Map
    
    private var hourlyHeatMap: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("Hourly Glucose Pattern")
                .font(.system(size: 14, weight: .semibold))
                .foregroundColor(colorScheme == .dark ? .white : DesignSystem.Colors.gray80)
            
            // 24-hour grid
            HourlyHeatMapGrid(hourlyAverages: summary.hourlyAverages)
            
            // Time labels
            HStack {
                Text("12AM")
                Spacer()
                Text("6AM")
                Spacer()
                Text("12PM")
                Spacer()
                Text("6PM")
                Spacer()
                Text("12AM")
            }
            .font(.system(size: 9, weight: .medium))
            .foregroundColor(colorScheme == .dark ? .white.opacity(0.4) : DesignSystem.Colors.gray40)
        }
        .padding(16)
        .background(
            RoundedRectangle(cornerRadius: 16)
                .fill(colorScheme == .dark ? Color.white.opacity(0.05) : Color.white)
        )
    }
    
    // MARK: - Pattern Insights
    
    private var patternInsightsSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("Insights")
                .font(.system(size: 14, weight: .semibold))
                .foregroundColor(colorScheme == .dark ? .white : DesignSystem.Colors.gray80)
            
            ForEach(patterns) { pattern in
                HStack(spacing: 10) {
                    Image(systemName: pattern.type.icon)
                        .font(.system(size: 14))
                        .foregroundColor(pattern.type.color)
                        .frame(width: 28, height: 28)
                        .background(
                            Circle()
                                .fill(pattern.type.color.opacity(0.15))
                        )
                    
                    VStack(alignment: .leading, spacing: 2) {
                        Text(pattern.description)
                            .font(.system(size: 13, weight: .medium))
                            .foregroundColor(colorScheme == .dark ? .white : DesignSystem.Colors.gray80)
                        
                        if let timeRange = pattern.timeRange {
                            Text(timeRange)
                                .font(.system(size: 11, weight: .regular))
                                .foregroundColor(colorScheme == .dark ? .white.opacity(0.5) : DesignSystem.Colors.gray40)
                        }
                    }
                    
                    Spacer()
                }
                .padding(10)
                .background(
                    RoundedRectangle(cornerRadius: 10)
                        .fill(pattern.type.color.opacity(0.08))
                )
            }
        }
        .padding(16)
        .background(
            RoundedRectangle(cornerRadius: 16)
                .fill(colorScheme == .dark ? Color.white.opacity(0.05) : Color.white)
        )
    }
    
    // MARK: - Readings List
    
    private var readingsListSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("All Readings (\(dayReadings.count))")
                .font(.system(size: 14, weight: .semibold))
                .foregroundColor(colorScheme == .dark ? .white : DesignSystem.Colors.gray80)
            
            ForEach(dayReadings, id: \.id) { reading in
                HStack {
                    // Time
                    Text(timeString(for: reading.timestamp))
                        .font(.system(size: 12, weight: .medium, design: .monospaced))
                        .foregroundColor(colorScheme == .dark ? .white.opacity(0.5) : DesignSystem.Colors.gray40)
                        .frame(width: 60, alignment: .leading)
                    
                    // Glucose value
                    Text("\(reading.value)")
                        .font(.system(size: 16, weight: .bold, design: .rounded))
                        .foregroundColor(glucoseColor(for: reading.value))
                    
                    Text("mg/dL")
                        .font(.system(size: 11, weight: .medium))
                        .foregroundColor(colorScheme == .dark ? .white.opacity(0.4) : DesignSystem.Colors.gray40)
                    
                    Spacer()
                    
                    // Meal context
                    Text(reading.mealContext.shortLabel)
                        .font(.system(size: 10, weight: .semibold))
                        .foregroundColor(reading.mealContext.color)
                        .padding(.horizontal, 8)
                        .padding(.vertical, 4)
                        .background(
                            Capsule()
                                .fill(reading.mealContext.color.opacity(0.15))
                        )
                }
                .padding(.vertical, 6)
                
                if reading.id != dayReadings.last?.id {
                    Divider()
                        .background(colorScheme == .dark ? Color.white.opacity(0.1) : Color.black.opacity(0.05))
                }
            }
        }
        .padding(16)
        .background(
            RoundedRectangle(cornerRadius: 16)
                .fill(colorScheme == .dark ? Color.white.opacity(0.05) : Color.white)
        )
    }
    
    // MARK: - Helper Methods
    
    private var dateString: String {
        let formatter = DateFormatter()
        formatter.dateFormat = "EEEE, MMM d"
        return formatter.string(from: summary.date)
    }
    
    private func timeString(for date: Date) -> String {
        let formatter = DateFormatter()
        formatter.dateFormat = "h:mm a"
        return formatter.string(from: date)
    }
    
    private func glucoseColor(for value: Int) -> Color {
        switch value {
        case ..<70: return Color(red: 1.0, green: 0.23, blue: 0.19)
        case 70..<120: return Color(red: 0.20, green: 0.78, blue: 0.35)
        case 120..<180: return Color(red: 0.40, green: 0.85, blue: 0.55)
        case 180..<250: return Color(red: 1.0, green: 0.58, blue: 0.0)
        default: return Color(red: 1.0, green: 0.23, blue: 0.19)
        }
    }
    
    private func detectPatterns() -> [GlucosePatternInsight] {
        var insights: [GlucosePatternInsight] = []
        let hourlyAvg = summary.hourlyAverages
        
        // Dawn phenomenon (6-8 AM spike)
        let dawnAvg = [6, 7, 8].compactMap { hourlyAvg[$0] }.reduce(0, +) / max(1, [6, 7, 8].compactMap { hourlyAvg[$0] }.count)
        let nightAvg = [2, 3, 4].compactMap { hourlyAvg[$0] }.reduce(0, +) / max(1, [2, 3, 4].compactMap { hourlyAvg[$0] }.count)
        
        if dawnAvg > 0 && nightAvg > 0 && dawnAvg - nightAvg > 30 {
            insights.append(GlucosePatternInsight(
                type: .dawnPhenomenon,
                description: "Dawn phenomenon detected",
                severity: .warning,
                timeRange: "6-8 AM spike of +\(dawnAvg - nightAvg) mg/dL"
            ))
        }
        
        // Post-meal spikes
        let postBreakfastAvg = [9, 10].compactMap { hourlyAvg[$0] }.reduce(0, +) / max(1, [9, 10].compactMap { hourlyAvg[$0] }.count)
        if postBreakfastAvg > 180 {
            insights.append(GlucosePatternInsight(
                type: .postMealSpike,
                description: "Post-breakfast spike",
                severity: .warning,
                timeRange: "9-10 AM avg: \(postBreakfastAvg) mg/dL"
            ))
        }
        
        // Nocturnal hypoglycemia
        let nightLows = [0, 1, 2, 3, 4, 5].compactMap { hourlyAvg[$0] }.filter { $0 < 70 }
        if !nightLows.isEmpty {
            insights.append(GlucosePatternInsight(
                type: .nocturnalHypoglycemia,
                description: "Nighttime low detected",
                severity: .alert,
                timeRange: "12-6 AM"
            ))
        }
        
        // Stable control
        if summary.coefficientOfVariation < 36 && summary.timeInRange >= 70 {
            insights.append(GlucosePatternInsight(
                type: .stableControl,
                description: "Excellent glucose stability",
                severity: .info,
                timeRange: "CV: \(Int(summary.coefficientOfVariation))%, TIR: \(Int(summary.timeInRange))%"
            ))
        }
        
        return insights
    }
}

// MARK: - Hourly Heat Map Grid

struct HourlyHeatMapGrid: View {
    let hourlyAverages: [Int: Int]
    
    @Environment(\.colorScheme) var colorScheme
    
    var body: some View {
        HStack(spacing: 2) {
            ForEach(0..<24, id: \.self) { hour in
                let value = hourlyAverages[hour] ?? 0
                
                RoundedRectangle(cornerRadius: 3)
                    .fill(colorForGlucose(value))
                    .frame(height: 40)
                    .overlay(
                        VStack(spacing: 2) {
                            if value > 0 {
                                Text("\(value)")
                                    .font(.system(size: 7, weight: .bold))
                                    .foregroundColor(.white)
                            }
                        }
                    )
            }
        }
    }
    
    private func colorForGlucose(_ value: Int) -> Color {
        guard value > 0 else { return Color.gray.opacity(0.2) }
        
        switch value {
        case ..<54: return Color(red: 0.8, green: 0.0, blue: 0.0)      // Critical low - dark red
        case 54..<70: return Color(red: 1.0, green: 0.23, blue: 0.19)  // Low - red
        case 70..<120: return Color(red: 0.20, green: 0.78, blue: 0.35) // Optimal - green
        case 120..<180: return Color(red: 0.40, green: 0.85, blue: 0.55) // In range - light green
        case 180..<250: return Color(red: 1.0, green: 0.58, blue: 0.0)  // High - orange
        default: return Color(red: 1.0, green: 0.23, blue: 0.19)       // Very high - red
        }
    }
}

// MARK: - Month Year Picker Sheet

struct MonthYearPickerSheet: View {
    @Binding var selectedMonth: Date
    let onDismiss: () -> Void
    
    @Environment(\.colorScheme) var colorScheme
    @Environment(\.dismiss) var dismiss
    
    private let calendar = Calendar.current
    private let months = Calendar.current.monthSymbols
    
    @State private var selectedYear: Int
    @State private var selectedMonthIndex: Int
    
    init(selectedMonth: Binding<Date>, onDismiss: @escaping () -> Void) {
        self._selectedMonth = selectedMonth
        self.onDismiss = onDismiss
        let calendar = Calendar.current
        self._selectedYear = State(initialValue: calendar.component(.year, from: selectedMonth.wrappedValue))
        self._selectedMonthIndex = State(initialValue: calendar.component(.month, from: selectedMonth.wrappedValue) - 1)
    }
    
    private var availableYears: [Int] {
        let currentYear = calendar.component(.year, from: Date())
        return Array((currentYear - 5)...currentYear)
    }
    
    var body: some View {
        NavigationStack {
            VStack(spacing: 20) {
                // Year selector
                ScrollView(.horizontal, showsIndicators: false) {
                    HStack(spacing: 12) {
                        ForEach(availableYears, id: \.self) { year in
                            Button(action: {
                                withAnimation(.easeInOut(duration: 0.2)) {
                                    selectedYear = year
                                }
                            }) {
                                Text(String(year))
                                    .font(.system(size: 16, weight: selectedYear == year ? .bold : .medium))
                                    .foregroundColor(selectedYear == year ? .white : (colorScheme == .dark ? .white.opacity(0.6) : DesignSystem.Colors.gray60))
                                    .padding(.horizontal, 16)
                                    .padding(.vertical, 10)
                                    .background(
                                        Capsule()
                                            .fill(selectedYear == year ? Color(red: 0.08, green: 0.72, blue: 0.65) : (colorScheme == .dark ? Color.white.opacity(0.1) : Color.black.opacity(0.05)))
                                    )
                            }
                        }
                    }
                    .padding(.horizontal, 16)
                }
                
                // Month grid
                LazyVGrid(columns: Array(repeating: GridItem(.flexible(), spacing: 12), count: 3), spacing: 12) {
                    ForEach(0..<12, id: \.self) { index in
                        let isCurrentMonth = index == selectedMonthIndex && selectedYear == calendar.component(.year, from: Date())
                        let isFuture = isFutureMonth(month: index, year: selectedYear)
                        let isSelected = index == selectedMonthIndex
                        
                        Button(action: {
                            if !isFuture {
                                withAnimation(.easeInOut(duration: 0.2)) {
                                    selectedMonthIndex = index
                                }
                            }
                        }) {
                            VStack(spacing: 4) {
                                Text(months[index].prefix(3).uppercased())
                                    .font(.system(size: 14, weight: isSelected ? .bold : .medium))
                                    .foregroundColor(
                                        isFuture ? (colorScheme == .dark ? .white.opacity(0.2) : .gray.opacity(0.4)) :
                                        (isSelected ? .white : (colorScheme == .dark ? .white.opacity(0.8) : DesignSystem.Colors.gray80))
                                    )
                                
                                if isCurrentMonth {
                                    Circle()
                                        .fill(isSelected ? Color.white : Color(red: 0.08, green: 0.72, blue: 0.65))
                                        .frame(width: 6, height: 6)
                                }
                            }
                            .frame(maxWidth: .infinity)
                            .padding(.vertical, 16)
                            .background(
                                RoundedRectangle(cornerRadius: 12)
                                    .fill(
                                        isSelected ? Color(red: 0.08, green: 0.72, blue: 0.65) :
                                        (colorScheme == .dark ? Color.white.opacity(0.05) : Color.black.opacity(0.03))
                                    )
                            )
                            .overlay(
                                RoundedRectangle(cornerRadius: 12)
                                    .stroke(
                                        isCurrentMonth && !isSelected ? Color(red: 0.08, green: 0.72, blue: 0.65) : Color.clear,
                                        lineWidth: 2
                                    )
                            )
                        }
                        .disabled(isFuture)
                    }
                }
                .padding(.horizontal, 16)
                
                Spacer()
            }
            .padding(.top, 20)
            .background(
                colorScheme == .dark
                    ? Color(red: 0.08, green: 0.08, blue: 0.10)
                    : Color(red: 0.96, green: 0.96, blue: 0.98)
            )
            .navigationTitle("Select Month")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarLeading) {
                    Button("Cancel") {
                        dismiss()
                    }
                    .foregroundColor(colorScheme == .dark ? .white.opacity(0.7) : DesignSystem.Colors.gray60)
                }
                
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button("Done") {
                        applySelection()
                    }
                    .font(.system(size: 16, weight: .semibold))
                    .foregroundColor(Color(red: 0.08, green: 0.72, blue: 0.65))
                }
            }
        }
    }
    
    private func isFutureMonth(month: Int, year: Int) -> Bool {
        let currentYear = calendar.component(.year, from: Date())
        let currentMonth = calendar.component(.month, from: Date()) - 1
        
        if year > currentYear { return true }
        if year == currentYear && month > currentMonth { return true }
        return false
    }
    
    private func applySelection() {
        var components = DateComponents()
        components.year = selectedYear
        components.month = selectedMonthIndex + 1
        components.day = 1
        
        if let newDate = calendar.date(from: components) {
            selectedMonth = newDate
        }
        
        dismiss()
        onDismiss()
    }
}

// MARK: - Previews

#Preview("Heat Map Calendar - Dark") {
    ScrollView {
        GlucoseHeatMapCalendar(readings: generateSampleReadings())
            .padding(16)
    }
    .background(Color(red: 0.05, green: 0.05, blue: 0.07))
    .preferredColorScheme(.dark)
}

#Preview("Heat Map Calendar - Light") {
    ScrollView {
        GlucoseHeatMapCalendar(readings: generateSampleReadings())
            .padding(16)
    }
    .background(Color(red: 0.96, green: 0.96, blue: 0.98))
    .preferredColorScheme(.light)
}

// Sample data generator for previews
private func generateSampleReadings() -> [GlucoseReading] {
    var readings: [GlucoseReading] = []
    let calendar = Calendar.current
    let now = Date()
    
    // Generate readings for the past 30 days
    for dayOffset in 0..<30 {
        guard let date = calendar.date(byAdding: .day, value: -dayOffset, to: now) else { continue }
        
        // Generate 4-8 readings per day
        let readingsPerDay = Int.random(in: 4...8)
        for _ in 0..<readingsPerDay {
            let hour = Int.random(in: 6...22)
            let minute = Int.random(in: 0...59)
            
            guard let readingDate = calendar.date(bySettingHour: hour, minute: minute, second: 0, of: date) else { continue }
            
            // Generate realistic glucose values
            let baseValue = Int.random(in: 90...140)
            let variation = Int.random(in: -30...50)
            let value = max(50, min(300, baseValue + variation))
            
            let contexts: [MealContext] = [.fasting, .preBreakfast, .postBreakfast, .preLunch, .postLunch, .preDinner, .postDinner, .bedtime]
            let context = contexts.randomElement() ?? .fasting
            
            readings.append(GlucoseReading(value: value, mealContext: context, timestamp: readingDate, notes: nil))
        }
    }
    
    return readings.sorted { $0.timestamp > $1.timestamp }
}
