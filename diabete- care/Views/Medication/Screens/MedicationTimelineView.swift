//
//  MedicationTimelineView.swift
//  diabete- care
//
//  All-Time Medication Timeline with Multi-Medication Tracking
//

import SwiftUI
import SwiftData

struct MedicationTimelineView: View {
    @Environment(\.dismiss) private var dismiss
    @Environment(\.modelContext) private var modelContext
    @Query private var medications: [Medication]
    @Query private var medicationLogs: [MedicationLog]
    
    @State private var selectedPeriod: TimelinePeriod = .monthly
    @State private var showAddMedication = false
    
    var body: some View {
        VStack(spacing: 0) {
            // Header
            timelineHeader
            
            ScrollView {
                VStack(spacing: MedicationDesignSystem.Spacing.section) {
                    // Legend and Period Picker
                    legendSection
                    
                    // Timeline Grid
                    timelineGrid
                }
                .padding(.vertical, MedicationDesignSystem.Spacing.lg)
            }
        }
        .background(MedicationDesignSystem.Colors.screenBackground)
        .navigationBarHidden(true)
        .sheet(isPresented: $showAddMedication) {
            MedicationSearchSheet()
                .presentationDetents([.large])
                .presentationDragIndicator(.visible)
        }
    }
    
    // MARK: - Header
    
    private var timelineHeader: some View {
        VStack(spacing: 0) {
            HStack {
                Button(action: { dismiss() }) {
                    Image(systemName: "chevron.left")
                        .font(.system(size: 18, weight: .semibold))
                        .foregroundColor(MedicationDesignSystem.Colors.textPrimary)
                }
                
                Spacer()
                
                Text("\(totalMedicationsConsumed) Medications")
                    .font(MedicationDesignSystem.Typography.headingSmBold)
                    .foregroundColor(MedicationDesignSystem.Colors.textPrimary)
                
                Spacer()
                
                Color.clear.frame(width: 24, height: 24)
            }
            .padding(.horizontal, MedicationDesignSystem.Spacing.xl)
            .padding(.vertical, MedicationDesignSystem.Spacing.lg)
            
            Text("Total consumed all time")
                .font(MedicationDesignSystem.Typography.textSmRegular)
                .foregroundColor(MedicationDesignSystem.Colors.textSecondary)
                .padding(.bottom, MedicationDesignSystem.Spacing.lg)
        }
    }
    
    // MARK: - Legend Section
    
    private var legendSection: some View {
        HStack {
            // Medication Legend
            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: MedicationDesignSystem.Spacing.xl) {
                    ForEach(medications.prefix(4)) { medication in
                        HStack(spacing: MedicationDesignSystem.Spacing.sm) {
                            Circle()
                                .fill(medication.color.color)
                                .frame(width: 10, height: 10)
                            
                            Text(medication.displayName)
                                .font(MedicationDesignSystem.Typography.textXsRegular)
                                .foregroundColor(MedicationDesignSystem.Colors.textSecondary)
                        }
                    }
                }
            }
            
            Spacer()
            
            // Period Picker
            Menu {
                ForEach(TimelinePeriod.allCases, id: \.self) { period in
                    Button(action: { selectedPeriod = period }) {
                        HStack {
                            Text(period.rawValue)
                            if selectedPeriod == period {
                                Image(systemName: "checkmark")
                            }
                        }
                    }
                }
            } label: {
                HStack(spacing: MedicationDesignSystem.Spacing.sm) {
                    Image(systemName: "calendar")
                        .font(.system(size: 12))
                    Text(selectedPeriod.rawValue)
                        .font(MedicationDesignSystem.Typography.textSmMedium)
                    Image(systemName: "chevron.down")
                        .font(.system(size: 10))
                }
                .foregroundColor(MedicationDesignSystem.Colors.textSecondary)
                .padding(.horizontal, 12)
                .padding(.vertical, 8)
                .background(MedicationDesignSystem.Colors.screenBackground)
                .clipShape(RoundedRectangle(cornerRadius: 8))
                .overlay(
                    RoundedRectangle(cornerRadius: 8)
                        .stroke(MedicationDesignSystem.Colors.gray20, lineWidth: 1)
                )
            }
        }
        .padding(.horizontal, MedicationDesignSystem.Spacing.xl)
    }
    
    // MARK: - Timeline Grid
    
    private var timelineGrid: some View {
        VStack(spacing: 0) {
            ForEach(timelineDates, id: \.self) { date in
                TimelineRow(
                    date: date,
                    medications: medications,
                    logs: logsForDate(date)
                )
            }
        }
        .padding(.horizontal, MedicationDesignSystem.Spacing.xl)
    }
    
    // MARK: - Computed Properties
    
    private var totalMedicationsConsumed: Int {
        medicationLogs.filter { $0.status == .taken }.count
    }
    
    private var timelineDates: [Date] {
        let calendar = Calendar.current
        let today = Date()
        
        switch selectedPeriod {
        case .weekly:
            return (0..<7).compactMap { calendar.date(byAdding: .day, value: -$0, to: today) }
        case .monthly:
            return (0..<14).compactMap { calendar.date(byAdding: .day, value: -$0, to: today) }
        case .yearly:
            return (0..<30).compactMap { calendar.date(byAdding: .day, value: -$0, to: today) }
        }
    }
    
    private func logsForDate(_ date: Date) -> [MedicationLog] {
        let calendar = Calendar.current
        return medicationLogs.filter { log in
            calendar.isDate(log.scheduledTime, inSameDayAs: date)
        }
    }
}

