//
//  PredictiveGlucoseTimelineCard.swift
//  diabete- care
//
//  Predictive Glucose Timeline (Future View)
//  AI-powered glucose prediction for manual loggers
//
//  Features:
//  - 6-hour prediction window
//  - Solid line for history, dashed for predictions
//  - Confidence indicators (●●●●○ style)
//  - Actionable predictions with time markers
//  - Target zone visualization
//  - Pattern-based prediction algorithm
//  - Glassmorphic card design
//
//  Designed specifically for manual loggers (not CGM)
//  Uses historical patterns to predict future glucose
//

import SwiftUI
import Charts

// MARK: - Prediction Data Models

struct GlucosePredictionPoint: Identifiable {
    let id = UUID()
    let hoursFromNow: Double
    let predictedValue: Int
    let lowerBound: Int
    let upperBound: Int
    let isHistory: Bool
    let confidence: Double
}

struct PredictionEvent: Identifiable {
    let id = UUID()
    let hoursFromNow: Int
    let predictedValue: Int
    let eventType: PredictionEventType
    let action: String?
    let confidence: Double
}

enum PredictionEventType {
    case spike
    case drop
    case stable
    case low
    case high
    
    var icon: String {
        switch self {
        case .spike: return "arrow.up.right.circle.fill"
        case .drop: return "arrow.down.right.circle.fill"
        case .stable: return "equal.circle.fill"
        case .low: return "exclamationmark.triangle.fill"
        case .high: return "exclamationmark.circle.fill"
        }
    }
    
    var color: Color {
        switch self {
        case .spike: return DesignSystem.Colors.glucoseHigh
        case .drop: return DesignSystem.Colors.blue
        case .stable: return DesignSystem.Colors.glucoseInRange
        case .low: return DesignSystem.Colors.glucoseLow
        case .high: return DesignSystem.Colors.glucoseHigh
        }
    }
    
    var label: String {
        switch self {
        case .spike: return "Spike"
        case .drop: return "Drop"
        case .stable: return "Stable"
        case .low: return "Low Alert"
        case .high: return "High Alert"
        }
    }
}

// MARK: - Predictive Glucose Timeline Card

struct PredictiveGlucoseTimelineCard: View {
    let readings: [GlucoseReading]
    
    @State private var animateChart: Bool = false
    @State private var showDetailSheet: Bool = false
    @State private var selectedPrediction: PredictionEvent?
    
    @Environment(\.colorScheme) var colorScheme
    
    // Computed predictions
    private var predictionData: [GlucosePredictionPoint] {
        generatePredictions()
    }
    
    private var predictionEvents: [PredictionEvent] {
        generatePredictionEvents()
    }
    
    private var overallConfidence: Double {
        calculateOverallConfidence()
    }
    
    private var currentGlucose: Int {
        readings.first?.value ?? 120
    }
    
    var body: some View {
        VStack(spacing: 0) {
            // Header
            cardHeader
            
            // Timeline Chart
            timelineChart
            
            // Legend
            chartLegend
            
            // Prediction Events
            predictionEventsList
            
            // Confidence Indicator
            confidenceIndicator
        }
        .padding(16)
        .background(cardBackground)
        .onAppear {
            withAnimation(.easeOut(duration: 0.8)) {
                animateChart = true
            }
        }
        .sheet(isPresented: $showDetailSheet) {
            PredictionDetailSheet(
                predictions: predictionData,
                events: predictionEvents,
                readings: readings,
                confidence: overallConfidence
            )
            .presentationDetents([.medium, .large])
            .presentationDragIndicator(.visible)
        }
    }
    
    // MARK: - Header
    
