//
//  HomeScreenCards.swift
//  diabete- care
//
//  Premium Home Screen Cards - Aurora Style UI/UX
//  Redesigned 5 Fully Functional Cards with Premium Animations:
//  1. MedicationHomeCard - "Adherence Aurora" (Circular gauge + orbiting pills)
//  2. FootHealthCheckCard - "Wellness Streak" (Fire animation + calendar)
//  3. SymptomCorrelationCard - "Pattern Pulse" (Animated bars + correlation)
//  4. KetoneMonitoringCard - "Safety Zone Gauge" (Semi-circular gauge + needle)
//  5. MealScheduleCard - "Nutrition Timeline" (Animated timeline + progress)
//

import SwiftUI
import SwiftData

// MARK: - ═══════════════════════════════════════════════════════════════
// MARK: 1. MEDICATION CARD - "Adherence Aurora"
// MARK: ═══════════════════════════════════════════════════════════════

struct MedicationHomeCard: View {
    @Environment(\.colorScheme) var colorScheme
    @Environment(\.modelContext) private var modelContext
    @Query(sort: \Medication.scheduledTime) private var medications: [Medication]
    @Query(sort: \MedicationLog.createdAt) private var allLogs: [MedicationLog]

    @State private var animate: Bool = false
    @State private var showTakeSheet: Bool = false
    @State private var selectedMedication: Medication?
    @State private var glowIntensity: Double = 0.4

    // Filter logs for today that are taken
    private var todayLogs: [MedicationLog] {
        let calendar = Calendar.current
        let today = calendar.startOfDay(for: Date())
        return allLogs.filter { log in
            calendar.isDate(log.createdAt, inSameDayAs: today) && log.status == .taken
        }
    }

    // Computed properties for today's schedule
    private var todaysMedications: [Medication] {
        let calendar = Calendar.current
        let today = calendar.component(.weekday, from: Date())
        let weekday = Weekday(rawValue: today == 1 ? 7 : today - 1) ?? .monday

        return medications.filter { med in
            med.selectedDays.contains(weekday)
        }.sorted { $0.scheduledTime < $1.scheduledTime }
    }

    private var takenCount: Int { todayLogs.count }
    private var totalCount: Int { todaysMedications.count }

    private var adherencePercent: Double {
        guard totalCount > 0 else { return 0 }
        return Double(takenCount) / Double(totalCount)
    }

    private var nextDueMedication: Medication? {
        let now = Date()
        // First check for upcoming medications (scheduled time in the future)
        if let upcoming = todaysMedications.first(where: { med in
            !isMedicationTaken(med) && med.scheduledTime >= now
        }) {
            return upcoming
        }
        // If no upcoming, check for overdue medications (not taken, time in the past)
        return todaysMedications.first { med in
            !isMedicationTaken(med)
        }
    }

    // True if all medications for today have been taken
    private var allMedicationsTaken: Bool {
        guard totalCount > 0 else { return false }
        return takenCount == totalCount
    }

    private var streakDays: Int { 7 } // TODO: Calculate from logs

    private var statusColor: Color {
        switch adherencePercent {
        case 1.0: return DesignSystem.Colors.statusNormal
        case 0.75..<1.0: return DesignSystem.Colors.teal
        case 0.5..<0.75: return DesignSystem.Colors.statusFair
        default: return DesignSystem.Colors.statusBelow
        }
    }

    var body: some View {
        VStack(spacing: 16) {
            // Header
            cardHeader

            // Main content: Aurora gauge with orbiting pills
            HStack(spacing: 20) {
                // Adherence Aurora Ring
                adherenceAuroraRing

                // Next Due Section
                nextDueSection
            }

            // Medication Timeline Pills
            if !todaysMedications.isEmpty {
                medicationTimelinePills
            }

            // Footer with streak
            cardFooter
        }
        .padding(20)
        .background(
            PremiumCardBackground(
                accentColor: statusColor,
                glowIntensity: adherencePercent == 1.0 ? 0.5 : 0.3
            )
        )
        .onAppear {
            withAnimation(.easeOut(duration: 0.8)) {
                animate = true
            }
        }
        .sheet(isPresented: $showTakeSheet) {
            if let med = selectedMedication {
                TakeMedicationSheet(medication: med, onTake: {
                    takeMedication(med)
                    showTakeSheet = false
                })
            }
        }
    }

    // MARK: - Card Header

    private var cardHeader: some View {
        HStack {
            HStack(spacing: 8) {
                Text("✨")
                    .font(.system(size: 16))

                Text("Medications")
                    .font(.system(size: 17, weight: .bold))
                    .foregroundColor(DesignSystem.Colors.gray80)
            }

            Spacer()

            Image(systemName: "chevron.right")
                .font(.system(size: 12, weight: .medium))
                .foregroundColor(DesignSystem.Colors.gray40)
        }
    }

    // MARK: - Adherence Aurora Ring

    private var adherenceAuroraRing: some View {
        ZStack {
            // Orbiting pills
            OrbitingPillsView(
                pillCount: 8,
                orbitRadius: 55,
                accentColor: statusColor
            )
            .frame(width: 130, height: 130)
            .opacity(animate ? 0.8 : 0)

            // Animated progress ring
            AnimatedProgressRing(
                progress: adherencePercent,
                accentColor: statusColor,
                size: 100,
                lineWidth: 8,
                tickCount: 40,
                showGlow: true,
                showTicks: true
            )

            // Center content
            VStack(spacing: 2) {
                Text("\(Int(adherencePercent * 100))%")
                    .font(.system(size: 24, weight: .bold, design: .rounded))
                    .foregroundColor(DesignSystem.Colors.gray80)
                    .contentTransition(.numericText())

                Text("\(takenCount) of \(totalCount)")
                    .font(.system(size: 11, weight: .medium))
                    .foregroundColor(DesignSystem.Colors.gray60)
            }
            .breathing(intensity: 0.02, duration: 2.5)
        }
        .frame(width: 130, height: 130)
    }

    // MARK: - Next Due Section (Plan wireframe: right side box with med name, time, button)

    private var nextDueSection: some View {
        VStack(alignment: .leading, spacing: 10) {
            // Section header
            HStack(spacing: 6) {
                Text("⚡")
                    .font(.system(size: 14))
                Text("Next Due")
                    .font(.system(size: 13, weight: .semibold))
                    .foregroundColor(DesignSystem.Colors.gray60)
            }

            if allMedicationsTaken && totalCount > 0 {
                // All medications taken - show success state
                VStack(alignment: .leading, spacing: 8) {
                    HStack(spacing: 6) {
                        Image(systemName: "checkmark.circle.fill")
                            .font(.system(size: 18))
                            .foregroundColor(DesignSystem.Colors.statusNormal)
                            .glow(color: DesignSystem.Colors.statusNormal, radius: 6, animated: true)

                        Text("All taken!")
                            .font(.system(size: 15, weight: .bold))
                            .foregroundColor(DesignSystem.Colors.statusNormal)
                    }

                    Text("Great job today!")
                        .font(.system(size: 12, weight: .medium))
                        .foregroundColor(DesignSystem.Colors.gray60)
                }
                .padding(.top, 4)
            } else if let nextMed = nextDueMedication {
                let isOverdue = nextMed.scheduledTime < Date()

                // Medication pill indicator + name
                HStack(spacing: 8) {
                    Circle()
                        .fill(nextMed.color.color)
                        .frame(width: 10, height: 10)
                        .glow(color: nextMed.color.color, radius: 4, animated: true)

                    Text("\(nextMed.displayName) \(nextMed.dosage)")
                        .font(.system(size: 14, weight: .bold))
                        .foregroundColor(DesignSystem.Colors.gray80)
                        .lineLimit(1)
                }

                // Time until due
                Text(isOverdue ? "Overdue by \(timeUntilDueShort(nextMed))" : "Due \(timeUntilDue(nextMed))")
                    .font(.system(size: 13, weight: .medium))
                    .foregroundColor(isOverdue ? DesignSystem.Colors.statusBelow : DesignSystem.Colors.gray60)

                // Take Now button
                GlowingButton(
                    title: "Take Now",
                    icon: "checkmark.circle.fill",
                    color: DesignSystem.Colors.teal,
                    action: {
                        selectedMedication = nextMed
                        showTakeSheet = true
                    }
                )
                .padding(.top, 4)
            } else {
                // No medications scheduled
                Text("No medications scheduled")
                    .font(.system(size: 13, weight: .medium))
                    .foregroundColor(DesignSystem.Colors.gray40)
                    .padding(.top, 4)
            }
        }
        .padding(14)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(
            RoundedRectangle(cornerRadius: 14)
                .fill(colorScheme == .dark ? Color.white.opacity(0.04) : DesignSystem.Colors.gray5.opacity(0.6))
        )
    }

    private func timeUntilDueShort(_ med: Medication) -> String {
        let now = Date()
        let diff = abs(med.scheduledTime.timeIntervalSince(now))
        let minutes = Int(diff / 60)
        if minutes < 60 {
            return "\(minutes) min"
        } else {
            return "\(minutes / 60)h \(minutes % 60)m"
        }
    }

    // MARK: - Medication Timeline Pills (Plan: Done/Soon/Later with med names and times)

