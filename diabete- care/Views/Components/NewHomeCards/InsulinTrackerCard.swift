//
//  InsulinTrackerCard.swift
//  diabete- care
//
//  Premium Insulin Tracker Card - "Active Insulin"
//
//  Features:
//  - Animated IOB (Insulin on Board) decay curve using Canvas API
//  - Real-time insulin peak prediction
//  - Dose timeline with meal context
//  - Stacking warning system
//  - Premium glassmorphism design
//

import SwiftUI
import SwiftData
import Combine
import SpriteKit

// MARK: - ═══════════════════════════════════════════════════════════════
// MARK: INSULIN TRACKER CARD
// MARK: ═══════════════════════════════════════════════════════════════

struct InsulinTrackerCard: View {
    @Environment(\.colorScheme) var colorScheme
    @Environment(\.modelContext) private var modelContext
    @Query(sort: \InsulinDose.timestamp, order: .reverse) private var allDoses: [InsulinDose]

    @State private var animate: Bool = false
    @State private var pulseIOB: Bool = false
    @State private var showLogSheet: Bool = false
    @State private var showCalculator: Bool = false
    @State private var particlePhase: CGFloat = 0

    // Timer for real-time IOB updates
    let timer = Timer.publish(every: 60, on: .main, in: .common).autoconnect()

    // MARK: - Computed Properties

    private var todaysDoses: [InsulinDose] {
        let calendar = Calendar.current
        return allDoses.filter { calendar.isDateInToday($0.timestamp) }
    }

    private var totalIOB: Double {
        todaysDoses.reduce(0) { $0 + $1.remainingIOB }
    }

    private var totalDailyUnits: Double {
        todaysDoses.reduce(0) { $0 + $1.units }
    }

    private var dailyTarget: Double {
        22.0 // TODO: Make configurable
    }

    private var nextPeakingDose: InsulinDose? {
        todaysDoses.first { $0.isPeaking }
    }

    private var clearTime: Date? {
        todaysDoses.compactMap { $0.clearTime }.max()
    }

    private var hasStackingRisk: Bool {
        totalIOB > 5.0 // Warning if more than 5 units active
    }

    private var iobColor: Color {
        if hasStackingRisk {
            return DesignSystem.Colors.statusBelow
        } else if totalIOB > 3.0 {
            return DesignSystem.Colors.statusFair
        } else {
            return DesignSystem.Colors.statusNormal
        }
    }

    // MARK: - Body

    var body: some View {
        VStack(spacing: 0) {
            // Header
            cardHeader

            // IOB Section with Decay Curve
            iobSection

            // Divider
            Rectangle()
                .fill(colorScheme == .dark ? Color.white.opacity(0.08) : DesignSystem.Colors.gray20)
                .frame(height: 1)
                .padding(.horizontal, 16)

            // Today's Doses Timeline
            dosesTimeline

            // Daily Progress
            dailyProgressSection

            // Action Buttons
            actionButtons
        }
        .background(cardBackground)
        .onAppear {
            withAnimation(.easeOut(duration: 0.8)) {
                animate = true
            }
            withAnimation(.easeInOut(duration: 2.0).repeatForever(autoreverses: true)) {
                pulseIOB = true
            }
            // Start particle animation
            withAnimation(.linear(duration: 8).repeatForever(autoreverses: false)) {
                particlePhase = 1
            }
        }
        .onReceive(timer) { _ in
            // Force refresh for IOB decay
        }
        .sheet(isPresented: $showLogSheet) {
            InsulinLogSheet { dose in
                modelContext.insert(dose)
                showLogSheet = false
            }
            .presentationDetents([.large])
        }
        .sheet(isPresented: $showCalculator) {
            InsulinCalculatorSheet(
                currentIOB: totalIOB,
                onCalculate: { suggestedDose in
                    // Could auto-populate log sheet
                }
            )
            .presentationDetents([.large])
        }
    }

    // MARK: - Card Header

