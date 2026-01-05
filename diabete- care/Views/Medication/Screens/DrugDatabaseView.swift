//
//  DrugDatabaseView.swift
//  diabete- care
//
//  Drug Database Search with Categories and Filters
//

import SwiftUI

struct DrugDatabaseView: View {
    @Environment(\.dismiss) private var dismiss
    @State private var searchText = ""
    @State private var selectedCategory: MedicationCategory = .all
    @State private var selectedDrug: DrugDatabaseItem? = nil
    
    private var filteredDrugs: [DrugDatabaseItem] {
        var results = DrugDatabaseItem.sampleDrugs
        
        if !searchText.isEmpty {
            results = DrugDatabaseItem.search(searchText)
        }
        
        if selectedCategory != .all {
            results = results.filter { $0.category == selectedCategory.rawValue }
        }
        
        return results
    }
    
    var body: some View {
        VStack(spacing: 0) {
            // Top Navigation
            MedicationTopNav(
                title: "Drug Database",
                showBackButton: true,
                showRightIcon: true,
                rightIcon: "questionmark",
                onBack: { dismiss() }
            )
            
            ScrollView {
                VStack(spacing: MedicationDesignSystem.Spacing.section) {
                    // Header Section
                    headerSection
                    
                    // Search Section
                    searchSection
                    
                    // Categories Filter
                    categoriesSection
                    
                    // Results Section
                    resultsSection
                }
                .padding(.horizontal, MedicationDesignSystem.Spacing.xl)
                .padding(.vertical, MedicationDesignSystem.Spacing.xxl)
            }
        }
        .background(MedicationDesignSystem.Colors.screenBackground)
        .navigationBarHidden(true)
        .sheet(item: $selectedDrug) { drug in
            DrugDetailView(drug: drug)
        }
    }
    
    // MARK: - Header Section
    
