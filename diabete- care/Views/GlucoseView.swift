//
//  GlucoseView.swift
//  diabete- care
//
//  Glucose Monitoring Tab View with Circadian Rhythm Dial
//  Exceptional UI for logging and viewing glucose readings
//
//  Features:
//  - Circadian Rhythm Dial for glucose logging
//  - Glucose history with trend visualization
//  - AI insights and pattern detection
//  - Quick stats and time-in-range metrics
//

import SwiftUI
import SwiftData

// MARK: - Glucose Reading Model

struct GlucoseReading: Identifiable {
    let id = UUID()
    let value: Int
    let mealContext: MealContext
    let timestamp: Date
    let notes: String?
    
    var status: String {
        GlucoseRange.label(for: value)
    }
    
    var color: Color {
        GlucoseRange.color(for: value)
    }
}

// MARK: - Glucose View

struct GlucoseView: View {
    @StateObject private var glucoseManager = GlucoseDataManager.shared
    @StateObject private var guidanceEngine = GlucoseGuidanceEngine.shared
    @State private var showingLogSheet = false
    @State private var glucoseValue: Int = 120
    @State private var mealContext: MealContext = .fasting
    @State private var measurementTime: Date = Date()
    @State private var selectedTimeRange: TimeRange = .today
    @State private var isGuidanceExpanded: Bool = false

    @Environment(\.colorScheme) var colorScheme
    @Environment(\.modelContext) private var modelContext
    
    // Computed properties from shared manager
    private var readings: [GlucoseReading] {
        glucoseManager.readings
    }
    
    private var currentGlucoseTrend: GlucoseTrend {
        glucoseManager.glucoseTrend
    }
    
    private var glucoseChangeValue: Int {
        glucoseManager.glucoseChange
    }
    
    enum TimeRange: String, CaseIterable {
        case today = "Today"
        case week = "7 Days"
        case month = "30 Days"
        case threeMonths = "90 Days"
    }
    
    // Computed guidance based on current state (pure function - no state mutation)
    private var currentGuidance: GuidanceResult {
        guidanceEngine.generateGuidanceSync(
            currentGlucose: glucoseManager.currentGlucose,
            trend: currentGlucoseTrend,
            readings: readings,
            recentMeals: Array(readings.prefix(3).map { $0.mealContext })
        )
    }
    
