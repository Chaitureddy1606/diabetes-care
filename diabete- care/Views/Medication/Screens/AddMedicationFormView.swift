//
//  AddMedicationFormView.swift
//  diabete- care
//
//  Add Medication Form Screen
//

import SwiftUI
import SwiftData

struct AddMedicationFormView: View {
    @Environment(\.dismiss) private var dismiss
    @Environment(\.modelContext) private var modelContext
    
    let prefilledDrug: DrugDatabaseItem?
    
    // Form State
    @State private var name: String = ""
    @State private var genericName: String = ""
    @State private var amount: Int = 1
    @State private var dosage: String = "10mg"
    @State private var dosageUnit: DosageUnit = .pills
    @State private var frequency: MedicationFrequency = .daily
    @State private var scheduledTime: Date = Date()
    @State private var startDate: Date = Date()
    @State private var endDate: Date? = nil
    @State private var hasEndDate: Bool = false
    @State private var selectedDays: [Weekday] = Weekday.allCases
    @State private var selectedColor: MedicationColor = .teal
    @State private var selectedShape: PillShape = .capsule
    @State private var notes: String = ""
    @State private var isReminderEnabled: Bool = true
    @State private var isRefillReminderEnabled: Bool = false
    @State private var refillThreshold: Int = 5
    @State private var currentStock: Int = 30
    
    @State private var showDosagePicker = false
    @State private var showFrequencyPicker = false
    @State private var showTimePicker = false
    @State private var showStartDatePicker = false
    @State private var showEndDatePicker = false
    
    init(prefilledDrug: DrugDatabaseItem? = nil) {
        self.prefilledDrug = prefilledDrug
        
        if let drug = prefilledDrug {
            _name = State(initialValue: drug.name)
            _genericName = State(initialValue: drug.genericName)
            _selectedShape = State(initialValue: drug.shape)
            if let firstDosage = drug.commonDosages.first {
                _dosage = State(initialValue: firstDosage)
            }
        }
    }
    
    var body: some View {
        ScrollView {
            VStack(spacing: MedicationDesignSystem.Spacing.section) {
                // Header
                headerSection
                
                // General Section
                generalSection
                
                // Schedule Section
                scheduleSection
                
                // Reminder Section
                reminderSection
                
                // Appearance Section
                appearanceSection
                
                // Notes Section
                notesSection
                
                // Add Button
                addButton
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
                Text("Add Medication")
                    .font(MedicationDesignSystem.Typography.textMdSemiBold)
                    .foregroundColor(MedicationDesignSystem.Colors.textPrimary)
            }
        }
    }
    
    // MARK: - Header Section
    
    private var headerSection: some View {
        VStack(spacing: MedicationDesignSystem.Spacing.xl) {
            // Pill Preview
            ZStack {
                PillShapeView(shape: selectedShape, size: 80, color: selectedColor)
                
                Button(action: {}) {
                    Circle()
                        .fill(MedicationDesignSystem.Colors.brand50)
                        .frame(width: 28, height: 28)
                        .overlay(
                            Image(systemName: "camera.fill")
                                .font(.system(size: 12, weight: .medium))
                                .foregroundColor(.white)
                        )
                }
                .offset(x: 30, y: 30)
            }
            
            VStack(spacing: MedicationDesignSystem.Spacing.md) {
                Text(name.isEmpty ? "Medication Name" : name)
                    .font(MedicationDesignSystem.Typography.textXlSemiBold)
                    .foregroundColor(name.isEmpty ? MedicationDesignSystem.Colors.gray40 : MedicationDesignSystem.Colors.textPrimary)
                
                if !genericName.isEmpty {
                    Text("Also known as \(genericName)")
                        .font(MedicationDesignSystem.Typography.textMdRegular)
                        .foregroundColor(MedicationDesignSystem.Colors.textSecondary)
                }
            }
        }
    }
    
    // MARK: - General Section
    
