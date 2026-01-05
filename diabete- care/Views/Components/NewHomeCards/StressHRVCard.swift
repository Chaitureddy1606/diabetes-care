//
//  StressHRVCard.swift
//  diabete- care
//
//  Premium Stress & HRV Card with animated gauge and biometric visualization
//

import SwiftUI
import SwiftData
import Combine
import QuartzCore

// MARK: - Stress Trigger Enum (for mood logging - different from StressCategory which is stress level)
enum StressTrigger: String, CaseIterable {
    case work = "work"
    case family = "family"
    case health = "health"
    case finance = "finance"
    case social = "social"
    case other = "other"

    var displayName: String {
        switch self {
        case .work: return "Work"
        case .family: return "Family"
        case .health: return "Health"
        case .finance: return "Finance"
        case .social: return "Social"
        case .other: return "Other"
        }
    }

    var icon: String {
        switch self {
        case .work: return "briefcase.fill"
        case .family: return "house.fill"
        case .health: return "heart.fill"
        case .finance: return "dollarsign.circle.fill"
        case .social: return "person.2.fill"
        case .other: return "ellipsis.circle.fill"
        }
    }
}

// MARK: - Stress HRV Card
struct StressHRVCard: View {
    @Environment(\.modelContext) private var modelContext
    @Query(sort: \StressMoodLog.timestamp, order: .reverse) private var allMoods: [StressMoodLog]

    @State private var currentHRV: Double = 45
    @State private var stressLevel: StressLevel = .moderate
    @State private var showMoodLogger: Bool = false
    @State private var showBreathingExercise: Bool = false
    @State private var animationProgress: CGFloat = 0
    @State private var pulseScale: CGFloat = 1.0
    @State private var hrvHistory: [HRVDataPoint] = []

    private var todaysMoods: [StressMoodLog] {
        let calendar = Calendar.current
        return allMoods.filter { calendar.isDateInToday($0.timestamp) }
    }

    private let timer = Timer.publish(every: 2.0, on: .main, in: .common).autoconnect()

