//
//  TimelineEventModel.swift
//  diabete- care
//
//  Timeline River - Unified Event Model
//  
//  Supports: Glucose readings, Meals, Medications, Exercise
//  Used by TimelineRiverView for the curved river timeline
//

import SwiftUI
import Foundation
import Combine
import UIKit

// MARK: - Meal Type Enum

enum MealType: String, CaseIterable, Identifiable {
    case breakfast = "Breakfast"
    case lunch = "Lunch"
    case dinner = "Dinner"
    case snack = "Snack"
    
    var id: String { rawValue }
    
    var icon: String {
        switch self {
        case .breakfast: return "cup.and.saucer.fill"
        case .lunch: return "fork.knife"
        case .dinner: return "moon.stars.fill"
        case .snack: return "carrot.fill"
        }
    }
    
    var color: Color {
        DesignSystem.Colors.teal
    }
}

// MARK: - Meal Entry Model

struct MealEntry: Identifiable {
    let id: UUID
    let name: String
    let mealType: MealType
    let timestamp: Date
    let calories: Int?
    let notes: String?
    
    init(
        id: UUID = UUID(),
        name: String,
        mealType: MealType,
        timestamp: Date = Date(),
        calories: Int? = nil,
        notes: String? = nil
    ) {
        self.id = id
        self.name = name
        self.mealType = mealType
        self.timestamp = timestamp
        self.calories = calories
        self.notes = notes
    }
}

// MARK: - Medication Entry Model

struct MedicationEntry: Identifiable {
    let id: UUID
    let name: String
    let dosage: Int
    let unit: String
    let timestamp: Date
    let notes: String?
    
    init(
        id: UUID = UUID(),
        name: String,
        dosage: Int,
        unit: String = "units",
        timestamp: Date = Date(),
        notes: String? = nil
    ) {
        self.id = id
        self.name = name
        self.dosage = dosage
        self.unit = unit
        self.timestamp = timestamp
        self.notes = notes
    }
    
    var formattedDosage: String {
        "\(dosage) \(unit)"
    }
}

// MARK: - Exercise Entry Model

struct ExerciseEntry: Identifiable {
    let id: UUID
    let type: String
    let duration: Int // minutes
    let timestamp: Date
    let notes: String?
    
    init(
        id: UUID = UUID(),
        type: String,
        duration: Int,
        timestamp: Date = Date(),
        notes: String? = nil
    ) {
        self.id = id
        self.type = type
        self.duration = duration
        self.timestamp = timestamp
        self.notes = notes
    }
    
    var formattedDuration: String {
        if duration >= 60 {
            let hours = duration / 60
            let mins = duration % 60
            return mins > 0 ? "\(hours)h \(mins)m" : "\(hours)h"
        }
        return "\(duration) min"
    }
}

// MARK: - Timeline Event Type

enum TimelineEventType {
    case glucose(value: Int, context: MealContext)
    case meal(name: String, type: MealType)
    case medication(name: String, dosage: Int, unit: String)
    case exercise(type: String, duration: Int)
    
    var icon: String {
        switch self {
        case .glucose: return "drop.fill"
        case .meal(_, let type): return type.icon
        case .medication: return "pills.fill"
        case .exercise: return "figure.run"
        }
    }
    
    var label: String {
        switch self {
        case .glucose(let value, _):
            return "\(value) mg/dL"
        case .meal(let name, _):
            return name
        case .medication(let name, let dosage, let unit):
            return "\(name) \(dosage)\(unit)"
        case .exercise(let type, let duration):
            return "\(type) • \(duration)min"
        }
    }
    
    var color: Color {
        switch self {
        case .glucose(let value, _):
            return GlucoseRange.color(for: value)
        case .meal:
            return DesignSystem.Colors.teal
        case .medication:
            return DesignSystem.Colors.blue
        case .exercise:
            return DesignSystem.Colors.glucoseHigh
        }
    }
    
    var isGlucose: Bool {
        if case .glucose = self { return true }
        return false
    }
    
    var isCritical: Bool {
        if case .glucose(let value, _) = self {
            return value < 70 || value > 250
        }
        return false
    }
}

// MARK: - Timeline Event

struct TimelineEvent: Identifiable {
    let id: UUID
    let timestamp: Date
    let type: TimelineEventType
    var isHighlighted: Bool
    
    init(
        id: UUID = UUID(),
        timestamp: Date,
        type: TimelineEventType,
        isHighlighted: Bool = false
    ) {
        self.id = id
        self.timestamp = timestamp
        self.type = type
        self.isHighlighted = isHighlighted
    }
    
