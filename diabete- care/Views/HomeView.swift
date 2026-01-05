//
//  HomeView.swift
//  diabete- care
//
//  Home Tab View - Premium Bevel Design System
//
//  Design Reference: Bevel App (Apple Design Award 2025 Finalist)
//  Features:
//  - Aurora Glucose Hero Card as primary focus
//  - Energy Balance Card with gradient bar
//  - Premium metric cards with sparklines
//  - Proper Bevel spacing (20pt screen padding, 24pt section spacing)
//  - 100pt tab bar clearance
//  - Design token consistency throughout
//

import SwiftUI

struct HomeView: View {
    @StateObject private var metricsStore = MetricsSelectionStore.shared
    @StateObject private var glucoseManager = GlucoseDataManager.shared
    @Environment(\.colorScheme) var colorScheme
    @State private var notificationCount: Int = 3 // TODO: Connect to real notification system
    @State private var selectedTab: HomeTab = .all

    var body: some View {
        ScrollView(showsIndicators: false) {
            VStack(spacing: DesignSystem.Spacing.cardGap) {
                
                // MARK: - Header: Weather Badge + Segmented Control (same line)
                headerSection
                
                // MARK: - Tab Content
                tabContent
            }
            .padding(.top, DesignSystem.Spacing.md)
        }
        .background(DesignSystem.Colors.appBackground.ignoresSafeArea())
    }
    
    // MARK: - Header Section (Weather + Segmented Tabs - Apple Fitness Style)
    
    private var headerSection: some View {
        ScrollView(.horizontal, showsIndicators: false) {
            HStack(spacing: 10) {
                // Weather Badge (first item)
                WeatherBadgeCard()
                
                // Segmented Tabs (separate pills)
                HomeSegmentedControl(selectedTab: $selectedTab)
            }
            .padding(.horizontal, DesignSystem.Spacing.screenPadding)
        }
    }
    
    // MARK: - Tab Content

    private var tabContent: some View {
        VStack(spacing: DesignSystem.Spacing.cardGap) {
            switch selectedTab {
            case .all:
                allTabContent
            case .glucose:
                glucoseTabContent
            case .food:
                foodTabContent
            case .meds:
                medsTabContent
            case .wellness:
                wellnessTabContent
            }

            // Bottom spacing for tab bar
            Spacer()
                .frame(height: DesignSystem.Spacing.tabBarClearance)
        }
    }
    
    // MARK: - All Tab Content (Shows everything)

    private var allTabContent: some View {
        VStack(spacing: DesignSystem.Spacing.cardGap) {
            // Aurora Glucose Hero Card
            GlucoseAuroraHeroCard(
                glucoseValue: glucoseManager.currentGlucose,
                trend: glucoseManager.glucoseTrend,
                timestamp: glucoseManager.lastGlucoseUpdate,
                changeValue: glucoseManager.glucoseChange,
                changeTimeMinutes: 30
            )
            .padding(.horizontal, DesignSystem.Spacing.screenPadding)

            // Today's Glucose Summary Card
            TodaysGlucoseSummaryCard()
                .padding(.horizontal, DesignSystem.Spacing.screenPadding)

            // MARK: - NEW PREMIUM CARDS

            // Insulin Tracker Card - Active IOB with decay curve
            InsulinTrackerCard()
                .padding(.horizontal, DesignSystem.Spacing.screenPadding)

            // Activity Impact Card - Exercise & Glucose correlation
            ActivityImpactCard()
                .padding(.horizontal, DesignSystem.Spacing.screenPadding)

            // Medication Card (Style 1B)
            MedicationHomeCard()
                .padding(.horizontal, DesignSystem.Spacing.screenPadding)

            // Nutrition Card
            NutritionStyle3Card()
                .padding(.horizontal, DesignSystem.Spacing.screenPadding)

            // Sleep & Glucose Card - Overnight patterns
            SleepGlucoseCard()
                .padding(.horizontal, DesignSystem.Spacing.screenPadding)

            // Hydration Tracker Card - Water intake
            HydrationTrackerCard()
                .padding(.horizontal, DesignSystem.Spacing.screenPadding)

            // Stress & HRV Card - Mind-body connection
            StressHRVCard()
                .padding(.horizontal, DesignSystem.Spacing.screenPadding)

            // Ketone Monitoring Card (Style 11A)
            KetoneMonitoringCard()
                .padding(.horizontal, DesignSystem.Spacing.screenPadding)

            // Symptom Correlation Card (Style 9B)
            SymptomCorrelationCard()
                .padding(.horizontal, DesignSystem.Spacing.screenPadding)

            // Foot Health Check Card (Style 6A)
            FootHealthCheckCard()
                .padding(.horizontal, DesignSystem.Spacing.screenPadding)
        }
    }
    