    private var medicationTimelinePills: some View {
        ScrollView(.horizontal, showsIndicators: false) {
            HStack(spacing: 10) {
                ForEach(Array(todaysMedications.enumerated()), id: \.element.id) { index, med in
                    medicationStatusCard(med, index: index)
                }
            }
        }
    }

    private func medicationStatusCard(_ med: Medication, index: Int) -> some View {
        let isTaken = isMedicationTaken(med)
        let isDue = isMedicationDue(med)
        let isPast = med.scheduledTime < Date() && !isTaken

        // Status label: Done, Soon, Later
        let statusLabel: String = {
            if isTaken { return "🟢 Done" }
            else if isDue || isPast { return "🟡 Soon" }
            else { return "⚪ Later" }
        }()

        let statusColor: Color = {
            if isTaken { return DesignSystem.Colors.statusNormal }
            else if isDue || isPast { return DesignSystem.Colors.statusFair }
            else { return DesignSystem.Colors.gray40 }
        }()

        return VStack(spacing: 6) {
            // Status label (Done/Soon/Later)
            Text(statusLabel)
                .font(.system(size: 10, weight: .bold))
                .foregroundColor(statusColor)

            // Medication name
            Text(med.displayName)
                .font(.system(size: 12, weight: .semibold))
                .foregroundColor(DesignSystem.Colors.gray80)
                .lineLimit(1)

            // Time
            Text(formatMedTime(med.scheduledTime))
                .font(.system(size: 11, weight: .medium))
                .foregroundColor(DesignSystem.Colors.gray60)
        }
        .frame(width: 85)
        .padding(.vertical, 12)
        .padding(.horizontal, 10)
        .background(
            RoundedRectangle(cornerRadius: 14)
                .fill(
                    isTaken
                        ? DesignSystem.Colors.statusNormal.opacity(0.1)
                        : (isDue || isPast)
                            ? DesignSystem.Colors.statusFair.opacity(0.08)
                            : (colorScheme == .dark ? Color.white.opacity(0.04) : DesignSystem.Colors.gray5)
                )
        )
        .overlay(
            RoundedRectangle(cornerRadius: 14)
                .stroke(
                    isTaken ? DesignSystem.Colors.statusNormal.opacity(0.3) :
                    (isDue || isPast ? DesignSystem.Colors.statusFair.opacity(0.2) : Color.clear),
                    lineWidth: 1
                )
        )
        .opacity(animate ? 1 : 0)
        .offset(y: animate ? 0 : 10)
        .animation(.spring(response: 0.5, dampingFraction: 0.7).delay(Double(index) * 0.08), value: animate)
    }

    private func formatMedTime(_ date: Date) -> String {
        let formatter = DateFormatter()
        formatter.dateFormat = "h:mm a"
        return formatter.string(from: date)
    }

    // MARK: - Card Footer (Plan format: "🔥 7 day streak" | "2/4 taken today")

    private var cardFooter: some View {
        HStack {
            // Streak with flame
            HStack(spacing: 6) {
                StreakFlameView(streakDays: streakDays)
                    .frame(width: 20, height: 20)

                Text("\(streakDays) day streak")
                    .font(.system(size: 13, weight: .semibold))
                    .foregroundColor(streakDays >= 7 ? DesignSystem.Colors.statusFair : DesignSystem.Colors.gray60)
            }

            Spacer()

            // Taken count
            HStack(spacing: 4) {
                Text("\(takenCount)/\(totalCount)")
                    .font(.system(size: 13, weight: .bold))
                    .foregroundColor(takenCount == totalCount ? DesignSystem.Colors.statusNormal : DesignSystem.Colors.gray80)

                Text("taken today")
                    .font(.system(size: 12, weight: .medium))
                    .foregroundColor(DesignSystem.Colors.gray40)
            }
        }
        .padding(.top, 4)
    }

    // MARK: - Helper Methods

    private func isMedicationTaken(_ med: Medication) -> Bool {
        todayLogs.contains { $0.medication?.id == med.id }
    }

    private func isMedicationDue(_ med: Medication) -> Bool {
        let now = Date()
        let thirtyMinAgo = Calendar.current.date(byAdding: .minute, value: -30, to: now)!
        return med.scheduledTime >= thirtyMinAgo && med.scheduledTime <= now && !isMedicationTaken(med)
    }

    private func timeUntilDue(_ med: Medication) -> String {
        let now = Date()
        let diff = med.scheduledTime.timeIntervalSince(now)

        if diff < 0 {
            let minutes = Int(-diff / 60)
            return minutes < 60 ? "\(minutes)m overdue" : "\(minutes / 60)h overdue"
        } else {
            let minutes = Int(diff / 60)
            return minutes < 60 ? "in \(minutes)m" : "in \(minutes / 60)h \(minutes % 60)m"
        }
    }

    private func takeMedication(_ med: Medication) {
        let log = MedicationLog(
            medication: med,
            scheduledTime: med.scheduledTime,
            actualTime: Date(),
            status: .taken
        )
        modelContext.insert(log)
        med.currentStock = max(0, med.currentStock - med.amount)
        med.updatedAt = Date()
    }
}

// MARK: - Take Medication Sheet

struct TakeMedicationSheet: View {
    let medication: Medication
    let onTake: () -> Void
    @Environment(\.dismiss) var dismiss
    @Environment(\.colorScheme) var colorScheme

    var body: some View {
        NavigationStack {
            VStack(spacing: 24) {
                // Medication Icon with glow
                ZStack {
                    Circle()
                        .fill(medication.color.color.opacity(0.2))
                        .frame(width: 100, height: 100)
                        .blur(radius: 20)

                    Circle()
                        .fill(medication.color.color.opacity(0.15))
                        .frame(width: 80, height: 80)

                    Image(systemName: "pills.fill")
                        .font(.system(size: 32))
                        .foregroundColor(medication.color.color)
                }

                VStack(spacing: 8) {
                    Text(medication.displayName)
                        .font(.system(size: 24, weight: .bold))
                        .foregroundColor(DesignSystem.Colors.gray80)

                    Text(medication.dosage)
                        .font(.system(size: 18, weight: .medium))
                        .foregroundColor(DesignSystem.Colors.gray60)

                    if !medication.notes.isEmpty {
                        Text(medication.notes)
                            .font(.system(size: 14))
                            .foregroundColor(DesignSystem.Colors.gray40)
                            .multilineTextAlignment(.center)
                            .padding(.top, 4)
                    }
                }

                Spacer()

                VStack(spacing: 12) {
                    GlowingButton(
                        title: "Mark as Taken",
                        icon: "checkmark.circle.fill",
                        color: DesignSystem.Colors.teal,
                        action: onTake
                    )

                    Button(action: { dismiss() }) {
                        Text("Skip for Now")
                            .font(.system(size: 17, weight: .medium))
                            .foregroundColor(DesignSystem.Colors.gray60)
                    }
                }
                .padding(.bottom, 20)
            }
            .padding(24)
            .navigationTitle("Take Medication")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button("Cancel") { dismiss() }
                }
            }
        }
        .presentationDetents([.medium])
    }
}

// MARK: - ═══════════════════════════════════════════════════════════════
// MARK: 2. FOOT HEALTH CHECK CARD - "Wellness Streak"
// MARK: ═══════════════════════════════════════════════════════════════

struct FootHealthCheckCard: View {
    @Environment(\.colorScheme) var colorScheme
    @Environment(\.modelContext) private var modelContext
    @Query(sort: \FootHealthCheck.date, order: .reverse) private var footChecks: [FootHealthCheck]

    @State private var animate: Bool = false
    @State private var showCheckSheet: Bool = false
    @State private var showIssueSheet: Bool = false

    private var todayCheck: FootHealthCheck? {
        let calendar = Calendar.current
        let today = calendar.startOfDay(for: Date())
        return footChecks.first { calendar.isDate($0.date, inSameDayAs: today) }
    }

    private var hasCheckedToday: Bool { todayCheck != nil }

    private var streakDays: Int {
        var streak = 0
        let calendar = Calendar.current
        var currentDate = calendar.startOfDay(for: Date())

        if hasCheckedToday {
            streak = 1
            currentDate = calendar.date(byAdding: .day, value: -1, to: currentDate)!
        }

        for check in footChecks {
            let checkDate = calendar.startOfDay(for: check.date)
            if calendar.isDate(checkDate, inSameDayAs: currentDate) {
                streak += 1
                currentDate = calendar.date(byAdding: .day, value: -1, to: currentDate)!
            } else if checkDate < currentDate {
                break
            }
        }
        return streak
    }

    private var weekChecks: [Bool] {
        let calendar = Calendar.current
        let today = calendar.startOfDay(for: Date())
        let weekday = calendar.component(.weekday, from: today)
        let daysFromMonday = weekday == 1 ? 6 : weekday - 2

        return (0..<7).map { dayOffset in
            guard let targetDate = calendar.date(byAdding: .day, value: dayOffset - daysFromMonday, to: today) else {
                return false
            }
            return footChecks.contains { calendar.isDate($0.date, inSameDayAs: targetDate) }
        }
    }

