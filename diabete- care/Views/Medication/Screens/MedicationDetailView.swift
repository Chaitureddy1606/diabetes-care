//
//  MedicationDetailView.swift
//  diabete- care
//
//  Medication Detail View - Shows full details of a medication
//

import SwiftUI
import SwiftData

struct MedicationDetailView: View {
    @Environment(\.dismiss) private var dismiss
    @Environment(\.modelContext) private var modelContext
    
    let medication: Medication
    
    @State private var showEditSheet = false
    @State private var showDeleteAlert = false
    @State private var showHistory = false
    
    var body: some View {
        ScrollView {
            VStack(spacing: MedicationDesignSystem.Spacing.section) {
                // Header
                headerSection
                
                // Quick Actions
                quickActionsSection
                
                // Schedule Info
                scheduleSection
                
                // Reminder Info
                reminderSection
                
                // Stock Info
                stockSection
                
                // Notes
                if !medication.notes.isEmpty {
                    notesSection
                }
                
                // Danger Zone
                dangerZone
            }
            .padding(.horizontal, MedicationDesignSystem.Spacing.xl)
            .padding(.vertical, MedicationDesignSystem.Spacing.xxl)
        }
        .background(MedicationDesignSystem.Colors.screenBackground)
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            ToolbarItem(placement: .navigationBarLeading) {
                Button(action: { dismiss() }) {
                    Image(systemName: MedicationDesignSystem.Icons.back)
                        .font(.system(size: 18, weight: .semibold))
                        .foregroundColor(MedicationDesignSystem.Colors.textPrimary)
                }
            }
            
            ToolbarItem(placement: .principal) {
                Text("Medication Details")
                    .font(MedicationDesignSystem.Typography.textMdSemiBold)
                    .foregroundColor(MedicationDesignSystem.Colors.textPrimary)
            }
            
            ToolbarItem(placement: .navigationBarTrailing) {
                Menu {
                    Button(action: { showEditSheet = true }) {
                        Label("Edit", systemImage: "pencil")
                    }
                    
                    Button(action: { showHistory = true }) {
                        Label("View History", systemImage: "clock.arrow.circlepath")
                    }
                    
                    Divider()
                    
                    Button(role: .destructive, action: { showDeleteAlert = true }) {
                        Label("Delete", systemImage: "trash")
                    }
                } label: {
                    Image(systemName: "ellipsis")
                        .font(.system(size: 18, weight: .medium))
                        .foregroundColor(MedicationDesignSystem.Colors.textPrimary)
                }
            }
        }
        .sheet(isPresented: $showEditSheet) {
            NavigationStack {
                EditMedicationView(medication: medication)
            }
        }
        .sheet(isPresented: $showHistory) {
            NavigationStack {
                MedicationHistoryView()
            }
        }
        .alert("Delete Medication", isPresented: $showDeleteAlert) {
            Button("Cancel", role: .cancel) {}
            Button("Delete", role: .destructive) {
                deleteMedication()
            }
        } message: {
            Text("Are you sure you want to delete \(medication.displayName)? This action cannot be undone.")
        }
    }
    
    // MARK: - Header Section
    
    private var headerSection: some View {
        VStack(spacing: MedicationDesignSystem.Spacing.xl) {
            PillShapeView(shape: medication.shape, size: 80, color: medication.color)
            
            VStack(spacing: MedicationDesignSystem.Spacing.md) {
                Text(medication.displayName)
                    .font(MedicationDesignSystem.Typography.headingXsBold)
                    .foregroundColor(MedicationDesignSystem.Colors.textPrimary)
                
                Text(medication.subtitle)
                    .font(MedicationDesignSystem.Typography.textMdRegular)
                    .foregroundColor(MedicationDesignSystem.Colors.textSecondary)
                
                // Dosage Badge
                HStack(spacing: MedicationDesignSystem.Spacing.md) {
                    Text(medication.dosage)
                        .font(MedicationDesignSystem.Typography.textSmMedium)
                        .foregroundColor(MedicationDesignSystem.Colors.brand50)
                        .padding(.horizontal, 12)
                        .padding(.vertical, 6)
                        .background(MedicationDesignSystem.Colors.brand5)
                        .clipShape(RoundedRectangle(cornerRadius: 8))
                    
                    Text(medication.dosageUnit.displayName)
                        .font(MedicationDesignSystem.Typography.textSmMedium)
                        .foregroundColor(MedicationDesignSystem.Colors.textSecondary)
                }
            }
        }
        .padding(MedicationDesignSystem.Spacing.xl)
        .frame(maxWidth: .infinity)
        .bevelCard()
    }
    
    // MARK: - Quick Actions Section
    
    private var quickActionsSection: some View {
        HStack(spacing: MedicationDesignSystem.Spacing.lg) {
            QuickActionButton(
                icon: "checkmark.circle.fill",
                label: "Take Now",
                color: MedicationDesignSystem.Colors.success
            ) {
                logMedication(status: .taken)
            }
            
            QuickActionButton(
                icon: "xmark.circle.fill",
                label: "Skip",
                color: MedicationDesignSystem.Colors.gray60
            ) {
                logMedication(status: .skipped)
            }
            
            QuickActionButton(
                icon: "clock.fill",
                label: "Snooze",
                color: MedicationDesignSystem.Colors.warning
            ) {
                // Snooze reminder
            }
        }
    }
    
    // MARK: - Schedule Section
    
    private var scheduleSection: some View {
        VStack(alignment: .leading, spacing: MedicationDesignSystem.Spacing.lg) {
            Text("Schedule")
                .font(MedicationDesignSystem.Typography.textMdBold)
                .foregroundColor(MedicationDesignSystem.Colors.textPrimary)
            
            VStack(spacing: MedicationDesignSystem.Spacing.xl) {
                DetailRow(icon: "clock", title: "Time", value: medication.formattedSchedule)
                
                Divider().background(MedicationDesignSystem.Colors.gray20)
                
                DetailRow(icon: "repeat", title: "Frequency", value: medication.frequency.displayName)
                
                Divider().background(MedicationDesignSystem.Colors.gray20)
                
                DetailRow(icon: "calendar", title: "Days", value: medication.formattedDays)
                
                Divider().background(MedicationDesignSystem.Colors.gray20)
                
                DetailRow(icon: "calendar.badge.plus", title: "Start Date", value: formattedDate(medication.startDate))
                
                if let endDate = medication.endDate {
                    Divider().background(MedicationDesignSystem.Colors.gray20)
                    DetailRow(icon: "calendar.badge.minus", title: "End Date", value: formattedDate(endDate))
                }
            }
            .padding(MedicationDesignSystem.Spacing.xl)
            .bevelCard()
        }
    }
    
    // MARK: - Reminder Section
    
    private var reminderSection: some View {
        VStack(alignment: .leading, spacing: MedicationDesignSystem.Spacing.lg) {
            Text("Reminders")
                .font(MedicationDesignSystem.Typography.textMdBold)
                .foregroundColor(MedicationDesignSystem.Colors.textPrimary)
            
            VStack(spacing: MedicationDesignSystem.Spacing.xl) {
                HStack {
                    VStack(alignment: .leading, spacing: MedicationDesignSystem.Spacing.xs) {
                        Text("Medication Reminder")
                            .font(MedicationDesignSystem.Typography.textSmSemiBold)
                            .foregroundColor(MedicationDesignSystem.Colors.textPrimary)
                        
                        Text(medication.isReminderEnabled ? "Enabled" : "Disabled")
                            .font(MedicationDesignSystem.Typography.textXsRegular)
                            .foregroundColor(medication.isReminderEnabled ? MedicationDesignSystem.Colors.success : MedicationDesignSystem.Colors.textSecondary)
                    }
                    
                    Spacer()
                    
                    Image(systemName: medication.isReminderEnabled ? "bell.fill" : "bell.slash.fill")
                        .font(.system(size: 20, weight: .medium))
                        .foregroundColor(medication.isReminderEnabled ? MedicationDesignSystem.Colors.brand50 : MedicationDesignSystem.Colors.gray40)
                }
                
                if medication.isRefillReminderEnabled {
                    Divider().background(MedicationDesignSystem.Colors.gray20)
                    
                    HStack {
                        VStack(alignment: .leading, spacing: MedicationDesignSystem.Spacing.xs) {
                            Text("Refill Reminder")
                                .font(MedicationDesignSystem.Typography.textSmSemiBold)
                                .foregroundColor(MedicationDesignSystem.Colors.textPrimary)
                            
                            Text("Remind when \(medication.refillThreshold) pills remaining")
                                .font(MedicationDesignSystem.Typography.textXsRegular)
                                .foregroundColor(MedicationDesignSystem.Colors.textSecondary)
                        }
                        
                        Spacer()
                        
                        Image(systemName: "arrow.triangle.2.circlepath")
                            .font(.system(size: 20, weight: .medium))
                            .foregroundColor(MedicationDesignSystem.Colors.brand50)
                    }
                }
            }
            .padding(MedicationDesignSystem.Spacing.xl)
            .bevelCard()
        }
    }
    
    // MARK: - Stock Section
    
    private var stockSection: some View {
        VStack(alignment: .leading, spacing: MedicationDesignSystem.Spacing.lg) {
            Text("Stock")
                .font(MedicationDesignSystem.Typography.textMdBold)
                .foregroundColor(MedicationDesignSystem.Colors.textPrimary)
            
            HStack {
                VStack(alignment: .leading, spacing: MedicationDesignSystem.Spacing.xs) {
                    Text("Current Stock")
                        .font(MedicationDesignSystem.Typography.textSmSemiBold)
                        .foregroundColor(MedicationDesignSystem.Colors.textPrimary)
                    
                    Text("\(medication.currentStock) \(medication.dosageUnit.displayName.lowercased()) remaining")
                        .font(MedicationDesignSystem.Typography.textXsRegular)
                        .foregroundColor(stockColor)
                }
                
                Spacer()
                
                // Stock indicator
                ZStack {
                    Circle()
                        .stroke(MedicationDesignSystem.Colors.gray20, lineWidth: 4)
                        .frame(width: 50, height: 50)
                    
                    Circle()
                        .trim(from: 0, to: stockPercentage)
                        .stroke(stockColor, style: StrokeStyle(lineWidth: 4, lineCap: .round))
                        .frame(width: 50, height: 50)
                        .rotationEffect(.degrees(-90))
                    
                    Text("\(Int(stockPercentage * 100))%")
                        .font(MedicationDesignSystem.Typography.textXsMedium)
                        .foregroundColor(MedicationDesignSystem.Colors.textPrimary)
                }
            }
            .padding(MedicationDesignSystem.Spacing.xl)
            .bevelCard()
        }
    }
    
    // MARK: - Notes Section
    
    private var notesSection: some View {
        VStack(alignment: .leading, spacing: MedicationDesignSystem.Spacing.lg) {
            Text("Notes")
                .font(MedicationDesignSystem.Typography.textMdBold)
                .foregroundColor(MedicationDesignSystem.Colors.textPrimary)
            
            Text(medication.notes)
                .font(MedicationDesignSystem.Typography.textSmRegular)
                .foregroundColor(MedicationDesignSystem.Colors.textSecondary)
                .padding(MedicationDesignSystem.Spacing.xl)
                .frame(maxWidth: .infinity, alignment: .leading)
                .bevelCard()
        }
    }
    
    // MARK: - Danger Zone
    
    private var dangerZone: some View {
        VStack(alignment: .leading, spacing: MedicationDesignSystem.Spacing.lg) {
            Button(action: { showDeleteAlert = true }) {
                HStack {
                    Image(systemName: "trash")
                        .font(.system(size: 16, weight: .medium))
                    
                    Text("Delete Medication")
                        .font(MedicationDesignSystem.Typography.textSmSemiBold)
                }
                .foregroundColor(MedicationDesignSystem.Colors.destructive)
                .frame(maxWidth: .infinity)
                .padding(.vertical, 14)
                .background(MedicationDesignSystem.Colors.destructive.opacity(0.1))
                .clipShape(RoundedRectangle(cornerRadius: MedicationDesignSystem.CornerRadius.large))
            }
        }
    }
    
    // MARK: - Helper Properties
    
    private var stockPercentage: CGFloat {
        let maxStock = 30.0 // Assume max stock is 30
        return min(CGFloat(medication.currentStock) / maxStock, 1.0)
    }
    
    private var stockColor: Color {
        if medication.currentStock <= medication.refillThreshold {
            return MedicationDesignSystem.Colors.destructive
        } else if medication.currentStock <= medication.refillThreshold * 2 {
            return MedicationDesignSystem.Colors.warning
        } else {
            return MedicationDesignSystem.Colors.success
        }
    }
    
    private func formattedDate(_ date: Date) -> String {
        let formatter = DateFormatter()
        formatter.dateStyle = .medium
        return formatter.string(from: date)
    }
    
    // MARK: - Actions
    
    private func logMedication(status: MedicationLogStatus) {
        let log = MedicationLog(
            medication: medication,
            scheduledTime: medication.scheduledTime,
            actualTime: Date(),
            status: status
        )
        modelContext.insert(log)
        
        // Update stock if taken
        if status == .taken {
            medication.currentStock = max(0, medication.currentStock - medication.amount)
        }
        
        try? modelContext.save()
    }
    
    private func deleteMedication() {
        modelContext.delete(medication)
        try? modelContext.save()
        dismiss()
    }
}

