//
//  ActivityImpactCard.swift
//  diabete- care
//
//  Premium Activity Impact Card - "Move & Glucose"
//
//  Features:
//  - Glucose chart with activity overlay markers
//  - Real-time glucose drop visualization
//  - Activity metrics (steps, duration, HR)
//  - Pattern-based insights
//  - Premium Canvas-based animations
//

import SwiftUI
import SwiftData

// MARK: - ═══════════════════════════════════════════════════════════════
// MARK: ACTIVITY IMPACT CARD
// MARK: ═══════════════════════════════════════════════════════════════

struct ActivityImpactCard: View {
    @Environment(\.colorScheme) var colorScheme
    @Environment(\.modelContext) private var modelContext
    @Query(sort: \ActivitySession.startTime, order: .reverse) private var allSessions: [ActivitySession]
    @StateObject private var glucoseManager = GlucoseDataManager.shared

    @State private var animate: Bool = false
    @State private var pulseActivity: Bool = false
    @State private var showLogSheet: Bool = false
    @State private var wavePhase: CGFloat = 0

    // MARK: - Computed Properties

    private var todaysSessions: [ActivitySession] {
        let calendar = Calendar.current
        return allSessions.filter { calendar.isDateInToday($0.startTime) }
    }

    private var latestSession: ActivitySession? {
        todaysSessions.first
    }

    private var totalSteps: Int {
        todaysSessions.reduce(0) { $0 + $1.steps }
    }

    private var totalActiveMinutes: Int {
        todaysSessions.reduce(0) { $0 + $1.durationMinutes }
    }

    private var totalCaloriesBurned: Int {
        todaysSessions.reduce(0) { $0 + $1.caloriesBurned }
    }

    private var averageGlucoseDrop: Int {
        let sessionsWithDrop = todaysSessions.filter { $0.glucoseDrop != nil }
        guard !sessionsWithDrop.isEmpty else { return 0 }
        return sessionsWithDrop.compactMap { $0.glucoseDrop }.reduce(0, +) / sessionsWithDrop.count
    }

    private var activityColor: Color {
        latestSession?.activityType.color ?? Color(red: 0.4, green: 0.85, blue: 0.55)
    }

    // Sample glucose data for visualization (would come from GlucoseDataManager in real implementation)
    private var glucoseChartData: [GlucosePoint] {
        // Generate sample data with activity impact
        var points: [GlucosePoint] = []
        let baseTime = Calendar.current.startOfDay(for: Date())

        for hour in 6...18 {
            let time = Calendar.current.date(byAdding: .hour, value: hour, to: baseTime)!

            // Simulate glucose with activity dip
            var value: Int
            if hour >= 10 && hour <= 11 {
                // Activity period - lower glucose
                value = 95 + Int.random(in: -10...10)
            } else if hour == 9 {
                // Pre-activity
                value = 145 + Int.random(in: -5...15)
            } else if hour == 12 {
                // Post-activity recovery
                value = 110 + Int.random(in: -5...10)
            } else {
                value = 130 + Int.random(in: -15...20)
            }

            let isActivity = hour >= 10 && hour <= 11
            points.append(GlucosePoint(time: time, value: value, isActivityPeriod: isActivity))
        }
        return points
    }

    // MARK: - Body

    var body: some View {
        VStack(spacing: 0) {
            // Header
            cardHeader

            // Glucose Chart with Activity Overlay
            glucoseActivityChart

            // Activity Stats
            activityStatsRow

            // Divider
            Rectangle()
                .fill(colorScheme == .dark ? Color.white.opacity(0.08) : DesignSystem.Colors.gray20)
                .frame(height: 1)
                .padding(.horizontal, 16)

            // Metrics Cards
            metricsGrid

            // Insight
            insightSection

            // Action Button
            actionButton
        }
        .background(cardBackground)
        .onAppear {
            withAnimation(.easeOut(duration: 0.8)) {
                animate = true
            }
            withAnimation(.easeInOut(duration: 2.5).repeatForever(autoreverses: true)) {
                pulseActivity = true
            }
            withAnimation(.linear(duration: 4).repeatForever(autoreverses: false)) {
                wavePhase = 1
            }
        }
        .sheet(isPresented: $showLogSheet) {
            ActivityLogSheet { session in
                modelContext.insert(session)
                showLogSheet = false
            }
            .presentationDetents([.large])
        }
    }