    private var statusColor: Color {
        hasCheckedToday ? DesignSystem.Colors.statusNormal : DesignSystem.Colors.statusFair
    }

    var body: some View {
        VStack(spacing: 16) {
            // Header
            cardHeader

            // Streak section with flame
            streakSection

            // Week calendar
            WeekCalendarView(checkedDays: weekChecks)
                .padding(.vertical, 8)

            // Action buttons
            if !hasCheckedToday {
                actionButtons
            } else {
                checkedTodayView
            }

            // Footer
            cardFooter
        }
        .padding(20)
        .background(
            PremiumCardBackground(
                accentColor: statusColor,
                glowIntensity: hasCheckedToday ? 0.4 : 0.2
            )
        )
        .onAppear {
            withAnimation(.easeOut(duration: 0.8)) {
                animate = true
            }
        }
        .sheet(isPresented: $showCheckSheet) {
            FootCheckSheet(onAllGood: {
                logCheck(status: .allGood)
                showCheckSheet = false
            }, onFoundIssue: {
                showCheckSheet = false
                DispatchQueue.main.asyncAfter(deadline: .now() + 0.3) {
                    showIssueSheet = true
                }
            })
        }
        .sheet(isPresented: $showIssueSheet) {
            FootIssueLoggerSheet(onComplete: { location, issueType, severity, notes in
                logCheck(status: .foundIssue, location: location, issueType: issueType, severity: severity, notes: notes)
                showIssueSheet = false
            })
        }
    }

    // MARK: - Card Header

    private var cardHeader: some View {
        HStack {
            HStack(spacing: 8) {
                Text("👣")
                    .font(.system(size: 18))

                Text("Daily Foot Check")
                    .font(.system(size: 17, weight: .bold))
                    .foregroundColor(DesignSystem.Colors.gray80)
            }

            Spacer()

            Image(systemName: "chevron.right")
                .font(.system(size: 12, weight: .medium))
                .foregroundColor(DesignSystem.Colors.gray40)
        }
    }

    // MARK: - Streak Section

    private var streakSection: some View {
        HStack(spacing: 16) {
            StreakFlameView(streakDays: streakDays)
                .frame(width: 48, height: 48)

            VStack(alignment: .leading, spacing: 4) {
                Text("\(streakDays) Day Streak!")
                    .font(.system(size: 20, weight: .bold))
                    .foregroundColor(DesignSystem.Colors.gray80)

                Text(streakDays >= 7 ? "Amazing consistency! 🎉" : "Keep it going!")
                    .font(.system(size: 13, weight: .medium))
                    .foregroundColor(DesignSystem.Colors.gray60)
            }

            Spacer()
        }
        .padding(16)
        .background(
            RoundedRectangle(cornerRadius: 16)
                .fill(
                    LinearGradient(
                        colors: [
                            statusColor.opacity(0.15),
                            statusColor.opacity(0.05)
                        ],
                        startPoint: .topLeading,
                        endPoint: .bottomTrailing
                    )
                )
        )
    }

    // MARK: - Action Buttons

    private var actionButtons: some View {
        HStack(spacing: 12) {
            GlowingButton(
                title: "All Good",
                icon: "checkmark.circle.fill",
                color: DesignSystem.Colors.statusNormal,
                action: { showCheckSheet = true }
            )

            GlowingButton(
                title: "Found Issue",
                icon: "exclamationmark.triangle.fill",
                color: DesignSystem.Colors.statusBelow,
                action: { showIssueSheet = true },
                style: .outlined
            )
        }
    }

    // MARK: - Checked Today View

    private var checkedTodayView: some View {
        HStack(spacing: 12) {
            Image(systemName: "checkmark.circle.fill")
                .font(.system(size: 24))
                .foregroundColor(DesignSystem.Colors.statusNormal)
                .glow(color: DesignSystem.Colors.statusNormal, radius: 8, animated: true)

            VStack(alignment: .leading, spacing: 2) {
                Text("Checked Today")
                    .font(.system(size: 16, weight: .semibold))
                    .foregroundColor(DesignSystem.Colors.statusNormal)

                if let check = todayCheck {
                    Text(check.status == .allGood ? "No issues found" : "Issue logged")
                        .font(.system(size: 13, weight: .medium))
                        .foregroundColor(DesignSystem.Colors.gray60)
                }
            }

            Spacer()
        }
        .padding(16)
        .background(
            RoundedRectangle(cornerRadius: 12)
                .fill(DesignSystem.Colors.statusNormal.opacity(0.1))
        )
    }

    // MARK: - Card Footer

    private var cardFooter: some View {
        HStack {
            Text("Last check: \(lastCheckText)")
                .font(.system(size: 12, weight: .medium))
                .foregroundColor(DesignSystem.Colors.gray40)

            Spacer()

            if streakDays >= 7 {
                HStack(spacing: 4) {
                    Image(systemName: "star.fill")
                        .font(.system(size: 10))
                        .foregroundColor(DesignSystem.Colors.statusFair)
                    Text("Weekly goal!")
                        .font(.system(size: 11, weight: .semibold))
                        .foregroundColor(DesignSystem.Colors.statusFair)
                }
            }
        }
    }

    private var lastCheckText: String {
        guard let lastCheck = footChecks.first else { return "Never" }
        let calendar = Calendar.current
        if calendar.isDateInToday(lastCheck.date) {
            let formatter = DateFormatter()
            formatter.dateFormat = "h:mm a"
            return "Today at \(formatter.string(from: lastCheck.date))"
        } else if calendar.isDateInYesterday(lastCheck.date) {
            return "Yesterday"
        } else {
            let formatter = DateFormatter()
            formatter.dateFormat = "MMM d"
            return formatter.string(from: lastCheck.date)
        }
    }

    // MARK: - Helper Methods

    private func logCheck(status: FootCheckStatus, location: FootLocation? = nil, issueType: FootIssueType? = nil, severity: IssueSeverity? = nil, notes: String = "") {
        let check = FootHealthCheck(
            date: Date(),
            status: status,
            issueLocation: location,
            issueType: issueType,
            severity: severity,
            notes: notes
        )
        modelContext.insert(check)
    }
}

// MARK: - Foot Check Sheet

struct FootCheckSheet: View {
    let onAllGood: () -> Void
    let onFoundIssue: () -> Void
    @Environment(\.dismiss) var dismiss

    var body: some View {
        NavigationStack {
            VStack(spacing: 24) {
                Text("👣")
                    .font(.system(size: 60))

                Text("Foot Check")
                    .font(.system(size: 24, weight: .bold))
                    .foregroundColor(DesignSystem.Colors.gray80)

                VStack(alignment: .leading, spacing: 12) {
                    Text("Check for:")
                        .font(.system(size: 16, weight: .semibold))
                        .foregroundColor(DesignSystem.Colors.gray80)

                    ForEach(["Cuts or scratches", "Blisters", "Redness or warm spots", "Swelling", "Cracks between toes", "Discoloration"], id: \.self) { item in
                        HStack(spacing: 12) {
                            Image(systemName: "circle")
                                .font(.system(size: 8))
                                .foregroundColor(DesignSystem.Colors.gray60)
                            Text(item)
                                .font(.system(size: 14))
                                .foregroundColor(DesignSystem.Colors.gray60)
                        }
                    }
                }
                .padding()
                .background(DesignSystem.Colors.gray5)
                .clipShape(RoundedRectangle(cornerRadius: 12))

                Spacer()

                VStack(spacing: 12) {
                    GlowingButton(
                        title: "All Good - No Issues",
                        icon: "checkmark.circle.fill",
                        color: DesignSystem.Colors.statusNormal,
                        action: onAllGood
                    )

                    GlowingButton(
                        title: "Found an Issue",
                        icon: "exclamationmark.triangle.fill",
                        color: DesignSystem.Colors.statusBelow,
                        action: onFoundIssue,
                        style: .outlined
                    )
                }
            }
            .padding(24)
            .navigationTitle("Daily Foot Check")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button("Cancel") { dismiss() }
                }
            }
        }
        .presentationDetents([.large])
    }
}

// MARK: - Foot Issue Logger Sheet

struct FootIssueLoggerSheet: View {
    let onComplete: (FootLocation, FootIssueType, IssueSeverity, String) -> Void
    @Environment(\.dismiss) var dismiss
    @Environment(\.colorScheme) var colorScheme

