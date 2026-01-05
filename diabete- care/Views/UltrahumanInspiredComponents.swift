//
//  UltrahumanInspiredComponents.swift
//  diabete- care
//
//  UI components inspired by Ultrahuman M1 design patterns
//  Adapted for diabetes care app features
//

import SwiftUI

// MARK: - Circular Metric Visualization

struct CircularMetricView: View {
    let value: Double
    let maxValue: Double
    let unit: String
    let label: String
    let color: Color
    let size: CGFloat
    
    init(value: Double, maxValue: Double, unit: String, label: String, color: Color = DesignSystem.Colors.brandPrimary, size: CGFloat = 200) {
        self.value = value
        self.maxValue = maxValue
        self.unit = unit
        self.label = label
        self.color = color
        self.size = size
    }
    
    private var progress: CGFloat {
        min(CGFloat(value / maxValue), 1.0)
    }
    
    var body: some View {
        ZStack {
            // Background circle
            Circle()
                .stroke(DesignSystem.Colors.gray30.opacity(0.3), lineWidth: size * 0.1)
            
            // Progress arc
            Circle()
                .trim(from: 0, to: progress)
                .stroke(
                    color,
                    style: StrokeStyle(
                        lineWidth: size * 0.1,
                        lineCap: .round
                    )
                )
                .rotationEffect(.degrees(-90))
                .animation(.spring(response: 0.6, dampingFraction: 0.8), value: progress)
            
            // Center content
            VStack(spacing: 4) {
                Text("\(Int(value))")
                    .font(.system(size: size * 0.24, weight: .bold, design: .rounded))
                    .foregroundColor(DesignSystem.Colors.gray80)
                
                Text(unit)
                    .font(.system(size: size * 0.09, weight: .medium))
                    .foregroundColor(DesignSystem.Colors.gray60)
                
                Text(label)
                    .font(.system(size: size * 0.07, weight: .regular))
                    .foregroundColor(DesignSystem.Colors.gray60)
            }
        }
        .frame(width: size, height: size)
    }
}

// MARK: - Range Indicator with Value Bubble

struct GlucoseRangeIndicatorView: View {
    let currentValue: Double
    let minValue: Double
    let maxValue: Double
    let optimalRange: ClosedRange<Double>
    let unit: String
    
    private var normalizedPosition: CGFloat {
        let range = maxValue - minValue
        guard range > 0 else { return 0.5 }
        let clamped = min(max(currentValue, minValue), maxValue)
        return CGFloat((clamped - minValue) / range)
    }
    
    private var statusColor: Color {
        if optimalRange.contains(currentValue) {
            return DesignSystem.Colors.success
        } else if currentValue < optimalRange.lowerBound {
            return DesignSystem.Colors.warning
        } else {
            return DesignSystem.Colors.destructive
        }
    }
    
    var body: some View {
        VStack(spacing: 12) {
            // Value bubble with connector
            GeometryReader { geometry in
                let bubbleX = normalizedPosition * geometry.size.width
                
                VStack(spacing: 0) {
                    // Value bubble
                    Text("\(String(format: "%.1f", currentValue)) \(unit)")
                        .font(.system(size: 16, weight: .semibold))
                        .foregroundColor(.white)
                        .padding(.horizontal, 12)
                        .padding(.vertical, 8)
                        .background(statusColor)
                        .cornerRadius(12)
                        .shadow(color: statusColor.opacity(0.3), radius: 8, x: 0, y: 4)
                        .offset(x: bubbleX - 60, y: 0) // Center bubble over position
                    
                    // Dashed connector line
                    Path { path in
                        let lineX = normalizedPosition * geometry.size.width
                        path.move(to: CGPoint(x: lineX, y: 28))
                        path.addLine(to: CGPoint(x: lineX, y: 48))
                    }
                    .stroke(style: StrokeStyle(lineWidth: 2, dash: [4, 4]))
                    .foregroundColor(statusColor.opacity(0.5))
                }
            }
            .frame(height: 48)
            
            // Segmented bar
            GeometryReader { geometry in
                let width = geometry.size.width
                let lowWidth = optimalRange.lowerBound > minValue ?
                    width * CGFloat((optimalRange.lowerBound - minValue) / (maxValue - minValue)) : 0
                let optimalWidth = width * CGFloat((optimalRange.upperBound - optimalRange.lowerBound) / (maxValue - minValue))
                let highWidth = optimalRange.upperBound < maxValue ?
                    width * CGFloat((maxValue - optimalRange.upperBound) / (maxValue - minValue)) : 0
                
                HStack(spacing: 0) {
                    // Low range (warning - yellow)
                    if lowWidth > 0 {
                        Rectangle()
                            .fill(
                                LinearGradient(
                                    colors: [DesignSystem.Colors.warning.opacity(0.6), DesignSystem.Colors.warning],
                                    startPoint: .leading,
                                    endPoint: .trailing
                                )
                            )
                            .frame(width: lowWidth)
                    }
                    
                    // Optimal range (green)
                    Rectangle()
                        .fill(
                            LinearGradient(
                                colors: [DesignSystem.Colors.success.opacity(0.8), DesignSystem.Colors.success],
                                startPoint: .leading,
                                endPoint: .trailing
                            )
                        )
                        .frame(width: optimalWidth)
                    
                    // High range (red)
                    if highWidth > 0 {
                        Rectangle()
                            .fill(
                                LinearGradient(
                                    colors: [DesignSystem.Colors.destructive, DesignSystem.Colors.destructive.opacity(0.6)],
                                    startPoint: .leading,
                                    endPoint: .trailing
                                )
                            )
                            .frame(width: highWidth)
                    }
                }
                .frame(height: 16)
                .cornerRadius(8)
                .shadow(color: .black.opacity(0.1), radius: 4, x: 0, y: 2)
            }
            .frame(height: 16)
            
            // Min/Max labels
            HStack {
                Text("\(String(format: "%.0f", minValue))")
                    .font(.system(size: 12, weight: .medium))
                    .foregroundColor(DesignSystem.Colors.gray60)
                
                Spacer()
                
                Text("\(String(format: "%.0f", maxValue))")
                    .font(.system(size: 12, weight: .medium))
                    .foregroundColor(DesignSystem.Colors.gray60)
            }
        }
        .padding(.horizontal, 16)
    }
}

