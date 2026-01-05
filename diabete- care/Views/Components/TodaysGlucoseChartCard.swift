//
//  TodaysGlucoseChartCard.swift
//  diabete- care
//
//  Exceptional Glassmorphic Today's Glucose Chart Card
//  Features:
//  - Interactive glucose line chart with Swift Charts
//  - Target zone visualization (70-180 mg/dL)
//  - Tap for details with animated selection
//  - Glassmorphism 2.0 with layered blur (20px base)
//  - Gradient fills and glow effects
//  - Smooth animations and haptic feedback
//  - Light/Dark mode adaptive
//

import SwiftUI
import Charts

// MARK: - Glucose Data Point Model

struct GlucoseDataPoint: Identifiable, Equatable {
    let id = UUID()
    let timestamp: Date
    let value: Double
    
    var hour: Int {
        Calendar.current.component(.hour, from: timestamp)
    }
    
    var timeString: String {
        let formatter = DateFormatter()
        formatter.dateFormat = "h:mm a"
        return formatter.string(from: timestamp)
    }
    
    static func == (lhs: GlucoseDataPoint, rhs: GlucoseDataPoint) -> Bool {
        lhs.id == rhs.id
    }
}

// MARK: - Glucose Chart Zone

enum GlucoseZone {
    case low        // < 70
    case inRange    // 70-180
    case high       // > 180
    
    init(value: Double) {
        if value < 70 {
            self = .low
        } else if value <= 180 {
            self = .inRange
        } else {
            self = .high
        }
    }
    
    var color: Color {
        switch self {
        case .low: return DesignSystem.Colors.glucoseHigh
        case .inRange: return DesignSystem.Colors.glucoseInRange
        case .high: return DesignSystem.Colors.glucoseLow
        }
    }
}

// MARK: - Sample Data Generator

struct GlucoseDataGenerator {
    static func generateTodayData() -> [GlucoseDataPoint] {
        let calendar = Calendar.current
        let now = Date()
        let startOfDay = calendar.startOfDay(for: now)
        
        var dataPoints: [GlucoseDataPoint] = []
        
        // Generate data points every 15 minutes from 6 AM to current time
        var currentTime = calendar.date(byAdding: .hour, value: 6, to: startOfDay)!
        
        // Realistic glucose pattern simulation
        let basePatterns: [(hour: Int, base: Double, variation: Double)] = [
            (6, 95, 15),    // Morning - stable fasting
            (7, 100, 20),   // Slight rise
            (8, 145, 35),   // Breakfast spike
            (9, 165, 30),   // Peak after breakfast
            (10, 130, 25),  // Coming down
            (11, 115, 20),  // Stable
            (12, 120, 20),  // Pre-lunch
            (13, 175, 40),  // Lunch spike
            (14, 155, 30),  // Post-lunch
            (15, 125, 25),  // Coming down
            (16, 110, 20),  // Afternoon stable
            (17, 105, 18),  // Late afternoon
            (18, 135, 30),  // Dinner time
            (19, 160, 35),  // Post-dinner
            (20, 140, 25),  // Evening
            (21, 120, 20),  // Night
            (22, 105, 15),  // Late night
        ]
        
        while currentTime <= now {
            let hour = calendar.component(.hour, from: currentTime)
            
            // Find the base pattern for this hour
            let pattern = basePatterns.first { $0.hour == hour } ?? (hour, 110, 20)
            
            // Add some randomness for realistic data
            let randomVariation = Double.random(in: -pattern.variation...pattern.variation)
            let value = max(55, min(250, pattern.base + randomVariation))
            
            dataPoints.append(GlucoseDataPoint(timestamp: currentTime, value: value))
            
            // Move forward 15 minutes
            currentTime = calendar.date(byAdding: .minute, value: 15, to: currentTime)!
        }
        
        return dataPoints
    }
}

// MARK: - Interactive Chart Content View

struct GlucoseChartContent: View {
    let dataPoints: [GlucoseDataPoint]
    @Binding var selectedPoint: GlucoseDataPoint?
    @Binding var selectedLocation: CGPoint?
    
    @Environment(\.colorScheme) var colorScheme
    
    private let targetLow: Double = 70
    private let targetHigh: Double = 180
    
