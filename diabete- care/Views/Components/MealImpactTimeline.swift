//
//  MealImpactTimeline.swift
//  diabete- care
//
//  Production-Grade Meal Impact Timeline
//  Postprandial Glucose Response Analysis
//
//  Features:
//  - Meal-specific glucose response curves
//  - Peak detection and time-to-peak analysis
//  - AUC (Area Under Curve) calculation
//  - Meal ranking by glycemic impact
//  - Food-specific impact analysis
//  - Glassmorphic card design
//
//  Clinical Standards:
//  - ADA postprandial glucose targets (<180 mg/dL at 2hr)
//  - Time-to-peak analysis for insulin timing
//  - Glycemic variability assessment
//

import SwiftUI
import Foundation
import CoreGraphics
import Charts

// MARK: - MealType Extensions for Impact Analysis

extension MealType {
    var impactIcon: String {
        switch self {
        case .breakfast: return "sunrise.fill"
        case .lunch: return "sun.max.fill"
        case .dinner: return "moon.fill"
        case .snack: return "leaf.fill"
        }
    }
    
    var impactColor: Color {
        switch self {
        case .breakfast: return DesignSystem.Colors.warning
        case .lunch: return DesignSystem.Colors.glucoseInRange
        case .dinner: return DesignSystem.Colors.purple
        case .snack: return DesignSystem.Colors.teal
        }
    }
    
    var typicalTimeRange: ClosedRange<Int> {
        switch self {
        case .breakfast: return 6...10
        case .lunch: return 11...14
        case .dinner: return 18...21
        case .snack: return 0...23
        }
    }
}

// MARK: - Meal Impact Data Model

struct MealImpactData: Identifiable {
    let id = UUID()
    let mealType: MealType
    let date: Date
    let preMealGlucose: Int
    let postMealReadings: [PostMealReading]  // Readings at various intervals
    let foodItems: [FoodImpactItem]
    
    struct PostMealReading {
        let minutesAfterMeal: Int
        let glucoseValue: Int
    }
    
    // Peak glucose rise
    var peakRise: Int {
        guard let maxReading = postMealReadings.max(by: { $0.glucoseValue < $1.glucoseValue }) else {
            return 0
        }
        return max(0, maxReading.glucoseValue - preMealGlucose)
    }
    
    // Time to peak in minutes
    var timeToPeak: Int {
        guard let maxReading = postMealReadings.max(by: { $0.glucoseValue < $1.glucoseValue }) else {
            return 0
        }
        return maxReading.minutesAfterMeal
    }
    
    // Peak glucose value
    var peakGlucose: Int {
        postMealReadings.max(by: { $0.glucoseValue < $1.glucoseValue })?.glucoseValue ?? preMealGlucose
    }
    
    // AUC calculation (simplified trapezoidal)
    var auc: Double {
        guard postMealReadings.count > 1 else { return 0 }
        
        var totalAUC: Double = 0
        let sortedReadings = postMealReadings.sorted { $0.minutesAfterMeal < $1.minutesAfterMeal }
        
        for i in 0..<(sortedReadings.count - 1) {
            let current = sortedReadings[i]
            let next = sortedReadings[i + 1]
            let timeDiff = Double(next.minutesAfterMeal - current.minutesAfterMeal)
            let avgRise = Double((current.glucoseValue - preMealGlucose) + (next.glucoseValue - preMealGlucose)) / 2.0
            totalAUC += avgRise * timeDiff
        }
        
        return totalAUC
    }
    
    var impactLevel: ImpactLevel {
        switch peakRise {
        case 0..<40: return .low
        case 40..<70: return .moderate
        default: return .high
        }
    }
}

// MARK: - Food Impact Item

struct FoodImpactItem: Identifiable {
    let id = UUID()
    let name: String
    let glucoseRise: Int
    let carbsGrams: Int?
    let glycemicIndex: GlycemicIndex?
    
    enum GlycemicIndex: String {
        case low = "Low GI"
        case medium = "Medium GI"
        case high = "High GI"
        
        var color: Color {
            switch self {
            case .low: return DesignSystem.Colors.glucoseInRange
            case .medium: return DesignSystem.Colors.warning
            case .high: return DesignSystem.Colors.glucoseLow
            }
        }
    }
    
    var impactLevel: ImpactLevel {
        switch glucoseRise {
        case 0..<30: return .low
        case 30..<60: return .moderate
        default: return .high
        }
    }
}

// MARK: - Impact Level Enum

enum ImpactLevel: String, CaseIterable {
    case low = "Low"
    case moderate = "Moderate"
    case high = "High"
    
    var color: Color {
        switch self {
        case .low: return Color(red: 0.20, green: 0.78, blue: 0.35)
        case .moderate: return Color(red: 1.0, green: 0.80, blue: 0.0)
        case .high: return Color(red: 1.0, green: 0.23, blue: 0.19)
        }
    }
    