    var body: some View {
        VStack(spacing: 0) {
            // Header
            cardHeader

            // Main Content
            VStack(spacing: 16) {
                // HRV Gauge + Stress State
                HStack(spacing: 20) {
                    // Premium Core Animation HRV Gauge with spring physics
                    CoreAnimationStressGauge(
                        value: currentHRV * animationProgress,
                        stressColor: Color(stressLevel.color)
                    )
                    .frame(width: 140, height: 90)

                    // Stress State & HRV Value
                    VStack(alignment: .leading, spacing: 8) {
                        // HRV Value with pulse
                        HStack(alignment: .firstTextBaseline, spacing: 4) {
                            Text("\(Int(currentHRV))")
                                .font(.system(size: 36, weight: .bold, design: .rounded))
                                .foregroundColor(stressLevel.color)
                            Text("ms")
                                .font(.system(size: 14, weight: .medium))
                                .foregroundColor(DesignSystem.Colors.gray60)
                        }
                        .scaleEffect(pulseScale)

                        // Stress State Badge
                        HStack(spacing: 6) {
                            Circle()
                                .fill(stressLevel.color)
                                .frame(width: 8, height: 8)
                            Text(stressLevel.displayName)
                                .font(.system(size: 14, weight: .semibold))
                                .foregroundColor(stressLevel.color)
                        }
                        .padding(.horizontal, 12)
                        .padding(.vertical, 6)
                        .background(stressLevel.color.opacity(0.15))
                        .clipShape(Capsule())

                        // Recovery indicator
                        HStack(spacing: 4) {
                            Image(systemName: stressLevel.trendIcon)
                                .font(.system(size: 10))
                            Text(stressLevel.recoveryText)
                                .font(.system(size: 11))
                        }
                        .foregroundColor(DesignSystem.Colors.gray60)
                    }
                }

                // HRV Trend Chart
                VStack(alignment: .leading, spacing: 8) {
                    Text("Today's HRV Pattern")
                        .font(.system(size: 12, weight: .medium))
                        .foregroundColor(DesignSystem.Colors.gray60)

                    HRVTrendChartView(dataPoints: hrvHistory, stressLevel: stressLevel)
                        .frame(height: 50)
                }

                // Stress → Glucose Correlation
                stressGlucoseCorrelation

                // Quick Actions Row
                quickActionsRow
            }
            .padding(16)
        }
        .background(cardBackground)
        .clipShape(RoundedRectangle(cornerRadius: 20))
        .shadow(color: stressLevel.color.opacity(0.15), radius: 12, y: 4)
        .onAppear {
            setupInitialData()
            withAnimation(.easeOut(duration: 1.2)) {
                animationProgress = 1.0
            }
        }
        .onReceive(timer) { _ in
            withAnimation(.easeInOut(duration: 0.3)) {
                pulseScale = 1.05
            }
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.3) {
                withAnimation(.easeInOut(duration: 0.3)) {
                    pulseScale = 1.0
                }
            }
        }
        .sheet(isPresented: $showMoodLogger) {
            MoodLoggerSheet(recentMoods: todaysMoods)
                .presentationDetents([.medium])
        }
        .sheet(isPresented: $showBreathingExercise) {
            BreathingExerciseSheet()
                .presentationDetents([.large])
        }
    }

    // MARK: - Card Header
    private var cardHeader: some View {
        HStack {
            VStack(alignment: .leading, spacing: 2) {
                HStack(spacing: 6) {
                    Image(systemName: "brain.head.profile")
                        .font(.system(size: 14))
                        .foregroundColor(stressLevel.color)
                    Text("MIND-BODY")
                        .font(.system(size: 11, weight: .bold))
                        .foregroundColor(DesignSystem.Colors.gray60)
                        .tracking(1.2)
                }
                Text("Stress & HRV")
                    .font(.system(size: 18, weight: .bold))
                    .foregroundColor(DesignSystem.Colors.gray80)
            }

            Spacer()

            // Live indicator
            HStack(spacing: 4) {
                Circle()
                    .fill(Color.green)
                    .frame(width: 6, height: 6)
                    .scaleEffect(pulseScale)
                Text("Live")
                    .font(.system(size: 10, weight: .medium))
                    .foregroundColor(DesignSystem.Colors.gray60)
            }
        }
        .padding(16)
        .background(
            LinearGradient(
                colors: [stressLevel.color.opacity(0.08), Color.clear],
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            )
        )
    }

    // MARK: - Stress Glucose Correlation
    private var stressGlucoseCorrelation: some View {
        HStack(spacing: 12) {
            // Correlation indicator
            VStack(alignment: .leading, spacing: 4) {
                HStack(spacing: 6) {
                    Image(systemName: "arrow.triangle.branch")
                        .font(.system(size: 12))
                        .foregroundColor(DesignSystem.Colors.gray60)
                    Text("Stress → Glucose Impact")
                        .font(.system(size: 12, weight: .medium))
                        .foregroundColor(DesignSystem.Colors.gray60)
                }

                HStack(spacing: 8) {
                    // Correlation strength bar
                    HStack(spacing: 2) {
                        ForEach(0..<5, id: \.self) { index in
                            RoundedRectangle(cornerRadius: 2)
                                .fill(index < 3 ? Color.orange : Color.gray.opacity(0.2))
                                .frame(width: 8, height: 12)
                        }
                    }

                    Text("Moderate correlation")
                        .font(.system(size: 11, weight: .medium))
                        .foregroundColor(.orange)
                }
            }

            Spacer()

            // Glucose delta during stress
            VStack(alignment: .trailing, spacing: 2) {
                Text("+15")
                    .font(.system(size: 20, weight: .bold, design: .rounded))
                    .foregroundColor(.orange)
                Text("mg/dL avg")
                    .font(.system(size: 10))
                    .foregroundColor(DesignSystem.Colors.gray60)
            }
        }
        .padding(12)
        .background(Color.orange.opacity(0.08))
        .clipShape(RoundedRectangle(cornerRadius: 12))
    }

    // MARK: - Quick Actions Row
    private var quickActionsRow: some View {
        HStack(spacing: 10) {
            // Breathing Exercise Button
            Button {
                PremiumHaptics.shared.cardSelected()
                showBreathingExercise = true
            } label: {
                HStack(spacing: 6) {
                    Image(systemName: "wind")
                        .font(.system(size: 14))
                    Text("Breathe")
                        .font(.system(size: 13, weight: .semibold))
                }
                .foregroundColor(.white)
                .frame(maxWidth: .infinity)
                .padding(.vertical, 12)
                .background(
                    LinearGradient(
                        colors: [Color.blue, Color.cyan],
                        startPoint: .leading,
                        endPoint: .trailing
                    )
                )
                .clipShape(RoundedRectangle(cornerRadius: 10))
            }

            // Log Mood Button
            Button {
                PremiumHaptics.shared.cardSelected()
                showMoodLogger = true
            } label: {
                HStack(spacing: 6) {
                    Image(systemName: "face.smiling")
                        .font(.system(size: 14))
                    Text("Log Mood")
                        .font(.system(size: 13, weight: .semibold))
                }
                .foregroundColor(DesignSystem.Colors.gray80)
                .frame(maxWidth: .infinity)
                .padding(.vertical, 12)
                .background(Color.gray.opacity(0.1))
                .clipShape(RoundedRectangle(cornerRadius: 10))
            }
        }
    }

    // MARK: - Card Background
    private var cardBackground: some View {
        ZStack {
            Color.white

            // Subtle gradient overlay
            LinearGradient(
                colors: [
                    stressLevel.color.opacity(0.03),
                    Color.clear,
                    stressLevel.color.opacity(0.02)
                ],
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            )
        }
    }

    // MARK: - Setup
    private func setupInitialData() {
        // Generate sample HRV history
        let baseHRV = currentHRV
        hrvHistory = (0..<24).map { hour in
            let variation = Double.random(in: -15...15)
            let value = max(20, min(100, baseHRV + variation + (hour < 8 ? 10 : 0)))
            return HRVDataPoint(
                hour: hour,
                value: value,
                timestamp: Calendar.current.date(bySettingHour: hour, minute: 0, second: 0, of: Date()) ?? Date()
            )
        }

        // Set stress level based on HRV
        stressLevel = StressLevel.fromHRV(currentHRV)
    }
}