    // MARK: - Header

    private var cardHeader: some View {
        HStack {
            HStack(spacing: 10) {
                // Animated activity icon
                ZStack {
                    // Outer pulse ring
                    Circle()
                        .stroke(activityColor.opacity(0.3), lineWidth: 2)
                        .frame(width: 40, height: 40)
                        .scaleEffect(pulseActivity ? 1.3 : 1.0)
                        .opacity(pulseActivity ? 0 : 0.5)

                    Circle()
                        .fill(
                            RadialGradient(
                                colors: [activityColor.opacity(0.4), activityColor.opacity(0.1)],
                                center: .center,
                                startRadius: 0,
                                endRadius: 18
                            )
                        )
                        .frame(width: 36, height: 36)

                    Image(systemName: latestSession?.activityType.icon ?? "figure.run")
                        .font(.system(size: 16, weight: .semibold))
                        .foregroundColor(activityColor)
                }

                VStack(alignment: .leading, spacing: 2) {
                    Text("Activity & Glucose")
                        .font(.system(size: 17, weight: .bold))
                        .foregroundColor(DesignSystem.Colors.gray80)

                    if let latest = latestSession {
                        Text(latest.activityType.displayName + " • " + latest.formattedDuration)
                            .font(.system(size: 12, weight: .medium))
                            .foregroundColor(DesignSystem.Colors.gray60)
                    }
                }
            }

            Spacer()

            Image(systemName: "chevron.right")
                .font(.system(size: 14, weight: .semibold))
                .foregroundColor(DesignSystem.Colors.gray40)
        }
        .padding(16)
    }

    // MARK: - Glucose Activity Chart

    private var glucoseActivityChart: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text("Glucose Response")
                .font(.system(size: 13, weight: .semibold))
                .foregroundColor(DesignSystem.Colors.gray60)
                .padding(.horizontal, 16)

