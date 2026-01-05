//
//  MedicationListView.swift
//  diabete- care
//
//  All Medications List View
//

import SwiftUI
import SwiftData

struct MedicationListView: View {
    @Environment(\.dismiss) private var dismiss
    @Environment(\.modelContext) private var modelContext
    @Query(sort: \Medication.name) private var medications: [Medication]
    
    @State private var searchText = ""
    @State private var selectedFilter: MedicationFilter = .all
    @State private var showAddMedication = false
    @State private var selectedMedication: Medication?
    
    enum MedicationFilter: String, CaseIterable {
        case all = "All"
        case active = "Active"
        case inactive = "Inactive"
    }
    
    private var filteredMedications: [Medication] {
        var result = medications
        
        // Search filter
        if !searchText.isEmpty {
            result = result.filter { medication in
                medication.name.localizedCaseInsensitiveContains(searchText) ||
                medication.brandName.localizedCaseInsensitiveContains(searchText)
            }
        }
        
        // Status filter
        switch selectedFilter {
        case .all:
            break
        case .active:
            result = result.filter { $0.isReminderEnabled }
        case .inactive:
            result = result.filter { !$0.isReminderEnabled }
        }
        
        return result
    }
    
    var body: some View {
        VStack(spacing: 0) {
            // Top Navigation
            MedicationTopNav(
                title: "All Medications",
                showBackButton: true,
                showRightIcon: true,
                rightIcon: "plus",
                onBack: { dismiss() },
                onRightAction: { showAddMedication = true }
            )
            
            // Search & Filter
            VStack(spacing: MedicationDesignSystem.Spacing.lg) {
                MedicationSearchInput(
                    text: $searchText,
                    placeholder: "Search medications..."
                )
                
                // Filter Tabs
                HStack(spacing: MedicationDesignSystem.Spacing.md) {
                    ForEach(MedicationFilter.allCases, id: \.self) { filter in
                        FilterTab(
                            title: filter.rawValue,
                            count: countFor(filter: filter),
                            isSelected: selectedFilter == filter
                        ) {
                            withAnimation(.spring(response: 0.3, dampingFraction: 0.7)) {
                                selectedFilter = filter
                            }
                        }
                    }
                }
            }
            .padding(.horizontal, MedicationDesignSystem.Spacing.xl)
            .padding(.vertical, MedicationDesignSystem.Spacing.lg)
            
            // Medication List
            ScrollView {
                if filteredMedications.isEmpty {
                    emptyState
                } else {
                    LazyVStack(spacing: MedicationDesignSystem.Spacing.md) {
                        ForEach(filteredMedications) { medication in
                            MedicationListRow(medication: medication) {
                                selectedMedication = medication
                            }
                        }
                    }
                    .padding(.horizontal, MedicationDesignSystem.Spacing.xl)
                    .padding(.vertical, MedicationDesignSystem.Spacing.lg)
                }
            }
        }
        .background(MedicationDesignSystem.Colors.screenBackground)
        .navigationBarHidden(true)
        .sheet(isPresented: $showAddMedication) {
            NavigationStack {
                AddMedicationSearchView(
                    onSelectMedication: { _ in },
                    onScanWithAI: {}
                )
            }
        }
        .sheet(item: $selectedMedication) { medication in
            NavigationStack {
                MedicationDetailView(medication: medication)
            }
        }
    }
    
    // MARK: - Empty State
    
