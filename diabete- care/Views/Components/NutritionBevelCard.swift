//
//  NutritionBevelCard.swift
//  diabete- care
//
//  Today's Nutrition Card - Style 4: Ultra Compact
//  Unified card combining GI + Macros + Calories for diabetes management
//
//  Design: Compact horizontal layout optimized for home screen
//  Features:
//  - GI dial (compact) - glycemic index score
//  - Carbs as priority (diabetes-critical)
//  - Protein, Fat with colorful progress bars
//  - Calories gauge at bottom
//  - Status message with checkmark
//

import SwiftUI

// MARK: - Nutrition Bevel Card (Style 4: Ultra Compact)

struct NutritionBevelCard: View {
    @Environment(\.colorScheme) var colorScheme
    @State private var animateProgress: Bool = false

    // Sample data - replace with real data
    let giValue: Int = 52
    let carbsConsumed: Int = 45
    let carbsTarget: Int = 60
    let proteinConsumed: Int = 28
    let proteinTarget: Int = 50
    let fatConsumed: Int = 18
    let fatTarget: Int = 45
    let caloriesConsumed: Int = 820
    let caloriesTarget: Int = 1800

    // Computed percentages
    private var carbsPercent: Double { min(Double(carbsConsumed) / Double(carbsTarget), 1.0) }
    private var proteinPercent: Double { min(Double(proteinConsumed) / Double(proteinTarget), 1.0) }
    private var fatPercent: Double { min(Double(fatConsumed) / Double(fatTarget), 1.0) }
    private var caloriesPercent: Double { min(Double(caloriesConsumed) / Double(caloriesTarget), 1.0) }

    // GI Status
    private var giStatus: String {
        if giValue <= 55 { return "Low" }
        else if giValue <= 69 { return "Med" }
        else { return "High" }
    }

    private var giStatusColor: Color {
        if giValue <= 55 { return DesignSystem.Colors.statusNormal }
        else if giValue <= 69 { return DesignSystem.Colors.statusFair }
        else { return DesignSystem.Colors.statusBelow }
    }

    // Overall status
    private var overallStatus: String {
        if giValue <= 55 && carbsPercent <= 0.85 {
            return "Good choices today"
        } else if giValue <= 69 && carbsPercent <= 1.0 {
            return "On track"
        } else {
            return "Watch your carbs"
        }
    }

    private var overallStatusColor: Color {
        if giValue <= 55 && carbsPercent <= 0.85 {
            return DesignSystem.Colors.statusNormal
        } else if giValue <= 69 && carbsPercent <= 1.0 {
            return DesignSystem.Colors.statusFair
        } else {
            return DesignSystem.Colors.statusBelow
        }
    }

    var body: some View {
        VStack(spacing: 12) {
            // Header
            cardHeader

            // Main content: GI Dial + Macros
            HStack(alignment: .center, spacing: 16) {
                // Compact GI Dial
                compactGIDial

                // Macros with progress bars
                macrosSection
            }

            // Calories gauge
            caloriesGauge

            // Status message
            statusRow
        }
        .padding(16)
        .background(cardBackground)
        .onAppear {
            withAnimation(.easeOut(duration: 0.8)) {
                animateProgress = true
            }
        }
    }

    // MARK: - Card Header

    private var cardHeader: some View {
        HStack {
            Text("Today's Nutrition")
                .font(.system(size: 18, weight: .bold))
                .foregroundColor(DesignSystem.Colors.gray80)

            Spacer()

            Image(systemName: "chevron.right")
                .font(.system(size: 14, weight: .medium))
                .foregroundColor(DesignSystem.Colors.gray40)
        }
    }

    // MARK: - Compact GI Dial

    private var compactGIDial: some View {
        VStack(spacing: 4) {
            ZStack {
                // Background ring
                Circle()
                    .stroke(
                        DesignSystem.Colors.gray20,
                        style: StrokeStyle(lineWidth: 6)
                    )
                    .frame(width: 60, height: 60)

                // Progress ring
                Circle()
                    .trim(from: 0, to: animateProgress ? CGFloat(giValue) / 100.0 : 0)
                    .stroke(
                        giGradient,
                        style: StrokeStyle(lineWidth: 6, lineCap: .round)
                    )
                    .frame(width: 60, height: 60)
                    .rotationEffect(.degrees(-90))

                // Center content
                VStack(spacing: 0) {
                    Text("\(giValue)")
                        .font(.system(size: 22, weight: .bold, design: .rounded))
                        .foregroundColor(DesignSystem.Colors.gray80)

                    Text(giStatus)
                        .font(.system(size: 10, weight: .semibold))
                        .foregroundColor(giStatusColor)
                }
            }

            Text("GI")
                .font(.system(size: 11, weight: .medium))
                .foregroundColor(DesignSystem.Colors.gray60)
        }
    }

    private var giGradient: LinearGradient {
        LinearGradient(
            colors: [
                Color(red: 0.20, green: 0.78, blue: 0.45),  // Green
                Color(red: 0.40, green: 0.75, blue: 0.55),
                Color(red: 0.70, green: 0.70, blue: 0.40),
                Color(red: 0.95, green: 0.60, blue: 0.30)   // Orange
            ],
            startPoint: .leading,
            endPoint: .trailing
        )
    }

    // MARK: - Macros Section