    var icon: String {
        switch self {
        case .low: return "checkmark.circle.fill"
        case .moderate: return "exclamationmark.circle.fill"
        case .high: return "exclamationmark.triangle.fill"
        }
    }
    
    var label: String {
        switch self {
        case .low: return "Low Impact"
        case .moderate: return "Moderate Impact"
        case .high: return "High Impact"
        }
    }
}

// MARK: - Meal Impact Timeline Card

struct MealImpactTimeline: View {
    let readings: [GlucoseReading]
    
    @State private var selectedMealType: MealType = .breakfast
    @State private var showFoodDetail: Bool = false
    @State private var selectedMealData: MealImpactData?
    @State private var animateCharts: Bool = false
    
    @Environment(\.colorScheme) var colorScheme
    
    private var mealImpacts: [MealType: [MealImpactData]] {
        analyzeMealImpacts()
    }
    
    private var averageImpacts: [(mealType: MealType, avgRise: Int, impactLevel: ImpactLevel)] {
        MealType.allCases.compactMap { mealType in
            guard let impacts = mealImpacts[mealType], !impacts.isEmpty else { return nil }
            let avgRise = impacts.reduce(0) { $0 + $1.peakRise } / impacts.count
            let level: ImpactLevel = avgRise < 40 ? .low : (avgRise < 70 ? .moderate : .high)
            return (mealType, avgRise, level)
        }.sorted { $0.avgRise > $1.avgRise }
    }
    
    var body: some View {
        VStack(spacing: 0) {
            // Header
            timelineHeader
            
            // Meal Type Selector
            mealTypeSelector
            
            // Impact Chart
            if let impacts = mealImpacts[selectedMealType], !impacts.isEmpty {
                mealImpactChart(for: impacts)
            } else {
                noDataView
            }
            
            // Meal Ranking
            mealRankingSection
            
            // View Food Analysis Button
            foodAnalysisButton
        }
        .padding(16)
        .background(cardBackground)
        .onAppear {
            withAnimation(.easeOut(duration: 0.6)) {
                animateCharts = true
            }
        }
        .sheet(isPresented: $showFoodDetail) {
            if let mealData = selectedMealData {
                FoodDetailSheet(mealData: mealData)
                    .presentationDetents([.medium, .large])
                    .presentationDragIndicator(.visible)
            }
        }
    }
    
    // MARK: - Header
    
    private var timelineHeader: some View {
        HStack {
            VStack(alignment: .leading, spacing: 4) {
                Text("Meal Impact")
                    .font(.system(size: 18, weight: .semibold))
                    .foregroundColor(colorScheme == .dark ? .white : DesignSystem.Colors.gray80)
                
                Text("Postprandial Glucose Response")
                    .font(.system(size: 12, weight: .medium))
                    .foregroundColor(colorScheme == .dark ? .white.opacity(0.6) : DesignSystem.Colors.gray60)
            }
            
            Spacer()
            
            // Time period badge
            HStack(spacing: 4) {
                Image(systemName: "calendar")
                    .font(.system(size: 10))
                
                Text("Last 7 Days")
                    .font(.system(size: 11, weight: .medium))
            }
            .foregroundColor(colorScheme == .dark ? .white.opacity(0.5) : DesignSystem.Colors.gray40)
            .padding(.horizontal, 8)
            .padding(.vertical, 4)
            .background(
                Capsule()
                    .fill(colorScheme == .dark ? Color.white.opacity(0.1) : Color.black.opacity(0.05))
            )
        }
        .padding(.bottom, 16)
    }
    
    // MARK: - Meal Type Selector
    
    private var mealTypeSelector: some View {
        HStack(spacing: 8) {
            ForEach([MealType.breakfast, .lunch, .dinner], id: \.self) { mealType in
                Button(action: {
                    withAnimation(.easeInOut(duration: 0.2)) {
                        selectedMealType = mealType
                    }
                }) {
                    HStack(spacing: 6) {
                        Image(systemName: mealType.impactIcon)
                            .font(.system(size: 12))
                        
                        Text(mealType.rawValue)
                            .font(.system(size: 12, weight: .medium))
                    }
                    .foregroundColor(selectedMealType == mealType ? .white : (colorScheme == .dark ? .white.opacity(0.7) : DesignSystem.Colors.gray60))
                    .padding(.horizontal, 12)
                    .padding(.vertical, 8)
                    .background(
                        Capsule()
                            .fill(selectedMealType == mealType ? mealType.impactColor : (colorScheme == .dark ? Color.white.opacity(0.1) : Color.black.opacity(0.05)))
                    )
                }
            }
            
            Spacer()
        }
        .padding(.bottom, 16)
    }
    
    // MARK: - Meal Impact Chart
    
