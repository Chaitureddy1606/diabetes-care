//
//  HydrationTrackerCard.swift
//  diabete- care
//
//  Premium Hydration Tracker Card - "Water Balance"
//
//  Features:
//  - Animated water glass fill using Canvas API
//  - Wave animation effect
//  - Hourly intake timeline
//  - High glucose hydration alerts
//  - Quick log buttons
//

import SwiftUI
import SwiftData

// MARK: - ═══════════════════════════════════════════════════════════════
// MARK: HYDRATION TRACKER CARD
// MARK: ═══════════════════════════════════════════════════════════════

struct HydrationTrackerCard: View {
    @Environment(\.colorScheme) var colorScheme
    @Environment(\.modelContext) private var modelContext
    @Query(sort: \HydrationLog.timestamp, order: .reverse) private var allLogs: [HydrationLog]
    @StateObject private var glucoseManager = GlucoseDataManager.shared

    @State private var animate: Bool = false
    @State private var wavePhase: CGFloat = 0
    @State private var dropPhase: CGFloat = 0
    @State private var shouldPour: Bool = false
    @State private var showLogSheet: Bool = false
    @State private var showQuickAdd: Bool = false
    @State private var lastProgress: Double = 0

    // MARK: - Computed Properties

    private var todaysLogs: [HydrationLog] {
        let calendar = Calendar.current
        return allLogs.filter { calendar.isDateInToday($0.timestamp) }
    }

    private var totalIntake: Int {
        todaysLogs.reduce(0) { $0 + $1.amount }
    }

    private var dailyTarget: Int {
        2500 // ml - TODO: Make configurable based on weight/activity
    }

    private var progress: Double {
        min(Double(totalIntake) / Double(dailyTarget), 1.0)
    }

    private var percentComplete: Int {
        Int(progress * 100)
    }

    private var hourlyIntake: [Int: Int] {
        var intake: [Int: Int] = [:]
        for log in todaysLogs {
            let hour = Calendar.current.component(.hour, from: log.timestamp)
            intake[hour, default: 0] += log.amount
        }
        return intake
    }

    private var currentGlucose: Int {
        glucoseManager.currentGlucose
    }

    private var needsExtraHydration: Bool {
        currentGlucose > 200
    }

    private var waterColor: Color {
        Color(red: 0.2, green: 0.6, blue: 0.95)
    }

    private var statusMessage: String {
        if progress >= 1.0 {
            return "Goal reached!"
        } else if progress >= 0.75 {
            return "Almost there"
        } else if progress >= 0.5 {
            return "Good progress"
        } else if progress >= 0.25 {
            return "Keep drinking"
        } else {
            return "Behind target"
        }
    }

    private var statusColor: Color {
        if progress >= 0.75 {
            return DesignSystem.Colors.statusNormal
        } else if progress >= 0.5 {
            return DesignSystem.Colors.statusFair
        } else {
            return DesignSystem.Colors.statusWarning
        }
    }

    // MARK: - Body

    var body: some View {
        VStack(spacing: 0) {
            // Header
            cardHeader

            // Main content
            HStack(spacing: 20) {
                // Left: Animated water glass
                waterGlassView
                    .frame(width: 120, height: 160)

                // Right: Stats
                statsColumn
            }
            .padding(.horizontal, 16)
            .padding(.bottom, 16)

            // High glucose alert
            if needsExtraHydration {
                highGlucoseAlert
            }

            // Hourly intake timeline
            hourlyTimeline

            // Quick add buttons
            quickAddSection
        }
        .background(cardBackground)
        .onAppear {
            withAnimation(.easeOut(duration: 0.8)) {
                animate = true
            }
            withAnimation(.linear(duration: 2.0).repeatForever(autoreverses: false)) {
                wavePhase = 1
            }
            withAnimation(.easeInOut(duration: 1.5).repeatForever(autoreverses: true)) {
                dropPhase = 1
            }
        }
        .sheet(isPresented: $showLogSheet) {
            HydrationLogSheet { log in
                modelContext.insert(log)
                showLogSheet = false
            }
            .presentationDetents([.medium])
        }
    }