    // MARK: - Glucose Tab Content
    
    private var glucoseTabContent: some View {
        VStack(spacing: DesignSystem.Spacing.cardGap) {
            // Aurora Glucose Hero Card (Primary Focus)
            GlucoseAuroraHeroCard(
                glucoseValue: glucoseManager.currentGlucose,
                trend: glucoseManager.glucoseTrend,
                timestamp: glucoseManager.lastGlucoseUpdate,
                changeValue: glucoseManager.glucoseChange,
                changeTimeMinutes: 30
            )
            .padding(.horizontal, DesignSystem.Spacing.screenPadding)

            // Today's Glucose Summary Card
            TodaysGlucoseSummaryCard()
                .padding(.horizontal, DesignSystem.Spacing.screenPadding)

            // Insulin Tracker - Active IOB affects glucose
            InsulinTrackerCard()
                .padding(.horizontal, DesignSystem.Spacing.screenPadding)

            // Activity Impact - Exercise affects glucose
            ActivityImpactCard()
                .padding(.horizontal, DesignSystem.Spacing.screenPadding)

            // Sleep & Glucose - Overnight patterns
            SleepGlucoseCard()
                .padding(.horizontal, DesignSystem.Spacing.screenPadding)
        }
    }
    
    // MARK: - Food Tab Content

    private var foodTabContent: some View {
        VStack(spacing: DesignSystem.Spacing.cardGap) {
            // Nutrition Card (Style 3 - Premium Ring + Bars)
            NutritionStyle3Card()
                .padding(.horizontal, DesignSystem.Spacing.screenPadding)

            // Hydration Tracker - Water intake affects metabolism
            HydrationTrackerCard()
                .padding(.horizontal, DesignSystem.Spacing.screenPadding)
        }
    }
    
    // MARK: - Meds Tab Content

    private var medsTabContent: some View {
        VStack(spacing: DesignSystem.Spacing.cardGap) {
            // Insulin Tracker - Active IOB monitoring
            InsulinTrackerCard()
                .padding(.horizontal, DesignSystem.Spacing.screenPadding)

            // Medication Card (Style 1B)
            MedicationHomeCard()
                .padding(.horizontal, DesignSystem.Spacing.screenPadding)

            // Ketone Monitoring Card (Style 11A) - Important for DKA prevention
            KetoneMonitoringCard()
                .padding(.horizontal, DesignSystem.Spacing.screenPadding)

            // Symptom Correlation Card (Style 9B)
            SymptomCorrelationCard()
                .padding(.horizontal, DesignSystem.Spacing.screenPadding)
        }
    }
    
    // MARK: - Wellness Tab Content

    private var wellnessTabContent: some View {
        VStack(spacing: DesignSystem.Spacing.cardGap) {
            // Stress & HRV Card - Mind-body wellness
            StressHRVCard()
                .padding(.horizontal, DesignSystem.Spacing.screenPadding)

            // Activity Impact Card - Exercise wellness
            ActivityImpactCard()
                .padding(.horizontal, DesignSystem.Spacing.screenPadding)

            // Sleep & Glucose Card - Sleep wellness
            SleepGlucoseCard()
                .padding(.horizontal, DesignSystem.Spacing.screenPadding)

            // Hydration Tracker Card - Hydration wellness
            HydrationTrackerCard()
                .padding(.horizontal, DesignSystem.Spacing.screenPadding)

            // Foot Health Check Card (Style 6A)
            FootHealthCheckCard()
                .padding(.horizontal, DesignSystem.Spacing.screenPadding)
        }
    }

    // MARK: - Notification Button