// MARK: - Quick Action Button

struct QuickActionButton: View {
    let icon: String
    let label: String
    let color: Color
    let action: () -> Void
    
    var body: some View {
        Button(action: action) {
            VStack(spacing: MedicationDesignSystem.Spacing.sm) {
                Image(systemName: icon)
                    .font(.system(size: 24, weight: .medium))
                    .foregroundColor(color)
                
                Text(label)
                    .font(MedicationDesignSystem.Typography.textXsMedium)
                    .foregroundColor(MedicationDesignSystem.Colors.textSecondary)
            }
            .frame(maxWidth: .infinity)
            .padding(.vertical, MedicationDesignSystem.Spacing.lg)
            .background(MedicationDesignSystem.Colors.gray5)
            .clipShape(RoundedRectangle(cornerRadius: MedicationDesignSystem.CornerRadius.large))
            .overlay(
                RoundedRectangle(cornerRadius: MedicationDesignSystem.CornerRadius.large)
                    .stroke(MedicationDesignSystem.Colors.gray20, lineWidth: 1)
            )
        }
        .buttonStyle(.plain)
    }
}

// MARK: - Detail Row

struct DetailRow: View {
    let icon: String
    let title: String
    let value: String
    
    var body: some View {
        HStack {
            HStack(spacing: MedicationDesignSystem.Spacing.md) {
                Image(systemName: icon)
                    .font(.system(size: 16, weight: .medium))
                    .foregroundColor(MedicationDesignSystem.Colors.brand50)
                    .frame(width: 24)
                
                Text(title)
                    .font(MedicationDesignSystem.Typography.textSmRegular)
                    .foregroundColor(MedicationDesignSystem.Colors.textSecondary)
            }
            
            Spacer()
            
            Text(value)
                .font(MedicationDesignSystem.Typography.textSmSemiBold)
                .foregroundColor(MedicationDesignSystem.Colors.textPrimary)
        }
    }
}

