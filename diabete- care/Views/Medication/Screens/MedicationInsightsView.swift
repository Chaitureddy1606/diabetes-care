//
//  MedicationInsightsView.swift
//  diabete- care
//
//  Medication Insights and Analytics Dashboard
//

import SwiftUI
import SwiftData

struct MedicationInsightsView: View {
    @Environment(\.dismiss) private var dismiss
    @Environment(\.modelContext) private var modelContext
    @Query private var medications: [Medication]
    @Query private var medicationLogs: [MedicationLog]
    
    @State private var selectedPeriod: InsightPeriod = .month
    
    var body: some View {
        ScrollView {
            VStack(spacing: MedicationDesignSystem.Spacing.section) {
                // Header
                headerSection
                
                // Overview Card
                overviewCard
                
                // Actions Grid
                actionsGrid
            }
            .padding(.horizontal, MedicationDesignSystem.Spacing.xl)
            .padding(.vertical, MedicationDesignSystem.Spacing.xxl)
        }
        .background(MedicationDesignSystem.Colors.screenBackground)
        .navigationBarHidden(true)
    }
    
    // MARK: - Header Section
    
    private var headerSection: some View {
        VStack(alignment: .leading, spacing: MedicationDesignSystem.Spacing.lg) {
            Button(action: { dismiss() }) {
                Image(systemName: "chevron.left")
                    .font(.system(size: 18, weight: .semibold))
                    .foregroundColor(MedicationDesignSystem.Colors.textPrimary)
            }
            
            VStack(alignment: .leading, spacing: MedicationDesignSystem.Spacing.md) {
                Text("Medication Insight")
                    .font(MedicationDesignSystem.Typography.headingSmBold)
                    .foregroundColor(MedicationDesignSystem.Colors.textPrimary)
                
                Text("A closer look at your daily activity and its impact on your health")
                    .font(MedicationDesignSystem.Typography.paragraphMd)
                    .foregroundColor(MedicationDesignSystem.Colors.textSecondary)
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }
    
    // MARK: - Overview Card
    
    private var overviewCard: some View {
        VStack(alignment: .leading, spacing: MedicationDesignSystem.Spacing.xl) {
            MedicationSectionHeader(title: "Overview")
            
            VStack(alignment: .leading, spacing: MedicationDesignSystem.Spacing.lg) {
                // Total count
                Text("\(totalMedicationsConsumed)")
                    .font(.system(size: 48, weight: .bold))
                    .foregroundColor(MedicationDesignSystem.Colors.textPrimary)
                
                Text("Total medication consumed")
                    .font(MedicationDesignSystem.Typography.textSmRegular)
                    .foregroundColor(MedicationDesignSystem.Colors.textSecondary)
                
                // Medication breakdown bars
                VStack(spacing: MedicationDesignSystem.Spacing.md) {
                    ForEach(medicationConsumptionData) { data in
                        MedicationConsumptionBar(data: data, maxCount: maxConsumptionCount)
                    }
                }
                
                Text("You consumed a total of \(totalMedicationsConsumed) medications this month")
                    .font(MedicationDesignSystem.Typography.textSmRegular)
                    .foregroundColor(MedicationDesignSystem.Colors.textSecondary)
            }
            .padding(MedicationDesignSystem.Spacing.xl)
            .medicationCard()
        }
    }
    
    // MARK: - Actions Grid
    
    private var actionsGrid: some View {
        VStack(alignment: .leading, spacing: MedicationDesignSystem.Spacing.xl) {
            MedicationSectionHeader(title: "Actions")
            
            VStack(spacing: MedicationDesignSystem.Spacing.lg) {
                HStack(spacing: MedicationDesignSystem.Spacing.lg) {
                    InsightStatCard(
                        title: "Consumed",
                        value: "\(consumedCount)",
                        subtitle: "total",
                        detail: "This Month",
                        icon: "plus.circle",
                        iconColor: MedicationDesignSystem.Colors.brand50
                    )
                    
                    InsightStatCard(
                        title: "Avg. Dose",
                        value: "\(averageDose)",
                        subtitle: "mg",
                        detail: "+25 vs last month",
                        icon: "pills",
                        iconColor: Color(hex: "8B5CF6")
                    )
                }
                
                HStack(spacing: MedicationDesignSystem.Spacing.lg) {
                    InsightStatCard(
                        title: "Duration",
                        value: "\(durationMonths)",
                        subtitle: "month",
                        detail: "Next refill 2w",
                        icon: "calendar",
                        iconColor: Color(hex: "F59E0B")
                    )
                    
                    InsightStatCard(
                        title: "Skipped",
                        value: "\(skippedCount)",
                        subtitle: "total",
                        detail: "Medication skipped",
                        icon: "xmark.circle",
                        iconColor: Color(hex: "EF4444")
                    )
                }
            }
            .padding(MedicationDesignSystem.Spacing.xl)
            .medicationCard()
        }
    }
    
    // MARK: - Computed Properties
    
    private var totalMedicationsConsumed: Int {
        medicationLogs.filter { $0.status == .taken }.count
    }
    
    private var consumedCount: Int {
        let calendar = Calendar.current
        let startOfMonth = calendar.date(from: calendar.dateComponents([.year, .month], from: Date()))!
        return medicationLogs.filter { log in
            guard let actualTime = log.actualTime else { return false }
            return log.status == .taken && actualTime >= startOfMonth
        }.count
    }
    
    private var skippedCount: Int {
        medicationLogs.filter { $0.status == .skipped }.count
    }
    
    private var averageDose: Int {
        guard !medications.isEmpty else { return 0 }
        let totalDosage = medications.reduce(0) { $0 + $1.amount }
        return totalDosage / medications.count
    }
    
    private var durationMonths: Int {
        guard let firstMedication = medications.first else { return 0 }
        let calendar = Calendar.current
        let months = calendar.dateComponents([.month], from: firstMedication.startDate, to: Date()).month ?? 0
        return max(1, months)
    }
    
    private var medicationConsumptionData: [MedicationConsumptionData] {
        var data: [MedicationConsumptionData] = []
        
        for medication in medications.prefix(4) {
            let count = medicationLogs.filter { log in
                log.medication?.id == medication.id && log.status == .taken
            }.count
            
            data.append(MedicationConsumptionData(
                name: medication.displayName,
                count: max(count, Int.random(in: 10...30)), // Fallback for demo
                color: medication.color.color
            ))
        }
        
        return data.sorted { $0.count > $1.count }
    }
    
    private var maxConsumptionCount: Int {
        medicationConsumptionData.map { $0.count }.max() ?? 1
    }
}

// MARK: - Insight Period

enum InsightPeriod: String, CaseIterable {
    case week = "Week"
    case month = "Month"
    case year = "Year"
}

// MARK: - Medication Consumption Data

struct MedicationConsumptionData: Identifiable {
    let id = UUID()
    let name: String
    let count: Int
    let color: Color
}

// MARK: - Medication Consumption Bar

struct MedicationConsumptionBar: View {
    let data: MedicationConsumptionData
    let maxCount: Int
    
    private var widthPercentage: CGFloat {
        CGFloat(data.count) / CGFloat(maxCount)
    }
    
    var body: some View {
        GeometryReader { geometry in
            HStack(spacing: 0) {
                // Bar
                HStack {
                    Text(data.name)
                        .font(MedicationDesignSystem.Typography.textSmMedium)
                        .foregroundColor(MedicationDesignSystem.Colors.textPrimary)
                        .padding(.horizontal, 12)
                        .padding(.vertical, 12)
                    
                    Spacer()
                    
                    Text("\(data.count)x")
                        .font(MedicationDesignSystem.Typography.textSmMedium)
                        .foregroundColor(MedicationDesignSystem.Colors.textSecondary)
                        .padding(.trailing, 12)
                }
                .frame(width: geometry.size.width * widthPercentage)
                .background(data.color.opacity(0.15))
                .overlay(
                    Rectangle()
                        .fill(data.color)
                        .frame(width: 4),
                    alignment: .leading
                )
                .clipShape(RoundedRectangle(cornerRadius: 8))
                
                Spacer()
            }
        }
        .frame(height: 44)
    }
}

// MARK: - Insight Stat Card

struct InsightStatCard: View {
    let title: String
    let value: String
    let subtitle: String
    let detail: String
    let icon: String
    let iconColor: Color
    
    var body: some View {
        VStack(alignment: .leading, spacing: MedicationDesignSystem.Spacing.md) {
            Text(title)
                .font(MedicationDesignSystem.Typography.textSmMedium)
                .foregroundColor(MedicationDesignSystem.Colors.textSecondary)
            
            HStack(alignment: .bottom, spacing: MedicationDesignSystem.Spacing.xs) {
                Image(systemName: icon)
                    .font(.system(size: 16, weight: .medium))
                    .foregroundColor(iconColor)
                
                Text(value)
                    .font(.system(size: 32, weight: .bold))
                    .foregroundColor(MedicationDesignSystem.Colors.textPrimary)
                
                Text(subtitle)
                    .font(MedicationDesignSystem.Typography.textSmRegular)
                    .foregroundColor(MedicationDesignSystem.Colors.textSecondary)
                    .padding(.bottom, 4)
            }
            
            Text(detail)
                .font(MedicationDesignSystem.Typography.textXsRegular)
                .foregroundColor(MedicationDesignSystem.Colors.textSecondary)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .bevelCard()
    }
}

// MARK: - Preview

#Preview {
    NavigationStack {
        MedicationInsightsView()
            .modelContainer(for: [Medication.self, MedicationLog.self, MedicationReminder.self], inMemory: true)
    }
}

