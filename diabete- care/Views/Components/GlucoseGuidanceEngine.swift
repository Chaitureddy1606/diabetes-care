//
//  GlucoseGuidanceEngine.swift
//  diabete- care
//
//  AI-Ready Pattern Recognition Engine for Glucose Guidance
//  
//  Features:
//  - Pattern analysis based on user's glucose history
//  - Meal correlation detection
//  - Time-of-day pattern recognition
//  - Personalized threshold calculation
//  - Actionable guidance generation
//  - Calming, non-panic messaging
//  - Gemini API ready architecture
//

import SwiftUI
import Foundation
import Combine

// MARK: - Guidance Level

enum GuidanceLevel: Int, Comparable {
    case stable = 0        // All good, positive reinforcement
    case improving = 1     // Trending toward target
    case watch = 2         // Slightly elevated, monitoring
    case warning = 3       // Approaching danger, preventive action
    case urgent = 4        // Critical, immediate action needed
    
    static func < (lhs: GuidanceLevel, rhs: GuidanceLevel) -> Bool {
        lhs.rawValue < rhs.rawValue
    }
    
    var headerTitle: String {
        switch self {
        case .stable: return "You're Doing Great"
        case .improving: return "Trending Well"
        case .watch: return "Keep Monitoring"
        case .warning: return "Attention Needed"
        case .urgent: return "Action Required"
        }
    }
    
    var headerIcon: String {
        switch self {
        case .stable: return "checkmark.circle.fill"
        case .improving: return "arrow.up.right.circle.fill"
        case .watch: return "eye.circle.fill"
        case .warning: return "exclamationmark.triangle.fill"
        case .urgent: return "exclamationmark.octagon.fill"
        }
    }
    
    var primaryColor: Color {
        switch self {
        case .stable, .improving: return DesignSystem.Colors.glucoseInRange
        case .watch: return DesignSystem.Colors.teal
        case .warning: return DesignSystem.Colors.glucoseHigh
        case .urgent: return DesignSystem.Colors.glucoseLow
        }
    }
    
    var backgroundColor: Color {
        primaryColor.opacity(0.12)
    }
    
    var borderColor: Color {
        primaryColor.opacity(0.3)
    }
}

// MARK: - Guidance Action

struct GuidanceAction: Identifiable {
    let id = UUID()
    let priority: Int
    let icon: String
    let title: String
    let description: String
    let actionType: ActionType
    
    enum ActionType {
        case immediate      // Do right now
        case preventive     // To prevent issue
        case monitoring     // Keep watching
        case lifestyle      // Long-term habit
        case reassurance    // Calming message
    }
    
    var iconColor: Color {
        switch actionType {
        case .immediate: return DesignSystem.Colors.glucoseLow
        case .preventive: return DesignSystem.Colors.glucoseHigh
        case .monitoring: return DesignSystem.Colors.teal
        case .lifestyle: return DesignSystem.Colors.blue
        case .reassurance: return DesignSystem.Colors.glucoseInRange
        }
    }
}

// MARK: - Glucose Pattern

struct GlucosePattern {
    var averageByHour: [Int: Int] = [:]           // Hour (0-23) -> Average glucose
    var averageByMealContext: [String: Int] = [:] // MealContext -> Average glucose
    var typicalRange: (min: Int, max: Int) = (70, 180)
    var personalSpikeThreshold: Int = 180         // Personalized high threshold
    var personalLowThreshold: Int = 70            // Personalized low threshold
    var averageRecoveryMinutes: Int = 120         // Time to return to normal after spike
    var commonSpikeHours: [Int] = []              // Hours when spikes commonly occur
    var triggerMealContexts: [String] = []        // Meal contexts that often cause spikes
    
    // Statistics
    var totalReadings: Int = 0
    var timeInRangePercent: Int = 70
    var averageGlucose: Int = 120
    var standardDeviation: Double = 30.0
}

// MARK: - Guidance Result

struct GuidanceResult {
    let level: GuidanceLevel
    let headline: String
    let subheadline: String
    let actions: [GuidanceAction]
    let reassuranceMessage: String
    let contextualNote: String?
    let predictedTrend: String?
    
