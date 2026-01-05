//
//  NutritionCardStyles.swift
//  diabete- care
//
//  All 5 Nutrition Card Styles for Comparison
//  Each style uses Canvas API and premium UI/UX
//

import SwiftUI

// MARK: - Shared Nutrition Data

struct NutritionData {
    let giValue: Int
    let carbsConsumed: Int
    let carbsTarget: Int
    let proteinConsumed: Int
    let proteinTarget: Int
    let fatConsumed: Int
    let fatTarget: Int
    let fiberConsumed: Int
    let fiberTarget: Int
    let caloriesConsumed: Int
    let caloriesTarget: Int

    static let sample = NutritionData(
        giValue: 52,
        carbsConsumed: 45,
        carbsTarget: 60,
        proteinConsumed: 28,
        proteinTarget: 50,
        fatConsumed: 18,
        fatTarget: 45,
        fiberConsumed: 12,
        fiberTarget: 25,
        caloriesConsumed: 820,
        caloriesTarget: 1800
    )

    var carbsPercent: Double { min(Double(carbsConsumed) / Double(carbsTarget), 1.0) }
    var proteinPercent: Double { min(Double(proteinConsumed) / Double(proteinTarget), 1.0) }
    var fatPercent: Double { min(Double(fatConsumed) / Double(fatTarget), 1.0) }
    var fiberPercent: Double { min(Double(fiberConsumed) / Double(fiberTarget), 1.0) }
    var caloriesPercent: Double { min(Double(caloriesConsumed) / Double(caloriesTarget), 1.0) }

    var giStatus: String {
        if giValue <= 55 { return "Low" }
        else if giValue <= 69 { return "Medium" }
        else { return "High" }
    }

    var giStatusColor: Color {
        if giValue <= 55 { return DesignSystem.Colors.statusNormal }
        else if giValue <= 69 { return DesignSystem.Colors.statusFair }
        else { return DesignSystem.Colors.statusBelow }
    }
}

// MARK: - ═══════════════════════════════════════════════════════════════
// MARK: STYLE 1: Compact Split Layout
// MARK: ═══════════════════════════════════════════════════════════════

struct NutritionStyle1Card: View {
    @Environment(\.colorScheme) var colorScheme
    @State private var animate: Bool = false
    let data: NutritionData

    init(data: NutritionData = .sample) {
        self.data = data
    }

    var body: some View {
        VStack(spacing: 14) {
            // Header
            HStack {
                Text("Style 1: Compact Split")
                    .font(.system(size: 16, weight: .bold))
                    .foregroundColor(DesignSystem.Colors.gray80)
                Spacer()
                Image(systemName: "chevron.right")
                    .font(.system(size: 12))
                    .foregroundColor(DesignSystem.Colors.gray40)
            }

            // Main content: GI Ring + Macro Bars
            HStack(alignment: .center, spacing: 20) {
                // GI Ring with Canvas
                style1GIRing

                // Macro progress bars
                VStack(spacing: 8) {
                    style1MacroBar(label: "Carbs", value: data.carbsConsumed, target: data.carbsTarget, percent: data.carbsPercent, color: DesignSystem.Colors.carbs)
                    style1MacroBar(label: "Protein", value: data.proteinConsumed, target: data.proteinTarget, percent: data.proteinPercent, color: DesignSystem.Colors.protein)
                    style1MacroBar(label: "Fat", value: data.fatConsumed, target: data.fatTarget, percent: data.fatPercent, color: DesignSystem.Colors.fat)
                    style1MacroBar(label: "Fiber", value: data.fiberConsumed, target: data.fiberTarget, percent: data.fiberPercent, color: DesignSystem.Colors.fiber)
                }
            }

            // Calories gauge bar
            style1CaloriesGauge

            // Status
            HStack(spacing: 6) {
                Image(systemName: "checkmark.circle.fill")
                    .foregroundColor(DesignSystem.Colors.statusNormal)
                Text("Good choices today")
                    .font(.system(size: 13, weight: .medium))
                    .foregroundColor(DesignSystem.Colors.statusNormal)
                Spacer()
                Text("\(data.caloriesConsumed) kcal")
                    .font(.system(size: 13, weight: .bold))
                    .foregroundColor(DesignSystem.Colors.gray60)
            }
        }
        .padding(16)
        .background(cardBackground)
        .onAppear {
            withAnimation(.easeOut(duration: 0.8)) {
                animate = true
            }
        }
    }