// MARK: - Stress Level Enum
enum StressLevel {
    case relaxed
    case calm
    case moderate
    case stressed
    case highStress

    var displayName: String {
        switch self {
        case .relaxed: return "Relaxed"
        case .calm: return "Calm"
        case .moderate: return "Moderate"
        case .stressed: return "Stressed"
        case .highStress: return "High Stress"
        }
    }

    var color: Color {
        switch self {
        case .relaxed: return Color(red: 0.2, green: 0.78, blue: 0.45)
        case .calm: return Color(red: 0.3, green: 0.7, blue: 0.9)
        case .moderate: return Color(red: 1.0, green: 0.75, blue: 0.3)
        case .stressed: return Color(red: 1.0, green: 0.5, blue: 0.3)
        case .highStress: return Color(red: 0.95, green: 0.35, blue: 0.35)
        }
    }

    var trendIcon: String {
        switch self {
        case .relaxed, .calm: return "arrow.up.right"
        case .moderate: return "arrow.right"
        case .stressed, .highStress: return "arrow.down.right"
        }
    }

    var recoveryText: String {
        switch self {
        case .relaxed: return "Excellent recovery"
        case .calm: return "Good recovery"
        case .moderate: return "Average recovery"
        case .stressed: return "Recovery needed"
        case .highStress: return "Rest recommended"
        }
    }

    var gaugeProgress: Double {
        switch self {
        case .relaxed: return 0.9
        case .calm: return 0.75
        case .moderate: return 0.5
        case .stressed: return 0.3
        case .highStress: return 0.15
        }
    }

    static func fromHRV(_ hrv: Double) -> StressLevel {
        switch hrv {
        case 70...: return .relaxed
        case 55..<70: return .calm
        case 40..<55: return .moderate
        case 25..<40: return .stressed
        default: return .highStress
        }
    }
}