    // MARK: - Header

    private var cardHeader: some View {
        HStack {
            HStack(spacing: 10) {
                // Animated water drop icon
                ZStack {
                    // Ripple effect
                    Circle()
                        .stroke(waterColor.opacity(0.3), lineWidth: 2)
                        .frame(width: 36, height: 36)
                        .scaleEffect(dropPhase)
                        .opacity(1 - dropPhase)

                    Circle()
                        .fill(
                            RadialGradient(
                                colors: [waterColor.opacity(0.4), waterColor.opacity(0.1)],
                                center: .center,
                                startRadius: 0,
                                endRadius: 18
                            )
                        )
                        .frame(width: 36, height: 36)

                    Image(systemName: "drop.fill")
                        .font(.system(size: 16, weight: .semibold))
                        .foregroundColor(waterColor)
                }

                Text("Hydration")
                    .font(.system(size: 17, weight: .bold))
                    .foregroundColor(DesignSystem.Colors.gray80)
            }

            Spacer()

            // Status badge
            HStack(spacing: 4) {
                Circle()
                    .fill(statusColor)
                    .frame(width: 6, height: 6)
                Text(statusMessage)
                    .font(.system(size: 12, weight: .semibold))
            }
            .foregroundColor(statusColor)
            .padding(.horizontal, 10)
            .padding(.vertical, 5)
            .background(
                Capsule()
                    .fill(statusColor.opacity(0.15))
            )

            Image(systemName: "chevron.right")
                .font(.system(size: 14, weight: .semibold))
                .foregroundColor(DesignSystem.Colors.gray40)
                .padding(.leading, 8)
        }
        .padding(16)
    }

    // MARK: - Water Glass View (Ultra-Premium Realistic with Sound)

    private var waterGlassView: some View {
        ZStack {
            // Subtle background for glass area
            RoundedRectangle(cornerRadius: 16)
                .fill(
                    LinearGradient(
                        colors: [
                            waterColor.opacity(0.08),
                            waterColor.opacity(0.02)
                        ],
                        startPoint: .top,
                        endPoint: .bottom
                    )
                )

            // Ultra-Premium realistic water glass with sound effects
            PremiumWaterGlassView(
                progress: animate ? progress : 0,
                isAnimating: true,
                shouldPour: $shouldPour
            )
            .padding(8)
        }
    }

    // MARK: - Stats Column

