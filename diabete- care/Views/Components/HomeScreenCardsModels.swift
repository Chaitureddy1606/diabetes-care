//
//  HomeScreenCardsModels.swift
//  diabete- care
//
//  SwiftData Models for Home Screen Cards:
//  - Foot Health Check
//  - Symptom Tracking & Correlation
//  - Ketone Monitoring
//  - Meal Schedule
//

import SwiftUI
import SwiftData

// MARK: - ═══════════════════════════════════════════════════════════════
// MARK: FOOT HEALTH CHECK MODEL
// MARK: ═══════════════════════════════════════════════════════════════

@Model
final class FootHealthCheck {
    var id: UUID
    var date: Date
    var status: FootCheckStatus
    var issueLocation: FootLocation?
    var issueType: FootIssueType?
    var severity: IssueSeverity?
    var notes: String
    var photoData: Data?
    var createdAt: Date

    init(
        id: UUID = UUID(),
        date: Date = Date(),
        status: FootCheckStatus = .allGood,
        issueLocation: FootLocation? = nil,
        issueType: FootIssueType? = nil,
        severity: IssueSeverity? = nil,
        notes: String = "",
        photoData: Data? = nil
    ) {
        self.id = id
        self.date = date
        self.status = status
        self.issueLocation = issueLocation
        self.issueType = issueType
        self.severity = severity
        self.notes = notes
        self.photoData = photoData
        self.createdAt = Date()
    }
}

enum FootCheckStatus: String, Codable, CaseIterable {
    case allGood = "all_good"
    case foundIssue = "found_issue"
    case skipped = "skipped"

    var displayName: String {
        switch self {
        case .allGood: return "All Good"
        case .foundIssue: return "Found Issue"
        case .skipped: return "Skipped"
        }
    }

    var icon: String {
        switch self {
        case .allGood: return "checkmark.circle.fill"
        case .foundIssue: return "exclamationmark.triangle.fill"
        case .skipped: return "xmark.circle.fill"
        }
    }

    var color: Color {
        switch self {
        case .allGood: return DesignSystem.Colors.statusNormal
        case .foundIssue: return DesignSystem.Colors.statusBelow
        case .skipped: return DesignSystem.Colors.gray40
        }
    }
}

enum FootLocation: String, Codable, CaseIterable {
    case leftToes = "left_toes"
    case rightToes = "right_toes"
    case leftBall = "left_ball"
    case rightBall = "right_ball"
    case leftHeel = "left_heel"
    case rightHeel = "right_heel"
    case leftSole = "left_sole"
    case rightSole = "right_sole"
    case betweenToes = "between_toes"

    var displayName: String {
        switch self {
        case .leftToes: return "Left Toes"
        case .rightToes: return "Right Toes"
        case .leftBall: return "Left Ball"
        case .rightBall: return "Right Ball"
        case .leftHeel: return "Left Heel"
        case .rightHeel: return "Right Heel"
        case .leftSole: return "Left Sole"
        case .rightSole: return "Right Sole"
        case .betweenToes: return "Between Toes"
        }
    }
}

enum FootIssueType: String, Codable, CaseIterable {
    case cut = "cut"
    case blister = "blister"
    case redness = "redness"
    case swelling = "swelling"
    case callus = "callus"
    case crack = "crack"
    case numbness = "numbness"
    case discoloration = "discoloration"
    case ulcer = "ulcer"
    case other = "other"

    var displayName: String {
        rawValue.capitalized
    }

    var icon: String {
        switch self {
        case .cut: return "scissors"
        case .blister: return "circle.fill"
        case .redness: return "flame.fill"
        case .swelling: return "arrow.up.circle.fill"
        case .callus: return "circle.dashed"
        case .crack: return "bolt.fill"
        case .numbness: return "hand.raised.slash.fill"
        case .discoloration: return "paintpalette.fill"
        case .ulcer: return "exclamationmark.triangle.fill"
        case .other: return "questionmark.circle.fill"
        }
    }
}

enum IssueSeverity: String, Codable, CaseIterable {
    case mild = "mild"
    case moderate = "moderate"
    case severe = "severe"

    var displayName: String {
        rawValue.capitalized
    }

    var color: Color {
        switch self {
        case .mild: return DesignSystem.Colors.statusFair
        case .moderate: return DesignSystem.Colors.statusWarning
        case .severe: return DesignSystem.Colors.statusBelow
        }
    }

    var action: String {
        switch self {
        case .mild: return "Monitor daily"
        case .moderate: return "Call doctor within 24h"
        case .severe: return "Seek immediate care"
        }
    }
}