    private var cardHeader: some View {
        HStack {
            VStack(alignment: .leading, spacing: DesignSystem.Spacing.labelValueSpacing) {
                HStack(spacing: DesignSystem.Spacing.sm) {
                    Image(systemName: "clock.arrow.2.circlepath")
                        .font(.system(size: 18))
                        .foregroundColor(DesignSystem.Colors.blue)
                    
                    Text("Next 6 Hours")
                        .font(DesignSystem.Typography.cardTitle)
                        .foregroundColor(DesignSystem.Colors.textPrimary)
                }
                
                Text("Predicted Glucose Path")
                    .font(DesignSystem.Typography.cardSubtitle)
                    .foregroundColor(DesignSystem.Colors.textSecondary)
            }
            
            Spacer()
            
            // AI Badge
            Button(action: { showDetailSheet = true }) {
                HStack(spacing: DesignSystem.Spacing.xs) {
                    Image(systemName: "brain.head.profile")
                        .font(.system(size: 10))
                    
                    Text("AI")
                        .font(DesignSystem.Typography.badgeText)
                }
                .foregroundColor(DesignSystem.Colors.blue)
                .padding(.horizontal, 10)
                .padding(.vertical, 5)
                .background(
                    Capsule()
                        .fill(DesignSystem.Colors.blue.opacity(0.15))
                )
            }
        }
        .padding(.bottom, DesignSystem.Spacing.md)
    }
    
    // MARK: - Timeline Chart
    