    private var style1GIRing: some View {
        ZStack {
            // Canvas ring with gradient segments
            Canvas { context, size in
                let center = CGPoint(x: size.width / 2, y: size.height / 2)
                let radius = min(size.width, size.height) / 2 - 8
                let progress = animate ? Double(data.giValue) / 100.0 : 0

                // Background ring
                var bgPath = Path()
                bgPath.addArc(center: center, radius: radius, startAngle: .degrees(-225), endAngle: .degrees(45), clockwise: false)
                context.stroke(bgPath, with: .color(DesignSystem.Colors.gray20), style: StrokeStyle(lineWidth: 8, lineCap: .round))

                // Progress ring with gradient
                let endAngle = -225 + (progress * 270)
                var progressPath = Path()
                progressPath.addArc(center: center, radius: radius, startAngle: .degrees(-225), endAngle: .degrees(endAngle), clockwise: false)

                let gradient = Gradient(colors: [
                    Color(red: 0.20, green: 0.78, blue: 0.45),
                    Color(red: 0.60, green: 0.75, blue: 0.40),
                    Color(red: 0.95, green: 0.70, blue: 0.30)
                ])
                context.stroke(progressPath, with: .linearGradient(gradient, startPoint: CGPoint(x: 0, y: size.height), endPoint: CGPoint(x: size.width, y: 0)), style: StrokeStyle(lineWidth: 8, lineCap: .round))
            }
            .frame(width: 80, height: 80)

            // Center content
            VStack(spacing: 2) {
                Text("\(data.giValue)")
                    .font(.system(size: 24, weight: .bold, design: .rounded))
                    .foregroundColor(DesignSystem.Colors.gray80)
                Text(data.giStatus)
                    .font(.system(size: 11, weight: .semibold))
                    .foregroundColor(data.giStatusColor)
            }
        }
    }

    private func style1MacroBar(label: String, value: Int, target: Int, percent: Double, color: Color) -> some View {
        HStack(spacing: 8) {
            Text(label)
                .font(.system(size: 11, weight: .medium))
                .foregroundColor(DesignSystem.Colors.gray60)
                .frame(width: 45, alignment: .leading)

            Text("\(value)g/\(target)g")
                .font(.system(size: 11, weight: .bold))
                .foregroundColor(color)
                .frame(width: 55, alignment: .trailing)

            // Canvas progress bar
            Canvas { context, size in
                let rect = CGRect(origin: .zero, size: size)
                let bgPath = Path(roundedRect: rect, cornerRadius: size.height / 2)
                context.fill(bgPath, with: .color(color.opacity(0.15)))

                let progressWidth = size.width * (animate ? percent : 0)
                let progressRect = CGRect(x: 0, y: 0, width: progressWidth, height: size.height)
                let progressPath = Path(roundedRect: progressRect, cornerRadius: size.height / 2)

                let gradient = Gradient(colors: [color.opacity(0.8), color])
                context.fill(progressPath, with: .linearGradient(gradient, startPoint: .zero, endPoint: CGPoint(x: size.width, y: 0)))
            }
            .frame(height: 6)
        }
    }

    private var style1CaloriesGauge: some View {
        VStack(spacing: 4) {
            Canvas { context, size in
                let rect = CGRect(origin: .zero, size: size)

                // Background gradient
                let bgGradient = Gradient(colors: [
                    DesignSystem.Colors.statusNormal.opacity(0.2),
                    DesignSystem.Colors.statusFair.opacity(0.2),
                    DesignSystem.Colors.statusBelow.opacity(0.2)
                ])
                let bgPath = Path(roundedRect: rect, cornerRadius: size.height / 2)
                context.fill(bgPath, with: .linearGradient(bgGradient, startPoint: .zero, endPoint: CGPoint(x: size.width, y: 0)))

                // Progress
                let progressWidth = size.width * (animate ? data.caloriesPercent : 0)
                let progressRect = CGRect(x: 0, y: 0, width: progressWidth, height: size.height)
                let progressPath = Path(roundedRect: progressRect, cornerRadius: size.height / 2)

                let progressGradient = Gradient(colors: [DesignSystem.Colors.statusNormal, data.caloriesPercent > 0.7 ? DesignSystem.Colors.statusFair : DesignSystem.Colors.statusNormal])
                context.fill(progressPath, with: .linearGradient(progressGradient, startPoint: .zero, endPoint: CGPoint(x: size.width, y: 0)))

                // Marker dot
                let dotX = progressWidth - 6
                let dotRect = CGRect(x: max(0, dotX), y: -1, width: 12, height: 12)
                context.fill(Path(ellipseIn: dotRect), with: .color(.white))
                context.stroke(Path(ellipseIn: dotRect), with: .color(Color.black.opacity(0.1)), lineWidth: 1)
            }
            .frame(height: 10)

            HStack {
                Text("0")
                Spacer()
                Text("\(data.caloriesTarget)")
            }
            .font(.system(size: 9, weight: .medium))
            .foregroundColor(DesignSystem.Colors.gray40)
        }
    }

    private var cardBackground: some View {
        RoundedRectangle(cornerRadius: 16)
            .fill(colorScheme == .dark ? Color(red: 0.11, green: 0.11, blue: 0.12) : Color.white)
            .shadow(color: Color.black.opacity(0.04), radius: 8, x: 0, y: 2)
    }
}

// MARK: - ═══════════════════════════════════════════════════════════════
// MARK: STYLE 2: Colorful Horizontal Cards
// MARK: ═══════════════════════════════════════════════════════════════

