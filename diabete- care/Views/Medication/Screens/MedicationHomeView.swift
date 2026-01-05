//
//  MedicationHomeView.swift
//  diabete- care
//
//  Main dashboard for Medication Management
//

import SwiftUI
import SwiftData

struct MedicationHomeView: View {
    @Environment(\.modelContext) private var modelContext
    @Query private var medications: [Medication]
    @State private var showAddMedication = false
    @State private var showSearch = false
    @State private var showInteractionChecker = false
    @State private var showReminders = false
    @State private var showSchedule = false
    @State private var showInsights = false
    @State private var showTimeline = false
    @State private var selectedMedication: Medication?
    
    private var userName: String = "Holo"
    
    var body: some View {
        ScrollView {
            VStack(spacing: 0) {
                // Header Section (Dark)
                headerSection
                
                // Content Section (Light)
                contentSection
            }
        }
        .background(MedicationDesignSystem.Colors.screenBackground)
        .ignoresSafeArea(edges: .top)
        .fullScreenCover(isPresented: $showAddMedication) {
            NavigationStack {
                MedicationSearchSheet()
            }
        }
        .fullScreenCover(isPresented: $showSearch) {
            NavigationStack {
                MedicationSearchSheet()
            }
        }
        .sheet(isPresented: $showInteractionChecker) {
            NavigationStack {
                DrugInteractionCheckerView()
            }
            .presentationDetents([.large])
            .presentationDragIndicator(.visible)
        }
        .sheet(isPresented: $showReminders) {
            NavigationStack {
                MedicationReminderListView()
            }
            .presentationDetents([.large])
            .presentationDragIndicator(.visible)
        }
        .fullScreenCover(isPresented: $showSchedule) {
            NavigationStack {
                MedicationScheduleView()
            }
        }
        .fullScreenCover(isPresented: $showInsights) {
            NavigationStack {
                MedicationInsightsView()
            }
        }
        .fullScreenCover(isPresented: $showTimeline) {
            NavigationStack {
                MedicationTimelineView()
            }
        }
    }
    
    // MARK: - Header Section
    
    private var headerSection: some View {
        VStack(spacing: 0) {
            // Status Bar Space
            Color.clear.frame(height: 44)
            
            // Top Nav - Title Only (Centered)
            HStack {
                Spacer()
                
                Text("My Medication")
                    .font(MedicationDesignSystem.Typography.textMdSemiBold)
                    .foregroundColor(MedicationDesignSystem.Colors.textPrimary)
                
                Spacer()
            }
            .padding(.horizontal, MedicationDesignSystem.Spacing.xl)
            .padding(.vertical, MedicationDesignSystem.Spacing.md)
            
            // Greeting & Stats
            VStack(alignment: .leading, spacing: MedicationDesignSystem.Spacing.xxxl) {
                // Greeting
                VStack(alignment: .leading, spacing: MedicationDesignSystem.Spacing.lg) {
                    Text("Hello, \(userName)!")
                        .font(MedicationDesignSystem.Typography.headingSmBold)
                        .foregroundColor(MedicationDesignSystem.Colors.textPrimary)
                    
                    Text("You have \(upcomingMedicationsCount) medications for today.")
                        .font(MedicationDesignSystem.Typography.paragraphMd)
                        .foregroundColor(MedicationDesignSystem.Colors.textSecondary)
                }
                
                // Medication Stats Cards
                if !medications.isEmpty {
                    ScrollView(.horizontal, showsIndicators: false) {
                        HStack(spacing: MedicationDesignSystem.Spacing.xl) {
                            ForEach(medications.prefix(3)) { medication in
                                MedicationStatCard(
                                    completed: 3,
                                    total: 8,
                                    medicationName: "\(medication.displayName) \(medication.dosage)"
                                )
                            }
                        }
                    }
                }
                
                // Quick Actions
                HStack(spacing: 0) {
                    MedicationQuickActionButton(
                        icon: "plus",
                        label: "Add",
                        isActive: true,
                        action: { showAddMedication = true }
                    )
                    
                    Spacer()
                    
                    MedicationQuickActionButton(
                        icon: "magnifyingglass",
                        label: "Search",
                        isActive: false,
                        action: { showSearch = true }
                    )
                    
                    Spacer()
                    
                    MedicationQuickActionButton(
                        icon: "arrow.triangle.2.circlepath",
                        label: "Interaction",
                        isActive: false,
                        action: { showInteractionChecker = true }
                    )
                    
                    Spacer()
                    
                    MedicationQuickActionButton(
                        icon: "bell",
                        label: "Reminder",
                        isActive: false,
                        action: { showReminders = true }
                    )
                }
            }
            .padding(.horizontal, MedicationDesignSystem.Spacing.xl)
            .padding(.vertical, MedicationDesignSystem.Spacing.section)
        }
        .background(Color.white)
    }
    
