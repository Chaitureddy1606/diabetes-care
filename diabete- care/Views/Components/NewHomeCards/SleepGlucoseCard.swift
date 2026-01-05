//
//  SleepGlucoseCard.swift
//  diabete- care
//
//  Premium Sleep & Glucose Card - "Night Patterns"
//
//  Features:
//  - Sleep stage timeline visualization
//  - Overnight glucose trend overlay
//  - Dawn phenomenon detection
//  - Sleep quality → glucose correlation
//  - Premium Canvas-based animations
//

import SwiftUI
import SwiftData

// MARK: - ═══════════════════════════════════════════════════════════════
// MARK: SLEEP & GLUCOSE CARD
// MARK: ═══════════════════════════════════════════════════════════════

struct SleepGlucoseCard: View {
    @Environment(\.colorScheme) var colorScheme
    @Environment(\.modelContext) private var modelContext
    @Query(sort: \SleepSession.bedtime, order: .reverse) private var allSessions: [SleepSession]

    @State private var animate: Bool = false
    @State private var breathe: Bool = false
    @State private var moonPhase: CGFloat = 0
    @State private var showLogSheet: Bool = false

    // MARK: - Computed Properties

    private var lastNightSession: SleepSession? {
        let calendar = Calendar.current
        let yesterday = calendar.date(byAdding: .day, value: -1, to: Date())!
        return allSessions.first { calendar.isDate($0.bedtime, inSameDayAs: yesterday) || calendar.isDateInToday($0.bedtime) }
    }

    // Sample data for demo
    private var sleepDuration: String {
        lastNightSession?.formattedDuration ?? "7h 32m"
    }

    private var sleepQuality: SleepQuality {
        lastNightSession?.sleepQuality ?? .good
    }

    private var deepSleepMins: Int {
        lastNightSession?.deepSleepMinutes ?? 105
    }

    private var remSleepMins: Int {
        lastNightSession?.remSleepMinutes ?? 120
    }

    private var lightSleepMins: Int {
        lastNightSession?.lightSleepMinutes ?? 227
    }

    private var dawnRise: Int {
        lastNightSession?.dawnRise ?? 18
    }

    private var overnightGlucoseAvg: Int {
        lastNightSession?.overnightGlucoseAvg ?? 115
    }

    private var hasDawnPhenomenon: Bool {
        dawnRise > 15
    }

    private var sleepColor: Color {
        Color(red: 0.4, green: 0.5, blue: 0.9)
    }

    // Sleep stages data for visualization
    private var sleepStages: [SleepStage] {
        // Generate sample sleep stages
        [
            SleepStage(type: .deep, startHour: 23, durationMins: 45),
            SleepStage(type: .light, startHour: 23.75, durationMins: 30),
            SleepStage(type: .rem, startHour: 0.25, durationMins: 25),
            SleepStage(type: .light, startHour: 0.67, durationMins: 35),
            SleepStage(type: .deep, startHour: 1.25, durationMins: 60),
            SleepStage(type: .light, startHour: 2.25, durationMins: 40),
            SleepStage(type: .rem, startHour: 2.92, durationMins: 45),
            SleepStage(type: .light, startHour: 3.67, durationMins: 50),
            SleepStage(type: .rem, startHour: 4.5, durationMins: 50),
            SleepStage(type: .light, startHour: 5.33, durationMins: 77)
        ]
    }

    // MARK: - Body

