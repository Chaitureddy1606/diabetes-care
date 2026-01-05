//
//  MedicationReminderListView.swift
//  diabete- care
//
//  Medication Reminder Management Screen
//

import SwiftUI
import SwiftData

struct MedicationReminderListView: View {
    @Environment(\.dismiss) private var dismiss
    @Environment(\.modelContext) private var modelContext
    @Query private var medications: [Medication]
    
    @State private var showAddReminder = false
    @State private var selectedMedication: Medication?
    
    private var activeReminders: [Medication] {
        medications.filter { $0.isReminderEnabled }
    }
    
    private var inactiveReminders: [Medication] {
        medications.filter { !$0.isReminderEnabled }
    }
    
    var body: some View {
        VStack(spacing: 0) {
            // Top Navigation
            MedicationTopNav(
                title: "Drug Reminder",
                showBackButton: true,
                showRightIcon: true,
                rightIcon: "plus",
                onBack: { dismiss() },
                onRightAction: { showAddReminder = true }
            )
            
            ScrollView {
                VStack(spacing: MedicationDesignSystem.Spacing.section) {
                    // Header
                    headerSection
                    
                    // Active Reminders
                    if !activeReminders.isEmpty {
                        activeRemindersSection
                    }
                    
                    // Inactive Reminders
                    if !inactiveReminders.isEmpty {
                        inactiveRemindersSection
                    }
                    
                    // Empty State
                    if medications.isEmpty {
                        emptyState
                    }
                    
                    // Tips Section
                    tipsSection
                }
                .padding(.horizontal, MedicationDesignSystem.Spacing.xl)
                .padding(.vertical, MedicationDesignSystem.Spacing.xxl)
            }
        }
        .background(MedicationDesignSystem.Colors.screenBackground)
        .navigationBarHidden(true)
        .sheet(isPresented: $showAddReminder) {
            AddReminderSheet()
        }
        .sheet(item: $selectedMedication) { medication in
            EditReminderSheet(medication: medication)
        }
    }
    
    // MARK: - Header Section
    
    private var headerSection: some View {
        HStack {
            VStack(alignment: .leading, spacing: MedicationDesignSystem.Spacing.sm) {
                Text("\(activeReminders.count)")
                    .font(MedicationDesignSystem.Typography.headingSmBold)
                    .foregroundColor(MedicationDesignSystem.Colors.textPrimary)
                
                Text("Active Reminders")
                    .font(MedicationDesignSystem.Typography.textMdMedium)
                    .foregroundColor(MedicationDesignSystem.Colors.textSecondary)
            }
            
            Spacer()
            
            // Quick Stats
            HStack(spacing: MedicationDesignSystem.Spacing.xl) {
                StatPill(value: "\(medications.count)", label: "Total")
                StatPill(value: "\(inactiveReminders.count)", label: "Paused")
            }
        }
        .padding(MedicationDesignSystem.Spacing.xl)
        .medicationCard()
    }
    
    // MARK: - Active Reminders Section
    
    private var activeRemindersSection: some View {
        VStack(alignment: .leading, spacing: MedicationDesignSystem.Spacing.lg) {
            MedicationSectionHeader(title: "Active", showSeeAll: false)
            
            VStack(spacing: MedicationDesignSystem.Spacing.md) {
                ForEach(activeReminders) { medication in
                    ReminderListRow(
                        medication: medication,
                        onToggle: { toggleReminder(for: medication) },
                        onTap: { selectedMedication = medication }
                    )
                }
            }
        }
    }
    
    // MARK: - Inactive Reminders Section
    
    private var inactiveRemindersSection: some View {
        VStack(alignment: .leading, spacing: MedicationDesignSystem.Spacing.lg) {
            MedicationSectionHeader(title: "Paused", showSeeAll: false)
            
            VStack(spacing: MedicationDesignSystem.Spacing.md) {
                ForEach(inactiveReminders) { medication in
                    ReminderListRow(
                        medication: medication,
                        onToggle: { toggleReminder(for: medication) },
                        onTap: { selectedMedication = medication }
                    )
                }
            }
        }
    }
    