// MARK: - Edit Medication View

struct EditMedicationView: View {
    @Environment(\.dismiss) private var dismiss
    @Environment(\.modelContext) private var modelContext
    
    let medication: Medication
    
    @State private var name: String
    @State private var dosage: String
    @State private var amount: Int
    @State private var dosageUnit: DosageUnit
    @State private var frequency: MedicationFrequency
    @State private var scheduledTime: Date
    @State private var selectedDays: [Weekday]
    @State private var selectedColor: MedicationColor
    @State private var selectedShape: PillShape
    @State private var notes: String
    @State private var isReminderEnabled: Bool
    @State private var isRefillReminderEnabled: Bool
    @State private var refillThreshold: Int
    @State private var currentStock: Int
    
    init(medication: Medication) {
        self.medication = medication
        _name = State(initialValue: medication.name)
        _dosage = State(initialValue: medication.dosage)
        _amount = State(initialValue: medication.amount)
        _dosageUnit = State(initialValue: medication.dosageUnit)
        _frequency = State(initialValue: medication.frequency)
        _scheduledTime = State(initialValue: medication.scheduledTime)
        _selectedDays = State(initialValue: medication.selectedDays)
        _selectedColor = State(initialValue: medication.color)
        _selectedShape = State(initialValue: medication.shape)
        _notes = State(initialValue: medication.notes)
        _isReminderEnabled = State(initialValue: medication.isReminderEnabled)
        _isRefillReminderEnabled = State(initialValue: medication.isRefillReminderEnabled)
        _refillThreshold = State(initialValue: medication.refillThreshold)
        _currentStock = State(initialValue: medication.currentStock)
    }
    