    private var notificationButton: some View {
        Button(action: {
            // TODO: Navigate to notifications
        }) {
            ZStack {
                Image(systemName: "bell.fill")
                    .font(.system(size: 18))
                    .foregroundColor(DesignSystem.Colors.gray80)

                // Notification Badge
                if notificationCount > 0 {
                    Circle()
                        .fill(DesignSystem.Colors.destructive)
                        .frame(width: 18, height: 18)
                        .overlay(
                            Text("\(min(notificationCount, 9))")
                                .font(.system(size: 11, weight: .semibold))
                                .foregroundColor(.white)
                        )
                        .offset(x: 10, y: -10)
                }
            }
        }
        .accessibilityLabel("Notifications, \(notificationCount) unread")
    }

    // MARK: - Health Metrics Section

    private var healthMetricsSection: some View {
        VStack(spacing: DesignSystem.Spacing.md) {
            // Section Header
            HStack {
                Text("Health Metrics")
                    .font(DesignSystem.Typography.sectionTitle)
                    .foregroundColor(DesignSystem.Colors.gray80)

                Spacer()

                NavigationLink {
                    HealthMetricsDetailView()
                } label: {
                    HStack(spacing: DesignSystem.Spacing.xs) {
                        Text("See All")
                            .font(DesignSystem.Typography.buttonText)
                            .foregroundColor(DesignSystem.Colors.teal)

                        Image(systemName: "chevron.right")
                            .font(.system(size: 12, weight: .semibold))
                            .foregroundColor(DesignSystem.Colors.teal)
                    }
                }
            }
            .padding(.horizontal, DesignSystem.Spacing.screenPadding)

            // Health Metrics Cards - Using HealthMetricsDetailView style cards
            VStack(spacing: DesignSystem.Spacing.sm) {
                ForEach(metricsStore.enabledItems) { metric in
                    metricCard(for: metric)
                }
            }
            .padding(.horizontal, DesignSystem.Spacing.screenPadding)
        }
    }

    // MARK: - Metric Card Routing (Using HealthMetricsDetailView card styles)

    @ViewBuilder
    private func metricCard(for item: MetricItem) -> some View {
        switch item.title {
        case "Weight":
            HealthMetricCard(
                icon: "scalemass.fill",
                title: "Weight",
                value: "70.0",
                unit: "kg",
                status: "Stable",
                trend: .stable,
                showWeeklyBars: true
            )

        case "Blood Pressure":
            HealthMetricCard(
                icon: "heart.fill",
                title: "Blood Pressure",
                value: "128/80",
                unit: "mmHg",
                status: "Normal",
                trend: .stable,
                showWeeklyBars: true,
                barColor: DesignSystem.Colors.purple
            )

        case "Heart Rate":
            NavigationLink {
                HeartRateDetailView()
            } label: {
                HealthMetricCard(
                    icon: "heart.circle.fill",
                    title: "Heart Rate",
                    value: "72",
                    unit: "bpm",
                    status: "Resting",
                    trend: .positive,
                    showLineChart: true
                )
            }
            .buttonStyle(.plain)

        case "Sleep":
            SleepMetricCard()

        case "Nutrition":
            EmptyView() // NutritionBevelCard is shown separately

        case "Hydration":
            HydrationMetricCard()

        case "Steps":
            NavigationLink {
                StepsDetailView()
            } label: {
                StepsMetricCard()
            }
            .buttonStyle(.plain)

        case "Respiration Rate":
            HealthMetricCard(
                icon: "lungs.fill",
                title: "Respiration",
                value: "16",
                unit: "rpm",
                status: "Resting",
                trend: .stable,
                showLineChart: true
            )

        default:
            EmptyView()
        }
    }

    // MARK: - Data Calculation Methods (TODO: Connect to real data)

    private func calculateNetEnergy() -> Int {
        calculateConsumedCalories() - calculateBurnedCalories()
    }

    private func calculateBurnedCalories() -> Int {
        // TODO: Connect to HealthKit or activity data
        return 73
    }

    private func calculateConsumedCalories() -> Int {
        // TODO: Connect to nutrition tracking
        return 333
    }

    private func calculateCarbsConsumed() -> Int {
        // TODO: Connect to nutrition tracking
        return 45
    }
}

// MARK: - Premium Metric Card (Bevel Style with Sparkline)

struct PremiumMetricCard: View {
    let icon: String
    let title: String
    let value: String
    let unit: String
    let status: MetricStatus
    let statusText: String
    let sparklineData: [Double]
    let accentColor: Color