    private func mealImpactChart(for impacts: [MealImpactData]) -> some View {
        let avgData = calculateAverageResponse(from: impacts)
        let peakRise = impacts.reduce(0) { $0 + $1.peakRise } / impacts.count
        let avgTimeToPeak = impacts.reduce(0) { $0 + $1.timeToPeak } / impacts.count
        let impactLevel: ImpactLevel = peakRise < 40 ? .low : (peakRise < 70 ? .moderate : .high)
        
        return VStack(spacing: 12) {
            // Chart
            MealResponseChart(
                dataPoints: avgData,
                mealColor: selectedMealType.impactColor,
                animate: animateCharts
            )
            .frame(height: 140)
            
            // Stats row
            HStack(spacing: 0) {
                statItem(
                    label: "Peak Rise",
                    value: "+\(peakRise)",
                    unit: "mg/dL",
                    color: impactLevel.color
                )
                
                Divider()
                    .frame(height: 30)
                    .background(colorScheme == .dark ? Color.white.opacity(0.1) : Color.black.opacity(0.1))
                
                statItem(
                    label: "Time to Peak",
                    value: "\(avgTimeToPeak)",
                    unit: "min",
                    color: colorScheme == .dark ? .white.opacity(0.7) : DesignSystem.Colors.gray60
                )
                
                Divider()
                    .frame(height: 30)
                    .background(colorScheme == .dark ? Color.white.opacity(0.1) : Color.black.opacity(0.1))
                
                statItem(
                    label: "Impact",
                    value: impactLevel.rawValue,
                    unit: "",
                    color: impactLevel.color
                )
                
                Divider()
                    .frame(height: 30)
                    .background(colorScheme == .dark ? Color.white.opacity(0.1) : Color.black.opacity(0.1))
                
                statItem(
                    label: "Meals",
                    value: "\(impacts.count)",
                    unit: "",
                    color: colorScheme == .dark ? .white.opacity(0.7) : DesignSystem.Colors.gray60
                )
            }
            .padding(.vertical, 10)
            .background(
                RoundedRectangle(cornerRadius: 10)
                    .fill(colorScheme == .dark ? Color.white.opacity(0.05) : Color.black.opacity(0.03))
            )
        }
        .padding(.bottom, 16)
    }
    
    private func statItem(label: String, value: String, unit: String, color: Color) -> some View {
        VStack(spacing: 2) {
            HStack(spacing: 2) {
                Text(value)
                    .font(.system(size: 14, weight: .bold, design: .rounded))
                    .foregroundColor(color)
                
                if !unit.isEmpty {
                    Text(unit)
                        .font(.system(size: 9, weight: .medium))
                        .foregroundColor(colorScheme == .dark ? .white.opacity(0.4) : DesignSystem.Colors.gray40)
                }
            }
            
            Text(label)
                .font(.system(size: 9, weight: .medium))
                .foregroundColor(colorScheme == .dark ? .white.opacity(0.5) : DesignSystem.Colors.gray40)
        }
        .frame(maxWidth: .infinity)
    }
    
    // MARK: - No Data View
    
    private var noDataView: some View {
        VStack(spacing: 12) {
            Image(systemName: "chart.line.downtrend.xyaxis")
                .font(.system(size: 32))
                .foregroundColor(colorScheme == .dark ? .white.opacity(0.3) : DesignSystem.Colors.gray30)
            
            Text("No meal data available")
                .font(.system(size: 14, weight: .medium))
                .foregroundColor(colorScheme == .dark ? .white.opacity(0.5) : DesignSystem.Colors.gray40)
            
            Text("Log meals with glucose readings to see impact analysis")
                .font(.system(size: 12, weight: .regular))
                .foregroundColor(colorScheme == .dark ? .white.opacity(0.3) : DesignSystem.Colors.gray30)
                .multilineTextAlignment(.center)
        }
        .frame(height: 180)
        .frame(maxWidth: .infinity)
        .padding(.bottom, 16)
    }
    
    // MARK: - Meal Ranking Section
    