    private var headerSection: some View {
        VStack(spacing: MedicationDesignSystem.Spacing.xl) {
            // Illustration
            DrugDatabaseHeaderIllustration()
                .frame(height: 140)
            
            VStack(spacing: MedicationDesignSystem.Spacing.md) {
                Text("Drug Database")
                    .font(MedicationDesignSystem.Typography.headingSmBold)
                    .foregroundColor(MedicationDesignSystem.Colors.textPrimary)
                
                Text("Search our comprehensive database of over 12,000 medications to find detailed information about drugs, dosages, and interactions.")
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
                placeholder: "Search medications, brands, or conditions..."
            )
            
            HStack(spacing: MedicationDesignSystem.Spacing.sm) {
                Text("12,158 total medications")
                    .font(MedicationDesignSystem.Typography.textSmRegular)
                    .foregroundColor(MedicationDesignSystem.Colors.textSecondary)
            }
            
            // Quick Search Tags
            HStack(spacing: MedicationDesignSystem.Spacing.sm) {
                Text("Popular:")
                    .font(MedicationDesignSystem.Typography.textSmRegular)
                    .foregroundColor(MedicationDesignSystem.Colors.textSecondary)
                
                ScrollView(.horizontal, showsIndicators: false) {
                    HStack(spacing: MedicationDesignSystem.Spacing.md) {
                        ForEach(["Metformin", "Lipitor", "Amoxicillin", "Lisinopril"], id: \.self) { drug in
                            Button(action: { searchText = drug }) {
                                Text(drug)
                                    .font(MedicationDesignSystem.Typography.textXsMedium)
                                    .foregroundColor(MedicationDesignSystem.Colors.brand50)
                                    .padding(.horizontal, 10)
                                    .padding(.vertical, 6)
                                    .background(MedicationDesignSystem.Colors.brand5)
                                    .clipShape(RoundedRectangle(cornerRadius: MedicationDesignSystem.CornerRadius.pill))
                                    .overlay(
                                        RoundedRectangle(cornerRadius: MedicationDesignSystem.CornerRadius.pill)
                                            .stroke(MedicationDesignSystem.Colors.brand20, lineWidth: 1)
                                    )
                            }
                        }
                    }
                }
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
    
    // MARK: - Results Section
    
    private var resultsSection: some View {
        VStack(alignment: .leading, spacing: MedicationDesignSystem.Spacing.lg) {
            HStack {
                Text(searchText.isEmpty && selectedCategory == .all ? "All Medications" : "Results")
                    .font(MedicationDesignSystem.Typography.textMdBold)
                    .foregroundColor(MedicationDesignSystem.Colors.textPrimary)
                
                Spacer()
                
                Text("\(filteredDrugs.count) found")
                    .font(MedicationDesignSystem.Typography.textSmRegular)
                    .foregroundColor(MedicationDesignSystem.Colors.textSecondary)
            }
            
            if filteredDrugs.isEmpty {
                emptyResultsView
            } else {
                VStack(spacing: MedicationDesignSystem.Spacing.md) {
                    ForEach(Array(filteredDrugs.enumerated()), id: \.element.id) { index, drug in
                        MedicationSearchRow(drug: drug, rank: searchText.isEmpty && selectedCategory == .all ? index + 1 : nil) {
                            selectedDrug = drug
                        }
                    }
                }
            }
        }
    }
    
    // MARK: - Empty Results
    
    private var emptyResultsView: some View {
        VStack(spacing: MedicationDesignSystem.Spacing.xl) {
            Image(systemName: "magnifyingglass")
                .font(.system(size: 48, weight: .light))
                .foregroundColor(MedicationDesignSystem.Colors.gray40)
            
            Text("No medications found")
                .font(MedicationDesignSystem.Typography.textMdSemiBold)
                .foregroundColor(MedicationDesignSystem.Colors.textPrimary)
            
            Text("Try searching with a different term or category.")
                .font(MedicationDesignSystem.Typography.textSmRegular)
                .foregroundColor(MedicationDesignSystem.Colors.textSecondary)
                .multilineTextAlignment(.center)
        }
        .frame(maxWidth: .infinity)
        .padding(MedicationDesignSystem.Spacing.page)
        .medicationCard()
    }
}

// MARK: - Drug Database Header Illustration

struct DrugDatabaseHeaderIllustration: View {
    var body: some View {
        ZStack {
            // Background gradient
            Circle()
                .fill(
                    RadialGradient(
                        colors: [
                            MedicationDesignSystem.Colors.brand5,
                            Color.white
                        ],
                        center: .center,
                        startRadius: 0,
                        endRadius: 100
                    )
                )
                .frame(width: 200, height: 200)
            
            // Pills arrangement
            HStack(spacing: -15) {
                ForEach(0..<5, id: \.self) { index in
                    CapsuleShape()
                        .fill(
                            LinearGradient(
                                colors: pillColors(for: index),
                                startPoint: .top,
                                endPoint: .bottom
                            )
                        )
                        .frame(width: 35, height: 70)
                        .rotationEffect(.degrees(Double(index) * 12 - 24))
                        .offset(y: CGFloat(index % 2) * 10 - 5)
                        .shadow(color: .black.opacity(0.1), radius: 4, y: 2)
                }
            }
        }
    }
    
    private func pillColors(for index: Int) -> [Color] {
        let colorPairs: [[Color]] = [
            [Color(hex: "67E8F9"), Color(hex: "06B6D4")], // Cyan
            [Color(hex: "F0FDFA"), Color(hex: "99F6E4")], // Light Teal
            [Color(hex: "E5E7EB"), Color(hex: "9CA3AF")], // Gray
            [Color(hex: "FDE68A"), Color(hex: "F59E0B")], // Amber
            [Color(hex: "FCA5A5"), Color(hex: "EF4444")]  // Red
        ]
        return colorPairs[index % colorPairs.count]
    }
}

struct CapsuleShape: Shape {
    func path(in rect: CGRect) -> Path {
        return Path(roundedRect: rect, cornerRadius: rect.width / 2)
    }
}

// MARK: - Drug Detail View

struct DrugDetailView: View {
    @Environment(\.dismiss) private var dismiss
    let drug: DrugDatabaseItem
    @State private var showAddMedication = false
    
    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: MedicationDesignSystem.Spacing.section) {
                    // Header
                    headerSection
                    
                    // Quick Info
                    quickInfoSection
                    
                    // Description
                    descriptionSection
                    
                    // Common Dosages
                    dosagesSection
                    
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
                    Text("Drug Details")
                        .font(MedicationDesignSystem.Typography.textMdSemiBold)
                        .foregroundColor(MedicationDesignSystem.Colors.textPrimary)
                }
            }
            .sheet(isPresented: $showAddMedication) {
                NavigationStack {
                    AddMedicationFormView(prefilledDrug: drug)
                }
            }
        }
    }
    
    // MARK: - Header Section
    
    private var headerSection: some View {
        VStack(spacing: MedicationDesignSystem.Spacing.xl) {
            PillShapeView(shape: drug.shape, size: 80, color: .teal)
            
            VStack(spacing: MedicationDesignSystem.Spacing.md) {
                Text(drug.name)
                    .font(MedicationDesignSystem.Typography.headingXsBold)
                    .foregroundColor(MedicationDesignSystem.Colors.textPrimary)
                
                if !drug.genericName.isEmpty {
                    Text("Also known as \(drug.genericName)")
                        .font(MedicationDesignSystem.Typography.textMdRegular)
                        .foregroundColor(MedicationDesignSystem.Colors.textSecondary)
                }
            }
        }
    }
    
    // MARK: - Quick Info Section
    
    private var quickInfoSection: some View {
        HStack(spacing: MedicationDesignSystem.Spacing.xl) {
            InfoCard(title: "Brand", value: drug.brandName.isEmpty ? "Generic" : drug.brandName)
            InfoCard(title: "Category", value: drug.category.isEmpty ? "General" : drug.category)
            InfoCard(title: "Form", value: drug.shape.displayName)
        }
    }
    
    // MARK: - Description Section
    
    private var descriptionSection: some View {
        VStack(alignment: .leading, spacing: MedicationDesignSystem.Spacing.lg) {
            Text("Description")
                .font(MedicationDesignSystem.Typography.textMdBold)
                .foregroundColor(MedicationDesignSystem.Colors.textPrimary)
            
            Text(drug.description.isEmpty ? "No description available." : drug.description)
                .font(MedicationDesignSystem.Typography.paragraphMd)
                .foregroundColor(MedicationDesignSystem.Colors.textSecondary)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(MedicationDesignSystem.Spacing.xl)
        .medicationCard()
    }
    
    // MARK: - Dosages Section
    
    private var dosagesSection: some View {
        VStack(alignment: .leading, spacing: MedicationDesignSystem.Spacing.lg) {
            Text("Common Dosages")
                .font(MedicationDesignSystem.Typography.textMdBold)
                .foregroundColor(MedicationDesignSystem.Colors.textPrimary)
            
            if drug.commonDosages.isEmpty {
                Text("Consult your healthcare provider for dosage information.")
                    .font(MedicationDesignSystem.Typography.textSmRegular)
                    .foregroundColor(MedicationDesignSystem.Colors.textSecondary)
            } else {
                ScrollView(.horizontal, showsIndicators: false) {
                    HStack(spacing: MedicationDesignSystem.Spacing.md) {
                        ForEach(drug.commonDosages, id: \.self) { dosage in
                            Text(dosage)
                                .font(MedicationDesignSystem.Typography.textSmMedium)
                                .foregroundColor(MedicationDesignSystem.Colors.brand50)
                                .padding(.horizontal, 12)
                                .padding(.vertical, 6)
                                .background(MedicationDesignSystem.Colors.brand5)
                                .clipShape(RoundedRectangle(cornerRadius: 8))
                                .overlay(
                                    RoundedRectangle(cornerRadius: 8)
                                        .stroke(MedicationDesignSystem.Colors.brand20, lineWidth: 1)
                                )
                        }
                    }
                }
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(MedicationDesignSystem.Spacing.xl)
        .medicationCard()
    }
    
    // MARK: - Add Button
    
    private var addButton: some View {
        Button(action: { showAddMedication = true }) {
            HStack(spacing: MedicationDesignSystem.Spacing.md) {
                Image(systemName: MedicationDesignSystem.Icons.add)
                    .font(.system(size: 16, weight: .semibold))
                
                Text("Add to My Medications")
                    .font(MedicationDesignSystem.Typography.textMdSemiBold)
            }
            .foregroundColor(.white)
            .frame(maxWidth: .infinity)
            .padding(.vertical, 14)
            .background(MedicationDesignSystem.Colors.brand50)
            .clipShape(RoundedRectangle(cornerRadius: MedicationDesignSystem.CornerRadius.xLarge))
        }
    }
}

// MARK: - Info Card

struct InfoCard: View {
    let title: String
    let value: String
    
    var body: some View {
        VStack(spacing: MedicationDesignSystem.Spacing.sm) {
            Text(title)
                .font(MedicationDesignSystem.Typography.textXsRegular)
                .foregroundColor(MedicationDesignSystem.Colors.textSecondary)
            
            Text(value)
                .font(MedicationDesignSystem.Typography.textSmSemiBold)
                .foregroundColor(MedicationDesignSystem.Colors.textPrimary)
                .lineLimit(1)
        }
        .frame(maxWidth: .infinity)
        .padding(MedicationDesignSystem.Spacing.lg)
        .background(MedicationDesignSystem.Colors.gray5)
        .clipShape(RoundedRectangle(cornerRadius: MedicationDesignSystem.CornerRadius.medium))
        .overlay(
            RoundedRectangle(cornerRadius: MedicationDesignSystem.CornerRadius.medium)
                .stroke(MedicationDesignSystem.Colors.gray20, lineWidth: 1)
        )
    }
}

// MARK: - Preview

#Preview {
    DrugDatabaseView()
}