    @Environment(\.colorScheme) var colorScheme
    @State private var animateSparkline: Bool = false

    var body: some View {
        HStack(spacing: DesignSystem.Spacing.md) {
            // Left side: Icon, Title, Value, Status
            VStack(alignment: .leading, spacing: DesignSystem.Spacing.sm) {
                // Icon + Title row
                HStack(spacing: 6) {
                    Image(systemName: icon)
                        .font(.system(size: 14))
                        .foregroundColor(DesignSystem.Colors.gray60)

                    Text(title)
                        .font(DesignSystem.Typography.cardLabel)
                        .foregroundColor(DesignSystem.Colors.gray60)

                    Spacer()

                    // Chevron indicator
                    Image(systemName: "chevron.right")
                        .font(.system(size: 12))
                        .foregroundColor(DesignSystem.Colors.gray40)
                }

                // Value + Unit
                HStack(alignment: .firstTextBaseline, spacing: 4) {
                    Text(value)
                        .font(DesignSystem.Typography.valueMedium)
                        .foregroundColor(DesignSystem.Colors.gray80)

                    Text(unit)
                        .font(DesignSystem.Typography.unitText)
                        .foregroundColor(DesignSystem.Colors.gray60)
                }

                // Status badge
                StatusBadge(status: status, text: statusText)
            }

            Spacer()

            // Right side: Sparkline
            SparklineView(
                data: sparklineData,
                color: accentColor,
                animated: animateSparkline
            )
            .frame(width: 80, height: 40)
        }
        .padding(DesignSystem.Spacing.cardPadding)
        .background(cardBackground)
        .onAppear {
            withAnimation(.easeOut(duration: 0.8).delay(0.2)) {
                animateSparkline = true
            }
        }
    }

    private var cardBackground: some View {
        RoundedRectangle(cornerRadius: DesignSystem.CornerRadius.large)
            .fill(colorScheme == .dark
                ? Color(red: 0.11, green: 0.11, blue: 0.12)
                : Color.white)
            .overlay(
                RoundedRectangle(cornerRadius: DesignSystem.CornerRadius.large)
                    .stroke(
                        colorScheme == .dark
                            ? Color.white.opacity(0.08)
                            : Color.clear,
                        lineWidth: 1
                    )
            )
            .shadow(
                color: colorScheme == .dark
                    ? Color.clear
                    : Color.black.opacity(0.04),
                radius: 8,
                x: 0,
                y: 2
            )
    }
}

// MARK: - Metric Status

enum MetricStatus {
    case normal     // Green checkmark
    case fair       // Orange dot
    case warning    // Red warning
    case stable     // Gray arrow

    var color: Color {
        switch self {
        case .normal: return DesignSystem.Colors.statusNormal
        case .fair: return DesignSystem.Colors.statusFair
        case .warning: return DesignSystem.Colors.statusWarning
        case .stable: return DesignSystem.Colors.gray60
        }
    }

    var icon: String {
        switch self {
        case .normal: return "checkmark.circle.fill"
        case .fair: return "circle.fill"
        case .warning: return "exclamationmark.circle.fill"
        case .stable: return "arrow.right.circle"
        }
    }
}

// MARK: - Status Badge (Bevel Pattern 10)

struct StatusBadge: View {
    let status: MetricStatus
    let text: String

    var body: some View {
        HStack(spacing: 5) {
            Image(systemName: status.icon)
                .font(.system(size: 11, weight: .semibold))

            Text(text)
                .font(DesignSystem.Typography.statusText)
        }
        .foregroundColor(status.color)
    }
}

// MARK: - Sparkline View (Canvas API)

struct SparklineView: View {
    let data: [Double]
    let color: Color
    let animated: Bool

    @State private var animationProgress: CGFloat = 0