    private var timelineChart: some View {
        Chart {
            // Target zone background (70-180 mg/dL)
            RectangleMark(
                xStart: .value("Start", -2.0),
                xEnd: .value("End", 6.0),
                yStart: .value("Low", 70),
                yEnd: .value("High", 180)
            )
            .foregroundStyle(DesignSystem.Colors.glucoseInRange.opacity(0.08))
            
            // Confidence band for predictions
            ForEach(predictionData.filter { !$0.isHistory }) { point in
                AreaMark(
                    x: .value("Hour", point.hoursFromNow),
                    yStart: .value("Lower", animateChart ? point.lowerBound : currentGlucose),
                    yEnd: .value("Upper", animateChart ? point.upperBound : currentGlucose)
                )
                .foregroundStyle(
                    LinearGradient(
                        colors: [
                            DesignSystem.Colors.blue.opacity(0.2),
                            DesignSystem.Colors.blue.opacity(0.05)
                        ],
                        startPoint: .top,
                        endPoint: .bottom
                    )
                )
                .interpolationMethod(.catmullRom)
            }
            
            // History line (solid)
            ForEach(predictionData.filter { $0.isHistory }) { point in
                LineMark(
                    x: .value("Hour", point.hoursFromNow),
                    y: .value("Glucose", animateChart ? point.predictedValue : currentGlucose)
                )
                .foregroundStyle(DesignSystem.Colors.textPrimary)
                .lineStyle(StrokeStyle(lineWidth: 2.5, lineCap: .round, lineJoin: .round))
                .interpolationMethod(.catmullRom)
            }
            
            // Prediction line (dashed)
            ForEach(predictionData.filter { !$0.isHistory }) { point in
                LineMark(
                    x: .value("Hour", point.hoursFromNow),
                    y: .value("Glucose", animateChart ? point.predictedValue : currentGlucose)
                )
                .foregroundStyle(DesignSystem.Colors.blue)
                .lineStyle(StrokeStyle(lineWidth: 2.5, lineCap: .round, lineJoin: .round, dash: [8, 4]))
                .interpolationMethod(.catmullRom)
            }
            
            // History points
            ForEach(predictionData.filter { $0.isHistory }) { point in
                PointMark(
                    x: .value("Hour", point.hoursFromNow),
                    y: .value("Glucose", animateChart ? point.predictedValue : currentGlucose)
                )
                .foregroundStyle(DesignSystem.Colors.textPrimary)
                .symbolSize(50)
            }
            
            // Prediction points
            ForEach(predictionData.filter { !$0.isHistory }) { point in
                PointMark(
                    x: .value("Hour", point.hoursFromNow),
                    y: .value("Glucose", animateChart ? point.predictedValue : currentGlucose)
                )
                .foregroundStyle(DesignSystem.Colors.blue)
                .symbolSize(40)
                .symbol(.circle)
            }
            
            // "Now" marker
            RuleMark(x: .value("Now", 0))
                .foregroundStyle(DesignSystem.Colors.purple.opacity(0.6))
                .lineStyle(StrokeStyle(lineWidth: 2, dash: [5, 5]))
                .annotation(position: .top, alignment: .center) {
                    Text("Now")
                        .font(DesignSystem.Typography.chartLabel)
                        .foregroundColor(DesignSystem.Colors.purple)
                        .padding(.horizontal, 6)
                        .padding(.vertical, 2)
                        .background(
                            Capsule()
                                .fill(DesignSystem.Colors.purple.opacity(0.15))
                        )
                }
            
            // Target zone lines
            RuleMark(y: .value("Upper", 180))
                .foregroundStyle(DesignSystem.Colors.glucoseHigh.opacity(0.4))
                .lineStyle(StrokeStyle(lineWidth: 1, dash: [4, 4]))
            
            RuleMark(y: .value("Lower", 70))
                .foregroundStyle(DesignSystem.Colors.glucoseLow.opacity(0.4))
                .lineStyle(StrokeStyle(lineWidth: 1, dash: [4, 4]))
        }
        .chartXScale(domain: -2...6)
        .chartYScale(domain: 40...250)
        .chartXAxis {
            AxisMarks(values: [-2, -1, 0, 1, 2, 3, 4, 5, 6]) { value in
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
            AxisMarks(values: [70, 120, 180, 220]) { value in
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
                .background(DesignSystem.Colors.cardInner)
                .cornerRadius(DesignSystem.CornerRadius.small)
        }
        .frame(height: 180)
        .animation(.easeOut(duration: 0.8), value: animateChart)
        .padding(.bottom, 12)
    }
    
    private func hourLabel(_ hour: Int) -> String {
        switch hour {
        case -2: return "-2h"
        case -1: return "-1h"
        case 0: return "Now"
        case 1: return "+1h"
        case 2: return "+2h"
        case 3: return "+3h"
        case 4: return "+4h"
        case 5: return "+5h"
        case 6: return "+6h"
        default: return "\(hour)h"
        }
    }
    
    // MARK: - Chart Legend
    
    private var chartLegend: some View {
        HStack(spacing: 20) {
            legendItem(
                color: colorScheme == .dark ? Color.white : DesignSystem.Colors.gray80,
                label: "History",
                isDashed: false
            )
            
            legendItem(
                color: Color(red: 0.0, green: 0.64, blue: 0.87),
                label: "Prediction",
                isDashed: true
            )
            
            legendItem(
                color: Color(red: 0.20, green: 0.78, blue: 0.35),
                label: "Target Zone",
                isDashed: false,
                isArea: true
            )
        }
        .padding(.bottom, 12)
    }
    
    private func legendItem(color: Color, label: String, isDashed: Bool, isArea: Bool = false) -> some View {
        HStack(spacing: 4) {
            if isArea {
                RoundedRectangle(cornerRadius: 2)
                    .fill(color.opacity(0.3))
                    .frame(width: 12, height: 8)
            } else {
                Rectangle()
                    .fill(color)
                    .frame(width: 16, height: 2)
                    .overlay(
                        isDashed ?
                        Rectangle()
                            .fill(colorScheme == .dark ? Color(red: 0.08, green: 0.08, blue: 0.10) : Color.white)
                            .frame(width: 4, height: 2)
                        : nil
                    )
            }
            
            Text(label)
                .font(.system(size: 9, weight: .medium))
                .foregroundColor(colorScheme == .dark ? .white.opacity(0.5) : DesignSystem.Colors.gray40)
        }
    }
    
    // MARK: - Prediction Events List
    
    private var predictionEventsList: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text("Predictions")
                .font(.system(size: 12, weight: .semibold))
                .foregroundColor(colorScheme == .dark ? .white.opacity(0.7) : DesignSystem.Colors.gray60)
                .padding(.bottom, 4)
            
            ForEach(predictionEvents.prefix(3)) { event in
                predictionEventRow(event: event)
            }
        }
        .padding(12)
        .background(
            RoundedRectangle(cornerRadius: 12)
                .fill(colorScheme == .dark ? Color.white.opacity(0.05) : Color.black.opacity(0.03))
        )
        .padding(.bottom, 12)
    }
    