// MARK: - ═══════════════════════════════════════════════════════════════
// MARK: SYMPTOM TRACKING MODEL
// MARK: ═══════════════════════════════════════════════════════════════

@Model
final class SymptomLog {
    var id: UUID
    var timestamp: Date
    var symptomType: SymptomType
    var severity: Int // 1-5 scale
    var glucoseAtTime: Int? // mg/dL if known
    var notes: String
    var createdAt: Date

    init(
        id: UUID = UUID(),
        timestamp: Date = Date(),
        symptomType: SymptomType = .fatigue,
        severity: Int = 3,
        glucoseAtTime: Int? = nil,
        notes: String = ""
    ) {
        self.id = id
        self.timestamp = timestamp
        self.symptomType = symptomType
        self.severity = severity
        self.glucoseAtTime = glucoseAtTime
        self.notes = notes
        self.createdAt = Date()
    }
}

enum SymptomType: String, Codable, CaseIterable {
    // High glucose symptoms
    case fatigue = "fatigue"
    case thirst = "thirst"
    case frequentUrination = "frequent_urination"
    case blurryVision = "blurry_vision"
    case dryMouth = "dry_mouth"
    case slowHealing = "slow_healing"
    case numbness = "numbness"

    // Low glucose symptoms
    case shakiness = "shakiness"
    case sweating = "sweating"
    case headache = "headache"
    case confusion = "confusion"
    case dizziness = "dizziness"
    case hunger = "hunger"
    case irritability = "irritability"
    case fastHeartbeat = "fast_heartbeat"

    // General
    case nausea = "nausea"
    case other = "other"

    var displayName: String {
        switch self {
        case .fatigue: return "Fatigue"
        case .thirst: return "Excessive Thirst"
        case .frequentUrination: return "Frequent Urination"
        case .blurryVision: return "Blurry Vision"
        case .dryMouth: return "Dry Mouth"
        case .slowHealing: return "Slow Healing"
        case .numbness: return "Numbness/Tingling"
        case .shakiness: return "Shakiness"
        case .sweating: return "Sweating"
        case .headache: return "Headache"
        case .confusion: return "Confusion"
        case .dizziness: return "Dizziness"
        case .hunger: return "Extreme Hunger"
        case .irritability: return "Irritability"
        case .fastHeartbeat: return "Fast Heartbeat"
        case .nausea: return "Nausea"
        case .other: return "Other"
        }
    }

    var icon: String {
        switch self {
        case .fatigue: return "moon.zzz.fill"
        case .thirst: return "drop.fill"
        case .frequentUrination: return "arrow.down.to.line"
        case .blurryVision: return "eye.slash.fill"
        case .dryMouth: return "mouth.fill"
        case .slowHealing: return "bandage.fill"
        case .numbness: return "hand.raised.slash.fill"
        case .shakiness: return "waveform.path"
        case .sweating: return "humidity.fill"
        case .headache: return "brain.head.profile"
        case .confusion: return "questionmark.circle.fill"
        case .dizziness: return "tornado"
        case .hunger: return "fork.knife"
        case .irritability: return "bolt.fill"
        case .fastHeartbeat: return "heart.fill"
        case .nausea: return "stomach"
        case .other: return "ellipsis.circle.fill"
        }
    }

    var typicalGlucoseRange: GlucoseCorrelation {
        switch self {
        case .fatigue, .thirst, .frequentUrination, .blurryVision, .dryMouth, .slowHealing, .numbness:
            return .high
        case .shakiness, .sweating, .headache, .confusion, .dizziness, .hunger, .irritability, .fastHeartbeat:
            return .low
        case .nausea, .other:
            return .either
        }
    }
}

enum GlucoseCorrelation: String, Codable {
    case high = "high"
    case low = "low"
    case either = "either"

    var displayName: String {
        switch self {
        case .high: return "Often with high glucose"
        case .low: return "Often with low glucose"
        case .either: return "Can occur at any level"
        }
    }

    var color: Color {
        switch self {
        case .high: return DesignSystem.Colors.statusFair
        case .low: return DesignSystem.Colors.statusBelow
        case .either: return DesignSystem.Colors.gray60
        }
    }
}

// MARK: - ═══════════════════════════════════════════════════════════════
// MARK: KETONE MONITORING MODEL
// MARK: ═══════════════════════════════════════════════════════════════

@Model
final class KetoneReading {
    var id: UUID
    var timestamp: Date
    var value: Double // mmol/L
    var testType: KetoneTestType
    var glucoseAtTime: Int? // mg/dL if known
    var notes: String
    var createdAt: Date

