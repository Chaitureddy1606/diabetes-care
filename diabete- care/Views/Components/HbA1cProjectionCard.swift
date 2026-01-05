//
//  HbA1cProjectionCard.swift
//  diabete- care
//
//  Glass Morphic HbA1c Projection Card with Speedometer Gauge
//  Real-time HbA1c calculation using NGSP/ADAG formulas
//
//  Medical Formulas:
//  - eAG (mg/dL) = (28.7 × HbA1c) - 46.7
//  - HbA1c (%) = (eAG + 46.7) / 28.7
//  - Weighted average: 50% last 30 days, 30% 30-60 days, 20% 60-90 days
//

import SwiftUI

// MARK: - HbA1c Trend Direction

enum HbA1cTrend: String {
    case improving = "Improving"
    case stable = "Stable"
    case worsening = "Worsening"
    case insufficient = "Insufficient Data"
    
    var icon: String {
        switch self {
        case .improving: return "arrow.down.right"
        case .stable: return "arrow.right"
        case .worsening: return "arrow.up.right"
        case .insufficient: return "questionmark"
        }
    }
    
    var color: Color {
        switch self {
        case .improving: return DesignSystem.Colors.glucoseInRange
        case .stable: return DesignSystem.Colors.blue
        case .worsening: return DesignSystem.Colors.glucoseHigh
        case .insufficient: return DesignSystem.Colors.textTertiary
        }
    }
}

// MARK: - HbA1c Zone

enum HbA1cZone {
    case optimal      // < 6.5%
    case target       // 6.5 - 7.0%
    case elevated     // 7.0 - 8.0%
    case high         // > 8.0%
    
    var color: Color {
        switch self {
        case .optimal: return DesignSystem.Colors.glucoseInRange
        case .target: return DesignSystem.Colors.warning
        case .elevated: return DesignSystem.Colors.glucoseHigh
        case .high: return DesignSystem.Colors.glucoseLow
        }
    }
    
    static func zone(for value: Double) -> HbA1cZone {
        switch value {
        case ..<6.5: return .optimal
        case 6.5..<7.0: return .target
        case 7.0..<8.0: return .elevated
        default: return .high
        }
    }
}

// MARK: - HbA1c Projection Calculator

struct HbA1cProjectionCalculator {
    
    /// Calculate projected HbA1c from glucose readings using NGSP/ADAG formula
    /// Formula: HbA1c (%) = (eAG + 46.7) / 28.7
    /// Weighted average: 50% last 30 days, 30% 30-60 days, 20% 60-90 days
    static func calculateProjectedHbA1c(from readings: [GlucoseReading]) -> (value: Double, confidence: Double, daysOfData: Int) {
        guard !readings.isEmpty else {
            return (value: 0, confidence: 0, daysOfData: 0)
        }
        
        let now = Date()
        let thirtyDaysAgo = Calendar.current.date(byAdding: .day, value: -30, to: now)!
        let sixtyDaysAgo = Calendar.current.date(byAdding: .day, value: -60, to: now)!
        let ninetyDaysAgo = Calendar.current.date(byAdding: .day, value: -90, to: now)!
        
        // Categorize readings by time period
        let last30Days = readings.filter { $0.timestamp >= thirtyDaysAgo }
        let days30to60 = readings.filter { $0.timestamp >= sixtyDaysAgo && $0.timestamp < thirtyDaysAgo }
        let days60to90 = readings.filter { $0.timestamp >= ninetyDaysAgo && $0.timestamp < sixtyDaysAgo }
        
        // Calculate weighted average glucose
        var weightedSum: Double = 0
        var totalWeight: Double = 0
        
        // Last 30 days: 50% weight
        if !last30Days.isEmpty {
            let avg30 = Double(last30Days.reduce(0) { $0 + $1.value }) / Double(last30Days.count)
            weightedSum += avg30 * 0.50
            totalWeight += 0.50
        }
        
        // 30-60 days: 30% weight
        if !days30to60.isEmpty {
            let avg60 = Double(days30to60.reduce(0) { $0 + $1.value }) / Double(days30to60.count)
            weightedSum += avg60 * 0.30
            totalWeight += 0.30
        }
        
        // 60-90 days: 20% weight
        if !days60to90.isEmpty {
            let avg90 = Double(days60to90.reduce(0) { $0 + $1.value }) / Double(days60to90.count)
            weightedSum += avg90 * 0.20
            totalWeight += 0.20
        }
        
        // If no weighted data, use simple average
        let averageGlucose: Double
        if totalWeight > 0 {
            averageGlucose = weightedSum / totalWeight
        } else {
            averageGlucose = Double(readings.reduce(0) { $0 + $1.value }) / Double(readings.count)
        }
        
        // Apply NGSP/ADAG formula: HbA1c = (eAG + 46.7) / 28.7
        let projectedHbA1c = (averageGlucose + 46.7) / 28.7
        
        // Calculate confidence based on data availability (r² = 0.84 from ADAG study)
        // More data = higher confidence, max confidence at 90 days with good coverage
        let totalReadings = readings.filter { $0.timestamp >= ninetyDaysAgo }.count
        let daysWithData = Set(readings.map { Calendar.current.startOfDay(for: $0.timestamp) }).count
        let confidence = min(1.0, Double(daysWithData) / 90.0) * 0.84
        
        return (value: projectedHbA1c, confidence: confidence, daysOfData: daysWithData)
    }
    
