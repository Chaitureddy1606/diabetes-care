//
//  DrugInteractionCheckerView.swift
//  diabete- care
//
//  Drug Interaction Checker with AI Analysis
//

import SwiftUI
import SwiftData

struct DrugInteractionCheckerView: View {
    @Environment(\.dismiss) private var dismiss
    @Environment(\.modelContext) private var modelContext
    @Query private var medications: [Medication]
    
    @State private var selectedDrugs: [String] = []
    @State private var searchText = ""
    @State private var showResults = false
    @State private var isAnalyzing = false
    @State private var interactions: [DrugInteraction] = []
    
    var body: some View {
        VStack(spacing: 0) {
            // Top Navigation
            MedicationTopNav(
                title: "Interaction Checker",
                showBackButton: true,
                showRightIcon: true,
                rightIcon: "questionmark",
                onBack: { dismiss() }
            )
            
            if showResults {
                resultsView
            } else {
                selectionView
            }
        }
        .background(MedicationDesignSystem.Colors.screenBackground)
        .navigationBarHidden(true)
    }
    
    // MARK: - Selection View
    
    private var selectionView: some View {
        ScrollView {
            VStack(spacing: MedicationDesignSystem.Spacing.section) {
                // Header
                headerSection
                
                // Selected Drugs
                if !selectedDrugs.isEmpty {
                    selectedDrugsSection
                }
                
                // Search & Add
                searchSection
                
                // My Medications
                myMedicationsSection
                
                // Check Button
                if selectedDrugs.count >= 2 {
                    checkButton
                }
            }
            .padding(.horizontal, MedicationDesignSystem.Spacing.xl)
            .padding(.vertical, MedicationDesignSystem.Spacing.xxl)
        }
    }
    
    // MARK: - Header Section
    
    private var headerSection: some View {
        VStack(spacing: MedicationDesignSystem.Spacing.xl) {
            // Illustration
            InteractionHeaderIllustration()
                .frame(height: 160)
            
            VStack(spacing: MedicationDesignSystem.Spacing.md) {
                Text("Check Drug Interactions")
                    .font(MedicationDesignSystem.Typography.headingSmBold)
                    .foregroundColor(MedicationDesignSystem.Colors.textPrimary)
                
                Text("Add two or more medications to check for potential interactions. Our AI-powered system will analyze and provide recommendations.")
                    .font(MedicationDesignSystem.Typography.paragraphMd)
                    .foregroundColor(MedicationDesignSystem.Colors.textSecondary)
                    .multilineTextAlignment(.center)
            }
        }
    }
    
    // MARK: - Selected Drugs Section
    
    private var selectedDrugsSection: some View {
        VStack(alignment: .leading, spacing: MedicationDesignSystem.Spacing.lg) {
            HStack {
                Text("Selected Medications")
                    .font(MedicationDesignSystem.Typography.textMdBold)
                    .foregroundColor(MedicationDesignSystem.Colors.textPrimary)
                
                Spacer()
                
                Text("\(selectedDrugs.count) selected")
                    .font(MedicationDesignSystem.Typography.textSmRegular)
                    .foregroundColor(MedicationDesignSystem.Colors.textSecondary)
            }
            
            FlowLayout(spacing: MedicationDesignSystem.Spacing.md) {
                ForEach(selectedDrugs, id: \.self) { drug in
                    SelectedDrugChip(name: drug) {
                        withAnimation(.spring(response: 0.3, dampingFraction: 0.7)) {
                            selectedDrugs.removeAll { $0 == drug }
                        }
                    }
                }
            }
        }
        .padding(MedicationDesignSystem.Spacing.xl)
        .bevelCard()
    }
    
    // MARK: - Search Section
    
