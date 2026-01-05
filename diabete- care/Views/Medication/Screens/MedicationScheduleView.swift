//
//  MedicationScheduleView.swift
//  diabete- care
//
//  Medication Schedule with Daily, Weekly, and Monthly Calendar Views
//

import SwiftUI
import SwiftData

// MARK: - Schedule View Mode

enum ScheduleViewMode: String, CaseIterable {
    case daily = "Daily"
    case monthly = "Monthly"
    
    var icon: String {
        switch self {
        case .daily: return "calendar.day.timeline.left"
        case .monthly: return "calendar"
        }
    }
}

// MARK: - Medication Schedule View

struct MedicationScheduleView: View {
    @Environment(\.dismiss) private var dismiss
    @Environment(\.modelContext) private var modelContext
    @Query private var medications: [Medication]
    @Query private var medicationLogs: [MedicationLog]
    
    @State private var selectedDate = Date()
    @State private var viewMode: ScheduleViewMode = .daily
    @State private var showAddMedication = false
    @State private var selectedMedication: Medication?
    
    var body: some View {
        VStack(spacing: 0) {
            // Navigation Header
            scheduleHeader
            
            // Week Strip (for daily view)
            if viewMode == .daily {
                weekStripView
            }
            
            // View Mode Picker
            viewModePicker
            
            // Content
            ScrollView {
                switch viewMode {
                case .daily:
                    dailyScheduleContent
                case .monthly:
                    monthlyCalendarContent
                }
            }
        }
        .background(MedicationDesignSystem.Colors.screenBackground)
        .navigationBarHidden(true)
        .sheet(isPresented: $showAddMedication) {
            MedicationSearchSheet()
                .presentationDetents([.large])
                .presentationDragIndicator(.visible)
        }
        .sheet(item: $selectedMedication) { medication in
            NavigationStack {
                MedicationDetailView(medication: medication)
            }
        }
    }
    
    // MARK: - Schedule Header
    
    private var scheduleHeader: some View {
        HStack {
            Button(action: { dismiss() }) {
                Image(systemName: "chevron.left")
                    .font(.system(size: 18, weight: .semibold))
                    .foregroundColor(MedicationDesignSystem.Colors.textPrimary)
            }
            
            Spacer()
            
            Text("Medication Schedule (\(viewMode.rawValue))")
                .font(MedicationDesignSystem.Typography.textMdSemiBold)
                .foregroundColor(MedicationDesignSystem.Colors.textPrimary)
            
            Spacer()
            
            Button(action: {}) {
                Image(systemName: "calendar")
                    .font(.system(size: 18, weight: .medium))
                    .foregroundColor(MedicationDesignSystem.Colors.textPrimary)
            }
        }
        .padding(.horizontal, MedicationDesignSystem.Spacing.xl)
        .padding(.vertical, MedicationDesignSystem.Spacing.lg)
        .background(MedicationDesignSystem.Colors.screenBackground)
    }
    
    // MARK: - Week Strip View
    
    private var weekStripView: some View {
        ScrollView(.horizontal, showsIndicators: false) {
            HStack(spacing: MedicationDesignSystem.Spacing.md) {
                ForEach(weekDates, id: \.self) { date in
                    MedicationDayCell(
                        date: date,
                        isSelected: Calendar.current.isDate(date, inSameDayAs: selectedDate),
                        hasMedication: hasMedicationsForDate(date),
                        medicationStatus: getMedicationStatusForDate(date)
                    )
                    .onTapGesture {
                        withAnimation(.spring(response: 0.3, dampingFraction: 0.7)) {
                            selectedDate = date
                        }
                    }
                }
            }
            .padding(.horizontal, MedicationDesignSystem.Spacing.xl)
            .padding(.vertical, MedicationDesignSystem.Spacing.md)
        }
        .background(MedicationDesignSystem.Colors.screenBackground)
    }
    
    // MARK: - View Mode Picker
    
