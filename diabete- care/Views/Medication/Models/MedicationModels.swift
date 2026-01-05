//
//  MedicationModels.swift
//  diabete- care
//
//  Medication Management Data Models with SwiftData
//

import SwiftUI
import SwiftData

// MARK: - Medication Model

@Model
final class Medication {
    var id: UUID
    var name: String
    var genericName: String
    var brandName: String
    var dosage: String
    var dosageUnit: DosageUnit
    var frequency: MedicationFrequency
    var amount: Int
    var scheduledTime: Date
    var startDate: Date
    var endDate: Date?
    var selectedDays: [Weekday]
    var color: MedicationColor
    var shape: PillShape
    var notes: String
    var isReminderEnabled: Bool
    var isRefillReminderEnabled: Bool
    var refillThreshold: Int
    var currentStock: Int
    var createdAt: Date
    var updatedAt: Date
    
    @Relationship(deleteRule: .cascade)
    var history: [MedicationLog] = []
    
    @Relationship(deleteRule: .cascade)
    var reminders: [MedicationReminder] = []
    
    init(
        id: UUID = UUID(),
        name: String,
        genericName: String = "",
        brandName: String = "",
        dosage: String = "10mg",
        dosageUnit: DosageUnit = .pills,
        frequency: MedicationFrequency = .daily,
        amount: Int = 1,
        scheduledTime: Date = Date(),
        startDate: Date = Date(),
        endDate: Date? = nil,
        selectedDays: [Weekday] = Weekday.allCases,
        color: MedicationColor = .teal,
        shape: PillShape = .capsule,
        notes: String = "",
        isReminderEnabled: Bool = true,
        isRefillReminderEnabled: Bool = false,
        refillThreshold: Int = 5,
        currentStock: Int = 30
    ) {
        self.id = id
        self.name = name
        self.genericName = genericName
        self.brandName = brandName
        self.dosage = dosage
        self.dosageUnit = dosageUnit
        self.frequency = frequency
        self.amount = amount
        self.scheduledTime = scheduledTime
        self.startDate = startDate
        self.endDate = endDate
        self.selectedDays = selectedDays
        self.color = color
        self.shape = shape
        self.notes = notes
        self.isReminderEnabled = isReminderEnabled
        self.isRefillReminderEnabled = isRefillReminderEnabled
        self.refillThreshold = refillThreshold
        self.currentStock = currentStock
        self.createdAt = Date()
        self.updatedAt = Date()
    }
    
    var formattedDosage: String {
        "\(dosage) \(dosageUnit.displayName)"
    }
    
    var formattedSchedule: String {
        let formatter = DateFormatter()
        formatter.dateFormat = "h:mm a"
        return formatter.string(from: scheduledTime)
    }
    
    var formattedDays: String {
        if selectedDays.count == 7 {
            return "Every day"
        } else if selectedDays.isEmpty {
            return "No days selected"
        } else {
            return selectedDays.map { $0.shortName }.joined(separator: ", ")
        }
    }
    
    var displayName: String {
        brandName.isEmpty ? name : brandName
    }
    
    var subtitle: String {
        genericName.isEmpty ? name : "Also known as \(genericName)"
    }
}

// MARK: - Medication Log (History)

@Model
final class MedicationLog {
    var id: UUID
    var medication: Medication?
    var scheduledTime: Date
    var actualTime: Date?
    var status: MedicationLogStatus
    var notes: String
    var createdAt: Date
    
    init(
        id: UUID = UUID(),
        medication: Medication? = nil,
        scheduledTime: Date = Date(),
        actualTime: Date? = nil,
        status: MedicationLogStatus = .pending,
        notes: String = ""
    ) {
        self.id = id
        self.medication = medication
        self.scheduledTime = scheduledTime
        self.actualTime = actualTime
        self.status = status
        self.notes = notes
        self.createdAt = Date()
    }
}

// MARK: - Medication Reminder

@Model
final class MedicationReminder {
    var id: UUID
    var medication: Medication?
    var time: Date
    var isEnabled: Bool
    var repeatDays: [Weekday]
    var notificationId: String
    var createdAt: Date
    
    init(
        id: UUID = UUID(),
        medication: Medication? = nil,
        time: Date = Date(),
        isEnabled: Bool = true,
        repeatDays: [Weekday] = Weekday.allCases
    ) {
        self.id = id
        self.medication = medication
        self.time = time
        self.isEnabled = isEnabled
        self.repeatDays = repeatDays
        self.notificationId = UUID().uuidString
        self.createdAt = Date()
    }
}