    private var searchSection: some View {
        VStack(alignment: .leading, spacing: MedicationDesignSystem.Spacing.lg) {
            Text("Add Medication")
                .font(MedicationDesignSystem.Typography.textMdBold)
                .foregroundColor(MedicationDesignSystem.Colors.textPrimary)
            
            MedicationSearchInput(
                text: $searchText,
                placeholder: "Search for a medication..."
            )
            
            if !searchText.isEmpty {
                let searchResults = DrugDatabaseItem.search(searchText)
                
                VStack(spacing: MedicationDesignSystem.Spacing.md) {
                    ForEach(searchResults.prefix(5)) { drug in
                        Button(action: {
                            if !selectedDrugs.contains(drug.name) {
                                withAnimation(.spring(response: 0.3, dampingFraction: 0.7)) {
                                    selectedDrugs.append(drug.name)
                                    searchText = ""
                                }
                            }
                        }) {
                            HStack {
                                PillShapeView(shape: drug.shape, size: 32)
                                
                                Text(drug.name)
                                    .font(MedicationDesignSystem.Typography.textSmMedium)
                                    .foregroundColor(MedicationDesignSystem.Colors.textPrimary)
                                
                                Spacer()
                                
                                if selectedDrugs.contains(drug.name) {
                                    Image(systemName: "checkmark.circle.fill")
                                        .foregroundColor(MedicationDesignSystem.Colors.brand50)
                                } else {
                                    Image(systemName: "plus.circle")
                                        .foregroundColor(MedicationDesignSystem.Colors.gray60)
                                }
                            }
                            .padding(MedicationDesignSystem.Spacing.md)
                            .background(MedicationDesignSystem.Colors.gray5)
                            .clipShape(RoundedRectangle(cornerRadius: MedicationDesignSystem.CornerRadius.medium))
                        }
                        .buttonStyle(.plain)
                    }
                }
            }
        }
        .padding(MedicationDesignSystem.Spacing.xl)
        .bevelCard()
    }
    
    // MARK: - My Medications Section
    
    private var myMedicationsSection: some View {
        VStack(alignment: .leading, spacing: MedicationDesignSystem.Spacing.lg) {
            Text("From My Medications")
                .font(MedicationDesignSystem.Typography.textMdBold)
                .foregroundColor(MedicationDesignSystem.Colors.textPrimary)
            
            if medications.isEmpty {
                Text("No medications added yet")
                    .font(MedicationDesignSystem.Typography.textSmRegular)
                    .foregroundColor(MedicationDesignSystem.Colors.textSecondary)
                    .frame(maxWidth: .infinity)
                    .padding(MedicationDesignSystem.Spacing.xl)
            } else {
                VStack(spacing: MedicationDesignSystem.Spacing.md) {
                    ForEach(medications) { medication in
                        Button(action: {
                            if !selectedDrugs.contains(medication.name) {
                                withAnimation(.spring(response: 0.3, dampingFraction: 0.7)) {
                                    selectedDrugs.append(medication.name)
                                }
                            }
                        }) {
                            HStack {
                                PillShapeView(shape: medication.shape, size: 40, color: medication.color)
                                
                                VStack(alignment: .leading, spacing: MedicationDesignSystem.Spacing.xs) {
                                    Text(medication.displayName)
                                        .font(MedicationDesignSystem.Typography.textSmSemiBold)
                                        .foregroundColor(MedicationDesignSystem.Colors.textPrimary)
                                    
                                    Text(medication.dosage)
                                        .font(MedicationDesignSystem.Typography.textXsRegular)
                                        .foregroundColor(MedicationDesignSystem.Colors.textSecondary)
                                }
                                
                                Spacer()
                                
                                if selectedDrugs.contains(medication.name) {
                                    Image(systemName: "checkmark.circle.fill")
                                        .foregroundColor(MedicationDesignSystem.Colors.brand50)
                                } else {
                                    Image(systemName: "plus.circle")
                                        .foregroundColor(MedicationDesignSystem.Colors.gray60)
                                }
                            }
                            .padding(MedicationDesignSystem.Spacing.md)
                            .background(MedicationDesignSystem.Colors.gray5)
                            .clipShape(RoundedRectangle(cornerRadius: MedicationDesignSystem.CornerRadius.medium))
                        }
                        .buttonStyle(.plain)
                    }
                }
            }
        }
        .padding(MedicationDesignSystem.Spacing.xl)
        .bevelCard()
    }
    
    // MARK: - Check Button
    