    var body: some View {
        NavigationStack {
            ScrollView(showsIndicators: false) {
                VStack(spacing: 24) {
                    // Premium Wave Orb Card (NEW - Option C)
                    waveOrbHeroCard
                    
                    // Real-Time Guidance Card
                    guidanceCardSection
                    
                    // HbA1c Projection Card with Speedometer Gauge
                    HbA1cProjectionCard(readings: readings)
                    
                    // Glucose Variability Card
                    GlucoseVariabilityCard(readings: readings)
                    
                    // Glucose Heat Map Calendar
                    GlucoseHeatMapCalendar(readings: readings)
                    
                    // Glucose Risk Radar
                    GlucoseRiskRadar(readings: readings)
                    
                    // Time in Range Summary
                    TimeInRangeSummaryCard(readings: readings)
                    
                    // Ambulatory Glucose Profile
                    GlucoseAGPCard(readings: readings)
                    
                    // AI-Powered Insights
                    GlucoseInsightsCard(readings: readings)
                    
                    // 3D Glucose Rollercoaster
                    GlucoseRollercoasterCard(readings: readings)
                    
                    // Predictive Glucose Timeline
                    PredictiveGlucoseTimelineCard(readings: readings)
                }
                .padding(.horizontal, 16)
                .padding(.top, 8)
                .padding(.bottom, 32)
            }
            .background(DesignSystem.Colors.appBackground.ignoresSafeArea())
            .navigationTitle("Glucose")
            .navigationBarTitleDisplayMode(.large)
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    HStack(spacing: 12) {
                        // Reset button for testing - clears ALL data
                        Button(action: {
                            resetAllData()
                        }) {
                            Image(systemName: "arrow.counterclockwise.circle.fill")
                                .font(.system(size: 22))
                                .foregroundColor(DesignSystem.Colors.glucoseHigh)
                        }
                        
                        // Add reading button
                        Button(action: { showingLogSheet = true }) {
                            Image(systemName: "plus.circle.fill")
                                .font(.system(size: 24))
                                .foregroundColor(DesignSystem.Colors.teal)
                        }
                    }
                }
            }
            .sheet(isPresented: $showingLogSheet) {
                OneStepGlucoseLoggerView { value, cleanMealType, time in
                    // Convert CleanMealType to MealContext
                    let context = cleanMealType.toMealContext()
                    // Use shared manager to log reading (updates both screens)
                    glucoseManager.logReading(value: value, context: context, time: time)
                }
                .presentationDetents([.large])
                .presentationDragIndicator(.visible)
            }
        }
    }
    
    // MARK: - Wave Orb Hero Card (Premium Option C)
    
    private var waveOrbHeroCard: some View {
        VStack(spacing: 16) {
            // Main Wave Orb Card
            if let lastReading = readings.first {
                GlucoseWaveOrbCard(
                    glucoseValue: lastReading.value,
                    trend: currentGlucoseTrend,
                    timestamp: lastReading.timestamp,
                    changeValue: glucoseChangeValue,
                    changeTimeMinutes: 30
                )
            } else {
                // Empty state with wave orb
                GlucoseWaveOrbCard(
                    glucoseValue: 100,
                    trend: .stable,
                    timestamp: Date(),
                    changeValue: 0,
                    changeTimeMinutes: 30
                )
                .overlay(
                    VStack(spacing: 12) {
                        Text("No readings yet")
                            .font(.system(size: 16, weight: .medium))
                            .foregroundColor(.white.opacity(0.8))
                        
                        Text("Tap + to log your first glucose reading")
                            .font(.system(size: 14, weight: .regular))
                            .foregroundColor(.white.opacity(0.5))
                    }
                    .padding()
                    .background(
                        RoundedRectangle(cornerRadius: 16)
                            .fill(Color.black.opacity(0.6))
                    )
                )
            }
            
            // Stats summary row
            statsRow
                .bevelCard(cornerRadius: 20, padding: 16)
        }
    }
    
    // MARK: - Guidance Card Section
    
    @ViewBuilder
    private var guidanceCardSection: some View {
        let guidance = currentGuidance
        
        // Calculate time in range locally
        let timeInRange = calculateTimeInRange()
        
        // Show different card styles based on guidance level
        if guidance.level == .stable || guidance.level == .improving {
            // Minimal stable card for optimal glucose
            StableGuidanceCard(guidance: guidance, timeInRangePercent: timeInRange)
        } else {
            // Full expandable card for warnings/urgent
            GlucoseGuidanceCard(
                guidance: guidance,
                isExpanded: isGuidanceExpanded,
                onToggleExpand: {
                    withAnimation(.spring(response: 0.35, dampingFraction: 0.8)) {
                        isGuidanceExpanded.toggle()
                    }
                }
            )
        }
    }
    
    // Calculate time in range locally (pure function)
    private func calculateTimeInRange() -> Int {
        guard !readings.isEmpty else { return 70 }
        let inRange = readings.filter { $0.value >= 70 && $0.value <= 180 }.count
        return (inRange * 100) / readings.count
    }
    
    // MARK: - Legacy Hero Stats Card (Kept for reference)
    
    private var heroStatsCard: some View {
        VStack(spacing: 20) {
            // Current/Last reading
            lastReadingSection
            
            Divider()
                .background(DesignSystem.Colors.divider)
            
            // Stats row
            statsRow
        }
        .bevelCardLarge()
    }
    
    @ViewBuilder
    private var lastReadingSection: some View {
        if let lastReading = readings.first {
            HStack(alignment: .top) {
                VStack(alignment: .leading, spacing: 8) {
                    Text("Last Reading")
                        .font(.system(size: 14, weight: .medium))
                        .foregroundColor(colorScheme == .dark ? .white.opacity(0.6) : DesignSystem.Colors.gray60)
                    
                    HStack(alignment: .firstTextBaseline, spacing: 6) {
                        Text("\(lastReading.value)")
                            .font(.system(size: 48, weight: .bold, design: .rounded))
                            .foregroundColor(lastReading.color)
                        
                        Text("mg/dL")
                            .font(.system(size: 16, weight: .medium))
                            .foregroundColor(colorScheme == .dark ? .white.opacity(0.5) : DesignSystem.Colors.gray60)
                    }
                    
                    HStack(spacing: 8) {
                        // Status badge
                        HStack(spacing: 4) {
                            Circle()
                                .fill(lastReading.color)
                                .frame(width: 8, height: 8)
                            
                            Text(lastReading.status)
                                .font(.system(size: 13, weight: .semibold))
                                .foregroundColor(lastReading.color)
                        }
                        
                        Text("•")
                            .foregroundColor(colorScheme == .dark ? .white.opacity(0.3) : DesignSystem.Colors.gray40)
                        
                        // Time ago
                        Text(timeAgo(from: lastReading.timestamp))
                            .font(.system(size: 13, weight: .regular))
                            .foregroundColor(colorScheme == .dark ? .white.opacity(0.5) : DesignSystem.Colors.gray60)
                    }
                }
                
                Spacer()
                
                // Mini trend indicator
                VStack(spacing: 4) {
                    ZStack {
                        Circle()
                            .fill(lastReading.color.opacity(0.15))
                            .frame(width: 60, height: 60)
                        
                        Image(systemName: "drop.fill")
                            .font(.system(size: 28))
                            .foregroundColor(lastReading.color)
                    }
                    
                    Text(lastReading.mealContext.shortLabel)
                        .font(.system(size: 11, weight: .medium))
                        .foregroundColor(colorScheme == .dark ? .white.opacity(0.5) : DesignSystem.Colors.gray60)
                }
            }
        } else {
            // Empty state
            VStack(spacing: 12) {
                Image(systemName: "drop")
                    .font(.system(size: 40))
                    .foregroundColor(colorScheme == .dark ? .white.opacity(0.3) : DesignSystem.Colors.gray40)
                
                Text("No readings yet")
                    .font(.system(size: 16, weight: .medium))
                    .foregroundColor(colorScheme == .dark ? .white.opacity(0.6) : DesignSystem.Colors.gray60)
                
                Text("Tap + to log your first glucose reading")
                    .font(.system(size: 14, weight: .regular))
                    .foregroundColor(colorScheme == .dark ? .white.opacity(0.4) : DesignSystem.Colors.gray40)
            }
            .frame(maxWidth: .infinity)
            .padding(.vertical, 20)
        }
    }
    
    private var statsRow: some View {
        HStack(spacing: 0) {
            StatItem(
                title: "Average",
                value: "\(averageGlucose)",
                unit: "mg/dL",
                color: GlucoseRange.color(for: averageGlucose)
            )
            
            Divider()
                .frame(height: 40)
                .background(colorScheme == .dark ? Color.white.opacity(0.1) : Color.black.opacity(0.05))
            
            StatItem(
                title: "In Range",
                value: "\(timeInRange)",
                unit: "%",
                color: Color(red: 0.20, green: 0.78, blue: 0.35)
            )
            
            Divider()
                .frame(height: 40)
                .background(colorScheme == .dark ? Color.white.opacity(0.1) : Color.black.opacity(0.05))
            
            StatItem(
                title: "Readings",
                value: "\(readings.count)",
                unit: "today",
                color: Color(red: 0.08, green: 0.72, blue: 0.65)
            )
        }
    }
    
    // MARK: - Quick Actions Row
    
    private var quickActionsRow: some View {
        HStack(spacing: 12) {
            QuickActionCard(
                icon: "plus.circle.fill",
                title: "Log Reading",
                color: Color(red: 0.08, green: 0.72, blue: 0.65)
            ) {
                showingLogSheet = true
            }
            
            QuickActionCard(
                icon: "chart.line.uptrend.xyaxis",
                title: "View Trends",
                color: Color(red: 0.29, green: 0.53, blue: 0.91)
            ) {
                // Navigate to trends
            }
            
            QuickActionCard(
                icon: "doc.text.fill",
                title: "Export",
                color: Color(red: 0.69, green: 0.32, blue: 0.87)
            ) {
                // Export data
            }
        }
    }
    
    // MARK: - Time Range Selector
    
    private var timeRangeSelector: some View {
        HStack(spacing: 8) {
            ForEach(TimeRange.allCases, id: \.rawValue) { range in
                Button(action: {
                    withAnimation(.spring(response: 0.3)) {
                        selectedTimeRange = range
                    }
                }) {
                    Text(range.rawValue)
                        .font(.system(size: 13, weight: selectedTimeRange == range ? .semibold : .medium))
                        .foregroundColor(
                            selectedTimeRange == range
                                ? .white
                                : (colorScheme == .dark ? .white.opacity(0.6) : DesignSystem.Colors.gray60)
                        )
                        .padding(.horizontal, 16)
                        .padding(.vertical, 8)
                        .background(
                            Capsule()
                                .fill(
                                    selectedTimeRange == range
                                        ? Color(red: 0.08, green: 0.72, blue: 0.65)
                                        : (colorScheme == .dark ? Color.white.opacity(0.1) : Color.black.opacity(0.05))
                                )
                        )
                }
            }
            
            Spacer()
        }
    }
    
    // MARK: - Glucose Trend Card
    
    private var glucoseTrendCard: some View {
        VStack(alignment: .leading, spacing: 16) {
            HStack {
                Text("Glucose Trend")
                    .font(.system(size: 18, weight: .semibold))
                    .foregroundColor(colorScheme == .dark ? .white : DesignSystem.Colors.gray80)
                
                Spacer()
                
                Text(selectedTimeRange.rawValue)
                    .font(.system(size: 13, weight: .medium))
                    .foregroundColor(colorScheme == .dark ? .white.opacity(0.5) : DesignSystem.Colors.gray60)
            }
            
            // Simple trend visualization
            if readings.isEmpty {
                Text("No data available")
                    .font(.system(size: 14))
                    .foregroundColor(colorScheme == .dark ? .white.opacity(0.4) : DesignSystem.Colors.gray40)
                    .frame(maxWidth: .infinity, alignment: .center)
                    .padding(.vertical, 40)
            } else {
                GlucoseTrendChart(readings: readings)
                    .frame(height: 180)
            }
            
            // Target zone indicator
            HStack(spacing: 16) {
                HStack(spacing: 6) {
                    Rectangle()
                        .fill(Color(red: 0.20, green: 0.78, blue: 0.35).opacity(0.3))
                        .frame(width: 20, height: 8)
                        .cornerRadius(2)
                    
                    Text("Target Zone (70-180)")
                        .font(.system(size: 11, weight: .medium))
                        .foregroundColor(colorScheme == .dark ? .white.opacity(0.5) : DesignSystem.Colors.gray60)
                }
                
                Spacer()
            }
        }
        .bevelCard(cornerRadius: 20, padding: 20)
    }
    
    // MARK: - Recent Readings Section
    
    private var recentReadingsSection: some View {
        VStack(alignment: .leading, spacing: 16) {
            HStack {
                Text("Recent Readings")
                    .font(.system(size: 18, weight: .semibold))
                    .foregroundColor(colorScheme == .dark ? .white : DesignSystem.Colors.gray80)
                
                Spacer()
                
                Button(action: {}) {
                    Text("See All")
                        .font(.system(size: 14, weight: .medium))
                        .foregroundColor(Color(red: 0.08, green: 0.72, blue: 0.65))
                }
            }
            
            if readings.isEmpty {
                Text("No readings logged yet")
                    .font(.system(size: 14))
                    .foregroundColor(colorScheme == .dark ? .white.opacity(0.4) : DesignSystem.Colors.gray40)
                    .frame(maxWidth: .infinity, alignment: .center)
                    .padding(.vertical, 20)
            } else {
                VStack(spacing: 12) {
                    ForEach(readings.prefix(5)) { reading in
                        ReadingRow(reading: reading)
                    }
                }
            }
        }
        .bevelCard(cornerRadius: 20, padding: 20)
    }
    
    // MARK: - AI Insights Card
    
    private var aiInsightsCard: some View {
        VStack(alignment: .leading, spacing: 16) {
            HStack {
                Image(systemName: "brain.head.profile")
                    .font(.system(size: 20))
                    .foregroundColor(Color(red: 0.69, green: 0.32, blue: 0.87))
                
                Text("AI Insights")
                    .font(.system(size: 18, weight: .semibold))
                    .foregroundColor(colorScheme == .dark ? .white : DesignSystem.Colors.gray80)
                
                Spacer()
                
                Text("BETA")
                    .font(.system(size: 10, weight: .bold))
                    .foregroundColor(.white)
                    .padding(.horizontal, 8)
                    .padding(.vertical, 4)
                    .background(
                        Capsule()
                            .fill(Color(red: 0.69, green: 0.32, blue: 0.87))
                    )
            }
            
            VStack(alignment: .leading, spacing: 12) {
                InsightRow(
                    icon: "chart.line.uptrend.xyaxis",
                    text: "Your glucose tends to spike after rice-heavy lunches. Consider smaller portions.",
                    color: Color(red: 1.0, green: 0.58, blue: 0.0)
                )
                
                InsightRow(
                    icon: "moon.stars.fill",
                    text: "Your fasting glucose has improved 12% this week. Great progress!",
                    color: Color(red: 0.20, green: 0.78, blue: 0.35)
                )
                
                InsightRow(
                    icon: "clock.fill",
                    text: "Best time for post-meal readings: 2 hours after eating.",
                    color: Color(red: 0.08, green: 0.72, blue: 0.65)
                )
            }
        }
        .bevelCard(cornerRadius: 20, padding: 20)
    }
    
    // MARK: - Helper Properties
    
    private var averageGlucose: Int {
        guard !readings.isEmpty else { return 0 }
        let sum = readings.reduce(0) { $0 + $1.value }
        return sum / readings.count
    }
    
    private var timeInRange: Int {
        guard !readings.isEmpty else { return 0 }
        let inRange = readings.filter { $0.value >= 70 && $0.value <= 180 }.count
        return (inRange * 100) / readings.count
    }
    
    // MARK: - Helper Functions
    
    private func timeAgo(from date: Date) -> String {
        let seconds = Int(-date.timeIntervalSinceNow)
        if seconds < 60 {
            return "Just now"
        } else if seconds < 3600 {
            let minutes = seconds / 60
            return "\(minutes) min ago"
        } else if seconds < 86400 {
            let hours = seconds / 3600
            return "\(hours) hr ago"
        } else {
            let days = seconds / 86400
            return "\(days) days ago"
        }
    }

    // MARK: - Reset All Data (Testing)

    private func resetAllData() {
        // Reset glucose readings (UserDefaults)
        glucoseManager.resetAllReadings()

        // Delete all SwiftData records for testing
        do {
            // Delete all HydrationLogs
            try modelContext.delete(model: HydrationLog.self)

            // Delete all InsulinDoses
            try modelContext.delete(model: InsulinDose.self)

            // Delete all ActivitySessions
            try modelContext.delete(model: ActivitySession.self)

            // Delete all SleepSessions
            try modelContext.delete(model: SleepSession.self)

            // Delete all StressMoodLogs
            try modelContext.delete(model: StressMoodLog.self)

            // Delete all Medications and related
            try modelContext.delete(model: Medication.self)
            try modelContext.delete(model: MedicationLog.self)
            try modelContext.delete(model: MedicationReminder.self)

            // Delete all Nutrition data
            try modelContext.delete(model: FoodItem.self)
            try modelContext.delete(model: NutritionMealEntry.self)
            try modelContext.delete(model: DailyNutritionGoal.self)

            // Delete Home Screen Card data
            try modelContext.delete(model: FootHealthCheck.self)
            try modelContext.delete(model: SymptomLog.self)
            try modelContext.delete(model: KetoneReading.self)
            try modelContext.delete(model: ScheduledMealEntry.self)
            try modelContext.delete(model: DailyCarbBudget.self)

            // Save changes
            try modelContext.save()

            print("✅ All data reset successfully!")
        } catch {
            print("❌ Error resetting data: \(error)")
        }

        // Haptic feedback
        HapticManager.triggerLightImpact()
    }

}