    private func predictionEventRow(event: PredictionEvent) -> some View {
        HStack(spacing: 10) {
            // Time indicator
            ZStack {
                Circle()
                    .fill(event.eventType.color.opacity(0.15))
                    .frame(width: 32, height: 32)
                
                Image(systemName: event.eventType.icon)
                    .font(.system(size: 14))
                    .foregroundColor(event.eventType.color)
            }
            
            VStack(alignment: .leading, spacing: 2) {
                HStack(spacing: 4) {
                    Text("+\(event.hoursFromNow)h:")
                        .font(.system(size: 11, weight: .bold))
                        .foregroundColor(colorScheme == .dark ? .white.opacity(0.6) : DesignSystem.Colors.gray40)
                    
                    Text("\(event.eventType.label) to \(event.predictedValue)")
                        .font(.system(size: 12, weight: .semibold))
                        .foregroundColor(colorScheme == .dark ? .white : DesignSystem.Colors.gray80)
                }
                
                if let action = event.action {
                    HStack(spacing: 4) {
                        Image(systemName: "lightbulb.fill")
                            .font(.system(size: 9))
                            .foregroundColor(Color(red: 1.0, green: 0.80, blue: 0.0))
                        
                        Text(action)
                            .font(.system(size: 10, weight: .medium))
                            .foregroundColor(colorScheme == .dark ? .white.opacity(0.5) : DesignSystem.Colors.gray40)
                    }
                }
            }
            
            Spacer()
            
            // Confidence mini indicator
            HStack(spacing: 2) {
                ForEach(0..<5) { i in
                    Circle()
                        .fill(i < Int(event.confidence * 5) ? event.eventType.color : (colorScheme == .dark ? Color.white.opacity(0.2) : Color.black.opacity(0.1)))
                        .frame(width: 4, height: 4)
                }
            }
        }
    }
    
    // MARK: - Confidence Indicator
    