    private var checkButton: some View {
        Button(action: {
            checkInteractions()
        }) {
            HStack(spacing: MedicationDesignSystem.Spacing.md) {
                if isAnalyzing {
                    ProgressView()
                        .progressViewStyle(CircularProgressViewStyle(tint: .white))
                } else {
                    Image(systemName: MedicationDesignSystem.Icons.interaction)
                        .font(.system(size: 16, weight: .semibold))
                }
                
                Text(isAnalyzing ? "Analyzing..." : "Check for Interactions")
                    .font(MedicationDesignSystem.Typography.textMdSemiBold)
            }
            .foregroundColor(.white)
            .frame(maxWidth: .infinity)
            .padding(.vertical, 14)
            .background(MedicationDesignSystem.Colors.brand50)
            .clipShape(RoundedRectangle(cornerRadius: MedicationDesignSystem.CornerRadius.xLarge))
        }
        .disabled(isAnalyzing)
    }
    
    // MARK: - Results View
    
    private var resultsView: some View {
        ScrollView {
            VStack(spacing: MedicationDesignSystem.Spacing.section) {
                // Summary
                resultsSummary
                
                // Interactions List
                if !interactions.isEmpty {
                    interactionsList
                }
                
                // Recommendations
                recommendationsSection
                
                // Check Again Button
                Button(action: {
                    withAnimation {
                        showResults = false
                        selectedDrugs = []
                        interactions = []
                    }
                }) {
                    Text("Check Different Medications")
                        .font(MedicationDesignSystem.Typography.textMdSemiBold)
                        .foregroundColor(MedicationDesignSystem.Colors.brand50)
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 14)
                        .background(MedicationDesignSystem.Colors.brand5)
                        .clipShape(RoundedRectangle(cornerRadius: MedicationDesignSystem.CornerRadius.xLarge))
                        .overlay(
                            RoundedRectangle(cornerRadius: MedicationDesignSystem.CornerRadius.xLarge)
                                .stroke(MedicationDesignSystem.Colors.brand20, lineWidth: 1)
                        )
                }
            }
            .padding(.horizontal, MedicationDesignSystem.Spacing.xl)
            .padding(.vertical, MedicationDesignSystem.Spacing.xxl)
        }
    }
    
    // MARK: - Results Summary
    
    private var resultsSummary: some View {
        VStack(spacing: MedicationDesignSystem.Spacing.xl) {
            // Status Icon
            ZStack {
                Circle()
                    .fill(interactions.isEmpty ? MedicationDesignSystem.Colors.success.opacity(0.1) : MedicationDesignSystem.Colors.warning.opacity(0.1))
                    .frame(width: 80, height: 80)
                
                Image(systemName: interactions.isEmpty ? "checkmark.circle.fill" : "exclamationmark.triangle.fill")
                    .font(.system(size: 40, weight: .medium))
                    .foregroundColor(interactions.isEmpty ? MedicationDesignSystem.Colors.success : MedicationDesignSystem.Colors.warning)
            }
            
            VStack(spacing: MedicationDesignSystem.Spacing.md) {
                Text(interactions.isEmpty ? "No Interactions Found" : "\(interactions.count) Interaction\(interactions.count > 1 ? "s" : "") Found")
                    .font(MedicationDesignSystem.Typography.headingXsBold)
                    .foregroundColor(MedicationDesignSystem.Colors.textPrimary)
                
                Text(interactions.isEmpty
                     ? "Great news! The medications you selected don't have any known interactions."
                     : "We found potential interactions between your medications. Please review the details below.")
                    .font(MedicationDesignSystem.Typography.paragraphMd)
                    .foregroundColor(MedicationDesignSystem.Colors.textSecondary)
                    .multilineTextAlignment(.center)
            }
            
            // Checked Medications
            HStack(spacing: MedicationDesignSystem.Spacing.md) {
                ForEach(selectedDrugs, id: \.self) { drug in
                    Text(drug)
                        .font(MedicationDesignSystem.Typography.textXsMedium)
                        .foregroundColor(MedicationDesignSystem.Colors.textSecondary)
                        .padding(.horizontal, 8)
                        .padding(.vertical, 4)
                        .background(MedicationDesignSystem.Colors.gray10)
                        .clipShape(RoundedRectangle(cornerRadius: 6))
                }
            }
        }
        .padding(MedicationDesignSystem.Spacing.xl)
        .bevelCard()
    }
    
    // MARK: - Interactions List
    
    private var interactionsList: some View {
        VStack(alignment: .leading, spacing: MedicationDesignSystem.Spacing.lg) {
            Text("Interaction Details")
                .font(MedicationDesignSystem.Typography.textMdBold)
                .foregroundColor(MedicationDesignSystem.Colors.textPrimary)
            
            VStack(spacing: MedicationDesignSystem.Spacing.xl) {
                ForEach(interactions) { interaction in
                    InteractionCard(interaction: interaction)
                }
            }
        }
    }
    
    // MARK: - Recommendations Section
    
    private var recommendationsSection: some View {
        VStack(alignment: .leading, spacing: MedicationDesignSystem.Spacing.lg) {
            Text("Recommendations")
                .font(MedicationDesignSystem.Typography.textMdBold)
                .foregroundColor(MedicationDesignSystem.Colors.textPrimary)
            
            VStack(alignment: .leading, spacing: MedicationDesignSystem.Spacing.md) {
                RecommendationRow(
                    icon: "person.fill",
                    text: "Consult with your healthcare provider before making any changes to your medication regimen."
                )
                
                RecommendationRow(
                    icon: "clock.fill",
                    text: "Consider spacing out medications if recommended by your doctor."
                )
                
                RecommendationRow(
                    icon: "doc.text.fill",
                    text: "Keep a record of any side effects you experience."
                )
            }
            .padding(MedicationDesignSystem.Spacing.xl)
            .bevelCard()
        }
    }
    
    // MARK: - Actions
    
    private func checkInteractions() {
        isAnalyzing = true
        
        // Simulate API call delay
        DispatchQueue.main.asyncAfter(deadline: .now() + 2) {
            // Filter sample interactions based on selected drugs
            interactions = DrugInteraction.sampleInteractions.filter { interaction in
                selectedDrugs.contains { drug in
                    drug.lowercased().contains(interaction.drug1.lowercased()) ||
                    drug.lowercased().contains(interaction.drug2.lowercased())
                }
            }
            
            isAnalyzing = false
            withAnimation {
                showResults = true
            }
        }
    }
}