struct NutritionStyle2Card: View {
    @Environment(\.colorScheme) var colorScheme
    @State private var animate: Bool = false
    let data: NutritionData

    init(data: NutritionData = .sample) {
        self.data = data
    }

    var body: some View {
        VStack(spacing: 12) {
            // Header
            HStack {
                Text("Style 2: Colorful Horizontal")
                    .font(.system(size: 16, weight: .bold))
                    .foregroundColor(DesignSystem.Colors.gray80)
                Spacer()
                Image(systemName: "chevron.right")
                    .font(.system(size: 12))
                    .foregroundColor(DesignSystem.Colors.gray40)
            }

            // Top row: GI + Carbs
            HStack(spacing: 12) {
                // GI Card
                style2GICard

                // Carbs Card
                style2CarbsCard
            }

            // Bottom row: Protein + Fat
            HStack(spacing: 12) {
                style2MacroMiniCard(label: "Protein", value: data.proteinConsumed, percent: data.proteinPercent, color: DesignSystem.Colors.protein, icon: "fish.fill")
                style2MacroMiniCard(label: "Fat", value: data.fatConsumed, percent: data.fatPercent, color: DesignSystem.Colors.fat, icon: "drop.fill")
                style2MacroMiniCard(label: "Fiber", value: data.fiberConsumed, percent: data.fiberPercent, color: DesignSystem.Colors.fiber, icon: "leaf.fill")
            }

            // Calories bar
            style2CaloriesBar
        }
        .padding(16)
        .background(cardBackground)
        .onAppear {
            withAnimation(.easeOut(duration: 0.8)) {
                animate = true
            }
        }
    }

    private var style2GICard: some View {
        VStack(spacing: 6) {
            HStack {
                Circle()
                    .fill(data.giStatusColor)
                    .frame(width: 8, height: 8)
                Text("GI Score")
                    .font(.system(size: 11, weight: .medium))
                    .foregroundColor(DesignSystem.Colors.gray60)
            }

            // Tick gauge with Canvas
            ZStack {
                Canvas { context, size in
                    let center = CGPoint(x: size.width / 2, y: size.height / 2)
                    let radius = min(size.width, size.height) / 2 - 4
                    let tickCount = 30
                    let progress = animate ? Double(data.giValue) / 100.0 : 0
                    let filledTicks = Int(progress * Double(tickCount))

                    for i in 0..<tickCount {
                        let tickProgress = Double(i) / Double(tickCount)
                        let angle = Angle(degrees: -135 + tickProgress * 270)
                        let isFilled = i < filledTicks

                        let innerRadius = radius - 6
                        let outerRadius = radius

                        let innerPoint = CGPoint(
                            x: center.x + CGFloat(cos(angle.radians)) * innerRadius,
                            y: center.y + CGFloat(sin(angle.radians)) * innerRadius
                        )
                        let outerPoint = CGPoint(
                            x: center.x + CGFloat(cos(angle.radians)) * outerRadius,
                            y: center.y + CGFloat(sin(angle.radians)) * outerRadius
                        )

                        var tickPath = Path()
                        tickPath.move(to: innerPoint)
                        tickPath.addLine(to: outerPoint)

                        let tickColor = isFilled ? gradientColor(at: tickProgress) : Color.gray.opacity(0.2)
                        context.stroke(tickPath, with: .color(tickColor), style: StrokeStyle(lineWidth: 2, lineCap: .round))
                    }
                }
                .frame(width: 50, height: 50)

                Text("\(data.giValue)")
                    .font(.system(size: 18, weight: .bold, design: .rounded))
                    .foregroundColor(data.giStatusColor)
            }

            Text(data.giStatus)
                .font(.system(size: 10, weight: .semibold))
                .foregroundColor(data.giStatusColor)
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 10)
        .background(
            RoundedRectangle(cornerRadius: 12)
                .fill(data.giStatusColor.opacity(0.1))
        )
    }

    private var style2CarbsCard: some View {
        VStack(spacing: 6) {
            HStack {
                Image(systemName: "leaf.fill")
                    .font(.system(size: 10))
                    .foregroundColor(DesignSystem.Colors.carbs)
                Text("Carbs")
                    .font(.system(size: 11, weight: .medium))
                    .foregroundColor(DesignSystem.Colors.gray60)
                Spacer()
                Text("\(Int(data.carbsPercent * 100))%")
                    .font(.system(size: 11, weight: .bold))
                    .foregroundColor(DesignSystem.Colors.carbs)
            }

            Text("\(data.carbsConsumed)g")
                .font(.system(size: 24, weight: .bold, design: .rounded))
                .foregroundColor(DesignSystem.Colors.carbs)

            // Progress bar
            Canvas { context, size in
                let rect = CGRect(origin: .zero, size: size)
                let bgPath = Path(roundedRect: rect, cornerRadius: size.height / 2)
                context.fill(bgPath, with: .color(DesignSystem.Colors.carbs.opacity(0.2)))

                let progressWidth = size.width * (animate ? data.carbsPercent : 0)
                let progressRect = CGRect(x: 0, y: 0, width: progressWidth, height: size.height)
                let progressPath = Path(roundedRect: progressRect, cornerRadius: size.height / 2)
                context.fill(progressPath, with: .color(DesignSystem.Colors.carbs))
            }
            .frame(height: 6)

            Text("of \(data.carbsTarget)g target")
                .font(.system(size: 10, weight: .medium))
                .foregroundColor(DesignSystem.Colors.gray40)
        }
        .frame(maxWidth: .infinity)
        .padding(10)
        .background(
            RoundedRectangle(cornerRadius: 12)
                .fill(DesignSystem.Colors.carbs.opacity(0.08))
        )
    }

