//
//  MedicationView.swift
//  diabete- care
//
//  Main Medication View - Entry point for medication management
//

import SwiftUI
import SwiftData

struct MedicationView: View {
    @Query private var medications: [Medication]
    
    var body: some View {
        NavigationStack {
            Group {
                if medications.isEmpty {
                    MedicationEmptyStateView()
                } else {
                    MedicationHomeView()
                }
            }
        }
    }
}

// MARK: - Preview

#Preview {
    MedicationView()
        .modelContainer(for: [Medication.self, MedicationLog.self, MedicationReminder.self], inMemory: true)
}