    @State private var selectedLocation: FootLocation = .leftToes
    @State private var selectedIssueType: FootIssueType = .cut
    @State private var selectedSeverity: IssueSeverity = .mild
    @State private var notes: String = ""

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: 24) {
                    // Visual foot zone selector
                    footZoneSelector

                    // Issue type selector
                    issueTypeSection

                    // Severity selector
                    severitySection

                    // Notes section
                    notesSection
                }
                .padding(20)
            }
            .background(DesignSystem.Colors.appBackground)
            .navigationTitle("Log Foot Issue")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .topBarLeading) {
                    Button("Cancel") { dismiss() }
                }
                ToolbarItem(placement: .topBarTrailing) {
                    Button("Save") {
                        onComplete(selectedLocation, selectedIssueType, selectedSeverity, notes)
                    }
                    .fontWeight(.semibold)
                }
            }
        }
    }

    // MARK: - Visual Foot Zone Selector

    private var footZoneSelector: some View {
        VStack(spacing: 16) {
            Text("Tap the affected area")
                .font(.system(size: 15, weight: .semibold))
                .foregroundColor(DesignSystem.Colors.gray80)

            HStack(spacing: 32) {
                // Left foot
                VStack(spacing: 8) {
                    Text("Left")
                        .font(.system(size: 12, weight: .medium))
                        .foregroundColor(DesignSystem.Colors.gray60)

                    footDiagram(isLeft: true)
                }

                // Right foot
                VStack(spacing: 8) {
                    Text("Right")
                        .font(.system(size: 12, weight: .medium))
                        .foregroundColor(DesignSystem.Colors.gray60)

                    footDiagram(isLeft: false)
                }
            }

            // Selected location display
            HStack(spacing: 8) {
                Circle()
                    .fill(DesignSystem.Colors.statusBelow)
                    .frame(width: 8, height: 8)

                Text("Selected: \(selectedLocation.displayName)")
                    .font(.system(size: 14, weight: .semibold))
                    .foregroundColor(DesignSystem.Colors.gray80)
            }
            .padding(.horizontal, 16)
            .padding(.vertical, 10)
            .background(
                RoundedRectangle(cornerRadius: 12)
                    .fill(DesignSystem.Colors.statusBelow.opacity(0.1))
            )
        }
        .padding(20)
        .background(
            RoundedRectangle(cornerRadius: 20)
                .fill(colorScheme == .dark ? Color.white.opacity(0.05) : .white)
        )
    }

    private func footDiagram(isLeft: Bool) -> some View {
        VStack(spacing: 6) {
            // Toes zone
            footZoneButton(
                location: isLeft ? .leftToes : .rightToes,
                width: 50,
                height: 30,
                corners: [.topLeft, .topRight]
            )

            // Ball zone
            footZoneButton(
                location: isLeft ? .leftBall : .rightBall,
                width: 55,
                height: 35,
                corners: []
            )

            // Sole zone (middle)
            footZoneButton(
                location: isLeft ? .leftSole : .rightSole,
                width: 50,
                height: 45,
                corners: []
            )

            // Heel zone
            footZoneButton(
                location: isLeft ? .leftHeel : .rightHeel,
                width: 45,
                height: 35,
                corners: [.bottomLeft, .bottomRight]
            )
        }
    }

    private func footZoneButton(location: FootLocation, width: CGFloat, height: CGFloat, corners: UIRectCorner) -> some View {
        let isSelected = selectedLocation == location

        return Button(action: { selectedLocation = location }) {
            ZStack {
                // Zone shape
                RoundedCorners(corners: corners, radius: 12)
                    .fill(
                        isSelected
                            ? DesignSystem.Colors.statusBelow.opacity(0.3)
                            : (colorScheme == .dark ? Color.white.opacity(0.1) : DesignSystem.Colors.gray20)
                    )

                // Selection indicator
                if isSelected {
                    Circle()
                        .fill(DesignSystem.Colors.statusBelow)
                        .frame(width: 10, height: 10)
                        .glow(color: DesignSystem.Colors.statusBelow, radius: 4, animated: true)
                }
            }
            .frame(width: width, height: height)
            .overlay(
                RoundedCorners(corners: corners, radius: 12)
                    .stroke(
                        isSelected ? DesignSystem.Colors.statusBelow : DesignSystem.Colors.gray20,
                        lineWidth: isSelected ? 2 : 1
                    )
            )
        }
        .buttonStyle(.plain)
    }

    // MARK: - Issue Type Section

    private var issueTypeSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("What did you find?")
                .font(.system(size: 15, weight: .semibold))
                .foregroundColor(DesignSystem.Colors.gray80)

            LazyVGrid(columns: [GridItem(.adaptive(minimum: 100))], spacing: 10) {
                ForEach(FootIssueType.allCases, id: \.self) { issue in
                    issueTypeButton(issue)
                }
            }
        }
        .padding(20)
        .background(
            RoundedRectangle(cornerRadius: 20)
                .fill(colorScheme == .dark ? Color.white.opacity(0.05) : .white)
        )
    }

    private func issueTypeButton(_ issue: FootIssueType) -> some View {
        let isSelected = selectedIssueType == issue

        return Button(action: { selectedIssueType = issue }) {
            VStack(spacing: 6) {
                Image(systemName: issue.icon)
                    .font(.system(size: 20))
                    .foregroundColor(isSelected ? DesignSystem.Colors.statusBelow : DesignSystem.Colors.gray60)

                Text(issue.displayName)
                    .font(.system(size: 11, weight: .medium))
                    .foregroundColor(isSelected ? DesignSystem.Colors.statusBelow : DesignSystem.Colors.gray80)
                    .lineLimit(1)
            }
            .frame(maxWidth: .infinity)
            .padding(.vertical, 12)
            .background(
                RoundedRectangle(cornerRadius: 12)
                    .fill(
                        isSelected
                            ? DesignSystem.Colors.statusBelow.opacity(0.1)
                            : (colorScheme == .dark ? Color.white.opacity(0.05) : DesignSystem.Colors.gray5)
                    )
            )
            .overlay(
                RoundedRectangle(cornerRadius: 12)
                    .stroke(isSelected ? DesignSystem.Colors.statusBelow : Color.clear, lineWidth: 1.5)
            )
        }
        .buttonStyle(.plain)
    }

    // MARK: - Severity Section

    private var severitySection: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("How severe?")
                .font(.system(size: 15, weight: .semibold))
                .foregroundColor(DesignSystem.Colors.gray80)

            HStack(spacing: 12) {
                ForEach(IssueSeverity.allCases, id: \.self) { severity in
                    severityButton(severity)
                }
            }

            // Action guidance
            HStack(spacing: 10) {
                Image(systemName: selectedSeverity == .severe ? "exclamationmark.triangle.fill" : "info.circle.fill")
                    .font(.system(size: 16))
                    .foregroundColor(selectedSeverity.color)

                Text(selectedSeverity.action)
                    .font(.system(size: 14, weight: .semibold))
                    .foregroundColor(selectedSeverity.color)
            }
            .padding(14)
            .frame(maxWidth: .infinity, alignment: .leading)
            .background(
                RoundedRectangle(cornerRadius: 12)
                    .fill(selectedSeverity.color.opacity(0.1))
            )
        }
        .padding(20)
        .background(
            RoundedRectangle(cornerRadius: 20)
                .fill(colorScheme == .dark ? Color.white.opacity(0.05) : .white)
        )
    }

    private func severityButton(_ severity: IssueSeverity) -> some View {
        let isSelected = selectedSeverity == severity

        return Button(action: { selectedSeverity = severity }) {
            Text(severity.displayName)
                .font(.system(size: 14, weight: .semibold))
                .foregroundColor(isSelected ? .white : severity.color)
                .frame(maxWidth: .infinity)
                .padding(.vertical, 14)
                .background(
                    RoundedRectangle(cornerRadius: 12)
                        .fill(isSelected ? severity.color : severity.color.opacity(0.1))
                )
        }
        .buttonStyle(.plain)
    }

    // MARK: - Notes Section

    private var notesSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("Notes (Optional)")
                .font(.system(size: 15, weight: .semibold))
                .foregroundColor(DesignSystem.Colors.gray80)

            TextField("Describe the issue...", text: $notes, axis: .vertical)
                .font(.system(size: 15))
                .lineLimit(3...6)
                .padding(14)
                .background(
                    RoundedRectangle(cornerRadius: 12)
                        .fill(colorScheme == .dark ? Color.white.opacity(0.05) : DesignSystem.Colors.gray5)
                )
        }
        .padding(20)
        .background(
            RoundedRectangle(cornerRadius: 20)
                .fill(colorScheme == .dark ? Color.white.opacity(0.05) : .white)
        )
    }
}

// MARK: - Rounded Corners Helper Shape

struct RoundedCorners: Shape {
    var corners: UIRectCorner
    var radius: CGFloat

    func path(in rect: CGRect) -> Path {
        let path = UIBezierPath(
            roundedRect: rect,
            byRoundingCorners: corners,
            cornerRadii: CGSize(width: radius, height: radius)
        )
        return Path(path.cgPath)
    }
}

// MARK: - ═══════════════════════════════════════════════════════════════
// MARK: 3. SYMPTOM CORRELATION CARD - "Pattern Pulse"
// MARK: ═══════════════════════════════════════════════════════════════

struct SymptomCorrelationCard: View {
    @Environment(\.colorScheme) var colorScheme
    @Environment(\.modelContext) private var modelContext
    @Query(sort: \SymptomLog.timestamp, order: .reverse) private var symptomLogs: [SymptomLog]

    @State private var animate: Bool = false
    @State private var showLogSheet: Bool = false

