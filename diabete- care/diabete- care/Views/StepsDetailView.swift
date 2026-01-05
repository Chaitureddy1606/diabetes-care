//
//  StepsDetailView.swift
//  diabete- care
//
//  Steps detail screen matching exact Figma design
//

import SwiftUI

struct StepsDetailView: View {
    @State private var selectedRange: RangeOption = .allTime
    
    // Historical bar chart data (days 12-23)
    private let barChartData: [BarData] = [
        .init(day: 12, value: 0.38), // Height relative to max
        .init(day: 13, value: 0.48),
        .init(day: 14, value: 0.63),
        .init(day: 15, value: 0.40),
        .init(day: 16, value: 0.27),
        .init(day: 17, value: 0.42),
        .init(day: 18, value: 0.51),
        .init(day: 19, value: 0.66), // Highest bar
        .init(day: 20, value: 0.34),
        .init(day: 21, value: 0.10),
        .init(day: 22, value: 0.34),
        .init(day: 23, value: 0.60)
    ]
    
    // Steps History
    private let historyItems: [StepsHistoryItem] = [
        .init(steps: "1,1258", time: "10:25 AM"),
        .init(steps: "77", time: "11:23 AM"),
        .init(steps: "128", time: "12:11 PM")
    ]
    
    // Connected Devices
    private let connectedDevices: [ConnectedDevice] = [
        .init(name: "Garmin Watch", icon: "applewatch"),
        .init(name: "Apple Watch X", icon: "applewatch")
    ]
    
    // Recommendations
    private let recommendations: [Recommendation] = [
        .init(
            category: "Steps",
            title: "Morning Jog",
            description: "Increase your daily water intake by drinking one extra glass of water daily.",
            task: "Do 1,000 steps",
            scoreIncrease: "2 Score Increase",
            icon: "sun.max.fill"
        ),
        .init(
            category: "Steps",
            title: "Evening Sprint",
            description: "Increase your daily water intake by drinking one extra glass of water daily.",
            task: "Do 1,000 steps",
            scoreIncrease: "2 Score Increase",
            icon: "moon.fill"
        )
    ]
    
    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 32) {
                header
                rangeSelector
                historicalBarChart
                logStepButton
                stepsInsightsCard
                stepsHistoryCard
                goalCard
                connectedDeviceCard
                recommendationsCard
            }
            .padding(.horizontal, 16)
            .padding(.bottom, 32)
        }
        .background(DesignSystem.Colors.appBackground)
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            ToolbarItem(placement: .navigationBarLeading) {
                Image(systemName: "chevron.left")
                    .font(.system(size: 17, weight: .semibold))
                    .foregroundColor(DesignSystem.Colors.primary)
            }
            ToolbarItem(placement: .principal) {
                Text("Steps")
                    .font(.system(size: 17, weight: .semibold))
                    .foregroundColor(DesignSystem.Colors.gray80)
            }
            ToolbarItem(placement: .navigationBarTrailing) {
                Image(systemName: "ellipsis")
                    .rotationEffect(.degrees(90))
                    .font(.system(size: 17, weight: .semibold))
                    .foregroundColor(DesignSystem.Colors.primary)
            }
        }
    }
}

// MARK: - Sections

private extension StepsDetailView {
    var header: some View {
        VStack(spacing: 24) {
            // Shoe Icon
            Image(systemName: "figure.walk")
                .font(.system(size: 48))
                .foregroundColor(DesignSystem.Colors.brandPrimary) // Brand/50 #14B8A6
            
            VStack(spacing: 12) {
                // Steps Count
                Text("1,258 steps")
                    .font(.system(size: 30, weight: .bold))
                    .foregroundColor(DesignSystem.Colors.gray80) // Gray/80
                
                // Intensity
                Text("Moderate Intensity")
                    .font(.system(size: 18, weight: .medium))
                    .foregroundColor(DesignSystem.Colors.gray80) // Gray/80
                
                // Date and Time
                HStack(spacing: 12) {
                    HStack(spacing: 4) {
                        Image(systemName: "calendar")
                            .font(.system(size: 20))
                            .foregroundColor(DesignSystem.Colors.gray60) // Gray/60
                        Text("Friday, Jun 23, 2028")
                            .font(.system(size: 14))
                            .foregroundColor(DesignSystem.Colors.gray60) // Gray/60
                    }
                    
                    Circle()
                        .fill(DesignSystem.Colors.gray30) // Gray/30
                        .frame(width: 6, height: 6)
                    
                    HStack(spacing: 4) {
                        Image(systemName: "clock")
                            .font(.system(size: 20))
                            .foregroundColor(DesignSystem.Colors.gray60) // Gray/60
                        Text("00:01 AM")
                            .font(.system(size: 14))
                            .foregroundColor(DesignSystem.Colors.gray60) // Gray/60
                    }
                }
            }
            
            // Motivational Message
            Text("Take 1,225 more steps today!")
                .font(.system(size: 16))
                .foregroundColor(DesignSystem.Colors.gray60) // Gray/60
                .multilineTextAlignment(.center)
                .padding(.horizontal, 16)
        }
        .padding(.top, 8)
        .frame(maxWidth: .infinity)
    }
    