    // For Gemini API integration
    var aiContext: [String: Any] {
        [
            "level": level.rawValue,
            "headline": headline,
            "actionsCount": actions.count,
            "reassurance": reassuranceMessage
        ]
    }
}

// MARK: - Glucose Guidance Engine

final class GlucoseGuidanceEngine: ObservableObject {
    
    static let shared = GlucoseGuidanceEngine()
    
    @Published var currentGuidance: GuidanceResult?
    @Published var pattern: GlucosePattern = GlucosePattern()
    
    private init() {}
    
    // MARK: - Main Analysis Method (Pure - Safe for View Body)
    
    /// Pure function that generates guidance without updating any @Published properties.
    /// Safe to call from SwiftUI view body.
    func generateGuidanceSync(
        currentGlucose: Int,
        trend: GlucoseTrend,
        readings: [GlucoseReading],
        recentMeals: [MealContext] = []
    ) -> GuidanceResult {
        
        // Step 1: Analyze patterns from history (local, no state mutation)  jjj
        let analyzedPattern = analyzePatterns(from: readings)
        
        // Step 2: Determine current state
        let state = determineGlucoseState(value: currentGlucose, pattern: analyzedPattern)
        
        // Step 3: Analyze trend context
        let trendContext = analyzeTrendContext(trend: trend, currentValue: currentGlucose, pattern: analyzedPattern)
        
        // Step 4: Generate guidance based on state + trend + pattern
        let guidance = generateGuidance(
            state: state,
            trend: trend,
            trendContext: trendContext,
            currentGlucose: currentGlucose,
            pattern: analyzedPattern,
            recentMeals: recentMeals
        )
        return guidance
    }
    
    /// Updates published properties - call from onAppear or onChange, NOT from view body
    func updateGuidanceAsync(
        currentGlucose: Int,
        trend: GlucoseTrend,
        readings: [GlucoseReading],
        recentMeals: [MealContext] = []
    ) {
        DispatchQueue.main.async { [weak self] in
            guard let self = self else { return }
            
            let analyzedPattern = self.analyzePatterns(from: readings)
            self.pattern = analyzedPattern
            
            let state = self.determineGlucoseState(value: currentGlucose, pattern: analyzedPattern)
            let trendContext = self.analyzeTrendContext(trend: trend, currentValue: currentGlucose, pattern: analyzedPattern)
            
            let guidance = self.generateGuidance(
                state: state,
                trend: trend,
                trendContext: trendContext,
                currentGlucose: currentGlucose,
                pattern: analyzedPattern,
                recentMeals: recentMeals
            )
            
            self.currentGuidance = guidance
        }
    }
    
    // MARK: - Pattern Analysis
    
    private func analyzePatterns(from readings: [GlucoseReading]) -> GlucosePattern {
        var pattern = GlucosePattern()
        
        guard !readings.isEmpty else { return pattern }
        
        pattern.totalReadings = readings.count
        
        // Calculate average glucose
        let sum = readings.reduce(0) { $0 + $1.value }
        pattern.averageGlucose = sum / readings.count
        
        // Calculate time in range
        let inRange = readings.filter { $0.value >= 70 && $0.value <= 180 }.count
        pattern.timeInRangePercent = (inRange * 100) / readings.count
        
        // Group by hour of day
        var hourlyReadings: [Int: [Int]] = [:]
        for reading in readings {
            let hour = Calendar.current.component(.hour, from: reading.timestamp)
            hourlyReadings[hour, default: []].append(reading.value)
        }
        
        for (hour, values) in hourlyReadings {
            pattern.averageByHour[hour] = values.reduce(0, +) / values.count
        }
        
        // Group by meal context
        var mealContextReadings: [String: [Int]] = [:]
        for reading in readings {
            mealContextReadings[reading.mealContext.rawValue, default: []].append(reading.value)
        }
        
        for (context, values) in mealContextReadings {
            pattern.averageByMealContext[context] = values.reduce(0, +) / values.count
        }
        
        // Find typical range (5th to 95th percentile approximation)
        let sortedValues = readings.map { $0.value }.sorted()
        if sortedValues.count >= 10 {
            let lowIndex = sortedValues.count / 20
            let highIndex = sortedValues.count - (sortedValues.count / 20) - 1
            pattern.typicalRange = (sortedValues[lowIndex], sortedValues[highIndex])
        }
        
        // Calculate standard deviation
        let mean = Double(pattern.averageGlucose)
        let squaredDiffs = readings.map { pow(Double($0.value) - mean, 2) }
        let variance = squaredDiffs.reduce(0, +) / Double(readings.count)
        pattern.standardDeviation = sqrt(variance)
        
        // Personalized thresholds (mean + 1.5 SD for high, mean - 1.5 SD for low)
        pattern.personalSpikeThreshold = min(250, Int(mean + 1.5 * pattern.standardDeviation))
        pattern.personalLowThreshold = max(54, Int(mean - 1.5 * pattern.standardDeviation))
        
        // Find common spike hours
        pattern.commonSpikeHours = pattern.averageByHour
            .filter { $0.value > pattern.personalSpikeThreshold }
            .map { $0.key }
            .sorted()
        
        // Find trigger meal contexts
        pattern.triggerMealContexts = pattern.averageByMealContext
            .filter { $0.value > 160 }
            .map { $0.key }
        
        return pattern
    }
    