    private var generalSection: some View {
        VStack(alignment: .leading, spacing: MedicationDesignSystem.Spacing.lg) {
            Text("General")
                .font(MedicationDesignSystem.Typography.textMdBold)
                .foregroundColor(MedicationDesignSystem.Colors.textPrimary)
            
            VStack(spacing: MedicationDesignSystem.Spacing.md) {
                // Medication Name
                FormInputField(
                    title: "Medication Name",
                    value: $name,
                    placeholder: "Enter medication name"
                )
                
                // Amount & Dosage
                HStack(spacing: MedicationDesignSystem.Spacing.md) {
                    FormNumberField(
                        title: "Amount",
                        value: $amount,
                        range: 1...100
                    )
                    
                    FormPickerField(
                        title: "Dosage",
                        value: dosage,
                        options: prefilledDrug?.commonDosages ?? ["5mg", "10mg", "20mg", "50mg", "100mg"],
                        onSelect: { dosage = $0 }
                    )
                }
                
                // Dosage Unit
                FormPickerField(
                    title: "Dosage Unit",
                    value: dosageUnit.displayName,
                    options: DosageUnit.allCases.map { $0.displayName },
                    onSelect: { selected in
                        if let unit = DosageUnit.allCases.first(where: { $0.displayName == selected }) {
                            dosageUnit = unit
                        }
                    }
                )
                
                // Frequency
                FormPickerField(
                    title: "Frequency",
                    value: frequency.displayName,
                    options: MedicationFrequency.allCases.map { $0.displayName },
                    onSelect: { selected in
                        if let freq = MedicationFrequency.allCases.first(where: { $0.displayName == selected }) {
                            frequency = freq
                        }
                    }
                )
            }
            .padding(MedicationDesignSystem.Spacing.xl)
            .medicationCard()
        }
    }
    
    // MARK: - Schedule Section
    
    private var scheduleSection: some View {
        VStack(alignment: .leading, spacing: MedicationDesignSystem.Spacing.lg) {
            Text("Schedule")
                .font(MedicationDesignSystem.Typography.textMdBold)
                .foregroundColor(MedicationDesignSystem.Colors.textPrimary)
            
            VStack(spacing: MedicationDesignSystem.Spacing.xl) {
                // Time
                FormTimeField(
                    title: "Time",
                    time: $scheduledTime
                )
                
                // Start Date
                FormDateField(
                    title: "Start Date",
                    date: $startDate
                )
                
                // End Date Toggle
                HStack {
                    Text("Set End Date")
                        .font(MedicationDesignSystem.Typography.textSmSemiBold)
                        .foregroundColor(MedicationDesignSystem.Colors.textPrimary)
                    
                    Spacer()
                    
                    MedicationToggle(isOn: $hasEndDate)
                }
                
                if hasEndDate {
                    FormDateField(
                        title: "End Date",
                        date: Binding(
                            get: { endDate ?? Date() },
                            set: { endDate = $0 }
                        )
                    )
                }
                
                Divider()
                    .background(MedicationDesignSystem.Colors.gray20)
                
                // Days Selection
                VStack(alignment: .leading, spacing: MedicationDesignSystem.Spacing.lg) {
                    Text("Take Every")
                        .font(MedicationDesignSystem.Typography.textSmSemiBold)
                        .foregroundColor(MedicationDesignSystem.Colors.textPrimary)
                    
                    DaySelector(selectedDays: $selectedDays)
                    
                    Text(selectedDays.isEmpty ? "No days selected" : selectedDays.map { $0.fullName }.joined(separator: ", "))
                        .font(MedicationDesignSystem.Typography.textSmRegular)
                        .foregroundColor(MedicationDesignSystem.Colors.textSecondary)
                }
            }
            .padding(MedicationDesignSystem.Spacing.xl)
            .medicationCard()
        }
    }
    
    // MARK: - Reminder Section
    
