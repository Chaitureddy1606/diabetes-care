//
//  NewCardsModels.swift
//  diabete- care
//
//  SwiftData Models for New Premium Home Cards:
//  - Insulin Tracking
//  - Activity Sessions
//  - Sleep Sessions
//  - Hydration Logs
//  - Stress/Mood Tracking
//

import SwiftUI
import SwiftData

// MARK: - ═══════════════════════════════════════════════════════════════
// MARK: 1. INSULIN TRACKING MODELS
// MARK: ═══════════════════════════════════════════════════════════════

@Model
final class InsulinDose {
    var id: UUID
    var timestamp: Date
    var units: Double
    var insulinType: InsulinType
    var brand: String
    var mealContext: InsulinMealContext?
    var glucoseAtTime: Int?
    var notes: String
    var createdAt: Date

    init(
        id: UUID = UUID(),
        timestamp: Date = Date(),
        units: Double = 0,
        insulinType: InsulinType = .rapid,
        brand: String = "",
        mealContext: InsulinMealContext? = nil,
        glucoseAtTime: Int? = nil,
        notes: String = ""
    ) {
        self.id = id
        self.timestamp = timestamp
        self.units = units
        self.insulinType = insulinType
        self.brand = brand
        self.mealContext = mealContext
        self.glucoseAtTime = glucoseAtTime
        self.notes = notes
        self.createdAt = Date()
    }

    // Calculate remaining active insulin (IOB) based on insulin type
    var remainingIOB: Double {
        let hoursSinceDose = Date().timeIntervalSince(timestamp) / 3600
        let duration = insulinType.durationHours

        guard hoursSinceDose < duration else { return 0 }

        // Exponential decay model
        let decayRate = 2.0 / duration
        let remaining = units * exp(-decayRate * hoursSinceDose)
        return max(0, remaining)
    }

    // Time until insulin clears
    var clearTime: Date {
        timestamp.addingTimeInterval(insulinType.durationHours * 3600)
    }

    // Peak time
    var peakTime: Date {
        timestamp.addingTimeInterval(insulinType.peakHours * 3600)
    }

    var isPeaking: Bool {
        let now = Date()
        let peakStart = timestamp.addingTimeInterval((insulinType.peakHours - 0.5) * 3600)
        let peakEnd = timestamp.addingTimeInterval((insulinType.peakHours + 0.5) * 3600)
        return now >= peakStart && now <= peakEnd
    }
}

enum InsulinType: String, Codable, CaseIterable {
    case rapid = "rapid"           // Humalog, Novolog, Apidra
    case short = "short"           // Regular insulin
    case intermediate = "intermediate" // NPH
    case long = "long"             // Lantus, Levemir, Tresiba

    var displayName: String {
        switch self {
        case .rapid: return "Rapid-Acting"
        case .short: return "Short-Acting"
        case .intermediate: return "Intermediate"
        case .long: return "Long-Acting"
        }
    }

    var shortName: String {
        switch self {
        case .rapid: return "Rapid"
        case .short: return "Short"
        case .intermediate: return "NPH"
        case .long: return "Basal"
        }
    }

    var icon: String {
        switch self {
        case .rapid: return "bolt.fill"
        case .short: return "timer"
        case .intermediate: return "clock.fill"
        case .long: return "moon.fill"
        }
    }

    var color: Color {
        switch self {
        case .rapid: return Color(red: 0.95, green: 0.45, blue: 0.35)      // Coral
        case .short: return Color(red: 1.0, green: 0.65, blue: 0.25)       // Orange
        case .intermediate: return Color(red: 0.55, green: 0.65, blue: 0.95) // Blue
        case .long: return Color(red: 0.55, green: 0.35, blue: 0.85)       // Purple
        }
    }

    // Pharmacokinetics
    var onsetMinutes: Double {
        switch self {
        case .rapid: return 15
        case .short: return 30
        case .intermediate: return 60
        case .long: return 90
        }
    }

