//
//  MealTypePillSelector.swift
//  diabete- care
//
//  Horizontal Pill Selector for Meal Type
//  One-tap selection with smart time-based suggestions
//
//  Features:
//  - Horizontal scrollable pills
//  - Smart auto-selection based on time of day
//  - Haptic feedback on selection
//  - Glassmorphism styling
//

import SwiftUI

// MARK: - Simple Meal Type Enum for Pills

enum SimpleMealType: String, CaseIterable, Identifiable {
    case fasting = "Fasting"
    case preBreakfast = "Pre-Breakfast"
    case postBreakfast = "Post-Breakfast"
    case preLunch = "Pre-Lunch"
    case postLunch = "Post-Lunch"
    case preDinner = "Pre-Dinner"
    case postDinner = "Post-Dinner"
    case bedtime = "Bedtime"
    case random = "Random"
    
    var id: String { rawValue }
    
    var shortLabel: String {
        switch self {
        case .fasting: return "Fasting"
        case .preBreakfast: return "Pre-B"
        case .postBreakfast: return "Post-B"
        case .preLunch: return "Pre-L"
        case .postLunch: return "Post-L"
        case .preDinner: return "Pre-D"
        case .postDinner: return "Post-D"
        case .bedtime: return "Bedtime"
        case .random: return "Random"
        }
    }
    
    var icon: String {
        switch self {
        case .fasting: return "moon.zzz.fill"
        case .preBreakfast: return "sunrise.fill"
        case .postBreakfast: return "cup.and.saucer.fill"
        case .preLunch: return "sun.max.fill"
        case .postLunch: return "fork.knife"
        case .preDinner: return "sunset.fill"
        case .postDinner: return "moon.fill"
        case .bedtime: return "bed.double.fill"
        case .random: return "clock.fill"
        }
    }
    
    var color: Color {
        switch self {
        case .fasting: return DesignSystem.Colors.blue
        case .preBreakfast: return DesignSystem.Colors.warning
        case .postBreakfast: return DesignSystem.Colors.glucoseHigh
        case .preLunch: return DesignSystem.Colors.glucoseInRange
        case .postLunch: return DesignSystem.Colors.teal
        case .preDinner: return DesignSystem.Colors.purple
        case .postDinner: return DesignSystem.Colors.glucoseLow
        case .bedtime: return DesignSystem.Colors.indigo
        case .random: return DesignSystem.Colors.textTertiary
        }
    }
    
    // Smart suggestion based on current time
    static func suggestedType(for date: Date = Date()) -> SimpleMealType {
        let hour = Calendar.current.component(.hour, from: date)
        
        switch hour {
        case 5..<7: return .fasting
        case 7..<8: return .preBreakfast
        case 8..<10: return .postBreakfast
        case 10..<12: return .preLunch
        case 12..<14: return .postLunch
        case 14..<17: return .random
        case 17..<19: return .preDinner
        case 19..<21: return .postDinner
        case 21..<24, 0..<5: return .bedtime
        default: return .random
        }
    }
    
    // Convert to MealContext for compatibility
    func toMealContext() -> MealContext {
        switch self {
        case .fasting: return .fasting
        case .preBreakfast: return .preBreakfast
        case .postBreakfast: return .postBreakfast
        case .preLunch: return .preLunch
        case .postLunch: return .postLunch
        case .preDinner: return .preDinner
        case .postDinner: return .postDinner
        case .bedtime: return .bedtime
        case .random: return .fasting // Default fallback
        }
    }
}

// MARK: - Meal Type Pill Selector View

struct MealTypePillSelector: View {
    @Binding var selectedType: SimpleMealType
    
    @State private var suggestedType: SimpleMealType = .fasting
    
    @Environment(\.colorScheme) var colorScheme
    
    // Primary meal types to show (most common)
    private let primaryTypes: [SimpleMealType] = [
        .fasting, .postBreakfast, .postLunch, .postDinner, .bedtime
    ]
    
    // All types for expanded view
    private let allTypes = SimpleMealType.allCases
    
    @State private var showAllTypes = false
    
    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            // Header with suggestion
            HStack {
                Text("Measurement Type")
                    .font(.system(size: 14, weight: .semibold))
                    .foregroundColor(colorScheme == .dark ? .white.opacity(0.6) : DesignSystem.Colors.gray60)
                
                Spacer()
                
                if suggestedType == selectedType {
                    HStack(spacing: 4) {
                        Image(systemName: "sparkles")
                            .font(.system(size: 10))
                        Text("Suggested")
                            .font(.system(size: 11, weight: .medium))
                    }
                    .foregroundColor(DesignSystem.Colors.teal)
                }
            }
            