    private var viewModePicker: some View {
        HStack(spacing: 0) {
            ForEach(ScheduleViewMode.allCases, id: \.self) { mode in
                Button(action: {
                    withAnimation(.spring(response: 0.3, dampingFraction: 0.7)) {
                        viewMode = mode
                    }
                }) {
                    Text(mode.rawValue)
                        .font(MedicationDesignSystem.Typography.textSmSemiBold)
                        .foregroundColor(viewMode == mode ? .white : MedicationDesignSystem.Colors.textSecondary)
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 10)
                        .background(viewMode == mode ? MedicationDesignSystem.Colors.brand50 : Color.clear)
                        .clipShape(RoundedRectangle(cornerRadius: 8))
                }
            }
        }
        .padding(4)
        .background(MedicationDesignSystem.Colors.gray5)
        .clipShape(RoundedRectangle(cornerRadius: 12))
        .padding(.horizontal, MedicationDesignSystem.Spacing.xl)
        .padding(.vertical, MedicationDesignSystem.Spacing.md)
    }
    
    // MARK: - Daily Schedule Content
    
    private var dailyScheduleContent: some View {
        VStack(spacing: 0) {
            if medicationsForSelectedDate.isEmpty {
                emptyDayView
            } else {
                // Timeline View
                ForEach(timeSlots, id: \.self) { hour in
                    TimeSlotRow(
                        hour: hour,
                        medications: medicationsForTimeSlot(hour),
                        onMedicationTap: { medication in
                            selectedMedication = medication
                        },
                        onTaken: { medication in
                            markAsTaken(medication)
                        },
                        onSkipped: { medication in
                            markAsSkipped(medication)
                        }
                    )
                }
            }
        }
        .padding(.horizontal, MedicationDesignSystem.Spacing.xl)
        .padding(.vertical, MedicationDesignSystem.Spacing.lg)
    }
    
    // MARK: - Monthly Calendar Content
    
    private var monthlyCalendarContent: some View {
        VStack(spacing: MedicationDesignSystem.Spacing.xl) {
            // Year Picker
            HStack {
                Spacer()
                
                Button(action: {}) {
                    HStack(spacing: MedicationDesignSystem.Spacing.sm) {
                        Image(systemName: "calendar")
                            .font(.system(size: 14))
                        Text(yearString)
                            .font(MedicationDesignSystem.Typography.textSmMedium)
                        Image(systemName: "chevron.down")
                            .font(.system(size: 10))
                    }
                    .foregroundColor(MedicationDesignSystem.Colors.textSecondary)
                    .padding(.horizontal, 12)
                    .padding(.vertical, 8)
                    .background(MedicationDesignSystem.Colors.gray5)
                    .clipShape(RoundedRectangle(cornerRadius: 8))
                }
            }
            .padding(.horizontal, MedicationDesignSystem.Spacing.xl)
            
            // Weekday Headers
            HStack(spacing: 0) {
                ForEach(["M", "T", "W", "T", "F", "S", "S"], id: \.self) { day in
                    Text(day)
                        .font(MedicationDesignSystem.Typography.textSmMedium)
                        .foregroundColor(MedicationDesignSystem.Colors.textSecondary)
                        .frame(maxWidth: .infinity)
                }
            }
            .padding(.horizontal, MedicationDesignSystem.Spacing.xl)
            
            // Calendar Months
            ForEach(visibleMonths, id: \.self) { month in
                MonthCalendarView(
                    month: month,
                    selectedDate: $selectedDate,
                    getMedicationStatus: getMedicationStatusForDate
                )
            }
        }
        .padding(.vertical, MedicationDesignSystem.Spacing.lg)
    }
    
    // MARK: - Empty Day View
    
    private var emptyDayView: some View {
        VStack(spacing: MedicationDesignSystem.Spacing.xl) {
            // Pill bottle illustration
            ZStack {
                RoundedRectangle(cornerRadius: 16)
                    .fill(MedicationDesignSystem.Colors.gray5)
                    .frame(width: 200, height: 280)
                
                VStack(spacing: 12) {
                    Image(systemName: "pills.fill")
                        .font(.system(size: 60, weight: .light))
                        .foregroundColor(MedicationDesignSystem.Colors.brand50)
                    
                    Text("No medications")
                        .font(MedicationDesignSystem.Typography.textMdSemiBold)
                        .foregroundColor(MedicationDesignSystem.Colors.textPrimary)
                }
            }
            
            VStack(spacing: MedicationDesignSystem.Spacing.md) {
                Text("You have no medications today.")
                    .font(MedicationDesignSystem.Typography.headingXsBold)
                    .foregroundColor(MedicationDesignSystem.Colors.textPrimary)
                    .multilineTextAlignment(.center)
                
                Text("Let's add a new one to improve your health state.")
                    .font(MedicationDesignSystem.Typography.paragraphMd)
                    .foregroundColor(MedicationDesignSystem.Colors.textSecondary)
                    .multilineTextAlignment(.center)
            }
            
            Button(action: { showAddMedication = true }) {
                HStack(spacing: MedicationDesignSystem.Spacing.md) {
                    Text("Add Medication")
                        .font(MedicationDesignSystem.Typography.textMdSemiBold)
                    Image(systemName: "plus")
                        .font(.system(size: 14, weight: .semibold))
                }
                .foregroundColor(.white)
                .frame(maxWidth: .infinity)
                .padding(.vertical, 14)
                .background(MedicationDesignSystem.Colors.brand50)
                .clipShape(RoundedRectangle(cornerRadius: MedicationDesignSystem.CornerRadius.xLarge))
            }
        }
        .padding(MedicationDesignSystem.Spacing.page)
    }
    
    // MARK: - Computed Properties
    
    private var weekDates: [Date] {
        let calendar = Calendar.current
        let startOfWeek = calendar.date(from: calendar.dateComponents([.yearForWeekOfYear, .weekOfYear], from: selectedDate))!
        return (0..<8).compactMap { calendar.date(byAdding: .day, value: $0, to: startOfWeek) }
    }
    
    private var timeSlots: [Int] {
        Array(7...23) // 7 AM to 11 PM
    }
    
    private var yearString: String {
        let formatter = DateFormatter()
        formatter.dateFormat = "yyyy"
        return formatter.string(from: selectedDate)
    }
    
    private var visibleMonths: [Date] {
        let calendar = Calendar.current
        let currentMonth = calendar.date(from: calendar.dateComponents([.year, .month], from: selectedDate))!
        return (0..<3).compactMap { calendar.date(byAdding: .month, value: $0, to: currentMonth) }
    }
    
    private var medicationsForSelectedDate: [Medication] {
        let calendar = Calendar.current
        let weekday = calendar.component(.weekday, from: selectedDate)
        let adjustedWeekday = weekday == 1 ? 7 : weekday - 1
        
        return medications.filter { medication in
            guard let day = Weekday(rawValue: adjustedWeekday) else { return false }
            return medication.selectedDays.contains(day)
        }
    }
    
    // MARK: - Helper Functions
    
    private func hasMedicationsForDate(_ date: Date) -> Bool {
        let calendar = Calendar.current
        let weekday = calendar.component(.weekday, from: date)
        let adjustedWeekday = weekday == 1 ? 7 : weekday - 1
        
        return medications.contains { medication in
            guard let day = Weekday(rawValue: adjustedWeekday) else { return false }
            return medication.selectedDays.contains(day)
        }
    }
    
    private func getMedicationStatusForDate(_ date: Date) -> MedicationDayStatus {
        let calendar = Calendar.current
        
        // Check if date is in the future
        if date > Date() {
            return .future
        }
        
        // Get logs for this date
        let logsForDate = medicationLogs.filter { log in
            calendar.isDate(log.scheduledTime, inSameDayAs: date)
        }
        
        if logsForDate.isEmpty {
            return hasMedicationsForDate(date) ? .missed : .none
        }
        
        let allTaken = logsForDate.allSatisfy { $0.status == .taken }
        let allSkipped = logsForDate.allSatisfy { $0.status == .skipped }
        let hasMixed = logsForDate.contains { $0.status == .taken } && logsForDate.contains { $0.status == .skipped }
        
        if allTaken { return .taken }
        if allSkipped { return .skipped }
        if hasMixed { return .partial }
        
        return .none
    }
    
    private func medicationsForTimeSlot(_ hour: Int) -> [Medication] {
        medicationsForSelectedDate.filter { medication in
            let calendar = Calendar.current
            let medicationHour = calendar.component(.hour, from: medication.scheduledTime)
            return medicationHour == hour
        }
    }
    
    private func markAsTaken(_ medication: Medication) {
        let log = MedicationLog(
            medication: medication,
            scheduledTime: medication.scheduledTime,
            actualTime: Date(),
            status: .taken
        )
        modelContext.insert(log)
    }
    
    private func markAsSkipped(_ medication: Medication) {
        let log = MedicationLog(
            medication: medication,
            scheduledTime: medication.scheduledTime,
            actualTime: Date(),
            status: .skipped
        )
        modelContext.insert(log)
    }
}