// MARK: - Timeline Period

enum TimelinePeriod: String, CaseIterable {
    case weekly = "Weekly"
    case monthly = "Monthly"
    case yearly = "Yearly"
}

// MARK: - Timeline Row

struct TimelineRow: View {
    let date: Date
    let medications: [Medication]
    let logs: [MedicationLog]
    
    private var dateString: String {
        let formatter = DateFormatter()
        formatter.dateFormat = "MMM d"
        return formatter.string(from: date)
    }
    
    private var isToday: Bool {
        Calendar.current.isDateInToday(date)
    }
    
    var body: some View {
        HStack(spacing: MedicationDesignSystem.Spacing.xl) {
            // Date label
            Text(dateString)
                .font(MedicationDesignSystem.Typography.textSmMedium)
                .foregroundColor(isToday ? MedicationDesignSystem.Colors.brand50 : MedicationDesignSystem.Colors.textSecondary)
                .frame(width: 50, alignment: .leading)
            
            // Status indicators for each medication
            HStack(spacing: MedicationDesignSystem.Spacing.xl) {
                ForEach(medications.prefix(4)) { medication in
                    let status = statusForMedication(medication)
                    MedicationStatusIndicator(
                        status: status,
                        color: medication.color.color
                    )
                }
            }
            
            Spacer()
        }
        .padding(.vertical, MedicationDesignSystem.Spacing.lg)
        .background(
            isToday ? MedicationDesignSystem.Colors.brand5 : Color.clear
        )
        .overlay(
            Rectangle()
                .fill(MedicationDesignSystem.Colors.gray10)
                .frame(height: 1),
            alignment: .bottom
        )
    }
    
    private func statusForMedication(_ medication: Medication) -> TimelineStatus {
        let medicationLogs = logs.filter { $0.medication?.id == medication.id }
        
        if medicationLogs.isEmpty {
            return date > Date() ? .future : .missed
        }
        
        let hasTaken = medicationLogs.contains { $0.status == .taken }
        let hasSkipped = medicationLogs.contains { $0.status == .skipped }
        
        if hasTaken && hasSkipped { return .partial }
        if hasTaken { return .taken }
        if hasSkipped { return .skipped }
        
        return .none
    }
}

// MARK: - Timeline Status

enum TimelineStatus {
    case none
    case taken
    case skipped
    case partial
    case missed
    case future
}

// MARK: - Medication Status Indicator

struct MedicationStatusIndicator: View {
    let status: TimelineStatus
    let color: Color
    
    var body: some View {
        ZStack {
            Circle()
                .fill(backgroundColor)
                .frame(width: 28, height: 28)
            
            switch status {
            case .taken:
                Image(systemName: "checkmark")
                    .font(.system(size: 12, weight: .bold))
                    .foregroundColor(color)
            case .skipped, .missed:
                Image(systemName: "xmark")
                    .font(.system(size: 10, weight: .bold))
                    .foregroundColor(Color(hex: "EF4444"))
            case .partial:
                Image(systemName: "minus")
                    .font(.system(size: 12, weight: .bold))
                    .foregroundColor(Color(hex: "F59E0B"))
            case .future:
                Circle()
                    .stroke(MedicationDesignSystem.Colors.gray30, lineWidth: 1)
                    .frame(width: 24, height: 24)
            case .none:
                Circle()
                    .stroke(MedicationDesignSystem.Colors.gray20, lineWidth: 1)
                    .frame(width: 24, height: 24)
            }
        }
    }
    
    private var backgroundColor: Color {
        switch status {
        case .taken: return color.opacity(0.2)
        case .skipped, .missed: return Color(hex: "EF4444").opacity(0.1)
        case .partial: return Color(hex: "F59E0B").opacity(0.1)
        default: return Color.clear
        }
    }
}

// MARK: - Preview

#Preview {
    NavigationStack {
        MedicationTimelineView()
            .modelContainer(for: [Medication.self, MedicationLog.self, MedicationReminder.self], inMemory: true)
    }
}