    private var weeklyCorrelations: [SymptomCorrelation] {
        let calendar = Calendar.current
        let weekAgo = calendar.date(byAdding: .day, value: -7, to: Date())!
        let thisWeekLogs = symptomLogs.filter { $0.timestamp >= weekAgo }

        var correlationMap: [SymptomType: (total: Int, high: Int, low: Int, normal: Int)] = [:]

        for log in thisWeekLogs {
            let existing = correlationMap[log.symptomType] ?? (0, 0, 0, 0)
            var newHigh = existing.high
            var newLow = existing.low
            var newNormal = existing.normal

            if let glucose = log.glucoseAtTime {
                if glucose > 180 { newHigh += 1 }
                else if glucose < 70 { newLow += 1 }
                else { newNormal += 1 }
            }

            correlationMap[log.symptomType] = (existing.total + 1, newHigh, newLow, newNormal)
        }

        return correlationMap.map { (type, counts) in
            SymptomCorrelation(
                symptomType: type,
                occurrences: counts.total,
                highGlucoseMatches: counts.high,
                lowGlucoseMatches: counts.low,
                normalGlucoseMatches: counts.normal
            )
        }.sorted { $0.occurrences > $1.occurrences }
    }

    private var topInsight: String? {
        guard let top = weeklyCorrelations.first, top.occurrences >= 1 else { return nil }
        if top.highCorrelationPercent > 50 {
            return "\(top.symptomType.displayName) appeared \(top.occurrences)x when glucose was above 180 mg/dL"
        } else if top.lowCorrelationPercent > 50 {
            return "\(top.symptomType.displayName) appeared \(top.occurrences)x during low glucose episodes"
        } else if top.occurrences > 0 {
            return "\(top.symptomType.displayName) logged \(top.occurrences)x this week"
        }
        return nil
    }

    var body: some View {
        VStack(spacing: 16) {
            // Header
            cardHeader

            // Symptom bars with correlation
            symptomBarsSection

            // Insight bubble
            if let insight = topInsight {
                insightBubble(insight)
            }

            // Log button
            GlowingButton(
                title: "Log Symptom Now",
                icon: "plus.circle.fill",
                color: DesignSystem.Colors.purple,
                action: { showLogSheet = true },
                style: .ghost
            )
        }
        .padding(20)
        .background(
            PremiumCardBackground(
                accentColor: DesignSystem.Colors.purple,
                glowIntensity: 0.25
            )
        )
        .onAppear {
            withAnimation(.easeOut(duration: 0.8)) {
                animate = true
            }
        }
        .sheet(isPresented: $showLogSheet) {
            SymptomLogSheet(onComplete: { symptomType, severity, glucose, notes in
                logSymptom(type: symptomType, severity: severity, glucose: glucose, notes: notes)
                showLogSheet = false
            })
        }
    }

    // MARK: - Card Header

    private var cardHeader: some View {
        HStack {
            HStack(spacing: 8) {
                Image(systemName: "chart.bar.doc.horizontal")
                    .font(.system(size: 16, weight: .semibold))
                    .foregroundColor(DesignSystem.Colors.purple)

                Text("Symptom Patterns")
                    .font(.system(size: 17, weight: .bold))
                    .foregroundColor(DesignSystem.Colors.gray80)
            }

            Spacer()

            Image(systemName: "chevron.right")
                .font(.system(size: 12, weight: .medium))
                .foregroundColor(DesignSystem.Colors.gray40)
        }
    }

    // MARK: - Symptom Bars Section (Plan format: bars with correlation %)

    private var symptomBarsSection: some View {
        VStack(spacing: 12) {
            Text("This week's symptoms vs glucose:")
                .font(.system(size: 13, weight: .medium))
                .foregroundColor(DesignSystem.Colors.gray60)
                .frame(maxWidth: .infinity, alignment: .leading)

            if weeklyCorrelations.isEmpty {
                emptyStateView
            } else {
                VStack(spacing: 16) {
                    ForEach(Array(weeklyCorrelations.prefix(3).enumerated()), id: \.element.id) { index, correlation in
                        symptomBarRowWithBar(correlation, index: index)
                    }
                }
            }
        }
        .padding(16)
        .background(
            RoundedRectangle(cornerRadius: 16)
                .fill(colorScheme == .dark ? Color.white.opacity(0.03) : DesignSystem.Colors.gray5.opacity(0.5))
        )
    }

    private var emptyStateView: some View {
        VStack(spacing: 8) {
            Image(systemName: "chart.bar.xaxis")
                .font(.system(size: 32))
                .foregroundColor(DesignSystem.Colors.gray40)

            Text("No symptoms logged this week")
                .font(.system(size: 14, weight: .medium))
                .foregroundColor(DesignSystem.Colors.gray40)

            Text("Log symptoms to see patterns")
                .font(.system(size: 12))
                .foregroundColor(DesignSystem.Colors.gray40)
        }
        .padding(.vertical, 20)
    }

    // Updated to match PLAN.md wireframe: bars with correlation % and High↑/Low↓ indicators
    private func symptomBarRowWithBar(_ correlation: SymptomCorrelation, index: Int) -> some View {
        VStack(spacing: 8) {
            HStack(spacing: 10) {
                // Symptom name (left aligned)
                Text(correlation.symptomType.displayName)
                    .font(.system(size: 14, weight: .semibold))
                    .foregroundColor(DesignSystem.Colors.gray80)
                    .frame(width: 80, alignment: .leading)
                    .lineLimit(1)

                // Occurrence dots (●●●●○ format from plan)
                CorrelationDots(
                    count: min(correlation.occurrences, 5),
                    maxCount: 5,
                    activeColor: correlation.dominantCorrelation.color
                )
                .frame(width: 50)

                // Animated correlation bar (████████░░ format from plan)
                GeometryReader { geo in
                    ZStack(alignment: .leading) {
                        // Background track
                        RoundedRectangle(cornerRadius: 3)
                            .fill(colorScheme == .dark ? Color.white.opacity(0.1) : DesignSystem.Colors.gray20)

                        // Filled bar (correlation strength)
                        RoundedRectangle(cornerRadius: 3)
                            .fill(
                                LinearGradient(
                                    colors: [
                                        correlation.dominantCorrelation.color,
                                        correlation.dominantCorrelation.color.opacity(0.7)
                                    ],
                                    startPoint: .leading,
                                    endPoint: .trailing
                                )
                            )
                            .frame(width: geo.size.width * (animate ? correlation.correlationStrength : 0))
                            .animation(.easeOut(duration: 0.8).delay(Double(index) * 0.1), value: animate)
                    }
                }
                .frame(height: 8)

                // High↑ / Low↓ indicator (from plan)
                Text(correlationDirectionText(correlation))
                    .font(.system(size: 12, weight: .bold))
                    .foregroundColor(correlation.dominantCorrelation.color)
                    .frame(width: 45, alignment: .trailing)
            }

            // Correlation context subtitle
            HStack {
                Text("\(correlation.occurrences)x")
                    .font(.system(size: 11, weight: .semibold))
                    .foregroundColor(DesignSystem.Colors.gray60)

                Text("• \(correlationContextText(correlation))")
                    .font(.system(size: 11, weight: .medium))
                    .foregroundColor(DesignSystem.Colors.gray40)
                    .italic()

                Spacer()
            }
        }
        .padding(.vertical, 8)
        .opacity(animate ? 1 : 0)
        .offset(x: animate ? 0 : -20)
        .animation(.spring(response: 0.5, dampingFraction: 0.7).delay(Double(index) * 0.1), value: animate)
    }

    private func correlationDirectionText(_ correlation: SymptomCorrelation) -> String {
        if correlation.dominantCorrelation == .high {
            return "High↑"
        } else if correlation.dominantCorrelation == .low {
            return "Low↓"
        } else {
            return "—"
        }
    }

    private func correlationContextText(_ correlation: SymptomCorrelation) -> String {
        if correlation.dominantCorrelation == .high {
            return "often when glucose >180"
        } else if correlation.dominantCorrelation == .low {
            return "low glucose episodes"
        } else if correlation.occurrences == 0 {
            return "none this week"
        } else {
            return "linked to readings"
        }
    }

    // MARK: - Insight Bubble

    private func insightBubble(_ text: String) -> some View {
        HStack(spacing: 10) {
            Image(systemName: "lightbulb.fill")
                .font(.system(size: 16))
                .foregroundColor(DesignSystem.Colors.statusFair)
                .glow(color: DesignSystem.Colors.statusFair, radius: 6, animated: true)

            Text(text)
                .font(.system(size: 13, weight: .medium))
                .foregroundColor(DesignSystem.Colors.gray80)
                .lineLimit(2)
        }
        .padding(14)
        .background(
            RoundedRectangle(cornerRadius: 14)
                .fill(
                    LinearGradient(
                        colors: [
                            DesignSystem.Colors.statusFair.opacity(0.15),
                            DesignSystem.Colors.statusFair.opacity(0.05)
                        ],
                        startPoint: .topLeading,
                        endPoint: .bottomTrailing
                    )
                )
        )
        .overlay(
            RoundedRectangle(cornerRadius: 14)
                .stroke(DesignSystem.Colors.statusFair.opacity(0.3), lineWidth: 1)
        )
    }

    // MARK: - Helper Methods

    private func logSymptom(type: SymptomType, severity: Int, glucose: Int?, notes: String) {
        let log = SymptomLog(
            timestamp: Date(),
            symptomType: type,
            severity: severity,
            glucoseAtTime: glucose,
            notes: notes
        )
        modelContext.insert(log)
    }
}

// MARK: - Symptom Log Sheet