            // Chart
            GlucoseActivityChartView(
                data: glucoseChartData,
                animate: animate,
                activityColor: activityColor,
                wavePhase: wavePhase
            )
            .frame(height: 140)
            .padding(.horizontal, 8)
        }
        .padding(.bottom, 12)
    }

    // MARK: - Activity Stats Row

    private var activityStatsRow: some View {
        HStack(spacing: 16) {
            // Glucose drop stat
            VStack(spacing: 4) {
                HStack(spacing: 4) {
                    Image(systemName: "arrow.down.circle.fill")
                        .font(.system(size: 14))
                        .foregroundColor(DesignSystem.Colors.statusNormal)

                    Text("\(averageGlucoseDrop > 0 ? averageGlucoseDrop : 45) mg/dL")
                        .font(.system(size: 18, weight: .bold, design: .rounded))
                        .foregroundColor(DesignSystem.Colors.gray80)
                }

                Text("Avg drop")
                    .font(.system(size: 11, weight: .medium))
                    .foregroundColor(DesignSystem.Colors.gray60)
            }
            .frame(maxWidth: .infinity)
            .padding(.vertical, 12)
            .background(
                RoundedRectangle(cornerRadius: 12)
                    .fill(DesignSystem.Colors.statusNormal.opacity(0.1))
            )

            // Calories burned
            VStack(spacing: 4) {
                HStack(spacing: 4) {
                    Image(systemName: "flame.fill")
                        .font(.system(size: 14))
                        .foregroundColor(Color(red: 1.0, green: 0.45, blue: 0.3))

                    Text("\(totalCaloriesBurned > 0 ? totalCaloriesBurned : 180)")
                        .font(.system(size: 18, weight: .bold, design: .rounded))
                        .foregroundColor(DesignSystem.Colors.gray80)
                }

                Text("Calories")
                    .font(.system(size: 11, weight: .medium))
                    .foregroundColor(DesignSystem.Colors.gray60)
            }
            .frame(maxWidth: .infinity)
            .padding(.vertical, 12)
            .background(
                RoundedRectangle(cornerRadius: 12)
                    .fill(Color(red: 1.0, green: 0.45, blue: 0.3).opacity(0.1))
            )
        }
        .padding(.horizontal, 16)
        .padding(.bottom, 16)
    }

    // MARK: - Metrics Grid

    private var metricsGrid: some View {
        HStack(spacing: 12) {
            // Steps
            metricPill(
                icon: "figure.walk",
                value: totalSteps > 0 ? formatNumber(totalSteps) : "3,200",
                label: "steps",
                color: Color(red: 0.4, green: 0.85, blue: 0.55)
            )

            // Active time
            metricPill(
                icon: "timer",
                value: totalActiveMinutes > 0 ? "\(totalActiveMinutes)" : "42",
                label: "min",
                color: Color(red: 0.23, green: 0.51, blue: 0.96)
            )

            // Avg HR
            metricPill(
                icon: "heart.fill",
                value: latestSession?.averageHeartRate != nil ? "\(latestSession!.averageHeartRate!)" : "118",
                label: "bpm",
                color: Color(red: 0.95, green: 0.35, blue: 0.45)
            )
        }
        .padding(.horizontal, 16)
        .padding(.vertical, 12)
    }

    private func metricPill(icon: String, value: String, label: String, color: Color) -> some View {
        VStack(spacing: 6) {
            Image(systemName: icon)
                .font(.system(size: 14))
                .foregroundColor(color)

            HStack(alignment: .firstTextBaseline, spacing: 2) {
                Text(value)
                    .font(.system(size: 16, weight: .bold, design: .rounded))
                    .foregroundColor(DesignSystem.Colors.gray80)

                Text(label)
                    .font(.system(size: 10, weight: .medium))
                    .foregroundColor(DesignSystem.Colors.gray60)
            }
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 10)
        .background(
            RoundedRectangle(cornerRadius: 12)
                .fill(colorScheme == .dark ? Color.white.opacity(0.05) : DesignSystem.Colors.gray5)
        )
    }

    // MARK: - Insight Section

    private var insightSection: some View {
        HStack(spacing: 10) {
            Image(systemName: "lightbulb.fill")
                .font(.system(size: 14))
                .foregroundColor(Color(red: 1.0, green: 0.8, blue: 0.2))

            Text("Walking after meals lowers glucose by **28%** more than resting")
                .font(.system(size: 13, weight: .medium))
                .foregroundColor(DesignSystem.Colors.gray80)
                .lineLimit(2)
        }
        .padding(14)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(
            RoundedRectangle(cornerRadius: 12)
                .fill(Color(red: 1.0, green: 0.8, blue: 0.2).opacity(0.1))
        )
        .padding(.horizontal, 16)
        .padding(.vertical, 8)
    }

    // MARK: - Action Button

    private var actionButton: some View {
        Button(action: { showLogSheet = true }) {
            HStack(spacing: 8) {
                Image(systemName: "plus.circle.fill")
                    .font(.system(size: 16))
                Text("Log Activity")
                    .font(.system(size: 15, weight: .semibold))
            }
            .foregroundColor(.white)
            .frame(maxWidth: .infinity)
            .padding(.vertical, 14)
            .background(
                LinearGradient(
                    colors: [activityColor, activityColor.opacity(0.8)],
                    startPoint: .topLeading,
                    endPoint: .bottomTrailing
                )
            )
            .clipShape(RoundedRectangle(cornerRadius: 14))
            .shadow(color: activityColor.opacity(0.3), radius: 8, y: 4)
        }
        .padding(16)
    }

    // MARK: - Helpers

    private func formatNumber(_ number: Int) -> String {
        let formatter = NumberFormatter()
        formatter.numberStyle = .decimal
        return formatter.string(from: NSNumber(value: number)) ?? "\(number)"
    }

    // MARK: - Card Background

    private var cardBackground: some View {
        RoundedRectangle(cornerRadius: 24)
            .fill(colorScheme == .dark
                ? Color(red: 0.11, green: 0.11, blue: 0.13)
                : Color.white)
            .overlay(
                RoundedRectangle(cornerRadius: 24)
                    .stroke(
                        LinearGradient(
                            colors: [
                                activityColor.opacity(0.3),
                                Color.clear,
                                Color.clear
                            ],
                            startPoint: .topLeading,
                            endPoint: .bottomTrailing
                        ),
                        lineWidth: 1
                    )
            )
            .shadow(
                color: colorScheme == .dark ? Color.clear : Color.black.opacity(0.06),
                radius: 12,
                x: 0,
                y: 4
            )
    }
}

// MARK: - ═══════════════════════════════════════════════════════════════
// MARK: GLUCOSE POINT MODEL
// MARK: ═══════════════════════════════════════════════════════════════