// MARK: - Drug Database Item

struct DrugDatabaseItem: Identifiable, Hashable {
    let id: UUID
    let name: String
    let genericName: String
    let brandName: String
    let category: String
    let description: String
    let shape: PillShape
    let commonDosages: [String]
    let searchRank: Int
    
    init(
        id: UUID = UUID(),
        name: String,
        genericName: String = "",
        brandName: String = "",
        category: String = "",
        description: String = "",
        shape: PillShape = .capsule,
        commonDosages: [String] = [],
        searchRank: Int = 0
    ) {
        self.id = id
        self.name = name
        self.genericName = genericName
        self.brandName = brandName
        self.category = category
        self.description = description
        self.shape = shape
        self.commonDosages = commonDosages
        self.searchRank = searchRank
    }
}

// MARK: - Drug Interaction

struct DrugInteraction: Identifiable {
    let id: UUID
    let drug1: String
    let drug2: String
    let severity: InteractionSeverity
    let description: String
    let recommendation: String
    
    init(
        id: UUID = UUID(),
        drug1: String,
        drug2: String,
        severity: InteractionSeverity,
        description: String,
        recommendation: String
    ) {
        self.id = id
        self.drug1 = drug1
        self.drug2 = drug2
        self.severity = severity
        self.description = description
        self.recommendation = recommendation
    }
}

// MARK: - Enums

enum DosageUnit: String, Codable, CaseIterable {
    case pills = "pills"
    case tablets = "tablets"
    case capsules = "capsules"
    case ml = "ml"
    case mg = "mg"
    case drops = "drops"
    case puffs = "puffs"
    case units = "units"
    case patches = "patches"
    
    var displayName: String {
        rawValue.capitalized
    }
    
    var icon: String {
        switch self {
        case .pills, .tablets, .capsules:
            return "pills.fill"
        case .ml:
            return "drop.fill"
        case .mg:
            return "scalemass.fill"
        case .drops:
            return "drop.fill"
        case .puffs:
            return "wind"
        case .units:
            return "syringe.fill"
        case .patches:
            return "bandage.fill"
        }
    }
}

enum MedicationFrequency: String, Codable, CaseIterable {
    case oneTime = "one_time"
    case daily = "daily"
    case twiceDaily = "twice_daily"
    case threeTimesDaily = "three_times_daily"
    case weekly = "weekly"
    case biweekly = "biweekly"
    case monthly = "monthly"
    case asNeeded = "as_needed"
    case custom = "custom"
    
    var displayName: String {
        switch self {
        case .oneTime: return "One Time"
        case .daily: return "Daily"
        case .twiceDaily: return "Twice Daily"
        case .threeTimesDaily: return "3x Daily"
        case .weekly: return "Weekly"
        case .biweekly: return "Bi-Weekly"
        case .monthly: return "Monthly"
        case .asNeeded: return "As Needed"
        case .custom: return "Custom"
        }
    }
    
    var icon: String {
        switch self {
        case .oneTime: return "1.circle.fill"
        case .daily: return "calendar"
        case .twiceDaily: return "2.circle.fill"
        case .threeTimesDaily: return "3.circle.fill"
        case .weekly: return "calendar.badge.clock"
        case .biweekly: return "calendar"
        case .monthly: return "calendar.circle"
        case .asNeeded: return "clock.arrow.circlepath"
        case .custom: return "slider.horizontal.3"
        }
    }
}

enum Weekday: Int, Codable, CaseIterable, Identifiable {
    case monday = 1
    case tuesday = 2
    case wednesday = 3
    case thursday = 4
    case friday = 5
    case saturday = 6
    case sunday = 7
    
    var id: Int { rawValue }
    
    var shortName: String {
        switch self {
        case .monday: return "Mon"
        case .tuesday: return "Tue"
        case .wednesday: return "Wed"
        case .thursday: return "Thu"
        case .friday: return "Fri"
        case .saturday: return "Sat"
        case .sunday: return "Sun"
        }
    }
    
    var singleLetter: String {
        switch self {
        case .monday: return "M"
        case .tuesday: return "T"
        case .wednesday: return "W"
        case .thursday: return "T"
        case .friday: return "F"
        case .saturday: return "S"
        case .sunday: return "S"
        }
    }
    