// MARK: - Medication Day Status

enum MedicationDayStatus {
    case none
    case taken
    case skipped
    case partial
    case missed
    case future
    
    var color: Color {
        switch self {
        case .none: return .clear
        case .taken: return MedicationDesignSystem.Colors.brand50
        case .skipped: return Color(hex: "EF4444")
        case .partial: return Color(hex: "F59E0B")
        case .missed: return Color(hex: "EF4444").opacity(0.5)
        case .future: return MedicationDesignSystem.Colors.gray20
        }
    }
    
    var icon: String? {
        switch self {
        case .taken: return "checkmark"
        case .skipped, .missed: return "xmark"
        case .partial: return "minus"
        default: return nil
        }
    }
}

// MARK: - Day Cell

struct MedicationDayCell: View {
    let date: Date
    let isSelected: Bool
    let hasMedication: Bool
    let medicationStatus: MedicationDayStatus
    
    private var dayName: String {
        let formatter = DateFormatter()
        formatter.dateFormat = "E"
        return String(formatter.string(from: date).prefix(1))
    }
    
    private var dayNumber: String {
        let formatter = DateFormatter()
        formatter.dateFormat = "d"
        return formatter.string(from: date)
    }
    
    var body: some View {
        VStack(spacing: MedicationDesignSystem.Spacing.sm) {
            Text(dayName)
                .font(MedicationDesignSystem.Typography.textXsMedium)
                .foregroundColor(isSelected ? MedicationDesignSystem.Colors.brand50 : MedicationDesignSystem.Colors.textSecondary)
            
            ZStack {
                Circle()
                    .fill(isSelected ? MedicationDesignSystem.Colors.brand50 : Color.clear)
                    .frame(width: 36, height: 36)
                
                Text(dayNumber)
                    .font(MedicationDesignSystem.Typography.textSmSemiBold)
                    .foregroundColor(isSelected ? .white : MedicationDesignSystem.Colors.textPrimary)
            }
            
            // Status indicator
            if hasMedication {
                Circle()
                    .fill(medicationStatus.color)
                    .frame(width: 6, height: 6)
            } else {
                Circle()
                    .fill(Color.clear)
                    .frame(width: 6, height: 6)
            }
        }
        .frame(width: 36)
    }
}