    private var cardHeader: some View {
        HStack {
            HStack(spacing: 8) {
                // Animated syringe icon
                ZStack {
                    Circle()
                        .fill(
                            RadialGradient(
                                colors: [iobColor.opacity(0.3), iobColor.opacity(0.1)],
                                center: .center,
                                startRadius: 0,
                                endRadius: 20
                            )
                        )
                        .frame(width: 36, height: 36)
                        .scaleEffect(pulseIOB ? 1.1 : 1.0)

                    Image(systemName: "syringe.fill")
                        .font(.system(size: 16, weight: .semibold))
                        .foregroundColor(iobColor)
                }

                Text("Active Insulin")
                    .font(.system(size: 17, weight: .bold))
                    .foregroundColor(DesignSystem.Colors.gray80)
            }

            Spacer()

            // Stacking warning
            if hasStackingRisk {
                HStack(spacing: 4) {
                    Image(systemName: "exclamationmark.triangle.fill")
                        .font(.system(size: 12))
                    Text("Stacking")
                        .font(.system(size: 12, weight: .semibold))
                }
                .foregroundColor(DesignSystem.Colors.statusBelow)
                .padding(.horizontal, 10)
                .padding(.vertical, 5)
                .background(
                    Capsule()
                        .fill(DesignSystem.Colors.statusBelow.opacity(0.15))
                )
            }

            Image(systemName: "chevron.right")
                .font(.system(size: 14, weight: .semibold))
                .foregroundColor(DesignSystem.Colors.gray40)
        }
        .padding(16)
    }

    // MARK: - IOB Section

    private var iobSection: some View {
        VStack(spacing: 16) {
            HStack(alignment: .top, spacing: 20) {
                // Left: IOB Value
                VStack(alignment: .leading, spacing: 6) {
                    Text("IOB")
                        .font(.system(size: 12, weight: .medium))
                        .foregroundColor(DesignSystem.Colors.gray60)

                    HStack(alignment: .firstTextBaseline, spacing: 4) {
                        Text(String(format: "%.1f", totalIOB))
                            .font(.system(size: 42, weight: .bold, design: .rounded))
                            .foregroundColor(DesignSystem.Colors.gray80)
                            .contentTransition(.numericText())

                        Text("units")
                            .font(.system(size: 16, weight: .medium))
                            .foregroundColor(DesignSystem.Colors.gray60)
                    }

                    // Peak/Clear info
                    if let peaking = nextPeakingDose {
                        HStack(spacing: 4) {
                            Image(systemName: "arrow.up.circle.fill")
                                .font(.system(size: 12))
                            Text("Peaking now")
                                .font(.system(size: 12, weight: .semibold))
                        }
                        .foregroundColor(DesignSystem.Colors.statusFair)
                    } else if let clear = clearTime {
                        HStack(spacing: 4) {
                            Image(systemName: "clock.fill")
                                .font(.system(size: 12))
                            Text("Clear by \(clear.shortTimeString())")
                                .font(.system(size: 12, weight: .medium))
                        }
                        .foregroundColor(DesignSystem.Colors.gray60)
                    }
                }

                Spacer()

                // Right: Decay Curve Visualization
                IOBDecayCurve(
                    doses: todaysDoses,
                    animate: animate,
                    accentColor: iobColor
                )
                .frame(width: 140, height: 80)
            }
        }
        .padding(.horizontal, 16)
        .padding(.bottom, 16)
    }

    // MARK: - Doses Timeline

    private var dosesTimeline: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("Today's Log")
                .font(.system(size: 13, weight: .semibold))
                .foregroundColor(DesignSystem.Colors.gray60)
                .padding(.horizontal, 16)
                .padding(.top, 12)