    // MARK: - Content Section
    
    private var contentSection: some View {
        VStack(spacing: MedicationDesignSystem.Spacing.section) {
            // Quick Access Cards
            quickAccessSection
            
            // Upcoming Medication by Time of Day
            if !upcomingMedications.isEmpty {
                upcomingMedicationSection
            }
            
            // Interaction Checker
            interactionCheckerSection
            
            // Drug Reminder
            drugReminderSection
            
            // Support Banner
            supportBanner
        }
        .padding(.horizontal, MedicationDesignSystem.Spacing.xl)
        .padding(.vertical, MedicationDesignSystem.Spacing.section)
    }
    
    // MARK: - Quick Access Section
    
    private var quickAccessSection: some View {
        VStack(spacing: MedicationDesignSystem.Spacing.lg) {
            HStack(spacing: MedicationDesignSystem.Spacing.lg) {
                QuickAccessCard(
                    title: "Schedule",
                    subtitle: "Daily/Monthly view",
                    icon: "calendar",
                    color: MedicationDesignSystem.Colors.brand50,
                    action: { showSchedule = true }
                )
                
                QuickAccessCard(
                    title: "Insights",
                    subtitle: "Analytics & stats",
                    icon: "chart.bar.fill",
                    color: Color(hex: "8B5CF6"),
                    action: { showInsights = true }
                )
            }
            
            HStack(spacing: MedicationDesignSystem.Spacing.lg) {
                QuickAccessCard(
                    title: "Timeline",
                    subtitle: "All-time tracking",
                    icon: "timeline.selection",
                    color: Color(hex: "F59E0B"),
                    action: { showTimeline = true }
                )
                
                QuickAccessCard(
                    title: "History",
                    subtitle: "Past medications",
                    icon: "clock.arrow.circlepath",
                    color: Color(hex: "10B981"),
                    action: { /* Show history */ }
                )
            }
        }
    }
    
    // MARK: - Upcoming Medication Section with Time Context
    
    private var upcomingMedicationSection: some View {
        VStack(alignment: .leading, spacing: MedicationDesignSystem.Spacing.lg) {
            HStack {
                MedicationSectionHeader(title: "Upcoming Medication", showSeeAll: true, onSeeAll: { showSchedule = true })
            }
            
            // Group medications by time of day
            let groupedMeds = groupMedicationsByTimeOfDay()
            
            VStack(spacing: MedicationDesignSystem.Spacing.xl) {
                ForEach(Array(groupedMeds.keys.sorted()), id: \.self) { timeOfDay in
                    if let meds = groupedMeds[timeOfDay], !meds.isEmpty {
                        TimeOfDayMedicationGroup(
                            timeOfDay: timeOfDay,
                            medications: meds,
                            onTaken: markAsTaken,
                            onSkipped: markAsSkipped,
                            onEdit: { editMedication($0) },
                            onDelete: { deleteMedication($0) }
                        )
                    }
                }
            }
            .padding(MedicationDesignSystem.Spacing.xl)
            .bevelCard()
        }
    }
    
    // MARK: - Interaction Checker Section
    
    private var interactionCheckerSection: some View {
        VStack(alignment: .leading, spacing: MedicationDesignSystem.Spacing.lg) {
            MedicationSectionHeader(title: "Interaction Checker")
            
            VStack(spacing: MedicationDesignSystem.Spacing.xl) {
                // Illustration
                InteractionCheckerIllustration()
                    .frame(height: 158)
                
                Text("Check how drugs interact with each other, backed with our AI LLM technology.")
                    .font(MedicationDesignSystem.Typography.paragraphSm)
                    .foregroundColor(MedicationDesignSystem.Colors.textSecondary)
                    .multilineTextAlignment(.center)
                
                Divider()
                    .background(MedicationDesignSystem.Colors.gray20)
                
                Button(action: { showInteractionChecker = true }) {
                    HStack(spacing: MedicationDesignSystem.Spacing.md) {
                        Text("Check for interaction")
                            .font(MedicationDesignSystem.Typography.textSmSemiBold)
                            .foregroundColor(MedicationDesignSystem.Colors.brand50)
                        
                        Image(systemName: "arrow.right")
                            .font(.system(size: 10, weight: .semibold))
                            .foregroundColor(MedicationDesignSystem.Colors.brand50)
                    }
                }
            }
            .padding(MedicationDesignSystem.Spacing.xl)
            .bevelCard()
        }
    }
    