    private var macrosSection: some View {
        VStack(spacing: 10) {
            // Carbs - Priority (Orange)
            macroRow(
                label: "Carbs",
                consumed: carbsConsumed,
                target: carbsTarget,
                percent: carbsPercent,
                color: DesignSystem.Colors.carbs,
                icon: "leaf.fill"
            )

            // Protein (Pink)
            macroRow(
                label: "Protein",
                consumed: proteinConsumed,
                target: proteinTarget,
                percent: proteinPercent,
                color: DesignSystem.Colors.protein,
                icon: "fish.fill"
            )

            // Fat (Blue)
            macroRow(
                label: "Fat",
                consumed: fatConsumed,
                target: fatTarget,
                percent: fatPercent,
                color: DesignSystem.Colors.fat,
                icon: "drop.fill"
            )
        }
    }

    private func macroRow(
        label: String,
        consumed: Int,
        target: Int,
        percent: Double,
        color: Color,
        icon: String
    ) -> some View {
        HStack(spacing: 8) {
            // Label with icon
            HStack(spacing: 4) {
                Image(systemName: icon)
                    .font(.system(size: 10))
                    .foregroundColor(color)

                Text(label)
                    .font(.system(size: 12, weight: .medium))
                    .foregroundColor(DesignSystem.Colors.gray60)
            }
            .frame(width: 65, alignment: .leading)

            // Value
            Text("\(consumed)g")
                .font(.system(size: 13, weight: .bold, design: .rounded))
                .foregroundColor(color)
                .frame(width: 35, alignment: .trailing)

            // Progress bar
            GeometryReader { geo in
                ZStack(alignment: .leading) {
                    // Background
                    Capsule()
                        .fill(color.opacity(0.15))

                    // Progress
                    Capsule()
                        .fill(color)
                        .frame(width: geo.size.width * (animateProgress ? percent : 0))
                }
            }
            .frame(height: 6)

            // Percentage
            Text("\(Int(percent * 100))%")
                .font(.system(size: 11, weight: .medium))
                .foregroundColor(DesignSystem.Colors.gray40)
                .frame(width: 32, alignment: .trailing)
        }
    }

    // MARK: - Calories Gauge

    private var caloriesGauge: some View {
        VStack(spacing: 6) {
            // Colorful gradient gauge
            GeometryReader { geo in
                ZStack(alignment: .leading) {
                    // Background with gradient
                    Capsule()
                        .fill(
                            LinearGradient(
                                colors: [
                                    DesignSystem.Colors.statusNormal.opacity(0.2),
                                    DesignSystem.Colors.statusFair.opacity(0.2),
                                    DesignSystem.Colors.statusBelow.opacity(0.2)
                                ],
                                startPoint: .leading,
                                endPoint: .trailing
                            )
                        )

                    // Progress with gradient
                    Capsule()
                        .fill(
                            LinearGradient(
                                colors: [
                                    DesignSystem.Colors.statusNormal,
                                    caloriesPercent > 0.7 ? DesignSystem.Colors.statusFair : DesignSystem.Colors.statusNormal
                                ],
                                startPoint: .leading,
                                endPoint: .trailing
                            )
                        )
                        .frame(width: geo.size.width * (animateProgress ? caloriesPercent : 0))

                    // Marker dot
                    Circle()
                        .fill(Color.white)
                        .frame(width: 12, height: 12)
                        .shadow(color: Color.black.opacity(0.2), radius: 2, x: 0, y: 1)
                        .offset(x: geo.size.width * (animateProgress ? caloriesPercent : 0) - 6)
                }
            }
            .frame(height: 10)

            // Labels
            HStack {
                Text("\(caloriesConsumed)")
                    .font(.system(size: 14, weight: .bold, design: .rounded))
                    .foregroundColor(DesignSystem.Colors.gray80)
                +
                Text(" / \(caloriesTarget) kcal")
                    .font(.system(size: 12, weight: .medium))
                    .foregroundColor(DesignSystem.Colors.gray40)

                Spacer()
            }
        }
    }

    // MARK: - Status Row

    private var statusRow: some View {
        HStack(spacing: 6) {
            Image(systemName: overallStatusColor == DesignSystem.Colors.statusNormal ? "checkmark.circle.fill" : "exclamationmark.circle.fill")
                .font(.system(size: 14))
                .foregroundColor(overallStatusColor)

            Text(overallStatus)
                .font(.system(size: 13, weight: .medium))
                .foregroundColor(overallStatusColor)

            Spacer()
        }
    }

    // MARK: - Card Background

    private var cardBackground: some View {
        RoundedRectangle(cornerRadius: 16)
            .fill(colorScheme == .dark
                ? Color(red: 0.11, green: 0.11, blue: 0.12)
                : Color.white)
            .shadow(
                color: Color.black.opacity(0.04),
                radius: 8,
                x: 0,
                y: 2
            )
    }
}

// MARK: - Preview

#Preview("Nutrition Card - Light") {
    ScrollView {
        VStack(spacing: 20) {
            NutritionBevelCard()
                .padding(.horizontal, 16)
        }
        .padding(.vertical, 20)
    }
    .frame(maxWidth: .infinity, maxHeight: .infinity)
    .background(Color(red: 0.965, green: 0.965, blue: 0.973))
}

#Preview("Nutrition Card - Dark") {
    ScrollView {
        VStack(spacing: 20) {
            NutritionBevelCard()
                .padding(.horizontal, 16)
        }
        .padding(.vertical, 20)
    }
    .frame(maxWidth: .infinity, maxHeight: .infinity)
    .background(Color(red: 0.06, green: 0.06, blue: 0.08))
    .preferredColorScheme(.dark)
}