    /// Calculate trend by comparing current projection with previous period
    static func calculateTrend(from readings: [GlucoseReading]) -> HbA1cTrend {
        let now = Date()
        let thirtyDaysAgo = Calendar.current.date(byAdding: .day, value: -30, to: now)!
        let sixtyDaysAgo = Calendar.current.date(byAdding: .day, value: -60, to: now)!
        
        let recentReadings = readings.filter { $0.timestamp >= thirtyDaysAgo }
        let previousReadings = readings.filter { $0.timestamp >= sixtyDaysAgo && $0.timestamp < thirtyDaysAgo }
        
        guard recentReadings.count >= 5 && previousReadings.count >= 5 else {
            return .insufficient
        }
        
        let recentAvg = Double(recentReadings.reduce(0) { $0 + $1.value }) / Double(recentReadings.count)
        let previousAvg = Double(previousReadings.reduce(0) { $0 + $1.value }) / Double(previousReadings.count)
        
        let difference = recentAvg - previousAvg
        
        if difference < -10 {
            return .improving
        } else if difference > 10 {
            return .worsening
        } else {
            return .stable
        }
    }
    
    /// Convert HbA1c to estimated average glucose (eAG)
    /// Formula: eAG (mg/dL) = (28.7 × HbA1c) - 46.7
    static func hbA1cToEAG(_ hbA1c: Double) -> Double {
        return (28.7 * hbA1c) - 46.7
    }
    
    /// Convert eAG to HbA1c
    /// Formula: HbA1c (%) = (eAG + 46.7) / 28.7
    static func eAGToHbA1c(_ eAG: Double) -> Double {
        return (eAG + 46.7) / 28.7
    }
}

// MARK: - Speedometer Gauge View

struct HbA1cSpeedometerGauge: View {
    let value: Double
    let minValue: Double = 4.0
    let maxValue: Double = 12.0
    let targetMin: Double = 6.5
    let targetMax: Double = 7.0
    
    @State private var animatedValue: Double = 4.0
    @Environment(\.colorScheme) var colorScheme
    
    private var normalizedValue: Double {
        (animatedValue - minValue) / (maxValue - minValue)
    }
    
    private var needleAngle: Double {
        // Gauge spans from -135° to 135° (270° total arc)
        let startAngle: Double = -135
        let endAngle: Double = 135
        let angleRange = endAngle - startAngle
        return startAngle + (normalizedValue * angleRange)
    }
    