    private func style2MacroMiniCard(label: String, value: Int, percent: Double, color: Color, icon: String) -> some View {
        VStack(spacing: 4) {
            Image(systemName: icon)
                .font(.system(size: 14))
                .foregroundColor(color)

            Text("\(value)g")
                .font(.system(size: 16, weight: .bold, design: .rounded))
                .foregroundColor(color)

            Text(label)
                .font(.system(size: 10, weight: .medium))
                .foregroundColor(DesignSystem.Colors.gray60)

            // Mini progress
            Canvas { context, size in
                let rect = CGRect(origin: .zero, size: size)
                context.fill(Path(roundedRect: rect, cornerRadius: 2), with: .color(color.opacity(0.2)))

                let progressWidth = size.width * (animate ? percent : 0)
                let progressRect = CGRect(x: 0, y: 0, width: progressWidth, height: size.height)
                context.fill(Path(roundedRect: progressRect, cornerRadius: 2), with: .color(color))
            }
            .frame(height: 4)
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 8)
        .background(
            RoundedRectangle(cornerRadius: 10)
                .fill(color.opacity(0.08))
        )
    }

    private var style2CaloriesBar: some View {
        VStack(spacing: 4) {
            HStack {
                Text("\(data.caloriesConsumed) kcal")
                    .font(.system(size: 14, weight: .bold))
                    .foregroundColor(DesignSystem.Colors.gray80)
                Spacer()
                Text("/ \(data.caloriesTarget)")
                    .font(.system(size: 12, weight: .medium))
                    .foregroundColor(DesignSystem.Colors.gray40)
            }

            Canvas { context, size in
                // Rainbow gradient background
                let rect = CGRect(origin: .zero, size: size)
                let gradient = Gradient(colors: [
                    DesignSystem.Colors.statusNormal,
                    DesignSystem.Colors.statusFair,
                    DesignSystem.Colors.statusBelow
                ])
                let bgPath = Path(roundedRect: rect, cornerRadius: size.height / 2)
                context.fill(bgPath, with: .linearGradient(gradient, startPoint: .zero, endPoint: CGPoint(x: size.width, y: 0)))
                context.blendMode = .destinationOut

                // Cut out unfilled portion
                let unfilledStart = size.width * (animate ? data.caloriesPercent : 0)
                let unfilledRect = CGRect(x: unfilledStart, y: 0, width: size.width - unfilledStart, height: size.height)
                context.fill(Path(roundedRect: unfilledRect, cornerRadius: size.height / 2), with: .color(.white))
            }
            .frame(height: 8)
            .background(
                RoundedRectangle(cornerRadius: 4)
                    .fill(Color.gray.opacity(0.15))
            )
            .compositingGroup()

            HStack {
                Text("✓ Good choices today")
                    .font(.system(size: 11, weight: .medium))
                    .foregroundColor(DesignSystem.Colors.statusNormal)
                Spacer()
            }
        }
    }

    private func gradientColor(at progress: Double) -> Color {
        if progress < 0.5 {
            return DesignSystem.Colors.statusNormal
        } else if progress < 0.75 {
            return DesignSystem.Colors.statusFair
        } else {
            return DesignSystem.Colors.statusBelow
        }
    }

    private var cardBackground: some View {
        RoundedRectangle(cornerRadius: 16)
            .fill(colorScheme == .dark ? Color(red: 0.11, green: 0.11, blue: 0.12) : Color.white)
            .shadow(color: Color.black.opacity(0.04), radius: 8, x: 0, y: 2)
    }
}

// MARK: - ═══════════════════════════════════════════════════════════════
// MARK: STYLE 3: Premium Ring + Bars (FINAL - Matching Image 1)
// MARK: ═══════════════════════════════════════════════════════════════

struct NutritionStyle3Card: View {
    @Environment(\.colorScheme) var colorScheme
    @State private var animate: Bool = false
    let data: NutritionData

    init(data: NutritionData = .sample) {
        self.data = data
    }