struct SymptomLogSheet: View {
    let onComplete: (SymptomType, Int, Int?, String) -> Void
    @Environment(\.dismiss) var dismiss

    @State private var selectedSymptom: SymptomType = .fatigue
    @State private var severity: Int = 3
    @State private var knowsGlucose: Bool = false
    @State private var glucoseValue: String = ""
    @State private var notes: String = ""

    var body: some View {
        NavigationStack {
            Form {
                Section("What are you feeling?") {
                    Picker("Symptom", selection: $selectedSymptom) {
                        ForEach(SymptomType.allCases, id: \.self) { symptom in
                            Label(symptom.displayName, systemImage: symptom.icon).tag(symptom)
                        }
                    }
                }

                Section("Severity (1-5)") {
                    HStack {
                        ForEach(1...5, id: \.self) { level in
                            Button(action: { severity = level }) {
                                Circle()
                                    .fill(level <= severity ? DesignSystem.Colors.statusFair : DesignSystem.Colors.gray20)
                                    .frame(width: 36, height: 36)
                                    .overlay(
                                        Text("\(level)")
                                            .font(.system(size: 14, weight: .semibold))
                                            .foregroundColor(level <= severity ? .white : DesignSystem.Colors.gray60)
                                    )
                            }
                            .buttonStyle(.plain)
                        }
                    }
                    .frame(maxWidth: .infinity)
                }

                Section("Current Glucose (Optional)") {
                    Toggle("I know my current glucose", isOn: $knowsGlucose)

                    if knowsGlucose {
                        HStack {
                            TextField("Enter glucose", text: $glucoseValue)
                                .keyboardType(.numberPad)
                            Text("mg/dL")
                                .foregroundColor(DesignSystem.Colors.gray40)
                        }
                    }
                }

                Section("Notes (Optional)") {
                    TextField("Add any details...", text: $notes, axis: .vertical)
                        .lineLimit(2...4)
                }
            }
            .navigationTitle("Log Symptom")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .topBarLeading) {
                    Button("Cancel") { dismiss() }
                }
                ToolbarItem(placement: .topBarTrailing) {
                    Button("Save") {
                        let glucose = knowsGlucose ? Int(glucoseValue) : nil
                        onComplete(selectedSymptom, severity, glucose, notes)
                    }
                    .fontWeight(.semibold)
                }
            }
        }
    }
}

// MARK: - ═══════════════════════════════════════════════════════════════
// MARK: 4. KETONE MONITORING CARD - "Safety Zone Gauge"
// MARK: ═══════════════════════════════════════════════════════════════

struct KetoneMonitoringCard: View {
    @Environment(\.colorScheme) var colorScheme
    @Environment(\.modelContext) private var modelContext
    @Query(sort: \KetoneReading.timestamp, order: .reverse) private var ketoneReadings: [KetoneReading]

    @State private var animate: Bool = false
    @State private var showLogSheet: Bool = false
    @State private var dangerPulse: Bool = false

    private var latestReading: KetoneReading? { ketoneReadings.first }

    private var statusColor: Color {
        guard let reading = latestReading else { return DesignSystem.Colors.gray40 }
        return reading.level.color
    }

    private var isDanger: Bool {
        guard let reading = latestReading else { return false }
        return reading.level == .danger || reading.level == .high
    }

    private let zones: [(range: ClosedRange<Double>, color: Color, label: String)] = [
        (0...0.6, DesignSystem.Colors.statusNormal, "Normal"),
        (0.6...1.5, DesignSystem.Colors.statusFair, "Caution"),
        (1.5...3.0, DesignSystem.Colors.statusWarning, "High"),
        (3.0...4.0, DesignSystem.Colors.statusBelow, "Danger")
    ]

    var body: some View {
        VStack(spacing: 16) {
            // Header
            cardHeader

            // Semi-circular gauge
            gaugeSection

            // Current value display
            valueDisplay

            // Action guidance
            if let reading = latestReading {
                actionGuidance(reading.level)
            }

            // Tip
            tipRow

            // Log button
            GlowingButton(
                title: "Log Ketone Reading",
                icon: "plus.circle.fill",
                color: DesignSystem.Colors.teal,
                action: { showLogSheet = true },
                style: .ghost
            )
        }
        .padding(20)
        .background(
            PremiumCardBackground(
                accentColor: statusColor,
                glowIntensity: isDanger ? 0.5 : 0.3
            )
        )
        .onAppear {
            withAnimation(.easeOut(duration: 0.8)) {
                animate = true
            }
            if isDanger {
                withAnimation(.easeInOut(duration: 0.8).repeatForever(autoreverses: true)) {
                    dangerPulse = true
                }
            }
        }
        .sheet(isPresented: $showLogSheet) {
            KetoneLogSheet(onComplete: { value, testType, glucose, notes in
                logKetone(value: value, testType: testType, glucose: glucose, notes: notes)
                showLogSheet = false
            })
        }
    }

    // MARK: - Card Header

    private var cardHeader: some View {
        HStack {
            HStack(spacing: 8) {
                Image(systemName: "testtube.2")
                    .font(.system(size: 16, weight: .semibold))
                    .foregroundColor(DesignSystem.Colors.purple)
                    .glow(color: isDanger ? DesignSystem.Colors.statusBelow : .clear, radius: 6, animated: isDanger)

                Text("Ketone Level")
                    .font(.system(size: 17, weight: .bold))
                    .foregroundColor(DesignSystem.Colors.gray80)
            }

            Spacer()

            Image(systemName: "chevron.right")
                .font(.system(size: 12, weight: .medium))
                .foregroundColor(DesignSystem.Colors.gray40)
        }
    }

    // MARK: - Gauge Section

    private var gaugeSection: some View {
        ZStack {
            // Glow behind gauge for danger
            if isDanger {
                Circle()
                    .fill(DesignSystem.Colors.statusBelow.opacity(dangerPulse ? 0.3 : 0.1))
                    .frame(width: 200, height: 200)
                    .blur(radius: 30)
            }

            SemiCircularGauge(
                value: latestReading?.value ?? 0,
                maxValue: 4.0,
                zones: zones,
                size: 180,
                needleColor: colorScheme == .dark ? .white : DesignSystem.Colors.gray80
            )
        }
        .frame(height: 130)
    }

    // MARK: - Value Display

    private var valueDisplay: some View {
        VStack(spacing: 6) {
            if let reading = latestReading {
                HStack(alignment: .firstTextBaseline, spacing: 4) {
                    Text(String(format: "%.1f", reading.value))
                        .font(.system(size: 36, weight: .bold, design: .rounded))
                        .foregroundColor(DesignSystem.Colors.gray80)
                        .contentTransition(.numericText())

                    Text("mmol/L")
                        .font(.system(size: 16, weight: .medium))
                        .foregroundColor(DesignSystem.Colors.gray60)
                }

                HStack(spacing: 6) {
                    Circle()
                        .fill(reading.level.color)
                        .frame(width: 8, height: 8)
                        .glow(color: reading.level.color, radius: 4, animated: isDanger)

                    Text(reading.level.displayName + " Zone")
                        .font(.system(size: 14, weight: .semibold))
                        .foregroundColor(reading.level.color)
                }
            } else {
                Text("No readings yet")
                    .font(.system(size: 16, weight: .medium))
                    .foregroundColor(DesignSystem.Colors.gray40)
            }

            Text(lastReadingText)
                .font(.system(size: 12, weight: .medium))
                .foregroundColor(DesignSystem.Colors.gray40)
        }
        .padding(16)
        .background(
            RoundedRectangle(cornerRadius: 16)
                .fill(colorScheme == .dark ? Color.white.opacity(0.03) : DesignSystem.Colors.gray5.opacity(0.5))
        )
    }

    private var lastReadingText: String {
        guard let reading = latestReading else { return "No readings" }
        let formatter = DateFormatter()
        if Calendar.current.isDateInToday(reading.timestamp) {
            formatter.dateFormat = "'Today,' h:mm a"
        } else if Calendar.current.isDateInYesterday(reading.timestamp) {
            formatter.dateFormat = "'Yesterday,' h:mm a"
        } else {
            formatter.dateFormat = "MMM d, h:mm a"
        }
        return "Last: \(formatter.string(from: reading.timestamp))"
    }

    // MARK: - Action Guidance

    private func actionGuidance(_ level: KetoneLevel) -> some View {
        HStack(spacing: 10) {
            Image(systemName: level.icon)
                .font(.system(size: 16))
                .foregroundColor(level.color)
                .glow(color: level.color, radius: 6, animated: level == .danger || level == .high)

            Text(level.action)
                .font(.system(size: 14, weight: .semibold))
                .foregroundColor(level.color)
        }
        .padding(14)
        .frame(maxWidth: .infinity)
        .background(
            RoundedRectangle(cornerRadius: 12)
                .fill(level.color.opacity(0.15))
        )
        .overlay(
            RoundedRectangle(cornerRadius: 12)
                .stroke(level.color.opacity(0.3), lineWidth: 1)
        )
        .scaleEffect(isDanger && dangerPulse ? 1.02 : 1.0)
    }

    // MARK: - Tip Row