// MARK: - Time Slot Row

struct TimeSlotRow: View {
    let hour: Int
    let medications: [Medication]
    let onMedicationTap: (Medication) -> Void
    let onTaken: (Medication) -> Void
    let onSkipped: (Medication) -> Void
    
    private var timeString: String {
        let formatter = DateFormatter()
        formatter.dateFormat = "h a"
        let calendar = Calendar.current
        let date = calendar.date(bySettingHour: hour, minute: 0, second: 0, of: Date())!
        return formatter.string(from: date)
    }
    
    var body: some View {
        HStack(alignment: .top, spacing: MedicationDesignSystem.Spacing.xl) {
            // Time label
            Text(timeString)
                .font(MedicationDesignSystem.Typography.textXsRegular)
                .foregroundColor(MedicationDesignSystem.Colors.textSecondary)
                .frame(width: 50, alignment: .trailing)
            
            // Timeline line
            VStack(spacing: 0) {
                Circle()
                    .fill(medications.isEmpty ? MedicationDesignSystem.Colors.gray20 : MedicationDesignSystem.Colors.brand50)
                    .frame(width: 8, height: 8)
                
                Rectangle()
                    .fill(MedicationDesignSystem.Colors.gray20)
                    .frame(width: 1)
                    .frame(minHeight: medications.isEmpty ? 40 : 100)
            }
            
            // Medications
            VStack(spacing: MedicationDesignSystem.Spacing.md) {
                ForEach(medications) { medication in
                    ScheduleMedicationCard(
                        medication: medication,
                        onTap: { onMedicationTap(medication) },
                        onTaken: { onTaken(medication) },
                        onSkipped: { onSkipped(medication) }
                    )
                }
            }
            .frame(maxWidth: .infinity, alignment: .leading)
        }
    }
}

