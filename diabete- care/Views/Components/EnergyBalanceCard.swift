//
//  EnergyBalanceCard.swift
//  diabete- care
//
//  Energy Balance Card - Clear Labels for Diabetes Users
//
//  What this card shows:
//  - Calories Eaten (consumed from food)
//  - Calories Burned (from activity/exercise)
//  - Net Calories = Eaten - Burned
//  - Visual balance bar showing deficit/surplus
//  - Carbs tracker for blood sugar management
//

import SwiftUI

// MARK: - Energy Balance Card

struct EnergyBalanceCard: View {
    @Environment(\.colorScheme) var colorScheme

    // Data inputs
    let netEnergy: Int           // Eaten - Burned (can be negative)
    let burned: Int              // Calories burned through activity
    let consumed: Int            // Calories consumed from food
    let carbsConsumed: Int       // Carbs in grams (diabetes-specific)
    let carbsTarget: Int         // Daily carb target

    // Animation states
    @State private var animateBar: Bool = false
    @State private var animateValues: Bool = false

    // Range for the balance bar
    private let minRange: Int = -500
    private let maxRange: Int = 500

    // Computed properties
    private var balanceStatus: BalanceStatus {
        if netEnergy < -200 {
            return .deficit
        } else if netEnergy > 200 {
            return .surplus
        }
        return .balanced
    }

    private var carbsPercentage: Double {
        guard carbsTarget > 0 else { return 0 }
        return min(Double(carbsConsumed) / Double(carbsTarget), 1.5)
    }

    // MARK: - Body

    var body: some View {
        VStack(spacing: 14) {
            // Card Title
            cardHeader

            // Eaten vs Burned row with clear labels
            calorieBreakdownRow

            // Balance bar with clear explanation
            balanceSection

            // Carbs tracker (important for diabetes)
            carbsProgressRow
        }
        .padding(16)
        .background(cardBackground)
        .onAppear {
            withAnimation(.spring(response: 0.8, dampingFraction: 0.7)) {
                animateBar = true
            }
            withAnimation(.easeOut(duration: 0.6)) {
                animateValues = true
            }
        }
    }

    // MARK: - Card Header

    private var cardHeader: some View {
        HStack {
            Text("Today's Energy")
                .font(.system(size: 18, weight: .bold))
                .foregroundColor(DesignSystem.Colors.gray80)

            Spacer()

            // Status indicator
            HStack(spacing: 4) {
                Circle()
                    .fill(balanceStatus.color)
                    .frame(width: 8, height: 8)

                Text(balanceStatus.label)
                    .font(.system(size: 12, weight: .medium))
                    .foregroundColor(balanceStatus.color)
            }
        }
    }

    // MARK: - Calorie Breakdown Row (Clear Labels)

    private var calorieBreakdownRow: some View {
        HStack(spacing: 0) {
            // Eaten (Consumed)
            VStack(spacing: 4) {
                HStack(spacing: 6) {
                    Image(systemName: "fork.knife")
                        .font(.system(size: 14))
                        .foregroundColor(DesignSystem.Colors.statusFair)

                    Text("\(consumed)")
                        .font(.system(size: 24, weight: .bold, design: .rounded))
                        .foregroundColor(DesignSystem.Colors.gray80)
                }

                Text("Eaten")
                    .font(.system(size: 12, weight: .medium))
                    .foregroundColor(DesignSystem.Colors.gray60)
            }
            .frame(maxWidth: .infinity)
            .opacity(animateValues ? 1 : 0)

            // Minus sign
            Text("−")
                .font(.system(size: 20, weight: .medium))
                .foregroundColor(DesignSystem.Colors.gray40)
                .padding(.horizontal, 8)

            // Burned
            VStack(spacing: 4) {
                HStack(spacing: 6) {
                    Image(systemName: "flame.fill")
                        .font(.system(size: 14))
                        .foregroundColor(DesignSystem.Colors.destructive)

                    Text("\(burned)")
                        .font(.system(size: 24, weight: .bold, design: .rounded))
                        .foregroundColor(DesignSystem.Colors.gray80)
                }

                Text("Burned")
                    .font(.system(size: 12, weight: .medium))
                    .foregroundColor(DesignSystem.Colors.gray60)
            }
            .frame(maxWidth: .infinity)
            .opacity(animateValues ? 1 : 0)

            // Equals sign
            Text("=")
                .font(.system(size: 20, weight: .medium))
                .foregroundColor(DesignSystem.Colors.gray40)
                .padding(.horizontal, 8)

            // Net Result
            VStack(spacing: 4) {
                Text(netEnergy >= 0 ? "+\(netEnergy)" : "\(netEnergy)")
                    .font(.system(size: 24, weight: .bold, design: .rounded))
                    .foregroundColor(balanceStatus.color)

                Text("Net")
                    .font(.system(size: 12, weight: .medium))
                    .foregroundColor(DesignSystem.Colors.gray60)
            }
            .frame(maxWidth: .infinity)
            .opacity(animateValues ? 1 : 0)
        }
        .padding(.vertical, 8)
        .background(
            RoundedRectangle(cornerRadius: 12)
                .fill(colorScheme == .dark
                    ? Color.white.opacity(0.04)
                    : DesignSystem.Colors.gray5)
        )
    }