    private var reminderSection: some View {
        VStack(alignment: .leading, spacing: MedicationDesignSystem.Spacing.lg) {
            Text("Reminder")
                .font(MedicationDesignSystem.Typography.textMdBold)
                .foregroundColor(MedicationDesignSystem.Colors.textPrimary)
            
            VStack(spacing: MedicationDesignSystem.Spacing.xl) {
                // Enable Reminder
                HStack {
                    VStack(alignment: .leading, spacing: MedicationDesignSystem.Spacing.xs) {
                        Text("Enable Reminder")
                            .font(MedicationDesignSystem.Typography.textSmSemiBold)
                            .foregroundColor(MedicationDesignSystem.Colors.textPrimary)
                        
                        Text("Get notified when it's time to take your medication")
                            .font(MedicationDesignSystem.Typography.textXsRegular)
                            .foregroundColor(MedicationDesignSystem.Colors.textSecondary)
                    }
                    
                    Spacer()
                    
                    MedicationToggle(isOn: $isReminderEnabled)
                }
                
                Divider()
                    .background(MedicationDesignSystem.Colors.gray20)
                
                // Refill Reminder
                HStack {
                    VStack(alignment: .leading, spacing: MedicationDesignSystem.Spacing.xs) {
                        Text("Enable Refill Reminder")
                            .font(MedicationDesignSystem.Typography.textSmSemiBold)
                            .foregroundColor(MedicationDesignSystem.Colors.textPrimary)
                        
                        Text("Get notified when your supply is running low")
                            .font(MedicationDesignSystem.Typography.textXsRegular)
                            .foregroundColor(MedicationDesignSystem.Colors.textSecondary)
                    }
                    
                    Spacer()
                    
                    MedicationToggle(isOn: $isRefillReminderEnabled)
                }
                
                if isRefillReminderEnabled {
                    HStack {
                        VStack(alignment: .leading, spacing: MedicationDesignSystem.Spacing.xs) {
                            Text("Refill Threshold")
                                .font(MedicationDesignSystem.Typography.textSmSemiBold)
                                .foregroundColor(MedicationDesignSystem.Colors.textPrimary)
                            
                            Text("Remind when remaining amount reaches")
                                .font(MedicationDesignSystem.Typography.textXsRegular)
                                .foregroundColor(MedicationDesignSystem.Colors.textSecondary)
                        }
                        
                        Spacer()
                        
                        Stepper(value: $refillThreshold, in: 1...30) {
                            Text("\(refillThreshold)")
                                .font(MedicationDesignSystem.Typography.textSmSemiBold)
                                .foregroundColor(MedicationDesignSystem.Colors.textPrimary)
                                .frame(width: 40)
                                .padding(.vertical, 6)
                                .padding(.horizontal, 12)
                                .background(MedicationDesignSystem.Colors.gray5)
                                .clipShape(RoundedRectangle(cornerRadius: 8))
                        }
                        .labelsHidden()
                    }
                    
                    // Current Stock
                    HStack {
                        Text("Current Stock")
                            .font(MedicationDesignSystem.Typography.textSmSemiBold)
                            .foregroundColor(MedicationDesignSystem.Colors.textPrimary)
                        
                        Spacer()
                        
                        Stepper(value: $currentStock, in: 0...999) {
                            Text("\(currentStock)")
                                .font(MedicationDesignSystem.Typography.textSmSemiBold)
                                .foregroundColor(MedicationDesignSystem.Colors.textPrimary)
                                .frame(width: 50)
                                .padding(.vertical, 6)
                                .padding(.horizontal, 12)
                                .background(MedicationDesignSystem.Colors.gray5)
                                .clipShape(RoundedRectangle(cornerRadius: 8))
                        }
                        .labelsHidden()
                    }
                }
            }
            .padding(MedicationDesignSystem.Spacing.xl)
            .medicationCard()
        }
    }
    
    // MARK: - Appearance Section
    
    private var appearanceSection: some View {
        VStack(alignment: .leading, spacing: MedicationDesignSystem.Spacing.lg) {
            Text("Appearance")
                .font(MedicationDesignSystem.Typography.textMdBold)
                .foregroundColor(MedicationDesignSystem.Colors.textPrimary)
            
            VStack(spacing: MedicationDesignSystem.Spacing.xl) {
                // Color
                VStack(alignment: .leading, spacing: MedicationDesignSystem.Spacing.lg) {
                    Text("Color")
                        .font(MedicationDesignSystem.Typography.textSmSemiBold)
                        .foregroundColor(MedicationDesignSystem.Colors.textPrimary)
                    
                    ColorSelector(selectedColor: $selectedColor)
                }
                
                Divider()
                    .background(MedicationDesignSystem.Colors.gray20)
                
                // Shape
                VStack(alignment: .leading, spacing: MedicationDesignSystem.Spacing.lg) {
                    Text("Drug Shape")
                        .font(MedicationDesignSystem.Typography.textSmSemiBold)
                        .foregroundColor(MedicationDesignSystem.Colors.textPrimary)
                    
                    ShapeSelector(selectedShape: $selectedShape, selectedColor: $selectedColor)
                }
            }
            .padding(MedicationDesignSystem.Spacing.xl)
            .medicationCard()
        }
    }
    