    var body: some View {
        Chart {
            // Target zone band
            RectangleMark(
                xStart: .value("Start", dataPoints.first?.timestamp ?? Date()),
                xEnd: .value("End", dataPoints.last?.timestamp ?? Date()),
                yStart: .value("Low", targetLow),
                yEnd: .value("High", targetHigh)
            )
            .foregroundStyle(
                LinearGradient(
                    colors: [
                        DesignSystem.Colors.glucoseInRange.opacity(0.15),
                        DesignSystem.Colors.glucoseInRange.opacity(0.08)
                    ],
                    startPoint: .top,
                    endPoint: .bottom
                )
            )
            
            // Target zone lines
            RuleMark(y: .value("Target High", targetHigh))
                .foregroundStyle(DesignSystem.Colors.glucoseInRange.opacity(0.5))
                .lineStyle(StrokeStyle(lineWidth: 1, dash: [5, 5]))
            
            RuleMark(y: .value("Target Low", targetLow))
                .foregroundStyle(DesignSystem.Colors.glucoseInRange.opacity(0.5))
                .lineStyle(StrokeStyle(lineWidth: 1, dash: [5, 5]))
            
            // Glucose line with gradient area
            ForEach(dataPoints) { point in
                AreaMark(
                    x: .value("Time", point.timestamp),
                    yStart: .value("Baseline", 50),
                    yEnd: .value("Glucose", point.value)
                )
                .foregroundStyle(
                    LinearGradient(
                        colors: [
                            glucoseLineColor.opacity(0.35),
                            glucoseLineColor.opacity(0.05),
                            Color.clear
                        ],
                        startPoint: .top,
                        endPoint: .bottom
                    )
                )
                .interpolationMethod(.catmullRom)
            }
            
            // Main glucose line
            ForEach(dataPoints) { point in
                LineMark(
                    x: .value("Time", point.timestamp),
                    y: .value("Glucose", point.value)
                )
                .foregroundStyle(
                    LinearGradient(
                        colors: [
                            glucoseLineColor,
                            glucoseLineColor.opacity(0.8)
                        ],
                        startPoint: .leading,
                        endPoint: .trailing
                    )
                )
                .lineStyle(StrokeStyle(lineWidth: 2.5, lineCap: .round, lineJoin: .round))
                .interpolationMethod(.catmullRom)
                .shadow(color: glucoseLineColor.opacity(0.5), radius: 4, x: 0, y: 2)
            }
            
            // Selection indicator
            if let selected = selectedPoint {
                PointMark(
                    x: .value("Time", selected.timestamp),
                    y: .value("Glucose", selected.value)
                )
                .foregroundStyle(GlucoseZone(value: selected.value).color)
                .symbolSize(150)
                .annotation(position: .top, spacing: 8) {
                    SelectionAnnotation(point: selected)
                }
                
                // Vertical selection line
                RuleMark(x: .value("Selected", selected.timestamp))
                    .foregroundStyle(DesignSystem.Colors.divider)
                    .lineStyle(StrokeStyle(lineWidth: 1, dash: [4, 4]))
            }
        }
        .chartXAxis {
            AxisMarks(values: .stride(by: .hour, count: 3)) { value in
                AxisGridLine(stroke: StrokeStyle(lineWidth: 0.5))
                    .foregroundStyle(DesignSystem.Colors.divider)
                AxisValueLabel {
                    if let date = value.as(Date.self) {
                        Text(formatAxisTime(date))
                            .font(DesignSystem.Typography.smallCaption)
                            .foregroundStyle(DesignSystem.Colors.textTertiary)
                    }
                }
            }
        }
        .chartYAxis {
            AxisMarks(values: [50, 70, 120, 180, 250]) { value in
                AxisGridLine(stroke: StrokeStyle(lineWidth: 0.5))
                    .foregroundStyle(DesignSystem.Colors.divider)
                AxisValueLabel {
                    if let intValue = value.as(Double.self) {
                        Text("\(Int(intValue))")
                            .font(DesignSystem.Typography.smallCaption)
                            .foregroundStyle(DesignSystem.Colors.textTertiary)
                    }
                }
            }
        }
        .chartYScale(domain: 50...250)
        .chartOverlay { proxy in
            GeometryReader { geometry in
                Rectangle()
                    .fill(Color.clear)
                    .contentShape(Rectangle())
                    .gesture(
                        DragGesture(minimumDistance: 0)
                            .onChanged { value in
                                handleChartInteraction(at: value.location, proxy: proxy, geometry: geometry)
                            }
                            .onEnded { _ in
                                // Keep selection visible for a moment
                                DispatchQueue.main.asyncAfter(deadline: .now() + 2.0) {
                                    withAnimation(.easeOut(duration: 0.3)) {
                                        selectedPoint = nil
                                        selectedLocation = nil
                                    }
                                }
                            }
                    )
            }
        }
    }
    
