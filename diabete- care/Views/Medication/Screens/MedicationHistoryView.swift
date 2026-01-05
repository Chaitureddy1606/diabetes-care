//
//  MedicationHistoryView.swift
//  diabete- care
//
//  Medication History and Tracking View
//

import SwiftUI
import SwiftData

struct MedicationHistoryView: View {
    @Environment(\.dismiss) private var dismiss
    @Environment(\.modelContext) private var modelContext
    @Query(sort: \MedicationLog.createdAt, order: .reverse) private var logs: [MedicationLog]
    @Query private var medications: [Medication]
    
    @State private var selectedFilter: HistoryFilter = .all
    @State private var selectedDate: Date = Date()
    @State private var showDatePicker = false
    
    enum HistoryFilter: String, CaseIterable {
        case all = "All"
        case taken = "Taken"
        case skipped = "Skipped"
        case missed = "Missed"
    }
    
    private var filteredLogs: [MedicationLog] {
        let calendar = Calendar.current
        let filtered = logs.filter { log in
            calendar.isDate(log.createdAt, inSameDayAs: selectedDate)
        }
        
        switch selectedFilter {
        case .all:
            return filtered
        case .taken:
            return filtered.filter { $0.status == .taken }
        case .skipped:
            return filtered.filter { $0.status == .skipped }
        case .missed:
            return filtered.filter { $0.status == .missed }
        }
    }
    
    private var groupedLogs: [Date: [MedicationLog]] {
        Dictionary(grouping: filteredLogs) { log in
            Calendar.current.startOfDay(for: log.createdAt)
        }
    }
    
    private var stats: (taken: Int, skipped: Int, missed: Int, adherence: Double) {
        let taken = filteredLogs.filter { $0.status == .taken }.count
        let skipped = filteredLogs.filter { $0.status == .skipped }.count
        let missed = filteredLogs.filter { $0.status == .missed }.count
        let total = taken + skipped + missed
        let adherence = total > 0 ? Double(taken) / Double(total) * 100 : 0
        return (taken, skipped, missed, adherence)
    }
    
    var body: some View {
        VStack(spacing: 0) {
            // Top Navigation
            MedicationTopNav(
                title: "History",
                showBackButton: true,
                showRightIcon: true,
                rightIcon: "calendar",
                onBack: { dismiss() },
                onRightAction: { showDatePicker = true }
            )
            
            ScrollView {
                VStack(spacing: MedicationDesignSystem.Spacing.section) {
                    // Date Selector
                    dateSelector
                    
                    // Stats Cards
                    statsSection
                    
                    // Filter Tabs
                    filterTabs
                    
                    // History List
                    historyList
                }
                .padding(.horizontal, MedicationDesignSystem.Spacing.xl)
                .padding(.vertical, MedicationDesignSystem.Spacing.xxl)
            }
        }
        .background(MedicationDesignSystem.Colors.screenBackground)
        .navigationBarHidden(true)
        .sheet(isPresented: $showDatePicker) {
            DatePickerSheet(date: $selectedDate)
                .presentationDetents([.medium])
        }
    }
    
    // MARK: - Date Selector
    
    private var dateSelector: some View {
        HStack(spacing: MedicationDesignSystem.Spacing.lg) {
            Button(action: { changeDate(by: -1) }) {
                Image(systemName: "chevron.left")
                    .font(.system(size: 14, weight: .semibold))
                    .foregroundColor(MedicationDesignSystem.Colors.textPrimary)
                    .frame(width: 32, height: 32)
                    .background(MedicationDesignSystem.Colors.gray5)
                    .clipShape(Circle())
            }
            
            Spacer()
            
            Button(action: { showDatePicker = true }) {
                VStack(spacing: MedicationDesignSystem.Spacing.xs) {
                    Text(formattedDate)
                        .font(MedicationDesignSystem.Typography.textMdSemiBold)
                        .foregroundColor(MedicationDesignSystem.Colors.textPrimary)
                    
                    Text(isToday ? "Today" : formattedWeekday)
                        .font(MedicationDesignSystem.Typography.textSmRegular)
                        .foregroundColor(MedicationDesignSystem.Colors.textSecondary)
                }
            }
            
            Spacer()
            
            Button(action: { changeDate(by: 1) }) {
                Image(systemName: "chevron.right")
                    .font(.system(size: 14, weight: .semibold))
                    .foregroundColor(MedicationDesignSystem.Colors.textPrimary)
                    .frame(width: 32, height: 32)
                    .background(MedicationDesignSystem.Colors.gray5)
                    .clipShape(Circle())
            }
            .disabled(Calendar.current.isDateInToday(selectedDate))
            .opacity(Calendar.current.isDateInToday(selectedDate) ? 0.5 : 1)
        }
        .padding(MedicationDesignSystem.Spacing.xl)
        .medicationCard()
    }
    