// MARK: - Activity Time Chart

struct ActivityTimeChartView: View {
    let dataPoints: [(time: String, value: Double)]
    let color: Color
    let maxValue: Double
    
    init(dataPoints: [(time: String, value: Double)], color: Color = DesignSystem.Colors.brandPrimary, maxValue: Double? = nil) {
        self.dataPoints = dataPoints
        self.color = color
        self.maxValue = maxValue ?? (dataPoints.map { $0.value }.max() ?? 100)
    }
    
    var body: some View {
        GeometryReader { geometry in
            ZStack(alignment: .bottomLeading) {
                // Background grid lines
                Path { path in
                    for i in 0...6 {
                        let x = geometry.size.width * CGFloat(i) / 6
                        path.move(to: CGPoint(x: x, y: 0))
                        path.addLine(to: CGPoint(x: x, y: geometry.size.height))
                    }
                }
                .stroke(DesignSystem.Colors.gray30.opacity(0.2), lineWidth: 1)
                
                // Activity bars
                HStack(alignment: .bottom, spacing: 6) {
                    ForEach(Array(dataPoints.enumerated()), id: \.offset) { index, point in
                        VStack(spacing: 6) {
                            // Value bar with gradient
                            RoundedRectangle(cornerRadius: 4)
                                .fill(
                                    LinearGradient(
                                        colors: [color, color.opacity(0.5)],
                                        startPoint: .bottom,
                                        endPoint: .top
                                    )
                                )
                                .frame(
                                    width: max(8, geometry.size.width / CGFloat(dataPoints.count) - 6),
                                    height: max(4, geometry.size.height * CGFloat(point.value / maxValue))
                                )
                                .shadow(color: color.opacity(0.3), radius: 4, x: 0, y: 2)
                            
                            // Time label
                            Text(point.time)
                                .font(.system(size: 10, weight: .medium))
                                .foregroundColor(DesignSystem.Colors.gray60)
                        }
                    }
                }
                .padding(.horizontal, 4)
            }
        }
        .frame(height: 140)
    }
}

// MARK: - Expandable Category Card

struct ExpandableCategoryCard<Content: View>: View {
    let title: String
    let count: Int
    let total: Int
    let content: Content
    
    @State private var isExpanded = false
    
    init(title: String, count: Int, total: Int, @ViewBuilder content: () -> Content) {
        self.title = title
        self.count = count
        self.total = total
        self.content = content()
    }
    