    var body: some View {
        Canvas { context, size in
            guard data.count > 1 else { return }

            let minValue = data.min() ?? 0
            let maxValue = data.max() ?? 1
            let range = max(maxValue - minValue, 1)

            let stepX = size.width / CGFloat(data.count - 1)
            let animatedCount = Int(CGFloat(data.count) * animationProgress)

            // Create path for line
            var path = Path()

            for (index, value) in data.prefix(max(animatedCount, 1)).enumerated() {
                let x = CGFloat(index) * stepX
                let normalizedY = (value - minValue) / range
                let y = size.height - (normalizedY * size.height * 0.8) - size.height * 0.1

                if index == 0 {
                    path.move(to: CGPoint(x: x, y: y))
                } else {
                    path.addLine(to: CGPoint(x: x, y: y))
                }
            }

            // Draw gradient fill under line
            var fillPath = path
            if animatedCount > 0 {
                let lastX = CGFloat(animatedCount - 1) * stepX
                fillPath.addLine(to: CGPoint(x: lastX, y: size.height))
                fillPath.addLine(to: CGPoint(x: 0, y: size.height))
                fillPath.closeSubpath()

                context.fill(
                    fillPath,
                    with: .linearGradient(
                        Gradient(colors: [
                            color.opacity(0.3),
                            color.opacity(0.05)
                        ]),
                        startPoint: CGPoint(x: 0, y: 0),
                        endPoint: CGPoint(x: 0, y: size.height)
                    )
                )
            }

            // Draw line
            context.stroke(
                path,
                with: .color(color),
                style: StrokeStyle(lineWidth: 2, lineCap: .round, lineJoin: .round)
            )

            // Draw end dot
            if animatedCount > 0 {
                let lastIndex = animatedCount - 1
                let lastValue = data[lastIndex]
                let lastX = CGFloat(lastIndex) * stepX
                let normalizedY = (lastValue - minValue) / range
                let lastY = size.height - (normalizedY * size.height * 0.8) - size.height * 0.1

                let dotRect = CGRect(x: lastX - 4, y: lastY - 4, width: 8, height: 8)
                context.fill(Path(ellipseIn: dotRect), with: .color(color))

                // Inner white dot
                let innerDotRect = CGRect(x: lastX - 2, y: lastY - 2, width: 4, height: 4)
                context.fill(Path(ellipseIn: innerDotRect), with: .color(.white))
            }
        }
        .onAppear {
            if animated {
                withAnimation(.easeOut(duration: 0.8)) {
                    animationProgress = 1.0
                }
            } else {
                animationProgress = 1.0
            }
        }
        .onChange(of: animated) { _, newValue in
            if newValue {
                withAnimation(.easeOut(duration: 0.8)) {
                    animationProgress = 1.0
                }
            }
        }
    }
}

// MARK: - Section Header (Legacy - kept for compatibility)

struct SectionHeader: View {
    let title: String

    var body: some View {
        HStack {
            Text(title)
                .font(DesignSystem.Typography.sectionTitle)
                .foregroundColor(DesignSystem.Colors.gray80)

            Spacer()
        }
    }
}

// MARK: - Legacy Health Metric Card (kept for HealthMetricsDetailView compatibility)

struct HealthMetricCard: View {
    let icon: String
    let title: String
    let value: String
    let unit: String
    let status: String
    let trend: Trend
    var showWeeklyBars: Bool = false
    var showLineChart: Bool = false
    var barColor: Color = .gray

    enum Trend {
        case positive
        case negative
        case stable
    }

    private var weightProgress: [Double] {
        [0.5, 0.32, 0.75, 0.92, 0.4, 0.225, 0.4]
    }

    private var bpTopValues: [CGFloat] {
        [18, 27, 12, 22, 18, 9, 18]
    }

    private var bpBottomValues: [CGFloat] {
        [25, 18, 15, 19, 23, 28, 16]
    }

    private var heartRatePoints: [CGPoint] {
        [
            CGPoint(x: 0, y: 24),
            CGPoint(x: 10, y: 20),
            CGPoint(x: 20, y: 16),
            CGPoint(x: 30, y: 18),
            CGPoint(x: 40, y: 14),
            CGPoint(x: 50, y: 16),
            CGPoint(x: 60, y: 12)
        ]
    }

