//
//  diabete__careApp.swift
//  diabete- care
//
//  Created by chaitanya on 10/12/25.
//

import SwiftUI
import SwiftData

@main
struct diabete__careApp: App {
    var sharedModelContainer: ModelContainer = {
        let schema = Schema([
            Item.self,
            // Nutrition Models for Food Screen
            FoodItem.self,
            NutritionMealEntry.self,
            DailyNutritionGoal.self,
            // Medication Models for Medication Management
            Medication.self,
            MedicationLog.self,
            MedicationReminder.self,
            // Home Screen Card Models
            FootHealthCheck.self,
            SymptomLog.self,
            KetoneReading.self,
            ScheduledMealEntry.self,
            DailyCarbBudget.self,
            // New Premium Card Models
            InsulinDose.self,
            ActivitySession.self,
            SleepSession.self,
            HydrationLog.self,
            StressMoodLog.self,
        ])
        let modelConfiguration = ModelConfiguration(schema: schema, isStoredInMemoryOnly: false)

        do {
            return try ModelContainer(for: schema, configurations: [modelConfiguration])
        } catch {
            fatalError("Could not create ModelContainer: \(error)")
        }
    }()

    var body: some Scene {
        WindowGroup {
            ContentView()
        }
        .modelContainer(sharedModelContainer)
    }
}