    private var glucoseLineColor: Color {
        if let lastPoint = dataPoints.last {
            return GlucoseZone(value: lastPoint.value).color
        }
        return DesignSystem.Colors.glucoseInRange
    }
    
    private func formatAxisTime(_ date: Date) -> String {
        let hour = Calendar.current.component(.hour, from: date)
        if hour == 0 {
            return "12AM"
        } else if hour == 12 {
            return "12PM"
        } else if hour > 12 {
            return "\(hour - 12)PM"
        } else {
            return "\(hour)AM"
        }
    }
    
    private func handleChartInteraction(at location: CGPoint, proxy: ChartProxy, geometry: GeometryProxy) {
        let xPosition = location.x - geometry[proxy.plotFrame!].origin.x
        
        guard let date: Date = proxy.value(atX: xPosition) else { return }
        
        // Find the closest data point
        let closest = dataPoints.min { abs($0.timestamp.timeIntervalSince(date)) < abs($1.timestamp.timeIntervalSince(date)) }
        
        if let closest = closest {
            // Haptic feedback on selection change
            if selectedPoint?.id != closest.id {
                let impactFeedback = UIImpactFeedbackGenerator(style: .light)
                impactFeedback.impactOccurred()
            }
            
            withAnimation(.easeInOut(duration: 0.15)) {
                selectedPoint = closest
                selectedLocation = location
            }
        }
    }
}

// MARK: - Selection Annotation View

struct SelectionAnnotation: View {
    let point: GlucoseDataPoint
    
    @Environment(\.colorScheme) var colorScheme
    
    var body: some View {
        VStack(spacing: 4) {
            Text("\(Int(point.value))")
                .font(.system(size: 18, weight: .bold, design: .rounded))
                .foregroundColor(colorScheme == .dark ? .white : DesignSystem.Colors.gray80)
            
            Text("mg/dL")
                .font(.system(size: 10, weight: .medium))
                .foregroundColor(colorScheme == .dark ? .white.opacity(0.6) : DesignSystem.Colors.gray60)
            
            Text(point.timeString)
                .font(.system(size: 10, weight: .medium))
                .foregroundColor(GlucoseZone(value: point.value).color)
        }
        .padding(.horizontal, 12)
        .padding(.vertical, 8)
        .background(
            RoundedRectangle(cornerRadius: 12)
                .fill(
                    colorScheme == .dark
                        ? Color(red: 0.12, green: 0.12, blue: 0.14)
                        : Color.white
                )
                .shadow(color: Color.black.opacity(0.15), radius: 8, x: 0, y: 4)
        )
        .overlay(
            RoundedRectangle(cornerRadius: 12)
                .stroke(
                    GlucoseZone(value: point.value).color.opacity(0.5),
                    lineWidth: 1
                )
        )
    }
}

// MARK: - Chart Header View

struct ChartHeaderView: View {
    let timeInRange: Int
    let averageGlucose: Int
    
    @Environment(\.colorScheme) var colorScheme
    
    var body: some View {
        HStack {
            VStack(alignment: .leading, spacing: 4) {
                Text("Today's Glucose")
                    .font(.system(size: 18, weight: .bold))
                    .foregroundColor(colorScheme == .dark ? .white : DesignSystem.Colors.gray80)
                
                HStack(spacing: 12) {
                    // Time in range
                    HStack(spacing: 4) {
                        Circle()
                            .fill(Color(red: 0.20, green: 0.78, blue: 0.35))
                            .frame(width: 8, height: 8)
                        
                        Text("\(timeInRange)% in range")
                            .font(.system(size: 12, weight: .medium))
                            .foregroundColor(colorScheme == .dark ? .white.opacity(0.6) : DesignSystem.Colors.gray60)
                    }
                    
                    // Average
                    Text("Avg: \(averageGlucose) mg/dL")
                        .font(.system(size: 12, weight: .medium))
                        .foregroundColor(colorScheme == .dark ? .white.opacity(0.6) : DesignSystem.Colors.gray60)
                }
            }
            
            Spacer()
            
            // Target zone legend
            VStack(alignment: .trailing, spacing: 4) {
                Text("Target Zone")
                    .font(.system(size: 10, weight: .medium))
                    .foregroundColor(colorScheme == .dark ? .white.opacity(0.5) : DesignSystem.Colors.gray40)
                
                Text("70-180")
                    .font(.system(size: 14, weight: .semibold))
                    .foregroundColor(Color(red: 0.20, green: 0.78, blue: 0.35))
            }
        }
    }
}