    var body: some View {
        VStack(spacing: 0) {
            // Header with moon animation
            cardHeader

            // Sleep Duration Hero
            sleepDurationSection

            // Sleep Stages Timeline
            sleepStagesTimeline

            // Overnight Glucose
            overnightGlucoseSection

            // Stats Grid
            statsGrid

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
            withAnimation(.easeInOut(duration: 3.0).repeatForever(autoreverses: true)) {
                breathe = true
            }
            withAnimation(.linear(duration: 10).repeatForever(autoreverses: false)) {
                moonPhase = 1
            }
        }
        .sheet(isPresented: $showLogSheet) {
            SleepLogSheet { session in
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
                // Animated moon icon with stars
                ZStack {
                    // Orbiting stars
                    ForEach(0..<3, id: \.self) { i in
                        Circle()
                            .fill(Color.white.opacity(0.6))
                            .frame(width: 3, height: 3)
                            .offset(
                                x: cos(moonPhase * .pi * 2 + CGFloat(i) * .pi * 2 / 3) * 18,
                                y: sin(moonPhase * .pi * 2 + CGFloat(i) * .pi * 2 / 3) * 18
                            )
                    }

                    // Moon glow
                    Circle()
                        .fill(
                            RadialGradient(
                                colors: [sleepColor.opacity(0.4), sleepColor.opacity(0.1)],
                                center: .center,
                                startRadius: 0,
                                endRadius: 20
                            )
                        )
                        .frame(width: 40, height: 40)
                        .scaleEffect(breathe ? 1.15 : 1.0)

                    Image(systemName: "moon.fill")
                        .font(.system(size: 18, weight: .semibold))
                        .foregroundColor(sleepColor)
                }

                VStack(alignment: .leading, spacing: 2) {
                    Text("Sleep & Glucose")
                        .font(.system(size: 17, weight: .bold))
                        .foregroundColor(DesignSystem.Colors.gray80)

                    Text("Last night")
                        .font(.system(size: 12, weight: .medium))
                        .foregroundColor(DesignSystem.Colors.gray60)
                }
            }

            Spacer()

            // Quality badge
            HStack(spacing: 4) {
                Image(systemName: sleepQuality.icon)
                    .font(.system(size: 11))
                Text(sleepQuality.displayName)
                    .font(.system(size: 12, weight: .semibold))
            }
            .foregroundColor(sleepQuality.color)
            .padding(.horizontal, 10)
            .padding(.vertical, 5)
            .background(
                Capsule()
                    .fill(sleepQuality.color.opacity(0.15))
            )

            Image(systemName: "chevron.right")
                .font(.system(size: 14, weight: .semibold))
                .foregroundColor(DesignSystem.Colors.gray40)
                .padding(.leading, 8)
        }
        .padding(16)
    }

    // MARK: - Sleep Duration

    private var sleepDurationSection: some View {
        VStack(spacing: 8) {
            // Large duration display
            HStack(alignment: .firstTextBaseline, spacing: 4) {
                Text(sleepDuration)
                    .font(.system(size: 48, weight: .bold, design: .rounded))
                    .foregroundColor(DesignSystem.Colors.gray80)
                    .opacity(animate ? 1 : 0)
                    .offset(y: animate ? 0 : 10)
                    .animation(.spring(response: 0.6, dampingFraction: 0.8).delay(0.2), value: animate)
            }

            // Time range
            HStack(spacing: 8) {
                Image(systemName: "bed.double.fill")
                    .font(.system(size: 12))
                    .foregroundColor(DesignSystem.Colors.gray60)

                Text("11:00 PM → 6:32 AM")
                    .font(.system(size: 13, weight: .medium))
                    .foregroundColor(DesignSystem.Colors.gray60)
            }
        }
        .padding(.bottom, 16)
    }

    // MARK: - Sleep Stages Timeline

    private var sleepStagesTimeline: some View {
        VStack(alignment: .leading, spacing: 8) {
            // Legend
            HStack(spacing: 16) {
                legendItem(color: SleepStageType.deep.color, label: "Deep")
                legendItem(color: SleepStageType.light.color, label: "Light")
                legendItem(color: SleepStageType.rem.color, label: "REM")
            }
            .padding(.horizontal, 16)

            // Timeline visualization
            SleepStagesTimelineView(
                stages: sleepStages,
                animate: animate
            )
            .frame(height: 50)
            .padding(.horizontal, 8)

            // Time labels
            HStack {
                Text("11PM")
                Spacer()
                Text("2AM")
                Spacer()
                Text("5AM")
                Spacer()
                Text("6:30AM")
            }
            .font(.system(size: 10, weight: .medium))
            .foregroundColor(DesignSystem.Colors.gray40)
            .padding(.horizontal, 16)
        }
        .padding(.bottom, 16)
    }

    private func legendItem(color: Color, label: String) -> some View {
        HStack(spacing: 4) {
            RoundedRectangle(cornerRadius: 2)
                .fill(color)
                .frame(width: 12, height: 8)
            Text(label)
                .font(.system(size: 11, weight: .medium))
                .foregroundColor(DesignSystem.Colors.gray60)
        }
    }

    // MARK: - Overnight Glucose

    private var overnightGlucoseSection: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text("Overnight Glucose")
                .font(.system(size: 13, weight: .semibold))
                .foregroundColor(DesignSystem.Colors.gray60)
                .padding(.horizontal, 16)

