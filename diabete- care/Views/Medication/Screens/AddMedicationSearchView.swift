//
//  AddMedicationSearchView.swift
//  diabete- care
//
//  Add Medication Search Screen - Simplified Version
//

import SwiftUI

struct AddMedicationSearchView: View {
    @Environment(\.dismiss) private var dismiss
    @State private var searchText = ""
    @State private var selectedDrug: DrugDatabaseItem?
    @State private var showForm = false
    @State private var selectedCategory: MedicationCategory = .all
    @State private var recentSearches: [String] = ["Metformin", "Lipitor"]
    
    var onSelectMedication: ((DrugDatabaseItem) -> Void)?
    var onScanWithAI: (() -> Void)?
    
    private var searchResults: [DrugDatabaseItem] {
        var results = DrugDatabaseItem.search(searchText)
        
        if selectedCategory != .all {
            results = results.filter { $0.category == selectedCategory.rawValue }
        }
        
        return results
    }
    
    var body: some View {
        VStack(spacing: 0) {
            // Top Navigation
            MedicationTopNav(
                title: "Add Medication",
                showBackButton: true,
                showRightIcon: false,
                onBack: { dismiss() }
            )
            
            ScrollView {
                VStack(spacing: MedicationDesignSystem.Spacing.section) {
                    // Header
                    headerSection
                    
                    // Search Section
                    searchSection
                    
                    // Categories
                    categoriesSection
                    
                    // AI Scan Option
                    aiScanSection
                    
                    // Content based on search state
                    if searchText.isEmpty {
                        // Recent Searches
                        if !recentSearches.isEmpty {
                            recentSearchesSection
                        }
                        
                        // Popular Medications
                        popularSection
                    } else {
                        // Search Results
                        searchResultsSection
                    }
                }
                .padding(.horizontal, MedicationDesignSystem.Spacing.xl)
                .padding(.vertical, MedicationDesignSystem.Spacing.xxl)
            }
        }
        .background(MedicationDesignSystem.Colors.screenBackground)
        .navigationBarHidden(true)
        .sheet(item: $selectedDrug) { drug in
            NavigationStack {
                AddMedicationFormView(prefilledDrug: drug)
            }
        }
    }
    
    // MARK: - Header Section
    
    private var headerSection: some View {
        VStack(spacing: MedicationDesignSystem.Spacing.xl) {
            // Icon
            Circle()
                .fill(MedicationDesignSystem.Colors.brand5)
                .frame(width: 64, height: 64)
                .overlay(
                    Image(systemName: "pills.fill")
                        .font(.system(size: 28, weight: .medium))
                        .foregroundColor(MedicationDesignSystem.Colors.brand50)
                )
            
            VStack(spacing: MedicationDesignSystem.Spacing.md) {
                Text("Add Medication")
                    .font(MedicationDesignSystem.Typography.headingSmBold)
                    .foregroundColor(MedicationDesignSystem.Colors.textPrimary)
                
                Text("Search our database of over 12,000 medications or scan with AI to quickly add your medication.")
                    .font(MedicationDesignSystem.Typography.paragraphMd)
                    .foregroundColor(MedicationDesignSystem.Colors.textSecondary)
                    .multilineTextAlignment(.center)
            }
        }
    }
    
    // MARK: - Search Section
    
    private var searchSection: some View {
        VStack(alignment: .leading, spacing: MedicationDesignSystem.Spacing.lg) {
            MedicationSearchInput(
                text: $searchText,
                placeholder: "Search medications, brands..."
            )
            
            Text("12,158 total medication database")
                .font(MedicationDesignSystem.Typography.textSmRegular)
                .foregroundColor(MedicationDesignSystem.Colors.textSecondary)
        }
    }
    
    // MARK: - Categories Section
    
    private var categoriesSection: some View {
        ScrollView(.horizontal, showsIndicators: false) {
            HStack(spacing: MedicationDesignSystem.Spacing.md) {
                ForEach(MedicationCategory.allCases, id: \.self) { category in
                    CategoryFilterChip(
                        title: category.displayName,
                        isSelected: selectedCategory == category,
                        action: {
                            withAnimation(.spring(response: 0.3, dampingFraction: 0.7)) {
                                selectedCategory = category
                            }
                        }
                    )
                }
            }
        }
    }
    
    // MARK: - AI Scan Section
    
    private var aiScanSection: some View {
        MedicationListItem(
            icon: "camera.viewfinder",
            iconBackground: MedicationDesignSystem.Colors.brand5,
            title: "Or scan with AI",
            subtitle: "Take a photo of your medication",
            action: {
                onScanWithAI?()
            }
        )
    }
    
    // MARK: - Recent Searches Section
    