            // Pills row
            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: 10) {
                    ForEach(showAllTypes ? allTypes : primaryTypes) { type in
                        MealTypePill(
                            type: type,
                            isSelected: selectedType == type,
                            isSuggested: suggestedType == type
                        ) {
                            selectType(type)
                        }
                    }
                    
                    // More button
                    if !showAllTypes {
                        Button(action: {
                            withAnimation(.spring(response: 0.3)) {
                                showAllTypes = true
                            }
                            triggerHaptic(.light)
                        }) {
                            HStack(spacing: 4) {
                                Text("More")
                                    .font(.system(size: 13, weight: .medium))
                                Image(systemName: "chevron.right")
                                    .font(.system(size: 10, weight: .semibold))
                            }
                            .foregroundColor(colorScheme == .dark ? .white.opacity(0.5) : DesignSystem.Colors.gray60)
                            .padding(.horizontal, 12)
                            .padding(.vertical, 10)
                            .background(
                                Capsule()
                                    .fill(colorScheme == .dark ? Color.white.opacity(0.08) : Color.black.opacity(0.05))
                            )
                        }
                    }
                }
                .padding(.horizontal, 4)
            }
        }
        .onAppear {
            suggestedType = SimpleMealType.suggestedType()
            if selectedType == .fasting {
                selectedType = suggestedType
            }
        }
    }
    
    private func selectType(_ type: SimpleMealType) {
        withAnimation(.spring(response: 0.3, dampingFraction: 0.7)) {
            selectedType = type
        }
        triggerHaptic(.medium)
    }
    
    private func triggerHaptic(_ style: UIImpactFeedbackGenerator.FeedbackStyle) {
        let generator = UIImpactFeedbackGenerator(style: style)
        generator.impactOccurred()
    }
}

// MARK: - Individual Meal Type Pill

struct MealTypePill: View {
    let type: SimpleMealType
    let isSelected: Bool
    let isSuggested: Bool
    let action: () -> Void
    
    @Environment(\.colorScheme) var colorScheme
    
    var body: some View {
        Button(action: action) {
            HStack(spacing: 6) {
                Image(systemName: type.icon)
                    .font(.system(size: 12, weight: .medium))
                
                Text(type.shortLabel)
                    .font(.system(size: 13, weight: isSelected ? .semibold : .medium))
            }
            .foregroundColor(
                isSelected
                    ? .white
                    : (colorScheme == .dark ? .white.opacity(0.8) : DesignSystem.Colors.gray80)
            )
            .padding(.horizontal, 14)
            .padding(.vertical, 10)
            .background(
                ZStack {
                    if isSelected {
                        Capsule()
                            .fill(type.color)
                            .shadow(color: type.color.opacity(0.4), radius: 8, x: 0, y: 4)
                    } else {
                        Capsule()
                            .fill(colorScheme == .dark ? Color.white.opacity(0.08) : Color.white)
                            .overlay(
                                Capsule()
                                    .stroke(
                                        isSuggested
                                            ? type.color.opacity(0.5)
                                            : (colorScheme == .dark ? Color.white.opacity(0.1) : Color.black.opacity(0.08)),
                                        lineWidth: isSuggested ? 2 : 1
                                    )
                            )
                    }
                }
            )
        }
        .buttonStyle(ScaleButtonStyle())
    }
}

// MARK: - Scale Button Style

struct ScaleButtonStyle: ButtonStyle {
    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .scaleEffect(configuration.isPressed ? 0.95 : 1.0)
            .animation(.spring(response: 0.2, dampingFraction: 0.7), value: configuration.isPressed)
    }
}

// MARK: - Preview

#Preview("Meal Type Pills") {
    ZStack {
        DesignSystem.Colors.background
            .ignoresSafeArea()
        
        MealTypePillSelector(selectedType: .constant(.postBreakfast))
            .padding()
    }
}

#Preview("Dark Mode") {
    ZStack {
        DesignSystem.Colors.background
            .ignoresSafeArea()
        
        MealTypePillSelector(selectedType: .constant(.fasting))
            .padding()
    }
    .preferredColorScheme(.dark)
}