    var body: some View {
        VStack(spacing: 14) {
            // Header
            HStack {
                Text("Today's Nutrition")
                    .font(.system(size: 17, weight: .bold))
                    .foregroundColor(DesignSystem.Colors.gray80)
                Spacer()
                Image(systemName: "chevron.right")
                    .font(.system(size: 12))
                    .foregroundColor(DesignSystem.Colors.gray40)
            }

            // Main content: GI Ring + Macro Bars (center aligned)
            HStack(alignment: .center, spacing: 20) {
                // Large GI Ring (centered with macros)
                style3GIRing

                // Macro bars (matching Image 1 style)
                VStack(spacing: 12) {
                    style3MacroBar(label: "Carbs", value: data.carbsConsumed, target: data.carbsTarget, percent: data.carbsPercent, color: Color(red: 1.0, green: 0.65, blue: 0.0)) // Orange
                    style3MacroBar(label: "Protein", value: data.proteinConsumed, target: data.proteinTarget, percent: data.proteinPercent, color: Color(red: 0.95, green: 0.40, blue: 0.50)) // Pink/Red
                    style3MacroBar(label: "Fat", value: data.fatConsumed, target: data.fatTarget, percent: data.fatPercent, color: Color(red: 0.35, green: 0.55, blue: 0.95)) // Blue
                    style3MacroBar(label: "Fiber", value: data.fiberConsumed, target: data.fiberTarget, percent: data.fiberPercent, color: Color(red: 0.20, green: 0.78, blue: 0.45)) // Green
                }
            }

            Divider()
                .padding(.vertical, 2)

            // Calories section at bottom (like Image 1)
            style3CaloriesSection
        }
        .padding(16)
        .background(cardBackground)
        .onAppear {
            withAnimation(.easeOut(duration: 0.8)) {
                animate = true
            }
        }
    }

    // MARK: - GI Ring (Large, with tick marks - like Image 1)
    
    private var style3GIRing: some View {
        VStack(spacing: 6) {
            ZStack {
                // Outer decorative ring with tick marks
                Canvas { context, size in
                    let center = CGPoint(x: size.width / 2, y: size.height / 2)
                    let outerRadius = min(size.width, size.height) / 2 - 2
                    let innerRadius = outerRadius - 12
                    let progress = animate ? Double(data.giValue) / 100.0 : 0

                    // Background ring with tick marks
                    let tickCount = 60
                    for i in 0..<tickCount {
                        let angle = Angle(degrees: Double(i) * (360.0 / Double(tickCount)) - 90)
                        let isFilled = Double(i) / Double(tickCount) < progress

                        let innerPoint = CGPoint(
                            x: center.x + CGFloat(cos(angle.radians)) * innerRadius,
                            y: center.y + CGFloat(sin(angle.radians)) * innerRadius
                        )
                        let outerPoint = CGPoint(
                            x: center.x + CGFloat(cos(angle.radians)) * outerRadius,
                            y: center.y + CGFloat(sin(angle.radians)) * outerRadius
                        )

                        var tickPath = Path()
                        tickPath.move(to: innerPoint)
                        tickPath.addLine(to: outerPoint)

                        let tickColor: Color
                        if isFilled {
                            // Green gradient for GI (low is good)
                            tickColor = Color(red: 0.20, green: 0.78, blue: 0.45)
                        } else {
                            tickColor = Color.gray.opacity(0.15)
                        }

                        context.stroke(tickPath, with: .color(tickColor), style: StrokeStyle(lineWidth: 2, lineCap: .round))
                    }

                    // Inner glow
                    let glowRadius = innerRadius - 8
                    let glowRect = CGRect(
                        x: center.x - glowRadius,
                        y: center.y - glowRadius,
                        width: glowRadius * 2,
                        height: glowRadius * 2
                    )
                    context.fill(Path(ellipseIn: glowRect), with: .radialGradient(
                        Gradient(colors: [data.giStatusColor.opacity(0.15), Color.clear]),
                        center: center,
                        startRadius: 0,
                        endRadius: glowRadius
                    ))
                }
                .frame(width: 100, height: 100)

                // Center content - GI value and status
                VStack(spacing: 2) {
                    Text("\(data.giValue)")
                        .font(.system(size: 32, weight: .bold, design: .rounded))
                        .foregroundColor(DesignSystem.Colors.gray80)
                    Text(data.giStatus)
                        .font(.system(size: 13, weight: .semibold))
                        .foregroundColor(data.giStatusColor)
                }
            }

            Text("GI Score")
                .font(.system(size: 12, weight: .medium))
                .foregroundColor(DesignSystem.Colors.gray60)
        }
    }

    // MARK: - Macro Bar (Matching Image 1 style - colorful gradient bars)
    