// MARK: - HRV Data Point
struct HRVDataPoint: Identifiable {
    let id = UUID()
    let hour: Int
    let value: Double
    let timestamp: Date
}

// MARK: - Stress Gauge View
struct StressGaugeView: View {
    let value: Double
    let maxValue: Double
    let stressLevel: StressLevel
    let animationProgress: CGFloat

    @State private var needleAngle: Double = -135

    var body: some View {
        Canvas { context, size in
            let center = CGPoint(x: size.width / 2, y: size.height - 10)
            let radius = min(size.width, size.height * 1.6) / 2 - 10

            // Draw gauge background arcs
            drawGaugeBackground(context: context, center: center, radius: radius)

            // Draw colored segments
            drawColoredSegments(context: context, center: center, radius: radius)

            // Draw tick marks
            drawTickMarks(context: context, center: center, radius: radius)

            // Draw needle
            let progress = (value / maxValue) * animationProgress
            drawNeedle(context: context, center: center, radius: radius, progress: progress)

            // Draw center cap
            let capPath = Path(ellipseIn: CGRect(
                x: center.x - 8,
                y: center.y - 8,
                width: 16,
                height: 16
            ))
            context.fill(capPath, with: .color(stressLevel.color))

            // Inner cap
            let innerCapPath = Path(ellipseIn: CGRect(
                x: center.x - 4,
                y: center.y - 4,
                width: 8,
                height: 8
            ))
            context.fill(innerCapPath, with: .color(.white))
        }
        .onAppear {
            let targetAngle = -135 + (value / maxValue) * 270
            withAnimation(.spring(response: 1.0, dampingFraction: 0.7)) {
                needleAngle = targetAngle
            }
        }
    }

    private func drawGaugeBackground(context: GraphicsContext, center: CGPoint, radius: CGFloat) {
        var bgPath = Path()
        bgPath.addArc(
            center: center,
            radius: radius,
            startAngle: .degrees(-225),
            endAngle: .degrees(45),
            clockwise: false
        )
        context.stroke(bgPath, with: .color(Color.gray.opacity(0.15)), lineWidth: 12)
    }

    private func drawColoredSegments(context: GraphicsContext, center: CGPoint, radius: CGFloat) {
        let segments: [(start: Double, end: Double, color: Color)] = [
            (-225, -171, Color(red: 0.95, green: 0.35, blue: 0.35)),   // High Stress
            (-171, -117, Color(red: 1.0, green: 0.5, blue: 0.3)),      // Stressed
            (-117, -63, Color(red: 1.0, green: 0.75, blue: 0.3)),      // Moderate
            (-63, -9, Color(red: 0.3, green: 0.7, blue: 0.9)),         // Calm
            (-9, 45, Color(red: 0.2, green: 0.78, blue: 0.45))         // Relaxed
        ]

        for segment in segments {
            var path = Path()
            path.addArc(
                center: center,
                radius: radius,
                startAngle: .degrees(segment.start),
                endAngle: .degrees(segment.end),
                clockwise: false
            )
            context.stroke(path, with: .color(segment.color.opacity(0.8 * animationProgress)), lineWidth: 10)
        }
    }

    private func drawTickMarks(context: GraphicsContext, center: CGPoint, radius: CGFloat) {
        for i in 0...10 {
            let angle = -225 + Double(i) * 27
            let tickLength: CGFloat = i % 5 == 0 ? 8 : 4
            let innerRadius = radius - 6
            let outerRadius = radius + tickLength - 6

            let startX = center.x + innerRadius * cos(angle * .pi / 180)
            let startY = center.y + innerRadius * sin(angle * .pi / 180)
            let endX = center.x + outerRadius * cos(angle * .pi / 180)
            let endY = center.y + outerRadius * sin(angle * .pi / 180)

            var tickPath = Path()
            tickPath.move(to: CGPoint(x: startX, y: startY))
            tickPath.addLine(to: CGPoint(x: endX, y: endY))

            context.stroke(
                tickPath,
                with: .color(Color.gray.opacity(0.4)),
                lineWidth: i % 5 == 0 ? 2 : 1
            )
        }
    }