    private var statsColumn: some View {
        VStack(alignment: .leading, spacing: 16) {
            // Current intake
            VStack(alignment: .leading, spacing: 4) {
                Text("Today")
                    .font(.system(size: 12, weight: .medium))
                    .foregroundColor(DesignSystem.Colors.gray60)

                HStack(alignment: .firstTextBaseline, spacing: 4) {
                    Text(formatVolume(totalIntake))
                        .font(.system(size: 28, weight: .bold, design: .rounded))
                        .foregroundColor(DesignSystem.Colors.gray80)

                    Text("/ \(formatVolume(dailyTarget))")
                        .font(.system(size: 14, weight: .medium))
                        .foregroundColor(DesignSystem.Colors.gray60)
                }
            }

            // Remaining
            VStack(alignment: .leading, spacing: 4) {
                Text("Remaining")
                    .font(.system(size: 12, weight: .medium))
                    .foregroundColor(DesignSystem.Colors.gray60)

                Text(formatVolume(max(0, dailyTarget - totalIntake)))
                    .font(.system(size: 20, weight: .bold, design: .rounded))
                    .foregroundColor(statusColor)
            }

            // Last drink
            if let lastLog = todaysLogs.first {
                VStack(alignment: .leading, spacing: 4) {
                    Text("Last drink")
                        .font(.system(size: 12, weight: .medium))
                        .foregroundColor(DesignSystem.Colors.gray60)

                    HStack(spacing: 6) {
                        Image(systemName: lastLog.beverageType.icon)
                            .font(.system(size: 12))
                            .foregroundColor(lastLog.beverageType.color)

                        Text("\(lastLog.amount)ml • \(lastLog.timestamp.timeString())")
                            .font(.system(size: 13, weight: .medium))
                            .foregroundColor(DesignSystem.Colors.gray80)
                    }
                }
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }

    // MARK: - High Glucose Alert

    private var highGlucoseAlert: some View {
        HStack(spacing: 10) {
            Image(systemName: "exclamationmark.triangle.fill")
                .font(.system(size: 14))
                .foregroundColor(DesignSystem.Colors.statusWarning)

            Text("Glucose is \(currentGlucose) - drink extra water today")
                .font(.system(size: 13, weight: .medium))
                .foregroundColor(DesignSystem.Colors.gray80)
        }
        .padding(12)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(
            RoundedRectangle(cornerRadius: 12)
                .fill(DesignSystem.Colors.statusWarning.opacity(0.1))
        )
        .padding(.horizontal, 16)
        .padding(.bottom, 12)
    }

    // MARK: - Hourly Timeline (Premium Design)

    private var hourlyTimeline: some View {
        VStack(alignment: .leading, spacing: 12) {
            // Header with total glasses
            HStack {
                Text("Hourly Intake")
                    .font(.system(size: 13, weight: .semibold))
                    .foregroundColor(DesignSystem.Colors.gray60)

                Spacer()

                // Glass count indicator
                HStack(spacing: 4) {
                    Image(systemName: "drop.fill")
                        .font(.system(size: 10))
                        .foregroundColor(waterColor)
                    Text("\(todaysLogs.count) glasses")
                        .font(.system(size: 11, weight: .medium))
                        .foregroundColor(DesignSystem.Colors.gray60)
                }
            }
            .padding(.horizontal, 16)

            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: 8) {
                    ForEach(6..<21, id: \.self) { hour in
                        let intake = hourlyIntake[hour] ?? 0
                        let hasIntake = intake > 0
                        let currentHour = Calendar.current.component(.hour, from: Date())
                        let isCurrentHour = hour == currentHour
                        let isPast = hour < currentHour

                        VStack(spacing: 6) {
                            // Water drop/fill indicator
                            ZStack {
                                // Background ring
                                Circle()
                                    .stroke(
                                        hasIntake ? waterColor.opacity(0.3) : (colorScheme == .dark ? Color.white.opacity(0.08) : DesignSystem.Colors.gray20),
                                        lineWidth: 2
                                    )
                                    .frame(width: 28, height: 28)

                                // Fill based on intake
                                if hasIntake {
                                    // Filled water drop
                                    ZStack {
                                        Circle()
                                            .fill(
                                                LinearGradient(
                                                    colors: [waterColor, waterColor.opacity(0.7)],
                                                    startPoint: .top,
                                                    endPoint: .bottom
                                                )
                                            )
                                            .frame(width: 24, height: 24)

                                        // Amount indicator
                                        if intake >= 500 {
                                            Image(systemName: "drop.fill")
                                                .font(.system(size: 10, weight: .bold))
                                                .foregroundColor(.white)
                                        } else if intake >= 250 {
                                            Image(systemName: "drop.halffull")
                                                .font(.system(size: 10, weight: .bold))
                                                .foregroundColor(.white)
                                        } else {
                                            Image(systemName: "drop")
                                                .font(.system(size: 10, weight: .semibold))
                                                .foregroundColor(.white)
                                        }
                                    }
                                    .shadow(color: waterColor.opacity(0.4), radius: 4, y: 2)
                                } else if isCurrentHour {
                                    // Current hour - pulsing ring
                                    Circle()
                                        .stroke(waterColor.opacity(0.5), lineWidth: 2)
                                        .frame(width: 24, height: 24)
                                        .scaleEffect((dropPhase * 0.2) + 0.9)
                                        .opacity(1.0 - (dropPhase * 0.5))
                                } else if isPast {
                                    // Missed hour indicator
                                    Circle()
                                        .fill(colorScheme == .dark ? Color.white.opacity(0.05) : Color.gray.opacity(0.1))
                                        .frame(width: 24, height: 24)
                                }
                            }
                            .scaleEffect(hasIntake && animate ? 1.0 : 0.85)
                            .animation(.spring(response: 0.4, dampingFraction: 0.6).delay(Double(hour - 6) * 0.03), value: animate)

                            // Hour label
                            Text(formatHour(hour))
                                .font(.system(size: 10, weight: isCurrentHour ? .bold : .medium))
                                .foregroundColor(isCurrentHour ? waterColor : DesignSystem.Colors.gray40)

                            // Intake amount (if any)
                            if hasIntake {
                                Text("\(intake)")
                                    .font(.system(size: 8, weight: .semibold))
                                    .foregroundColor(waterColor)
                            } else {
                                Text(" ")
                                    .font(.system(size: 8))
                            }
                        }
                    }
                }
                .padding(.horizontal, 16)
                .padding(.vertical, 4)
            }
        }
        .padding(.vertical, 14)
        .background(
            Group {
                if colorScheme == .dark {
                    RoundedRectangle(cornerRadius: 16)
                        .fill(Color.white.opacity(0.03))
                } else {
                    RoundedRectangle(cornerRadius: 16)
                        .fill(
                            LinearGradient(
                                colors: [
                                    waterColor.opacity(0.04),
                                    waterColor.opacity(0.01)
                                ],
                                startPoint: .topLeading,
                                endPoint: .bottomTrailing
                            )
                        )
                }
            }
        )
        .padding(.horizontal, 12)
    }