    var body: some View {
        GeometryReader { geometry in
            let size = min(geometry.size.width, geometry.size.height)
            let center = CGPoint(x: size / 2, y: size / 2)
            let radius = size * 0.42
            let innerRadius = radius * 0.7
            
            ZStack {
                // Background glass effect
                Circle()
                    .fill(
                        RadialGradient(
                            colors: [
                                colorScheme == .dark ? Color.white.opacity(0.08) : Color.white.opacity(0.9),
                                colorScheme == .dark ? Color.white.opacity(0.03) : Color.white.opacity(0.6)
                            ],
                            center: .center,
                            startRadius: 0,
                            endRadius: radius
                        )
                    )
                    .frame(width: size, height: size)
                
                // Color zone arcs
                ForEach(colorZones, id: \.startAngle) { zone in
                    ArcShape(
                        startAngle: zone.startAngle,
                        endAngle: zone.endAngle,
                        innerRadius: innerRadius,
                        outerRadius: radius
                    )
                    .fill(zone.color.opacity(0.8))
                }
                
                // Scale marks
                ForEach(scaleMarks, id: \.value) { mark in
                    ScaleMark(
                        value: mark.value,
                        label: mark.label,
                        angle: mark.angle,
                        radius: radius,
                        center: center,
                        isMinor: mark.isMinor
                    )
                }
                
                // Needle
                NeedleView(angle: needleAngle, length: innerRadius * 0.9)
                    .position(center)
                
                // Center cap
                Circle()
                    .fill(
                        RadialGradient(
                            colors: [
                                colorScheme == .dark ? Color.white.opacity(0.3) : Color.gray.opacity(0.3),
                                colorScheme == .dark ? Color.white.opacity(0.1) : Color.gray.opacity(0.1)
                            ],
                            center: .center,
                            startRadius: 0,
                            endRadius: 12
                        )
                    )
                    .frame(width: 24, height: 24)
                    .position(center)
                
                // Value display at bottom of gauge
                VStack(spacing: 2) {
                    Text(String(format: "%.1f", animatedValue))
                        .font(.system(size: size * 0.18, weight: .bold, design: .rounded))
                        .foregroundColor(HbA1cZone.zone(for: animatedValue).color)
                    
                    Text("%")
                        .font(.system(size: size * 0.08, weight: .medium))
                        .foregroundColor(colorScheme == .dark ? .white.opacity(0.6) : DesignSystem.Colors.gray60)
                }
                .position(x: center.x, y: center.y + radius * 0.35)
            }
            .frame(width: size, height: size)
        }
        .aspectRatio(1, contentMode: .fit)
        .onAppear {
            withAnimation(.spring(response: 1.2, dampingFraction: 0.7)) {
                animatedValue = min(max(value, minValue), maxValue)
            }
        }
        .onChange(of: value) { _, newValue in
            withAnimation(.spring(response: 0.8, dampingFraction: 0.7)) {
                animatedValue = min(max(newValue, minValue), maxValue)
            }
        }
    }
    
    // Color zones for the gauge
    private var colorZones: [(startAngle: Double, endAngle: Double, color: Color)] {
        let startAngle: Double = -135
        let endAngle: Double = 135
        let range = maxValue - minValue
        
        func angleFor(_ value: Double) -> Double {
            let normalized = (value - minValue) / range
            return startAngle + (normalized * (endAngle - startAngle))
        }
        
        return [
            (startAngle, angleFor(6.5), HbA1cZone.optimal.color),      // Green: < 6.5%
            (angleFor(6.5), angleFor(7.0), HbA1cZone.target.color),    // Yellow: 6.5-7.0%
            (angleFor(7.0), angleFor(8.0), HbA1cZone.elevated.color),  // Orange: 7.0-8.0%
            (angleFor(8.0), endAngle, HbA1cZone.high.color)            // Red: > 8.0%
        ]
    }
    