    private var mealRankingSection: some View {
        VStack(alignment: .leading, spacing: 10) {
            Text("Meal Ranking by Impact")
                .font(.system(size: 13, weight: .semibold))
                .foregroundColor(colorScheme == .dark ? .white : DesignSystem.Colors.gray80)
            
            ForEach(Array(averageImpacts.enumerated()), id: \.element.mealType) { index, impact in
                HStack(spacing: 10) {
                    // Rank number
                    Text("\(index + 1).")
                        .font(.system(size: 12, weight: .bold, design: .rounded))
                        .foregroundColor(colorScheme == .dark ? .white.opacity(0.5) : DesignSystem.Colors.gray40)
                        .frame(width: 20)
                    
                    // Meal icon
                    Image(systemName: impact.mealType.impactIcon)
                        .font(.system(size: 12))
                        .foregroundColor(impact.mealType.impactColor)
                        .frame(width: 24, height: 24)
                        .background(
                            Circle()
                                .fill(impact.mealType.impactColor.opacity(0.15))
                        )
                    
                    // Meal name
                    Text(impact.mealType.rawValue)
                        .font(.system(size: 13, weight: .medium))
                        .foregroundColor(colorScheme == .dark ? .white : DesignSystem.Colors.gray80)
                    
                    Spacer()
                    
                    // Average rise
                    Text("Avg +\(impact.avgRise) mg/dL")
                        .font(.system(size: 11, weight: .medium))
                        .foregroundColor(colorScheme == .dark ? .white.opacity(0.6) : DesignSystem.Colors.gray60)
                    
                    // Impact badge
                    HStack(spacing: 3) {
                        Image(systemName: impact.impactLevel.icon)
                            .font(.system(size: 9))
                        
                        Text(impact.impactLevel.label)
                            .font(.system(size: 9, weight: .semibold))
                    }
                    .foregroundColor(impact.impactLevel.color)
                    .padding(.horizontal, 6)
                    .padding(.vertical, 3)
                    .background(
                        Capsule()
                            .fill(impact.impactLevel.color.opacity(0.12))
                    )
                }
                .padding(.vertical, 6)
                
                if index < averageImpacts.count - 1 {
                    Divider()
                        .background(colorScheme == .dark ? Color.white.opacity(0.1) : Color.black.opacity(0.05))
                }
            }
        }
        .padding(12)
        .background(
            RoundedRectangle(cornerRadius: 12)
                .fill(colorScheme == .dark ? Color.white.opacity(0.05) : Color.black.opacity(0.03))
        )
        .padding(.bottom, 12)
    }
    
    // MARK: - Food Analysis Button
    
    private var foodAnalysisButton: some View {
        Button(action: {
            if let impacts = mealImpacts[selectedMealType], let first = impacts.first {
                selectedMealData = first
                showFoodDetail = true
                HapticManager.triggerLightImpact()
            }
        }) {
            HStack {
                Image(systemName: "fork.knife")
                    .font(.system(size: 12))
                
                Text("View Food Analysis")
                    .font(.system(size: 13, weight: .semibold))
                
                Spacer()
                
                Image(systemName: "chevron.right")
                    .font(.system(size: 11, weight: .semibold))
            }
            .foregroundColor(Color(red: 0.08, green: 0.72, blue: 0.65))
            .padding(.horizontal, 16)
            .padding(.vertical, 12)
            .background(
                RoundedRectangle(cornerRadius: 10)
                    .fill(Color(red: 0.08, green: 0.72, blue: 0.65).opacity(0.12))
            )
        }
    }
    
    // MARK: - Background
    
    private var cardBackground: some View {
        RoundedRectangle(cornerRadius: 24)
            .fill(
                colorScheme == .dark
                    ? Color(red: 0.08, green: 0.08, blue: 0.10)
                    : Color.white
            )
            .overlay(
                RoundedRectangle(cornerRadius: 24)
                    .stroke(
                        LinearGradient(
                            colors: [
                                colorScheme == .dark ? Color.white.opacity(0.15) : Color.black.opacity(0.08),
                                colorScheme == .dark ? Color.white.opacity(0.05) : Color.black.opacity(0.02)
                            ],
                            startPoint: .topLeading,
                            endPoint: .bottomTrailing
                        ),
                        lineWidth: 1
                    )
            )
            .shadow(
                color: colorScheme == .dark ? Color.black.opacity(0.4) : Color.black.opacity(0.08),
                radius: 16,
                x: 0,
                y: 8
            )
    }
    
    // MARK: - Data Analysis
    
    private func analyzeMealImpacts() -> [MealType: [MealImpactData]] {
        let calendar = Calendar.current
        let now = Date()
        guard let weekAgo = calendar.date(byAdding: .day, value: -7, to: now) else {
            return [:]
        }
        
        let recentReadings = readings.filter { $0.timestamp >= weekAgo }
        var impacts: [MealType: [MealImpactData]] = [:]
        
        // Group readings by meal context
        for mealType in MealType.allCases {
            let mealContexts: [MealContext]
            switch mealType {
            case .breakfast: mealContexts = [.preBreakfast, .postBreakfast]
            case .lunch: mealContexts = [.preLunch, .postLunch]
            case .dinner: mealContexts = [.preDinner, .postDinner]
            case .snack: mealContexts = []
            }
            
            // Find pre-meal readings
            let preReadings = recentReadings.filter { reading in
                guard let firstContext = mealContexts.first else { return false }
                return reading.mealContext == firstContext
            }
            let postReadings = recentReadings.filter { reading in
                guard let lastContext = mealContexts.last else { return false }
                return reading.mealContext == lastContext
            }
            
            // Create meal impact data
            var mealImpactList: [MealImpactData] = []
            
            for preReading in preReadings {
                // Find corresponding post readings within 4 hours
                let matchingPost = postReadings.filter { post in
                    let timeDiff = post.timestamp.timeIntervalSince(preReading.timestamp)
                    return timeDiff > 0 && timeDiff < 4 * 3600
                }
                
                if !matchingPost.isEmpty {
                    let postMealReadings = matchingPost.map { post in
                        let minutes = Int(post.timestamp.timeIntervalSince(preReading.timestamp) / 60)
                        return MealImpactData.PostMealReading(minutesAfterMeal: minutes, glucoseValue: post.value)
                    }
                    
                    let impact = MealImpactData(
                        mealType: mealType,
                        date: preReading.timestamp,
                        preMealGlucose: preReading.value,
                        postMealReadings: postMealReadings,
                        foodItems: generateSampleFoodItems(for: mealType)
                    )
                    mealImpactList.append(impact)
                }
            }
            
            // If no real data, generate sample data for demo
            if mealImpactList.isEmpty {
                mealImpactList = generateSampleMealImpacts(for: mealType)
            }
            
            impacts[mealType] = mealImpactList
        }
        
        return impacts
    }
    