    private func style3MacroBar(label: String, value: Int, target: Int, percent: Double, color: Color) -> some View {
        VStack(spacing: 4) {
            HStack {
                Circle()
                    .fill(color)
                    .frame(width: 10, height: 10)
                Text(label)
                    .font(.system(size: 14, weight: .medium))
                    .foregroundColor(DesignSystem.Colors.gray80)
                Spacer()
                Text("\(value)/\(target)g")
                    .font(.system(size: 14, weight: .bold))
                    .foregroundColor(color)
            }

            // Gradient progress bar (like Image 1)
            GeometryReader { geometry in
                ZStack(alignment: .leading) {
                    // Background - lighter version of color
                    RoundedRectangle(cornerRadius: 4)
                        .fill(color.opacity(0.25))
                    
                    // Progress bar with gradient
                    RoundedRectangle(cornerRadius: 4)
                        .fill(
                            LinearGradient(
                                colors: [color, color.opacity(0.7)],
                                startPoint: .leading,
                                endPoint: .trailing
                            )
                        )
                        .frame(width: geometry.size.width * (animate ? percent : 0))
                }
            }
            .frame(height: 8)
        }
    }

    // MARK: - Calories Section (Enhanced gauge with numbers)
    
    private var style3CaloriesSection: some View {
        VStack(spacing: 10) {
            // Calories header
            HStack {
                HStack(alignment: .firstTextBaseline, spacing: 4) {
                    Text("\(data.caloriesConsumed)")
                        .font(.system(size: 26, weight: .bold, design: .rounded))
                        .foregroundColor(DesignSystem.Colors.gray80)
                    Text("kcal")
                        .font(.system(size: 15, weight: .medium))
                        .foregroundColor(DesignSystem.Colors.gray40)
                }
                
                Spacer()
                
                Text("/ \(NumberFormatter.localizedString(from: NSNumber(value: data.caloriesTarget), number: .decimal)) target")
                    .font(.system(size: 14, weight: .medium))
                    .foregroundColor(DesignSystem.Colors.gray40)
            }

            // Enhanced colorful gradient calories bar
            GeometryReader { geometry in
                ZStack(alignment: .leading) {
                    // Multi-color gradient background
                    RoundedRectangle(cornerRadius: 6)
                        .fill(
                            LinearGradient(
                                colors: [
                                    Color(red: 0.20, green: 0.78, blue: 0.45).opacity(0.25), // Green
                                    Color(red: 0.60, green: 0.80, blue: 0.40).opacity(0.25), // Yellow-Green
                                    Color(red: 0.95, green: 0.75, blue: 0.30).opacity(0.25), // Yellow
                                    Color(red: 0.95, green: 0.50, blue: 0.35).opacity(0.25)  // Red
                                ],
                                startPoint: .leading,
                                endPoint: .trailing
                            )
                        )
                    
                    // Progress bar with gradient
                    RoundedRectangle(cornerRadius: 6)
                        .fill(
                            LinearGradient(
                                colors: [
                                    Color(red: 0.20, green: 0.78, blue: 0.45), // Green
                                    data.caloriesPercent > 0.5 ? Color(red: 0.60, green: 0.80, blue: 0.40) : Color(red: 0.20, green: 0.78, blue: 0.45),
                                    data.caloriesPercent > 0.75 ? Color(red: 0.95, green: 0.75, blue: 0.30) : Color(red: 0.60, green: 0.80, blue: 0.40)
                                ],
                                startPoint: .leading,
                                endPoint: .trailing
                            )
                        )
                        .frame(width: geometry.size.width * (animate ? data.caloriesPercent : 0))
                        .shadow(color: Color(red: 0.20, green: 0.78, blue: 0.45).opacity(0.3), radius: 4, x: 0, y: 2)
                }
            }
            .frame(height: 14)

            // Numbers below gauge showing consumed and remaining
            HStack {
                // Consumed
                HStack(spacing: 4) {
                    Circle()
                        .fill(Color(red: 0.20, green: 0.78, blue: 0.45))
                        .frame(width: 8, height: 8)
                    Text("Consumed: \(data.caloriesConsumed)")
                        .font(.system(size: 12, weight: .medium))
                        .foregroundColor(DesignSystem.Colors.gray60)
                }
                
                Spacer()
                
                // Remaining
                HStack(spacing: 4) {
                    Circle()
                        .fill(Color.gray.opacity(0.3))
                        .frame(width: 8, height: 8)
                    Text("Remaining: \(data.caloriesTarget - data.caloriesConsumed)")
                        .font(.system(size: 12, weight: .medium))
                        .foregroundColor(DesignSystem.Colors.gray60)
                }
            }
        }
    }

    private var cardBackground: some View {
        RoundedRectangle(cornerRadius: 16)
            .fill(colorScheme == .dark ? Color(red: 0.11, green: 0.11, blue: 0.12) : Color.white)
            .shadow(color: Color.black.opacity(0.05), radius: 10, x: 0, y: 3)
    }
}

// MARK: - ═══════════════════════════════════════════════════════════════
// MARK: STYLE 4: Ultra Compact (Already implemented in NutritionBevelCard)
// MARK: ═══════════════════════════════════════════════════════════════

// Style 4 is the current NutritionBevelCard - keeping for reference

// MARK: - ═══════════════════════════════════════════════════════════════
// MARK: STYLE 5: Bevel Premium (Apple Design Award Style)
// MARK: ═══════════════════════════════════════════════════════════════