    private func drawNeedle(context: GraphicsContext, center: CGPoint, radius: CGFloat, progress: Double) {
        let angle = -225 + progress * 270
        let needleLength = radius - 15

        let endX = center.x + needleLength * cos(angle * .pi / 180)
        let endY = center.y + needleLength * sin(angle * .pi / 180)

        // Needle shadow
        var shadowPath = Path()
        shadowPath.move(to: CGPoint(x: center.x + 2, y: center.y + 2))
        shadowPath.addLine(to: CGPoint(x: endX + 2, y: endY + 2))
        context.stroke(shadowPath, with: .color(Color.black.opacity(0.1)), lineWidth: 4)

        // Needle body
        var needlePath = Path()
        needlePath.move(to: center)
        needlePath.addLine(to: CGPoint(x: endX, y: endY))

        context.stroke(
            needlePath,
            with: .linearGradient(
                Gradient(colors: [stressLevel.color, stressLevel.color.opacity(0.7)]),
                startPoint: center,
                endPoint: CGPoint(x: endX, y: endY)
            ),
            style: StrokeStyle(lineWidth: 3, lineCap: .round)
        )

        // Needle tip
        let tipPath = Path(ellipseIn: CGRect(
            x: endX - 4,
            y: endY - 4,
            width: 8,
            height: 8
        ))
        context.fill(tipPath, with: .color(stressLevel.color))
    }
}

// MARK: - HRV Trend Chart View
struct HRVTrendChartView: View {
    let dataPoints: [HRVDataPoint]
    let stressLevel: StressLevel

    @State private var animationProgress: CGFloat = 0

    var body: some View {
        Canvas { context, size in
            guard dataPoints.count > 1 else { return }

            let padding: CGFloat = 4
            let chartWidth = size.width - padding * 2
            let chartHeight = size.height - padding * 2

            // Find min/max for scaling
            let minHRV = dataPoints.map { $0.value }.min() ?? 0
            let maxHRV = dataPoints.map { $0.value }.max() ?? 100
            let range = max(maxHRV - minHRV, 20)

            // Draw optimal zone background
            let optimalBottom = ((40 - minHRV) / range) * chartHeight
            let optimalTop = ((70 - minHRV) / range) * chartHeight

            let zonePath = Path { path in
                path.addRect(CGRect(
                    x: padding,
                    y: size.height - padding - optimalTop,
                    width: chartWidth,
                    height: optimalTop - optimalBottom
                ))
            }
            context.fill(zonePath, with: .color(Color.green.opacity(0.1)))

            // Build line path
            var linePath = Path()
            for (index, point) in dataPoints.enumerated() {
                let x = padding + (CGFloat(index) / CGFloat(dataPoints.count - 1)) * chartWidth
                let normalizedY = (point.value - minHRV) / range
                let y = size.height - padding - (normalizedY * chartHeight)

                if index == 0 {
                    linePath.move(to: CGPoint(x: x, y: y))
                } else {
                    linePath.addLine(to: CGPoint(x: x, y: y))
                }
            }

            // Animate line drawing
            let animatedPath = linePath.trimmedPath(from: 0, to: animationProgress)

            // Draw line with gradient
            context.stroke(
                animatedPath,
                with: .linearGradient(
                    Gradient(colors: [
                        Color(red: 0.95, green: 0.35, blue: 0.35),
                        Color(red: 1.0, green: 0.75, blue: 0.3),
                        Color(red: 0.3, green: 0.7, blue: 0.9),
                        Color(red: 0.2, green: 0.78, blue: 0.45)
                    ]),
                    startPoint: CGPoint(x: padding, y: size.height / 2),
                    endPoint: CGPoint(x: size.width - padding, y: size.height / 2)
                ),
                style: StrokeStyle(lineWidth: 2, lineCap: .round, lineJoin: .round)
            )

            // Current position dot
            if animationProgress >= 1.0, let lastPoint = dataPoints.last {
                let x = size.width - padding
                let normalizedY = (lastPoint.value - minHRV) / range
                let y = size.height - padding - (normalizedY * chartHeight)

                let dotPath = Path(ellipseIn: CGRect(x: x - 4, y: y - 4, width: 8, height: 8))
                context.fill(dotPath, with: .color(stressLevel.color))

                // Pulse ring
                let pulsePath = Path(ellipseIn: CGRect(x: x - 8, y: y - 8, width: 16, height: 16))
                context.stroke(pulsePath, with: .color(stressLevel.color.opacity(0.3)), lineWidth: 2)
            }
        }
        .onAppear {
            withAnimation(.easeOut(duration: 1.5)) {
                animationProgress = 1.0
            }
        }
    }
}