    var body: some View {
        VStack(spacing: 0) {
            // Header
            HStack {
                Text(title)
                    .font(.system(size: 18, weight: .semibold))
                    .foregroundColor(DesignSystem.Colors.gray80)
                
                Spacer()
                
                Text("\(count) OF \(total)")
                    .font(.system(size: 12, weight: .medium))
                    .foregroundColor(DesignSystem.Colors.gray60)
                
                Image(systemName: isExpanded ? "chevron.up" : "chevron.down")
                    .foregroundColor(DesignSystem.Colors.gray60)
                    .font(.system(size: 14, weight: .semibold))
                    .rotationEffect(.degrees(isExpanded ? 180 : 0))
                    .animation(.spring(response: 0.3, dampingFraction: 0.7), value: isExpanded)
            }
            .padding()
            .contentShape(Rectangle())
            .onTapGesture {
                let impactFeedback = UIImpactFeedbackGenerator(style: .light)
                impactFeedback.impactOccurred()
                
                withAnimation(.spring(response: 0.4, dampingFraction: 0.8)) {
                    isExpanded.toggle()
                }
            }
            
            // Expanded content
            if isExpanded {
                VStack(spacing: 0) {
                    Divider()
                        .background(DesignSystem.Colors.cardBorder)
                    
                    content
                        .padding()
                }
                .transition(.opacity.combined(with: .move(edge: .top)))
            }
        }
        .background(DesignSystem.Colors.cardBackground)
        .cornerRadius(16)
        .overlay(
            RoundedRectangle(cornerRadius: 16)
                .stroke(DesignSystem.Colors.cardBorder, lineWidth: 1)
        )
        .shadow(color: Color.black.opacity(0.05), radius: 8, x: 0, y: 4)
    }
}

// MARK: - Metric Value Display

struct MetricValueDisplay: View {
    let value: String
    let unit: String
    let status: MetricStatus
    let size: MetricSize
    
    enum MetricStatus {
        case optimal
        case warning
        case critical
        case neutral
    }
    
    enum MetricSize {
        case large
        case medium
        case small
        
        var valueFontSize: CGFloat {
            switch self {
            case .large: return 48
            case .medium: return 32
            case .small: return 24
            }
        }
        
        var unitFontSize: CGFloat {
            switch self {
            case .large: return 18
            case .medium: return 14
            case .small: return 12
            }
        }
    }
    
    private var statusColor: Color {
        switch status {
        case .optimal: return DesignSystem.Colors.success
        case .warning: return DesignSystem.Colors.warning
        case .critical: return DesignSystem.Colors.destructive
        case .neutral: return DesignSystem.Colors.gray80
        }
    }
    
    var body: some View {
        HStack(alignment: .firstTextBaseline, spacing: 6) {
            Text(value)
                .font(.system(size: size.valueFontSize, weight: .bold, design: .rounded))
                .foregroundColor(DesignSystem.Colors.gray80)
            
            Text(unit)
                .font(.system(size: size.unitFontSize, weight: .medium))
                .foregroundColor(DesignSystem.Colors.gray60)
                .padding(.bottom, size == .large ? 4 : 2)
        }
        .overlay(
            // Status indicator dot
            HStack {
                Spacer()
                Circle()
                    .fill(statusColor)
                    .frame(width: 8, height: 8)
                    .offset(x: 4, y: -4)
            }
        )
    }
}

// MARK: - Feature Promo Card

struct FeaturePromoCard: View {
    let title: String
    let description: String
    let price: String?
    let priceSubtext: String?
    let buttonText: String
    let buttonAction: () -> Void
    let gradientColors: [Color]
    
    init(
        title: String,
        description: String,
        price: String? = nil,
        priceSubtext: String? = nil,
        buttonText: String = "Get Started",
        buttonAction: @escaping () -> Void = {},
        gradientColors: [Color] = [Color(red: 0.08, green: 0.722, blue: 0.651), Color(red: 0.34, green: 0.91, blue: 0.84)]
    ) {
        self.title = title
        self.description = description
        self.price = price
        self.priceSubtext = priceSubtext
        self.buttonText = buttonText
        self.buttonAction = buttonAction
        self.gradientColors = gradientColors
    }
    
    var body: some View {
        ZStack {
            // Background gradient
            LinearGradient(
                colors: gradientColors,
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            )
            
            VStack(alignment: .leading, spacing: 20) {
                VStack(alignment: .leading, spacing: 12) {
                    Text(title)
                        .font(.system(size: 28, weight: .bold))
                        .foregroundColor(.white)
                    
                    Text(description)
                        .font(.system(size: 16, weight: .regular))
                        .foregroundColor(.white.opacity(0.95))
                        .fixedSize(horizontal: false, vertical: true)
                }
                
                if let price = price {
                    HStack {
                        VStack(alignment: .leading, spacing: 4) {
                            Text(price)
                                .font(.system(size: 32, weight: .bold))
                                .foregroundColor(.white)
                            
                            if let priceSubtext = priceSubtext {
                                Text(priceSubtext)
                                    .font(.system(size: 14, weight: .regular))
                                    .foregroundColor(.white.opacity(0.8))
                            }
                        }
                        
                        Spacer()
                    }
                }
                
                Button(action: buttonAction) {
                    Text(buttonText)
                        .font(.system(size: 16, weight: .semibold))
                        .foregroundColor(.black)
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 14)
                        .background(Color.white)
                        .cornerRadius(12)
                        .shadow(color: .black.opacity(0.2), radius: 8, x: 0, y: 4)
                }
            }
            .padding(24)
        }
        .cornerRadius(24)
        .shadow(color: .black.opacity(0.3), radius: 20, x: 0, y: 10)
    }
}