    init(
        id: UUID = UUID(),
        timestamp: Date = Date(),
        value: Double = 0.0,
        testType: KetoneTestType = .blood,
        glucoseAtTime: Int? = nil,
        notes: String = ""
    ) {
        self.id = id
        self.timestamp = timestamp
        self.value = value
        self.testType = testType
        self.glucoseAtTime = glucoseAtTime
        self.notes = notes
        self.createdAt = Date()
    }

    var level: KetoneLevel {
        KetoneLevel.fromValue(value, testType: testType)
    }
}

enum KetoneTestType: String, Codable, CaseIterable {
    case blood = "blood"
    case urine = "urine"

    var displayName: String {
        rawValue.capitalized
    }

    var unit: String {
        switch self {
        case .blood: return "mmol/L"
        case .urine: return "mg/dL"
        }
    }
}

enum KetoneLevel: String, Codable, CaseIterable {
    case normal = "normal"
    case caution = "caution"
    case high = "high"
    case danger = "danger"

    var displayName: String {
        rawValue.capitalized
    }

    var color: Color {
        switch self {
        case .normal: return DesignSystem.Colors.statusNormal
        case .caution: return DesignSystem.Colors.statusFair
        case .high: return DesignSystem.Colors.statusWarning
        case .danger: return DesignSystem.Colors.statusBelow
        }
    }

    var action: String {
        switch self {
        case .normal: return "No action needed"
        case .caution: return "Drink fluids, recheck in 2h"
        case .high: return "Call your doctor now"
        case .danger: return "EMERGENCY - Seek immediate care"
        }
    }

    var icon: String {
        switch self {
        case .normal: return "checkmark.circle.fill"
        case .caution: return "exclamationmark.circle.fill"
        case .high: return "exclamationmark.triangle.fill"
        case .danger: return "xmark.octagon.fill"
        }
    }

    var rangeText: String {
        switch self {
        case .normal: return "<0.6 mmol/L"
        case .caution: return "0.6-1.5 mmol/L"
        case .high: return "1.6-3.0 mmol/L"
        case .danger: return ">3.0 mmol/L"
        }
    }

    static func fromValue(_ value: Double, testType: KetoneTestType) -> KetoneLevel {
        // Blood ketone thresholds (mmol/L)
        if testType == .blood {
            if value < 0.6 { return .normal }
            else if value < 1.6 { return .caution }
            else if value < 3.0 { return .high }
            else { return .danger }
        } else {
            // Urine ketone approximate conversion
            if value < 5 { return .normal }
            else if value < 15 { return .caution }
            else if value < 40 { return .high }
            else { return .danger }
        }
    }
}

// MARK: - ═══════════════════════════════════════════════════════════════
// MARK: MEAL SCHEDULE MODEL
// MARK: ═══════════════════════════════════════════════════════════════

@Model
final class ScheduledMealEntry {
    var id: UUID
    var date: Date
    var mealType: ScheduledMealType
    var scheduledTime: Date
    var actualTime: Date?
    var status: MealStatus
    var name: String
    var calories: Int
    var carbs: Int
    var protein: Int
    var fat: Int
    var notes: String
    var createdAt: Date

    init(
        id: UUID = UUID(),
        date: Date = Date(),
        mealType: ScheduledMealType = .lunch,
        scheduledTime: Date = Date(),
        actualTime: Date? = nil,
        status: MealStatus = .upcoming,
        name: String = "",
        calories: Int = 0,
        carbs: Int = 0,
        protein: Int = 0,
        fat: Int = 0,
        notes: String = ""
    ) {
        self.id = id
        self.date = date
        self.mealType = mealType
        self.scheduledTime = scheduledTime
        self.actualTime = actualTime
        self.status = status
        self.name = name
        self.calories = calories
        self.carbs = carbs
        self.protein = protein
        self.fat = fat
        self.notes = notes
        self.createdAt = Date()
    }

    var formattedTime: String {
        let formatter = DateFormatter()
        formatter.dateFormat = "h:mm a"
        return formatter.string(from: scheduledTime)
    }
}

enum ScheduledMealType: String, Codable, CaseIterable, Identifiable {
    case breakfast = "breakfast"
    case morningSnack = "morning_snack"
    case lunch = "lunch"
    case afternoonSnack = "afternoon_snack"
    case dinner = "dinner"
    case eveningSnack = "evening_snack"

    var id: String { rawValue }

    var displayName: String {
        switch self {
        case .breakfast: return "Breakfast"
        case .morningSnack: return "Morning Snack"
        case .lunch: return "Lunch"
        case .afternoonSnack: return "Afternoon Snack"
        case .dinner: return "Dinner"
        case .eveningSnack: return "Evening Snack"
        }
    }