    var timeString: String {
        let formatter = DateFormatter()
        formatter.dateFormat = "h:mm a"
        return formatter.string(from: timestamp)
    }
    
    var hourLabel: String {
        let formatter = DateFormatter()
        formatter.dateFormat = "h a"
        return formatter.string(from: timestamp).lowercased()
    }
    
    var accessibilityDescription: String {
        let timeFormatter = DateFormatter()
        timeFormatter.dateStyle = .none
        timeFormatter.timeStyle = .short
        let timeString = timeFormatter.string(from: timestamp)
        
        switch type {
        case .glucose(let value, let context):
            let status = GlucoseRange.label(for: value)
            return "Glucose reading at \(timeString), \(value) milligrams per deciliter, \(status), \(context.rawValue)"
        case .meal(let name, let type):
            return "\(type.rawValue) at \(timeString), \(name)"
        case .medication(let name, let dosage, let unit):
            return "Medication at \(timeString), \(name), \(dosage) \(unit)"
        case .exercise(let type, let duration):
            return "Exercise at \(timeString), \(type), \(duration) minutes"
        }
    }
}

// MARK: - Timeline Data Manager

class TimelineDataManager: ObservableObject {
    @Published var todayEvents: [TimelineEvent] = []
    
    private let glucoseManager = GlucoseDataManager.shared
    private var cancellables = Set<AnyCancellable>()
    
    init() {
        loadSampleData()
        syncWithGlucoseManager()
        
        // Observe glucose readings changes
        glucoseManager.$readings
            .sink { [weak self] readings in
                self?.syncGlucoseEvents(from: readings)
            }
            .store(in: &cancellables)
    }
    
    // MARK: - Sync with Glucose Manager
    
    private func syncWithGlucoseManager() {
        syncGlucoseEvents(from: glucoseManager.readings)
    }
    
    private func syncGlucoseEvents(from readings: [GlucoseReading]) {
        let calendar = Calendar.current
        let today = Date()
        
        // Remove old glucose events
        todayEvents.removeAll { event in
            if case .glucose = event.type {
                return true
            }
            return false
        }
        
        // Add current glucose readings from today
        for reading in readings {
            if calendar.isDateInToday(reading.timestamp) {
                addGlucoseEvent(from: reading)
            }
        }
        
        // Sort events by timestamp
        todayEvents.sort { $0.timestamp < $1.timestamp }
    }
    
    private func addGlucoseEvent(from reading: GlucoseReading) {
        // Check if event already exists (avoid duplicates)
        let existingEvent = todayEvents.first { event in
            if case .glucose(let value, let context) = event.type {
                return value == reading.value &&
                       context == reading.mealContext &&
                       abs(event.timestamp.timeIntervalSince(reading.timestamp)) < 60 // Within 1 minute
            }
            return false
        }
        
        guard existingEvent == nil else { return }
        
        let event = TimelineEvent(
            timestamp: reading.timestamp,
            type: .glucose(value: reading.value, context: reading.mealContext)
        )
        
        todayEvents.append(event)
    }
    
    // MARK: - Sample Data Generation
    
    func loadSampleData() {
        let calendar = Calendar.current
        let now = Date()
        let startOfDay = calendar.startOfDay(for: now)
        
        var events: [TimelineEvent] = []
        
        // 6:00 AM - Fasting glucose
        if let time = calendar.date(byAdding: .hour, value: 6, to: startOfDay) {
            events.append(TimelineEvent(
                timestamp: time,
                type: .glucose(value: 98, context: .fasting)
            ))
        }
        
        // 7:30 AM - Breakfast
        if let time = calendar.date(byAdding: .minute, value: 450, to: startOfDay) {
            events.append(TimelineEvent(
                timestamp: time,
                type: .meal(name: "Oatmeal & Fruit", type: .breakfast)
            ))
        }
        
        // 8:00 AM - Morning medication
        if let time = calendar.date(byAdding: .hour, value: 8, to: startOfDay) {
            events.append(TimelineEvent(
                timestamp: time,
                type: .medication(name: "Metformin", dosage: 500, unit: "mg")
            ))
        }
        
        // 10:00 AM - Post-breakfast glucose
        if let time = calendar.date(byAdding: .hour, value: 10, to: startOfDay) {
            events.append(TimelineEvent(
                timestamp: time,
                type: .glucose(value: 142, context: .postBreakfast)
            ))
        }
        
        // 12:30 PM - Lunch
        if let time = calendar.date(byAdding: .minute, value: 750, to: startOfDay) {
            events.append(TimelineEvent(
                timestamp: time,
                type: .meal(name: "Grilled Chicken Salad", type: .lunch)
            ))
        }
        
        // 1:00 PM - Insulin
        if let time = calendar.date(byAdding: .hour, value: 13, to: startOfDay) {
            events.append(TimelineEvent(
                timestamp: time,
                type: .medication(name: "NovoRapid", dosage: 8, unit: "u")
            ))
        }
        
        // 3:00 PM - Afternoon glucose
        if let time = calendar.date(byAdding: .hour, value: 15, to: startOfDay) {
            events.append(TimelineEvent(
                timestamp: time,
                type: .glucose(value: 118, context: .postLunch)
            ))
        }
        
        // 4:30 PM - Exercise
        if let time = calendar.date(byAdding: .minute, value: 990, to: startOfDay) {
            events.append(TimelineEvent(
                timestamp: time,
                type: .exercise(type: "Walking", duration: 30)
            ))
        }
        
        // Filter events to only show those before current time
        let currentHour = calendar.component(.hour, from: now)
        todayEvents = events.filter { event in
            let eventHour = calendar.component(.hour, from: event.timestamp)
            return eventHour <= currentHour + 1
        }.sorted { $0.timestamp < $1.timestamp }
    }
    