    // MARK: - Balance Section

    private var balanceSection: some View {
        VStack(spacing: 8) {
            // Balance bar
            EnergyGradientBar(
                value: netEnergy,
                range: minRange...maxRange,
                animated: animateBar
            )

            // Explanation text
            HStack {
                Text("Deficit")
                    .font(.system(size: 10, weight: .medium))
                    .foregroundColor(DesignSystem.Colors.statusNormal)

                Spacer()

                Text("Balanced")
                    .font(.system(size: 10, weight: .medium))
                    .foregroundColor(DesignSystem.Colors.gray60)

                Spacer()

                Text("Surplus")
                    .font(.system(size: 10, weight: .medium))
                    .foregroundColor(DesignSystem.Colors.statusFair)
            }
            .padding(.horizontal, 4)
        }
    }

    // MARK: - Carbs Progress Row (Diabetes-specific)

    private var carbsProgressRow: some View {
        VStack(spacing: 8) {
            // Divider
            Rectangle()
                .fill(DesignSystem.Colors.gray20)
                .frame(height: 1)

            HStack {
                // Carbs icon and label
                HStack(spacing: 6) {
                    Image(systemName: "leaf.circle.fill")
                        .font(.system(size: 16))
                        .foregroundColor(carbsStatusColor)

                    VStack(alignment: .leading, spacing: 0) {
                        Text("Carbs Today")
                            .font(.system(size: 13, weight: .semibold))
                            .foregroundColor(DesignSystem.Colors.gray80)

                        Text(carbsStatusText)
                            .font(.system(size: 10, weight: .medium))
                            .foregroundColor(carbsStatusColor)
                    }
                }

                Spacer()

                // Progress bar
                CarbsProgressBar(
                    progress: animateBar ? carbsPercentage : 0,
                    color: carbsStatusColor
                )
                .frame(width: 60, height: 6)

                // Value
                HStack(spacing: 2) {
                    Text("\(carbsConsumed)")
                        .font(.system(size: 16, weight: .bold, design: .rounded))
                        .foregroundColor(carbsStatusColor)
                    Text("/")
                        .font(.system(size: 12))
                        .foregroundColor(DesignSystem.Colors.gray40)
                    Text("\(carbsTarget)g")
                        .font(.system(size: 12, weight: .medium))
                        .foregroundColor(DesignSystem.Colors.gray60)
                }
            }
        }
    }

    // MARK: - Carbs Status

    private var carbsStatusColor: Color {
        if carbsPercentage > 1.0 {
            return DesignSystem.Colors.statusBelow // Over target - red
        } else if carbsPercentage > 0.75 {
            return DesignSystem.Colors.statusFair // Approaching - orange
        }
        return DesignSystem.Colors.statusNormal // On track - green
    }

    private var carbsStatusText: String {
        if carbsPercentage > 1.0 {
            return "Over limit"
        } else if carbsPercentage > 0.75 {
            return "Approaching limit"
        }
        return "On track"
    }