    // MARK: - State Determination
    
    private enum GlucoseState {
        case criticalLow    // < 54 mg/dL
        case low            // 54-69 mg/dL
        case optimal        // 70-120 mg/dL
        case elevated       // 121-180 mg/dL
        case high           // 181-250 mg/dL
        case criticalHigh   // > 250 mg/dL
    }
    
    private func determineGlucoseState(value: Int, pattern: GlucosePattern) -> GlucoseState {
        switch value {
        case ..<54: return .criticalLow
        case 54..<70: return .low
        case 70..<121: return .optimal
        case 121..<181: return .elevated
        case 181..<251: return .high
        default: return .criticalHigh
        }
    }
    
    // MARK: - Trend Context
    
    private struct TrendContext {
        let isRapidChange: Bool
        let isApproachingDanger: Bool
        let predictedValue: Int?
        let minutesToDanger: Int?
    }
    
    private func analyzeTrendContext(trend: GlucoseTrend, currentValue: Int, pattern: GlucosePattern) -> TrendContext {
        let isRapid = trend == .risingFast || trend == .fallingFast
        
        // Predict value in 30 minutes based on trend
        let ratePerMinute: Int
        switch trend {
        case .risingFast: ratePerMinute = 3
        case .rising: ratePerMinute = 1
        case .stable: ratePerMinute = 0
        case .falling: ratePerMinute = -1
        case .fallingFast: ratePerMinute = -3
        }
        
        let predictedIn30 = currentValue + (ratePerMinute * 30)
        
        // Check if approaching danger
        var isApproachingDanger = false
        var minutesToDanger: Int? = nil
        
        if ratePerMinute > 0 && currentValue < 250 && predictedIn30 >= 250 {
            isApproachingDanger = true
            minutesToDanger = (250 - currentValue) / max(1, ratePerMinute)
        } else if ratePerMinute < 0 && currentValue > 70 && predictedIn30 <= 70 {
            isApproachingDanger = true
            minutesToDanger = (currentValue - 70) / max(1, abs(ratePerMinute))
        }
        
        return TrendContext(
            isRapidChange: isRapid,
            isApproachingDanger: isApproachingDanger,
            predictedValue: predictedIn30,
            minutesToDanger: minutesToDanger
        )
    }
    
    // MARK: - Guidance Generation
    