    var icon: String {
        switch self {
        case .breakfast: return "sunrise.fill"
        case .morningSnack: return "cup.and.saucer.fill"
        case .lunch: return "sun.max.fill"
        case .afternoonSnack: return "leaf.fill"
        case .dinner: return "moon.fill"
        case .eveningSnack: return "moon.stars.fill"
        }
    }

    var defaultTime: Date {
        let calendar = Calendar.current
        let today = calendar.startOfDay(for: Date())
        switch self {
        case .breakfast: return calendar.date(byAdding: .hour, value: 8, to: today)!
        case .morningSnack: return calendar.date(byAdding: .hour, value: 10, to: today)!
        case .lunch: return calendar.date(byAdding: .hour, value: 12, to: today)!
        case .afternoonSnack: return calendar.date(byAdding: .hour, value: 15, to: today)!
        case .dinner: return calendar.date(byAdding: .hour, value: 18, to: today)!
        case .eveningSnack: return calendar.date(byAdding: .hour, value: 21, to: today)!
        }
    }

    var suggestedCarbLimit: Int {
        switch self {
        case .breakfast: return 20
        case .morningSnack: return 10
        case .lunch: return 25
        case .afternoonSnack: return 10
        case .dinner: return 20
        case .eveningSnack: return 10
        }
    }
}

enum MealStatus: String, Codable, CaseIterable {
    case logged = "logged"
    case upcoming = "upcoming"
    case overdue = "overdue"
    case skipped = "skipped"

    var displayName: String {
        rawValue.capitalized
    }

    var icon: String {
        switch self {
        case .logged: return "checkmark.circle.fill"
        case .upcoming: return "clock.fill"
        case .overdue: return "exclamationmark.circle.fill"
        case .skipped: return "xmark.circle.fill"
        }
    }

    var color: Color {
        switch self {
        case .logged: return DesignSystem.Colors.statusNormal
        case .upcoming: return DesignSystem.Colors.gray40
        case .overdue: return DesignSystem.Colors.statusFair
        case .skipped: return DesignSystem.Colors.gray40
        }
    }
}

// MARK: - ═══════════════════════════════════════════════════════════════
// MARK: DAILY CARB BUDGET MODEL
// MARK: ═══════════════════════════════════════════════════════════════

@Model
final class DailyCarbBudget {
    var id: UUID
    var date: Date
    var totalBudget: Int // Total daily carb limit
    var breakfastBudget: Int
    var lunchBudget: Int
    var dinnerBudget: Int
    var snackBudget: Int
    var createdAt: Date

    init(
        id: UUID = UUID(),
        date: Date = Date(),
        totalBudget: Int = 60,
        breakfastBudget: Int = 15,
        lunchBudget: Int = 20,
        dinnerBudget: Int = 15,
        snackBudget: Int = 10
    ) {
        self.id = id
        self.date = date
        self.totalBudget = totalBudget
        self.breakfastBudget = breakfastBudget
        self.lunchBudget = lunchBudget
        self.dinnerBudget = dinnerBudget
        self.snackBudget = snackBudget
        self.createdAt = Date()
    }
}

// MARK: - ═══════════════════════════════════════════════════════════════
// MARK: SYMPTOM CORRELATION ANALYSIS
// MARK: ═══════════════════════════════════════════════════════════════

struct SymptomCorrelation: Identifiable {
    let id = UUID()
    let symptomType: SymptomType
    let occurrences: Int
    let highGlucoseMatches: Int // Times symptom appeared with glucose >180
    let lowGlucoseMatches: Int  // Times symptom appeared with glucose <70
    let normalGlucoseMatches: Int

    var highCorrelationPercent: Double {
        guard occurrences > 0 else { return 0 }
        return Double(highGlucoseMatches) / Double(occurrences) * 100
    }

    var lowCorrelationPercent: Double {
        guard occurrences > 0 else { return 0 }
        return Double(lowGlucoseMatches) / Double(occurrences) * 100
    }

    var dominantCorrelation: GlucoseCorrelation {
        if highCorrelationPercent > 60 { return .high }
        if lowCorrelationPercent > 60 { return .low }
        return .either
    }

    var correlationStrength: Double {
        max(highCorrelationPercent, lowCorrelationPercent) / 100
    }

    var insightText: String {
        if highCorrelationPercent > 60 {
            return "Often appears when glucose >180"
        } else if lowCorrelationPercent > 60 {
            return "Linked to low glucose episodes"
        } else {
            return "No strong glucose correlation"
        }
    }
}