    // MARK: - Stats Section
    
    private var statsSection: some View {
        VStack(spacing: MedicationDesignSystem.Spacing.lg) {
            // Adherence Ring
            HStack(spacing: MedicationDesignSystem.Spacing.xl) {
                // Ring
                ZStack {
                    Circle()
                        .stroke(MedicationDesignSystem.Colors.gray20, lineWidth: 8)
                        .frame(width: 80, height: 80)
                    
                    Circle()
                        .trim(from: 0, to: stats.adherence / 100)
                        .stroke(
                            MedicationDesignSystem.Colors.brand50,
                            style: StrokeStyle(lineWidth: 8, lineCap: .round)
                        )
                        .frame(width: 80, height: 80)
                        .rotationEffect(.degrees(-90))
                    
                    VStack(spacing: 0) {
                        Text("\(Int(stats.adherence))%")
                            .font(MedicationDesignSystem.Typography.textMdBold)
                            .foregroundColor(MedicationDesignSystem.Colors.textPrimary)
                        
                        Text("Adherence")
                            .font(MedicationDesignSystem.Typography.textXsRegular)
                            .foregroundColor(MedicationDesignSystem.Colors.textSecondary)
                    }
                }
                
                Spacer()
                
                // Stats
                VStack(alignment: .leading, spacing: MedicationDesignSystem.Spacing.md) {
                    StatRow(icon: "checkmark.circle.fill", color: MedicationDesignSystem.Colors.success, label: "Taken", value: "\(stats.taken)")
                    StatRow(icon: "xmark.circle.fill", color: MedicationDesignSystem.Colors.gray40, label: "Skipped", value: "\(stats.skipped)")
                    StatRow(icon: "exclamationmark.circle.fill", color: MedicationDesignSystem.Colors.destructive, label: "Missed", value: "\(stats.missed)")
                }
            }
        }
        .padding(MedicationDesignSystem.Spacing.xl)
        .medicationCard()
    }
    
    // MARK: - Filter Tabs
    
    private var filterTabs: some View {
        HStack(spacing: MedicationDesignSystem.Spacing.md) {
            ForEach(HistoryFilter.allCases, id: \.self) { filter in
                Button(action: {
                    withAnimation(.spring(response: 0.3, dampingFraction: 0.7)) {
                        selectedFilter = filter
                    }
                }) {
                    Text(filter.rawValue)
                        .font(MedicationDesignSystem.Typography.textSmMedium)
                        .foregroundColor(selectedFilter == filter ? .white : MedicationDesignSystem.Colors.textSecondary)
                        .padding(.horizontal, 16)
                        .padding(.vertical, 8)
                        .background(selectedFilter == filter ? MedicationDesignSystem.Colors.brand50 : MedicationDesignSystem.Colors.gray5)
                        .clipShape(RoundedRectangle(cornerRadius: MedicationDesignSystem.CornerRadius.pill))
                }
            }
        }
    }
    
    // MARK: - History List
    
    private var historyList: some View {
        VStack(alignment: .leading, spacing: MedicationDesignSystem.Spacing.lg) {
            if filteredLogs.isEmpty {
                emptyState
            } else {
                ForEach(filteredLogs) { log in
                    HistoryLogRow(log: log)
                }
            }
        }
    }
    
    // MARK: - Empty State
    
    private var emptyState: some View {
        VStack(spacing: MedicationDesignSystem.Spacing.xl) {
            Image(systemName: "clock.arrow.circlepath")
                .font(.system(size: 48, weight: .light))
                .foregroundColor(MedicationDesignSystem.Colors.gray40)
            
            Text("No History")
                .font(MedicationDesignSystem.Typography.textMdSemiBold)
                .foregroundColor(MedicationDesignSystem.Colors.textPrimary)
            
            Text("No medication history for this date. Take your medications to see them here.")
                .font(MedicationDesignSystem.Typography.textSmRegular)
                .foregroundColor(MedicationDesignSystem.Colors.textSecondary)
                .multilineTextAlignment(.center)
        }
        .frame(maxWidth: .infinity)
        .padding(MedicationDesignSystem.Spacing.page)
        .medicationCard()
    }
    