    private var recentSearchesSection: some View {
        VStack(alignment: .leading, spacing: MedicationDesignSystem.Spacing.lg) {
            HStack {
                Text("Recent Searches")
                    .font(MedicationDesignSystem.Typography.textMdBold)
                    .foregroundColor(MedicationDesignSystem.Colors.textPrimary)
                
                Spacer()
                
                Button(action: { recentSearches.removeAll() }) {
                    Text("Clear")
                        .font(MedicationDesignSystem.Typography.textSmMedium)
                        .foregroundColor(MedicationDesignSystem.Colors.brand50)
                }
            }
            
            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: MedicationDesignSystem.Spacing.md) {
                    ForEach(recentSearches, id: \.self) { search in
                        RecentSearchChip(text: search) {
                            searchText = search
                        } onRemove: {
                            recentSearches.removeAll { $0 == search }
                        }
                    }
                }
            }
        }
    }
    
    // MARK: - Popular Section
    
    private var popularSection: some View {
        VStack(alignment: .leading, spacing: MedicationDesignSystem.Spacing.lg) {
            MedicationSectionHeader(title: "Popular Medications")
            
            VStack(spacing: MedicationDesignSystem.Spacing.md) {
                ForEach(DrugDatabaseItem.sampleDrugs.prefix(5)) { drug in
                    DrugSearchRow(drug: drug) {
                        addToRecentSearches(drug.name)
                        selectedDrug = drug
                        onSelectMedication?(drug)
                    }
                }
            }
        }
    }
    
    // MARK: - Search Results Section
    
    private var searchResultsSection: some View {
        VStack(alignment: .leading, spacing: MedicationDesignSystem.Spacing.lg) {
            HStack {
                Text("Search Results")
                    .font(MedicationDesignSystem.Typography.textMdBold)
                    .foregroundColor(MedicationDesignSystem.Colors.textPrimary)
                
                Spacer()
                
                Text("\(searchResults.count) found")
                    .font(MedicationDesignSystem.Typography.textSmRegular)
                    .foregroundColor(MedicationDesignSystem.Colors.textSecondary)
            }
            
            if searchResults.isEmpty {
                emptySearchView
            } else {
                VStack(spacing: MedicationDesignSystem.Spacing.md) {
                    ForEach(searchResults) { drug in
                        DrugSearchRow(drug: drug) {
                            addToRecentSearches(drug.name)
                            selectedDrug = drug
                            onSelectMedication?(drug)
                        }
                    }
                }
            }
        }
    }
    
    // MARK: - Empty Search View
    
    private var emptySearchView: some View {
        VStack(spacing: MedicationDesignSystem.Spacing.xl) {
            Image(systemName: "magnifyingglass")
                .font(.system(size: 40, weight: .light))
                .foregroundColor(MedicationDesignSystem.Colors.gray40)
            
            Text("No medications found")
                .font(MedicationDesignSystem.Typography.textMdSemiBold)
                .foregroundColor(MedicationDesignSystem.Colors.textPrimary)
            
            Text("Try a different search term or add manually.")
                .font(MedicationDesignSystem.Typography.textSmRegular)
                .foregroundColor(MedicationDesignSystem.Colors.textSecondary)
            
            Button(action: {
                selectedDrug = DrugDatabaseItem(name: searchText)
            }) {
                HStack(spacing: MedicationDesignSystem.Spacing.md) {
                    Image(systemName: "plus")
                        .font(.system(size: 14, weight: .semibold))
                    
                    Text("Add \"\(searchText)\" Manually")
                        .font(MedicationDesignSystem.Typography.textSmSemiBold)
                }
                .foregroundColor(MedicationDesignSystem.Colors.brand50)
            }
        }
        .frame(maxWidth: .infinity)
        .padding(MedicationDesignSystem.Spacing.page)
        .medicationCard()
    }
    
    // MARK: - Helper Functions
    
    private func addToRecentSearches(_ text: String) {
        if !recentSearches.contains(text) {
            recentSearches.insert(text, at: 0)
            if recentSearches.count > 5 {
                recentSearches.removeLast()
            }
        }
    }
}

// MARK: - Drug Search Row

struct DrugSearchRow: View {
    let drug: DrugDatabaseItem
    let onSelect: () -> Void
    
    var body: some View {
        Button(action: onSelect) {
            HStack(spacing: MedicationDesignSystem.Spacing.lg) {
                PillShapeView(shape: drug.shape, size: 48, color: .teal)
                
                VStack(alignment: .leading, spacing: MedicationDesignSystem.Spacing.xs) {
                    Text(drug.name)
                        .font(MedicationDesignSystem.Typography.textSmSemiBold)
                        .foregroundColor(MedicationDesignSystem.Colors.textPrimary)
                    
                    if !drug.genericName.isEmpty {
                        Text("Also known as \(drug.genericName)")
                            .font(MedicationDesignSystem.Typography.textXsRegular)
                            .foregroundColor(MedicationDesignSystem.Colors.textSecondary)
                    }
                    
                    if !drug.category.isEmpty {
                        Text(drug.category)
                            .font(MedicationDesignSystem.Typography.textXsRegular)
                            .foregroundColor(MedicationDesignSystem.Colors.brand50)
                    }
                }
                
                Spacer()
                
                Image(systemName: MedicationDesignSystem.Icons.forward)
                    .font(.system(size: 14, weight: .medium))
                    .foregroundColor(MedicationDesignSystem.Colors.gray60)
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

// MARK: - Preview

#Preview {
    AddMedicationSearchView()
}