// MARK: - Chart Footer View

struct ChartFooterView: View {
    let dataPoints: [GlucoseDataPoint]
    
    @Environment(\.colorScheme) var colorScheme
    
    private var lowReadings: Int {
        dataPoints.filter { $0.value < 70 }.count
    }
    
    private var highReadings: Int {
        dataPoints.filter { $0.value > 180 }.count
    }
    
    var body: some View {
        HStack(spacing: 20) {
            // Low readings
            HStack(spacing: 6) {
                Circle()
                    .fill(Color(red: 1.0, green: 0.58, blue: 0.0))
                    .frame(width: 8, height: 8)
                
                Text("\(lowReadings) low")
                    .font(.system(size: 11, weight: .medium))
                    .foregroundColor(colorScheme == .dark ? .white.opacity(0.6) : DesignSystem.Colors.gray60)
            }
            
            // High readings
            HStack(spacing: 6) {
                Circle()
                    .fill(Color(red: 1.0, green: 0.23, blue: 0.19))
                    .frame(width: 8, height: 8)
                
                Text("\(highReadings) high")
                    .font(.system(size: 11, weight: .medium))
                    .foregroundColor(colorScheme == .dark ? .white.opacity(0.6) : DesignSystem.Colors.gray60)
            }
            
            Spacer()
            
            // Tap hint
            HStack(spacing: 4) {
                Image(systemName: "hand.tap")
                    .font(.system(size: 10, weight: .medium))
                
                Text("Tap for details")
                    .font(.system(size: 10, weight: .medium))
            }
            .foregroundColor(colorScheme == .dark ? .white.opacity(0.4) : DesignSystem.Colors.gray40)
        }
    }
}

// MARK: - Glassmorphic Background

struct GlassmorphicChartBackground: View {
    @Environment(\.colorScheme) var colorScheme
    
    var body: some View {
        ZStack {
            // Base glass layer
            RoundedRectangle(cornerRadius: 24)
                .fill(
                    colorScheme == .dark
                        ? Color.white.opacity(0.05)
                        : Color.white.opacity(0.9)
                )
            
            // Inner glow
            RoundedRectangle(cornerRadius: 24)
                .fill(
                    colorScheme == .dark
                        ? LinearGradient(
                            colors: [
                                Color.white.opacity(0.08),
                                Color.white.opacity(0.02),
                                Color.clear
                            ],
                            startPoint: .topLeading,
                            endPoint: .bottomTrailing
                        )
                        : LinearGradient(
                            colors: [
                                Color.white.opacity(0.9),
                                Color.white.opacity(0.7)
                            ],
                            startPoint: .top,
                            endPoint: .bottom
                        )
                )
            
            // Blur simulation for dark mode
            if colorScheme == .dark {
                RoundedRectangle(cornerRadius: 24)
                    .fill(Color(red: 0.1, green: 0.1, blue: 0.12).opacity(0.85))
            }
        }
        .overlay(
            RoundedRectangle(cornerRadius: 24)
                .stroke(
                    LinearGradient(
                        colors: [
                            colorScheme == .dark
                                ? Color.white.opacity(0.15)
                                : Color.black.opacity(0.08),
                            colorScheme == .dark
                                ? Color.white.opacity(0.05)
                                : Color.black.opacity(0.02)
                        ],
                        startPoint: .topLeading,
                        endPoint: .bottomTrailing
                    ),
                    lineWidth: 1
                )
        )
        .shadow(
            color: colorScheme == .dark
                ? Color.black.opacity(0.4)
                : Color.black.opacity(0.08),
            radius: 20,
            x: 0,
            y: 10
        )
        .shadow(
            color: colorScheme == .dark
                ? Color.black.opacity(0.2)
                : Color.black.opacity(0.04),
            radius: 40,
            x: 0,
            y: 20
        )
    }
}

// MARK: - Main Today's Glucose Chart Card

struct TodaysGlucoseChartCard: View {
    @State private var dataPoints: [GlucoseDataPoint] = []
    @State private var selectedPoint: GlucoseDataPoint?
    @State private var selectedLocation: CGPoint?
    @State private var isLoaded = false
    
    @Environment(\.colorScheme) var colorScheme
    
    private var timeInRange: Int {
        guard !dataPoints.isEmpty else { return 0 }
        let inRangeCount = dataPoints.filter { $0.value >= 70 && $0.value <= 180 }.count
        return Int(Double(inRangeCount) / Double(dataPoints.count) * 100)
    }
    