    var body: some View {
        VStack(alignment: .leading, spacing: DesignSystem.Spacing.lg) {
            // Header
            HStack {
                HStack(spacing: 6) {
                    Image(systemName: icon)
                        .font(.system(size: 16))
                        .foregroundColor(DesignSystem.Colors.gray60)

                    Text(title)
                        .font(.system(size: 16, weight: .semibold))
                        .foregroundColor(DesignSystem.Colors.gray80)
                }

                Spacer()

                HStack(spacing: 4) {
                    Text("Today")
                        .font(.system(size: 14, weight: .regular))
                        .foregroundColor(DesignSystem.Colors.gray60)

                    Image(systemName: "chevron.right")
                        .font(.system(size: 14))
                        .foregroundColor(DesignSystem.Colors.gray60)
                }
            }

            // Value and Status with Chart
            HStack(spacing: DesignSystem.Spacing.md) {
                VStack(alignment: .leading, spacing: 4) {
                    HStack(alignment: .bottom, spacing: 2) {
                        Text(value)
                            .font(DesignSystem.Typography.valueSmall)
                            .foregroundColor(DesignSystem.Colors.gray80)

                        Text(unit)
                            .font(.system(size: 16, weight: .medium))
                            .foregroundColor(DesignSystem.Colors.gray80)
                            .padding(.bottom, 2)
                    }

                    Text(status)
                        .font(.system(size: 14, weight: .regular))
                        .foregroundColor(DesignSystem.Colors.gray60)
                }

                Spacer()

                // Weekly progress bars or line chart
                if showWeeklyBars {
                    WeeklyProgressBars(
                        title: title,
                        color: barColor,
                        weightProgress: weightProgress,
                        bpTopValues: bpTopValues,
                        bpBottomValues: bpBottomValues
                    )
                } else if showLineChart {
                    MiniLineChart(points: heartRatePoints)
                }
            }
        }
        .bevelCardLarge()
    }
}

// MARK: - Weekly Progress Bars

struct WeeklyProgressBars: View {
    let title: String
    let color: Color
    let weightProgress: [Double]
    let bpTopValues: [CGFloat]
    let bpBottomValues: [CGFloat]

    var body: some View {
        HStack(spacing: 8) {
            ForEach(Array(zip(["M", "T", "W", "T", "F", "S", "S"], 0..<7)), id: \.1) { day, index in
                VStack(spacing: 4) {
                    if title == "Weight" {
                        // Vertical progress bar for weight
                        GeometryReader { geometry in
                            ZStack(alignment: .leading) {
                                RoundedRectangle(cornerRadius: 4)
                                    .fill(DesignSystem.Colors.gray20)
                                    .frame(height: 8)

                                RoundedRectangle(cornerRadius: 4)
                                    .fill(DesignSystem.Colors.gray60)
                                    .frame(width: geometry.size.width * weightProgress[index], height: 8)
                            }
                        }
                        .frame(width: 40, height: 8)
                        .rotationEffect(.degrees(-90))
                        .frame(width: 8, height: 40)
                    } else {
                        // Double bars for Blood Pressure
                        VStack(spacing: 2) {
                            RoundedRectangle(cornerRadius: 4)
                                .fill(DesignSystem.Colors.purple.opacity(0.3))
                                .frame(width: 4, height: bpTopValues[index])
                            RoundedRectangle(cornerRadius: 4)
                                .fill(DesignSystem.Colors.purple)
                                .frame(width: 4, height: bpBottomValues[index])
                        }
                        .frame(height: 40)
                    }

                    Text(day)
                        .font(.system(size: 10, weight: .regular))
                        .foregroundColor(DesignSystem.Colors.gray60)
                }
                .frame(width: 12)
            }
        }
    }
}

// MARK: - Mini Line Chart

struct MiniLineChart: View {
    let points: [CGPoint]

    var body: some View {
        VStack(spacing: 4) {
            ZStack {
                RoundedRectangle(cornerRadius: 4)
                    .fill(DesignSystem.Colors.gray5)
                    .frame(width: 60, height: 32)

                Path { path in
                    guard let firstPoint = points.first else { return }
                    path.move(to: firstPoint)
                    for point in points.dropFirst() {
                        path.addLine(to: point)
                    }
                }
                .stroke(DesignSystem.Colors.destructive, lineWidth: 2)
                .frame(width: 60, height: 32)
            }

            HStack(spacing: 6) {
                ForEach(Array(zip(["M", "T", "W", "T", "F", "S", "S"], 0..<7)), id: \.1) { day, _ in
                    Text(day)
                        .font(.system(size: 10, weight: .regular))
                        .foregroundColor(DesignSystem.Colors.gray60)
                }
            }
            .frame(width: 60)
        }
    }
}

// MARK: - Preview

#Preview("Home View") {
    HomeView()
}

#Preview("Dark Mode") {
    HomeView()
        .preferredColorScheme(.dark)
}