    var fullName: String {
        switch self {
        case .monday: return "Monday"
        case .tuesday: return "Tuesday"
        case .wednesday: return "Wednesday"
        case .thursday: return "Thursday"
        case .friday: return "Friday"
        case .saturday: return "Saturday"
        case .sunday: return "Sunday"
        }
    }
}

enum MedicationLogStatus: String, Codable, CaseIterable {
    case pending = "pending"
    case taken = "taken"
    case skipped = "skipped"
    case missed = "missed"
    
    var displayName: String {
        rawValue.capitalized
    }
    
    var icon: String {
        switch self {
        case .pending: return "clock.fill"
        case .taken: return "checkmark.circle.fill"
        case .skipped: return "xmark.circle.fill"
        case .missed: return "exclamationmark.circle.fill"
        }
    }
    
    var color: Color {
        switch self {
        case .pending: return .orange
        case .taken: return MedicationDesignSystem.Colors.brand50
        case .skipped: return .gray
        case .missed: return .red
        }
    }
}

enum MedicationColor: String, Codable, CaseIterable, Identifiable {
    case teal = "teal"
    case gray = "gray"
    case lightGray = "light_gray"
    case rose = "rose"
    case green = "green"
    case amber = "amber"
    case cyan = "cyan"
    case purple = "purple"
    case indigo = "indigo"
    case pink = "pink"
    
    var id: String { rawValue }
    
    var color: Color {
        switch self {
        case .teal: return Color(hex: "14B8A6")
        case .gray: return Color(hex: "4B5563")
        case .lightGray: return Color(hex: "E5E7EB")
        case .rose: return Color(hex: "F43F5E")
        case .green: return Color(hex: "10B981")
        case .amber: return Color(hex: "F59E0B")
        case .cyan: return Color(hex: "06B6D4")
        case .purple: return Color(hex: "A855F7")
        case .indigo: return Color(hex: "4F46E5")
        case .pink: return Color(hex: "DB2777")
        }
    }
}

enum PillShape: String, Codable, CaseIterable, Identifiable {
    case capsule = "capsule"
    case oval = "oval"
    case round = "round"
    case triangle = "triangle"
    case rectangle = "rectangle"
    case diamond = "diamond"
    
    var id: String { rawValue }
    
    var displayName: String {
        rawValue.capitalized
    }
}

enum InteractionSeverity: String, Codable, CaseIterable {
    case none = "none"
    case mild = "mild"
    case moderate = "moderate"
    case severe = "severe"
    case contraindicated = "contraindicated"
    
    var displayName: String {
        rawValue.capitalized
    }
    
    var color: Color {
        switch self {
        case .none: return .green
        case .mild: return .yellow
        case .moderate: return .orange
        case .severe: return .red
        case .contraindicated: return Color(hex: "7F1D1D")
        }
    }
    
    var icon: String {
        switch self {
        case .none: return "checkmark.circle.fill"
        case .mild: return "info.circle.fill"
        case .moderate: return "exclamationmark.triangle.fill"
        case .severe: return "exclamationmark.octagon.fill"
        case .contraindicated: return "xmark.octagon.fill"
        }
    }
}

// MARK: - Color Extension

extension Color {
    init(hex: String) {
        let hex = hex.trimmingCharacters(in: CharacterSet.alphanumerics.inverted)
        var int: UInt64 = 0
        Scanner(string: hex).scanHexInt64(&int)
        let a, r, g, b: UInt64
        switch hex.count {
        case 3: // RGB (12-bit)
            (a, r, g, b) = (255, (int >> 8) * 17, (int >> 4 & 0xF) * 17, (int & 0xF) * 17)
        case 6: // RGB (24-bit)
            (a, r, g, b) = (255, int >> 16, int >> 8 & 0xFF, int & 0xFF)
        case 8: // ARGB (32-bit)
            (a, r, g, b) = (int >> 24, int >> 16 & 0xFF, int >> 8 & 0xFF, int & 0xFF)
        default:
            (a, r, g, b) = (1, 1, 1, 0)
        }
        self.init(
            .sRGB,
            red: Double(r) / 255,
            green: Double(g) / 255,
            blue: Double(b) / 255,
            opacity: Double(a) / 255
        )
    }
}

// MARK: - Sample Data