// MARK: - Schedule Medication Card

struct ScheduleMedicationCard: View {
    let medication: Medication
    let onTap: () -> Void
    let onTaken: () -> Void
    let onSkipped: () -> Void
    
    @State private var status: MedicationLogStatus?
    
    var body: some View {
        Button(action: onTap) {
            HStack(spacing: MedicationDesignSystem.Spacing.lg) {
                PillShapeView(shape: medication.shape, size: 44, color: medication.color)
                
                VStack(alignment: .leading, spacing: MedicationDesignSystem.Spacing.xs) {
                    Text("\(medication.displayName) (\(medication.subtitle))")
                        .font(MedicationDesignSystem.Typography.textSmSemiBold)
                        .foregroundColor(MedicationDesignSystem.Colors.textPrimary)
                    
                    HStack(spacing: MedicationDesignSystem.Spacing.sm) {
                        Text("\(medication.amount) \(medication.dosageUnit.displayName.lowercased())")
                            .font(MedicationDesignSystem.Typography.textXsRegular)
                        
                        Text("•")
                        
                        Text("Before Eating")
                            .font(MedicationDesignSystem.Typography.textXsRegular)
                    }
                    .foregroundColor(MedicationDesignSystem.Colors.textSecondary)
                    
                    // Status
                    if let status = status {
                        HStack(spacing: MedicationDesignSystem.Spacing.xs) {
                            Image(systemName: status == .taken ? "checkmark.circle.fill" : "xmark.circle.fill")
                                .font(.system(size: 12))
                            Text(status == .taken ? "Taken" : "Skipped")
                                .font(MedicationDesignSystem.Typography.textXsMedium)
                        }
                        .foregroundColor(status == .taken ? MedicationDesignSystem.Colors.brand50 : Color(hex: "EF4444"))
                    }
                }
                
                Spacer()
                
                Image(systemName: "chevron.right")
                    .font(.system(size: 14, weight: .medium))
                    .foregroundColor(MedicationDesignSystem.Colors.gray40)
            }
            .padding(MedicationDesignSystem.Spacing.lg)
            .background(MedicationDesignSystem.Colors.screenBackground)
            .clipShape(RoundedRectangle(cornerRadius: MedicationDesignSystem.CornerRadius.large))
            .overlay(
                RoundedRectangle(cornerRadius: MedicationDesignSystem.CornerRadius.large)
                    .stroke(MedicationDesignSystem.Colors.gray20, lineWidth: 1)
            )
        }
        .buttonStyle(.plain)
    }
}

// MARK: - Month Calendar View

struct MonthCalendarView: View {
    let month: Date
    @Binding var selectedDate: Date
    let getMedicationStatus: (Date) -> MedicationDayStatus
    