// MARK: - Mood Logger Sheet
struct MoodLoggerSheet: View {
    let recentMoods: [StressMoodLog]
    @Environment(\.dismiss) private var dismiss
    @Environment(\.modelContext) private var modelContext
    @Environment(\.colorScheme) var colorScheme

    @State private var selectedMood: MoodType = .neutral
    @State private var selectedTrigger: StressTrigger = .work
    @State private var stressLevelValue: Int = 5
    @State private var notes: String = ""

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: 24) {
                    // Mood Selection - Fixed Grid Layout
                    VStack(alignment: .leading, spacing: 12) {
                        Text("How are you feeling?")
                            .font(.system(size: 16, weight: .semibold))
                            .foregroundColor(DesignSystem.Colors.gray80)

                        LazyVGrid(columns: [
                            GridItem(.flexible(), spacing: 8),
                            GridItem(.flexible(), spacing: 8),
                            GridItem(.flexible(), spacing: 8),
                            GridItem(.flexible(), spacing: 8)
                        ], spacing: 10) {
                            ForEach(MoodType.allCases, id: \.self) { mood in
                                MoodButton(
                                    mood: mood,
                                    isSelected: selectedMood == mood,
                                    action: { selectedMood = mood }
                                )
                            }
                        }
                    }
                    .padding(16)
                    .background(
                        RoundedRectangle(cornerRadius: 16)
                            .fill(colorScheme == .dark ? Color.white.opacity(0.05) : .white)
                    )

                    // Stress Trigger - Fixed Grid Layout
                    VStack(alignment: .leading, spacing: 12) {
                        Text("What's causing stress?")
                            .font(.system(size: 16, weight: .semibold))
                            .foregroundColor(DesignSystem.Colors.gray80)

                        LazyVGrid(columns: [
                            GridItem(.flexible(), spacing: 10),
                            GridItem(.flexible(), spacing: 10),
                            GridItem(.flexible(), spacing: 10)
                        ], spacing: 10) {
                            ForEach(StressTrigger.allCases, id: \.self) { trigger in
                                StressTriggerButton(
                                    trigger: trigger,
                                    isSelected: selectedTrigger == trigger,
                                    action: { selectedTrigger = trigger }
                                )
                            }
                        }
                    }
                    .padding(16)
                    .background(
                        RoundedRectangle(cornerRadius: 16)
                            .fill(colorScheme == .dark ? Color.white.opacity(0.05) : .white)
                    )

                    // Notes
                    VStack(alignment: .leading, spacing: 8) {
                        Text("Notes (optional)")
                            .font(.system(size: 16, weight: .semibold))
                            .foregroundColor(DesignSystem.Colors.gray80)

                        TextField("How are you feeling?", text: $notes, axis: .vertical)
                            .lineLimit(3...6)
                            .padding(12)
                            .background(Color.gray.opacity(0.1))
                            .clipShape(RoundedRectangle(cornerRadius: 12))
                    }
                    .padding(16)
                    .background(
                        RoundedRectangle(cornerRadius: 16)
                            .fill(colorScheme == .dark ? Color.white.opacity(0.05) : .white)
                    )

                    // Recent Moods
                    if !recentMoods.isEmpty {
                        VStack(alignment: .leading, spacing: 12) {
                            Text("Recent Logs")
                                .font(.system(size: 16, weight: .semibold))
                                .foregroundColor(DesignSystem.Colors.gray80)

                            ForEach(recentMoods.prefix(3)) { mood in
                                RecentMoodRow(mood: mood)
                            }
                        }
                        .padding(16)
                        .background(
                            RoundedRectangle(cornerRadius: 16)
                                .fill(colorScheme == .dark ? Color.white.opacity(0.05) : .white)
                        )
                    }
                }
                .padding(20)
            }
            .background(DesignSystem.Colors.appBackground)
            .navigationTitle("Log Mood")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") { dismiss() }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button("Save") {
                        saveMood()
                        dismiss()
                    }
                    .fontWeight(.semibold)
                }
            }
        }
    }

    private func saveMood() {
        let newMood = StressMoodLog(
            stressLevel: stressLevelValue,
            mood: selectedMood,
            triggers: [selectedTrigger.rawValue],
            notes: notes
        )
        // Persist to SwiftData
        modelContext.insert(newMood)
    }
}