            if todaysDoses.isEmpty {
                emptyDosesState
            } else {
                VStack(spacing: 0) {
                    ForEach(Array(todaysDoses.prefix(4).enumerated()), id: \.element.id) { index, dose in
                        doseRow(dose, index: index)

                        if index < min(todaysDoses.count - 1, 3) {
                            Rectangle()
                                .fill(colorScheme == .dark ? Color.white.opacity(0.05) : DesignSystem.Colors.gray20.opacity(0.5))
                                .frame(height: 1)
                                .padding(.leading, 56)
                        }
                    }
                }
            }
        }
        .padding(.bottom, 12)
    }

    private var emptyDosesState: some View {
        HStack(spacing: 12) {
            Image(systemName: "syringe")
                .font(.system(size: 24))
                .foregroundColor(DesignSystem.Colors.gray40)

            VStack(alignment: .leading, spacing: 2) {
                Text("No doses logged today")
                    .font(.system(size: 14, weight: .medium))
                    .foregroundColor(DesignSystem.Colors.gray60)

                Text("Tap below to log your insulin")
                    .font(.system(size: 12))
                    .foregroundColor(DesignSystem.Colors.gray40)
            }
        }
        .frame(maxWidth: .infinity, alignment: .center)
        .padding(.vertical, 20)
    }

    private func doseRow(_ dose: InsulinDose, index: Int) -> some View {
        HStack(spacing: 12) {
            // Time
            Text(dose.timestamp.shortTimeString())
                .font(.system(size: 13, weight: .medium, design: .monospaced))
                .foregroundColor(DesignSystem.Colors.gray60)
                .frame(width: 44, alignment: .leading)

            // Type indicator
            Circle()
                .fill(dose.insulinType.color)
                .frame(width: 8, height: 8)

            // Type name
            Text(dose.insulinType.shortName)
                .font(.system(size: 14, weight: .semibold))
                .foregroundColor(DesignSystem.Colors.gray80)

            Spacer()

            // Units
            Text("\(Int(dose.units))u")
                .font(.system(size: 15, weight: .bold, design: .rounded))
                .foregroundColor(dose.insulinType.color)

            // Meal context
            if let context = dose.mealContext {
                Image(systemName: context.icon)
                    .font(.system(size: 12))
                    .foregroundColor(context.color)
                    .frame(width: 24)
            }

            // Active indicator
            if dose.remainingIOB > 0.1 {
                Circle()
                    .fill(DesignSystem.Colors.statusNormal)
                    .frame(width: 6, height: 6)
                    .glow(color: DesignSystem.Colors.statusNormal, radius: 3, animated: true)
            } else {
                Image(systemName: "checkmark")
                    .font(.system(size: 10, weight: .bold))
                    .foregroundColor(DesignSystem.Colors.gray40)
            }
        }
        .padding(.horizontal, 16)
        .padding(.vertical, 10)
        .opacity(animate ? 1 : 0)
        .offset(x: animate ? 0 : -20)
        .animation(.spring(response: 0.5, dampingFraction: 0.7).delay(Double(index) * 0.1), value: animate)
    }

    // MARK: - Daily Progress

    private var dailyProgressSection: some View {
        VStack(spacing: 8) {
            HStack {
                Text("Daily Total")
                    .font(.system(size: 13, weight: .medium))
                    .foregroundColor(DesignSystem.Colors.gray60)

                Spacer()

                Text("\(Int(totalDailyUnits))u / \(Int(dailyTarget))u")
                    .font(.system(size: 13, weight: .semibold))
                    .foregroundColor(DesignSystem.Colors.gray80)
            }

            // Progress bar
            GeometryReader { geo in
                ZStack(alignment: .leading) {
                    // Background
                    RoundedRectangle(cornerRadius: 4)
                        .fill(colorScheme == .dark ? Color.white.opacity(0.1) : DesignSystem.Colors.gray20)

                    // Progress
                    RoundedRectangle(cornerRadius: 4)
                        .fill(
                            LinearGradient(
                                colors: [iobColor, iobColor.opacity(0.7)],
                                startPoint: .leading,
                                endPoint: .trailing
                            )
                        )
                        .frame(width: geo.size.width * min(CGFloat(totalDailyUnits / dailyTarget), 1.0) * (animate ? 1 : 0))
                        .animation(.easeOut(duration: 1.0).delay(0.3), value: animate)
                }
            }
            .frame(height: 6)
        }
        .padding(.horizontal, 16)
        .padding(.vertical, 12)
        .background(
            Rectangle()
                .fill(colorScheme == .dark ? Color.white.opacity(0.03) : DesignSystem.Colors.gray5)
        )
    }

    // MARK: - Action Buttons

    private var actionButtons: some View {
        HStack(spacing: 12) {
            // Log Dose Button
            Button(action: {
                PremiumHaptics.shared.insulinInjection()
                showLogSheet = true
            }) {
                HStack(spacing: 8) {
                    Image(systemName: "plus.circle.fill")
                        .font(.system(size: 16))
                    Text("Log Dose")
                        .font(.system(size: 15, weight: .semibold))
                }
                .foregroundColor(.white)
                .frame(maxWidth: .infinity)
                .padding(.vertical, 14)
                .background(
                    LinearGradient(
                        colors: [iobColor, iobColor.opacity(0.8)],
                        startPoint: .topLeading,
                        endPoint: .bottomTrailing
                    )
                )
                .clipShape(RoundedRectangle(cornerRadius: 14))
                .shadow(color: iobColor.opacity(0.3), radius: 8, y: 4)
            }
            .premiumPress(haptic: .none) // Already has custom haptic

            // Calculator Button
            Button(action: {
                PremiumHaptics.shared.lightTap()
                showCalculator = true
            }) {
                HStack(spacing: 6) {
                    Image(systemName: "function")
                        .font(.system(size: 14, weight: .semibold))
                    Text("Calculator")
                        .font(.system(size: 14, weight: .semibold))
                }
                .foregroundColor(DesignSystem.Colors.gray80)
                .padding(.horizontal, 16)
                .padding(.vertical, 14)
                .background(
                    RoundedRectangle(cornerRadius: 14)
                        .fill(colorScheme == .dark ? Color.white.opacity(0.08) : DesignSystem.Colors.gray20.opacity(0.8))
                )
            }
            .premiumPress(haptic: .none) // Already has custom haptic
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
                                iobColor.opacity(0.3),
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
// MARK: IOB DECAY CURVE (Canvas API)
// MARK: ═══════════════════════════════════════════════════════════════

struct IOBDecayCurve: View {
    let doses: [InsulinDose]
    let animate: Bool
    let accentColor: Color

    @State private var animationProgress: CGFloat = 0
    @State private var glowPhase: CGFloat = 0

    private var iobProgress: CGFloat {
        let totalIOB = doses.reduce(0.0) { $0 + $1.remainingIOB }
        let maxIOB = doses.reduce(0.0) { $0 + $1.units }
        guard maxIOB > 0 else { return 0 }
        return CGFloat(totalIOB / maxIOB)
    }

    var body: some View {
        ZStack {
            // Background glow
            Circle()
                .fill(
                    RadialGradient(
                        colors: [accentColor.opacity(0.15), Color.clear],
                        center: .center,
                        startRadius: 0,
                        endRadius: 60
                    )
                )
                .scaleEffect(1.2)
                .blur(radius: 8)

            // SpriteKit particle layer (behind curve)
            InsulinParticleView(iobProgress: iobProgress, accentColor: accentColor)
                .opacity(iobProgress > 0.1 ? 0.8 : 0)
                .allowsHitTesting(true) // Enable touch for burst effect

            // Main curve
            Canvas { context, size in
                drawDecayCurve(context: context, size: size)
            }
            .blur(radius: 0.5)

            // SwiftUI particles along curve (additional layer)
            ForEach(0..<8, id: \.self) { i in
                Circle()
                    .fill(accentColor)
                    .frame(width: 3, height: 3)
                    .opacity(0.6)
                    .offset(
                        x: particleOffset(for: i, in: CGSize(width: 140, height: 80)).x,
                        y: particleOffset(for: i, in: CGSize(width: 140, height: 80)).y
                    )
                    .animation(
                        .easeInOut(duration: 2.0)
                        .repeatForever(autoreverses: true)
                        .delay(Double(i) * 0.15),
                        value: glowPhase
                    )
            }
        }
        .onAppear {
            withAnimation(.easeOut(duration: 1.2)) {
                animationProgress = 1.0
            }
            withAnimation(.linear(duration: 3).repeatForever(autoreverses: false)) {
                glowPhase = 1
            }
        }
    }

    private func particleOffset(for index: Int, in size: CGSize) -> CGPoint {
        let progress = CGFloat(index) / 7.0
        let x = progress * size.width - size.width / 2
        let y = -exp(-2 * progress) * size.height * 0.6 + size.height * 0.3 + sin(glowPhase * .pi * 2 + CGFloat(index)) * 3
        return CGPoint(x: x, y: y)
    }

    private func drawDecayCurve(context: GraphicsContext, size: CGSize) {
        let totalIOB = doses.reduce(0.0) { $0 + $1.units }
        guard totalIOB > 0 else {
            // Draw empty state curve
            drawEmptyCurve(context: context, size: size)
            return
        }

        var path = Path()
        let steps = 50

        for i in 0...steps {
            let progress = CGFloat(i) / CGFloat(steps)
            let x = progress * size.width

            // Exponential decay curve
            let decayValue = exp(-2.5 * progress)
            let y = size.height - (decayValue * size.height * 0.75 * animationProgress) - size.height * 0.1

            if i == 0 {
                path.move(to: CGPoint(x: x, y: y))
            } else {
                path.addLine(to: CGPoint(x: x, y: y))
            }
        }

        // Gradient stroke
        let gradient = Gradient(colors: [
            accentColor,
            accentColor.opacity(0.5),
            accentColor.opacity(0.2)
        ])

        context.stroke(
            path,
            with: .linearGradient(
                gradient,
                startPoint: CGPoint(x: 0, y: size.height / 2),
                endPoint: CGPoint(x: size.width, y: size.height / 2)
            ),
            style: StrokeStyle(lineWidth: 3, lineCap: .round)
        )

        // Fill under curve
        var fillPath = path
        fillPath.addLine(to: CGPoint(x: size.width, y: size.height))
        fillPath.addLine(to: CGPoint(x: 0, y: size.height))
        fillPath.closeSubpath()

        context.fill(
            fillPath,
            with: .linearGradient(
                Gradient(colors: [accentColor.opacity(0.25), accentColor.opacity(0.02)]),
                startPoint: CGPoint(x: 0, y: 0),
                endPoint: CGPoint(x: 0, y: size.height)
            )
        )

        // Current position dot
        let currentX = size.width * 0.15
        let currentDecay = exp(-2.5 * 0.15)
        let currentY = size.height - (currentDecay * size.height * 0.75 * animationProgress) - size.height * 0.1

        // Outer glow
        let outerDot = Path(ellipseIn: CGRect(x: currentX - 8, y: currentY - 8, width: 16, height: 16))
        context.fill(outerDot, with: .color(accentColor.opacity(0.3)))

        // Inner dot
        let innerDot = Path(ellipseIn: CGRect(x: currentX - 5, y: currentY - 5, width: 10, height: 10))
        context.fill(innerDot, with: .color(accentColor))

        // White center
        let centerDot = Path(ellipseIn: CGRect(x: currentX - 2.5, y: currentY - 2.5, width: 5, height: 5))
        context.fill(centerDot, with: .color(.white))
    }

    private func drawEmptyCurve(context: GraphicsContext, size: CGSize) {
        var path = Path()
        let steps = 50

        for i in 0...steps {
            let progress = CGFloat(i) / CGFloat(steps)
            let x = progress * size.width
            let y = size.height * 0.85

            if i == 0 {
                path.move(to: CGPoint(x: x, y: y))
            } else {
                path.addLine(to: CGPoint(x: x, y: y))
            }
        }

        context.stroke(
            path,
            with: .color(Color.gray.opacity(0.3)),
            style: StrokeStyle(lineWidth: 2, lineCap: .round, dash: [4, 4])
        )
    }
}

// MARK: - ═══════════════════════════════════════════════════════════════
// MARK: INSULIN LOG SHEET
// MARK: ═══════════════════════════════════════════════════════════════

struct InsulinLogSheet: View {
    let onComplete: (InsulinDose) -> Void
    @Environment(\.dismiss) var dismiss
    @Environment(\.colorScheme) var colorScheme

    @State private var units: Double = 4.0
    @State private var selectedType: InsulinType = .rapid
    @State private var selectedContext: InsulinMealContext = .breakfast
    @State private var timestamp: Date = Date()
    @State private var notes: String = ""

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: 24) {
                    // Units Selector
                    unitsSection

                    // Insulin Type
                    insulinTypeSection

                    // Meal Context
                    mealContextSection

                    // Time
                    timeSection

                    // Notes
                    notesSection
                }
                .padding(20)
            }
            .background(DesignSystem.Colors.appBackground)
            .navigationTitle("Log Insulin")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .topBarLeading) {
                    Button("Cancel") { dismiss() }
                }
                ToolbarItem(placement: .topBarTrailing) {
                    Button("Save") {
                        let dose = InsulinDose(
                            timestamp: timestamp,
                            units: units,
                            insulinType: selectedType,
                            mealContext: selectedContext,
                            notes: notes
                        )
                        onComplete(dose)
                    }
                    .fontWeight(.semibold)
                }
            }
        }
    }

    private var unitsSection: some View {
        VStack(spacing: 16) {
            Text("Units")
                .font(.system(size: 15, weight: .semibold))
                .foregroundColor(DesignSystem.Colors.gray80)

            // Large value display
            Text("\(Int(units))")
                .font(.system(size: 72, weight: .bold, design: .rounded))
                .foregroundColor(selectedType.color)
                .contentTransition(.numericText())

            // Slider
            HStack {
                Text("1")
                    .font(.system(size: 12))
                    .foregroundColor(DesignSystem.Colors.gray40)

                Slider(value: $units, in: 1...30, step: 0.5)
                    .tint(selectedType.color)

                Text("30")
                    .font(.system(size: 12))
                    .foregroundColor(DesignSystem.Colors.gray40)
            }

            // Quick select buttons
            HStack(spacing: 10) {
                ForEach([2, 4, 6, 8, 10], id: \.self) { value in
                    Button(action: { units = Double(value) }) {
                        Text("\(value)u")
                            .font(.system(size: 14, weight: .semibold))
                            .foregroundColor(units == Double(value) ? .white : DesignSystem.Colors.gray80)
                            .padding(.horizontal, 16)
                            .padding(.vertical, 10)
                            .background(
                                RoundedRectangle(cornerRadius: 10)
                                    .fill(units == Double(value) ? selectedType.color : (colorScheme == .dark ? Color.white.opacity(0.08) : DesignSystem.Colors.gray20))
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

    private var insulinTypeSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("Insulin Type")
                .font(.system(size: 15, weight: .semibold))
                .foregroundColor(DesignSystem.Colors.gray80)

            HStack(spacing: 10) {
                ForEach(InsulinType.allCases, id: \.self) { type in
                    Button(action: { selectedType = type }) {
                        VStack(spacing: 6) {
                            Image(systemName: type.icon)
                                .font(.system(size: 18))
                            Text(type.shortName)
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

    private var mealContextSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("Meal Context")
                .font(.system(size: 15, weight: .semibold))
                .foregroundColor(DesignSystem.Colors.gray80)

            LazyVGrid(columns: [GridItem(.adaptive(minimum: 100))], spacing: 10) {
                ForEach(InsulinMealContext.allCases, id: \.self) { context in
                    Button(action: { selectedContext = context }) {
                        HStack(spacing: 6) {
                            Image(systemName: context.icon)
                                .font(.system(size: 14))
                            Text(context.displayName)
                                .font(.system(size: 13, weight: .medium))
                        }
                        .foregroundColor(selectedContext == context ? .white : DesignSystem.Colors.gray80)
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 12)
                        .background(
                            RoundedRectangle(cornerRadius: 10)
                                .fill(selectedContext == context ? context.color : (colorScheme == .dark ? Color.white.opacity(0.08) : DesignSystem.Colors.gray20))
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

    private var timeSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("Time")
                .font(.system(size: 15, weight: .semibold))
                .foregroundColor(DesignSystem.Colors.gray80)

            DatePicker("", selection: $timestamp, displayedComponents: [.date, .hourAndMinute])
                .datePickerStyle(.compact)
                .labelsHidden()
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

            TextField("Add any notes...", text: $notes, axis: .vertical)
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

// MARK: - ═══════════════════════════════════════════════════════════════
// MARK: INSULIN CALCULATOR SHEET
// MARK: ═══════════════════════════════════════════════════════════════

struct InsulinCalculatorSheet: View {
    let currentIOB: Double
    let onCalculate: (Double) -> Void

    @Environment(\.dismiss) var dismiss
    @Environment(\.colorScheme) var colorScheme
    @StateObject private var glucoseManager = GlucoseDataManager.shared

    // User inputs
    @State private var currentGlucose: String = ""
    @State private var targetGlucose: Int = 120
    @State private var carbsToEat: String = ""

    // Settings (would be user-configurable)
    @State private var correctionFactor: Double = 50 // 1u drops glucose by 50 mg/dL
    @State private var carbRatio: Double = 10 // 1u covers 10g carbs

    private var glucoseValue: Int {
        Int(currentGlucose) ?? glucoseManager.currentGlucose
    }

    private var carbsValue: Int {
        Int(carbsToEat) ?? 0
    }

    // Calculations
    private var correctionDose: Double {
        let difference = Double(glucoseValue - targetGlucose)
        if difference > 0 {
            return difference / correctionFactor
        }
        return 0
    }

    private var carbDose: Double {
        Double(carbsValue) / carbRatio
    }

    private var totalSuggested: Double {
        max(0, correctionDose + carbDose - currentIOB)
    }

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: 20) {
                    // Current IOB Warning
                    if currentIOB > 0.5 {
                        iobWarningCard
                    }

                    // Input Section
                    inputSection

                    // Settings Section
                    settingsSection

                    // Results Section
                    resultsSection
                }
                .padding(20)
            }
            .background(DesignSystem.Colors.appBackground)
            .navigationTitle("Insulin Calculator")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .topBarLeading) {
                    Button("Cancel") { dismiss() }
                }
                ToolbarItem(placement: .topBarTrailing) {
                    Button("Done") {
                        onCalculate(totalSuggested)
                        dismiss()
                    }
                    .fontWeight(.semibold)
                }
            }
            .onAppear {
                currentGlucose = "\(glucoseManager.currentGlucose)"
            }
        }
    }

    private var iobWarningCard: some View {
        HStack(spacing: 12) {
            Image(systemName: "exclamationmark.triangle.fill")
                .font(.system(size: 18))
                .foregroundColor(.orange)

            VStack(alignment: .leading, spacing: 2) {
                Text("Active Insulin on Board")
                    .font(.system(size: 14, weight: .semibold))
                    .foregroundColor(DesignSystem.Colors.gray80)
                Text(String(format: "%.1f units still active - factored into calculation", currentIOB))
                    .font(.system(size: 12))
                    .foregroundColor(DesignSystem.Colors.gray60)
            }

            Spacer()
        }
        .padding(16)
        .background(
            RoundedRectangle(cornerRadius: 16)
                .fill(Color.orange.opacity(0.1))
        )
    }

    private var inputSection: some View {
        VStack(alignment: .leading, spacing: 16) {
            Text("Current Values")
                .font(.system(size: 15, weight: .semibold))
                .foregroundColor(DesignSystem.Colors.gray80)

            // Current Glucose
            HStack {
                VStack(alignment: .leading, spacing: 4) {
                    Text("Current Glucose")
                        .font(.system(size: 13, weight: .medium))
                        .foregroundColor(DesignSystem.Colors.gray60)
                    TextField("mg/dL", text: $currentGlucose)
                        .font(.system(size: 24, weight: .bold, design: .rounded))
                        .keyboardType(.numberPad)
                        .foregroundColor(DesignSystem.Colors.gray80)
                }

                Spacer()

                Text("mg/dL")
                    .font(.system(size: 14, weight: .medium))
                    .foregroundColor(DesignSystem.Colors.gray60)
            }
            .padding(16)
            .background(
                RoundedRectangle(cornerRadius: 12)
                    .fill(colorScheme == .dark ? Color.white.opacity(0.05) : DesignSystem.Colors.gray5)
            )

            // Target Glucose
            HStack {
                VStack(alignment: .leading, spacing: 4) {
                    Text("Target Glucose")
                        .font(.system(size: 13, weight: .medium))
                        .foregroundColor(DesignSystem.Colors.gray60)
                    Text("\(targetGlucose)")
                        .font(.system(size: 24, weight: .bold, design: .rounded))
                        .foregroundColor(DesignSystem.Colors.statusNormal)
                }

                Spacer()

                Stepper("", value: $targetGlucose, in: 80...150, step: 10)
                    .labelsHidden()
            }
            .padding(16)
            .background(
                RoundedRectangle(cornerRadius: 12)
                    .fill(colorScheme == .dark ? Color.white.opacity(0.05) : DesignSystem.Colors.gray5)
            )

            // Carbs to Eat
            HStack {
                VStack(alignment: .leading, spacing: 4) {
                    Text("Carbs to Eat")
                        .font(.system(size: 13, weight: .medium))
                        .foregroundColor(DesignSystem.Colors.gray60)
                    TextField("grams", text: $carbsToEat)
                        .font(.system(size: 24, weight: .bold, design: .rounded))
                        .keyboardType(.numberPad)
                        .foregroundColor(DesignSystem.Colors.carbs)
                }

                Spacer()

                Text("g")
                    .font(.system(size: 14, weight: .medium))
                    .foregroundColor(DesignSystem.Colors.gray60)
            }
            .padding(16)
            .background(
                RoundedRectangle(cornerRadius: 12)
                    .fill(colorScheme == .dark ? Color.white.opacity(0.05) : DesignSystem.Colors.gray5)
            )
        }
        .padding(16)
        .background(
            RoundedRectangle(cornerRadius: 20)
                .fill(colorScheme == .dark ? Color.white.opacity(0.05) : .white)
        )
    }

    private var settingsSection: some View {
        VStack(alignment: .leading, spacing: 16) {
            Text("Your Settings")
                .font(.system(size: 15, weight: .semibold))
                .foregroundColor(DesignSystem.Colors.gray80)

            HStack {
                VStack(alignment: .leading, spacing: 2) {
                    Text("Correction Factor (ISF)")
                        .font(.system(size: 13, weight: .medium))
                        .foregroundColor(DesignSystem.Colors.gray60)
                    Text("1u drops \(Int(correctionFactor)) mg/dL")
                        .font(.system(size: 14, weight: .semibold))
                        .foregroundColor(DesignSystem.Colors.gray80)
                }

                Spacer()

                Stepper("", value: $correctionFactor, in: 20...100, step: 5)
                    .labelsHidden()
            }

            Divider()

            HStack {
                VStack(alignment: .leading, spacing: 2) {
                    Text("Carb Ratio (I:C)")
                        .font(.system(size: 13, weight: .medium))
                        .foregroundColor(DesignSystem.Colors.gray60)
                    Text("1u covers \(Int(carbRatio))g carbs")
                        .font(.system(size: 14, weight: .semibold))
                        .foregroundColor(DesignSystem.Colors.gray80)
                }

                Spacer()

                Stepper("", value: $carbRatio, in: 5...30, step: 1)
                    .labelsHidden()
            }
        }
        .padding(16)
        .background(
            RoundedRectangle(cornerRadius: 20)
                .fill(colorScheme == .dark ? Color.white.opacity(0.05) : .white)
        )
    }

    private var resultsSection: some View {
        VStack(spacing: 16) {
            // Breakdown
            VStack(spacing: 12) {
                calculationRow(
                    label: "Correction for high glucose",
                    value: correctionDose,
                    color: correctionDose > 0 ? DesignSystem.Colors.statusWarning : DesignSystem.Colors.gray60
                )

                calculationRow(
                    label: "Coverage for \(carbsValue)g carbs",
                    value: carbDose,
                    color: carbDose > 0 ? DesignSystem.Colors.carbs : DesignSystem.Colors.gray60
                )

                if currentIOB > 0.1 {
                    calculationRow(
                        label: "Less active IOB",
                        value: -currentIOB,
                        color: DesignSystem.Colors.statusNormal
                    )
                }

                Divider()
                    .padding(.vertical, 4)

                // Total
                HStack {
                    Text("Suggested Dose")
                        .font(.system(size: 16, weight: .bold))
                        .foregroundColor(DesignSystem.Colors.gray80)

                    Spacer()

                    Text(String(format: "%.1f units", totalSuggested))
                        .font(.system(size: 24, weight: .bold, design: .rounded))
                        .foregroundColor(DesignSystem.Colors.statusNormal)
                }
            }
            .padding(16)
            .background(
                RoundedRectangle(cornerRadius: 16)
                    .fill(DesignSystem.Colors.statusNormal.opacity(0.1))
            )

            // Disclaimer
            Text("⚠️ Always verify with your healthcare provider. This is a calculation aid only.")
                .font(.system(size: 11))
                .foregroundColor(DesignSystem.Colors.gray60)
                .multilineTextAlignment(.center)
        }
        .padding(16)
        .background(
            RoundedRectangle(cornerRadius: 20)
                .fill(colorScheme == .dark ? Color.white.opacity(0.05) : .white)
        )
    }

    private func calculationRow(label: String, value: Double, color: Color) -> some View {
        HStack {
            Text(label)
                .font(.system(size: 14))
                .foregroundColor(DesignSystem.Colors.gray60)

            Spacer()

            Text(String(format: "%+.1f u", value))
                .font(.system(size: 15, weight: .semibold, design: .rounded))
                .foregroundColor(color)
        }
    }
}

// MARK: - Preview

#Preview("Insulin Tracker Card") {
    ScrollView {
        InsulinTrackerCard()
            .padding()
    }
    .background(DesignSystem.Colors.appBackground)
}

#Preview("Dark Mode") {
    ScrollView {
        InsulinTrackerCard()
            .padding()
    }
    .background(Color(red: 0.05, green: 0.05, blue: 0.07))
    .preferredColorScheme(.dark)
}

#Preview("Insulin Calculator") {
    InsulinCalculatorSheet(currentIOB: 2.5, onCalculate: { _ in })
}