    private var tipRow: some View {
        HStack(spacing: 8) {
            Image(systemName: "lightbulb.fill")
                .font(.system(size: 12))
                .foregroundColor(DesignSystem.Colors.gray40)

            Text("Check ketones when glucose >250 or feeling ill")
                .font(.system(size: 12, weight: .medium))
                .foregroundColor(DesignSystem.Colors.gray40)
        }
    }

    // MARK: - Helper Methods

    private func logKetone(value: Double, testType: KetoneTestType, glucose: Int?, notes: String) {
        let reading = KetoneReading(
            timestamp: Date(),
            value: value,
            testType: testType,
            glucoseAtTime: glucose,
            notes: notes
        )
        modelContext.insert(reading)
    }
}

// MARK: - Ketone Log Sheet

struct KetoneLogSheet: View {
    let onComplete: (Double, KetoneTestType, Int?, String) -> Void
    @Environment(\.dismiss) var dismiss

    @State private var ketoneValue: String = ""
    @State private var testType: KetoneTestType = .blood
    @State private var knowsGlucose: Bool = false
    @State private var glucoseValue: String = ""
    @State private var notes: String = ""

    var body: some View {
        NavigationStack {
            Form {
                Section("Ketone Reading") {
                    HStack {
                        TextField("0.0", text: $ketoneValue)
                            .keyboardType(.decimalPad)
                            .font(.system(size: 24, weight: .bold, design: .rounded))

                        Text(testType.unit)
                            .foregroundColor(DesignSystem.Colors.gray40)
                    }

                    Picker("Test Type", selection: $testType) {
                        ForEach(KetoneTestType.allCases, id: \.self) { type in
                            Text(type.displayName).tag(type)
                        }
                    }
                    .pickerStyle(.segmented)
                }

                Section("Current Glucose (Optional)") {
                    Toggle("I know my current glucose", isOn: $knowsGlucose)

                    if knowsGlucose {
                        HStack {
                            TextField("Enter glucose", text: $glucoseValue)
                                .keyboardType(.numberPad)
                            Text("mg/dL")
                                .foregroundColor(DesignSystem.Colors.gray40)
                        }
                    }
                }

                Section("Notes (Optional)") {
                    TextField("Add any details...", text: $notes, axis: .vertical)
                        .lineLimit(2...4)
                }
            }
            .navigationTitle("Log Ketone")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .topBarLeading) {
                    Button("Cancel") { dismiss() }
                }
                ToolbarItem(placement: .topBarTrailing) {
                    Button("Save") {
                        let value = Double(ketoneValue) ?? 0
                        let glucose = knowsGlucose ? Int(glucoseValue) : nil
                        onComplete(value, testType, glucose, notes)
                    }
                    .fontWeight(.semibold)
                    .disabled(ketoneValue.isEmpty)
                }
            }
        }
    }
}

// MARK: - ═══════════════════════════════════════════════════════════════
// MARK: 5. MEAL SCHEDULE CARD - "Nutrition Timeline"
// MARK: ═══════════════════════════════════════════════════════════════

struct MealScheduleCard: View {
    @Environment(\.colorScheme) var colorScheme
    @Environment(\.modelContext) private var modelContext
    @Query(sort: \ScheduledMealEntry.scheduledTime) private var mealEntries: [ScheduledMealEntry]

    @State private var animate: Bool = false
    @State private var showLogSheet: Bool = false
    @State private var selectedMealType: ScheduledMealType = .lunch

    // Today's meals
    private var todaysMeals: [MealScheduleItem] {
        let calendar = Calendar.current
        let today = calendar.startOfDay(for: Date())
        let now = Date()

        let loggedMeals = mealEntries.filter { calendar.isDate($0.date, inSameDayAs: today) }

        return [ScheduledMealType.breakfast, .lunch, .dinner, .eveningSnack].map { type in
            let logged = loggedMeals.first { $0.mealType == type }
            let scheduledTime = logged?.scheduledTime ?? type.defaultTime

            let status: MealStatus
            if logged != nil {
                status = .logged
            } else if scheduledTime < now {
                status = .overdue
            } else {
                status = .upcoming
            }

            return MealScheduleItem(
                mealType: type,
                scheduledTime: scheduledTime,
                status: status,
                name: logged?.name ?? "",
                calories: logged?.calories ?? 0,
                carbs: logged?.carbs ?? type.suggestedCarbLimit,
                isLogged: logged != nil
            )
        }
    }

    private var currentMealIndex: Int {
        for (index, meal) in todaysMeals.enumerated() {
            if meal.status == .upcoming || meal.status == .overdue {
                return max(0, index - 1)
            }
        }
        return todaysMeals.count - 1
    }

    private var totalCalories: Int { todaysMeals.filter { $0.isLogged }.reduce(0) { $0 + $1.calories } }
    private var totalCarbs: Int { todaysMeals.filter { $0.isLogged }.reduce(0) { $0 + $1.carbs } }
    private var dailyCarbBudget: Int { 60 }
    private var dailyCalorieBudget: Int { 1800 }

    private var carbProgress: Double {
        guard dailyCarbBudget > 0 else { return 0 }
        return min(Double(totalCarbs) / Double(dailyCarbBudget), 1.0)
    }

    var body: some View {
        VStack(spacing: 16) {
            // Header
            cardHeader

            // Carb budget progress
            carbBudgetSection

            // Timeline
            timelineSection

            // Meal list
            mealListSection

            // Summary footer
            summaryFooter
        }
        .padding(20)
        .background(
            PremiumCardBackground(
                accentColor: DesignSystem.Colors.carbs,
                glowIntensity: 0.25
            )
        )
        .onAppear {
            withAnimation(.easeOut(duration: 0.8)) {
                animate = true
            }
        }
        .sheet(isPresented: $showLogSheet) {
            MealLogSheet(mealType: selectedMealType, suggestedCarbs: selectedMealType.suggestedCarbLimit) { name, calories, carbs, protein, fat, notes in
                logMeal(type: selectedMealType, name: name, calories: calories, carbs: carbs, protein: protein, fat: fat, notes: notes)
                showLogSheet = false
            }
        }
    }

    // MARK: - Card Header

    private var cardHeader: some View {
        HStack {
            HStack(spacing: 8) {
                Image(systemName: "fork.knife")
                    .font(.system(size: 16, weight: .semibold))
                    .foregroundColor(DesignSystem.Colors.carbs)

                Text("Today's Meals")
                    .font(.system(size: 17, weight: .bold))
                    .foregroundColor(DesignSystem.Colors.gray80)
            }

            Spacer()

            Image(systemName: "chevron.right")
                .font(.system(size: 12, weight: .medium))
                .foregroundColor(DesignSystem.Colors.gray40)
        }
    }

    // MARK: - Carb Budget Section

    private var carbBudgetSection: some View {
        VStack(spacing: 8) {
            HStack {
                Text("\(totalCarbs)g / \(dailyCarbBudget)g carbs")
                    .font(.system(size: 14, weight: .semibold))
                    .foregroundColor(DesignSystem.Colors.gray80)

                Spacer()

                Text("\(Int(carbProgress * 100))%")
                    .font(.system(size: 14, weight: .bold))
                    .foregroundColor(carbProgress > 0.9 ? DesignSystem.Colors.statusBelow : DesignSystem.Colors.carbs)
            }

            // Animated progress bar
            GeometryReader { geometry in
                ZStack(alignment: .leading) {
                    RoundedRectangle(cornerRadius: 6)
                        .fill(colorScheme == .dark ? Color.white.opacity(0.1) : DesignSystem.Colors.gray20)

                    RoundedRectangle(cornerRadius: 6)
                        .fill(
                            LinearGradient(
                                colors: [
                                    DesignSystem.Colors.carbs,
                                    carbProgress > 0.9 ? DesignSystem.Colors.statusBelow : DesignSystem.Colors.carbs.opacity(0.7)
                                ],
                                startPoint: .leading,
                                endPoint: .trailing
                            )
                        )
                        .frame(width: geometry.size.width * (animate ? carbProgress : 0))
                        .animation(.easeOut(duration: 1.0), value: animate)
                }
            }
            .frame(height: 12)
        }
        .padding(14)
        .background(
            RoundedRectangle(cornerRadius: 14)
                .fill(colorScheme == .dark ? Color.white.opacity(0.03) : DesignSystem.Colors.gray5.opacity(0.5))
        )
    }

    // MARK: - Timeline Section

    private var timelineSection: some View {
        let nodes = todaysMeals.map { meal in
            TimelineNode(
                time: formatTime(meal.scheduledTime),
                label: meal.mealType.displayName,
                status: meal.isLogged ? .completed : (meal.status == .overdue ? .overdue : (meal.status == .upcoming ? .upcoming : .current)),
                icon: meal.mealType.icon
            )
        }

        return AnimatedTimeline(nodes: nodes, currentIndex: currentMealIndex)
            .padding(.vertical, 8)
    }

    // MARK: - Meal List Section (Plan format: table with emoji | name ✓ | kcal | carbs)