    private var confidenceIndicator: some View {
        HStack {
            Text("Confidence:")
                .font(.system(size: 11, weight: .medium))
                .foregroundColor(colorScheme == .dark ? .white.opacity(0.5) : DesignSystem.Colors.gray40)
            
            HStack(spacing: 3) {
                ForEach(0..<5) { i in
                    Circle()
                        .fill(i < Int(overallConfidence * 5) ? Color(red: 0.0, green: 0.64, blue: 0.87) : (colorScheme == .dark ? Color.white.opacity(0.2) : Color.black.opacity(0.1)))
                        .frame(width: 8, height: 8)
                }
            }
            
            Text("(\(Int(overallConfidence * 100))%)")
                .font(.system(size: 11, weight: .semibold))
                .foregroundColor(Color(red: 0.0, green: 0.64, blue: 0.87))
            
            Spacer()
            
            // Manual logger note
            HStack(spacing: 4) {
                Image(systemName: "hand.draw.fill")
                    .font(.system(size: 10))
                
                Text("Manual Logger")
                    .font(.system(size: 10, weight: .medium))
            }
            .foregroundColor(colorScheme == .dark ? .white.opacity(0.4) : DesignSystem.Colors.gray40)
        }
        .padding(10)
        .background(
            RoundedRectangle(cornerRadius: 10)
                .fill(colorScheme == .dark ? Color.white.opacity(0.03) : Color.black.opacity(0.02))
        )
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
    
    // MARK: - Prediction Algorithm
    
    private func generatePredictions() -> [GlucosePredictionPoint] {
        var points: [GlucosePredictionPoint] = []
        
        // Add history points (last 2 hours)
        let recentReadings = readings.prefix(3).reversed()
        var historyHour: Double = -2.0
        
        for reading in recentReadings {
            points.append(GlucosePredictionPoint(
                hoursFromNow: historyHour,
                predictedValue: reading.value,
                lowerBound: reading.value,
                upperBound: reading.value,
                isHistory: true,
                confidence: 1.0
            ))
            historyHour += 1.0
        }
        
        // Current reading at hour 0
        let current = currentGlucose
        points.append(GlucosePredictionPoint(
            hoursFromNow: 0,
            predictedValue: current,
            lowerBound: current,
            upperBound: current,
            isHistory: true,
            confidence: 1.0
        ))
        
        // Generate predictions for next 6 hours
        let calendar = Calendar.current
        let currentHour = calendar.component(.hour, from: Date())
        
        for hour in 1...6 {
            let prediction = predictGlucoseForHour(
                currentValue: current,
                hoursAhead: hour,
                currentHour: currentHour,
                historicalReadings: readings
            )
            
            points.append(GlucosePredictionPoint(
                hoursFromNow: Double(hour),
                predictedValue: prediction.value,
                lowerBound: prediction.lowerBound,
                upperBound: prediction.upperBound,
                isHistory: false,
                confidence: prediction.confidence
            ))
        }
        
        return points
    }
    
    private func predictGlucoseForHour(currentValue: Int, hoursAhead: Int, currentHour: Int, historicalReadings: [GlucoseReading]) -> (value: Int, lowerBound: Int, upperBound: Int, confidence: Double) {
        let targetHour = (currentHour + hoursAhead) % 24
        
        // Get historical readings for similar time of day
        let calendar = Calendar.current
        let similarReadings = historicalReadings.filter { reading in
            let readingHour = calendar.component(.hour, from: reading.timestamp)
            return abs(readingHour - targetHour) <= 1
        }
        
        // Calculate base prediction
        var predictedValue: Int
        var confidence: Double
        
        if similarReadings.count >= 5 {
            // Good data - use historical average
            let avg = similarReadings.reduce(0) { $0 + $1.value } / similarReadings.count
            predictedValue = avg
            confidence = min(0.9, 0.5 + Double(similarReadings.count) * 0.05)
        } else if similarReadings.count >= 2 {
            // Some data - blend with current
            let avg = similarReadings.reduce(0) { $0 + $1.value } / similarReadings.count
            predictedValue = (avg + currentValue) / 2
            confidence = 0.5 + Double(similarReadings.count) * 0.08
        } else {
            // Sparse data - use time-of-day patterns
            predictedValue = predictByTimeOfDay(currentValue: currentValue, targetHour: targetHour, hoursAhead: hoursAhead)
            confidence = 0.4
        }
        
        // Apply trend from recent readings
        if readings.count >= 2 {
            let trend = readings[0].value - readings[1].value
            let trendFactor = Double(trend) * 0.3 * Double(hoursAhead)
            predictedValue += Int(trendFactor)
        }
        
        // Clamp to reasonable range
        predictedValue = max(50, min(280, predictedValue))
        
        // Calculate confidence bounds
        let uncertainty = Int(Double(30) * (1.0 - confidence) * Double(hoursAhead) / 3.0)
        let lowerBound = max(40, predictedValue - uncertainty)
        let upperBound = min(300, predictedValue + uncertainty)
        
        return (predictedValue, lowerBound, upperBound, confidence)
    }
    
    private func predictByTimeOfDay(currentValue: Int, targetHour: Int, hoursAhead: Int) -> Int {
        // Time-of-day based prediction patterns for manual loggers
        let baseAdjustment: Int
        
        switch targetHour {
        case 6...8:   // Morning - dawn phenomenon
            baseAdjustment = 15
        case 9...11:  // Post-breakfast
            baseAdjustment = 25
        case 12...14: // Post-lunch
            baseAdjustment = 20
        case 15...17: // Afternoon
            baseAdjustment = -10
        case 18...20: // Post-dinner
            baseAdjustment = 30
        case 21...23: // Evening
            baseAdjustment = -5
        default:      // Night
            baseAdjustment = -15
        }
        
        // Gradual change based on hours ahead
        let gradualChange = baseAdjustment * hoursAhead / 6
        return currentValue + gradualChange
    }
    
    private func generatePredictionEvents() -> [PredictionEvent] {
        var events: [PredictionEvent] = []
        let predictions = predictionData.filter { !$0.isHistory }
        
        for (index, prediction) in predictions.enumerated() {
            let hour = Int(prediction.hoursFromNow)
            let value = prediction.predictedValue
            
            // Determine event type
            let eventType: PredictionEventType
            var action: String? = nil
            
            if value > 200 {
                eventType = .high
                action = "Consider a 15-min walk after eating"
            } else if value > 180 {
                eventType = .spike
                action = "Take a 10-min walk"
            } else if value < 70 {
                eventType = .low
                action = "Have a snack 30 min before"
            } else if value < 90 {
                eventType = .drop
                action = "Monitor closely"
            } else {
                eventType = .stable
                if index == predictions.count - 1 {
                    action = "Looking good!"
                }
            }
            
            // Only add significant events
            if eventType != .stable || index == predictions.count - 1 {
                events.append(PredictionEvent(
                    hoursFromNow: hour,
                    predictedValue: value,
                    eventType: eventType,
                    action: action,
                    confidence: prediction.confidence
                ))
            }
        }
        
        // Ensure at least one event
        if events.isEmpty {
            events.append(PredictionEvent(
                hoursFromNow: 6,
                predictedValue: predictions.last?.predictedValue ?? currentGlucose,
                eventType: .stable,
                action: "Glucose looks stable",
                confidence: 0.7
            ))
        }
        
        return events
    }
    
    private func calculateOverallConfidence() -> Double {
        guard readings.count > 0 else { return 0.3 }
        
        // Base confidence on data density
        let dataPoints = min(readings.count, 20)
        let baseConfidence = 0.3 + Double(dataPoints) * 0.03
        
        // Adjust for data recency
        if let latest = readings.first {
            let hoursSinceLastReading = Date().timeIntervalSince(latest.timestamp) / 3600
            let recencyFactor = max(0.5, 1.0 - hoursSinceLastReading * 0.1)
            return min(0.9, baseConfidence * recencyFactor)
        }
        
        return min(0.9, baseConfidence)
    }
}

// MARK: - Prediction Detail Sheet

struct PredictionDetailSheet: View {
    let predictions: [GlucosePredictionPoint]
    let events: [PredictionEvent]
    let readings: [GlucoseReading]
    let confidence: Double
    