    // MARK: - Notes Section
    
    private var notesSection: some View {
        VStack(alignment: .leading, spacing: MedicationDesignSystem.Spacing.lg) {
            Text("Notes")
                .font(MedicationDesignSystem.Typography.textMdBold)
                .foregroundColor(MedicationDesignSystem.Colors.textPrimary)
            
            TextEditor(text: $notes)
                .font(MedicationDesignSystem.Typography.textMdRegular)
                .foregroundColor(MedicationDesignSystem.Colors.textPrimary)
                .frame(minHeight: 100)
                .padding(MedicationDesignSystem.Spacing.lg)
                .background(MedicationDesignSystem.Colors.gray5)
                .clipShape(RoundedRectangle(cornerRadius: MedicationDesignSystem.CornerRadius.large))
                .overlay(
                    RoundedRectangle(cornerRadius: MedicationDesignSystem.CornerRadius.large)
                        .stroke(MedicationDesignSystem.Colors.gray20, lineWidth: 1)
                )
                .overlay(
                    Group {
                        if notes.isEmpty {
                            Text("Add any additional notes...")
                                .font(MedicationDesignSystem.Typography.textMdRegular)
                                .foregroundColor(MedicationDesignSystem.Colors.gray40)
                                .padding(MedicationDesignSystem.Spacing.xl)
                        }
                    },
                    alignment: .topLeading
                )
        }
    }
    
    // MARK: - Add Button
    
    private var addButton: some View {
        Button(action: saveMedication) {
            HStack(spacing: MedicationDesignSystem.Spacing.md) {
                Image(systemName: "plus.circle.fill")
                    .font(.system(size: 18, weight: .semibold))
                
                Text("Add Medication")
                    .font(MedicationDesignSystem.Typography.textMdSemiBold)
            }
            .foregroundColor(.white)
            .frame(maxWidth: .infinity)
            .padding(.vertical, 16)
            .background(MedicationDesignSystem.Colors.brand50)
            .clipShape(RoundedRectangle(cornerRadius: MedicationDesignSystem.CornerRadius.xLarge))
        }
        .disabled(name.isEmpty)
        .opacity(name.isEmpty ? 0.6 : 1)
    }
    
    // MARK: - Actions
    
    private func saveMedication() {
        let medication = Medication(
            name: name,
            genericName: genericName,
            brandName: prefilledDrug?.brandName ?? "",
            dosage: dosage,
            dosageUnit: dosageUnit,
            frequency: frequency,
            amount: amount,
            scheduledTime: scheduledTime,
            startDate: startDate,
            endDate: hasEndDate ? endDate : nil,
            selectedDays: selectedDays,
            color: selectedColor,
            shape: selectedShape,
            notes: notes,
            isReminderEnabled: isReminderEnabled,
            isRefillReminderEnabled: isRefillReminderEnabled,
            refillThreshold: refillThreshold,
            currentStock: currentStock
        )
        
        modelContext.insert(medication)
        
        do {
            try modelContext.save()
            dismiss()
        } catch {
            print("Failed to save medication: \(error)")
        }
    }
}

// MARK: - Form Input Field

struct FormInputField: View {
    let title: String
    @Binding var value: String
    let placeholder: String
    
    var body: some View {
        VStack(alignment: .leading, spacing: MedicationDesignSystem.Spacing.sm) {
            Text(title)
                .font(MedicationDesignSystem.Typography.textSmSemiBold)
                .foregroundColor(MedicationDesignSystem.Colors.textPrimary)
            
            TextField(placeholder, text: $value)
                .font(MedicationDesignSystem.Typography.textMdRegular)
                .foregroundColor(MedicationDesignSystem.Colors.textPrimary)
                .padding(MedicationDesignSystem.Spacing.lg)
                .background(MedicationDesignSystem.Colors.screenBackground)
                .clipShape(RoundedRectangle(cornerRadius: MedicationDesignSystem.CornerRadius.medium))
                .overlay(
                    RoundedRectangle(cornerRadius: MedicationDesignSystem.CornerRadius.medium)
                        .stroke(MedicationDesignSystem.Colors.gray30, lineWidth: 1)
                )
        }
    }
}

