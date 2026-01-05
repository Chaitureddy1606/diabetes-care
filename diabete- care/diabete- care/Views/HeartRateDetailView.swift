//
//  HeartRateDetailView.swift
//  diabete- care
//
//  Heart Rate detail screen (taps from Heart Rate card)
//

import SwiftUI
import Charts

struct HeartRateDetailView: View {
    @State private var selectedRange: RangeOption = .allTime
    
    private let chartSamples: [HeartRateSample] = [
        .init(label: "Mon", value: 145),
        .init(label: "Tue", value: 115),
        .init(label: "Wed", value: 150),
        .init(label: "Thu", value: 120),
        .init(label: "Fri", value: 130),
        .init(label: "Sat", value: 90),
        .init(label: "Sun", value: 135)
    ]
    
    private let highlightMetrics: [HighlightMetric] = [
        .init(title: "Peak", value: "158", unit: "bpm", caption: "Normal Range", symbol: "heart.fill", color: DesignSystem.Colors.success),
        .init(title: "Resting", value: "72", unit: "bpm", caption: "Lower than usual", symbol: "heart.fill", color: DesignSystem.Colors.destructive),
        .init(title: "HRV", value: "62", unit: "ms", caption: "Optimal", symbol: "hourglass", color: DesignSystem.Colors.success),
        .init(title: "Average", value: "58", unit: "bpm", caption: "Optimal", symbol: "chart.bar.fill", color: DesignSystem.Colors.success)
    ]
    
    private let historyItems: [HeartRateHistoryItem] = [
        .init(value: "128 bpm", subtitle: "Normal Range", time: "10:02AM"),
        .init(value: "100 bpm", subtitle: "Normal Range", time: "10:02AM"),
        .init(value: "96 bpm", subtitle: "Normal Range", time: "10:02AM")
    ]
    
    private let recommendations: [RecommendationItem] = [
        .init(
            title: "Log Heartrate Daily",
            description: "Increase your daily water intake by drinking one extra glass of water daily.",
            bullets: [
                .init(text: "Do 10 logs", symbol: "arrow.up", color: DesignSystem.Colors.success),
                .init(text: "2 Score Increase", symbol: "arrow.up", color: DesignSystem.Colors.success)
            ],
            leadingIcon: "heart.text.square"
        ),
        .init(
            title: "Reduce Oily Food Consumption",
            description: "Increase your daily water intake by drinking one extra glass of water daily.",
            bullets: [
                .init(text: "Eat Green Vegetables", symbol: "checkmark.circle", color: DesignSystem.Colors.success),
                .init(text: "2 Score Increase", symbol: "arrow.up", color: DesignSystem.Colors.success)
            ],
            leadingIcon: "leaf"
        )
    ]
    
    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 24) {
                header
                rangeSelector
                chartCard
                abnormalityCard
                logButton
                highlightsCard
                historyList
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
            }
            ToolbarItem(placement: .principal) {
                Text("Heart Rate")
                    .font(.system(size: 17, weight: .semibold))
            }
            ToolbarItem(placement: .navigationBarTrailing) {
                Image(systemName: "ellipsis")
                    .rotationEffect(.degrees(90))
                    .font(.system(size: 17, weight: .semibold))
            }
        }
    }
}

// MARK: - Sections