// MARK: - Supporting Views

struct StatItem: View {
    let title: String
    let value: String
    let unit: String
    let color: Color
    
    @Environment(\.colorScheme) var colorScheme
    
    var body: some View {
        VStack(spacing: 4) {
            Text(title)
                .font(.system(size: 12, weight: .medium))
                .foregroundColor(colorScheme == .dark ? .white.opacity(0.5) : DesignSystem.Colors.gray60)
            
            HStack(alignment: .firstTextBaseline, spacing: 2) {
                Text(value)
                    .font(.system(size: 20, weight: .bold, design: .rounded))
                    .foregroundColor(color)
                
                Text(unit)
                    .font(.system(size: 11, weight: .medium))
                    .foregroundColor(colorScheme == .dark ? .white.opacity(0.4) : DesignSystem.Colors.gray40)
            }
        }
        .frame(maxWidth: .infinity)
    }
}

struct QuickActionCard: View {
    let icon: String
    let title: String
    let color: Color
    let action: () -> Void
    
    @Environment(\.colorScheme) var colorScheme
    
    var body: some View {
        Button(action: action) {
            VStack(spacing: 10) {
                ZStack {
                    Circle()
                        .fill(color.opacity(0.15))
                        .frame(width: 44, height: 44)
                    
                    Image(systemName: icon)
                        .font(.system(size: 20))
                        .foregroundColor(color)
                }
                
                Text(title)
                    .font(.system(size: 12, weight: .medium))
                    .foregroundColor(colorScheme == .dark ? .white.opacity(0.8) : DesignSystem.Colors.gray80)
            }
            .frame(maxWidth: .infinity)
            .bevelCard(cornerRadius: 16, padding: 16)
        }
    }
}