    private func generateGuidance(
        state: GlucoseState,
        trend: GlucoseTrend,
        trendContext: TrendContext,
        currentGlucose: Int,
        pattern: GlucosePattern,
        recentMeals: [MealContext]
    ) -> GuidanceResult {
        
        var level: GuidanceLevel
        var headline: String
        var subheadline: String
        var actions: [GuidanceAction] = []
        var reassurance: String
        var contextNote: String? = nil
        var predictedTrend: String? = nil
        
        // Determine level and generate content based on state
        switch state {
        case .criticalLow:
            level = .urgent
            headline = "Your glucose needs attention now"
            subheadline = "Current: \(currentGlucose) mg/dL • Low"
            actions = generateCriticalLowActions()
            reassurance = "This is manageable. Follow these steps calmly."
            
        case .low:
            level = .warning
            headline = "Your glucose is getting low"
            subheadline = "Current: \(currentGlucose) mg/dL • Below target"
            actions = generateLowActions(trend: trend)
            reassurance = "Catching this early is good. A small snack will help."
            
        case .optimal:
            level = .stable
            headline = "You're doing great!"
            subheadline = "Current: \(currentGlucose) mg/dL • Optimal range"
            actions = generateOptimalActions(pattern: pattern)
            reassurance = "Your glucose is in a healthy range. Keep it up!"
            
            // Add trend context for optimal
            if trend == .rising {
                contextNote = "Slightly rising, but still in range"
            } else if trend == .falling {
                contextNote = "Gently falling toward optimal center"
            }
            
        case .elevated:
            level = trendContext.isApproachingDanger ? .warning : .watch
            headline = "Slightly elevated"
            subheadline = "Current: \(currentGlucose) mg/dL • Above target"
            actions = generateElevatedActions(trend: trend, pattern: pattern)
            reassurance = "This often returns to normal within 2 hours after meals."
            
            // Add meal context
            if !recentMeals.isEmpty {
                let mealName = recentMeals.first?.rawValue ?? "meal"
                contextNote = "Normal after \(mealName)"
            }
            
        case .high:
            level = .warning
            headline = "Your glucose is high"
            subheadline = "Current: \(currentGlucose) mg/dL • Needs attention"
            actions = generateHighActions(trend: trend, pattern: pattern)
            reassurance = "With these steps, you'll see improvement soon."
            
            if trendContext.isRapidChange && trend == .risingFast {
                predictedTrend = "Rising rapidly - take action now"
            }
            
        case .criticalHigh:
            level = .urgent
            headline = "Your glucose needs attention"
            subheadline = "Current: \(currentGlucose) mg/dL • Very High"
            actions = generateCriticalHighActions()
            reassurance = "Follow your care plan. Contact your doctor if no improvement in 2 hours."
        }
        
        // Modify level based on trend
        if trendContext.isApproachingDanger && level < .warning {
            level = .warning
            if let minutes = trendContext.minutesToDanger {
                predictedTrend = "Predicted to reach danger zone in ~\(minutes) minutes"
            }
        }
        
        return GuidanceResult(
            level: level,
            headline: headline,
            subheadline: subheadline,
            actions: actions,
            reassuranceMessage: reassurance,
            contextualNote: contextNote,
            predictedTrend: predictedTrend
        )
    }
    
    // MARK: - Action Generators
    
    private func generateCriticalLowActions() -> [GuidanceAction] {
        [
            GuidanceAction(
                priority: 1,
                icon: "cube.fill",
                title: "Eat 15g fast carbs",
                description: "Glucose tablets, juice, or regular soda",
                actionType: .immediate
            ),
            GuidanceAction(
                priority: 2,
                icon: "figure.stand",
                title: "Sit down safely",
                description: "Find a safe place to rest",
                actionType: .immediate
            ),
            GuidanceAction(
                priority: 3,
                icon: "clock.fill",
                title: "Wait 15 minutes",
                description: "Then recheck your glucose",
                actionType: .monitoring
            ),
            GuidanceAction(
                priority: 4,
                icon: "arrow.clockwise",
                title: "Repeat if needed",
                description: "If still low, repeat the 15-15 rule",
                actionType: .immediate
            )
        ]
    }
    
    private func generateLowActions(trend: GlucoseTrend) -> [GuidanceAction] {
        var actions = [
            GuidanceAction(
                priority: 1,
                icon: "leaf.fill",
                title: "Have a small snack",
                description: "15g carbs with some protein",
                actionType: .preventive
            ),
            GuidanceAction(
                priority: 2,
                icon: "eye.fill",
                title: "Monitor closely",
                description: "Check again in 15-30 minutes",
                actionType: .monitoring
            )
        ]
        
        if trend == .fallingFast {
            actions.insert(
                GuidanceAction(
                    priority: 0,
                    icon: "exclamationmark.triangle.fill",
                    title: "Dropping quickly",
                    description: "Act now to prevent going lower",
                    actionType: .immediate
                ),
                at: 0
            )
        }
        
        return actions
    }
    