    // Scale marks
    private var scaleMarks: [(value: Double, label: String, angle: Double, isMinor: Bool)] {
        let startAngle: Double = -135
        let endAngle: Double = 135
        let range = maxValue - minValue
        
        var marks: [(Double, String, Double, Bool)] = []
        
        // Major marks at 4, 6, 8, 10, 12
        for value in stride(from: minValue, through: maxValue, by: 2.0) {
            let normalized = (value - minValue) / range
            let angle = startAngle + (normalized * (endAngle - startAngle))
            marks.append((value, String(Int(value)), angle, false))
        }
        
        // Minor marks at 5, 7, 9, 11
        for value in stride(from: 5.0, through: 11.0, by: 2.0) {
            let normalized = (value - minValue) / range
            let angle = startAngle + (normalized * (endAngle - startAngle))
            marks.append((value, "", angle, true))
        }
        
        return marks
    }
}

// MARK: - Arc Shape

struct ArcShape: Shape {
    let startAngle: Double
    let endAngle: Double
    let innerRadius: CGFloat
    let outerRadius: CGFloat
    
    func path(in rect: CGRect) -> Path {
        var path = Path()
        let center = CGPoint(x: rect.midX, y: rect.midY)
        
        path.addArc(
            center: center,
            radius: outerRadius,
            startAngle: .degrees(startAngle - 90),
            endAngle: .degrees(endAngle - 90),
            clockwise: false
        )
        
        path.addArc(
            center: center,
            radius: innerRadius,
            startAngle: .degrees(endAngle - 90),
            endAngle: .degrees(startAngle - 90),
            clockwise: true
        )
        
        path.closeSubpath()
        return path
    }
}

// MARK: - Scale Mark View

struct ScaleMark: View {
    let value: Double
    let label: String
    let angle: Double
    let radius: CGFloat
    let center: CGPoint
    let isMinor: Bool
    
    @Environment(\.colorScheme) var colorScheme
    
    var body: some View {
        let markLength: CGFloat = isMinor ? 6 : 10
        let markWidth: CGFloat = isMinor ? 1 : 2
        let labelRadius = radius + 16
        
        let radians = (angle - 90) * .pi / 180
        let innerPoint = CGPoint(
            x: center.x + (radius - markLength) * cos(radians),
            y: center.y + (radius - markLength) * sin(radians)
        )
        let outerPoint = CGPoint(
            x: center.x + radius * cos(radians),
            y: center.y + radius * sin(radians)
        )
        let labelPoint = CGPoint(
            x: center.x + labelRadius * cos(radians),
            y: center.y + labelRadius * sin(radians)
        )
        
        ZStack {
            // Mark line
            Path { path in
                path.move(to: innerPoint)
                path.addLine(to: outerPoint)
            }
            .stroke(
                colorScheme == .dark ? Color.white.opacity(0.4) : Color.black.opacity(0.3),
                lineWidth: markWidth
            )
            
            // Label
            if !label.isEmpty {
                Text(label)
                    .font(.system(size: 10, weight: .medium))
                    .foregroundColor(colorScheme == .dark ? .white.opacity(0.6) : DesignSystem.Colors.gray60)
                    .position(labelPoint)
            }
        }
    }
}

// MARK: - Needle View

struct NeedleView: View {
    let angle: Double
    let length: CGFloat
    
    @Environment(\.colorScheme) var colorScheme
    
    var body: some View {
        ZStack {
            // Needle shadow
            NeedleShape(length: length)
                .fill(Color.black.opacity(0.2))
                .rotationEffect(.degrees(angle))
                .offset(x: 2, y: 2)
            
            // Main needle
            NeedleShape(length: length)
                .fill(
                    LinearGradient(
                        colors: [
                            Color(red: 0.95, green: 0.25, blue: 0.37),
                            Color(red: 0.85, green: 0.15, blue: 0.27)
                        ],
                        startPoint: .top,
                        endPoint: .bottom
                    )
                )
                .rotationEffect(.degrees(angle))
        }
    }
}

struct NeedleShape: Shape {
    let length: CGFloat
    