struct ReadingRow: View {
    let reading: GlucoseReading
    
    @Environment(\.colorScheme) var colorScheme
    
    var body: some View {
        HStack(spacing: 12) {
            // Color indicator
            Circle()
                .fill(reading.color)
                .frame(width: 10, height: 10)
            
            // Value
            Text("\(reading.value)")
                .font(.system(size: 18, weight: .bold, design: .rounded))
                .foregroundColor(reading.color)
            
            Text("mg/dL")
                .font(.system(size: 12, weight: .medium))
                .foregroundColor(colorScheme == .dark ? .white.opacity(0.4) : DesignSystem.Colors.gray40)
            
            Spacer()
            
            // Meal context
            HStack(spacing: 4) {
                Image(systemName: reading.mealContext.icon)
                    .font(.system(size: 12))
                    .foregroundColor(reading.mealContext.color)
                
                Text(reading.mealContext.shortLabel)
                    .font(.system(size: 12, weight: .medium))
                    .foregroundColor(colorScheme == .dark ? .white.opacity(0.6) : DesignSystem.Colors.gray60)
            }
            
            // Time
            Text(formatTime(reading.timestamp))
                .font(.system(size: 12, weight: .regular))
                .foregroundColor(colorScheme == .dark ? .white.opacity(0.4) : DesignSystem.Colors.gray40)
        }
        .padding(.vertical, 8)
    }
    