    private var averageGlucose: Int {
        guard !dataPoints.isEmpty else { return 0 }
        let sum = dataPoints.reduce(0) { $0 + $1.value }
        return Int(sum / Double(dataPoints.count))
    }
    
    var body: some View {
        VStack(spacing: 16) {
            // Header
            ChartHeaderView(
                timeInRange: timeInRange,
                averageGlucose: averageGlucose
            )
            
            // Chart
            if !dataPoints.isEmpty {
                GlucoseChartContent(
                    dataPoints: dataPoints,
                    selectedPoint: $selectedPoint,
                    selectedLocation: $selectedLocation
                )
                .frame(height: 180)
                .opacity(isLoaded ? 1 : 0)
                .animation(.easeIn(duration: 0.5), value: isLoaded)
            } else {
                // Loading state
                ZStack {
                    RoundedRectangle(cornerRadius: 12)
                        .fill(
                            colorScheme == .dark
                                ? Color.white.opacity(0.03)
                                : Color.black.opacity(0.03)
                        )
                        .frame(height: 180)
                    
                    ProgressView()
                        .tint(colorScheme == .dark ? .white : DesignSystem.Colors.gray60)
                }
            }
            
            // Footer
            ChartFooterView(dataPoints: dataPoints)
        }
        .padding(20)
        .background(GlassmorphicChartBackground())
        .onAppear {
            loadData()
        }
    }
    
    private func loadData() {
        // Simulate data loading with slight delay for animation
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.3) {
            withAnimation {
                dataPoints = GlucoseDataGenerator.generateTodayData()
            }
            
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.1) {
                isLoaded = true
            }
        }
    }
}

// MARK: - Compact Variant

struct CompactGlucoseChartCard: View {
    let dataPoints: [GlucoseDataPoint]
    
    @Environment(\.colorScheme) var colorScheme
    
    private var timeInRange: Int {
        guard !dataPoints.isEmpty else { return 0 }
        let inRangeCount = dataPoints.filter { $0.value >= 70 && $0.value <= 180 }.count
        return Int(Double(inRangeCount) / Double(dataPoints.count) * 100)
    }
    
    var body: some View {
        VStack(spacing: 12) {
            // Header
            HStack {
                Text("Today's Glucose")
                    .font(.system(size: 14, weight: .semibold))
                    .foregroundColor(colorScheme == .dark ? .white : DesignSystem.Colors.gray80)
                
                Spacer()
                
                Text("\(timeInRange)% in range")
                    .font(.system(size: 12, weight: .medium))
                    .foregroundColor(Color(red: 0.20, green: 0.78, blue: 0.35))
            }
            
            // Mini chart
            Chart(dataPoints) { point in
                LineMark(
                    x: .value("Time", point.timestamp),
                    y: .value("Glucose", point.value)
                )
                .foregroundStyle(Color(red: 0.20, green: 0.78, blue: 0.35))
                .lineStyle(StrokeStyle(lineWidth: 2, lineCap: .round))
                .interpolationMethod(.catmullRom)
                
                AreaMark(
                    x: .value("Time", point.timestamp),
                    yStart: .value("Baseline", 50),
                    yEnd: .value("Glucose", point.value)
                )
                .foregroundStyle(
                    LinearGradient(
                        colors: [
                            Color(red: 0.20, green: 0.78, blue: 0.35).opacity(0.3),
                            Color.clear
                        ],
                        startPoint: .top,
                        endPoint: .bottom
                    )
                )
                .interpolationMethod(.catmullRom)
            }
            .chartXAxis(.hidden)
            .chartYAxis(.hidden)
            .chartYScale(domain: 50...250)
            .frame(height: 60)
        }
        .padding(16)
        .background(
            RoundedRectangle(cornerRadius: 16)
                .fill(
                    colorScheme == .dark
                        ? Color.white.opacity(0.05)
                        : Color.white
                )
                .shadow(
                    color: Color.black.opacity(0.08),
                    radius: 8,
                    x: 0,
                    y: 4
                )
        )
        .overlay(
            RoundedRectangle(cornerRadius: 16)
                .stroke(
                    colorScheme == .dark
                        ? Color.white.opacity(0.08)
                        : Color.black.opacity(0.05),
                    lineWidth: 1
                )
        )
    }
}

// MARK: - Enhanced Today's Glucose Chart with Time Filters