    var body: some View {
        ScrollView {
            VStack(spacing: MedicationDesignSystem.Spacing.section) {
                // Pill Preview
                PillShapeView(shape: selectedShape, size: 80, color: selectedColor)
                
                // Basic Info
                VStack(alignment: .leading, spacing: MedicationDesignSystem.Spacing.lg) {
                    Text("Basic Information")
                        .font(MedicationDesignSystem.Typography.textMdBold)
                        .foregroundColor(MedicationDesignSystem.Colors.textPrimary)
                    
                    FormInputField(title: "Name", value: $name, placeholder: "Medication name")
                    FormInputField(title: "Dosage", value: $dosage, placeholder: "10mg")
                }
                .padding(MedicationDesignSystem.Spacing.xl)
                .bevelCard()
                
                // Schedule
                VStack(alignment: .leading, spacing: MedicationDesignSystem.Spacing.lg) {
                    Text("Schedule")
                        .font(MedicationDesignSystem.Typography.textMdBold)
                        .foregroundColor(MedicationDesignSystem.Colors.textPrimary)
                    
                    FormTimeField(title: "Time", time: $scheduledTime)
                    
                    VStack(alignment: .leading, spacing: MedicationDesignSystem.Spacing.md) {
                        Text("Days")
                            .font(MedicationDesignSystem.Typography.textSmSemiBold)
                            .foregroundColor(MedicationDesignSystem.Colors.textPrimary)
                        
                        DaySelector(selectedDays: $selectedDays)
                    }
                }
                .padding(MedicationDesignSystem.Spacing.xl)
                .bevelCard()
                
                // Appearance
                VStack(alignment: .leading, spacing: MedicationDesignSystem.Spacing.lg) {
                    Text("Appearance")
                        .font(MedicationDesignSystem.Typography.textMdBold)
                        .foregroundColor(MedicationDesignSystem.Colors.textPrimary)
                    
                    VStack(alignment: .leading, spacing: MedicationDesignSystem.Spacing.md) {
                        Text("Color")
                            .font(MedicationDesignSystem.Typography.textSmSemiBold)
                            .foregroundColor(MedicationDesignSystem.Colors.textPrimary)
                        
                        ColorSelector(selectedColor: $selectedColor)
                    }
                    
                    VStack(alignment: .leading, spacing: MedicationDesignSystem.Spacing.md) {
                        Text("Shape")
                            .font(MedicationDesignSystem.Typography.textSmSemiBold)
                            .foregroundColor(MedicationDesignSystem.Colors.textPrimary)
                        
                        ShapeSelector(selectedShape: $selectedShape, selectedColor: $selectedColor)
                    }
                }
                .padding(MedicationDesignSystem.Spacing.xl)
                .bevelCard()
                
                // Stock
                VStack(alignment: .leading, spacing: MedicationDesignSystem.Spacing.lg) {
                    Text("Stock")
                        .font(MedicationDesignSystem.Typography.textMdBold)
                        .foregroundColor(MedicationDesignSystem.Colors.textPrimary)
                    
                    HStack {
                        Text("Current Stock")
                            .font(MedicationDesignSystem.Typography.textSmSemiBold)
                            .foregroundColor(MedicationDesignSystem.Colors.textPrimary)
                        
                        Spacer()
                        
                        Stepper(value: $currentStock, in: 0...999) {
                            Text("\(currentStock)")
                                .font(MedicationDesignSystem.Typography.textSmSemiBold)
                                .foregroundColor(MedicationDesignSystem.Colors.textPrimary)
                        }
                        .labelsHidden()
                    }
                }
                .padding(MedicationDesignSystem.Spacing.xl)
                .bevelCard()
                
                // Save Button
                Button(action: saveChanges) {
                    Text("Save Changes")
                        .font(MedicationDesignSystem.Typography.textMdSemiBold)
                        .foregroundColor(.white)
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 16)
                        .background(MedicationDesignSystem.Colors.brand50)
                        .clipShape(RoundedRectangle(cornerRadius: MedicationDesignSystem.CornerRadius.xLarge))
                }
            }
            .padding(.horizontal, MedicationDesignSystem.Spacing.xl)
            .padding(.vertical, MedicationDesignSystem.Spacing.xxl)
        }
        .background(MedicationDesignSystem.Colors.screenBackground)
        .navigationTitle("Edit Medication")
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            ToolbarItem(placement: .navigationBarLeading) {
                Button("Cancel") { dismiss() }
            }
        }
    }
    
    private func saveChanges() {
        medication.name = name
        medication.dosage = dosage
        medication.amount = amount
        medication.dosageUnit = dosageUnit
        medication.frequency = frequency
        medication.scheduledTime = scheduledTime
        medication.selectedDays = selectedDays
        medication.color = selectedColor
        medication.shape = selectedShape
        medication.notes = notes
        medication.isReminderEnabled = isReminderEnabled
        medication.isRefillReminderEnabled = isRefillReminderEnabled
        medication.refillThreshold = refillThreshold
        medication.currentStock = currentStock
        medication.updatedAt = Date()
        
        try? modelContext.save()
        dismiss()
    }
}

// MARK: - Preview

#Preview {
    NavigationStack {
        MedicationDetailView(
            medication: Medication(
                name: "Atorvastatin",
                genericName: "Atorvastatin Calcium",
                brandName: "Lipitor",
                dosage: "20mg",
                dosageUnit: .tablets,
                frequency: .daily,
                amount: 1,
                scheduledTime: Date(),
                startDate: Date(),
                selectedDays: [.monday, .wednesday, .friday],
                color: .teal,
                shape: .capsule,
                notes: "Take with food for best absorption.",
                isReminderEnabled: true,
                isRefillReminderEnabled: true,
                refillThreshold: 5,
                currentStock: 15
            )
        )
    }
    .modelContainer(for: [Medication.self, MedicationLog.self], inMemory: true)
}