    private func formatTime(_ date: Date) -> String {
        let formatter = DateFormatter()
        formatter.dateFormat = "h:mm a"
        return formatter.string(from: date)
    }
}

struct InsightRow: View {
    let icon: String
    let text: String
    let color: Color
    
    @Environment(\.colorScheme) var colorScheme
    
    var body: some View {
        HStack(alignment: .top, spacing: 12) {
            Image(systemName: icon)
                .font(.system(size: 16))
                .foregroundColor(color)
                .frame(width: 24)
            
            Text(text)
                .font(.system(size: 14, weight: .regular))
                .foregroundColor(colorScheme == .dark ? .white.opacity(0.8) : DesignSystem.Colors.gray80)
                .fixedSize(horizontal: false, vertical: true)
        }
    }
}

// MARK: - Glucose Trend Chart

struct GlucoseTrendChart: View {
    let readings: [GlucoseReading]
    
    @Environment(\.colorScheme) var colorScheme
    
    var body: some View {
        GeometryReader { geometry in
            let width = geometry.size.width
            let height = geometry.size.height
            
            ZStack {
                // Target zone background
                Rectangle()
                    .fill(Color(red: 0.20, green: 0.78, blue: 0.35).opacity(0.1))
                    .frame(height: height * 0.4)
                    .offset(y: height * 0.1)
                
                // Grid lines
                VStack(spacing: 0) {
                    ForEach([250, 180, 100, 70], id: \.self) { value in
                        HStack {
                            Text("\(value)")
                                .font(.system(size: 10))
                                .foregroundColor(colorScheme == .dark ? .white.opacity(0.3) : DesignSystem.Colors.gray40)
                                .frame(width: 30, alignment: .trailing)
                            
                            Rectangle()
                                .fill(colorScheme == .dark ? Color.white.opacity(0.1) : Color.black.opacity(0.05))
                                .frame(height: 1)
                        }
                        
                        if value != 70 {
                            Spacer()
                        }
                    }
                }
                
                // Data points and line
                if !readings.isEmpty {
                    let sortedReadings = readings.sorted { $0.timestamp < $1.timestamp }
                    let points = sortedReadings.enumerated().map { index, reading -> CGPoint in
                        let x = 40 + (width - 50) * CGFloat(index) / CGFloat(max(1, sortedReadings.count - 1))
                        let normalizedY = CGFloat(reading.value - 50) / 220.0 // 50-270 range
                        let y = height - (normalizedY * height)
                        return CGPoint(x: x, y: y)
                    }
                    
                    // Line
                    Path { path in
                        for (index, point) in points.enumerated() {
                            if index == 0 {
                                path.move(to: point)
                            } else {
                                path.addLine(to: point)
                            }
                        }
                    }
                    .stroke(
                        Color(red: 0.08, green: 0.72, blue: 0.65),
                        style: StrokeStyle(lineWidth: 2, lineCap: .round, lineJoin: .round)
                    )
                    
                    // Points
                    ForEach(Array(sortedReadings.enumerated()), id: \.element.id) { index, reading in
                        Group {
                            if index < points.count {
                                Circle()
                                    .fill(reading.color)
                                    .frame(width: 8, height: 8)
                                    .position(points[index])
                            }
                        }
                    }
                }
            }
        }
    }
}

// MARK: - Preview

#Preview {
    GlucoseView()
}

#Preview("Light Mode") {
    GlucoseView()
        .preferredColorScheme(.light)
}