struct NutritionStyle5Card: View {
    @Environment(\.colorScheme) var colorScheme
    @State private var animate: Bool = false
    let data: NutritionData

    init(data: NutritionData = .sample) {
        self.data = data
    }

    var body: some View {
        VStack(spacing: 14) {
            // Header
            HStack {
                Text("Style 5: Bevel Premium")
                    .font(.system(size: 16, weight: .bold))
                    .foregroundColor(DesignSystem.Colors.gray80)
                Spacer()
                Image(systemName: "chevron.right")
                    .font(.system(size: 12))
                    .foregroundColor(DesignSystem.Colors.gray40)
            }

            HStack(alignment: .top, spacing: 16) {
                // Dot matrix GI dial
                style5DotMatrixGI

                // Macro cards
                VStack(spacing: 8) {
                    style5MacroCard(label: "Carbs", value: data.carbsConsumed, target: data.carbsTarget, percent: data.carbsPercent, color: DesignSystem.Colors.carbs)
                    style5MacroCard(label: "Protein", value: data.proteinConsumed, target: data.proteinTarget, percent: data.proteinPercent, color: DesignSystem.Colors.protein)
                    style5MacroCard(label: "Fat", value: data.fatConsumed, target: data.fatTarget, percent: data.fatPercent, color: DesignSystem.Colors.fat)
                }
            }

            // Calories with fire icon
            style5CaloriesRow
        }
        .padding(16)
        .background(cardBackground)
        .onAppear {
            withAnimation(.easeOut(duration: 0.8)) {
                animate = true
            }
        }
    }

    private var style5DotMatrixGI: some View {
        VStack(spacing: 8) {
            // Dot matrix visualization
            Canvas { context, size in
                let rows = 8
                let cols = 8
                let dotSize: CGFloat = 8
                let spacing: CGFloat = 3
                let progress = animate ? Double(data.giValue) / 100.0 : 0
                let filledDots = Int(progress * Double(rows * cols))

                let totalWidth = CGFloat(cols) * dotSize + CGFloat(cols - 1) * spacing
                let totalHeight = CGFloat(rows) * dotSize + CGFloat(rows - 1) * spacing
                let startX = (size.width - totalWidth) / 2
                let startY = (size.height - totalHeight) / 2

                var dotIndex = 0
                for row in 0..<rows {
                    for col in 0..<cols {
                        let x = startX + CGFloat(col) * (dotSize + spacing)
                        let y = startY + CGFloat(row) * (dotSize + spacing)
                        let rect = CGRect(x: x, y: y, width: dotSize, height: dotSize)

                        let isFilled = dotIndex < filledDots

                        if isFilled {
                            // Gradient color based on position
                            let colorProgress = Double(dotIndex) / Double(rows * cols)
                            let dotColor: Color
                            if colorProgress < 0.55 {
                                dotColor = DesignSystem.Colors.statusNormal
                            } else if colorProgress < 0.70 {
                                dotColor = DesignSystem.Colors.statusFair
                            } else {
                                dotColor = DesignSystem.Colors.statusBelow
                            }

                            // Shadow
                            let shadowRect = CGRect(x: x + 1, y: y + 1, width: dotSize, height: dotSize)
                            context.fill(Path(ellipseIn: shadowRect), with: .color(Color.black.opacity(0.15)))

                            // Main dot
                            context.fill(Path(ellipseIn: rect), with: .color(dotColor))

                            // Highlight
                            let highlightRect = CGRect(x: x + 2, y: y + 2, width: dotSize * 0.3, height: dotSize * 0.3)
                            context.fill(Path(ellipseIn: highlightRect), with: .color(Color.white.opacity(0.4)))
                        } else {
                            context.fill(Path(ellipseIn: rect), with: .color(Color.gray.opacity(0.15)))
                        }

                        dotIndex += 1
                    }
                }
            }
            .frame(width: 100, height: 100)

            // Value below
            VStack(spacing: 2) {
                Text("\(data.giValue)")
                    .font(.system(size: 28, weight: .bold, design: .rounded))
                    .foregroundColor(DesignSystem.Colors.gray80)
                Text(data.giStatus + " GI")
                    .font(.system(size: 11, weight: .semibold))
                    .foregroundColor(data.giStatusColor)
            }
        }
    }