extension DrugDatabaseItem {
    static let sampleDrugs: [DrugDatabaseItem] = [
        DrugDatabaseItem(
            name: "Atorvastatin",
            genericName: "Atorvastatin Calcium",
            brandName: "Lipitor",
            category: "Diabetes Management",
            description: "Used to lower cholesterol and reduce risk of heart disease",
            shape: .capsule,
            commonDosages: ["10mg", "20mg", "40mg", "80mg"],
            searchRank: 1
        ),
        DrugDatabaseItem(
            name: "Levothyroxine",
            genericName: "Levothyroxine Sodium",
            brandName: "Synthroid",
            category: "Thyroid",
            description: "Used to treat hypothyroidism",
            shape: .oval,
            commonDosages: ["25mcg", "50mcg", "75mcg", "100mcg"],
            searchRank: 2
        ),
        DrugDatabaseItem(
            name: "Metformin",
            genericName: "Metformin Hydrochloride",
            brandName: "Glucophage",
            category: "Diabetes",
            description: "Treat high blood sugar levels in type 2 diabetes",
            shape: .round,
            commonDosages: ["500mg", "850mg", "1000mg"],
            searchRank: 3
        ),
        DrugDatabaseItem(
            name: "Amoxicillin",
            genericName: "Amoxicillin Trihydrate",
            brandName: "Amoxil",
            category: "Antibiotic",
            description: "Used to treat bacterial infections",
            shape: .capsule,
            commonDosages: ["250mg", "500mg", "875mg"],
            searchRank: 4
        ),
        DrugDatabaseItem(
            name: "Lisinopril",
            genericName: "Lisinopril",
            brandName: "Prinivil",
            category: "Blood Pressure",
            description: "ACE inhibitor for high blood pressure",
            shape: .round,
            commonDosages: ["5mg", "10mg", "20mg", "40mg"],
            searchRank: 5
        ),
        DrugDatabaseItem(
            name: "Omeprazole",
            genericName: "Omeprazole Magnesium",
            brandName: "Prilosec",
            category: "Gastrointestinal",
            description: "Proton pump inhibitor for acid reflux",
            shape: .capsule,
            commonDosages: ["10mg", "20mg", "40mg"],
            searchRank: 6
        ),
        DrugDatabaseItem(
            name: "Escitalopram",
            genericName: "Escitalopram Oxalate",
            brandName: "Lexapro",
            category: "Mental Health",
            description: "SSRI antidepressant",
            shape: .triangle,
            commonDosages: ["5mg", "10mg", "20mg"],
            searchRank: 7
        ),
        DrugDatabaseItem(
            name: "Amlodipine",
            genericName: "Amlodipine Besylate",
            brandName: "Norvasc",
            category: "Blood Pressure",
            description: "Calcium channel blocker for hypertension",
            shape: .round,
            commonDosages: ["2.5mg", "5mg", "10mg"],
            searchRank: 8
        )
    ]
    
    static func drugsStartingWith(_ letter: Character) -> [DrugDatabaseItem] {
        sampleDrugs.filter { $0.name.uppercased().hasPrefix(String(letter).uppercased()) }
    }
    
    static func search(_ query: String) -> [DrugDatabaseItem] {
        guard !query.isEmpty else { return sampleDrugs }
        let lowercasedQuery = query.lowercased()
        return sampleDrugs.filter {
            $0.name.lowercased().contains(lowercasedQuery) ||
            $0.genericName.lowercased().contains(lowercasedQuery) ||
            $0.brandName.lowercased().contains(lowercasedQuery)
        }
    }
}

// MARK: - Sample Interactions

extension DrugInteraction {
    static let sampleInteractions: [DrugInteraction] = [
        DrugInteraction(
            drug1: "Metformin",
            drug2: "Alcohol",
            severity: .moderate,
            description: "Alcohol can increase the risk of lactic acidosis when taken with metformin.",
            recommendation: "Limit alcohol consumption while taking metformin."
        ),
        DrugInteraction(
            drug1: "Lisinopril",
            drug2: "Potassium Supplements",
            severity: .moderate,
            description: "ACE inhibitors can increase potassium levels, which may be dangerous with supplements.",
            recommendation: "Monitor potassium levels regularly."
        ),
        DrugInteraction(
            drug1: "Atorvastatin",
            drug2: "Grapefruit Juice",
            severity: .mild,
            description: "Grapefruit can increase the concentration of statins in your blood.",
            recommendation: "Avoid large amounts of grapefruit juice."
        )
    ]
}