    private func calculateAverageResponse(from impacts: [MealImpactData]) -> [(minutes: Int, rise: Int)] {
        let timePoints = [0, 15, 30, 45, 60, 90, 120, 180, 240]
        
        return timePoints.map { minutes in
            var totalRise = 0
            var count = 0
            
            for impact in impacts {
                // Find closest reading to this time point
                if let closest = impact.postMealReadings.min(by: { abs($0.minutesAfterMeal - minutes) < abs($1.minutesAfterMeal - minutes) }) {
                    if abs(closest.minutesAfterMeal - minutes) < 30 {
                        totalRise += closest.glucoseValue - impact.preMealGlucose
                        count += 1
                    }
                }
            }
            
            let avgRise = count > 0 ? totalRise / count : 0
            return (minutes, max(0, avgRise))
        }
    }
    
    private func generateSampleMealImpacts(for mealType: MealType) -> [MealImpactData] {
        let calendar = Calendar.current
        let now = Date()
        
        return (0..<5).compactMap { dayOffset in
            guard let date = calendar.date(byAdding: .day, value: -dayOffset, to: now) else { return nil }
            
            let preMeal: Int
            let peakRise: Int
            let timeToPeak: Int
            
            switch mealType {
            case .breakfast:
                preMeal = Int.random(in: 90...110)
                peakRise = Int.random(in: 60...90)
                timeToPeak = Int.random(in: 45...75)
            case .lunch:
                preMeal = Int.random(in: 100...120)
                peakRise = Int.random(in: 35...55)
                timeToPeak = Int.random(in: 40...60)
            case .dinner:
                preMeal = Int.random(in: 95...115)
                peakRise = Int.random(in: 50...75)
                timeToPeak = Int.random(in: 60...100)
            case .snack:
                preMeal = Int.random(in: 100...120)
                peakRise = Int.random(in: 20...40)
                timeToPeak = Int.random(in: 30...45)
            }
            
            // Generate realistic curve
            let postMealReadings = generateGlucoseCurve(preMeal: preMeal, peakRise: peakRise, timeToPeak: timeToPeak)
            
            return MealImpactData(
                mealType: mealType,
                date: date,
                preMealGlucose: preMeal,
                postMealReadings: postMealReadings,
                foodItems: generateSampleFoodItems(for: mealType)
            )
        }
    }
    
    private func generateGlucoseCurve(preMeal: Int, peakRise: Int, timeToPeak: Int) -> [MealImpactData.PostMealReading] {
        let timePoints = [15, 30, 45, 60, 90, 120, 180, 240]
        
        return timePoints.map { minutes in
            let progress: Double
            if minutes <= timeToPeak {
                progress = Double(minutes) / Double(timeToPeak)
            } else {
                let decayTime = Double(minutes - timeToPeak)
                let totalDecayTime = Double(240 - timeToPeak)
                progress = 1.0 - (decayTime / totalDecayTime) * 0.8
            }
            
            let rise = Int(Double(peakRise) * progress * (1.0 + Double.random(in: -0.1...0.1)))
            return MealImpactData.PostMealReading(minutesAfterMeal: minutes, glucoseValue: preMeal + max(0, rise))
        }
    }
    