    var peakHours: Double {
        switch self {
        case .rapid: return 1.5
        case .short: return 3.0
        case .intermediate: return 6.0
        case .long: return 0 // No peak for basal
        }
    }

    var durationHours: Double {
        switch self {
        case .rapid: return 4.0
        case .short: return 6.0
        case .intermediate: return 14.0
        case .long: return 24.0
        }
    }
}

enum InsulinMealContext: String, Codable, CaseIterable {
    case breakfast = "breakfast"
    case lunch = "lunch"
    case dinner = "dinner"
    case snack = "snack"
    case correction = "correction"
    case basal = "basal"

    var displayName: String {
        rawValue.capitalized
    }

    var icon: String {
        switch self {
        case .breakfast: return "sunrise.fill"
        case .lunch: return "sun.max.fill"
        case .dinner: return "moon.fill"
        case .snack: return "leaf.fill"
        case .correction: return "arrow.down.circle.fill"
        case .basal: return "clock.fill"
        }
    }

    var color: Color {
        switch self {
        case .breakfast: return Color(red: 1.0, green: 0.8, blue: 0.3)
        case .lunch: return Color(red: 1.0, green: 0.65, blue: 0.25)
        case .dinner: return Color(red: 0.55, green: 0.35, blue: 0.85)
        case .snack: return Color(red: 0.4, green: 0.85, blue: 0.55)
        case .correction: return Color(red: 0.95, green: 0.45, blue: 0.35)
        case .basal: return Color(red: 0.55, green: 0.65, blue: 0.95)
        }
    }
}

// MARK: - ═══════════════════════════════════════════════════════════════
// MARK: 2. ACTIVITY SESSION MODELS
// MARK: ═══════════════════════════════════════════════════════════════

@Model
final class ActivitySession {
    var id: UUID
    var startTime: Date
    var endTime: Date?
    var activityType: ActivityType
    var steps: Int
    var caloriesBurned: Int
    var averageHeartRate: Int?
    var maxHeartRate: Int?
    var glucoseStart: Int?
    var glucoseEnd: Int?
    var glucoseDrop: Int?
    var notes: String
    var createdAt: Date

    init(
        id: UUID = UUID(),
        startTime: Date = Date(),
        endTime: Date? = nil,
        activityType: ActivityType = .walking,
        steps: Int = 0,
        caloriesBurned: Int = 0,
        averageHeartRate: Int? = nil,
        maxHeartRate: Int? = nil,
        glucoseStart: Int? = nil,
        glucoseEnd: Int? = nil,
        notes: String = ""
    ) {
        self.id = id
        self.startTime = startTime
        self.endTime = endTime
        self.activityType = activityType
        self.steps = steps
        self.caloriesBurned = caloriesBurned
        self.averageHeartRate = averageHeartRate
        self.maxHeartRate = maxHeartRate
        self.glucoseStart = glucoseStart
        self.glucoseEnd = glucoseEnd
        self.notes = notes
        self.createdAt = Date()

        // Calculate glucose drop
        if let start = glucoseStart, let end = glucoseEnd {
            self.glucoseDrop = start - end
        }
    }

    var duration: TimeInterval {
        guard let end = endTime else { return 0 }
        return end.timeIntervalSince(startTime)
    }

    var durationMinutes: Int {
        Int(duration / 60)
    }

    var formattedDuration: String {
        let minutes = durationMinutes
        if minutes < 60 {
            return "\(minutes)min"
        } else {
            let hours = minutes / 60
            let mins = minutes % 60
            return "\(hours)h \(mins)m"
        }
    }
}

enum ActivityType: String, Codable, CaseIterable {
    case walking = "walking"
    case running = "running"
    case cycling = "cycling"
    case swimming = "swimming"
    case strength = "strength"
    case yoga = "yoga"
    case hiit = "hiit"
    case other = "other"

    var displayName: String {
        switch self {
        case .hiit: return "HIIT"
        default: return rawValue.capitalized
        }
    }