    // MARK: - Drug Reminder Section
    
    private var drugReminderSection: some View {
        VStack(alignment: .leading, spacing: MedicationDesignSystem.Spacing.lg) {
            MedicationSectionHeader(title: "Drug Reminder", showSeeAll: true, onSeeAll: { showReminders = true })
            
            VStack(spacing: MedicationDesignSystem.Spacing.xxl) {
                // Header
                HStack {
                    VStack(alignment: .leading, spacing: MedicationDesignSystem.Spacing.xs) {
                        Text("\(activeRemindersCount)")
                            .font(MedicationDesignSystem.Typography.headingXsBold)
                            .foregroundColor(MedicationDesignSystem.Colors.textPrimary)
                        
                        Text("Active Reminders")
                            .font(MedicationDesignSystem.Typography.textSmMedium)
                            .foregroundColor(MedicationDesignSystem.Colors.textSecondary)
                    }
                    
                    Spacer()
                    
                    Button(action: { showReminders = true }) {
                        Circle()
                            .stroke(MedicationDesignSystem.Colors.gray30, lineWidth: 1)
                            .frame(width: 40, height: 40)
                            .overlay(
                                Image(systemName: "plus")
                                    .font(.system(size: 16, weight: .medium))
                                    .foregroundColor(MedicationDesignSystem.Colors.textPrimary)
                            )
                    }
                }
                
                Divider()
                    .background(MedicationDesignSystem.Colors.gray20)
                
                // Reminder List
                VStack(spacing: MedicationDesignSystem.Spacing.xxl) {
                    ForEach(medications.prefix(3)) { medication in
                        MedicationReminderRow(
                            medication: medication,
                            isEnabled: .constant(medication.isReminderEnabled)
                        )
                    }
                }
            }
            .padding(MedicationDesignSystem.Spacing.xl)
            .bevelCard()
        }
    }
    
    // MARK: - Support Banner
    
    private var supportBanner: some View {
        HStack(spacing: MedicationDesignSystem.Spacing.xl) {
            VStack(alignment: .leading, spacing: MedicationDesignSystem.Spacing.xl) {
                Text("Need any help? We're always here to help.")
                    .font(MedicationDesignSystem.Typography.paragraphSm)
                    .foregroundColor(.white)
                
                Button(action: {}) {
                    HStack(spacing: MedicationDesignSystem.Spacing.md) {
                        Text("Contact Support")
                            .font(MedicationDesignSystem.Typography.textSmSemiBold)
                            .foregroundColor(.white)
                        
                        Image(systemName: "arrow.right")
                            .font(.system(size: 10, weight: .semibold))
                            .foregroundColor(.white)
                    }
                }
            }
            
            Spacer()
            
            // Support Illustration
            SupportIllustration()
                .frame(width: 96, height: 82)
        }
        .padding(MedicationDesignSystem.Spacing.xl)
        .background(MedicationDesignSystem.Colors.brand50)
        .clipShape(RoundedRectangle(cornerRadius: MedicationDesignSystem.CornerRadius.xxLarge))
        .shadow(color: .black.opacity(0.05), radius: 16, y: 8)
    }
    
    // MARK: - Computed Properties
    
    private var upcomingMedications: [Medication] {
        medications.filter { medication in
            let calendar = Calendar.current
            let today = calendar.component(.weekday, from: Date())
            let weekday = Weekday(rawValue: today == 1 ? 7 : today - 1)
            return weekday.map { medication.selectedDays.contains($0) } ?? false
        }
    }
    
    private var upcomingMedicationsCount: Int {
        upcomingMedications.count
    }
    
    private var activeRemindersCount: Int {
        medications.filter { $0.isReminderEnabled }.count
    }
    