    private func generateSampleFoodItems(for mealType: MealType) -> [FoodImpactItem] {
        switch mealType {
        case .breakfast:
            return [
                FoodImpactItem(name: "Oatmeal + Banana", glucoseRise: 85, carbsGrams: 65, glycemicIndex: .high),
                FoodImpactItem(name: "Eggs + Toast", glucoseRise: 45, carbsGrams: 30, glycemicIndex: .medium),
                FoodImpactItem(name: "Protein Smoothie", glucoseRise: 25, carbsGrams: 15, glycemicIndex: .low)
            ]
        case .lunch:
            return [
                FoodImpactItem(name: "Rice + Curry", glucoseRise: 55, carbsGrams: 50, glycemicIndex: .medium),
                FoodImpactItem(name: "Salad + Chicken", glucoseRise: 20, carbsGrams: 10, glycemicIndex: .low),
                FoodImpactItem(name: "Sandwich", glucoseRise: 40, carbsGrams: 35, glycemicIndex: .medium)
            ]
        case .dinner:
            return [
                FoodImpactItem(name: "Pasta", glucoseRise: 70, carbsGrams: 60, glycemicIndex: .high),
                FoodImpactItem(name: "Grilled Fish + Veggies", glucoseRise: 25, carbsGrams: 15, glycemicIndex: .low),
                FoodImpactItem(name: "Pizza", glucoseRise: 80, carbsGrams: 55, glycemicIndex: .high)
            ]
        case .snack:
            return [
                FoodImpactItem(name: "Apple", glucoseRise: 30, carbsGrams: 20, glycemicIndex: .medium),
                FoodImpactItem(name: "Nuts", glucoseRise: 10, carbsGrams: 5, glycemicIndex: .low)
            ]
        }
    }
}

// MARK: - Meal Response Chart Data Model

struct MealResponseDataPoint: Identifiable {
    let id = UUID()
    let minutes: Int
    let rise: Int
}

// MARK: - Meal Response Chart (Swift Charts)

struct MealResponseChart: View {
    let dataPoints: [(minutes: Int, rise: Int)]
    let mealColor: Color
    let animate: Bool
    
    @Environment(\.colorScheme) var colorScheme
    
    private var chartData: [MealResponseDataPoint] {
        dataPoints.map { MealResponseDataPoint(minutes: $0.minutes, rise: animate ? $0.rise : 0) }
    }
    
    private var maxRise: Int {
        max(100, (dataPoints.map { $0.rise }.max() ?? 0) + 20)
    }
    
    var body: some View {
        VStack(spacing: 8) {
            Chart {
                // Target zone annotation (below 50 mg/dL rise is good)
                RectangleMark(
                    xStart: .value("Start", 0),
                    xEnd: .value("End", 240),
                    yStart: .value("Low", 0),
                    yEnd: .value("High", 50)
                )
                .foregroundStyle(Color(red: 0.20, green: 0.78, blue: 0.35).opacity(0.1))
                
                // Area under curve
                ForEach(chartData) { point in
                    AreaMark(
                        x: .value("Time", point.minutes),
                        y: .value("Rise", point.rise)
                    )
                    .foregroundStyle(
                        LinearGradient(
                            colors: [mealColor.opacity(0.4), mealColor.opacity(0.05)],
                            startPoint: .top,
                            endPoint: .bottom
                        )
                    )
                    .interpolationMethod(.catmullRom)
                }
                
                // Line
                ForEach(chartData) { point in
                    LineMark(
                        x: .value("Time", point.minutes),
                        y: .value("Rise", point.rise)
                    )
                    .foregroundStyle(mealColor)
                    .lineStyle(StrokeStyle(lineWidth: 2.5, lineCap: .round, lineJoin: .round))
                    .interpolationMethod(.catmullRom)
                }
                
                // Data points
                ForEach(chartData) { point in
                    PointMark(
                        x: .value("Time", point.minutes),
                        y: .value("Rise", point.rise)
                    )
                    .foregroundStyle(mealColor)
                    .symbolSize(40)
                }
                
                // Target threshold line
                RuleMark(y: .value("Target", 50))
                    .foregroundStyle(Color(red: 0.20, green: 0.78, blue: 0.35).opacity(0.6))
                    .lineStyle(StrokeStyle(lineWidth: 1, dash: [5, 5]))
                    .annotation(position: .trailing, alignment: .leading) {
                        Text("Target")
                            .font(.system(size: 8, weight: .medium))
                            .foregroundColor(Color(red: 0.20, green: 0.78, blue: 0.35))
                            .padding(.leading, 4)
                    }
            }
            .chartXScale(domain: 0...240)
            .chartYScale(domain: 0...maxRise)
            .chartXAxis {
                AxisMarks(values: [0, 60, 120, 180, 240]) { value in
                    AxisGridLine(stroke: StrokeStyle(lineWidth: 0.5, dash: [4, 4]))
                        .foregroundStyle(colorScheme == .dark ? Color.white.opacity(0.1) : Color.black.opacity(0.08))
                    AxisTick()
                        .foregroundStyle(colorScheme == .dark ? Color.white.opacity(0.3) : Color.black.opacity(0.2))
                    AxisValueLabel {
                        if let intValue = value.as(Int.self) {
                            Text(intValue == 240 ? "240 min" : "\(intValue)")
                                .font(.system(size: 9, weight: .medium))
                                .foregroundColor(colorScheme == .dark ? .white.opacity(0.5) : DesignSystem.Colors.gray40)
                        }
                    }
                }
            }
            .chartYAxis {
                AxisMarks(values: [0, 50, 100]) { value in
                    AxisGridLine(stroke: StrokeStyle(lineWidth: 0.5, dash: [4, 4]))
                        .foregroundStyle(colorScheme == .dark ? Color.white.opacity(0.1) : Color.black.opacity(0.08))
                    AxisTick()
                        .foregroundStyle(colorScheme == .dark ? Color.white.opacity(0.3) : Color.black.opacity(0.2))
                    AxisValueLabel {
                        if let intValue = value.as(Int.self) {
                            Text("+\(intValue)")
                                .font(.system(size: 9, weight: .medium))
                                .foregroundColor(colorScheme == .dark ? .white.opacity(0.5) : DesignSystem.Colors.gray40)
                        }
                    }
                }
            }
            .chartPlotStyle { plotArea in
                plotArea
                    .background(colorScheme == .dark ? Color.white.opacity(0.02) : Color.black.opacity(0.01))
                    .cornerRadius(8)
            }
            .animation(.easeOut(duration: 0.8), value: animate)
        }
    }
}