    // MARK: - Quick Add Section

    private var quickAddSection: some View {
        VStack(spacing: 12) {
            HStack(spacing: 10) {
                quickAddButton(amount: 250, icon: "drop.fill", label: "250ml")
                quickAddButton(amount: 500, icon: "drop.fill", label: "500ml")
                quickAddButton(amount: 150, icon: "cup.and.saucer.fill", label: "Tea")

                Button(action: { showLogSheet = true }) {
                    VStack(spacing: 4) {
                        Image(systemName: "plus")
                            .font(.system(size: 16, weight: .semibold))
                        Text("Custom")
                            .font(.system(size: 10, weight: .medium))
                    }
                    .foregroundColor(DesignSystem.Colors.gray80)
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 12)
                    .background(
                        RoundedRectangle(cornerRadius: 12)
                            .fill(colorScheme == .dark ? Color.white.opacity(0.08) : DesignSystem.Colors.gray20)
                    )
                }
            }
        }
        .padding(16)
    }

    private func quickAddButton(amount: Int, icon: String, label: String) -> some View {
        Button(action: {
            let log = HydrationLog(amount: amount, beverageType: label == "Tea" ? .tea : .water)
            modelContext.insert(log)

            // Trigger water pour animation
            shouldPour = true
        }) {
            VStack(spacing: 4) {
                Image(systemName: icon)
                    .font(.system(size: 16))
                Text(label)
                    .font(.system(size: 10, weight: .medium))
            }
            .foregroundColor(.white)
            .frame(maxWidth: .infinity)
            .padding(.vertical, 12)
            .background(
                LinearGradient(
                    colors: [waterColor, waterColor.opacity(0.8)],
                    startPoint: .topLeading,
                    endPoint: .bottomTrailing
                )
            )
            .clipShape(RoundedRectangle(cornerRadius: 12))
        }
        .premiumPress(haptic: .none) // Custom haptic already applied
    }

    // MARK: - Helpers

    private func formatVolume(_ ml: Int) -> String {
        if ml >= 1000 {
            return String(format: "%.1fL", Double(ml) / 1000)
        } else {
            return "\(ml)ml"
        }
    }

    private func formatHour(_ hour: Int) -> String {
        if hour == 12 { return "12P" }
        else if hour > 12 { return "\(hour - 12)P" }
        else if hour == 0 { return "12A" }
        else { return "\(hour)A" }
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
                                waterColor.opacity(0.3),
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
// MARK: WATER GLASS SHAPE
// MARK: ═══════════════════════════════════════════════════════════════

struct WaterGlassShape: Shape {
    func path(in rect: CGRect) -> Path {
        var path = Path()

        let topWidth = rect.width * 0.9
        let bottomWidth = rect.width * 0.7
        let topInset = (rect.width - topWidth) / 2
        let bottomInset = (rect.width - bottomWidth) / 2

        // Start from top left
        path.move(to: CGPoint(x: topInset, y: rect.minY + 10))

        // Top edge with slight curve
        path.addQuadCurve(
            to: CGPoint(x: rect.width - topInset, y: rect.minY + 10),
            control: CGPoint(x: rect.midX, y: rect.minY)
        )

        // Right side (tapers inward)
        path.addLine(to: CGPoint(x: rect.width - bottomInset, y: rect.maxY - 15))

        // Bottom with rounded corners
        path.addQuadCurve(
            to: CGPoint(x: bottomInset, y: rect.maxY - 15),
            control: CGPoint(x: rect.midX, y: rect.maxY)
        )

        // Left side
        path.addLine(to: CGPoint(x: topInset, y: rect.minY + 10))

        return path
    }
}

// MARK: - ═══════════════════════════════════════════════════════════════
// MARK: WATER FILL VIEW (Canvas API with Wave Animation)
// MARK: ═══════════════════════════════════════════════════════════════

struct WaterFillView: View {
    let progress: Double
    let wavePhase: CGFloat
    let color: Color

    @State private var animatedProgress: Double = 0

    var body: some View {
        SwiftUI.Canvas { context, size in
            drawWaterFill(context: context, size: size)
        }
        .onAppear {
            withAnimation(.easeOut(duration: 1.2)) {
                animatedProgress = progress
            }
        }
        .onChange(of: progress) { _, newValue in
            withAnimation(.easeOut(duration: 0.5)) {
                animatedProgress = newValue
            }
        }
    }

    private func drawWaterFill(context: GraphicsContext, size: CGSize) {
        let fillHeight = size.height * (1 - animatedProgress)

        // Wave parameters
        let waveHeight: CGFloat = 8
        let waveLength = size.width / 2

        // Create wave path
        var wavePath = Path()

        wavePath.move(to: CGPoint(x: 0, y: fillHeight))

        // Draw wave
        for x in stride(from: CGFloat(0), through: size.width, by: 2) {
            let relativeX = x / waveLength
            let sine = sin(relativeX * .pi * 2 + wavePhase * .pi * 2)
            let y = fillHeight + sine * waveHeight
            wavePath.addLine(to: CGPoint(x: x, y: y))
        }

        // Complete the path
        wavePath.addLine(to: CGPoint(x: size.width, y: size.height))
        wavePath.addLine(to: CGPoint(x: 0, y: size.height))
        wavePath.closeSubpath()

        // Gradient fill
        let gradientColors = [color, color.opacity(0.8), color.opacity(0.6)]
        context.fill(
            wavePath,
            with: .linearGradient(
                Gradient(colors: gradientColors),
                startPoint: CGPoint(x: size.width / 2, y: fillHeight),
                endPoint: CGPoint(x: size.width / 2, y: size.height)
            )
        )

        // Add shimmer effect
        var shimmerPath = Path()
        shimmerPath.move(to: CGPoint(x: size.width * 0.2, y: fillHeight + 10))
        shimmerPath.addLine(to: CGPoint(x: size.width * 0.25, y: size.height - 20))

        context.stroke(
            shimmerPath,
            with: .color(Color.white.opacity(0.3)),
            lineWidth: 3
        )
    }
}

// MARK: - ═══════════════════════════════════════════════════════════════
// MARK: HYDRATION LOG SHEET
// MARK: ═══════════════════════════════════════════════════════════════

struct HydrationLogSheet: View {
    let onComplete: (HydrationLog) -> Void
    @Environment(\.dismiss) var dismiss
    @Environment(\.colorScheme) var colorScheme

    @State private var amount: Int = 250
    @State private var beverageType: BeverageType = .water
    @State private var timestamp: Date = Date()

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: 24) {
                    // Amount selector
                    VStack(spacing: 16) {
                        Text("\(amount)")
                            .font(.system(size: 64, weight: .bold, design: .rounded))
                            .foregroundColor(Color(red: 0.2, green: 0.6, blue: 0.95))

                        Text("ml")
                            .font(.system(size: 20, weight: .medium))
                            .foregroundColor(DesignSystem.Colors.gray60)

                        Slider(value: Binding(
                            get: { Double(amount) },
                            set: { amount = Int($0) }
                        ), in: 50...1000, step: 50)
                        .tint(Color(red: 0.2, green: 0.6, blue: 0.95))
                        .padding(.horizontal)

                        // Quick amounts - Fixed layout
                        HStack(spacing: 10) {
                            ForEach([150, 250, 350, 500], id: \.self) { ml in
                                Button(action: { amount = ml }) {
                                    Text("\(ml)")
                                        .font(.system(size: 14, weight: .semibold))
                                        .foregroundColor(amount == ml ? .white : DesignSystem.Colors.gray80)
                                        .frame(maxWidth: .infinity)
                                        .padding(.vertical, 10)
                                        .background(
                                            RoundedRectangle(cornerRadius: 10)
                                                .fill(amount == ml ? Color(red: 0.2, green: 0.6, blue: 0.95) : (colorScheme == .dark ? Color.white.opacity(0.08) : DesignSystem.Colors.gray20))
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

                    // Beverage type - Fixed 3-column grid
                    VStack(alignment: .leading, spacing: 12) {
                        Text("Beverage Type")
                            .font(.system(size: 15, weight: .semibold))
                            .foregroundColor(DesignSystem.Colors.gray80)

                        LazyVGrid(columns: [
                            GridItem(.flexible(), spacing: 10),
                            GridItem(.flexible(), spacing: 10),
                            GridItem(.flexible(), spacing: 10)
                        ], spacing: 10) {
                            ForEach(BeverageType.allCases, id: \.self) { type in
                                Button(action: { beverageType = type }) {
                                    VStack(spacing: 6) {
                                        Image(systemName: type.icon)
                                            .font(.system(size: 20))
                                        Text(type.displayName)
                                            .font(.system(size: 11, weight: .medium))
                                            .lineLimit(1)
                                            .minimumScaleFactor(0.8)
                                    }
                                    .foregroundColor(beverageType == type ? .white : type.color)
                                    .frame(maxWidth: .infinity)
                                    .frame(height: 65)
                                    .background(
                                        RoundedRectangle(cornerRadius: 12)
                                            .fill(beverageType == type ? type.color : type.color.opacity(0.15))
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
                .padding(20)
            }
            .background(DesignSystem.Colors.appBackground)
            .navigationTitle("Log Drink")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .topBarLeading) {
                    Button("Cancel") { dismiss() }
                }
                ToolbarItem(placement: .topBarTrailing) {
                    Button("Save") {
                        let log = HydrationLog(
                            timestamp: timestamp,
                            amount: amount,
                            beverageType: beverageType
                        )
                        onComplete(log)
                    }
                    .fontWeight(.semibold)
                }
            }
        }
    }
}

// MARK: - Preview

#Preview("Hydration Tracker Card") {
    ScrollView {
        HydrationTrackerCard()
            .padding()
    }
    .background(DesignSystem.Colors.appBackground)
}

#Preview("Dark Mode") {
    ScrollView {
        HydrationTrackerCard()
            .padding()
    }
    .background(Color(red: 0.05, green: 0.05, blue: 0.07))
    .preferredColorScheme(.dark)
}