    var rangeSelector: some View {
        HStack(spacing: 8) {
            ForEach(RangeOption.allCases, id: \.self) { option in
                Button {
                    selectedRange = option
                } label: {
                    Text(option.title)
                        .font(.system(size: 15, weight: .semibold))
                        .foregroundColor(option == selectedRange ? DesignSystem.Colors.brandPrimary : DesignSystem.Colors.gray60)
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 8)
                        .background(
                            RoundedRectangle(cornerRadius: 12)
                                .fill(option == selectedRange ? DesignSystem.Colors.cardBackgroundSecondary : Color.clear)
                        )
                        .overlay(
                            RoundedRectangle(cornerRadius: 12)
                                .stroke(option == selectedRange ? DesignSystem.Colors.cardBorder : Color.clear, lineWidth: 1)
                        )
                }
            }
        }
        .padding(6)
        .background(DesignSystem.Colors.gray20)
        .clipShape(RoundedRectangle(cornerRadius: 16))
    }
    
    var historicalBarChart: some View {
        VStack(alignment: .leading, spacing: 12) {
            // Chart area with bars
            GeometryReader { geometry in
                ZStack(alignment: .bottom) {
                    // Background grid lines
                    VStack(spacing: 0) {
                        ForEach(0..<6) { _ in
                            Rectangle()
                                .fill(DesignSystem.Colors.gray20) // Gray/20
                                .frame(height: 1)
                            Spacer()
                        }
                    }
                    .frame(height: geometry.size.height - 20)
                    
                    // Bars
                    HStack(alignment: .bottom, spacing: 11) {
                        ForEach(barChartData) { data in
                            RoundedRectangle(cornerRadius: 4)
                                .fill(barColor(for: data.value))
                                .frame(width: 16, height: (geometry.size.height - 20) * data.value)
                        }
                    }
                    .padding(.bottom, 10)
                }
            }
            .frame(height: 212)
            
            // X-axis labels (days 12-23)
            HStack {
                ForEach(12...23, id: \.self) { day in
                    Text("\(day)")
                        .font(.system(size: 12))
                        .foregroundColor(DesignSystem.Colors.gray40) // Gray/40
                    if day < 23 {
                        Spacer()
                    }
                }
            }
        }
        .padding(.vertical, 8)
    }
    
    var logStepButton: some View {
        Button(action: {}) {
            HStack(spacing: 10) {
                Image(systemName: "plus")
                    .font(.system(size: 16.67, weight: .semibold))
                Text("Log Step")
                    .font(.system(size: 16, weight: .semibold))
            }
            .foregroundColor(.white)
            .frame(maxWidth: .infinity)
            .padding(.vertical, 12)
            .background(DesignSystem.Colors.brandPrimary) // Brand/50
            .cornerRadius(16)
        }
    }
    
    var stepsInsightsCard: some View {
        VStack(alignment: .leading, spacing: 12) {
            // Section Header
            HStack {
                Text("Steps Insights")
                    .font(.system(size: 16, weight: .bold))
                    .foregroundColor(DesignSystem.Colors.gray80) // Gray/80
                Spacer()
                Button(action: {}) {
                    Text("See All")
                        .font(.system(size: 14, weight: .medium))
                        .foregroundColor(DesignSystem.Colors.brandPrimary) // Brand/50
                }
                .buttonStyle(.plain)
            }
            
            // Insights Card
            VStack(alignment: .leading, spacing: 16) {
                // Today and Average
                HStack(spacing: 16) {
                    VStack(alignment: .leading, spacing: 8) {
                        HStack(spacing: 6) {
                            Circle()
                                .fill(DesignSystem.Colors.brandPrimary) // Brand/50
                                .frame(width: 10, height: 10)
                            Text("Today")
                                .font(.system(size: 14, weight: .medium))
                                .foregroundColor(DesignSystem.Colors.gray80) // Gray/80
                        }
                        HStack(alignment: .firstTextBaseline, spacing: 4) {
                            Text("5,158")
                                .font(.system(size: 30, weight: .bold))
                                .foregroundColor(DesignSystem.Colors.gray80) // Gray/80
                            Text("steps")
                                .font(.system(size: 18))
                                .foregroundColor(DesignSystem.Colors.gray60) // Gray/60
                        }
                    }
                    
                    Spacer()
                    
                    VStack(alignment: .leading, spacing: 8) {
                        HStack(spacing: 6) {
                            Circle()
                                .fill(DesignSystem.Colors.gray40) // Gray/40
                                .frame(width: 10, height: 10)
                            Text("Average")
                                .font(.system(size: 14, weight: .medium))
                                .foregroundColor(DesignSystem.Colors.gray80) // Gray/80
                        }
                        HStack(alignment: .firstTextBaseline, spacing: 4) {
                            Text("12")
                                .font(.system(size: 30, weight: .bold))
                                .foregroundColor(DesignSystem.Colors.gray80) // Gray/80
                            Text("steps")
                                .font(.system(size: 18))
                                .foregroundColor(DesignSystem.Colors.gray60) // Gray/60
                        }
                    }
                }
                
                // Line Chart
                VStack(spacing: 4) {
                    GeometryReader { geometry in
                        ZStack {
                            // Background
                            DesignSystem.Colors.gray5 // Gray/5
                            
                            // Chart lines
                            Path { path in
                                let width = geometry.size.width
                                let height = geometry.size.height
                                
                                // Today line (teal) - starts from left, goes up
                                path.move(to: CGPoint(x: 9, y: height - 17))
                                path.addLine(to: CGPoint(x: width * 0.7, y: height - 107))
                                
                                // Average line (gray) - horizontal at bottom
                                path.move(to: CGPoint(x: width * 0.75, y: height - 139))
                                path.addLine(to: CGPoint(x: width - 9, y: height - 139))
                            }
                            .stroke(DesignSystem.Colors.brandPrimary, lineWidth: 2)
                            
                            // Average line (separate path for different color)
                            Path { path in
                                let width = geometry.size.width
                                let height = geometry.size.height
                                path.move(to: CGPoint(x: width * 0.75, y: height - 139))
                                path.addLine(to: CGPoint(x: width - 9, y: height - 139))
                            }
                            .stroke(DesignSystem.Colors.gray40, lineWidth: 2)
                            
                            // Data point dots
                            // Today point
                            Circle()
                                .fill(DesignSystem.Colors.brandPrimary)
                                .frame(width: 10, height: 10)
                                .overlay(
                                    Circle()
                                        .stroke(Color.white, lineWidth: 2)
                                )
                                .position(x: geometry.size.width * 0.7, y: geometry.size.height - 107)
                            
                            // Average point
                            Circle()
                                .fill(DesignSystem.Colors.gray40)
                                .frame(width: 10, height: 10)
                                .overlay(
                                    Circle()
                                        .stroke(Color.white, lineWidth: 2)
                                )
                                .position(x: geometry.size.width * 0.75, y: geometry.size.height - 139)
                        }
                    }
                    .frame(height: 144)
                    
                    // X-axis labels
                    HStack {
                        Text("12 AM")
                            .font(.system(size: 12, weight: .semibold))
                            .foregroundColor(DesignSystem.Colors.gray40) // Gray/40
                        Spacer()
                        Text("3 PM")
                            .font(.system(size: 12, weight: .semibold))
                            .foregroundColor(DesignSystem.Colors.gray40) // Gray/40
                        Spacer()
                        Text("12 AM")
                            .font(.system(size: 12, weight: .semibold))
                            .foregroundColor(DesignSystem.Colors.gray40) // Gray/40
                    }
                }
                
                // Insight Text
                Text("You're taking more steps than you usually do.")
                    .font(.system(size: 14))
                    .foregroundColor(DesignSystem.Colors.gray60) // Gray/60
            }
            .padding()
            .background(
                RoundedRectangle(cornerRadius: 24)
                    .fill(DesignSystem.Colors.gray5) // Gray/5
            )
            .overlay(
                RoundedRectangle(cornerRadius: 24)
                    .stroke(DesignSystem.Colors.gray20, lineWidth: 1) // Gray/20
            )
        }
    }
    
    var stepsHistoryCard: some View {
        VStack(alignment: .leading, spacing: 12) {
            // Section Header
            HStack {
                Text("Steps History")
                    .font(.system(size: 16, weight: .bold))
                    .foregroundColor(DesignSystem.Colors.gray80) // Gray/80
                Spacer()
                Button(action: {}) {
                    Text("See All")
                        .font(.system(size: 14, weight: .medium))
                        .foregroundColor(DesignSystem.Colors.brandPrimary) // Brand/50
                }
                .buttonStyle(.plain)
            }
            
            // History List
            VStack(spacing: 7) {
                ForEach(historyItems) { item in
                    HStack(spacing: 12) {
                        // Shoe icon
                        Image(systemName: "figure.walk")
                            .font(.system(size: 24))
                            .foregroundColor(DesignSystem.Colors.brandPrimary) // Brand/50
                            .frame(width: 24, height: 24)
                        
                        // Steps count
                        Text(item.steps)
                            .font(.system(size: 16, weight: .bold))
                            .foregroundColor(DesignSystem.Colors.gray80) // Gray/80
                        
                        Spacer()
                        
                        // Time
                        Text(item.time)
                            .font(.system(size: 14))
                            .foregroundColor(DesignSystem.Colors.gray60) // Gray/60
                        
                        // Chevron
                        Image(systemName: "chevron.right")
                            .font(.system(size: 16.67))
                            .foregroundColor(DesignSystem.Colors.gray60) // Gray/60
                    }
                    .padding(16)
                    .background(
                        RoundedRectangle(cornerRadius: 20)
                            .fill(DesignSystem.Colors.gray5) // Gray/5
                    )
                    .overlay(
                        RoundedRectangle(cornerRadius: 20)
                            .stroke(DesignSystem.Colors.gray20, lineWidth: 1) // Gray/20
                    )
                }
            }
        }
    }
    
    var goalCard: some View {
        VStack(alignment: .leading, spacing: 13) {
            // Section Header
            Text("Goal")
                .font(.system(size: 16, weight: .bold))
                .foregroundColor(DesignSystem.Colors.gray80) // Gray/80
            
            VStack(spacing: 0) {
                // Top section with goal and sneaker image
                HStack(spacing: 12) {
                    VStack(alignment: .leading, spacing: 5) {
                        Text("1,500")
                            .font(.system(size: 24, weight: .bold))
                            .foregroundColor(DesignSystem.Colors.gray80) // Gray/80
                        Text("Total steps daily")
                            .font(.system(size: 16, weight: .medium))
                            .foregroundColor(DesignSystem.Colors.gray80) // Gray/80
                    }
                    
                    Spacer()
                    
                    // Sneaker image placeholder (using SF Symbol as fallback)
                    Image(systemName: "figure.walk")
                        .font(.system(size: 60))
                        .foregroundColor(DesignSystem.Colors.brandPrimary)
                        .frame(width: 96, height: 96)
                }
                .padding(16)
                .background(Color(light: Color(red: 0.94, green: 0.99, blue: 0.98), dark: Color(red: 0.03, green: 0.2, blue: 0.18))) // Brand/5
                .overlay(
                    Rectangle()
                        .frame(height: 1)
                        .foregroundColor(DesignSystem.Colors.gray20) // Gray/20
                    , alignment: .bottom
                )
                
                // Bottom section with progress
                VStack(alignment: .leading, spacing: 16) {
                    Text("You're on track! Keep taking steps daily to improve your health & overall score.")
                        .font(.system(size: 14))
                        .foregroundColor(DesignSystem.Colors.gray60) // Gray/60
                    
                    VStack(spacing: 8) {
                        // Progress Bar
                        GeometryReader { geometry in
                            ZStack(alignment: .leading) {
                                // Background
                                RoundedRectangle(cornerRadius: 4)
                                    .fill(DesignSystem.Colors.gray20) // Gray/20
                                    .frame(height: 8)
                                
                                // Progress fill (30%)
                                RoundedRectangle(cornerRadius: 4)
                                    .fill(DesignSystem.Colors.brandPrimary) // Brand/50
                                    .frame(width: geometry.size.width * 0.3, height: 8)
                            }
                        }
                        .frame(height: 8)
                        
                        // Progress labels
                        HStack {
                            Text("30%")
                                .font(.system(size: 14, weight: .medium))
                                .foregroundColor(DesignSystem.Colors.gray60) // Gray/60
                            Spacer()
                            Text("2,500 Total")
                                .font(.system(size: 14, weight: .medium))
                                .foregroundColor(DesignSystem.Colors.gray60) // Gray/60
                        }
                    }
                    
                    Divider()
                        .background(DesignSystem.Colors.gray20) // Gray/20
                    
                    // Edit Goal Button
                    Button(action: {}) {
                        HStack(spacing: 8) {
                            Image(systemName: "pencil")
                                .font(.system(size: 10.67))
                            Text("Edit Goal")
                                .font(.system(size: 14, weight: .semibold))
                        }
                        .foregroundColor(DesignSystem.Colors.brandPrimary) // Brand/50
                    }
                    .buttonStyle(.plain)
                }
                .padding(16)
            }
            .background(
                RoundedRectangle(cornerRadius: 24)
                    .fill(DesignSystem.Colors.gray5) // Gray/5
            )
            .overlay(
                RoundedRectangle(cornerRadius: 24)
                    .stroke(DesignSystem.Colors.gray20, lineWidth: 1) // Gray/20
            )
        }
    }
    
    var connectedDeviceCard: some View {
        VStack(alignment: .leading, spacing: 13) {
            // Section Header
            Text("Connected Device")
                .font(.system(size: 16, weight: .bold))
                .foregroundColor(DesignSystem.Colors.gray80) // Gray/80
            
            VStack(spacing: 16) {
                ForEach(connectedDevices) { device in
                    HStack(spacing: 16) {
                        // Device icon
                        Image(systemName: device.icon)
                            .font(.system(size: 40))
                            .foregroundColor(DesignSystem.Colors.gray80) // Gray/80
                            .frame(width: 40, height: 40)
                            .background(
                                Circle()
                                    .stroke(DesignSystem.Colors.cardBorder.opacity(0.3), lineWidth: 1)
                            )
                        
                        // Device name
                        Text(device.name)
                            .font(.system(size: 16, weight: .medium))
                            .foregroundColor(DesignSystem.Colors.gray80) // Gray/80
                        
                        Spacer()
                        
                        // Link icon
                        Image(systemName: "link")
                            .font(.system(size: 24))
                            .foregroundColor(DesignSystem.Colors.gray60) // Gray/60
                    }
                }
                
                Divider()
                    .background(DesignSystem.Colors.gray20) // Gray/20
                
                // Edit Goal Button
                Button(action: {}) {
                    HStack(spacing: 8) {
                        Image(systemName: "pencil")
                            .font(.system(size: 10.67))
                        Text("Edit Goal")
                            .font(.system(size: 14, weight: .semibold))
                    }
                    .foregroundColor(DesignSystem.Colors.brandPrimary) // Brand/50
                }
                .buttonStyle(.plain)
            }
            .padding(16)
            .background(
                RoundedRectangle(cornerRadius: 24)
                    .fill(DesignSystem.Colors.gray5) // Gray/5
            )
            .overlay(
                RoundedRectangle(cornerRadius: 24)
                    .stroke(DesignSystem.Colors.gray20, lineWidth: 1) // Gray/20
            )
        }
    }
    
    var recommendationsCard: some View {
        VStack(alignment: .leading, spacing: 12) {
            // Section Header
            HStack {
                Text("Recommendations")
                    .font(.system(size: 16, weight: .bold))
                    .foregroundColor(DesignSystem.Colors.gray80) // Gray/80
                Spacer()
                Button(action: {}) {
                    Text("See All")
                        .font(.system(size: 14, weight: .medium))
                        .foregroundColor(DesignSystem.Colors.brandPrimary) // Brand/50
                }
                .buttonStyle(.plain)
            }
            
            VStack(spacing: 16) {
                ForEach(recommendations) { rec in
                    HStack(spacing: 12) {
                        // Icon container
                        ZStack {
                            Circle()
                                .fill(Color(light: Color(red: 0.94, green: 0.99, blue: 0.98), dark: Color(red: 0.03, green: 0.2, blue: 0.18))) // Brand/5
                                .overlay(
                                    Circle()
                                        .stroke(Color(light: Color(red: 0.6, green: 0.96, blue: 0.89), dark: Color(red: 0.08, green: 0.4, blue: 0.36)), lineWidth: 1) // Brand/20
                                )
                            
                            Image(systemName: rec.icon)
                                .font(.system(size: 24))
                                .foregroundColor(DesignSystem.Colors.brandPrimary) // Brand/50
                        }
                        .frame(width: 48, height: 48)
                        
                        // Content
                        VStack(alignment: .leading, spacing: 8) {
                            Text(rec.category)
                                .font(.system(size: 12, weight: .semibold))
                                .foregroundColor(DesignSystem.Colors.brandPrimary) // Brand/50
                            
                            Text(rec.title)
                                .font(.system(size: 14, weight: .semibold))
                                .foregroundColor(DesignSystem.Colors.gray80) // Gray/80
                            
                            Text(rec.description)
                                .font(.system(size: 12))
                                .foregroundColor(DesignSystem.Colors.gray60) // Gray/60)
                                .lineLimit(2)
                            
                            // Task and score
                            VStack(alignment: .leading, spacing: 6) {
                                HStack(spacing: 6) {
                                    Image(systemName: "checkmark.circle.fill")
                                        .font(.system(size: 10.67))
                                        .foregroundColor(DesignSystem.Colors.success)
                                    Text(rec.task)
                                        .font(.system(size: 12, weight: .medium))
                                        .foregroundColor(DesignSystem.Colors.gray80) // Gray/80
                                }
                                
                                HStack(spacing: 6) {
                                    Image(systemName: "arrow.up")
                                        .font(.system(size: 10.67))
                                        .foregroundColor(DesignSystem.Colors.success)
                                    Text(rec.scoreIncrease)
                                        .font(.system(size: 12, weight: .medium))
                                        .foregroundColor(DesignSystem.Colors.gray80) // Gray/80
                                }
                            }
                        }
                        
                        Spacer()
                        
                        // Chevron
                        Image(systemName: "chevron.right")
                            .font(.system(size: 16.67))
                            .foregroundColor(DesignSystem.Colors.gray60) // Gray/60
                    }
                    .padding(16)
                    .background(
                        RoundedRectangle(cornerRadius: 24)
                            .fill(DesignSystem.Colors.gray5) // Gray/5
                    )
                    .overlay(
                        RoundedRectangle(cornerRadius: 24)
                            .stroke(DesignSystem.Colors.gray20, lineWidth: 1) // Gray/20
                    )
                    
                    if rec.id != recommendations.last?.id {
                        Divider()
                            .background(DesignSystem.Colors.gray20) // Gray/20
                    }
                }
            }
        }
    }
    
    // Helper function for bar colors (gradient from light to dark teal)
    func barColor(for value: Double) -> Color {
        if value >= 0.6 {
            return DesignSystem.Colors.brandPrimary // Brand/50 (darkest)
        } else if value >= 0.4 {
            return Color(light: Color(red: 0.18, green: 0.83, blue: 0.75), dark: Color(red: 0.25, green: 0.65, blue: 0.58)) // Brand/40
        } else if value >= 0.2 {
            return Color(light: Color(red: 0.37, green: 0.92, blue: 0.84), dark: Color(red: 0.15, green: 0.52, blue: 0.47)) // Brand/30
        } else {
            return Color(light: Color(red: 0.6, green: 0.96, blue: 0.89), dark: Color(red: 0.08, green: 0.4, blue: 0.36)) // Brand/20
        }
    }
}

// MARK: - Models

private extension StepsDetailView {
    enum RangeOption: CaseIterable {
        case day1, week1, month1, year1, allTime
        
        var title: String {
            switch self {
            case .day1: return "1d"
            case .week1: return "1w"
            case .month1: return "1m"
            case .year1: return "1y"
            case .allTime: return "All Time"
            }
        }
    }
    
    struct BarData: Identifiable {
        let id = UUID()
        let day: Int
        let value: Double // 0.0 to 1.0
    }
    
    struct StepsHistoryItem: Identifiable {
        let id = UUID()
        let steps: String
        let time: String
    }
    
    struct ConnectedDevice: Identifiable {
        let id = UUID()
        let name: String
        let icon: String
    }
    
    struct Recommendation: Identifiable {
        let id = UUID()
        let category: String
        let title: String
        let description: String
        let task: String
        let scoreIncrease: String
        let icon: String
    }
}

#Preview {
    NavigationStack {
        StepsDetailView()
    }
}