    var icon: String {
        switch self {
        case .walking: return "figure.walk"
        case .running: return "figure.run"
        case .cycling: return "bicycle"
        case .swimming: return "figure.pool.swim"
        case .strength: return "dumbbell.fill"
        case .yoga: return "figure.mind.and.body"
        case .hiit: return "flame.fill"
        case .other: return "figure.mixed.cardio"
        }
    }

    var color: Color {
        switch self {
        case .walking: return Color(red: 0.4, green: 0.85, blue: 0.55)
        case .running: return Color(red: 0.95, green: 0.45, blue: 0.35)
        case .cycling: return Color(red: 0.23, green: 0.51, blue: 0.96)
        case .swimming: return Color(red: 0.2, green: 0.78, blue: 0.9)
        case .strength: return Color(red: 0.95, green: 0.6, blue: 0.2)
        case .yoga: return Color(red: 0.69, green: 0.32, blue: 0.87)
        case .hiit: return Color(red: 1.0, green: 0.35, blue: 0.35)
        case .other: return DesignSystem.Colors.gray60
        }
    }

    // Typical glucose impact
    var typicalGlucoseDrop: Int {
        switch self {
        case .walking: return 25
        case .running: return 45
        case .cycling: return 35
        case .swimming: return 40
        case .strength: return 15
        case .yoga: return 10
        case .hiit: return 50
        case .other: return 20
        }
    }
}

// MARK: - ═══════════════════════════════════════════════════════════════
// MARK: 3. SLEEP SESSION MODELS
// MARK: ═══════════════════════════════════════════════════════════════

@Model
final class SleepSession {
    var id: UUID
    var bedtime: Date
    var wakeTime: Date?
    var deepSleepMinutes: Int
    var remSleepMinutes: Int
    var lightSleepMinutes: Int
    var awakeMinutes: Int
    var sleepQuality: SleepQuality
    var overnightGlucoseMin: Int?
    var overnightGlucoseMax: Int?
    var overnightGlucoseAvg: Int?
    var dawnRise: Int? // Glucose rise from 4AM to wake
    var notes: String
    var createdAt: Date

    init(
        id: UUID = UUID(),
        bedtime: Date = Date(),
        wakeTime: Date? = nil,
        deepSleepMinutes: Int = 0,
        remSleepMinutes: Int = 0,
        lightSleepMinutes: Int = 0,
        awakeMinutes: Int = 0,
        sleepQuality: SleepQuality = .fair,
        overnightGlucoseMin: Int? = nil,
        overnightGlucoseMax: Int? = nil,
        overnightGlucoseAvg: Int? = nil,
        dawnRise: Int? = nil,
        notes: String = ""
    ) {
        self.id = id
        self.bedtime = bedtime
        self.wakeTime = wakeTime
        self.deepSleepMinutes = deepSleepMinutes
        self.remSleepMinutes = remSleepMinutes
        self.lightSleepMinutes = lightSleepMinutes
        self.awakeMinutes = awakeMinutes
        self.sleepQuality = sleepQuality
        self.overnightGlucoseMin = overnightGlucoseMin
        self.overnightGlucoseMax = overnightGlucoseMax
        self.overnightGlucoseAvg = overnightGlucoseAvg
        self.dawnRise = dawnRise
        self.notes = notes
        self.createdAt = Date()
    }

    var totalSleepMinutes: Int {
        deepSleepMinutes + remSleepMinutes + lightSleepMinutes
    }

    var duration: TimeInterval {
        guard let wake = wakeTime else { return 0 }
        return wake.timeIntervalSince(bedtime)
    }

    var durationHours: Double {
        duration / 3600
    }

    var formattedDuration: String {
        let hours = Int(durationHours)
        let minutes = Int((durationHours - Double(hours)) * 60)
        return "\(hours)h \(minutes)m"
    }

    var deepSleepPercent: Double {
        guard totalSleepMinutes > 0 else { return 0 }
        return Double(deepSleepMinutes) / Double(totalSleepMinutes)
    }

    var remSleepPercent: Double {
        guard totalSleepMinutes > 0 else { return 0 }
        return Double(remSleepMinutes) / Double(totalSleepMinutes)
    }