    private var emptyState: some View {
        VStack(spacing: MedicationDesignSystem.Spacing.xl) {
            Image(systemName: "pills")
                .font(.system(size: 48, weight: .light))
                .foregroundColor(MedicationDesignSystem.Colors.gray40)
            
            Text(searchText.isEmpty ? "No Medications" : "No Results")
                .font(MedicationDesignSystem.Typography.textMdSemiBold)
                .foregroundColor(MedicationDesignSystem.Colors.textPrimary)
            
            Text(searchText.isEmpty
                 ? "Add your first medication to get started."
                 : "Try a different search term.")
                .font(MedicationDesignSystem.Typography.textSmRegular)
                .foregroundColor(MedicationDesignSystem.Colors.textSecondary)
                .multilineTextAlignment(.center)
            
            if searchText.isEmpty {
                Button(action: { showAddMedication = true }) {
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
        }
        .frame(maxWidth: .infinity)
        .padding(MedicationDesignSystem.Spacing.page)
    }
    
    // MARK: - Helpers
    
    private func countFor(filter: MedicationFilter) -> Int {
        switch filter {
        case .all:
            return medications.count
        case .active:
            return medications.filter { $0.isReminderEnabled }.count
        case .inactive:
            return medications.filter { !$0.isReminderEnabled }.count
        }
    }
}

// MARK: - Filter Tab

struct FilterTab: View {
    let title: String
    let count: Int
    let isSelected: Bool
    let action: () -> Void
    
    var body: some View {
        Button(action: action) {
            HStack(spacing: MedicationDesignSystem.Spacing.xs) {
                Text(title)
                    .font(MedicationDesignSystem.Typography.textSmMedium)
                
                Text("\(count)")
                    .font(MedicationDesignSystem.Typography.textXsMedium)
                    .padding(.horizontal, 6)
                    .padding(.vertical, 2)
                    .background(isSelected ? .white.opacity(0.2) : MedicationDesignSystem.Colors.gray20)
                    .clipShape(RoundedRectangle(cornerRadius: 4))
            }
            .foregroundColor(isSelected ? .white : MedicationDesignSystem.Colors.textSecondary)
            .padding(.horizontal, 12)
            .padding(.vertical, 8)
            .background(isSelected ? MedicationDesignSystem.Colors.brand50 : MedicationDesignSystem.Colors.gray5)
            .clipShape(RoundedRectangle(cornerRadius: MedicationDesignSystem.CornerRadius.pill))
        }
    }
}

// MARK: - Medication List Row

struct MedicationListRow: View {
    let medication: Medication
    let onTap: () -> Void
    
    var body: some View {
        Button(action: onTap) {
            HStack(spacing: MedicationDesignSystem.Spacing.lg) {
                PillShapeView(shape: medication.shape, size: 48, color: medication.color)
                
                VStack(alignment: .leading, spacing: MedicationDesignSystem.Spacing.xs) {
                    Text(medication.displayName)
                        .font(MedicationDesignSystem.Typography.textSmSemiBold)
                        .foregroundColor(MedicationDesignSystem.Colors.textPrimary)
                    
                    Text(medication.dosage)
                        .font(MedicationDesignSystem.Typography.textXsRegular)
                        .foregroundColor(MedicationDesignSystem.Colors.textSecondary)
                    
                    HStack(spacing: MedicationDesignSystem.Spacing.sm) {
                        Text(medication.formattedSchedule)
                            .font(MedicationDesignSystem.Typography.textXsRegular)
                            .foregroundColor(MedicationDesignSystem.Colors.brand50)
                        
                        Circle()
                            .fill(MedicationDesignSystem.Colors.gray30)
                            .frame(width: 3, height: 3)
                        
                        Text(medication.frequency.displayName)
                            .font(MedicationDesignSystem.Typography.textXsRegular)
                            .foregroundColor(MedicationDesignSystem.Colors.textSecondary)
                    }
                }
                
                Spacer()
                
                VStack(alignment: .trailing, spacing: MedicationDesignSystem.Spacing.xs) {
                    // Status indicator
                    Circle()
                        .fill(medication.isReminderEnabled ? MedicationDesignSystem.Colors.success : MedicationDesignSystem.Colors.gray40)
                        .frame(width: 8, height: 8)
                    
                    Image(systemName: "chevron.right")
                        .font(.system(size: 12, weight: .medium))
                        .foregroundColor(MedicationDesignSystem.Colors.gray40)
                }
            }
            .bevelCard()
        }
        .buttonStyle(.plain)
    }
}

// MARK: - Preview

#Preview {
    MedicationListView()
        .modelContainer(for: [Medication.self], inMemory: true)
}