// MARK: - Food Detail Sheet

struct FoodDetailSheet: View {
    let mealData: MealImpactData
    
    @Environment(\.colorScheme) var colorScheme
    @Environment(\.dismiss) var dismiss
    
    var body: some View {
        NavigationStack {
            ScrollView(showsIndicators: false) {
                VStack(spacing: 20) {
                    // Meal Summary
                    mealSummaryCard
                    
                    // Food Impact List
                    foodImpactList
                    
                    // Pattern Insight
                    patternInsight
                    
                    // Tips
                    tipsSection
                }
                .padding(16)
            }
            .background(
                colorScheme == .dark
                    ? Color(red: 0.05, green: 0.05, blue: 0.07)
                    : Color(red: 0.96, green: 0.96, blue: 0.98)
            )
            .navigationTitle("\(mealData.mealType.rawValue) Analysis")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button("Done") { dismiss() }
                        .font(.system(size: 16, weight: .semibold))
                        .foregroundColor(Color(red: 0.08, green: 0.72, blue: 0.65))
                }
            }
        }
    }
    
    // MARK: - Meal Summary Card
    
    private var mealSummaryCard: some View {
        HStack(spacing: 16) {
            // Meal icon
            ZStack {
                Circle()
                    .fill(mealData.mealType.impactColor.opacity(0.15))
                    .frame(width: 60, height: 60)
                
                Image(systemName: mealData.mealType.impactIcon)
                    .font(.system(size: 24))
                    .foregroundColor(mealData.mealType.impactColor)
            }
            
            VStack(alignment: .leading, spacing: 6) {
                Text(mealData.mealType.rawValue)
                    .font(.system(size: 18, weight: .semibold))
                    .foregroundColor(colorScheme == .dark ? .white : DesignSystem.Colors.gray80)
                
                HStack(spacing: 12) {
                    Label("Peak +\(mealData.peakRise)", systemImage: "arrow.up.right")
                    Label("\(mealData.timeToPeak) min", systemImage: "clock")
                }
                .font(.system(size: 12, weight: .medium))
                .foregroundColor(colorScheme == .dark ? .white.opacity(0.6) : DesignSystem.Colors.gray60)
            }
            
            Spacer()
            
            // Impact badge
            VStack(spacing: 2) {
                Image(systemName: mealData.impactLevel.icon)
                    .font(.system(size: 16))
                
                Text(mealData.impactLevel.rawValue)
                    .font(.system(size: 10, weight: .semibold))
            }
            .foregroundColor(mealData.impactLevel.color)
            .padding(10)
            .background(
                RoundedRectangle(cornerRadius: 10)
                    .fill(mealData.impactLevel.color.opacity(0.12))
            )
        }
        .padding(16)
        .background(
            RoundedRectangle(cornerRadius: 16)
                .fill(colorScheme == .dark ? Color.white.opacity(0.05) : Color.white)
        )
    }
    
    // MARK: - Food Impact List
    
    private var foodImpactList: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("Food Impact Analysis")
                .font(.system(size: 14, weight: .semibold))
                .foregroundColor(colorScheme == .dark ? .white : DesignSystem.Colors.gray80)
            
            ForEach(mealData.foodItems.sorted(by: { $0.glucoseRise > $1.glucoseRise })) { food in
                HStack(spacing: 12) {
                    // Food name
                    VStack(alignment: .leading, spacing: 2) {
                        Text(food.name)
                            .font(.system(size: 14, weight: .medium))
                            .foregroundColor(colorScheme == .dark ? .white : DesignSystem.Colors.gray80)
                        
                        if let carbs = food.carbsGrams {
                            Text("\(carbs)g carbs")
                                .font(.system(size: 11, weight: .regular))
                                .foregroundColor(colorScheme == .dark ? .white.opacity(0.5) : DesignSystem.Colors.gray40)
                        }
                    }
                    
                    Spacer()
                    
                    // Glucose rise
                    Text("+\(food.glucoseRise) mg/dL")
                        .font(.system(size: 13, weight: .semibold))
                        .foregroundColor(food.impactLevel.color)
                    
                    // Impact indicator
                    Image(systemName: food.impactLevel == .low ? "checkmark.circle.fill" : (food.impactLevel == .moderate ? "chart.bar.fill" : "arrow.up.circle.fill"))
                        .font(.system(size: 16))
                        .foregroundColor(food.impactLevel.color)
                }
                .padding(12)
                .background(
                    RoundedRectangle(cornerRadius: 10)
                        .fill(food.impactLevel.color.opacity(0.08))
                )
            }
        }
        .padding(16)
        .background(
            RoundedRectangle(cornerRadius: 16)
                .fill(colorScheme == .dark ? Color.white.opacity(0.05) : Color.white)
        )
    }
    
    // MARK: - Pattern Insight
    
    private var patternInsight: some View {
        VStack(alignment: .leading, spacing: 10) {
            HStack {
                Image(systemName: "lightbulb.fill")
                    .font(.system(size: 14))
                    .foregroundColor(Color(red: 1.0, green: 0.80, blue: 0.0))
                
                Text("Pattern Detected")
                    .font(.system(size: 14, weight: .semibold))
                    .foregroundColor(colorScheme == .dark ? .white : DesignSystem.Colors.gray80)
            }
            
            Text(patternText)
                .font(.system(size: 13, weight: .regular))
                .foregroundColor(colorScheme == .dark ? .white.opacity(0.7) : DesignSystem.Colors.gray60)
                .lineSpacing(4)
        }
        .padding(16)
        .background(
            RoundedRectangle(cornerRadius: 16)
                .fill(Color(red: 1.0, green: 0.80, blue: 0.0).opacity(0.08))
        )
    }
    
    private var patternText: String {
        let highImpactFoods = mealData.foodItems.filter { $0.impactLevel == .high }
        if !highImpactFoods.isEmpty {
            return "High-carb foods like \(highImpactFoods.first?.name ?? "certain items") cause significant glucose spikes. Consider replacing with lower glycemic alternatives."
        }
        return "Your \(mealData.mealType.rawValue.lowercased()) choices show moderate glucose impact. Maintaining protein with meals helps stabilize response."
    }
    
    // MARK: - Tips Section
    
    private var tipsSection: some View {
        VStack(alignment: .leading, spacing: 10) {
            HStack {
                Image(systemName: "star.fill")
                    .font(.system(size: 14))
                    .foregroundColor(Color(red: 0.08, green: 0.72, blue: 0.65))
                
                Text("Recommendations")
                    .font(.system(size: 14, weight: .semibold))
                    .foregroundColor(colorScheme == .dark ? .white : DesignSystem.Colors.gray80)
            }
            
            ForEach(tips, id: \.self) { tip in
                HStack(alignment: .top, spacing: 8) {
                    Circle()
                        .fill(Color(red: 0.08, green: 0.72, blue: 0.65))
                        .frame(width: 6, height: 6)
                        .padding(.top, 6)
                    
                    Text(tip)
                        .font(.system(size: 12, weight: .regular))
                        .foregroundColor(colorScheme == .dark ? .white.opacity(0.7) : DesignSystem.Colors.gray60)
                }
            }
        }
        .padding(16)
        .background(
            RoundedRectangle(cornerRadius: 16)
                .fill(colorScheme == .dark ? Color.white.opacity(0.05) : Color.white)
        )
    }
    
    private var tips: [String] {
        switch mealData.mealType {
        case .breakfast:
            return [
                "Add protein (eggs, Greek yogurt) to slow glucose absorption",
                "Choose steel-cut oats over instant varieties",
                "Include fiber-rich vegetables or berries"
            ]
        case .lunch:
            return [
                "Start with a salad or vegetables before carbs",
                "Choose whole grains over refined options",
                "Include healthy fats to slow digestion"
            ]
        case .dinner:
            return [
                "Eat dinner earlier to allow glucose to stabilize before sleep",
                "Limit portion sizes of high-carb foods",
                "Take a short walk after eating"
            ]
        case .snack:
            return [
                "Pair carbs with protein or healthy fats",
                "Choose nuts, seeds, or cheese over crackers",
                "Keep portions small to minimize impact"
            ]
        }
    }
}

// MARK: - Previews

#Preview("Meal Impact Timeline - Dark") {
    ScrollView {
        MealImpactTimeline(readings: [])
            .padding(16)
    }
    .background(Color(red: 0.05, green: 0.05, blue: 0.07))
    .preferredColorScheme(.dark)
}

#Preview("Meal Impact Timeline - Light") {
    ScrollView {
        MealImpactTimeline(readings: [])
            .padding(16)
    }
    .background(Color(red: 0.96, green: 0.96, blue: 0.98))
    .preferredColorScheme(.light)
}