    func path(in rect: CGRect) -> Path {
        var path = Path()
        let center = CGPoint(x: rect.midX, y: rect.midY)
        let tipWidth: CGFloat = 4
        let baseWidth: CGFloat = 12
        
        // Needle pointing up (will be rotated)
        path.move(to: CGPoint(x: center.x, y: center.y - length))
        path.addLine(to: CGPoint(x: center.x - tipWidth / 2, y: center.y - length + 15))
        path.addLine(to: CGPoint(x: center.x - baseWidth / 2, y: center.y))
        path.addLine(to: CGPoint(x: center.x + baseWidth / 2, y: center.y))
        path.addLine(to: CGPoint(x: center.x + tipWidth / 2, y: center.y - length + 15))
        path.closeSubpath()
        
        return path
    }
}

// MARK: - Main HbA1c Projection Card

struct HbA1cProjectionCard: View {
    let readings: [GlucoseReading]
    
    @Environment(\.colorScheme) var colorScheme
    @State private var showingDetail = false
    
    private var projection: (value: Double, confidence: Double, daysOfData: Int) {
        HbA1cProjectionCalculator.calculateProjectedHbA1c(from: readings)
    }
    
    private var trend: HbA1cTrend {
        HbA1cProjectionCalculator.calculateTrend(from: readings)
    }
    
    private var zone: HbA1cZone {
        HbA1cZone.zone(for: projection.value)
    }
    
    var body: some View {
        VStack(spacing: 0) {
            // Main card content
            HStack(spacing: 0) {
                // Left side - Speedometer Gauge (35%)
                HbA1cSpeedometerGauge(value: projection.value)
                    .frame(width: UIScreen.main.bounds.width * 0.32)
                    .padding(.leading, 8)
                    .padding(.vertical, 12)
                
                // Right side - Information (65%)
                VStack(alignment: .leading, spacing: 12) {
                    // Header with title and trend badge
                    HStack(alignment: .top) {
                        VStack(alignment: .leading, spacing: 4) {
                            Text("HbA1c Projection")
                                .font(.system(size: 18, weight: .bold))
                                .foregroundColor(colorScheme == .dark ? .white : DesignSystem.Colors.gray80)
                            
                            Text("Based on last \(projection.daysOfData) days")
                                .font(.system(size: 13, weight: .medium))
                                .foregroundColor(colorScheme == .dark ? .white.opacity(0.5) : DesignSystem.Colors.gray60)
                        }
                        
                        Spacer()
                        
                        // Trend badge
                        HStack(spacing: 4) {
                            Image(systemName: trend.icon)
                                .font(.system(size: 12, weight: .semibold))
                            
                            Text(trend.rawValue)
                                .font(.system(size: 12, weight: .semibold))
                        }
                        .foregroundColor(trend.color)
                        .padding(.horizontal, 10)
                        .padding(.vertical, 6)
                        .background(
                            Capsule()
                                .fill(trend.color.opacity(0.15))
                        )
                    }
                    
                    Spacer()
                    
                    // Large value display
                    VStack(alignment: .trailing, spacing: 4) {
                        HStack(alignment: .firstTextBaseline, spacing: 2) {
                            Text(String(format: "%.1f", projection.value))
                                .font(.system(size: 42, weight: .bold, design: .rounded))
                                .foregroundColor(zone.color)
                            
                            Text("%")
                                .font(.system(size: 20, weight: .medium))
                                .foregroundColor(zone.color.opacity(0.7))
                        }
                        
                        Text("Target: 6.5–7.0%")
                            .font(.system(size: 14, weight: .medium))
                            .foregroundColor(colorScheme == .dark ? .white.opacity(0.5) : DesignSystem.Colors.gray60)
                    }
                    .frame(maxWidth: .infinity, alignment: .trailing)
                    
                    // Progress dots
                    HStack(spacing: 6) {
                        ForEach(0..<5) { index in
                            Circle()
                                .fill(progressDotColor(for: index))
                                .frame(width: 10, height: 10)
                        }
                        
                        Spacer()
                    }
                }
                .padding(.horizontal, 16)
                .padding(.vertical, 16)
            }
            
            // Disclaimer footer
            HStack(spacing: 6) {
                Image(systemName: "info.circle")
                    .font(.system(size: 11))
                
                Text("Projection estimate • Not a substitute for lab HbA1c test")
                    .font(.system(size: 11, weight: .regular))
            }
            .foregroundColor(colorScheme == .dark ? .white.opacity(0.4) : DesignSystem.Colors.gray40)
            .frame(maxWidth: .infinity, alignment: .leading)
            .padding(.horizontal, 16)
            .padding(.bottom, 12)
            .padding(.top, 4)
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
                                zone.color.opacity(0.05),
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
        .onTapGesture {
            showingDetail = true
            HapticManager.triggerLightImpact()
        }
        .sheet(isPresented: $showingDetail) {
            HbA1cDetailView(readings: readings)
                .presentationDetents([.medium, .large])
                .presentationDragIndicator(.visible)
        }
    }
    
    private func progressDotColor(for index: Int) -> Color {
        let zoneIndex: Int
        switch zone {
        case .optimal: zoneIndex = 0
        case .target: zoneIndex = 1
        case .elevated: zoneIndex = 2
        case .high: zoneIndex = 3
        }
        
        if index <= zoneIndex {
            return zone.color
        } else {
            return colorScheme == .dark ? Color.white.opacity(0.2) : Color.black.opacity(0.1)
        }
    }
}

// MARK: - HbA1c Detail View

struct HbA1cDetailView: View {
    let readings: [GlucoseReading]
    