    // MARK: - Helper Functions
    
    private func groupMedicationsByTimeOfDay() -> [MedicationTimeOfDay: [Medication]] {
        var grouped: [MedicationTimeOfDay: [Medication]] = [:]
        
        for medication in upcomingMedications {
            let timeOfDay = MedicationTimeOfDay.from(date: medication.scheduledTime)
            if grouped[timeOfDay] == nil {
                grouped[timeOfDay] = []
            }
            grouped[timeOfDay]?.append(medication)
        }
        
        return grouped
    }
    
    // MARK: - Actions
    
    private func markAsTaken(_ medication: Medication) {
        let log = MedicationLog(
            medication: medication,
            scheduledTime: medication.scheduledTime,
            actualTime: Date(),
            status: .taken
        )
        modelContext.insert(log)
        try? modelContext.save()
    }
    
    private func markAsSkipped(_ medication: Medication) {
        let log = MedicationLog(
            medication: medication,
            scheduledTime: medication.scheduledTime,
            actualTime: Date(),
            status: .skipped
        )
        modelContext.insert(log)
        try? modelContext.save()
    }
    
    private func editMedication(_ medication: Medication) {
        selectedMedication = medication
    }
    
    private func deleteMedication(_ medication: Medication) {
        modelContext.delete(medication)
        try? modelContext.save()
    }
}

// MARK: - Quick Access Card

struct QuickAccessCard: View {
    let title: String
    let subtitle: String
    let icon: String
    let color: Color
    let action: () -> Void
    
    var body: some View {
        Button(action: action) {
            HStack(spacing: MedicationDesignSystem.Spacing.lg) {
                Circle()
                    .fill(color.opacity(0.15))
                    .frame(width: 44, height: 44)
                    .overlay(
                        Image(systemName: icon)
                            .font(.system(size: 18, weight: .medium))
                            .foregroundColor(color)
                    )
                
                VStack(alignment: .leading, spacing: 2) {
                    Text(title)
                        .font(MedicationDesignSystem.Typography.textSmSemiBold)
                        .foregroundColor(MedicationDesignSystem.Colors.textPrimary)
                    
                    Text(subtitle)
                        .font(MedicationDesignSystem.Typography.textXsRegular)
                        .foregroundColor(MedicationDesignSystem.Colors.textSecondary)
                }
                
                Spacer()
                
                Image(systemName: "chevron.right")
                    .font(.system(size: 12, weight: .medium))
                    .foregroundColor(MedicationDesignSystem.Colors.gray40)
            }
            .padding(MedicationDesignSystem.Spacing.lg)
            .background(MedicationDesignSystem.Colors.cardBackground)
            .clipShape(RoundedRectangle(cornerRadius: MedicationDesignSystem.CornerRadius.large))
            .overlay(
                RoundedRectangle(cornerRadius: MedicationDesignSystem.CornerRadius.large)
                    .stroke(MedicationDesignSystem.Colors.cardBorder, lineWidth: 1)
            )
        }
        .buttonStyle(.plain)
    }
}

// MARK: - Time of Day Medication Group

struct TimeOfDayMedicationGroup: View {
    let timeOfDay: MedicationTimeOfDay
    let medications: [Medication]
    let onTaken: (Medication) -> Void
    let onSkipped: (Medication) -> Void
    var onEdit: ((Medication) -> Void)? = nil
    var onDelete: ((Medication) -> Void)? = nil
    
    var body: some View {
        VStack(alignment: .leading, spacing: MedicationDesignSystem.Spacing.lg) {
            // Time of Day Header
            HStack(spacing: MedicationDesignSystem.Spacing.sm) {
                Image(systemName: timeOfDay.icon)
                    .font(.system(size: 14, weight: .semibold))
                    .foregroundColor(timeOfDay.color)
                
                Text(timeOfDay.rawValue)
                    .font(MedicationDesignSystem.Typography.textSmSemiBold)
                    .foregroundColor(timeOfDay.color)
                
                Text("•")
                    .foregroundColor(MedicationDesignSystem.Colors.gray40)
                
                Text(timeOfDay.timeRange)
                    .font(MedicationDesignSystem.Typography.textSmRegular)
                    .foregroundColor(MedicationDesignSystem.Colors.textSecondary)
                
                Spacer()
            }
            .padding(.horizontal, MedicationDesignSystem.Spacing.md)
            .padding(.vertical, MedicationDesignSystem.Spacing.sm)
            .background(timeOfDay.color.opacity(0.1))
            .clipShape(RoundedRectangle(cornerRadius: MedicationDesignSystem.CornerRadius.small))
            
            // Medications for this time with swipe actions
            ForEach(medications) { medication in
                MedicationCardWithSwipe(
                    medication: medication,
                    onTaken: { onTaken(medication) },
                    onSkipped: { onSkipped(medication) },
                    onEdit: { onEdit?(medication) },
                    onDelete: { onDelete?(medication) }
                )
                
                if medication.id != medications.last?.id {
                    Divider()
                        .background(MedicationDesignSystem.Colors.gray20)
                }
            }
        }
    }
}