    var hasDawnPhenomenon: Bool {
        guard let rise = dawnRise else { return false }
        return rise > 20
    }
}

enum SleepQuality: String, Codable, CaseIterable {
    case excellent = "excellent"
    case good = "good"
    case fair = "fair"
    case poor = "poor"

    var displayName: String {
        rawValue.capitalized
    }

    var icon: String {
        switch self {
        case .excellent: return "star.fill"
        case .good: return "moon.fill"
        case .fair: return "moon.zzz.fill"
        case .poor: return "exclamationmark.triangle.fill"
        }
    }

    var color: Color {
        switch self {
        case .excellent: return Color(red: 0.2, green: 0.78, blue: 0.45)
        case .good: return Color(red: 0.55, green: 0.65, blue: 0.95)
        case .fair: return Color(red: 1.0, green: 0.65, blue: 0.25)
        case .poor: return Color(red: 0.95, green: 0.35, blue: 0.35)
        }
    }

    var glucoseImpactText: String {
        switch self {
        case .excellent: return "Optimal glucose regulation"
        case .good: return "Good glucose stability"
        case .fair: return "May affect morning glucose"
        case .poor: return "Higher morning glucose likely"
        }
    }
}

// MARK: - ═══════════════════════════════════════════════════════════════
// MARK: 4. HYDRATION MODELS
// MARK: ═══════════════════════════════════════════════════════════════

@Model
final class HydrationLog {
    var id: UUID
    var timestamp: Date
    var amount: Int // in ml
    var beverageType: BeverageType
    var notes: String
    var createdAt: Date

    init(
        id: UUID = UUID(),
        timestamp: Date = Date(),
        amount: Int = 250,
        beverageType: BeverageType = .water,
        notes: String = ""
    ) {
        self.id = id
        self.timestamp = timestamp
        self.amount = amount
        self.beverageType = beverageType
        self.notes = notes
        self.createdAt = Date()
    }
}

enum BeverageType: String, Codable, CaseIterable {
    case water = "water"
    case tea = "tea"
    case coffee = "coffee"
    case juice = "juice"
    case milk = "milk"
    case sports = "sports"
    case other = "other"

    var displayName: String {
        switch self {
        case .sports: return "Sports Drink"
        default: return rawValue.capitalized
        }
    }

    var icon: String {
        switch self {
        case .water: return "drop.fill"
        case .tea: return "cup.and.saucer.fill"
        case .coffee: return "mug.fill"
        case .juice: return "carrot.fill"
        case .milk: return "takeoutbag.and.cup.and.straw.fill"
        case .sports: return "bolt.fill"
        case .other: return "waterbottle.fill"
        }
    }

    var color: Color {
        switch self {
        case .water: return Color(red: 0.2, green: 0.6, blue: 0.95)
        case .tea: return Color(red: 0.6, green: 0.8, blue: 0.4)
        case .coffee: return Color(red: 0.55, green: 0.35, blue: 0.2)
        case .juice: return Color(red: 1.0, green: 0.65, blue: 0.25)
        case .milk: return Color(red: 0.95, green: 0.95, blue: 0.9)
        case .sports: return Color(red: 0.2, green: 0.85, blue: 0.45)
        case .other: return DesignSystem.Colors.gray60
        }
    }

    // Hydration effectiveness (water = 100%)
    var hydrationFactor: Double {
        switch self {
        case .water: return 1.0
        case .tea: return 0.95
        case .coffee: return 0.8
        case .juice: return 0.85
        case .milk: return 0.9
        case .sports: return 1.1
        case .other: return 0.8
        }
    }
}

// MARK: - ═══════════════════════════════════════════════════════════════
// MARK: 5. STRESS & MOOD MODELS
// MARK: ═══════════════════════════════════════════════════════════════

@Model
final class StressMoodLog {
    var id: UUID
    var timestamp: Date
    var stressLevel: Int // 1-10
    var mood: MoodType
    var hrvValue: Int? // Heart Rate Variability in ms
    var restingHR: Int?
    var glucoseAtTime: Int?
    var triggers: [String]
    var notes: String
    var createdAt: Date