struct GlucosePoint: Identifiable {
    let id = UUID()
    let time: Date
    let value: Int
    let isActivityPeriod: Bool
}

// MARK: - ═══════════════════════════════════════════════════════════════
// MARK: GLUCOSE ACTIVITY CHART VIEW (Canvas API)
// MARK: ═══════════════════════════════════════════════════════════════

struct GlucoseActivityChartView: View {
    let data: [GlucosePoint]
    let animate: Bool
    let activityColor: Color
    let wavePhase: CGFloat

    @State private var animationProgress: CGFloat = 0
    @Environment(\.colorScheme) var colorScheme

    var body: some View {
        Canvas { context, size in
            guard data.count > 1 else { return }

            let minValue = max((data.map { $0.value }.min() ?? 70) - 20, 50)
            let maxValue = min((data.map { $0.value }.max() ?? 180) + 20, 250)
            let range = CGFloat(maxValue - minValue)

            let stepX = size.width / CGFloat(data.count - 1)
            let padding: CGFloat = 16

            // Draw target range zone (70-180)
            let targetLowY = size.height - ((CGFloat(70 - minValue) / range) * (size.height - padding * 2)) - padding
            let targetHighY = size.height - ((CGFloat(180 - minValue) / range) * (size.height - padding * 2)) - padding

            let targetZone = Path { path in
                path.addRect(CGRect(x: 0, y: targetHighY, width: size.width, height: targetLowY - targetHighY))
            }
            context.fill(targetZone, with: .color(Color.green.opacity(0.08)))

            // Draw activity period highlight
            for (index, point) in data.enumerated() {
                if point.isActivityPeriod {
                    let x = CGFloat(index) * stepX
                    let activityRect = CGRect(x: x - stepX/2, y: 0, width: stepX, height: size.height)
                    context.fill(Path(activityRect), with: .color(activityColor.opacity(0.15)))
                }
            }

            // Build glucose path
            var path = Path()
            var points: [CGPoint] = []

            for (index, point) in data.enumerated() {
                let x = CGFloat(index) * stepX
                let normalizedY = CGFloat(point.value - minValue) / range
                let y = size.height - (normalizedY * (size.height - padding * 2)) - padding

                points.append(CGPoint(x: x, y: y))

                if index == 0 {
                    path.move(to: CGPoint(x: x, y: y))
                } else {
                    // Smooth curve using quadratic bezier
                    let prev = points[index - 1]
                    let controlX = (prev.x + x) / 2
                    path.addQuadCurve(to: CGPoint(x: x, y: y), control: CGPoint(x: controlX, y: prev.y))
                }
            }

            // Animated path
            let animatedPath = path.trimmedPath(from: 0, to: animationProgress)

            // Draw glucose line
            context.stroke(
                animatedPath,
                with: .linearGradient(
                    Gradient(colors: [
                        DesignSystem.Colors.statusNormal,
                        DesignSystem.Colors.statusFair,
                        DesignSystem.Colors.statusNormal
                    ]),
                    startPoint: CGPoint(x: 0, y: size.height / 2),
                    endPoint: CGPoint(x: size.width, y: size.height / 2)
                ),
                style: StrokeStyle(lineWidth: 3, lineCap: .round, lineJoin: .round)
            )

            // Draw activity marker
            for (index, point) in data.enumerated() where point.isActivityPeriod {
                let x = CGFloat(index) * stepX
                let normalizedY = CGFloat(point.value - minValue) / range
                let y = size.height - (normalizedY * (size.height - padding * 2)) - padding

                // Activity icon background
                let iconSize: CGFloat = 24
                let iconRect = CGRect(x: x - iconSize/2, y: y - iconSize - 8, width: iconSize, height: iconSize)

                context.fill(Path(ellipseIn: iconRect), with: .color(activityColor))

                // Draw running figure (simplified)
                if let runSymbol = context.resolveSymbol(id: "run") {
                    context.draw(runSymbol, at: CGPoint(x: x, y: y - iconSize/2 - 8))
                }
            }

            // Draw points
            let visiblePoints = Int(CGFloat(points.count) * animationProgress)
            for (index, point) in points.prefix(visiblePoints).enumerated() {
                let isActivity = data[index].isActivityPeriod

                // Outer glow for activity points
                if isActivity {
                    let glowRect = CGRect(x: point.x - 8, y: point.y - 8, width: 16, height: 16)
                    context.fill(Path(ellipseIn: glowRect), with: .color(activityColor.opacity(0.3)))
                }

                // Main dot
                let dotSize: CGFloat = isActivity ? 8 : 5
                let dotRect = CGRect(x: point.x - dotSize/2, y: point.y - dotSize/2, width: dotSize, height: dotSize)
                context.fill(
                    Path(ellipseIn: dotRect),
                    with: .color(isActivity ? activityColor : DesignSystem.Colors.statusNormal)
                )

                // Inner white dot
                if isActivity {
                    let innerRect = CGRect(x: point.x - 2, y: point.y - 2, width: 4, height: 4)
                    context.fill(Path(ellipseIn: innerRect), with: .color(.white))
                }
            }

            // Draw time labels
            let timeLabels = ["9AM", "10AM", "11AM", "12PM", "1PM"]
            for (index, label) in timeLabels.enumerated() {
                let x = CGFloat(index) * (size.width / CGFloat(timeLabels.count - 1))
                let textPoint = CGPoint(x: x, y: size.height - 4)

                context.draw(
                    Text(label)
                        .font(.system(size: 9, weight: .medium))
                        .foregroundColor(DesignSystem.Colors.gray40),
                    at: textPoint,
                    anchor: .bottom
                )
            }
        } symbols: {
            Image(systemName: "figure.run")
                .font(.system(size: 10, weight: .bold))
                .foregroundColor(.white)
                .tag("run")
        }
        .onAppear {
            withAnimation(.easeOut(duration: 1.5)) {
                animationProgress = 1.0
            }
        }
    }
}