            // Mini glucose chart
            OvernightGlucoseChartView(
                animate: animate,
                dawnRise: dawnRise
            )
            .frame(height: 60)
            .padding(.horizontal, 8)
        }
        .padding(.vertical, 12)
        .background(
            RoundedRectangle(cornerRadius: 16)
                .fill(colorScheme == .dark ? Color.white.opacity(0.03) : DesignSystem.Colors.gray5)
        )
        .padding(.horizontal, 16)
        .padding(.bottom, 12)
    }

    // MARK: - Stats Grid

    private var statsGrid: some View {
        HStack(spacing: 10) {
            // Stable/Dawn status
            VStack(spacing: 6) {
                Image(systemName: hasDawnPhenomenon ? "sunrise.fill" : "checkmark.circle.fill")
                    .font(.system(size: 18))
                    .foregroundColor(hasDawnPhenomenon ? DesignSystem.Colors.statusFair : DesignSystem.Colors.statusNormal)

                Text(hasDawnPhenomenon ? "Dawn: +\(dawnRise)" : "Stable")
                    .font(.system(size: 13, weight: .bold))
                    .foregroundColor(DesignSystem.Colors.gray80)

                Text(hasDawnPhenomenon ? "mg/dL rise" : "Overnight")
                    .font(.system(size: 10, weight: .medium))
                    .foregroundColor(DesignSystem.Colors.gray60)
            }
            .frame(maxWidth: .infinity)
            .padding(.vertical, 12)
            .background(
                RoundedRectangle(cornerRadius: 12)
                    .fill(hasDawnPhenomenon ? DesignSystem.Colors.statusFair.opacity(0.1) : DesignSystem.Colors.statusNormal.opacity(0.1))
            )

            // Deep sleep
            VStack(spacing: 6) {
                Image(systemName: "powersleep")
                    .font(.system(size: 18))
                    .foregroundColor(SleepStageType.deep.color)

                Text("\(deepSleepMins / 60)h \(deepSleepMins % 60)m")
                    .font(.system(size: 13, weight: .bold))
                    .foregroundColor(DesignSystem.Colors.gray80)

                Text("Deep sleep")
                    .font(.system(size: 10, weight: .medium))
                    .foregroundColor(DesignSystem.Colors.gray60)
            }
            .frame(maxWidth: .infinity)
            .padding(.vertical, 12)
            .background(
                RoundedRectangle(cornerRadius: 12)
                    .fill(SleepStageType.deep.color.opacity(0.1))
            )

            // REM sleep
            VStack(spacing: 6) {
                Image(systemName: "brain.head.profile")
                    .font(.system(size: 18))
                    .foregroundColor(SleepStageType.rem.color)

                Text("\(remSleepMins / 60)h \(remSleepMins % 60)m")
                    .font(.system(size: 13, weight: .bold))
                    .foregroundColor(DesignSystem.Colors.gray80)

                Text("REM sleep")
                    .font(.system(size: 10, weight: .medium))
                    .foregroundColor(DesignSystem.Colors.gray60)
            }
            .frame(maxWidth: .infinity)
            .padding(.vertical, 12)
            .background(
                RoundedRectangle(cornerRadius: 12)
                    .fill(SleepStageType.rem.color.opacity(0.1))
            )
        }
        .padding(.horizontal, 16)
        .padding(.bottom, 12)
    }

    // MARK: - Insight Section

    private var insightSection: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text("Sleep Quality Impact")
                .font(.system(size: 13, weight: .semibold))
                .foregroundColor(DesignSystem.Colors.gray60)

            HStack(spacing: 16) {
                // Good sleep stat
                VStack(spacing: 4) {
                    HStack(spacing: 4) {
                        Image(systemName: "moon.fill")
                            .font(.system(size: 12))
                            .foregroundColor(sleepQuality.color)
                        Text("Good sleep")
                            .font(.system(size: 12, weight: .medium))
                            .foregroundColor(DesignSystem.Colors.gray60)
                    }

                    Text("TIR 82%")
                        .font(.system(size: 16, weight: .bold))
                        .foregroundColor(DesignSystem.Colors.statusNormal)
                }
                .frame(maxWidth: .infinity)

                // Divider
                Rectangle()
                    .fill(DesignSystem.Colors.gray20)
                    .frame(width: 1, height: 40)

                // Poor sleep stat
                VStack(spacing: 4) {
                    HStack(spacing: 4) {
                        Image(systemName: "moon.zzz.fill")
                            .font(.system(size: 12))
                            .foregroundColor(DesignSystem.Colors.gray40)
                        Text("Poor sleep")
                            .font(.system(size: 12, weight: .medium))
                            .foregroundColor(DesignSystem.Colors.gray60)
                    }

                    Text("TIR 61%")
                        .font(.system(size: 16, weight: .bold))
                        .foregroundColor(DesignSystem.Colors.statusFair)
                }
                .frame(maxWidth: .infinity)
            }
            .padding(14)
            .background(
                RoundedRectangle(cornerRadius: 12)
                    .fill(colorScheme == .dark ? Color.white.opacity(0.03) : DesignSystem.Colors.gray5)
            )

            // Insight text
            HStack(spacing: 8) {
                Image(systemName: "lightbulb.fill")
                    .font(.system(size: 12))
                    .foregroundColor(Color(red: 1.0, green: 0.8, blue: 0.2))

                Text("6+ hours sleep correlates with **21%** better TIR")
                    .font(.system(size: 12, weight: .medium))
                    .foregroundColor(DesignSystem.Colors.gray80)
            }
            .padding(.top, 4)
        }
        .padding(.horizontal, 16)
        .padding(.bottom, 12)
    }

    // MARK: - Action Button

    private var actionButton: some View {
        Button(action: { showLogSheet = true }) {
            HStack(spacing: 8) {
                Image(systemName: "bed.double.fill")
                    .font(.system(size: 15))
                Text("Log Sleep")
                    .font(.system(size: 15, weight: .semibold))
            }
            .foregroundColor(.white)
            .frame(maxWidth: .infinity)
            .padding(.vertical, 14)
            .background(
                LinearGradient(
                    colors: [sleepColor, sleepColor.opacity(0.8)],
                    startPoint: .topLeading,
                    endPoint: .bottomTrailing
                )
            )
            .clipShape(RoundedRectangle(cornerRadius: 14))
            .shadow(color: sleepColor.opacity(0.3), radius: 8, y: 4)
        }
        .padding(16)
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
                                sleepColor.opacity(0.3),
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
// MARK: SLEEP STAGE MODELS
// MARK: ═══════════════════════════════════════════════════════════════

struct SleepStage: Identifiable {
    let id = UUID()
    let type: SleepStageType
    let startHour: Double // Hours after 11 PM (e.g., 0 = 11 PM, 1.5 = 12:30 AM)
    let durationMins: Int
}

enum SleepStageType {
    case deep
    case light
    case rem
    case awake

    var color: Color {
        switch self {
        case .deep: return Color(red: 0.25, green: 0.35, blue: 0.8)
        case .light: return Color(red: 0.55, green: 0.65, blue: 0.95)
        case .rem: return Color(red: 0.7, green: 0.45, blue: 0.9)
        case .awake: return Color(red: 0.95, green: 0.75, blue: 0.3)
        }
    }

    var height: CGFloat {
        switch self {
        case .deep: return 1.0
        case .light: return 0.4
        case .rem: return 0.7
        case .awake: return 0.2
        }
    }
}

// MARK: - ═══════════════════════════════════════════════════════════════
// MARK: SLEEP STAGES TIMELINE VIEW (Canvas API)
// MARK: ═══════════════════════════════════════════════════════════════

struct SleepStagesTimelineView: View {
    let stages: [SleepStage]
    let animate: Bool

    @State private var animationProgress: CGFloat = 0
    @Environment(\.colorScheme) var colorScheme

    var body: some View {
        Canvas { context, size in
            let totalHours: CGFloat = 7.5 // 11 PM to 6:30 AM
            let hourWidth = size.width / totalHours
            let maxHeight = size.height * 0.9
            let baselineY = size.height

            // Draw baseline
            var baselinePath = Path()
            baselinePath.move(to: CGPoint(x: 0, y: baselineY - 2))
            baselinePath.addLine(to: CGPoint(x: size.width, y: baselineY - 2))
            context.stroke(baselinePath, with: .color(Color.gray.opacity(0.3)), lineWidth: 1)

            // Draw stages
            for stage in stages {
                let startX = CGFloat(stage.startHour < 12 ? stage.startHour : stage.startHour - 23) * hourWidth
                let width = (CGFloat(stage.durationMins) / 60.0) * hourWidth
                let height = maxHeight * stage.type.height * animationProgress

                let rect = CGRect(
                    x: max(0, startX),
                    y: baselineY - height,
                    width: min(width, size.width - startX),
                    height: height
                )

                let roundedRect = RoundedRectangle(cornerRadius: 3)
                    .path(in: rect)

                // Gradient fill
                context.fill(
                    roundedRect,
                    with: .linearGradient(
                        Gradient(colors: [stage.type.color, stage.type.color.opacity(0.6)]),
                        startPoint: CGPoint(x: rect.midX, y: rect.minY),
                        endPoint: CGPoint(x: rect.midX, y: rect.maxY)
                    )
                )
            }
        }
        .onAppear {
            withAnimation(.easeOut(duration: 1.2).delay(0.3)) {
                animationProgress = 1.0
            }
        }
    }
}

// MARK: - ═══════════════════════════════════════════════════════════════
// MARK: OVERNIGHT GLUCOSE CHART VIEW
// MARK: ═══════════════════════════════════════════════════════════════

struct OvernightGlucoseChartView: View {
    let animate: Bool
    let dawnRise: Int

    @State private var animationProgress: CGFloat = 0
    @Environment(\.colorScheme) var colorScheme

    // Sample overnight glucose data
    private var glucoseData: [Int] {
        // Stable overnight with dawn rise
        [120, 115, 112, 108, 105, 102, 105, 110, 115, 120, 125, 130, 138]
    }

    var body: some View {
        Canvas { context, size in
            let minValue = 80
            let maxValue = 160
            let range = CGFloat(maxValue - minValue)

            let stepX = size.width / CGFloat(glucoseData.count - 1)
            let padding: CGFloat = 8

            // Draw target range
            let targetLowY = size.height - ((CGFloat(70 - minValue) / range) * (size.height - padding * 2)) - padding
            let targetHighY = size.height - ((CGFloat(140 - minValue) / range) * (size.height - padding * 2)) - padding

            // Build path
            var path = Path()
            var points: [CGPoint] = []

            for (index, value) in glucoseData.enumerated() {
                let x = CGFloat(index) * stepX
                let normalizedY = CGFloat(value - minValue) / range
                let y = size.height - (normalizedY * (size.height - padding * 2)) - padding

                points.append(CGPoint(x: x, y: y))

                if index == 0 {
                    path.move(to: CGPoint(x: x, y: y))
                } else {
                    path.addLine(to: CGPoint(x: x, y: y))
                }
            }

            // Animated stroke
            let animatedPath = path.trimmedPath(from: 0, to: animationProgress)

            context.stroke(
                animatedPath,
                with: .linearGradient(
                    Gradient(colors: [
                        DesignSystem.Colors.statusNormal,
                        DesignSystem.Colors.statusNormal,
                        dawnRise > 15 ? DesignSystem.Colors.statusFair : DesignSystem.Colors.statusNormal
                    ]),
                    startPoint: CGPoint(x: 0, y: size.height / 2),
                    endPoint: CGPoint(x: size.width, y: size.height / 2)
                ),
                style: StrokeStyle(lineWidth: 2.5, lineCap: .round, lineJoin: .round)
            )

            // Fill under curve
            var fillPath = path
            fillPath.addLine(to: CGPoint(x: size.width, y: size.height))
            fillPath.addLine(to: CGPoint(x: 0, y: size.height))
            fillPath.closeSubpath()

            context.fill(
                fillPath,
                with: .linearGradient(
                    Gradient(colors: [DesignSystem.Colors.statusNormal.opacity(0.2), Color.clear]),
                    startPoint: CGPoint(x: 0, y: 0),
                    endPoint: CGPoint(x: 0, y: size.height)
                )
            )

            // Dawn rise indicator
            if dawnRise > 15 {
                let dawnStartX = size.width * 0.7
                let dawnLine = Path { path in
                    path.move(to: CGPoint(x: dawnStartX, y: 0))
                    path.addLine(to: CGPoint(x: dawnStartX, y: size.height))
                }
                context.stroke(dawnLine, with: .color(DesignSystem.Colors.statusFair.opacity(0.5)), style: StrokeStyle(lineWidth: 1, dash: [4, 4]))

                // Dawn label
                context.draw(
                    Text("Dawn")
                        .font(.system(size: 8, weight: .medium))
                        .foregroundColor(DesignSystem.Colors.statusFair),
                    at: CGPoint(x: dawnStartX + 16, y: 8)
                )
            }

            // Time labels
            let timeLabels = ["12AM", "3AM", "6AM"]
            for (index, label) in timeLabels.enumerated() {
                let x = CGFloat(index) * (size.width / CGFloat(timeLabels.count - 1))
                context.draw(
                    Text(label)
                        .font(.system(size: 8, weight: .medium))
                        .foregroundColor(DesignSystem.Colors.gray40),
                    at: CGPoint(x: x, y: size.height - 2),
                    anchor: .bottom
                )
            }
        }
        .onAppear {
            withAnimation(.easeOut(duration: 1.0).delay(0.5)) {
                animationProgress = 1.0
            }
        }
    }
}

// MARK: - ═══════════════════════════════════════════════════════════════
// MARK: SLEEP LOG SHEET
// MARK: ═══════════════════════════════════════════════════════════════

struct SleepLogSheet: View {
    let onComplete: (SleepSession) -> Void
    @Environment(\.dismiss) var dismiss
    @Environment(\.colorScheme) var colorScheme

    @State private var bedtime: Date = Calendar.current.date(bySettingHour: 23, minute: 0, second: 0, of: Date())!
    @State private var wakeTime: Date = Calendar.current.date(bySettingHour: 7, minute: 0, second: 0, of: Date())!
    @State private var quality: SleepQuality = .good
    @State private var notes: String = ""

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: 24) {
                    // Time pickers
                    timeSection

                    // Quality selector
                    qualitySection

                    // Notes
                    notesSection
                }
                .padding(20)
            }
            .background(DesignSystem.Colors.appBackground)
            .navigationTitle("Log Sleep")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .topBarLeading) {
                    Button("Cancel") { dismiss() }
                }
                ToolbarItem(placement: .topBarTrailing) {
                    Button("Save") {
                        let session = SleepSession(
                            bedtime: bedtime,
                            wakeTime: wakeTime,
                            sleepQuality: quality,
                            notes: notes
                        )
                        onComplete(session)
                    }
                    .fontWeight(.semibold)
                }
            }
        }
    }

    private var timeSection: some View {
        VStack(spacing: 16) {
            HStack {
                VStack(alignment: .leading, spacing: 8) {
                    Label("Bedtime", systemImage: "bed.double.fill")
                        .font(.system(size: 14, weight: .semibold))
                        .foregroundColor(DesignSystem.Colors.gray60)

                    DatePicker("", selection: $bedtime, displayedComponents: .hourAndMinute)
                        .datePickerStyle(.compact)
                        .labelsHidden()
                }

                Spacer()

                VStack(alignment: .trailing, spacing: 8) {
                    Label("Wake time", systemImage: "sunrise.fill")
                        .font(.system(size: 14, weight: .semibold))
                        .foregroundColor(DesignSystem.Colors.gray60)

                    DatePicker("", selection: $wakeTime, displayedComponents: .hourAndMinute)
                        .datePickerStyle(.compact)
                        .labelsHidden()
                }
            }

            // Duration display
            let duration = wakeTime.timeIntervalSince(bedtime)
            let hours = Int(duration) / 3600
            let minutes = (Int(duration) % 3600) / 60

            Text("\(hours)h \(minutes)m")
                .font(.system(size: 32, weight: .bold, design: .rounded))
                .foregroundColor(Color(red: 0.4, green: 0.5, blue: 0.9))
        }
        .padding(20)
        .background(
            RoundedRectangle(cornerRadius: 20)
                .fill(colorScheme == .dark ? Color.white.opacity(0.05) : .white)
        )
    }

    private var qualitySection: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("Sleep Quality")
                .font(.system(size: 15, weight: .semibold))
                .foregroundColor(DesignSystem.Colors.gray80)

            HStack(spacing: 10) {
                ForEach(SleepQuality.allCases, id: \.self) { q in
                    Button(action: { quality = q }) {
                        VStack(spacing: 6) {
                            Image(systemName: q.icon)
                                .font(.system(size: 20))
                            Text(q.displayName)
                                .font(.system(size: 11, weight: .medium))
                        }
                        .foregroundColor(quality == q ? .white : q.color)
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 14)
                        .background(
                            RoundedRectangle(cornerRadius: 12)
                                .fill(quality == q ? q.color : q.color.opacity(0.15))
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

    private var notesSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("Notes (Optional)")
                .font(.system(size: 15, weight: .semibold))
                .foregroundColor(DesignSystem.Colors.gray80)

            TextField("How did you sleep?", text: $notes, axis: .vertical)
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

#Preview("Sleep & Glucose Card") {
    ScrollView {
        SleepGlucoseCard()
            .padding()
    }
    .background(DesignSystem.Colors.appBackground)
}

#Preview("Dark Mode") {
    ScrollView {
        SleepGlucoseCard()
            .padding()
    }
    .background(Color(red: 0.05, green: 0.05, blue: 0.07))
    .preferredColorScheme(.dark)
}