    @Environment(\.colorScheme) var colorScheme
    @Environment(\.dismiss) var dismiss
    
    private var projection: (value: Double, confidence: Double, daysOfData: Int) {
        HbA1cProjectionCalculator.calculateProjectedHbA1c(from: readings)
    }
    
    private var trend: HbA1cTrend {
        HbA1cProjectionCalculator.calculateTrend(from: readings)
    }
    
    private var eAG: Double {
        HbA1cProjectionCalculator.hbA1cToEAG(projection.value)
    }
    
    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: 24) {
                    // Main projection display
                    VStack(spacing: 16) {
                        HbA1cSpeedometerGauge(value: projection.value)
                            .frame(height: 200)
                        
                        Text("Projected HbA1c")
                            .font(.system(size: 16, weight: .medium))
                            .foregroundColor(colorScheme == .dark ? .white.opacity(0.6) : DesignSystem.Colors.gray60)
                    }
                    .padding(20)
                    .glassCard(intensity: .medium, cornerRadius: 24)
                    
                    // Stats grid
                    LazyVGrid(columns: [
                        GridItem(.flexible()),
                        GridItem(.flexible())
                    ], spacing: 12) {
                        StatDetailCard(
                            title: "Estimated Avg Glucose",
                            value: String(format: "%.0f", eAG),
                            unit: "mg/dL",
                            icon: "drop.fill",
                            color: HbA1cZone.zone(for: projection.value).color
                        )
                        
                        StatDetailCard(
                            title: "Confidence",
                            value: String(format: "%.0f", projection.confidence * 100),
                            unit: "%",
                            icon: "checkmark.shield.fill",
                            color: Color(red: 0.29, green: 0.53, blue: 0.91)
                        )
                        
                        StatDetailCard(
                            title: "Days of Data",
                            value: "\(projection.daysOfData)",
                            unit: "days",
                            icon: "calendar",
                            color: Color(red: 0.69, green: 0.32, blue: 0.87)
                        )
                        
                        StatDetailCard(
                            title: "Trend",
                            value: trend.rawValue,
                            unit: "",
                            icon: trend.icon,
                            color: trend.color
                        )
                    }
                    
                    // Formula explanation
                    VStack(alignment: .leading, spacing: 12) {
                        Text("How It's Calculated")
                            .font(.system(size: 16, weight: .bold))
                            .foregroundColor(colorScheme == .dark ? .white : DesignSystem.Colors.gray80)
                        
                        VStack(alignment: .leading, spacing: 8) {
                            FormulaRow(
                                title: "NGSP/ADAG Formula",
                                formula: "HbA1c = (eAG + 46.7) / 28.7"
                            )
                            
                            FormulaRow(
                                title: "Weighted Average",
                                formula: "50% last 30d + 30% 30-60d + 20% 60-90d"
                            )
                            
                            FormulaRow(
                                title: "Confidence",
                                formula: "Based on r² = 0.84 (ADAG Study)"
                            )
                        }
                    }
                    .padding(16)
                    .glassCard(intensity: .light, cornerRadius: 20)
                    
                    // Disclaimer
                    HStack(alignment: .top, spacing: 10) {
                        Image(systemName: "exclamationmark.triangle.fill")
                            .font(.system(size: 16))
                            .foregroundColor(Color(red: 0.96, green: 0.79, blue: 0.22))
                        
                        Text("This is an estimate based on your glucose readings. Always consult your healthcare provider and get regular lab HbA1c tests for accurate monitoring.")
                            .font(.system(size: 13, weight: .regular))
                            .foregroundColor(colorScheme == .dark ? .white.opacity(0.7) : DesignSystem.Colors.gray60)
                    }
                    .padding(16)
                    .background(
                        RoundedRectangle(cornerRadius: 16)
                            .fill(Color(red: 0.96, green: 0.79, blue: 0.22).opacity(0.1))
                    )
                }
                .padding(16)
            }
            .background(
                colorScheme == .dark
                    ? Color(red: 0.05, green: 0.05, blue: 0.07)
                    : Color(red: 0.96, green: 0.96, blue: 0.98)
            )
            .navigationTitle("HbA1c Details")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button("Done") {
                        dismiss()
                    }
                }
            }
        }
    }
}

