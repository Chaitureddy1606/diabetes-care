//
//  GlucoseDataManager.swift
//  diabete- care
//
//  Shared Glucose Data Manager
//  Provides centralized glucose data that updates across all views
//

import SwiftUI
import Combine
import Foundation
import UIKit

// MARK: - Glucose Data Manager

final class GlucoseDataManager: ObservableObject {
    static let shared = GlucoseDataManager()
    
    // Published properties that trigger UI updates
    @Published var currentGlucose: Int = 142
    @Published var glucoseTrend: GlucoseTrend = .stable
    @Published var lastGlucoseUpdate: Date = Date().addingTimeInterval(-120)
    @Published var glucoseChange: Int = 12
    @Published var readings: [GlucoseReading] = []
    
    private let storageKey = "glucose_readings_v1"
    
    private init() {
        loadPersistedData()
    }
    
    // MARK: - Public Methods
    
    /// Log a new glucose reading and update all dependent views
    func logReading(value: Int, context: MealContext, time: Date, notes: String? = nil) {
        let reading = GlucoseReading(
            value: value,
            mealContext: context,
            timestamp: time,
            notes: notes
        )
        
        // Insert at beginning (most recent first)
        readings.insert(reading, at: 0)
        
        // Update current glucose
        currentGlucose = value
        lastGlucoseUpdate = time
        
        // Calculate trend and change
        calculateGlucoseTrend()
        
        // Persist data
        persistData()
        
        // Haptic feedback
        let generator = UINotificationFeedbackGenerator()
        generator.notificationOccurred(.success)
        
        // Post notification for any other observers
        NotificationCenter.default.post(
            name: .glucoseReadingLogged,
            object: nil,
            userInfo: ["reading": reading]
        )
    }
    
    /// Calculate glucose trend based on recent readings
    func calculateGlucoseTrend() {
        guard readings.count >= 2 else {
            glucoseTrend = .stable
            glucoseChange = 0
            return
        }
        
        let current = readings[0].value
        let previous = readings[1].value
        let change = current - previous
        
        glucoseChange = change
        
        switch change {
        case 20...:
            glucoseTrend = .risingFast
        case 10..<20:
            glucoseTrend = .rising
        case -10..<10:
            glucoseTrend = .stable
        case -20..<(-10):
            glucoseTrend = .falling
        default:
            glucoseTrend = .fallingFast
        }
    }
    
    /// Get the most recent reading
    var latestReading: GlucoseReading? {
        readings.first
    }
    
    /// Get readings for a specific date range
    func readings(in range: ClosedRange<Date>) -> [GlucoseReading] {
        readings.filter { range.contains($0.timestamp) }
    }
    
    /// Reset all readings (for testing purposes)
    func resetAllReadings() {
        readings.removeAll()
        currentGlucose = 100
        glucoseTrend = .stable
        glucoseChange = 0
        lastGlucoseUpdate = Date()
        
        // Clear persisted data
        UserDefaults.standard.removeObject(forKey: storageKey)
        UserDefaults.standard.removeObject(forKey: "current_glucose")
        UserDefaults.standard.removeObject(forKey: "last_glucose_update")
        UserDefaults.standard.removeObject(forKey: "glucose_change")
        
        // Post notification
        NotificationCenter.default.post(
            name: .glucoseReadingsReset,
            object: nil
        )
    }
    
    // MARK: - Persistence
    
    private func persistData() {
        // Persist readings
        let codableReadings = readings.map { CodableGlucoseReading(from: $0) }
        if let encoded = try? JSONEncoder().encode(codableReadings) {
            UserDefaults.standard.set(encoded, forKey: storageKey)
        }
        
        // Persist current state
        UserDefaults.standard.set(currentGlucose, forKey: "current_glucose")
        UserDefaults.standard.set(lastGlucoseUpdate, forKey: "last_glucose_update")
        UserDefaults.standard.set(glucoseChange, forKey: "glucose_change")
    }
    
    private func loadPersistedData() {
        // Load readings
        if let data = UserDefaults.standard.data(forKey: storageKey),
           let decoded = try? JSONDecoder().decode([CodableGlucoseReading].self, from: data) {
            readings = decoded.map { $0.toGlucoseReading() }
        } else {
            // Load sample data if no persisted data
            loadSampleData()
        }
        
        // Load current state
        if let savedGlucose = UserDefaults.standard.object(forKey: "current_glucose") as? Int {
            currentGlucose = savedGlucose
        }
        
        if let savedDate = UserDefaults.standard.object(forKey: "last_glucose_update") as? Date {
            lastGlucoseUpdate = savedDate
        }
        
        if let savedChange = UserDefaults.standard.object(forKey: "glucose_change") as? Int {
            glucoseChange = savedChange
        }
        
        // Recalculate trend
        calculateGlucoseTrend()
    }
    
    private func loadSampleData() {
        // Sample data for demonstration
        let now = Date()
        readings = [
            GlucoseReading(value: 118, mealContext: .postLunch, timestamp: now.addingTimeInterval(-3600), notes: nil),
            GlucoseReading(value: 142, mealContext: .postBreakfast, timestamp: now.addingTimeInterval(-7200), notes: nil),
            GlucoseReading(value: 98, mealContext: .fasting, timestamp: now.addingTimeInterval(-10800), notes: nil),
            GlucoseReading(value: 125, mealContext: .postDinner, timestamp: now.addingTimeInterval(-86400), notes: nil),
            GlucoseReading(value: 110, mealContext: .preLunch, timestamp: now.addingTimeInterval(-90000), notes: nil)
        ]
        
        if let latest = readings.first {
            currentGlucose = latest.value
            lastGlucoseUpdate = latest.timestamp
        }
        
        calculateGlucoseTrend()
    }
}

// MARK: - Notification Names

extension Notification.Name {
    static let glucoseReadingLogged = Notification.Name("glucoseReadingLogged")
    static let glucoseReadingsReset = Notification.Name("glucoseReadingsReset")
}

// MARK: - GlucoseReading Codable Support

struct CodableGlucoseReading: Codable {
    let id: String
    let value: Int
    let mealContext: String
    let timestamp: Date
    let notes: String?
    
    init(from reading: GlucoseReading) {
        self.id = reading.id.uuidString
        self.value = reading.value
        self.mealContext = reading.mealContext.rawValue
        self.timestamp = reading.timestamp
        self.notes = reading.notes
    }
    
    func toGlucoseReading() -> GlucoseReading {
        GlucoseReading(
            value: value,
            mealContext: MealContext(rawValue: mealContext) ?? .fasting,
            timestamp: timestamp,
            notes: notes
        )
    }
}