    // MARK: - Card Background

    private var cardBackground: some View {
        RoundedRectangle(cornerRadius: 16)
            .fill(colorScheme == .dark
                ? Color(red: 0.11, green: 0.11, blue: 0.12)
                : Color.white)
            .overlay(
                RoundedRectangle(cornerRadius: 16)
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

// MARK: - Balance Status

enum BalanceStatus {
    case deficit    // Burning more than eating (weight loss)
    case balanced   // Near zero balance (maintenance)
    case surplus    // Eating more than burning (weight gain)

    var color: Color {
        switch self {
        case .deficit:
            return DesignSystem.Colors.statusNormal // Green - good for weight loss
        case .balanced:
            return DesignSystem.Colors.teal // Teal - maintenance
        case .surplus:
            return DesignSystem.Colors.statusFair // Orange - weight gain
        }
    }

    var label: String {
        switch self {
        case .deficit:
            return "Deficit"
        case .balanced:
            return "Balanced"
        case .surplus:
            return "Surplus"
        }
    }
}

// MARK: - Energy Gradient Bar (Canvas API)

struct EnergyGradientBar: View {
    let value: Int
    let range: ClosedRange<Int>
    let animated: Bool

    @State private var markerPosition: CGFloat = 0.5

    private var normalizedValue: CGFloat {
        let clampedValue = max(range.lowerBound, min(range.upperBound, value))
        return CGFloat(clampedValue - range.lowerBound) / CGFloat(range.upperBound - range.lowerBound)
    }

    var body: some View {
        VStack(spacing: 4) {
            // Gradient bar with marker
            GeometryReader { geo in
                ZStack(alignment: .leading) {
                    // Gradient bar - Green (deficit/good) → Yellow → Orange (surplus)
                    Canvas { context, size in
                        let rect = CGRect(origin: .zero, size: size)
                        let path = Path(roundedRect: rect, cornerRadius: size.height / 2)

                        // Gradient: Green (deficit) → Yellow (balanced) → Orange (surplus)
                        let gradient = Gradient(stops: [
                            .init(color: Color(red: 0.20, green: 0.78, blue: 0.45), location: 0.0),    // Green - deficit
                            .init(color: Color(red: 0.45, green: 0.82, blue: 0.45), location: 0.25),  // Light green
                            .init(color: Color(red: 0.95, green: 0.85, blue: 0.35), location: 0.5),   // Yellow - balanced
                            .init(color: Color(red: 1.0, green: 0.65, blue: 0.30), location: 0.75),   // Orange
                            .init(color: Color(red: 1.0, green: 0.50, blue: 0.25), location: 1.0)     // Dark orange - surplus
                        ])

                        context.fill(
                            path,
                            with: .linearGradient(
                                gradient,
                                startPoint: .zero,
                                endPoint: CGPoint(x: size.width, y: 0)
                            )
                        )

                        // Subtle highlight
                        let highlightRect = CGRect(x: 0, y: 0, width: size.width, height: size.height * 0.4)
                        let highlightPath = Path(roundedRect: highlightRect, cornerRadius: size.height / 2)
                        context.fill(
                            highlightPath,
                            with: .color(Color.white.opacity(0.2))
                        )

                        // Center line indicator (balanced point)
                        let centerX = size.width / 2
                        var centerLine = Path()
                        centerLine.move(to: CGPoint(x: centerX, y: 0))
                        centerLine.addLine(to: CGPoint(x: centerX, y: size.height))
                        context.stroke(
                            centerLine,
                            with: .color(Color.white.opacity(0.6)),
                            lineWidth: 2
                        )
                    }
                    .frame(height: 12)
                    .clipShape(Capsule())

                    // Animated marker
                    Circle()
                        .fill(Color.white)
                        .frame(width: 20, height: 20)
                        .shadow(color: Color.black.opacity(0.25), radius: 3, x: 0, y: 1)
                        .overlay(
                            Circle()
                                .fill(markerColor)
                                .frame(width: 10, height: 10)
                        )
                        .offset(x: markerOffset(in: geo.size.width) - 10)
                }
                .frame(height: 20)
            }
            .frame(height: 20)

            // Scale labels
            HStack {
                Text("-500")
                    .font(.system(size: 10, weight: .medium))
                    .foregroundColor(DesignSystem.Colors.gray40)

                Spacer()

                Text("0")
                    .font(.system(size: 11, weight: .semibold))
                    .foregroundColor(DesignSystem.Colors.gray60)

                Spacer()

                Text("+500")
                    .font(.system(size: 10, weight: .medium))
                    .foregroundColor(DesignSystem.Colors.gray40)
            }
        }
        .onAppear {
            if animated {
                withAnimation(.spring(response: 0.8, dampingFraction: 0.65)) {
                    markerPosition = normalizedValue
                }
            } else {
                markerPosition = normalizedValue
            }
        }
        .onChange(of: animated) { _, newValue in
            if newValue {
                withAnimation(.spring(response: 0.8, dampingFraction: 0.65)) {
                    markerPosition = normalizedValue
                }
            }
        }
    }

    private func markerOffset(in width: CGFloat) -> CGFloat {
        markerPosition * (width - 20) + 10
    }

    private var markerColor: Color {
        if value < -100 {
            return DesignSystem.Colors.statusNormal // Green - deficit
        } else if value > 100 {
            return DesignSystem.Colors.statusFair // Orange - surplus
        }
        return DesignSystem.Colors.teal // Teal - balanced
    }
}

// MARK: - Carbs Progress Bar

struct CarbsProgressBar: View {
    let progress: Double
    let color: Color

    var body: some View {
        GeometryReader { geo in
            ZStack(alignment: .leading) {
                // Background track
                Capsule()
                    .fill(color.opacity(0.15))

                // Progress fill
                Capsule()
                    .fill(color)
                    .frame(width: geo.size.width * min(progress, 1.0))

                // Overflow indicator (if over 100%)
                if progress > 1.0 {
                    Capsule()
                        .fill(
                            LinearGradient(
                                colors: [color, DesignSystem.Colors.statusBelow],
                                startPoint: .leading,
                                endPoint: .trailing
                            )
                        )
                }
            }
        }
    }
}

// MARK: - Convenience Initializer for Demo

extension EnergyBalanceCard {
    /// Demo initializer with sample data
    init() {
        self.init(
            netEnergy: 260,
            burned: 73,
            consumed: 333,
            carbsConsumed: 45,
            carbsTarget: 60
        )
    }
}

// MARK: - Preview

#Preview("Energy Balance Card") {
    ScrollView {
        VStack(spacing: 20) {
            // Surplus state
            EnergyBalanceCard(
                netEnergy: 260,
                burned: 73,
                consumed: 333,
                carbsConsumed: 45,
                carbsTarget: 60
            )

            // Deficit state
            EnergyBalanceCard(
                netEnergy: -180,
                burned: 450,
                consumed: 270,
                carbsConsumed: 35,
                carbsTarget: 60
            )

            // Balanced state
            EnergyBalanceCard(
                netEnergy: 50,
                burned: 280,
                consumed: 330,
                carbsConsumed: 55,
                carbsTarget: 60
            )

            // Over carbs target
            EnergyBalanceCard(
                netEnergy: 320,
                burned: 180,
                consumed: 500,
                carbsConsumed: 75,
                carbsTarget: 60
            )
        }
        .padding(.horizontal, 16)
        .padding(.vertical, 20)
    }
    .background(Color(red: 0.965, green: 0.965, blue: 0.973))
}

#Preview("Dark Mode") {
    ScrollView {
        VStack(spacing: 20) {
            EnergyBalanceCard(
                netEnergy: 260,
                burned: 73,
                consumed: 333,
                carbsConsumed: 45,
                carbsTarget: 60
            )

            EnergyBalanceCard(
                netEnergy: -180,
                burned: 450,
                consumed: 270,
                carbsConsumed: 35,
                carbsTarget: 60
            )
        }
        .padding(.horizontal, 16)
        .padding(.vertical, 20)
    }
    .background(Color(red: 0.06, green: 0.06, blue: 0.08))
    .preferredColorScheme(.dark)
}