    // MARK: - Empty State
    
    private var emptyState: some View {
        VStack(spacing: MedicationDesignSystem.Spacing.xl) {
            Image(systemName: "bell.slash.fill")
                .font(.system(size: 48, weight: .light))
                .foregroundColor(MedicationDesignSystem.Colors.gray40)
            
            Text("No Reminders Set")
                .font(MedicationDesignSystem.Typography.textMdSemiBold)
                .foregroundColor(MedicationDesignSystem.Colors.textPrimary)
            
            Text("Add medications and enable reminders to never miss a dose.")
                .font(MedicationDesignSystem.Typography.textSmRegular)
                .foregroundColor(MedicationDesignSystem.Colors.textSecondary)
                .multilineTextAlignment(.center)
            
            Button(action: { showAddReminder = true }) {
                HStack(spacing: MedicationDesignSystem.Spacing.md) {
                    Image(systemName: "plus")
                        .font(.system(size: 14, weight: .semibold))
                    
                    Text("Add Medication")
                        .font(MedicationDesignSystem.Typography.textSmSemiBold)
                }
                .foregroundColor(.white)
                .padding(.horizontal, 20)
                .padding(.vertical, 12)
                .background(MedicationDesignSystem.Colors.brand50)
                .clipShape(RoundedRectangle(cornerRadius: MedicationDesignSystem.CornerRadius.xLarge))
            }
        }
        .frame(maxWidth: .infinity)
        .padding(MedicationDesignSystem.Spacing.page)
        .medicationCard()
    }
    
    // MARK: - Tips Section
    
    private var tipsSection: some View {
        VStack(alignment: .leading, spacing: MedicationDesignSystem.Spacing.lg) {
            Text("Reminder Tips")
                .font(MedicationDesignSystem.Typography.textMdBold)
                .foregroundColor(MedicationDesignSystem.Colors.textPrimary)
            
            VStack(spacing: MedicationDesignSystem.Spacing.md) {
                TipRow(
                    icon: "bell.badge.fill",
                    title: "Enable Notifications",
                    description: "Make sure notifications are enabled in Settings to receive reminders."
                )
                
                TipRow(
                    icon: "clock.fill",
                    title: "Consistent Timing",
                    description: "Take medications at the same time each day for best results."
                )
                
                TipRow(
                    icon: "arrow.triangle.2.circlepath",
                    title: "Refill Reminders",
                    description: "Enable refill reminders to never run out of medication."
                )
            }
        }
        .padding(MedicationDesignSystem.Spacing.xl)
        .medicationCard()
    }
    
    // MARK: - Actions
    
    private func toggleReminder(for medication: Medication) {
        withAnimation(.spring(response: 0.3, dampingFraction: 0.7)) {
            medication.isReminderEnabled.toggle()
            try? modelContext.save()
        }
    }
}

// MARK: - Stat Pill

struct StatPill: View {
    let value: String
    let label: String
    
    var body: some View {
        VStack(spacing: MedicationDesignSystem.Spacing.xs) {
            Text(value)
                .font(MedicationDesignSystem.Typography.textSmBold)
                .foregroundColor(MedicationDesignSystem.Colors.brand50)
            
            Text(label)
                .font(MedicationDesignSystem.Typography.textXsRegular)
                .foregroundColor(MedicationDesignSystem.Colors.textSecondary)
        }
        .padding(.horizontal, 12)
        .padding(.vertical, 8)
        .background(MedicationDesignSystem.Colors.brand5)
        .clipShape(RoundedRectangle(cornerRadius: MedicationDesignSystem.CornerRadius.medium))
    }
}

// MARK: - Reminder List Row

struct ReminderListRow: View {
    let medication: Medication
    let onToggle: () -> Void
    let onTap: () -> Void
    