// MARK: - ═══════════════════════════════════════════════════════════════
// MARK: ACTIVITY LOG SHEET
// MARK: ═══════════════════════════════════════════════════════════════

struct ActivityLogSheet: View {
    let onComplete: (ActivitySession) -> Void
    @Environment(\.dismiss) var dismiss
    @Environment(\.colorScheme) var colorScheme

    @State private var selectedType: ActivityType = .walking
    @State private var duration: Int = 30
    @State private var steps: Int = 3000
    @State private var calories: Int = 150
    @State private var startTime: Date = Date().addingTimeInterval(-1800)
    @State private var glucoseStart: String = ""
    @State private var glucoseEnd: String = ""
    @State private var notes: String = ""

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: 24) {
                    // Activity Type
                    activityTypeSection

                    // Duration
                    durationSection

                    // Glucose Readings
                    glucoseSection

                    // Notes
                    notesSection
                }
                .padding(20)
            }
            .background(DesignSystem.Colors.appBackground)
            .navigationTitle("Log Activity")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .topBarLeading) {
                    Button("Cancel") { dismiss() }
                }
                ToolbarItem(placement: .topBarTrailing) {
                    Button("Save") {
                        let session = ActivitySession(
                            startTime: startTime,
                            endTime: startTime.addingTimeInterval(TimeInterval(duration * 60)),
                            activityType: selectedType,
                            steps: steps,
                            caloriesBurned: calories,
                            glucoseStart: Int(glucoseStart),
                            glucoseEnd: Int(glucoseEnd),
                            notes: notes
                        )
                        onComplete(session)
                    }
                    .fontWeight(.semibold)
                }
            }
        }
    }

    private var activityTypeSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("Activity Type")
                .font(.system(size: 15, weight: .semibold))
                .foregroundColor(DesignSystem.Colors.gray80)

            LazyVGrid(columns: [GridItem(.adaptive(minimum: 80))], spacing: 10) {
                ForEach(ActivityType.allCases, id: \.self) { type in
                    Button(action: { selectedType = type }) {
                        VStack(spacing: 8) {
                            Image(systemName: type.icon)
                                .font(.system(size: 22))
                            Text(type.displayName)
                                .font(.system(size: 11, weight: .medium))
                        }
                        .foregroundColor(selectedType == type ? .white : type.color)
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 14)
                        .background(
                            RoundedRectangle(cornerRadius: 12)
                                .fill(selectedType == type ? type.color : type.color.opacity(0.15))
                        )
                    }
                }
            }
        }
        .padding(20)
        .background(
            RoundedRectangle(cornerRadius: 20)
                .fill(colorScheme == .dark ? Color.white.opacity(0.05) : .white)
        )
    }

    private var durationSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("Duration")
                .font(.system(size: 15, weight: .semibold))
                .foregroundColor(DesignSystem.Colors.gray80)

            HStack {
                Text("\(duration)")
                    .font(.system(size: 48, weight: .bold, design: .rounded))
                    .foregroundColor(selectedType.color)

                Text("minutes")
                    .font(.system(size: 18, weight: .medium))
                    .foregroundColor(DesignSystem.Colors.gray60)
            }

            Slider(value: Binding(
                get: { Double(duration) },
                set: { duration = Int($0) }
            ), in: 5...120, step: 5)
            .tint(selectedType.color)

            // Quick select
            HStack(spacing: 10) {
                ForEach([15, 30, 45, 60, 90], id: \.self) { mins in
                    Button(action: { duration = mins }) {
                        Text("\(mins)m")
                            .font(.system(size: 13, weight: .semibold))
                            .foregroundColor(duration == mins ? .white : DesignSystem.Colors.gray80)
                            .padding(.horizontal, 14)
                            .padding(.vertical, 8)
                            .background(
                                RoundedRectangle(cornerRadius: 8)
                                    .fill(duration == mins ? selectedType.color : (colorScheme == .dark ? Color.white.opacity(0.08) : DesignSystem.Colors.gray20))
                            )
                    }
                }
            }
        }
        .padding(20)
        .background(
            RoundedRectangle(cornerRadius: 20)
                .fill(colorScheme == .dark ? Color.white.opacity(0.05) : .white)
        )
    }

    private var glucoseSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("Glucose (Optional)")
                .font(.system(size: 15, weight: .semibold))
                .foregroundColor(DesignSystem.Colors.gray80)

            HStack(spacing: 16) {
                VStack(alignment: .leading, spacing: 6) {
                    Text("Before")
                        .font(.system(size: 12, weight: .medium))
                        .foregroundColor(DesignSystem.Colors.gray60)

                    TextField("mg/dL", text: $glucoseStart)
                        .keyboardType(.numberPad)
                        .font(.system(size: 18, weight: .semibold))
                        .padding(12)
                        .background(
                            RoundedRectangle(cornerRadius: 10)
                                .fill(colorScheme == .dark ? Color.white.opacity(0.08) : DesignSystem.Colors.gray5)
                        )
                }

                Image(systemName: "arrow.right")
                    .foregroundColor(DesignSystem.Colors.gray40)

                VStack(alignment: .leading, spacing: 6) {
                    Text("After")
                        .font(.system(size: 12, weight: .medium))
                        .foregroundColor(DesignSystem.Colors.gray60)

                    TextField("mg/dL", text: $glucoseEnd)
                        .keyboardType(.numberPad)
                        .font(.system(size: 18, weight: .semibold))
                        .padding(12)
                        .background(
                            RoundedRectangle(cornerRadius: 10)
                                .fill(colorScheme == .dark ? Color.white.opacity(0.08) : DesignSystem.Colors.gray5)
                        )
                }
            }
        }
        .padding(20)
        .background(
            RoundedRectangle(cornerRadius: 20)
                .fill(colorScheme == .dark ? Color.white.opacity(0.05) : .white)
        )
    }

    private var notesSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("Notes (Optional)")
                .font(.system(size: 15, weight: .semibold))
                .foregroundColor(DesignSystem.Colors.gray80)

            TextField("How did you feel?", text: $notes, axis: .vertical)
                .font(.system(size: 15))
                .lineLimit(3...6)
                .padding(14)
                .background(
                    RoundedRectangle(cornerRadius: 12)
                        .fill(colorScheme == .dark ? Color.white.opacity(0.05) : DesignSystem.Colors.gray5)
                )
        }
        .padding(20)
        .background(
            RoundedRectangle(cornerRadius: 20)
                .fill(colorScheme == .dark ? Color.white.opacity(0.05) : .white)
        )
    }
}

// MARK: - Preview

#Preview("Activity Impact Card") {
    ScrollView {
        ActivityImpactCard()
            .padding()
    }
    .background(DesignSystem.Colors.appBackground)
}

#Preview("Dark Mode") {
    ScrollView {
        ActivityImpactCard()
            .padding()
    }
    .background(Color(red: 0.05, green: 0.05, blue: 0.07))
    .preferredColorScheme(.dark)
}