// MARK: - Supporting Views

struct StatDetailCard: View {
    let title: String
    let value: String
    let unit: String
    let icon: String
    let color: Color
    
    @Environment(\.colorScheme) var colorScheme
    
    var body: some View {
        VStack(alignment: .leading, spacing: 10) {
            HStack {
                Image(systemName: icon)
                    .font(.system(size: 14, weight: .semibold))
                    .foregroundColor(color)
                
                Spacer()
            }
            
            VStack(alignment: .leading, spacing: 2) {
                HStack(alignment: .firstTextBaseline, spacing: 2) {
                    Text(value)
                        .font(.system(size: 24, weight: .bold, design: .rounded))
                        .foregroundColor(colorScheme == .dark ? .white : DesignSystem.Colors.gray80)
                    
                    if !unit.isEmpty {
                        Text(unit)
                            .font(.system(size: 12, weight: .medium))
                            .foregroundColor(colorScheme == .dark ? .white.opacity(0.5) : DesignSystem.Colors.gray60)
                    }
                }
                
                Text(title)
                    .font(.system(size: 12, weight: .medium))
                    .foregroundColor(colorScheme == .dark ? .white.opacity(0.5) : DesignSystem.Colors.gray60)
            }
        }
        .padding(14)
        .glassCard(intensity: .light, cornerRadius: 16)
    }
}

struct FormulaRow: View {
    let title: String
    let formula: String
    
    @Environment(\.colorScheme) var colorScheme
    
    var body: some View {
        VStack(alignment: .leading, spacing: 4) {
            Text(title)
                .font(.system(size: 12, weight: .semibold))
                .foregroundColor(colorScheme == .dark ? .white.opacity(0.6) : DesignSystem.Colors.gray60)
            
            Text(formula)
                .font(.system(size: 14, weight: .medium, design: .monospaced))
                .foregroundColor(colorScheme == .dark ? .white.opacity(0.9) : DesignSystem.Colors.gray80)
        }
        .padding(.vertical, 4)
    }
}

// MARK: - Compact HbA1c Cards