// MARK: - Form Number Field

struct FormNumberField: View {
    let title: String
    @Binding var value: Int
    let range: ClosedRange<Int>
    
    var body: some View {
        VStack(alignment: .leading, spacing: MedicationDesignSystem.Spacing.sm) {
            Text(title)
                .font(MedicationDesignSystem.Typography.textSmSemiBold)
                .foregroundColor(MedicationDesignSystem.Colors.textPrimary)
            
            HStack {
                Text("\(value)")
                    .font(MedicationDesignSystem.Typography.textMdRegular)
                    .foregroundColor(MedicationDesignSystem.Colors.textPrimary)
                
                Spacer()
                
                Stepper("", value: $value, in: range)
                    .labelsHidden()
            }
            .padding(MedicationDesignSystem.Spacing.lg)
            .background(MedicationDesignSystem.Colors.screenBackground)
            .clipShape(RoundedRectangle(cornerRadius: MedicationDesignSystem.CornerRadius.medium))
            .overlay(
                RoundedRectangle(cornerRadius: MedicationDesignSystem.CornerRadius.medium)
                    .stroke(MedicationDesignSystem.Colors.gray30, lineWidth: 1)
            )
        }
    }
}

// MARK: - Form Picker Field

struct FormPickerField: View {
    let title: String
    let value: String
    let options: [String]
    let onSelect: (String) -> Void
    
    @State private var showPicker = false
    
    var body: some View {
        VStack(alignment: .leading, spacing: MedicationDesignSystem.Spacing.sm) {
            Text(title)
                .font(MedicationDesignSystem.Typography.textSmSemiBold)
                .foregroundColor(MedicationDesignSystem.Colors.textPrimary)
            
            Button(action: { showPicker = true }) {
                HStack {
                    Text(value)
                        .font(MedicationDesignSystem.Typography.textMdRegular)
                        .foregroundColor(MedicationDesignSystem.Colors.textPrimary)
                    
                    Spacer()
                    
                    Image(systemName: "chevron.down")
                        .font(.system(size: 12, weight: .medium))
                        .foregroundColor(MedicationDesignSystem.Colors.gray60)
                }
                .padding(MedicationDesignSystem.Spacing.lg)
                .background(MedicationDesignSystem.Colors.screenBackground)
                .clipShape(RoundedRectangle(cornerRadius: MedicationDesignSystem.CornerRadius.medium))
                .overlay(
                    RoundedRectangle(cornerRadius: MedicationDesignSystem.CornerRadius.medium)
                        .stroke(MedicationDesignSystem.Colors.gray30, lineWidth: 1)
                )
            }
            .buttonStyle(.plain)
            .sheet(isPresented: $showPicker) {
                PickerSheet(
                    title: title,
                    options: options,
                    selected: value,
                    onSelect: { selected in
                        onSelect(selected)
                        showPicker = false
                    }
                )
                .presentationDetents([.medium])
            }
        }
    }
}

// MARK: - Form Time Field

struct FormTimeField: View {
    let title: String
    @Binding var time: Date
    
    @State private var showPicker = false
    
    var body: some View {
        VStack(alignment: .leading, spacing: MedicationDesignSystem.Spacing.sm) {
            Text(title)
                .font(MedicationDesignSystem.Typography.textSmSemiBold)
                .foregroundColor(MedicationDesignSystem.Colors.textPrimary)
            
            Button(action: { showPicker = true }) {
                HStack {
                    Image(systemName: "clock")
                        .font(.system(size: 16, weight: .medium))
                        .foregroundColor(MedicationDesignSystem.Colors.gray60)
                    
                    Text(time, style: .time)
                        .font(MedicationDesignSystem.Typography.textMdRegular)
                        .foregroundColor(MedicationDesignSystem.Colors.textPrimary)
                    
                    Spacer()
                    
                    Image(systemName: "chevron.down")
                        .font(.system(size: 12, weight: .medium))
                        .foregroundColor(MedicationDesignSystem.Colors.gray60)
                }
                .padding(MedicationDesignSystem.Spacing.lg)
                .background(MedicationDesignSystem.Colors.screenBackground)
                .clipShape(RoundedRectangle(cornerRadius: MedicationDesignSystem.CornerRadius.medium))
                .overlay(
                    RoundedRectangle(cornerRadius: MedicationDesignSystem.CornerRadius.medium)
                        .stroke(MedicationDesignSystem.Colors.gray30, lineWidth: 1)
                )
            }
            .buttonStyle(.plain)
            .sheet(isPresented: $showPicker) {
                TimePickerSheet(time: $time)
                    .presentationDetents([.medium])
            }
        }
    }
}