    // MARK: - Stability Calculation
    
    func calculateGlucoseStability() -> CGFloat {
        let glucoseValues = todayEvents.compactMap { event -> Int? in
            if case .glucose(let value, _) = event.type {
                return value
            }
            return nil
        }
        
        guard glucoseValues.count >= 2 else { return 0.1 } // Default stable
        
        let mean = Double(glucoseValues.reduce(0, +)) / Double(glucoseValues.count)
        let variance = glucoseValues.map { pow(Double($0) - mean, 2) }.reduce(0, +) / Double(glucoseValues.count)
        let stdDev = sqrt(variance)
        let coefficientOfVariation = stdDev / mean
        
        // Normalize to 0.0 (stable) - 0.3 (volatile)
        return min(0.3, max(0.0, CGFloat(coefficientOfVariation)))
    }
    
    // MARK: - Add Events
    
    func addGlucoseReading(value: Int, context: MealContext) {
        let event = TimelineEvent(
            timestamp: Date(),
            type: .glucose(value: value, context: context)
        )
        todayEvents.append(event)
        todayEvents.sort { $0.timestamp < $1.timestamp }
    }
    
    func addMeal(name: String, type: MealType) {
        let event = TimelineEvent(
            timestamp: Date(),
            type: .meal(name: name, type: type)
        )
        todayEvents.append(event)
        todayEvents.sort { $0.timestamp < $1.timestamp }
    }
    
    func addMedication(name: String, dosage: Int, unit: String) {
        let event = TimelineEvent(
            timestamp: Date(),
            type: .medication(name: name, dosage: dosage, unit: unit)
        )
        todayEvents.append(event)
        todayEvents.sort { $0.timestamp < $1.timestamp }
    }
}

// MARK: - Time of Day Helper

enum TimeOfDay {
    case dawn      // 6am - 9am
    case midday    // 9am - 3pm
    case dusk      // 3pm - 6pm
    case evening   // 6pm - 9pm
    case night     // 9pm - 6am
    
    static func current(for date: Date = Date()) -> TimeOfDay {
        let hour = Calendar.current.component(.hour, from: date)
        switch hour {
        case 6..<9: return .dawn
        case 9..<15: return .midday
        case 15..<18: return .dusk
        case 18..<21: return .evening
        default: return .night
        }
    }
    
    var gradientColors: [Color] {
        switch self {
        case .dawn:
            return [
                Color(red: 0.4, green: 0.49, blue: 0.92),  // #667EEA
                Color(red: 0.66, green: 0.71, blue: 0.94) // #A8B4F0
            ]
        case .midday:
            return [
                Color(red: 0.30, green: 0.63, blue: 0.94), // #4CA1F0
                Color(red: 0.48, green: 0.77, blue: 1.0)  // #7BC4FF
            ]
        case .dusk:
            return [
                Color(red: 1.0, green: 0.6, blue: 0.4),   // #FF9966
                Color(red: 1.0, green: 0.49, blue: 0.58) // #FF7E94
            ]
        case .evening:
            return [
                Color(red: 0.29, green: 0.31, blue: 0.41), // #4A4E69
                Color(red: 0.42, green: 0.44, blue: 0.58) // #6B7094
            ]
        case .night:
            return [
                Color(red: 0.15, green: 0.15, blue: 0.25),
                Color(red: 0.25, green: 0.25, blue: 0.35)
            ]
        }
    }
}