// MARK: - Medication Card with Swipe Actions

struct MedicationCardWithSwipe: View {
    let medication: Medication
    let onTaken: () -> Void
    let onSkipped: () -> Void
    let onEdit: () -> Void
    let onDelete: () -> Void
    
    var body: some View {
        MedicationCard(
            medication: medication,
            onTaken: onTaken,
            onSkipped: onSkipped
        )
        .swipeActions(edge: .leading, allowsFullSwipe: true) {
            Button(action: onEdit) {
                Label("Edit", systemImage: "pencil")
            }
            .tint(MedicationDesignSystem.Colors.brand50)
        }
        .swipeActions(edge: .trailing, allowsFullSwipe: true) {
            Button(role: .destructive, action: onDelete) {
                Label("Delete", systemImage: "trash")
            }
        }
    }
}

// MARK: - Illustrations

struct InteractionCheckerIllustration: View {
    var body: some View {
        ZStack {
            // Two pill bottles with interaction symbol
            HStack(spacing: 20) {
                // Left bottle
                VStack(spacing: 0) {
                    RoundedRectangle(cornerRadius: 4)
                        .fill(MedicationDesignSystem.Colors.brand50)
                        .frame(width: 30, height: 10)
                    
                    RoundedRectangle(cornerRadius: 8)
                        .fill(
                            LinearGradient(
                                colors: [.white, Color(hex: "F3F4F6")],
                                startPoint: .leading,
                                endPoint: .trailing
                            )
                        )
                        .frame(width: 50, height: 80)
                        .overlay(
                            RoundedRectangle(cornerRadius: 8)
                                .stroke(Color(hex: "E5E7EB"), lineWidth: 1)
                        )
                }
                .shadow(color: .black.opacity(0.1), radius: 4, y: 2)
                
                // Interaction symbol
                Circle()
                    .fill(Color.white)
                    .frame(width: 40, height: 40)
                    .overlay(
                        Image(systemName: "arrow.triangle.2.circlepath")
                            .font(.system(size: 18, weight: .medium))
                            .foregroundColor(MedicationDesignSystem.Colors.brand50)
                    )
                    .shadow(color: .black.opacity(0.1), radius: 4, y: 2)
                
                // Right bottle
                VStack(spacing: 0) {
                    RoundedRectangle(cornerRadius: 4)
                        .fill(Color.orange)
                        .frame(width: 30, height: 10)
                    
                    RoundedRectangle(cornerRadius: 8)
                        .fill(
                            LinearGradient(
                                colors: [.white, Color(hex: "F3F4F6")],
                                startPoint: .leading,
                                endPoint: .trailing
                            )
                        )
                        .frame(width: 50, height: 80)
                        .overlay(
                            RoundedRectangle(cornerRadius: 8)
                                .stroke(Color(hex: "E5E7EB"), lineWidth: 1)
                        )
                }
                .shadow(color: .black.opacity(0.1), radius: 4, y: 2)
            }
        }
    }
}

struct SupportIllustration: View {
    var body: some View {
        ZStack {
            Circle()
                .fill(Color.white.opacity(0.2))
                .frame(width: 60, height: 60)
            
            Image(systemName: "person.fill.questionmark")
                .font(.system(size: 30, weight: .medium))
                .foregroundColor(.white)
        }
    }
}

// MARK: - Preview

#Preview {
    MedicationHomeView()
        .modelContainer(for: [Medication.self, MedicationLog.self, MedicationReminder.self], inMemory: true)
}