    private var monthName: String {
        let formatter = DateFormatter()
        formatter.dateFormat = "MMMM"
        return formatter.string(from: month)
    }
    
    private var daysInMonth: [Date?] {
        let calendar = Calendar.current
        let range = calendar.range(of: .day, in: .month, for: month)!
        let firstDayOfMonth = calendar.date(from: calendar.dateComponents([.year, .month], from: month))!
        let firstWeekday = calendar.component(.weekday, from: firstDayOfMonth)
        
        // Adjust for Monday start (1 = Monday, 7 = Sunday)
        let adjustedFirstWeekday = firstWeekday == 1 ? 7 : firstWeekday - 1
        
        var days: [Date?] = Array(repeating: nil, count: adjustedFirstWeekday - 1)
        
        for day in range {
            if let date = calendar.date(byAdding: .day, value: day - 1, to: firstDayOfMonth) {
                days.append(date)
            }
        }
        
        // Fill remaining cells to complete the grid
        while days.count % 7 != 0 {
            days.append(nil)
        }
        
        return days
    }
    
    var body: some View {
        VStack(alignment: .leading, spacing: MedicationDesignSystem.Spacing.lg) {
            Text(monthName)
                .font(MedicationDesignSystem.Typography.headingXsBold)
                .foregroundColor(MedicationDesignSystem.Colors.textPrimary)
                .padding(.horizontal, MedicationDesignSystem.Spacing.xl)
            
            LazyVGrid(columns: Array(repeating: GridItem(.flexible(), spacing: 0), count: 7), spacing: MedicationDesignSystem.Spacing.md) {
                ForEach(Array(daysInMonth.enumerated()), id: \.offset) { index, date in
                    if let date = date {
                        CalendarDayCell(
                            date: date,
                            isSelected: Calendar.current.isDate(date, inSameDayAs: selectedDate),
                            status: getMedicationStatus(date)
                        )
                        .onTapGesture {
                            withAnimation(.spring(response: 0.3, dampingFraction: 0.7)) {
                                selectedDate = date
                            }
                        }
                    } else {
                        Color.clear
                            .frame(height: 64)
                    }
                }
            }
            .padding(.horizontal, MedicationDesignSystem.Spacing.xl)
        }
    }
}

// MARK: - Calendar Day Cell

struct CalendarDayCell: View {
    let date: Date
    let isSelected: Bool
    let status: MedicationDayStatus
    
    private var dayNumber: String {
        let formatter = DateFormatter()
        formatter.dateFormat = "d"
        return formatter.string(from: date)
    }
    
    private var isToday: Bool {
        Calendar.current.isDateInToday(date)
    }
    
    var body: some View {
        VStack(spacing: MedicationDesignSystem.Spacing.sm) {
            Text(dayNumber)
                .font(MedicationDesignSystem.Typography.textSmMedium)
                .foregroundColor(isSelected ? MedicationDesignSystem.Colors.brand50 : MedicationDesignSystem.Colors.textPrimary)
            
            // Status indicator
            ZStack {
                Circle()
                    .fill(status.color.opacity(0.2))
                    .frame(width: 28, height: 28)
                
                if let icon = status.icon {
                    Image(systemName: icon)
                        .font(.system(size: 12, weight: .bold))
                        .foregroundColor(status.color)
                } else if status == .future {
                    Circle()
                        .stroke(MedicationDesignSystem.Colors.gray30, lineWidth: 1)
                        .frame(width: 28, height: 28)
                }
            }
        }
        .frame(height: 64)
        .overlay(
            isToday ?
            RoundedRectangle(cornerRadius: 8)
                .stroke(MedicationDesignSystem.Colors.brand50, lineWidth: 2)
            : nil
        )
    }
}

// MARK: - Preview

#Preview {
    NavigationStack {
        MedicationScheduleView()
            .modelContainer(for: [Medication.self, MedicationLog.self, MedicationReminder.self], inMemory: true)
    }
}