private extension HeartRateDetailView {
    var header: some View {
        VStack(spacing: 8) {
            HStack(alignment: .firstTextBaseline, spacing: 8) {
                Image(systemName: "heart.fill")
                    .foregroundColor(DesignSystem.Colors.destructive)
                Text("75.8")
                    .font(.system(size: 40, weight: .bold))
                    .foregroundColor(DesignSystem.Colors.gray80)
                Text("BPM")
                    .font(.system(size: 18, weight: .semibold))
                    .foregroundColor(DesignSystem.Colors.gray60)
                Spacer()
            }
            Text("Within a healthy resting rate.")
                .font(.system(size: 16, weight: .regular))
                .foregroundColor(DesignSystem.Colors.gray60)
                .frame(maxWidth: .infinity, alignment: .leading)
        }
        .padding(.top, 8)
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
    
    var chartCard: some View {
        VStack(alignment: .leading, spacing: 12) {
            Chart {
                ForEach(chartSamples) { item in
                    BarMark(
                        x: .value("Day", item.label),
                        y: .value("BPM", item.value)
                    )
                    .foregroundStyle(DesignSystem.Colors.destructive.opacity(0.35))
                    .cornerRadius(4)
                }
            }
            .frame(height: 220)
            .chartXAxis {
                AxisMarks(values: chartSamples.map { $0.label }) { value in
                    AxisValueLabel()
                }
            }
            .chartYAxis {
                AxisMarks(position: .leading, values: Array(stride(from: 75, through: 150, by: 25))) { value in
                    AxisValueLabel()
                }
            }
        }
        .padding(.vertical, 8)
        .padding(.horizontal, 4)
    }
    
    var abnormalityCard: some View {
        HStack(alignment: .top, spacing: 12) {
            Image(systemName: "exclamationmark.triangle.fill")
                .foregroundColor(DesignSystem.Colors.warning)
                .font(.system(size: 20, weight: .bold))
            
            VStack(alignment: .leading, spacing: 6) {
                Text("Abnormality detected")
                    .font(.system(size: 16, weight: .semibold))
                    .foregroundColor(DesignSystem.Colors.gray80)
                Text("We detected an abnormal heart rate on Jun 2, 2025")
                    .font(.system(size: 14))
                    .foregroundColor(DesignSystem.Colors.gray60)
                Button(action: {}) {
                    HStack(spacing: 6) {
                        Text("See Details")
                            .font(.system(size: 14, weight: .semibold))
                        Image(systemName: "arrow.right")
                            .font(.system(size: 13, weight: .semibold))
                    }
                    .foregroundColor(DesignSystem.Colors.success)
                }
                .buttonStyle(.plain)
            }
            Spacer()
        }
        .padding()
        .background(
            RoundedRectangle(cornerRadius: 16)
                .fill(Color(light: Color(red: 1.0, green: 0.99, blue: 0.95), dark: Color(red: 0.3, green: 0.25, blue: 0.1)))
        )
        .overlay(
            RoundedRectangle(cornerRadius: 16)
                .stroke(DesignSystem.Colors.warning, lineWidth: 1)
        )
    }
    
    var logButton: some View {
        Button(action: {}) {
            HStack {
                Spacer()
                Text("Log my heartrate")
                    .font(.system(size: 16, weight: .semibold))
                Image(systemName: "plus")
                    .font(.system(size: 16, weight: .bold))
                Spacer()
            }
            .padding(.vertical, 14)
            .foregroundColor(.white)
            .background(DesignSystem.Colors.brandPrimary)
            .cornerRadius(14)
        }
    }
    
    var highlightsCard: some View {
        VStack(alignment: .leading, spacing: 16) {
            sectionHeader(title: "Highlight & Insights")
            
            LazyVGrid(columns: [GridItem(.flexible()), GridItem(.flexible())], spacing: 16) {
                ForEach(highlightMetrics) { metric in
                    VStack(alignment: .leading, spacing: 6) {
                        HStack(spacing: 6) {
                            Image(systemName: metric.symbol)
                                .foregroundColor(metric.color)
                            Text(metric.title)
                                .font(.system(size: 14, weight: .semibold))
                                .foregroundColor(DesignSystem.Colors.gray60)
                        }
                        HStack(alignment: .firstTextBaseline, spacing: 4) {
                            Text(metric.value)
                                .font(.system(size: 24, weight: .bold))
                                .foregroundColor(DesignSystem.Colors.gray80)
                            Text(metric.unit)
                                .font(.system(size: 14, weight: .medium))
                                .foregroundColor(DesignSystem.Colors.gray60)
                        }
                        Text(metric.caption)
                            .font(.system(size: 13))
                            .foregroundColor(DesignSystem.Colors.gray60)
                    }
                    .frame(maxWidth: .infinity, alignment: .leading)
                }
            }
            .padding(.horizontal, 4)
            .padding(.bottom, 4)
        }
        .bevelCard()
    }
    
    var historyList: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack {
                Text("Heart Rate History")
                    .font(.system(size: 18, weight: .semibold))
                    .foregroundColor(DesignSystem.Colors.gray80)
                Spacer()
                NavigationLink {
                    HeartRateHistoryView(items: historyItems)
                } label: {
                    Text("See All")
                        .font(.system(size: 14, weight: .semibold))
                        .foregroundColor(DesignSystem.Colors.brandPrimary)
                }
            }
            
            VStack(spacing: 12) {
                ForEach(historyItems) { item in
                    HStack {
                        Image(systemName: "heart.fill")
                            .foregroundColor(DesignSystem.Colors.destructive)
                        VStack(alignment: .leading, spacing: 2) {
                            Text(item.value)
                                .font(.system(size: 16, weight: .semibold))
                                .foregroundColor(DesignSystem.Colors.gray80)
                            Text(item.subtitle)
                                .font(.system(size: 14))
                                .foregroundColor(DesignSystem.Colors.gray60)
                        }
                        Spacer()
                        Text(item.time)
                            .font(.system(size: 13))
                            .foregroundColor(DesignSystem.Colors.gray60)
                        Image(systemName: "chevron.right")
                            .foregroundColor(DesignSystem.Colors.gray40)
                    }
                    .bevelCard(cornerRadius: 14, padding: 16)
                }
            }
        }
    }
    
    var recommendationsCard: some View {
        VStack(alignment: .leading, spacing: 16) {
            sectionHeader(title: "Recommendations")
            
            VStack(spacing: 16) {
                ForEach(recommendations) { rec in
                    VStack(spacing: 12) {
                        HStack(alignment: .top, spacing: 12) {
                            Image(systemName: rec.leadingIcon)
                                .font(.system(size: 24, weight: .semibold))
                                .foregroundColor(DesignSystem.Colors.brandPrimary)
                            
                            VStack(alignment: .leading, spacing: 6) {
                                Text("Heart Rate")
                                    .font(.system(size: 12, weight: .semibold))
                                    .foregroundColor(DesignSystem.Colors.brandPrimary)
                                Text(rec.title)
                                    .font(.system(size: 16, weight: .semibold))
                                    .foregroundColor(DesignSystem.Colors.gray80)
                                Text(rec.description)
                                    .font(.system(size: 14))
                                    .foregroundColor(DesignSystem.Colors.gray60)
                                    .fixedSize(horizontal: false, vertical: true)
                            }
                            Spacer()
                            Image(systemName: "chevron.right")
                                .foregroundColor(DesignSystem.Colors.gray40)
                        }
                        
                        VStack(alignment: .leading, spacing: 8) {
                            ForEach(rec.bullets) { bullet in
                                HStack(spacing: 8) {
                                    Image(systemName: bullet.symbol)
                                        .foregroundColor(bullet.color)
                                    Text(bullet.text)
                                        .font(.system(size: 14))
                                        .foregroundColor(DesignSystem.Colors.gray60)
                                }
                            }
                        }
                    }
                    .bevelCard()
                }
            }
        }
        .bevelCard()
    }
    
    func sectionHeader(title: String) -> some View {
        HStack {
            Text(title)
                .font(.system(size: 17, weight: .semibold))
                .foregroundColor(DesignSystem.Colors.gray80)
            Spacer()
            Button(action: {}) {
                Text("See All")
                    .font(.system(size: 13, weight: .semibold))
                    .foregroundColor(DesignSystem.Colors.brandPrimary)
            }
            .buttonStyle(.plain)
        }
    }
}

// MARK: - Models

private extension HeartRateDetailView {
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
    
    struct HeartRateSample: Identifiable {
        let id = UUID()
        let label: String
        let value: Double
    }
    
    struct HighlightMetric: Identifiable {
        let id = UUID()
        let title: String
        let value: String
        let unit: String
        let caption: String
        let symbol: String
        let color: Color
    }
    
    struct RecommendationItem: Identifiable {
        let id = UUID()
        let title: String
        let description: String
        let bullets: [Bullet]
        let leadingIcon: String
        
        struct Bullet: Identifiable {
            let id = UUID()
            let text: String
            let symbol: String
            let color: Color
        }
    }
}

#Preview {
    NavigationStack {
        HeartRateDetailView()
    }
}