struct EnhancedTodaysGlucoseChartCard: View {
    @State private var dataPoints: [GlucoseDataPoint] = []
    @State private var selectedPoint: GlucoseDataPoint?
    @State private var selectedLocation: CGPoint?
    @State private var isLoaded = false
    @State private var selectedTimeRange: TimeRange = .today
    @State private var glowIntensity: Double = 0.3
    
    @Environment(\.colorScheme) var colorScheme
    
    enum TimeRange: String, CaseIterable {
        case threeHours = "3H"
        case sixHours = "6H"
        case twelveHours = "12H"
        case today = "24H"
        
        var hours: Int {
            switch self {
            case .threeHours: return 3
            case .sixHours: return 6
            case .twelveHours: return 12
            case .today: return 24
            }
        }
    }
    
    private var filteredDataPoints: [GlucoseDataPoint] {
        let cutoffTime = Calendar.current.date(byAdding: .hour, value: -selectedTimeRange.hours, to: Date())!
        return dataPoints.filter { $0.timestamp >= cutoffTime }
    }
    
    private var timeInRange: Int {
        guard !filteredDataPoints.isEmpty else { return 0 }
        let inRangeCount = filteredDataPoints.filter { $0.value >= 70 && $0.value <= 180 }.count
        return Int(Double(inRangeCount) / Double(filteredDataPoints.count) * 100)
    }
    
    private var averageGlucose: Int {
        guard !filteredDataPoints.isEmpty else { return 0 }
        let sum = filteredDataPoints.reduce(0) { $0 + $1.value }
        return Int(sum / Double(filteredDataPoints.count))
    }
    
    private var currentStatus: GlucoseZone {
        if let lastPoint = filteredDataPoints.last {
            return GlucoseZone(value: lastPoint.value)
        }
        return .inRange
    }
    
    var body: some View {
        VStack(spacing: 16) {
            // Header with animated glow
            HStack {
                VStack(alignment: .leading, spacing: 4) {
                    Text("Today's Glucose")
                        .font(.system(size: 18, weight: .bold))
                        .foregroundColor(colorScheme == .dark ? .white : DesignSystem.Colors.gray80)
                    
                    HStack(spacing: 12) {
                        // Time in range with glow
                        HStack(spacing: 4) {
                            Circle()
                                .fill(Color(red: 0.20, green: 0.78, blue: 0.35))
                                .frame(width: 8, height: 8)
                                .shadow(color: Color(red: 0.20, green: 0.78, blue: 0.35).opacity(glowIntensity), radius: 4, x: 0, y: 0)
                            
                            Text("\(timeInRange)% in range")
                                .font(.system(size: 12, weight: .medium))
                                .foregroundColor(colorScheme == .dark ? .white.opacity(0.6) : DesignSystem.Colors.gray60)
                        }
                        
                        Text("Avg: \(averageGlucose) mg/dL")
                            .font(.system(size: 12, weight: .medium))
                            .foregroundColor(colorScheme == .dark ? .white.opacity(0.6) : DesignSystem.Colors.gray60)
                    }
                }
                
                Spacer()
                
                // Target zone badge
                VStack(alignment: .trailing, spacing: 2) {
                    Text("Target Zone")
                        .font(.system(size: 10, weight: .medium))
                        .foregroundColor(colorScheme == .dark ? .white.opacity(0.5) : DesignSystem.Colors.gray40)
                    
                    HStack(spacing: 2) {
                        Text("70")
                            .font(.system(size: 12, weight: .semibold))
                        Text("-")
                            .font(.system(size: 10, weight: .regular))
                        Text("180")
                            .font(.system(size: 12, weight: .semibold))
                    }
                    .foregroundColor(Color(red: 0.20, green: 0.78, blue: 0.35))
                }
            }
            
            // Time range filter pills
            TimeRangeFilterPills(selectedRange: $selectedTimeRange)
            
            // Chart with glow overlay
            ZStack {
                if !filteredDataPoints.isEmpty {
                    GlucoseChartContent(
                        dataPoints: filteredDataPoints,
                        selectedPoint: $selectedPoint,
                        selectedLocation: $selectedLocation
                    )
                    .frame(height: 180)
                    .opacity(isLoaded ? 1 : 0)
                    .animation(.easeIn(duration: 0.5), value: isLoaded)
                    
                    // Subtle glow overlay based on current status
                    RoundedRectangle(cornerRadius: 12)
                        .fill(
                            RadialGradient(
                                colors: [
                                    currentStatus.color.opacity(glowIntensity * 0.1),
                                    Color.clear
                                ],
                                center: .bottom,
                                startRadius: 0,
                                endRadius: 200
                            )
                        )
                        .allowsHitTesting(false)
                } else {
                    // Loading state
                    ZStack {
                        RoundedRectangle(cornerRadius: 12)
                            .fill(
                                colorScheme == .dark
                                    ? Color.white.opacity(0.03)
                                    : Color.black.opacity(0.03)
                            )
                            .frame(height: 180)
                        
                        ProgressView()
                            .tint(colorScheme == .dark ? .white : DesignSystem.Colors.gray60)
                    }
                }
            }
            
            // Footer
            ChartFooterView(dataPoints: filteredDataPoints)
        }
        .padding(20)
        .background(EnhancedGlassmorphicBackground(accentColor: currentStatus.color))
        .onAppear {
            loadData()
            startGlowAnimation()
        }
    }
    