    private func generateOptimalActions(pattern: GlucosePattern) -> [GuidanceAction] {
        var actions = [
            GuidanceAction(
                priority: 1,
                icon: "checkmark.seal.fill",
                title: "Keep up the good work",
                description: "Your current routine is working well",
                actionType: .reassurance
            )
        ]
        
        // Add personalized insight based on pattern
        if pattern.timeInRangePercent >= 70 {
            actions.append(
                GuidanceAction(
                    priority: 2,
                    icon: "chart.line.uptrend.xyaxis",
                    title: "Great time in range",
                    description: "\(pattern.timeInRangePercent)% of readings in target",
                    actionType: .reassurance
                )
            )
        }
        
        return actions
    }
    
    private func generateElevatedActions(trend: GlucoseTrend, pattern: GlucosePattern) -> [GuidanceAction] {
        var actions = [
            GuidanceAction(
                priority: 1,
                icon: "drop.fill",
                title: "Stay hydrated",
                description: "Drink water to help process glucose",
                actionType: .lifestyle
            ),
            GuidanceAction(
                priority: 2,
                icon: "figure.walk",
                title: "Light activity helps",
                description: "A short walk can lower glucose",
                actionType: .lifestyle
            )
        ]
        
        if trend == .rising || trend == .risingFast {
            actions.insert(
                GuidanceAction(
                    priority: 0,
                    icon: "arrow.up.right",
                    title: "Still rising",
                    description: "Continue monitoring for the next hour",
                    actionType: .monitoring
                ),
                at: 0
            )
        }
        
        return actions
    }
    
    private func generateHighActions(trend: GlucoseTrend, pattern: GlucosePattern) -> [GuidanceAction] {
        var actions = [
            GuidanceAction(
                priority: 1,
                icon: "pills.fill",
                title: "Check medication",
                description: "Ensure you haven't missed a dose",
                actionType: .immediate
            ),
            GuidanceAction(
                priority: 2,
                icon: "drop.fill",
                title: "Drink water",
                description: "Hydration helps lower glucose",
                actionType: .immediate
            ),
            GuidanceAction(
                priority: 3,
                icon: "figure.walk",
                title: "Light walk",
                description: "10-15 minutes of gentle activity",
                actionType: .lifestyle
            ),
            GuidanceAction(
                priority: 4,
                icon: "clock.fill",
                title: "Recheck in 1 hour",
                description: "Monitor your response",
                actionType: .monitoring
            )
        ]
        
        if trend == .risingFast {
            actions.insert(
                GuidanceAction(
                    priority: 0,
                    icon: "exclamationmark.triangle.fill",
                    title: "Rising rapidly",
                    description: "Consider correction dose if prescribed",
                    actionType: .immediate
                ),
                at: 0
            )
        }
        
        return actions
    }
    
    private func generateCriticalHighActions() -> [GuidanceAction] {
        [
            GuidanceAction(
                priority: 1,
                icon: "testtube.2",
                title: "Check for ketones",
                description: "Use ketone strips if available",
                actionType: .immediate
            ),
            GuidanceAction(
                priority: 2,
                icon: "pills.fill",
                title: "Take correction dose",
                description: "If prescribed by your doctor",
                actionType: .immediate
            ),
            GuidanceAction(
                priority: 3,
                icon: "drop.fill",
                title: "Drink plenty of water",
                description: "Stay well hydrated",
                actionType: .immediate
            ),
            GuidanceAction(
                priority: 4,
                icon: "phone.fill",
                title: "Contact doctor if needed",
                description: "If no improvement in 2 hours",
                actionType: .monitoring
            )
        ]
    }
}

// MARK: - Gemini API Protocol (Future Integration)

protocol AIGuidanceProvider {
    func generateGuidance(
        context: [String: Any],
        completion: @escaping (GuidanceResult?) -> Void
    )
}

// Default implementation uses rule-based engine
extension GlucoseGuidanceEngine: AIGuidanceProvider {
    func generateGuidance(context: [String: Any], completion: @escaping (GuidanceResult?) -> Void) {
        // Future: Replace with Gemini API call
        // For now, use rule-based guidance
        completion(currentGuidance)
    }
}
