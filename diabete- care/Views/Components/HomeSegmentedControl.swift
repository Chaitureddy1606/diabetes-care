//
//  HomeSegmentedControl.swift
//  diabete- care
//
//  Premium segmented control for home screen navigation
//  Style: Apple Fitness - Separate pill buttons for each tab
//

import SwiftUI

// MARK: - Home Tab Enum

enum HomeTab: String, CaseIterable {
    case all = "All"
    case glucose = "Glucose"
    case food = "Food"
    case meds = "Meds"
    case wellness = "Wellness"
}

// MARK: - Home Segmented Control (Apple Fitness Style)

struct HomeSegmentedControl: View {
    @Binding var selectedTab: HomeTab
    @Environment(\.colorScheme) var colorScheme
    
    var body: some View {
        HStack(spacing: 10) {
            ForEach(HomeTab.allCases, id: \.self) { tab in
                TabPillButton(
                    title: tab.rawValue,
                    isSelected: selectedTab == tab,
                    colorScheme: colorScheme
                ) {
                    withAnimation(.spring(response: 0.35, dampingFraction: 0.75)) {
                        selectedTab = tab
                    }
                }
            }
        }
    }
}

// MARK: - Individual Tab Pill Button (All White Style)

struct TabPillButton: View {
    let title: String
    let isSelected: Bool
    let colorScheme: ColorScheme
    let action: () -> Void
    
    var body: some View {
        Button(action: action) {
            Text(title)
                .font(.system(size: 15, weight: isSelected ? .bold : .medium))
                .foregroundColor(textColor)
                .padding(.horizontal, 18)
                .padding(.vertical, 11)
                .background(
                    Capsule()
                        .fill(backgroundColor)
                        .shadow(color: shadowColor, radius: isSelected ? 6 : 3, x: 0, y: isSelected ? 3 : 1)
                )
                .scaleEffect(isSelected ? 1.02 : 1.0)
        }
        .buttonStyle(.plain)
    }
    
    // MARK: - Colors (All White with Selected Indicator)
    
    private var textColor: Color {
        if isSelected {
            // Selected: Dark/Black text (bold)
            return colorScheme == .dark ? .white : Color(red: 0.1, green: 0.1, blue: 0.1)
        } else {
            // Unselected: Gray text (medium weight)
            return colorScheme == .dark ? Color.white.opacity(0.7) : Color(red: 0.45, green: 0.45, blue: 0.48)
        }
    }
    
    private var backgroundColor: Color {
        if isSelected {
            // Selected: Solid white with more presence
            return colorScheme == .dark ? Color(red: 0.22, green: 0.22, blue: 0.24) : .white
        } else {
            // Unselected: Slightly off-white/light gray
            return colorScheme == .dark ? Color(red: 0.15, green: 0.15, blue: 0.17) : Color(red: 0.96, green: 0.96, blue: 0.97)
        }
    }
    
    private var shadowColor: Color {
        if isSelected {
            return Color.black.opacity(0.12)
        } else {
            return Color.black.opacity(0.05)
        }
    }
}

// MARK: - Preview

#Preview {
    VStack(spacing: 30) {
        // Light mode preview
        HomeSegmentedControlPreview()
            .environment(\.colorScheme, .light)
        
        // Dark mode preview
        HomeSegmentedControlPreview()
            .environment(\.colorScheme, .dark)
            .background(Color.black)
    }
    .padding()
}

struct HomeSegmentedControlPreview: View {
    @State private var selectedTab: HomeTab = .glucose
    
    var body: some View {
        HomeSegmentedControl(selectedTab: $selectedTab)
    }
}