    var body: some View {
        Button(action: onTap) {
            HStack(spacing: MedicationDesignSystem.Spacing.lg) {
                PillShapeView(shape: medication.shape, size: 48, color: medication.color)
                
                VStack(alignment: .leading, spacing: MedicationDesignSystem.Spacing.xs) {
                    Text("\(medication.displayName) \(medication.dosage)")
                        .font(MedicationDesignSystem.Typography.textSmSemiBold)
                        .foregroundColor(MedicationDesignSystem.Colors.textPrimary)
                    
                    HStack(spacing: MedicationDesignSystem.Spacing.sm) {
                        Image(systemName: "clock")
                            .font(.system(size: 10))
                            .foregroundColor(MedicationDesignSystem.Colors.textSecondary)
                        
                        Text(medication.formattedSchedule)
                            .font(MedicationDesignSystem.Typography.textXsRegular)
                            .foregroundColor(MedicationDesignSystem.Colors.textSecondary)
                        
                        Circle()
                            .fill(MedicationDesignSystem.Colors.gray30)
                            .frame(width: 3, height: 3)
                        
                        Text(medication.formattedDays)
                            .font(MedicationDesignSystem.Typography.textXsRegular)
                            .foregroundColor(MedicationDesignSystem.Colors.textSecondary)
                    }
                }
                
                Spacer()
                
                MedicationToggle(isOn: Binding(
                    get: { medication.isReminderEnabled },
                    set: { _ in onToggle() }
                ))
            }
            .bevelCard()
        }
        .buttonStyle(.plain)
    }
}

// MARK: - Tip Row

struct TipRow: View {
    let icon: String
    let title: String
    let description: String
    
    var body: some View {
        HStack(alignment: .top, spacing: MedicationDesignSystem.Spacing.lg) {
            Circle()
                .fill(MedicationDesignSystem.Colors.brand5)
                .frame(width: 40, height: 40)
                .overlay(
                    Image(systemName: icon)
                        .font(.system(size: 16, weight: .medium))
                        .foregroundColor(MedicationDesignSystem.Colors.brand50)
                )
            
            VStack(alignment: .leading, spacing: MedicationDesignSystem.Spacing.xs) {
                Text(title)
                    .font(MedicationDesignSystem.Typography.textSmSemiBold)
                    .foregroundColor(MedicationDesignSystem.Colors.textPrimary)
                
                Text(description)
                    .font(MedicationDesignSystem.Typography.textXsRegular)
                    .foregroundColor(MedicationDesignSystem.Colors.textSecondary)
            }
        }
    }
}

// MARK: - Add Reminder Sheet

struct AddReminderSheet: View {
    @Environment(\.dismiss) private var dismiss
    
    var body: some View {
        NavigationStack {
            AddMedicationSearchView(
                onSelectMedication: { _ in },
                onScanWithAI: {}
            )
            .navigationTitle("Add Reminder")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarLeading) {
                    Button("Cancel") {
                        dismiss()
                    }
                }
            }
        }
    }
}

// MARK: - Edit Reminder Sheet

struct EditReminderSheet: View {
    @Environment(\.dismiss) private var dismiss
    @Environment(\.modelContext) private var modelContext
    let medication: Medication
    
    @State private var selectedTime: Date
    @State private var selectedDays: [Weekday]
    @State private var isEnabled: Bool
    