struct CompactHbA1cCard: View {
    let readings: [GlucoseReading]
    
    @Environment(\.colorScheme) var colorScheme
    
    private var projection: (value: Double, confidence: Double, daysOfData: Int) {
        HbA1cProjectionCalculator.calculateProjectedHbA1c(from: readings)
    }
    
    private var trend: HbA1cTrend {
        HbA1cProjectionCalculator.calculateTrend(from: readings)
    }
    
    var body: some View {
        HStack(spacing: 12) {
            // Mini gauge indicator
            ZStack {
                Circle()
                    .stroke(
                        HbA1cZone.zone(for: projection.value).color.opacity(0.2),
                        lineWidth: 4
                    )
                    .frame(width: 44, height: 44)
                
                Circle()
                    .trim(from: 0, to: min(projection.value / 12.0, 1.0))
                    .stroke(
                        HbA1cZone.zone(for: projection.value).color,
                        style: StrokeStyle(lineWidth: 4, lineCap: .round)
                    )
                    .frame(width: 44, height: 44)
                    .rotationEffect(.degrees(-90))
                
                Text(String(format: "%.1f", projection.value))
                    .font(.system(size: 12, weight: .bold, design: .rounded))
                    .foregroundColor(HbA1cZone.zone(for: projection.value).color)
            }
            
            VStack(alignment: .leading, spacing: 4) {
                Text("HbA1c")
                    .font(.system(size: 14, weight: .semibold))
                    .foregroundColor(colorScheme == .dark ? .white : DesignSystem.Colors.gray80)
                
                HStack(spacing: 4) {
                    Image(systemName: trend.icon)
                        .font(.system(size: 10, weight: .semibold))
                    
                    Text(trend.rawValue)
                        .font(.system(size: 11, weight: .medium))
                }
                .foregroundColor(trend.color)
            }
            
            Spacer()
            
            Text("Target: 6.5-7.0%")
                .font(.system(size: 10, weight: .medium))
                .foregroundColor(colorScheme == .dark ? .white.opacity(0.4) : DesignSystem.Colors.gray40)
        }
        .padding(12)
        .glassCard(intensity: .light, cornerRadius: 16)
    }
}

// MARK: - Previews

#Preview("HbA1c Projection Card") {
    let sampleReadings = (0..<30).map { i in
        GlucoseReading(
            value: Int.random(in: 100...180),
            mealContext: .fasting,
            timestamp: Date().addingTimeInterval(Double(-i * 3600 * 8)),
            notes: nil
        )
    }
    
    return ScrollView {
        VStack(spacing: 20) {
            HbA1cProjectionCard(readings: sampleReadings)
            
            CompactHbA1cCard(readings: sampleReadings)
        }
        .padding(16)
    }
    .background(Color(red: 0.05, green: 0.05, blue: 0.07))
}

#Preview("Speedometer Gauge") {
    VStack(spacing: 20) {
        HbA1cSpeedometerGauge(value: 7.8)
            .frame(width: 200, height: 200)
        
        HbA1cSpeedometerGauge(value: 6.2)
            .frame(width: 200, height: 200)
        
        HbA1cSpeedometerGauge(value: 9.5)
            .frame(width: 200, height: 200)
    }
    .padding()
    .background(Color(red: 0.05, green: 0.05, blue: 0.07))
}

#Preview("Light Mode") {
    let sampleReadings = (0..<30).map { i in
        GlucoseReading(
            value: Int.random(in: 100...180),
            mealContext: .fasting,
            timestamp: Date().addingTimeInterval(Double(-i * 3600 * 8)),
            notes: nil
        )
    }
    
    return ScrollView {
        VStack(spacing: 20) {
            HbA1cProjectionCard(readings: sampleReadings)
            
            CompactHbA1cCard(readings: sampleReadings)
        }
        .padding(16)
    }
    .background(Color(red: 0.96, green: 0.96, blue: 0.98))
    .preferredColorScheme(.light)
}