    private var mealListSection: some View {
        VStack(spacing: 0) {
            // Header row
            HStack(spacing: 0) {
                Text("Meal")
                    .font(.system(size: 11, weight: .semibold))
                    .foregroundColor(DesignSystem.Colors.gray40)
                    .frame(maxWidth: .infinity, alignment: .leading)

                Text("kcal")
                    .font(.system(size: 11, weight: .semibold))
                    .foregroundColor(DesignSystem.Colors.gray40)
                    .frame(width: 55, alignment: .trailing)

                Text("Carbs")
                    .font(.system(size: 11, weight: .semibold))
                    .foregroundColor(DesignSystem.Colors.carbs.opacity(0.7))
                    .frame(width: 50, alignment: .trailing)
            }
            .padding(.horizontal, 14)
            .padding(.vertical, 8)

            Divider()

            // Meal rows
            ForEach(Array(todaysMeals.enumerated()), id: \.element.id) { index, meal in
                mealTableRow(meal, index: index)

                if index < todaysMeals.count - 1 {
                    Divider()
                        .padding(.leading, 44)
                }
            }
        }
        .background(
            RoundedRectangle(cornerRadius: 14)
                .fill(colorScheme == .dark ? Color.white.opacity(0.03) : DesignSystem.Colors.gray5.opacity(0.5))
        )
    }

    private func mealTableRow(_ meal: MealScheduleItem, index: Int) -> some View {
        Button(action: {
            if !meal.isLogged {
                selectedMealType = meal.mealType
                showLogSheet = true
            }
        }) {
            HStack(spacing: 8) {
                // Meal icon and name with status
                HStack(spacing: 8) {
                    Image(systemName: meal.mealType.icon)
                        .font(.system(size: 14))
                        .foregroundColor(meal.isLogged ? DesignSystem.Colors.statusNormal : DesignSystem.Colors.gray60)

                    Text(meal.mealType.displayName)
                        .font(.system(size: 14, weight: .semibold))
                        .foregroundColor(DesignSystem.Colors.gray80)

                    // Status indicator (✓ for logged, ○ for pending)
                    if meal.isLogged {
                        Image(systemName: "checkmark.circle.fill")
                            .font(.system(size: 14))
                            .foregroundColor(DesignSystem.Colors.statusNormal)
                    } else if meal.status == .overdue {
                        Circle()
                            .fill(DesignSystem.Colors.statusFair)
                            .frame(width: 8, height: 8)
                            .glow(color: DesignSystem.Colors.statusFair, radius: 4, animated: true)
                    }
                }
                .frame(maxWidth: .infinity, alignment: .leading)

                // Calories column
                if meal.isLogged {
                    Text("\(meal.calories)")
                        .font(.system(size: 13, weight: .semibold))
                        .foregroundColor(DesignSystem.Colors.gray80)
                        .frame(width: 55, alignment: .trailing)
                } else {
                    Text("---")
                        .font(.system(size: 13, weight: .medium))
                        .foregroundColor(DesignSystem.Colors.gray40)
                        .frame(width: 55, alignment: .trailing)
                }

                // Carbs column
                if meal.isLogged {
                    Text("\(meal.carbs)g")
                        .font(.system(size: 13, weight: .semibold))
                        .foregroundColor(DesignSystem.Colors.carbs)
                        .frame(width: 50, alignment: .trailing)
                } else {
                    Text("\(meal.carbs)g")
                        .font(.system(size: 13, weight: .medium))
                        .foregroundColor(DesignSystem.Colors.gray40)
                        .frame(width: 50, alignment: .trailing)
                }
            }
            .padding(.horizontal, 14)
            .padding(.vertical, 12)
        }
        .buttonStyle(.plain)
        .opacity(animate ? 1 : 0)
        .offset(y: animate ? 0 : 10)
        .animation(.spring(response: 0.5, dampingFraction: 0.7).delay(Double(index) * 0.08), value: animate)
    }

    // MARK: - Summary Footer

    private var summaryFooter: some View {
        HStack {
            Text("Total: \(totalCalories) / \(dailyCalorieBudget) kcal")
                .font(.system(size: 12, weight: .medium))
                .foregroundColor(DesignSystem.Colors.gray60)

            Spacer()

            HStack(spacing: 4) {
                Circle()
                    .fill(totalCarbs > dailyCarbBudget ? DesignSystem.Colors.statusBelow : DesignSystem.Colors.carbs)
                    .frame(width: 6, height: 6)

                Text("\(totalCarbs) / \(dailyCarbBudget)g carbs")
                    .font(.system(size: 12, weight: .semibold))
                    .foregroundColor(totalCarbs > dailyCarbBudget ? DesignSystem.Colors.statusBelow : DesignSystem.Colors.carbs)
            }
        }
    }

    // MARK: - Helper Methods

    private func formatTime(_ date: Date) -> String {
        let formatter = DateFormatter()
        formatter.dateFormat = "h a"
        return formatter.string(from: date)
    }

    private func logMeal(type: ScheduledMealType, name: String, calories: Int, carbs: Int, protein: Int, fat: Int, notes: String) {
        let entry = ScheduledMealEntry(
            date: Date(),
            mealType: type,
            scheduledTime: type.defaultTime,
            actualTime: Date(),
            status: .logged,
            name: name,
            calories: calories,
            carbs: carbs,
            protein: protein,
            fat: fat,
            notes: notes
        )
        modelContext.insert(entry)
    }
}

// MARK: - Meal Schedule Item

struct MealScheduleItem: Identifiable {
    let id = UUID()
    let mealType: ScheduledMealType
    let scheduledTime: Date
    let status: MealStatus
    let name: String
    let calories: Int
    let carbs: Int
    let isLogged: Bool
}

// MARK: - Meal Log Sheet

struct MealLogSheet: View {
    let mealType: ScheduledMealType
    let suggestedCarbs: Int
    let onComplete: (String, Int, Int, Int, Int, String) -> Void
    @Environment(\.dismiss) var dismiss

    @State private var mealName: String = ""
    @State private var calories: String = ""
    @State private var carbs: String = ""
    @State private var protein: String = ""
    @State private var fat: String = ""
    @State private var notes: String = ""

    var body: some View {
        NavigationStack {
            Form {
                Section {
                    HStack {
                        Text(mealType.icon)
                            .font(.system(size: 24))

                        Text(mealType.displayName)
                            .font(.system(size: 20, weight: .bold))
                    }
                }

                Section("What did you eat?") {
                    TextField("e.g., Grilled chicken salad", text: $mealName)
                }

                Section("Nutrition") {
                    nutritionRow(label: "Calories", value: $calories, unit: "kcal", placeholder: "0")
                    nutritionRow(label: "Carbs", value: $carbs, unit: "g", placeholder: "\(suggestedCarbs)")
                    nutritionRow(label: "Protein", value: $protein, unit: "g", placeholder: "0")
                    nutritionRow(label: "Fat", value: $fat, unit: "g", placeholder: "0")
                }

                Section("Notes (Optional)") {
                    TextField("Add any details...", text: $notes, axis: .vertical)
                        .lineLimit(2...4)
                }
            }
            .navigationTitle("Log \(mealType.displayName)")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .topBarLeading) {
                    Button("Cancel") { dismiss() }
                }
                ToolbarItem(placement: .topBarTrailing) {
                    Button("Save") {
                        onComplete(
                            mealName,
                            Int(calories) ?? 0,
                            Int(carbs) ?? suggestedCarbs,
                            Int(protein) ?? 0,
                            Int(fat) ?? 0,
                            notes
                        )
                    }
                    .fontWeight(.semibold)
                }
            }
        }
    }

    private func nutritionRow(label: String, value: Binding<String>, unit: String, placeholder: String) -> some View {
        HStack {
            Text(label)
            Spacer()
            TextField(placeholder, text: value)
                .keyboardType(.numberPad)
                .multilineTextAlignment(.trailing)
                .frame(width: 80)
            Text(unit)
                .foregroundColor(DesignSystem.Colors.gray40)
        }
    }
}

// MARK: - ═══════════════════════════════════════════════════════════════
// MARK: PREVIEWS
// MARK: ═══════════════════════════════════════════════════════════════

#Preview("Medication Card") {
    ScrollView {
        MedicationHomeCard()
            .padding()
    }
    .background(DesignSystem.Colors.appBackground)
}

#Preview("Foot Health Card") {
    ScrollView {
        FootHealthCheckCard()
            .padding()
    }
    .background(DesignSystem.Colors.appBackground)
}

#Preview("Symptom Card") {
    ScrollView {
        SymptomCorrelationCard()
            .padding()
    }
    .background(DesignSystem.Colors.appBackground)
}

#Preview("Ketone Card") {
    ScrollView {
        KetoneMonitoringCard()
            .padding()
    }
    .background(DesignSystem.Colors.appBackground)
}

#Preview("Meal Schedule Card") {
    ScrollView {
        MealScheduleCard()
            .padding()
    }
    .background(DesignSystem.Colors.appBackground)
}

#Preview("All Cards - Dark Mode") {
    ScrollView {
        VStack(spacing: 20) {
            MedicationHomeCard()
            KetoneMonitoringCard()
            MealScheduleCard()
            SymptomCorrelationCard()
            FootHealthCheckCard()
        }
        .padding()
    }
    .background(Color(red: 0.05, green: 0.05, blue: 0.07))
    .preferredColorScheme(.dark)
}
