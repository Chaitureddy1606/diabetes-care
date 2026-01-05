//
//  MealContextSelector.swift
//  diabete- care
//
//  Clean Meal Context Selector - Matching Native iOS Style
//  Simplified meal types with horizontal scroll
//

import SwiftUI

// MARK: - Simple Meal Type (Cleaned Up)

enum CleanMealType: String, CaseIterable, Identifiable {
    case fasting = "Fasting"
    case preMeal = "Pre-meal"
    case postMeal = "Post-meal"
    case bedtime = "Bedtime"
    
    var id: String { rawValue }
    
    var icon: String {
        switch self {
        case .fasting: return "moon.fill"
        case .preMeal: return "fork.knife"
        case .postMeal: return "fork.knife"
        case .bedtime: return "bed.double.fill"
        }
    }
    
    // Convert to MealContext for compatibility
    func toMealContext() -> MealContext {
        switch self {
        case .fasting: return .fasting
        case .preMeal: return .preLunch
        case .postMeal: return .postLunch
        case .bedtime: return .bedtime
        }
    }
    
    // Smart suggestion based on time
    static func suggestedType(for date: Date = Date()) -> CleanMealType {
        let hour = Calendar.current.component(.hour, from: date)
        
        switch hour {
        case 5..<8: return .fasting
        case 8..<11: return .postMeal
        case 11..<13: return .preMeal
        case 13..<17: return .postMeal
        case 17..<19: return .preMeal
        case 19..<22: return .postMeal
        default: return .bedtime
        }
    }
}

// MARK: - Meal Context Selector View

struct MealContextSelector: View {
    @Binding var selectedType: CleanMealType
    
    @Environment(\.colorScheme) var colorScheme
    
    private let accentColor = DesignSystem.Colors.blue
    
    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            // Header
            Text("Meal Context")
                .font(DesignSystem.Typography.subheadline)
                .foregroundColor(DesignSystem.Colors.textSecondary)
            
            // Pills row
            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: 10) {
                    ForEach(CleanMealType.allCases) { type in
                        MealContextPill(
                            type: type,
                            isSelected: selectedType == type
                        ) {
                            withAnimation(.spring(response: 0.3, dampingFraction: 0.7)) {
                                selectedType = type
                            }
                            triggerHaptic()
                        }
                    }
                }
            }
        }
    }
    
    private func triggerHaptic() {
        let generator = UIImpactFeedbackGenerator(style: .light)
        generator.impactOccurred()
    }
}

// MARK: - Meal Context Pill

struct MealContextPill: View {
    let type: CleanMealType
    let isSelected: Bool
    let action: () -> Void
    
    @Environment(\.colorScheme) var colorScheme
    
    private let selectedColor = DesignSystem.Colors.blue
    
    var body: some View {
        Button(action: action) {
            HStack(spacing: 6) {
                Image(systemName: type.icon)
                    .font(.system(size: 14, weight: .medium))
                
                Text(type.rawValue)
                    .font(.system(size: 15, weight: .medium))
            }
            .foregroundColor(
                isSelected
                    ? .white
                    : DesignSystem.Colors.textPrimary
            )
            .padding(.horizontal, 16)
            .padding(.vertical, 10)
            .background(
                Capsule()
                    .fill(
                        isSelected
                            ? selectedColor
                            : DesignSystem.Colors.cardInner
                    )
            )
        }
        .buttonStyle(PlainButtonStyle())
    }
}

// MARK: - Preview

#Preview("Meal Context Selector") {
    VStack(spacing: 40) {
        MealContextSelector(selectedType: .constant(.fasting))
        MealContextSelector(selectedType: .constant(.postMeal))
    }
    .padding()
    .background(DesignSystem.Colors.appBackground)
}

#Preview("Dark Mode") {
    MealContextSelector(selectedType: .constant(.preMeal))
        .padding()
        .background(DesignSystem.Colors.appBackground)
        .preferredColorScheme(.dark)
}

