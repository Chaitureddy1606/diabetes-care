//
//  SmartTimeDisplay.swift
//  diabete- care
//
//  Smart Time Display with Auto-Now
//  Shows current time with option to change
//
//  Features:
//  - Auto-defaults to "Now"
//  - Compact inline time picker
//  - Smart meal type suggestions based on time
//  - Haptic feedback
//

import SwiftUI

// MARK: - Smart Time Display View

struct SmartTimeDisplay: View {
    @Binding var selectedTime: Date
    @Binding var selectedMealType: SimpleMealType
    
    @State private var showTimePicker = false
    @State private var isNow = true
    
    @Environment(\.colorScheme) var colorScheme
    
    private let accentColor = DesignSystem.Colors.teal
    
    private var formattedTime: String {
        let formatter = DateFormatter()
        formatter.dateFormat = "h:mm a"
        return formatter.string(from: selectedTime)
    }
    
    var body: some View {
        VStack(spacing: 12) {
            // Main time display row
            HStack {
                // Clock icon
                Image(systemName: "clock.fill")
                    .font(.system(size: 16))
                    .foregroundColor(accentColor)
                
                // Time info
                VStack(alignment: .leading, spacing: 2) {
                    if isNow {
                        HStack(spacing: 6) {
                            Text("Now")
                                .font(.system(size: 16, weight: .semibold))
                                .foregroundColor(colorScheme == .dark ? .white : DesignSystem.Colors.gray80)
                            
                            Text("(\(formattedTime))")
                                .font(.system(size: 14, weight: .regular))
                                .foregroundColor(colorScheme == .dark ? .white.opacity(0.5) : DesignSystem.Colors.gray60)
                        }
                    } else {
                        Text(formattedTime)
                            .font(.system(size: 16, weight: .semibold))
                            .foregroundColor(colorScheme == .dark ? .white : DesignSystem.Colors.gray80)
                    }
                }
                
                Spacer()
                
                // Action buttons
                HStack(spacing: 12) {
                    if !isNow {
                        // Reset to Now button
                        Button(action: resetToNow) {
                            HStack(spacing: 4) {
                                Image(systemName: "arrow.counterclockwise")
                                    .font(.system(size: 12, weight: .medium))
                                Text("Now")
                                    .font(.system(size: 13, weight: .medium))
                            }
                            .foregroundColor(accentColor)
                        }
                    }
                    
                    // Change time button
                    Button(action: {
                        withAnimation(.spring(response: 0.3)) {
                            showTimePicker.toggle()
                        }
                        triggerHaptic(.light)
                    }) {
                        Text(showTimePicker ? "Done" : "Change")
                            .font(.system(size: 13, weight: .medium))
                            .foregroundColor(accentColor)
                    }
                }
            }
            .padding(.horizontal, 16)
            .padding(.vertical, 14)
            .background(
                RoundedRectangle(cornerRadius: 14)
                    .fill(colorScheme == .dark ? Color.white.opacity(0.05) : Color.white)
                    .overlay(
                        RoundedRectangle(cornerRadius: 14)
                            .stroke(
                                colorScheme == .dark ? Color.white.opacity(0.1) : Color.black.opacity(0.05),
                                lineWidth: 1
                            )
                    )
            )
            
            // Expandable time picker
            if showTimePicker {
                timePickerSection
                    .transition(.asymmetric(
                        insertion: .move(edge: .top).combined(with: .opacity),
                        removal: .move(edge: .top).combined(with: .opacity)
                    ))
            }
        }
    }
    
    // MARK: - Time Picker Section
    
    private var timePickerSection: some View {
        VStack(spacing: 16) {
            // Quick time buttons
            HStack(spacing: 10) {
                QuickTimeButton(label: "Now", isSelected: isNow) {
                    resetToNow()
                }
                
                QuickTimeButton(label: "-30m", isSelected: false) {
                    setTimeOffset(minutes: -30)
                }
                
                QuickTimeButton(label: "-1h", isSelected: false) {
                    setTimeOffset(minutes: -60)
                }
                
                QuickTimeButton(label: "-2h", isSelected: false) {
                    setTimeOffset(minutes: -120)
                }
            }
            
            // Date Picker
            DatePicker(
                "Select Time",
                selection: $selectedTime,
                displayedComponents: [.hourAndMinute]
            )
            .datePickerStyle(.wheel)
            .labelsHidden()
            .frame(height: 120)
            .onChange(of: selectedTime) { _, newValue in
                isNow = false
                updateMealTypeSuggestion(for: newValue)
            }
        }
        .padding(16)
        .background(
            RoundedRectangle(cornerRadius: 16)
                .fill(colorScheme == .dark ? Color.white.opacity(0.05) : Color.white)
                .overlay(
                    RoundedRectangle(cornerRadius: 16)
                        .stroke(
                            colorScheme == .dark ? Color.white.opacity(0.1) : Color.black.opacity(0.05),
                            lineWidth: 1
                        )
                )
        )
    }
    
    // MARK: - Helper Functions
    
    private func resetToNow() {
        withAnimation(.spring(response: 0.3)) {
            selectedTime = Date()
            isNow = true
        }
        updateMealTypeSuggestion(for: Date())
        triggerHaptic(.medium)
    }
    
    private func setTimeOffset(minutes: Int) {
        withAnimation(.spring(response: 0.3)) {
            selectedTime = Date().addingTimeInterval(TimeInterval(minutes * 60))
            isNow = false
        }
        updateMealTypeSuggestion(for: selectedTime)
        triggerHaptic(.light)
    }
    
    private func updateMealTypeSuggestion(for date: Date) {
        let suggested = SimpleMealType.suggestedType(for: date)
        withAnimation(.spring(response: 0.3)) {
            selectedMealType = suggested
        }
    }
    
    private func triggerHaptic(_ style: UIImpactFeedbackGenerator.FeedbackStyle) {
        let generator = UIImpactFeedbackGenerator(style: style)
        generator.impactOccurred()
    }
}

// MARK: - Quick Time Button

struct QuickTimeButton: View {
    let label: String
    let isSelected: Bool
    let action: () -> Void
    
    @Environment(\.colorScheme) var colorScheme
    
    private let accentColor = Color(red: 0.08, green: 0.72, blue: 0.65)
    
    var body: some View {
        Button(action: action) {
            Text(label)
                .font(.system(size: 13, weight: isSelected ? .semibold : .medium))
                .foregroundColor(
                    isSelected
                        ? .white
                        : (colorScheme == .dark ? .white.opacity(0.7) : DesignSystem.Colors.gray60)
                )
                .frame(maxWidth: .infinity)
                .padding(.vertical, 10)
                .background(
                    RoundedRectangle(cornerRadius: 10)
                        .fill(
                            isSelected
                                ? accentColor
                                : (colorScheme == .dark ? Color.white.opacity(0.1) : Color.black.opacity(0.05))
                        )
                )
        }
    }
}

// MARK: - Preview

#Preview("Smart Time Display") {
    ZStack {
        Color(red: 0.96, green: 0.96, blue: 0.98)
            .ignoresSafeArea()
        
        SmartTimeDisplay(
            selectedTime: .constant(Date()),
            selectedMealType: .constant(.postBreakfast)
        )
        .padding()
    }
}

#Preview("Dark Mode") {
    ZStack {
        Color(red: 0.05, green: 0.05, blue: 0.07)
            .ignoresSafeArea()
        
        SmartTimeDisplay(
            selectedTime: .constant(Date()),
            selectedMealType: .constant(.fasting)
        )
        .padding()
    }
    .preferredColorScheme(.dark)
}

