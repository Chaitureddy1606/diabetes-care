//
//  MedicationSearchSheet.swift
//  diabete- care
//
//  Modern Medication Search Sheet with Categories, Filters, and Recent Searches
//

import SwiftUI

struct MedicationSearchSheet: View {
    @Environment(\.dismiss) private var dismiss
    @State private var searchText = ""
    @State private var selectedCategory: MedicationCategory = .all
    @State private var recentSearches: [String] = ["Metformin", "Lipitor", "Amoxicillin"]
    @State private var selectedDrug: DrugDatabaseItem?
    @State private var showForm = false
    
    private var searchResults: [DrugDatabaseItem] {
        var results = DrugDatabaseItem.search(searchText)
        
        if selectedCategory != .all {
            results = results.filter { $0.category == selectedCategory.rawValue }
        }
        
        return results
    }
    
    var body: some View {
        NavigationStack {
            VStack(spacing: 0) {
                // Header
                headerSection
                
                ScrollView {
                    VStack(spacing: MedicationDesignSystem.Spacing.section) {
                        // Search Bar
                        searchBarSection
                        
                        // Categories Filter
                        categoriesSection
                        
                        // Content based on search state
                        if searchText.isEmpty {
                            // Recent Searches
                            if !recentSearches.isEmpty {
                                recentSearchesSection
                            }
                            
                            // AI Scan Option
                            aiScanSection
                            
                            // Popular Medications
                            popularMedicationsSection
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
    }
    
    // MARK: - Header Section
    
    private var headerSection: some View {
        HStack {
            Button(action: { dismiss() }) {
                Image(systemName: "xmark")
                    .font(.system(size: 16, weight: .semibold))
                    .foregroundColor(MedicationDesignSystem.Colors.textPrimary)
                    .frame(width: 32, height: 32)
                    .background(MedicationDesignSystem.Colors.gray5)
                    .clipShape(Circle())
            }
            
            Spacer()
            
            Text("Search Medication")
                .font(MedicationDesignSystem.Typography.textMdSemiBold)
                .foregroundColor(MedicationDesignSystem.Colors.textPrimary)
            
            Spacer()
            
            // Placeholder for symmetry
            Color.clear
                .frame(width: 32, height: 32)
        }
        .padding(.horizontal, MedicationDesignSystem.Spacing.xl)
        .padding(.vertical, MedicationDesignSystem.Spacing.lg)
        .background(MedicationDesignSystem.Colors.screenBackground)
    }
    
    // MARK: - Search Bar Section
    
    private var searchBarSection: some View {
        VStack(spacing: MedicationDesignSystem.Spacing.md) {
            MedicationSearchInput(
                text: $searchText,
                placeholder: "Search medications, brands, or conditions..."
            )
            
            if searchText.isEmpty {
                Text("Search over 12,000+ medications")
                    .font(MedicationDesignSystem.Typography.textXsRegular)
                    .foregroundColor(MedicationDesignSystem.Colors.textSecondary)
            }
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
            
            FlowLayout(spacing: MedicationDesignSystem.Spacing.md) {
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
    
    // MARK: - AI Scan Section
    
    private var aiScanSection: some View {
        Button(action: {
            // Handle AI scan
        }) {
            HStack(spacing: MedicationDesignSystem.Spacing.lg) {
                ZStack {
                    Circle()
                        .fill(
                            LinearGradient(
                                colors: [MedicationDesignSystem.Colors.brand50, MedicationDesignSystem.Colors.brand50.opacity(0.7)],
                                startPoint: .topLeading,
                                endPoint: .bottomTrailing
                            )
                        )
                        .frame(width: 48, height: 48)
                    
                    Image(systemName: "camera.viewfinder")
                        .font(.system(size: 22, weight: .medium))
                        .foregroundColor(.white)
                }
                
                VStack(alignment: .leading, spacing: MedicationDesignSystem.Spacing.xs) {
                    HStack(spacing: MedicationDesignSystem.Spacing.sm) {
                        Text("Scan with AI")
                            .font(MedicationDesignSystem.Typography.textMdSemiBold)
                            .foregroundColor(MedicationDesignSystem.Colors.textPrimary)
                        
                        Text("NEW")
                            .font(.system(size: 10, weight: .bold))
                            .foregroundColor(.white)
                            .padding(.horizontal, 6)
                            .padding(.vertical, 2)
                            .background(MedicationDesignSystem.Colors.brand50)
                            .clipShape(RoundedRectangle(cornerRadius: 4))
                    }
                    
                    Text("Take a photo of your medication to quickly add it")
                        .font(MedicationDesignSystem.Typography.textSmRegular)
                        .foregroundColor(MedicationDesignSystem.Colors.textSecondary)
                }
                
                Spacer()
                
                Image(systemName: "chevron.right")
                    .font(.system(size: 14, weight: .medium))
                    .foregroundColor(MedicationDesignSystem.Colors.gray40)
            }
            .padding(MedicationDesignSystem.Spacing.xl)
            .background(
                LinearGradient(
                    colors: [MedicationDesignSystem.Colors.brand5, Color.white],
                    startPoint: .leading,
                    endPoint: .trailing
                )
            )
            .clipShape(RoundedRectangle(cornerRadius: MedicationDesignSystem.CornerRadius.xLarge))
            .overlay(
                RoundedRectangle(cornerRadius: MedicationDesignSystem.CornerRadius.xLarge)
                    .stroke(MedicationDesignSystem.Colors.brand20, lineWidth: 1)
            )
        }
        .buttonStyle(.plain)
    }
    
    // MARK: - Popular Medications Section
    
    private var popularMedicationsSection: some View {
        VStack(alignment: .leading, spacing: MedicationDesignSystem.Spacing.lg) {
            Text("Popular Medications")
                .font(MedicationDesignSystem.Typography.textMdBold)
                .foregroundColor(MedicationDesignSystem.Colors.textPrimary)
            
            VStack(spacing: MedicationDesignSystem.Spacing.md) {
                ForEach(Array(DrugDatabaseItem.sampleDrugs.prefix(6).enumerated()), id: \.element.id) { index, drug in
                    MedicationSearchRow(drug: drug, rank: index + 1) {
                        addToRecentSearches(drug.name)
                        selectedDrug = drug
                    }
                }
            }
        }
    }
    
    // MARK: - Search Results Section
    
    private var searchResultsSection: some View {
        VStack(alignment: .leading, spacing: MedicationDesignSystem.Spacing.lg) {
            HStack {
                Text("Results")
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
                        MedicationSearchRow(drug: drug, rank: nil) {
                            addToRecentSearches(drug.name)
                            selectedDrug = drug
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

// MARK: - Medication Category

enum MedicationCategory: String, CaseIterable {
    case all = "All"
    case diabetes = "Diabetes"
    case bloodPressure = "Blood Pressure"
    case cholesterol = "Cholesterol"
    case thyroid = "Thyroid"
    case antibiotic = "Antibiotic"
    case painRelief = "Pain Relief"
    case mental = "Mental Health"
    
    var displayName: String {
        rawValue
    }
}

// MARK: - Recent Search Chip

struct RecentSearchChip: View {
    let text: String
    let onTap: () -> Void
    let onRemove: () -> Void
    
    var body: some View {
        HStack(spacing: MedicationDesignSystem.Spacing.sm) {
            Image(systemName: "clock.arrow.circlepath")
                .font(.system(size: 12, weight: .medium))
                .foregroundColor(MedicationDesignSystem.Colors.gray60)
            
            Text(text)
                .font(MedicationDesignSystem.Typography.textSmMedium)
                .foregroundColor(MedicationDesignSystem.Colors.textPrimary)
            
            Button(action: onRemove) {
                Image(systemName: "xmark")
                    .font(.system(size: 10, weight: .medium))
                    .foregroundColor(MedicationDesignSystem.Colors.gray40)
            }
        }
        .padding(.horizontal, 12)
        .padding(.vertical, 8)
        .background(MedicationDesignSystem.Colors.gray5)
        .clipShape(RoundedRectangle(cornerRadius: MedicationDesignSystem.CornerRadius.pill))
        .overlay(
            RoundedRectangle(cornerRadius: MedicationDesignSystem.CornerRadius.pill)
                .stroke(MedicationDesignSystem.Colors.gray20, lineWidth: 1)
        )
        .onTapGesture(perform: onTap)
    }
}

// MARK: - Medication Search Row

struct MedicationSearchRow: View {
    let drug: DrugDatabaseItem
    let rank: Int?
    let onSelect: () -> Void
    
    var body: some View {
        Button(action: onSelect) {
            HStack(spacing: MedicationDesignSystem.Spacing.lg) {
                ZStack(alignment: .topLeading) {
                    PillShapeView(shape: drug.shape, size: 48, color: .teal)
                    
                    if let rank = rank {
                        Text("\(rank)")
                            .font(.system(size: 10, weight: .bold))
                            .foregroundColor(.white)
                            .frame(width: 18, height: 18)
                            .background(MedicationDesignSystem.Colors.brand50)
                            .clipShape(Circle())
                            .offset(x: -4, y: -4)
                    }
                }
                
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
                        HStack(spacing: MedicationDesignSystem.Spacing.xs) {
                            Circle()
                                .fill(MedicationDesignSystem.Colors.brand50)
                                .frame(width: 6, height: 6)
                            
                            Text(drug.category)
                                .font(MedicationDesignSystem.Typography.textXsRegular)
                                .foregroundColor(MedicationDesignSystem.Colors.brand50)
                        }
                    }
                }
                
                Spacer()
                
                Image(systemName: MedicationDesignSystem.Icons.forward)
                    .font(.system(size: 14, weight: .medium))
                    .foregroundColor(MedicationDesignSystem.Colors.gray40)
            }
            .padding(MedicationDesignSystem.Spacing.lg)
            .background(Color.white)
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
    MedicationSearchSheet()
}