    private func loadData() {
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.3) {
            withAnimation {
                dataPoints = GlucoseDataGenerator.generateTodayData()
            }
            
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.1) {
                isLoaded = true
            }
        }
    }
    
    private func startGlowAnimation() {
        withAnimation(
            Animation
                .easeInOut(duration: 2.5)
                .repeatForever(autoreverses: true)
        ) {
            glowIntensity = 0.6
        }
    }
}

// MARK: - Time Range Filter Pills

struct TimeRangeFilterPills: View {
    @Binding var selectedRange: EnhancedTodaysGlucoseChartCard.TimeRange
    
    @Environment(\.colorScheme) var colorScheme
    
    var body: some View {
        HStack(spacing: 8) {
            ForEach(EnhancedTodaysGlucoseChartCard.TimeRange.allCases, id: \.self) { range in
                TimeRangePill(
                    title: range.rawValue,
                    isSelected: selectedRange == range,
                    action: {
                        let impactFeedback = UIImpactFeedbackGenerator(style: .light)
                        impactFeedback.impactOccurred()
                        
                        withAnimation(.easeInOut(duration: 0.2)) {
                            selectedRange = range
                        }
                    }
                )
            }
            
            Spacer()
        }
    }
}

struct TimeRangePill: View {
    let title: String
    let isSelected: Bool
    let action: () -> Void
    
    @Environment(\.colorScheme) var colorScheme
    
    var body: some View {
        Button(action: action) {
            Text(title)
                .font(.system(size: 12, weight: isSelected ? .semibold : .medium))
                .foregroundColor(
                    isSelected
                        ? (colorScheme == .dark ? .white : .white)
                        : (colorScheme == .dark ? .white.opacity(0.6) : DesignSystem.Colors.gray60)
                )
                .padding(.horizontal, 14)
                .padding(.vertical, 6)
                .background(
                    Capsule()
                        .fill(
                            isSelected
                                ? Color(red: 0.20, green: 0.78, blue: 0.35)
                                : (colorScheme == .dark
                                    ? Color.white.opacity(0.08)
                                    : Color.black.opacity(0.05))
                        )
                )
                .overlay(
                    Capsule()
                        .stroke(
                            isSelected
                                ? Color.clear
                                : (colorScheme == .dark
                                    ? Color.white.opacity(0.1)
                                    : Color.black.opacity(0.08)),
                            lineWidth: 1
                        )
                )
        }
        .buttonStyle(PlainButtonStyle())
        .scaleEffect(isSelected ? 1.0 : 0.98)
        .animation(.easeInOut(duration: 0.15), value: isSelected)
    }
}

// MARK: - Enhanced Glassmorphic Background with Accent

struct EnhancedGlassmorphicBackground: View {
    let accentColor: Color
    
    @Environment(\.colorScheme) var colorScheme
    @State private var gradientOffset: CGFloat = 0
    