// MARK: - Interaction Header Illustration

struct InteractionHeaderIllustration: View {
    var body: some View {
        ZStack {
            // Background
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
            
            // Two bottles with arrows
            HStack(spacing: 30) {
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
                
                // Interaction arrows
                Image(systemName: "arrow.triangle.2.circlepath")
                    .font(.system(size: 24, weight: .medium))
                    .foregroundColor(MedicationDesignSystem.Colors.brand50)
                
                // Right bottle
                VStack(spacing: 0) {
                    RoundedRectangle(cornerRadius: 4)
                        .fill(MedicationDesignSystem.Colors.warning)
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

// MARK: - Selected Drug Chip

struct SelectedDrugChip: View {
    let name: String
    let onRemove: () -> Void
    
    var body: some View {
        HStack(spacing: MedicationDesignSystem.Spacing.sm) {
            Text(name)
                .font(MedicationDesignSystem.Typography.textSmMedium)
                .foregroundColor(MedicationDesignSystem.Colors.brand50)
            
            Button(action: onRemove) {
                Image(systemName: "xmark")
                    .font(.system(size: 10, weight: .bold))
                    .foregroundColor(MedicationDesignSystem.Colors.brand50)
            }
        }
        .padding(.horizontal, 12)
        .padding(.vertical, 8)
        .background(MedicationDesignSystem.Colors.brand5)
        .clipShape(RoundedRectangle(cornerRadius: MedicationDesignSystem.CornerRadius.pill))
        .overlay(
            RoundedRectangle(cornerRadius: MedicationDesignSystem.CornerRadius.pill)
                .stroke(MedicationDesignSystem.Colors.brand20, lineWidth: 1)
        )
    }
}

// MARK: - Interaction Card

struct InteractionCard: View {
    let interaction: DrugInteraction
    
    var body: some View {
        VStack(alignment: .leading, spacing: MedicationDesignSystem.Spacing.lg) {
            // Header
            HStack {
                HStack(spacing: MedicationDesignSystem.Spacing.md) {
                    Text(interaction.drug1)
                        .font(MedicationDesignSystem.Typography.textSmSemiBold)
                        .foregroundColor(MedicationDesignSystem.Colors.textPrimary)
                    
                    Image(systemName: "arrow.left.arrow.right")
                        .font(.system(size: 12, weight: .medium))
                        .foregroundColor(MedicationDesignSystem.Colors.gray60)
                    
                    Text(interaction.drug2)
                        .font(MedicationDesignSystem.Typography.textSmSemiBold)
                        .foregroundColor(MedicationDesignSystem.Colors.textPrimary)
                }
                
                Spacer()
                
                SeverityBadge(severity: interaction.severity)
            }
            
            Divider()
                .background(MedicationDesignSystem.Colors.gray20)
            
            // Description
            VStack(alignment: .leading, spacing: MedicationDesignSystem.Spacing.sm) {
                Text("Description")
                    .font(MedicationDesignSystem.Typography.textXsMedium)
                    .foregroundColor(MedicationDesignSystem.Colors.textSecondary)
                
                Text(interaction.description)
                    .font(MedicationDesignSystem.Typography.textSmRegular)
                    .foregroundColor(MedicationDesignSystem.Colors.textPrimary)
            }
            
            // Recommendation
            VStack(alignment: .leading, spacing: MedicationDesignSystem.Spacing.sm) {
                Text("Recommendation")
                    .font(MedicationDesignSystem.Typography.textXsMedium)
                    .foregroundColor(MedicationDesignSystem.Colors.textSecondary)
                
                Text(interaction.recommendation)
                    .font(MedicationDesignSystem.Typography.textSmRegular)
                    .foregroundColor(MedicationDesignSystem.Colors.textPrimary)
            }
        }
        .padding(MedicationDesignSystem.Spacing.xl)
        .bevelCard()
    }
}

// MARK: - Severity Badge

struct SeverityBadge: View {
    let severity: InteractionSeverity
    
    var body: some View {
        HStack(spacing: MedicationDesignSystem.Spacing.xs) {
            Image(systemName: severity.icon)
                .font(.system(size: 10, weight: .medium))
            
            Text(severity.displayName)
                .font(MedicationDesignSystem.Typography.textXsMedium)
        }
        .foregroundColor(severity.color)
        .padding(.horizontal, 8)
        .padding(.vertical, 4)
        .background(severity.color.opacity(0.1))
        .clipShape(RoundedRectangle(cornerRadius: 6))
    }
}

// MARK: - Recommendation Row

struct RecommendationRow: View {
    let icon: String
    let text: String
    
    var body: some View {
        HStack(alignment: .top, spacing: MedicationDesignSystem.Spacing.lg) {
            Image(systemName: icon)
                .font(.system(size: 14, weight: .medium))
                .foregroundColor(MedicationDesignSystem.Colors.brand50)
                .frame(width: 20)
            
            Text(text)
                .font(MedicationDesignSystem.Typography.textSmRegular)
                .foregroundColor(MedicationDesignSystem.Colors.textSecondary)
        }
    }
}

// MARK: - Flow Layout

struct FlowLayout: Layout {
    var spacing: CGFloat = 8
    
    func sizeThatFits(proposal: ProposedViewSize, subviews: Subviews, cache: inout ()) -> CGSize {
        let result = FlowResult(in: proposal.width ?? 0, spacing: spacing, subviews: subviews)
        return CGSize(width: proposal.width ?? 0, height: result.height)
    }
    
    func placeSubviews(in bounds: CGRect, proposal: ProposedViewSize, subviews: Subviews, cache: inout ()) {
        let result = FlowResult(in: bounds.width, spacing: spacing, subviews: subviews)
        
        for (index, subview) in subviews.enumerated() {
            subview.place(at: CGPoint(x: bounds.minX + result.positions[index].x, y: bounds.minY + result.positions[index].y), proposal: .unspecified)
        }
    }
    
    struct FlowResult {
        var positions: [CGPoint] = []
        var height: CGFloat = 0
        
        init(in maxWidth: CGFloat, spacing: CGFloat, subviews: Subviews) {
            var currentX: CGFloat = 0
            var currentY: CGFloat = 0
            var lineHeight: CGFloat = 0
            
            for subview in subviews {
                let size = subview.sizeThatFits(.unspecified)
                
                if currentX + size.width > maxWidth && currentX > 0 {
                    currentX = 0
                    currentY += lineHeight + spacing
                    lineHeight = 0
                }
                
                positions.append(CGPoint(x: currentX, y: currentY))
                lineHeight = max(lineHeight, size.height)
                currentX += size.width + spacing
            }
            
            height = currentY + lineHeight
        }
    }
}

// MARK: - Preview

#Preview {
    DrugInteractionCheckerView()
        .modelContainer(for: [Medication.self], inMemory: true)
}