    init(medication: Medication) {
        self.medication = medication
        _selectedTime = State(initialValue: medication.scheduledTime)
        _selectedDays = State(initialValue: medication.selectedDays)
        _isEnabled = State(initialValue: medication.isReminderEnabled)
    }
    
    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: MedicationDesignSystem.Spacing.section) {
                    // Medication Info
                    medicationInfo
                    
                    // Time Picker
                    timeSection
                    
                    // Days Selector
                    daysSection
                    
                    // Toggle
                    toggleSection
                }
                .padding(.horizontal, MedicationDesignSystem.Spacing.xl)
                .padding(.vertical, MedicationDesignSystem.Spacing.xxl)
            }
            .background(MedicationDesignSystem.Colors.screenBackground)
            .navigationTitle("Edit Reminder")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarLeading) {
                    Button("Cancel") {
                        dismiss()
                    }
                }
                
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button("Save") {
                        saveChanges()
                    }
                    .fontWeight(.semibold)
                }
            }
        }
    }
    
    // MARK: - Medication Info
    
    private var medicationInfo: some View {
        HStack(spacing: MedicationDesignSystem.Spacing.lg) {
            PillShapeView(shape: medication.shape, size: 56, color: medication.color)
            
            VStack(alignment: .leading, spacing: MedicationDesignSystem.Spacing.xs) {
                Text(medication.displayName)
                    .font(MedicationDesignSystem.Typography.textMdSemiBold)
                    .foregroundColor(MedicationDesignSystem.Colors.textPrimary)
                
                Text(medication.dosage)
                    .font(MedicationDesignSystem.Typography.textSmRegular)
                    .foregroundColor(MedicationDesignSystem.Colors.textSecondary)
            }
            
            Spacer()
        }
        .padding(MedicationDesignSystem.Spacing.xl)
        .medicationCard()
    }
    
    // MARK: - Time Section
    
    private var timeSection: some View {
        VStack(alignment: .leading, spacing: MedicationDesignSystem.Spacing.lg) {
            Text("Reminder Time")
                .font(MedicationDesignSystem.Typography.textMdBold)
                .foregroundColor(MedicationDesignSystem.Colors.textPrimary)
            
            DatePicker(
                "Time",
                selection: $selectedTime,
                displayedComponents: .hourAndMinute
            )
            .datePickerStyle(.wheel)
            .labelsHidden()
            .frame(maxWidth: .infinity)
        }
        .padding(MedicationDesignSystem.Spacing.xl)
        .medicationCard()
    }
    
    // MARK: - Days Section
    
    private var daysSection: some View {
        VStack(alignment: .leading, spacing: MedicationDesignSystem.Spacing.lg) {
            Text("Repeat Days")
                .font(MedicationDesignSystem.Typography.textMdBold)
                .foregroundColor(MedicationDesignSystem.Colors.textPrimary)
            
            DaySelector(selectedDays: $selectedDays)
            
            Text(selectedDays.isEmpty ? "No days selected" : selectedDays.map { $0.fullName }.joined(separator: ", "))
                .font(MedicationDesignSystem.Typography.textSmRegular)
                .foregroundColor(MedicationDesignSystem.Colors.textSecondary)
        }
        .padding(MedicationDesignSystem.Spacing.xl)
        .medicationCard()
    }
    
    // MARK: - Toggle Section
    
    private var toggleSection: some View {
        HStack {
            VStack(alignment: .leading, spacing: MedicationDesignSystem.Spacing.xs) {
                Text("Enable Reminder")
                    .font(MedicationDesignSystem.Typography.textSmSemiBold)
                    .foregroundColor(MedicationDesignSystem.Colors.textPrimary)
                
                Text("Receive notifications for this medication")
                    .font(MedicationDesignSystem.Typography.textXsRegular)
                    .foregroundColor(MedicationDesignSystem.Colors.textSecondary)
            }
            
            Spacer()
            
            MedicationToggle(isOn: $isEnabled)
        }
        .padding(MedicationDesignSystem.Spacing.xl)
        .medicationCard()
    }
    
    // MARK: - Actions
    
    private func saveChanges() {
        medication.scheduledTime = selectedTime
        medication.selectedDays = selectedDays
        medication.isReminderEnabled = isEnabled
        try? modelContext.save()
        dismiss()
    }
}

// MARK: - Preview

#Preview {
    MedicationReminderListView()
        .modelContainer(for: [Medication.self], inMemory: true)
}