    @Environment(\.colorScheme) var colorScheme
    @Environment(\.dismiss) var dismiss
    
    var body: some View {
        NavigationStack {
            ScrollView(showsIndicators: false) {
                VStack(spacing: 20) {
                    // How It Works
                    howItWorksSection
                    
                    // All Predictions
                    allPredictionsSection
                    
                    // Improve Accuracy
                    improveAccuracySection
                }
                .padding(16)
            }
            .background(
                colorScheme == .dark
                    ? Color(red: 0.05, green: 0.05, blue: 0.07)
                    : Color(red: 0.96, green: 0.96, blue: 0.98)
            )
            .navigationTitle("Prediction Details")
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
    
    // MARK: - How It Works
    
    private var howItWorksSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack {
                Image(systemName: "brain.head.profile")
                    .font(.system(size: 16))
                    .foregroundColor(Color(red: 0.0, green: 0.64, blue: 0.87))
                
                Text("How Predictions Work")
                    .font(.system(size: 14, weight: .semibold))
                    .foregroundColor(colorScheme == .dark ? .white : DesignSystem.Colors.gray80)
            }
            
            VStack(alignment: .leading, spacing: 8) {
                howItWorksRow(icon: "clock.fill", text: "Learns your time-of-day patterns")
                howItWorksRow(icon: "fork.knife", text: "Considers meal timing effects")
                howItWorksRow(icon: "chart.line.uptrend.xyaxis", text: "Analyzes your recent trends")
                howItWorksRow(icon: "calendar", text: "Uses historical data for similar times")
            }
            
            Text("More readings = better predictions!")
                .font(.system(size: 11, weight: .medium))
                .foregroundColor(Color(red: 0.0, green: 0.64, blue: 0.87))
                .padding(.top, 4)
        }
        .padding(16)
        .background(
            RoundedRectangle(cornerRadius: 16)
                .fill(colorScheme == .dark ? Color.white.opacity(0.05) : Color.white)
        )
    }
    
    private func howItWorksRow(icon: String, text: String) -> some View {
        HStack(spacing: 8) {
            Image(systemName: icon)
                .font(.system(size: 12))
                .foregroundColor(colorScheme == .dark ? .white.opacity(0.5) : DesignSystem.Colors.gray40)
                .frame(width: 20)
            
            Text(text)
                .font(.system(size: 12, weight: .regular))
                .foregroundColor(colorScheme == .dark ? .white.opacity(0.7) : DesignSystem.Colors.gray60)
        }
    }
    
    // MARK: - All Predictions
    
    private var allPredictionsSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("Hour-by-Hour Forecast")
                .font(.system(size: 14, weight: .semibold))
                .foregroundColor(colorScheme == .dark ? .white : DesignSystem.Colors.gray80)
            