// MARK: - Form Date Field

struct FormDateField: View {
    let title: String
    @Binding var date: Date
    
    @State private var showPicker = false
    
    var body: some View {
        VStack(alignment: .leading, spacing: MedicationDesignSystem.Spacing.sm) {
            Text(title)
                .font(MedicationDesignSystem.Typography.textSmSemiBold)
                .foregroundColor(MedicationDesignSystem.Colors.textPrimary)
            
            Button(action: { showPicker = true }) {
                HStack {
                    Image(systemName: "calendar")
                        .font(.system(size: 16, weight: .medium))
                        .foregroundColor(MedicationDesignSystem.Colors.gray60)
                    
                    Text(date, style: .date)
                        .font(MedicationDesignSystem.Typography.textMdRegular)
                        .foregroundColor(MedicationDesignSystem.Colors.textPrimary)
                    
                    Spacer()
                    
                    Image(systemName: "chevron.down")
                        .font(.system(size: 12, weight: .medium))
                        .foregroundColor(MedicationDesignSystem.Colors.gray60)
                }
                .padding(MedicationDesignSystem.Spacing.lg)
                .background(MedicationDesignSystem.Colors.screenBackground)
                .clipShape(RoundedRectangle(cornerRadius: MedicationDesignSystem.CornerRadius.medium))
                .overlay(
                    RoundedRectangle(cornerRadius: MedicationDesignSystem.CornerRadius.medium)
                        .stroke(MedicationDesignSystem.Colors.gray30, lineWidth: 1)
                )
            }
            .buttonStyle(.plain)
            .sheet(isPresented: $showPicker) {
                DatePickerSheet(date: $date)
                    .presentationDetents([.medium])
            }
        }
    }
}

// MARK: - Picker Sheet

struct PickerSheet: View {
    @Environment(\.dismiss) private var dismiss
    let title: String
    let options: [String]
    let selected: String
    let onSelect: (String) -> Void
    
    var body: some View {
        NavigationStack {
            List {
                ForEach(options, id: \.self) { option in
                    Button(action: { onSelect(option) }) {
                        HStack {
                            Text(option)
                                .font(MedicationDesignSystem.Typography.textMdRegular)
                                .foregroundColor(MedicationDesignSystem.Colors.textPrimary)
                            
                            Spacer()
                            
                            if option == selected {
                                Image(systemName: "checkmark")
                                    .font(.system(size: 14, weight: .semibold))
                                    .foregroundColor(MedicationDesignSystem.Colors.brand50)
                            }
                        }
                    }
                }
            }
            .navigationTitle(title)
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button("Done") { dismiss() }
                }
            }
        }
    }
}

// MARK: - Time Picker Sheet

struct TimePickerSheet: View {
    @Environment(\.dismiss) private var dismiss
    @Binding var time: Date
    
    var body: some View {
        NavigationStack {
            VStack {
                DatePicker(
                    "Select Time",
                    selection: $time,
                    displayedComponents: .hourAndMinute
                )
                .datePickerStyle(.wheel)
                .labelsHidden()
            }
            .navigationTitle("Select Time")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button("Done") { dismiss() }
                }
            }
        }
    }
}

// MARK: - Date Picker Sheet

struct DatePickerSheet: View {
    @Environment(\.dismiss) private var dismiss
    @Binding var date: Date
    
    var body: some View {
        NavigationStack {
            VStack {
                DatePicker(
                    "Select Date",
                    selection: $date,
                    displayedComponents: .date
                )
                .datePickerStyle(.graphical)
                .labelsHidden()
            }
            .navigationTitle("Select Date")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button("Done") { dismiss() }
                }
            }
        }
    }
}

// MARK: - Preview

#Preview {
    NavigationStack {
        AddMedicationFormView(prefilledDrug: DrugDatabaseItem.sampleDrugs.first)
    }
    .modelContainer(for: [Medication.self], inMemory: true)
}