// MARK: - Mood Button
struct MoodButton: View {
    let mood: MoodType
    let isSelected: Bool
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            VStack(spacing: 4) {
                Text(mood.emoji)
                    .font(.system(size: 28))
                Text(mood.displayName)
                    .font(.system(size: 9, weight: .medium))
                    .foregroundColor(isSelected ? .white : DesignSystem.Colors.gray60)
                    .lineLimit(1)
                    .minimumScaleFactor(0.7)
            }
            .frame(maxWidth: .infinity)
            .padding(.vertical, 10)
            .background(isSelected ? mood.color : Color.gray.opacity(0.1))
            .clipShape(RoundedRectangle(cornerRadius: 10))
            .overlay(
                RoundedRectangle(cornerRadius: 10)
                    .stroke(isSelected ? mood.color : Color.clear, lineWidth: 2)
            )
        }
    }
}

// MARK: - Stress Trigger Button
struct StressTriggerButton: View {
    let trigger: StressTrigger
    let isSelected: Bool
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            VStack(spacing: 4) {
                Image(systemName: trigger.icon)
                    .font(.system(size: 18))
                Text(trigger.displayName)
                    .font(.system(size: 11, weight: .medium))
            }
            .foregroundColor(isSelected ? .white : DesignSystem.Colors.gray60)
            .frame(maxWidth: .infinity)
            .padding(.vertical, 10)
            .background(isSelected ? Color.blue : Color.gray.opacity(0.1))
            .clipShape(RoundedRectangle(cornerRadius: 10))
        }
    }
}

// MARK: - Recent Mood Row
struct RecentMoodRow: View {
    let mood: StressMoodLog

    private var triggerDisplayName: String {
        if let firstTrigger = mood.triggers.first,
           let trigger = StressTrigger(rawValue: firstTrigger) {
            return trigger.displayName
        }
        return "General"
    }

    var body: some View {
        HStack(spacing: 12) {
            Text(mood.mood.emoji)
                .font(.system(size: 24))

            VStack(alignment: .leading, spacing: 2) {
                Text(mood.mood.displayName)
                    .font(.system(size: 14, weight: .medium))
                HStack(spacing: 4) {
                    Text(triggerDisplayName)
                        .font(.system(size: 12))
                        .foregroundColor(DesignSystem.Colors.gray60)
                    Text("•")
                        .foregroundColor(DesignSystem.Colors.gray40)
                    Text(mood.timestamp.formatted(date: .omitted, time: .shortened))
                        .font(.system(size: 12))
                        .foregroundColor(DesignSystem.Colors.gray60)
                }
            }

            Spacer()
        }
        .padding(12)
        .background(Color.gray.opacity(0.05))
        .clipShape(RoundedRectangle(cornerRadius: 10))
    }
}

// MARK: - Breathing Exercise Sheet
struct BreathingExerciseSheet: View {
    @Environment(\.dismiss) private var dismiss
    @State private var phase: BreathingPhase = .inhale
    @State private var circleScale: CGFloat = 0.5
    @State private var timer: Timer?
    @State private var cycleCount: Int = 0
    @State private var isActive: Bool = false