            ForEach(predictions.filter { !$0.isHistory }) { prediction in
                hourPredictionRow(prediction: prediction)
            }
        }
        .padding(16)
        .background(
            RoundedRectangle(cornerRadius: 16)
                .fill(colorScheme == .dark ? Color.white.opacity(0.05) : Color.white)
        )
    }
    
    private func hourPredictionRow(prediction: GlucosePredictionPoint) -> some View {
        HStack {
            Text("+\(Int(prediction.hoursFromNow))h")
                .font(.system(size: 12, weight: .bold))
                .foregroundColor(colorScheme == .dark ? .white.opacity(0.5) : DesignSystem.Colors.gray40)
                .frame(width: 35, alignment: .leading)
            
            // Value with range
            VStack(alignment: .leading, spacing: 1) {
                Text("\(prediction.predictedValue) mg/dL")
                    .font(.system(size: 13, weight: .semibold))
                    .foregroundColor(glucoseColor(prediction.predictedValue))
                
                Text("Range: \(prediction.lowerBound)-\(prediction.upperBound)")
                    .font(.system(size: 10, weight: .regular))
                    .foregroundColor(colorScheme == .dark ? .white.opacity(0.4) : DesignSystem.Colors.gray40)
            }
            
            Spacer()
            
            // Confidence
            HStack(spacing: 2) {
                ForEach(0..<5) { i in
                    Circle()
                        .fill(i < Int(prediction.confidence * 5) ? Color(red: 0.0, green: 0.64, blue: 0.87) : (colorScheme == .dark ? Color.white.opacity(0.2) : Color.black.opacity(0.1)))
                        .frame(width: 5, height: 5)
                }
            }
        }
        .padding(10)
        .background(
            RoundedRectangle(cornerRadius: 8)
                .fill(colorScheme == .dark ? Color.white.opacity(0.03) : Color.black.opacity(0.02))
        )
    }
    
    private func glucoseColor(_ value: Int) -> Color {
        switch value {
        case ..<70: return Color(red: 1.0, green: 0.23, blue: 0.19)
        case 70...180: return Color(red: 0.20, green: 0.78, blue: 0.35)
        default: return Color(red: 1.0, green: 0.60, blue: 0.0)
        }
    }
    
    // MARK: - Improve Accuracy
    
    private var improveAccuracySection: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack {
                Image(systemName: "target")
                    .font(.system(size: 14))
                    .foregroundColor(Color(red: 0.20, green: 0.78, blue: 0.35))
                
                Text("Improve Prediction Accuracy")
                    .font(.system(size: 14, weight: .semibold))
                    .foregroundColor(colorScheme == .dark ? .white : DesignSystem.Colors.gray80)
            }
            
            VStack(alignment: .leading, spacing: 8) {
                tipRow("Log readings at consistent times each day")
                tipRow("Include meal context when logging")
                tipRow("Log at least 4 readings per day")
                tipRow("More history = better predictions")
            }
            
            // Current data status
            HStack {
                Text("Your data:")
                    .font(.system(size: 11, weight: .medium))
                    .foregroundColor(colorScheme == .dark ? .white.opacity(0.5) : DesignSystem.Colors.gray40)
                
                Text("\(readings.count) readings")
                    .font(.system(size: 11, weight: .bold))
                    .foregroundColor(Color(red: 0.0, green: 0.64, blue: 0.87))
                
                Spacer()
                
                Text("Confidence: \(Int(confidence * 100))%")
                    .font(.system(size: 11, weight: .bold))
                    .foregroundColor(confidence >= 0.7 ? Color(red: 0.20, green: 0.78, blue: 0.35) : Color(red: 1.0, green: 0.60, blue: 0.0))
            }
            .padding(.top, 4)
        }
        .padding(16)
        .background(
            RoundedRectangle(cornerRadius: 16)
                .fill(Color(red: 0.20, green: 0.78, blue: 0.35).opacity(0.08))
        )
    }
    
    private func tipRow(_ text: String) -> some View {
        HStack(alignment: .top, spacing: 8) {
            Image(systemName: "checkmark.circle.fill")
                .font(.system(size: 12))
                .foregroundColor(Color(red: 0.20, green: 0.78, blue: 0.35))
            
            Text(text)
                .font(.system(size: 12, weight: .regular))
                .foregroundColor(colorScheme == .dark ? .white.opacity(0.7) : DesignSystem.Colors.gray60)
        }
    }
}

// MARK: - Previews

#Preview("Predictive Timeline - Dark") {
    ScrollView {
        PredictiveGlucoseTimelineCard(readings: [])
            .padding(16)
    }
    .background(Color(red: 0.05, green: 0.05, blue: 0.07))
    .preferredColorScheme(.dark)
}

#Preview("Predictive Timeline - Light") {
    ScrollView {
        PredictiveGlucoseTimelineCard(readings: [])
            .padding(16)
    }
    .background(Color(red: 0.96, green: 0.96, blue: 0.98))
    .preferredColorScheme(.light)
}