    var body: some View {
        ZStack {
            // Base glass layer
            RoundedRectangle(cornerRadius: 24)
                .fill(
                    colorScheme == .dark
                        ? Color.white.opacity(0.05)
                        : Color.white.opacity(0.9)
                )
            
            // Animated accent gradient
            RoundedRectangle(cornerRadius: 24)
                .fill(
                    LinearGradient(
                        colors: [
                            accentColor.opacity(colorScheme == .dark ? 0.08 : 0.05),
                            Color.clear,
                            Color.clear,
                            accentColor.opacity(colorScheme == .dark ? 0.04 : 0.02)
                        ],
                        startPoint: UnitPoint(x: gradientOffset, y: 0),
                        endPoint: UnitPoint(x: 1 - gradientOffset, y: 1)
                    )
                )
            
            // Inner surface
            if colorScheme == .dark {
                RoundedRectangle(cornerRadius: 24)
                    .fill(Color(red: 0.1, green: 0.1, blue: 0.12).opacity(0.85))
            }
            
            // Top edge highlight
            VStack {
                RoundedRectangle(cornerRadius: 24)
                    .fill(
                        LinearGradient(
                            colors: [
                                colorScheme == .dark
                                    ? Color.white.opacity(0.1)
                                    : Color.white.opacity(0.8),
                                Color.clear
                            ],
                            startPoint: .top,
                            endPoint: .center
                        )
                    )
                    .frame(height: 100)
                
                Spacer()
            }
            .clipShape(RoundedRectangle(cornerRadius: 24))
        }
        .overlay(
            RoundedRectangle(cornerRadius: 24)
                .stroke(
                    LinearGradient(
                        colors: [
                            colorScheme == .dark
                                ? Color.white.opacity(0.15)
                                : Color.black.opacity(0.08),
                            colorScheme == .dark
                                ? Color.white.opacity(0.05)
                                : Color.black.opacity(0.02),
                            colorScheme == .dark
                                ? accentColor.opacity(0.15)
                                : accentColor.opacity(0.1)
                        ],
                        startPoint: .topLeading,
                        endPoint: .bottomTrailing
                    ),
                    lineWidth: 1
                )
        )
        .shadow(
            color: colorScheme == .dark
                ? Color.black.opacity(0.4)
                : Color.black.opacity(0.08),
            radius: 20,
            x: 0,
            y: 10
        )
        .shadow(
            color: accentColor.opacity(colorScheme == .dark ? 0.15 : 0.08),
            radius: 30,
            x: 0,
            y: 15
        )
        .onAppear {
            withAnimation(
                Animation
                    .easeInOut(duration: 4.0)
                    .repeatForever(autoreverses: true)
            ) {
                gradientOffset = 0.3
            }
        }
    }
}

// MARK: - Previews

#Preview("Today's Glucose Chart - Dark") {
    ScrollView {
        VStack(spacing: 20) {
            TodaysGlucoseChartCard()
                .padding(.horizontal, 16)
        }
        .padding(.vertical, 20)
    }
    .background(Color(red: 0.02, green: 0.02, blue: 0.04))
    .preferredColorScheme(.dark)
}

#Preview("Today's Glucose Chart - Light") {
    ScrollView {
        VStack(spacing: 20) {
            TodaysGlucoseChartCard()
                .padding(.horizontal, 16)
        }
        .padding(.vertical, 20)
    }
    .background(Color(red: 0.96, green: 0.96, blue: 0.98))
    .preferredColorScheme(.light)
}

#Preview("Compact Chart - Dark") {
    ScrollView {
        VStack(spacing: 20) {
            CompactGlucoseChartCard(
                dataPoints: GlucoseDataGenerator.generateTodayData()
            )
            .padding(.horizontal, 16)
        }
        .padding(.vertical, 20)
    }
    .background(Color(red: 0.02, green: 0.02, blue: 0.04))
    .preferredColorScheme(.dark)
}

#Preview("Full Home Context - Dark") {
    ScrollView {
        VStack(spacing: 20) {
            // Simulated Aurora Hero Card placeholder
            RoundedRectangle(cornerRadius: 28)
                .fill(Color.white.opacity(0.05))
                .frame(height: 320)
                .overlay(
                    Text("Aurora Hero Card")
                        .foregroundColor(.white.opacity(0.3))
                )
            
            // Today's Glucose Chart
            TodaysGlucoseChartCard()
        }
        .padding(.horizontal, 16)
        .padding(.vertical, 20)
    }
    .background(Color(red: 0.02, green: 0.02, blue: 0.04))
    .preferredColorScheme(.dark)
}

#Preview("Enhanced Chart - Dark") {
    ScrollView {
        VStack(spacing: 20) {
            EnhancedTodaysGlucoseChartCard()
                .padding(.horizontal, 16)
        }
        .padding(.vertical, 20)
    }
    .background(Color(red: 0.02, green: 0.02, blue: 0.04))
    .preferredColorScheme(.dark)
}

#Preview("Enhanced Chart - Light") {
    ScrollView {
        VStack(spacing: 20) {
            EnhancedTodaysGlucoseChartCard()
                .padding(.horizontal, 16)
        }
        .padding(.vertical, 20)
    }
    .background(Color(red: 0.96, green: 0.96, blue: 0.98))
    .preferredColorScheme(.light)
}