// MARK: - Range Segmented Control

struct RangeSegmentedControl: View {
    @Binding var selectedFilter: RangeFilter
    
    enum RangeFilter: String, CaseIterable {
        case inRange = "IN RANGE"
        case outOfRange = "OUT OF RANGE"
    }
    
    var body: some View {
        HStack(spacing: 32) {
            ForEach(RangeFilter.allCases, id: \.self) { filter in
                VStack(spacing: 8) {
                    Text(filter.rawValue)
                        .font(.system(size: 16, weight: selectedFilter == filter ? .semibold : .regular))
                        .foregroundColor(selectedFilter == filter ? DesignSystem.Colors.gray80 : DesignSystem.Colors.gray60)
                    
                    if selectedFilter == filter {
                        Rectangle()
                            .fill(DesignSystem.Colors.brandPrimary)
                            .frame(height: 3)
                            .transition(.asymmetric(
                                insertion: .move(edge: .leading).combined(with: .opacity),
                                removal: .move(edge: .trailing).combined(with: .opacity)
                            ))
                    } else {
                        Rectangle()
                            .fill(Color.clear)
                            .frame(height: 3)
                    }
                }
                .contentShape(Rectangle())
                .onTapGesture {
                    let impactFeedback = UIImpactFeedbackGenerator(style: .light)
                    impactFeedback.impactOccurred()
                    
                    withAnimation(.spring(response: 0.3, dampingFraction: 0.7)) {
                        selectedFilter = filter
                    }
                }
            }
        }
        .padding(.horizontal)
    }
}

// MARK: - Preview

#Preview("Circular Metric") {
    VStack(spacing: 40) {
        CircularMetricView(
            value: 86,
            maxValue: 150,
            unit: "ms",
            label: "HRV",
            color: Color(red: 1.0, green: 0.35, blue: 0.70),
            size: 200
        )
        
        CircularMetricView(
            value: 95,
            maxValue: 100,
            unit: "%",
            label: "Wellness Score",
            color: DesignSystem.Colors.brandPrimary,
            size: 150
        )
    }
    .padding()
    .background(DesignSystem.Colors.appBackground)
}

#Preview("Range Indicator") {
    VStack(spacing: 40) {
        GlucoseRangeIndicatorView(
            currentValue: 95,
            minValue: 70,
            maxValue: 140,
            optimalRange: 80...120,
            unit: "mg/dL"
        )
        
        GlucoseRangeIndicatorView(
            currentValue: 145,
            minValue: 70,
            maxValue: 140,
            optimalRange: 80...120,
            unit: "mg/dL"
        )
    }
    .padding()
    .background(DesignSystem.Colors.appBackground)
}

#Preview("Activity Chart") {
    ActivityTimeChartView(
        dataPoints: [
            ("00AM", 20),
            ("2AM", 15),
            ("4AM", 30),
            ("6AM", 45),
            ("8AM", 60),
            ("10AM", 55),
            ("12PM", 70),
            ("2PM", 65),
            ("4PM", 50),
            ("6PM", 40),
            ("8PM", 35),
            ("10PM", 25)
        ],
        color: DesignSystem.Colors.brandPrimary,
        maxValue: 100
    )
    .padding()
    .background(DesignSystem.Colors.appBackground)
}

#Preview("Expandable Card") {
    ExpandableCategoryCard(title: "Glucose Metrics", count: 3, total: 5) {
        VStack(alignment: .leading, spacing: 12) {
            Text("Fasting Glucose: 95 mg/dL")
            Text("Post-Meal: 120 mg/dL")
            Text("HbA1c: 5.8%")
        }
        .font(.system(size: 16))
        .foregroundColor(DesignSystem.Colors.gray80)
    }
    .padding()
    .background(DesignSystem.Colors.appBackground)
}

#Preview("Promo Card") {
    FeaturePromoCard(
        title: "Maximize Recovery with Insights",
        description: "Track your health metrics with AI-powered insights and personalized recommendations.",
        price: "₹2,849",
        priceSubtext: "incl. taxes",
        buttonText: "Buy Now"
    )
    .padding()
    .background(DesignSystem.Colors.appBackground)
}