    // MARK: - Helper Properties
    
    private var formattedDate: String {
        let formatter = DateFormatter()
        formatter.dateFormat = "MMMM d, yyyy"
        return formatter.string(from: selectedDate)
    }
    
    private var formattedWeekday: String {
        let formatter = DateFormatter()
        formatter.dateFormat = "EEEE"
        return formatter.string(from: selectedDate)
    }
    
    private var isToday: Bool {
        Calendar.current.isDateInToday(selectedDate)
    }
    
    // MARK: - Actions
    
    private func changeDate(by days: Int) {
        if let newDate = Calendar.current.date(byAdding: .day, value: days, to: selectedDate) {
            withAnimation(.spring(response: 0.3, dampingFraction: 0.7)) {
                selectedDate = newDate
            }
        }
    }
}

// MARK: - Stat Row

struct StatRow: View {
    let icon: String
    let color: Color
    let label: String
    let value: String
    
    var body: some View {
        HStack(spacing: MedicationDesignSystem.Spacing.md) {
            Image(systemName: icon)
                .font(.system(size: 16, weight: .medium))
                .foregroundColor(color)
            
            Text(label)
                .font(MedicationDesignSystem.Typography.textSmRegular)
                .foregroundColor(MedicationDesignSystem.Colors.textSecondary)
            
            Spacer()
            
            Text(value)
                .font(MedicationDesignSystem.Typography.textSmSemiBold)
                .foregroundColor(MedicationDesignSystem.Colors.textPrimary)
        }
    }
}

// MARK: - History Log Row

struct HistoryLogRow: View {
    let log: MedicationLog
    
    var body: some View {
        HStack(spacing: MedicationDesignSystem.Spacing.lg) {
            // Status Icon
            ZStack {
                Circle()
                    .fill(log.status.color.opacity(0.1))
                    .frame(width: 40, height: 40)
                
                Image(systemName: log.status.icon)
                    .font(.system(size: 16, weight: .medium))
                    .foregroundColor(log.status.color)
            }
            
            // Info
            VStack(alignment: .leading, spacing: MedicationDesignSystem.Spacing.xs) {
                Text(log.medication?.displayName ?? "Unknown")
                    .font(MedicationDesignSystem.Typography.textSmSemiBold)
                    .foregroundColor(MedicationDesignSystem.Colors.textPrimary)
                
                HStack(spacing: MedicationDesignSystem.Spacing.sm) {
                    Text(log.medication?.dosage ?? "")
                        .font(MedicationDesignSystem.Typography.textXsRegular)
                        .foregroundColor(MedicationDesignSystem.Colors.textSecondary)
                    
                    if let actualTime = log.actualTime {
                        Circle()
                            .fill(MedicationDesignSystem.Colors.gray30)
                            .frame(width: 3, height: 3)
                        
                        Text(actualTime, style: .time)
                            .font(MedicationDesignSystem.Typography.textXsRegular)
                            .foregroundColor(MedicationDesignSystem.Colors.textSecondary)
                    }
                }
            }
            
            Spacer()
            
            // Status Badge
            Text(log.status.displayName)
                .font(MedicationDesignSystem.Typography.textXsMedium)
                .foregroundColor(log.status.color)
                .padding(.horizontal, 8)
                .padding(.vertical, 4)
                .background(log.status.color.opacity(0.1))
                .clipShape(RoundedRectangle(cornerRadius: 6))
        }
        .padding(MedicationDesignSystem.Spacing.lg)
        .background(MedicationDesignSystem.Colors.gray5)
        .clipShape(RoundedRectangle(cornerRadius: MedicationDesignSystem.CornerRadius.large))
        .overlay(
            RoundedRectangle(cornerRadius: MedicationDesignSystem.CornerRadius.large)
                .stroke(MedicationDesignSystem.Colors.gray20, lineWidth: 1)
        )
    }
}

// MARK: - Preview

#Preview {
    MedicationHistoryView()
        .modelContainer(for: [Medication.self, MedicationLog.self], inMemory: true)
}