    private func style5MacroCard(label: String, value: Int, target: Int, percent: Double, color: Color) -> some View {
        HStack(spacing: 10) {
            Circle()
                .fill(color)
                .frame(width: 10, height: 10)

            Text(label)
                .font(.system(size: 13, weight: .medium))
                .foregroundColor(DesignSystem.Colors.gray60)
                .frame(width: 55, alignment: .leading)

            // Progress bar with glow
            Canvas { context, size in
                let rect = CGRect(origin: .zero, size: size)
                context.fill(Path(roundedRect: rect, cornerRadius: size.height / 2), with: .color(color.opacity(0.15)))

                let progressWidth = size.width * (animate ? percent : 0)
                let progressRect = CGRect(x: 0, y: 0, width: progressWidth, height: size.height)

                // Glow
                context.addFilter(.blur(radius: 2))
                context.fill(Path(roundedRect: progressRect, cornerRadius: size.height / 2), with: .color(color.opacity(0.4)))
                context.addFilter(.blur(radius: 0))

                // Bar
                context.fill(Path(roundedRect: progressRect, cornerRadius: size.height / 2), with: .color(color))
            }
            .frame(height: 8)

            Text("\(value)/\(target)g")
                .font(.system(size: 11, weight: .bold))
                .foregroundColor(color)
                .frame(width: 50, alignment: .trailing)
        }
        .padding(.vertical, 8)
        .padding(.horizontal, 10)
        .background(
            RoundedRectangle(cornerRadius: 10)
                .fill(color.opacity(0.06))
        )
    }

    private var style5CaloriesRow: some View {
        VStack(spacing: 6) {
            // Colorful gradient bar
            Canvas { context, size in
                let rect = CGRect(origin: .zero, size: size)

                // Rainbow gradient
                let gradient = Gradient(colors: [
                    Color(red: 0.20, green: 0.78, blue: 0.45),
                    Color(red: 0.50, green: 0.80, blue: 0.40),
                    Color(red: 0.80, green: 0.75, blue: 0.35),
                    Color(red: 0.95, green: 0.60, blue: 0.30),
                    Color(red: 0.95, green: 0.40, blue: 0.35)
                ])

                // Background
                context.fill(Path(roundedRect: rect, cornerRadius: size.height / 2), with: .linearGradient(gradient.opacity(0.25), startPoint: .zero, endPoint: CGPoint(x: size.width, y: 0)))

                // Progress
                let progressWidth = size.width * (animate ? data.caloriesPercent : 0)
                let progressRect = CGRect(x: 0, y: 0, width: progressWidth, height: size.height)
                context.fill(Path(roundedRect: progressRect, cornerRadius: size.height / 2), with: .linearGradient(gradient, startPoint: .zero, endPoint: CGPoint(x: size.width, y: 0)))

                // Marker
                let markerX = progressWidth - 7
                let markerRect = CGRect(x: max(0, markerX), y: -2, width: 14, height: 14)
                context.fill(Path(ellipseIn: markerRect), with: .color(.white))
                context.stroke(Path(ellipseIn: markerRect), with: .color(Color.black.opacity(0.1)), lineWidth: 1)
            }
            .frame(height: 10)

            HStack {
                HStack(spacing: 4) {
                    Image(systemName: "flame.fill")
                        .foregroundColor(DesignSystem.Colors.statusFair)
                    Text("\(data.caloriesConsumed)")
                        .font(.system(size: 16, weight: .bold, design: .rounded))
                        .foregroundColor(DesignSystem.Colors.gray80)
                    Text("kcal eaten")
                        .font(.system(size: 12, weight: .medium))
                        .foregroundColor(DesignSystem.Colors.gray40)
                }

                Spacer()

                Text("/ \(data.caloriesTarget)")
                    .font(.system(size: 12, weight: .medium))
                    .foregroundColor(DesignSystem.Colors.gray40)
            }

            HStack {
                Image(systemName: "checkmark.circle.fill")
                    .foregroundColor(DesignSystem.Colors.statusNormal)
                Text("Good choices today")
                    .font(.system(size: 12, weight: .medium))
                    .foregroundColor(DesignSystem.Colors.statusNormal)
                Spacer()
            }
        }
    }

    private var cardBackground: some View {
        RoundedRectangle(cornerRadius: 16)
            .fill(colorScheme == .dark ? Color(red: 0.11, green: 0.11, blue: 0.12) : Color.white)
            .shadow(color: Color.black.opacity(0.04), radius: 8, x: 0, y: 2)
    }
}

// MARK: - Extension for Gradient Opacity

extension Gradient {
    func opacity(_ opacity: Double) -> Gradient {
        Gradient(colors: stops.map { Color($0.color).opacity(opacity) })
    }
}

// MARK: - Preview All Styles

#Preview("All Nutrition Styles") {
    ScrollView {
        VStack(spacing: 20) {
            NutritionStyle1Card()
            NutritionStyle2Card()
            NutritionStyle3Card()
            NutritionBevelCard() // Style 4
            NutritionStyle5Card()
        }
        .padding(.horizontal, 16)
        .padding(.vertical, 20)
    }
    .background(Color(red: 0.965, green: 0.965, blue: 0.973))
}

#Preview("All Styles - Dark") {
    ScrollView {
        VStack(spacing: 20) {
            NutritionStyle1Card()
            NutritionStyle2Card()
            NutritionStyle3Card()
            NutritionBevelCard()
            NutritionStyle5Card()
        }
        .padding(.horizontal, 16)
        .padding(.vertical, 20)
    }
    .background(Color(red: 0.06, green: 0.06, blue: 0.08))
    .preferredColorScheme(.dark)
}