    var body: some View {
        NavigationStack {
            VStack(spacing: 32) {
                Spacer()

                // Breathing Circle
                ZStack {
                    // Outer glow
                    Circle()
                        .fill(
                            RadialGradient(
                                colors: [phase.color.opacity(0.3), Color.clear],
                                center: .center,
                                startRadius: 80,
                                endRadius: 150
                            )
                        )
                        .frame(width: 300, height: 300)
                        .scaleEffect(circleScale + 0.2)

                    // Main circle
                    Circle()
                        .fill(
                            LinearGradient(
                                colors: [phase.color, phase.color.opacity(0.8)],
                                startPoint: .topLeading,
                                endPoint: .bottomTrailing
                            )
                        )
                        .frame(width: 200, height: 200)
                        .scaleEffect(circleScale)
                        .shadow(color: phase.color.opacity(0.4), radius: 20)

                    // Inner circle
                    Circle()
                        .fill(Color.white.opacity(0.2))
                        .frame(width: 100, height: 100)
                        .scaleEffect(circleScale)

                    // Phase text
                    VStack(spacing: 4) {
                        Text(phase.instruction)
                            .font(.system(size: 24, weight: .semibold))
                            .foregroundColor(.white)
                        Text("\(Int(phase.duration))s")
                            .font(.system(size: 16, weight: .medium))
                            .foregroundColor(.white.opacity(0.8))
                    }
                }

                // Cycle counter
                Text("Cycle \(cycleCount + 1) of 4")
                    .font(.system(size: 16, weight: .medium))
                    .foregroundColor(DesignSystem.Colors.gray60)

                Spacer()

                // Start/Stop Button
                Button {
                    if isActive {
                        stopExercise()
                    } else {
                        startExercise()
                    }
                } label: {
                    Text(isActive ? "Stop" : "Start Breathing")
                        .font(.system(size: 18, weight: .semibold))
                        .foregroundColor(.white)
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 16)
                        .background(isActive ? Color.red : Color.blue)
                        .clipShape(RoundedRectangle(cornerRadius: 14))
                }
                .padding(.horizontal, 40)
                .padding(.bottom, 40)
            }
            .background(Color(red: 0.97, green: 0.97, blue: 0.98))
            .navigationTitle("Breathing Exercise")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Done") { dismiss() }
                }
            }
        }
    }

    private func startExercise() {
        isActive = true
        runPhase()
    }

    private func stopExercise() {
        isActive = false
        timer?.invalidate()
        timer = nil
        phase = .inhale
        circleScale = 0.5
        cycleCount = 0
    }

    private func runPhase() {
        guard isActive else { return }

        withAnimation(.easeInOut(duration: phase.duration)) {
            circleScale = phase.targetScale
        }

        timer = Timer.scheduledTimer(withTimeInterval: phase.duration, repeats: false) { _ in
            guard isActive else { return }

            switch phase {
            case .inhale:
                phase = .hold
            case .hold:
                phase = .exhale
            case .exhale:
                cycleCount += 1
                if cycleCount >= 4 {
                    stopExercise()
                    return
                }
                phase = .inhale
            }

            runPhase()
        }
    }
}

// MARK: - Breathing Phase
enum BreathingPhase {
    case inhale
    case hold
    case exhale

    var instruction: String {
        switch self {
        case .inhale: return "Breathe In"
        case .hold: return "Hold"
        case .exhale: return "Breathe Out"
        }
    }

    var duration: TimeInterval {
        switch self {
        case .inhale: return 4.0
        case .hold: return 4.0
        case .exhale: return 4.0
        }
    }

    var targetScale: CGFloat {
        switch self {
        case .inhale: return 1.0
        case .hold: return 1.0
        case .exhale: return 0.5
        }
    }

    var color: Color {
        switch self {
        case .inhale: return Color.blue
        case .hold: return Color.cyan
        case .exhale: return Color.blue.opacity(0.7)
        }
    }
}

// MARK: - Preview
#Preview {
    ScrollView {
        VStack(spacing: 20) {
            StressHRVCard()
        }
        .padding()
    }
    .background(Color(red: 0.965, green: 0.965, blue: 0.973))
}