    init(
        id: UUID = UUID(),
        timestamp: Date = Date(),
        stressLevel: Int = 5,
        mood: MoodType = .neutral,
        hrvValue: Int? = nil,
        restingHR: Int? = nil,
        glucoseAtTime: Int? = nil,
        triggers: [String] = [],
        notes: String = ""
    ) {
        self.id = id
        self.timestamp = timestamp
        self.stressLevel = stressLevel
        self.mood = mood
        self.hrvValue = hrvValue
        self.restingHR = restingHR
        self.glucoseAtTime = glucoseAtTime
        self.triggers = triggers
        self.notes = notes
        self.createdAt = Date()
    }

    var stressCategory: StressCategory {
        switch stressLevel {
        case 1...3: return .low
        case 4...6: return .moderate
        case 7...8: return .high
        default: return .veryHigh
        }
    }
}

enum MoodType: String, Codable, CaseIterable {
    case happy = "happy"
    case calm = "calm"
    case neutral = "neutral"
    case anxious = "anxious"
    case stressed = "stressed"
    case sad = "sad"
    case irritable = "irritable"
    case tired = "tired"

    var displayName: String {
        rawValue.capitalized
    }

    var emoji: String {
        switch self {
        case .happy: return "😊"
        case .calm: return "😌"
        case .neutral: return "😐"
        case .anxious: return "😰"
        case .stressed: return "😫"
        case .sad: return "😢"
        case .irritable: return "😤"
        case .tired: return "😴"
        }
    }

    var color: Color {
        switch self {
        case .happy: return Color(red: 1.0, green: 0.8, blue: 0.2)
        case .calm: return Color(red: 0.4, green: 0.85, blue: 0.55)
        case .neutral: return DesignSystem.Colors.gray60
        case .anxious: return Color(red: 1.0, green: 0.65, blue: 0.25)
        case .stressed: return Color(red: 0.95, green: 0.45, blue: 0.35)
        case .sad: return Color(red: 0.55, green: 0.65, blue: 0.95)
        case .irritable: return Color(red: 0.95, green: 0.35, blue: 0.35)
        case .tired: return Color(red: 0.55, green: 0.35, blue: 0.85)
        }
    }
}

enum StressCategory: String, CaseIterable {
    case low = "low"
    case moderate = "moderate"
    case high = "high"
    case veryHigh = "very_high"

    var displayName: String {
        switch self {
        case .low: return "Relaxed"
        case .moderate: return "Moderate"
        case .high: return "Stressed"
        case .veryHigh: return "Very Stressed"
        }
    }

    var color: Color {
        switch self {
        case .low: return Color(red: 0.4, green: 0.85, blue: 0.55)
        case .moderate: return Color(red: 1.0, green: 0.8, blue: 0.2)
        case .high: return Color(red: 1.0, green: 0.55, blue: 0.25)
        case .veryHigh: return Color(red: 0.95, green: 0.35, blue: 0.35)
        }
    }

    var glucoseImpact: String {
        switch self {
        case .low: return "Minimal impact"
        case .moderate: return "+10-20 mg/dL"
        case .high: return "+20-40 mg/dL"
        case .veryHigh: return "+40+ mg/dL"
        }
    }
}

// MARK: - ═══════════════════════════════════════════════════════════════
// MARK: HELPER EXTENSIONS
// MARK: ═══════════════════════════════════════════════════════════════

extension Date {
    var hourOfDay: Int {
        Calendar.current.component(.hour, from: self)
    }

    var isToday: Bool {
        Calendar.current.isDateInToday(self)
    }

    func timeString() -> String {
        let formatter = DateFormatter()
        formatter.dateFormat = "h:mm a"
        return formatter.string(from: self)
    }

    func shortTimeString() -> String {
        let formatter = DateFormatter()
        formatter.dateFormat = "h:mm"
        return formatter.string(from: self)
    }
}
