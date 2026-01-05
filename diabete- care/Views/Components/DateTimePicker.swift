//
//  DateTimePicker.swift
//  diabete- care
//
//  Clean Date & Time Picker - Native iOS Style
//  Date pill + Time pill with expandable pickers
//

import SwiftUI

// MARK: - Date Time Picker View

struct DateTimePicker: View {
    @Binding var selectedDate: Date
    
    @State private var showDatePicker = false
    @State private var showTimePicker = false
    
    @Environment(\.colorScheme) var colorScheme
    
    private let accentColor = DesignSystem.Colors.blue
    
    private var formattedDate: String {
        let formatter = DateFormatter()
        formatter.dateFormat = "d MMM yyyy"
        return formatter.string(from: selectedDate)
    }
    
    private var formattedTime: String {
        let formatter = DateFormatter()
        formatter.dateFormat = "h:mm a"
        return formatter.string(from: selectedDate)
    }
    
    var body: some View {
        VStack(alignment: .leading, spacing: 16) {
            // Time row with icon, date pill, and time pill
            HStack(spacing: 12) {
                // Clock icon
                Image(systemName: "clock.fill")
                    .font(.system(size: 18))
                    .foregroundColor(colorScheme == .dark ? .white.opacity(0.4) : Color(red: 0.6, green: 0.6, blue: 0.65))
                
                Text("Time")
                    .font(.system(size: 16, weight: .medium))
                    .foregroundColor(colorScheme == .dark ? .white.opacity(0.8) : Color(red: 0.2, green: 0.2, blue: 0.25))
                
                Spacer()
                
                // Date pill
                Button(action: {
                    withAnimation(.spring(response: 0.3)) {
                        showDatePicker.toggle()
                        if showDatePicker {
                            showTimePicker = false
                        }
                    }
                    triggerHaptic()
                }) {
                    Text(formattedDate)
                        .font(.system(size: 15, weight: .medium))
                        .foregroundColor(
                            showDatePicker
                                ? accentColor
                                : (colorScheme == .dark ? .white.opacity(0.8) : Color(red: 0.2, green: 0.2, blue: 0.25))
                        )
                        .padding(.horizontal, 14)
                        .padding(.vertical, 8)
                        .background(
                            Capsule()
                                .fill(
                                    showDatePicker
                                        ? accentColor.opacity(0.15)
                                        : DesignSystem.Colors.cardInner
                                )
                        )
                }
                .buttonStyle(PlainButtonStyle())
                
                // Time pill
                Button(action: {
                    withAnimation(.spring(response: 0.3)) {
                        showTimePicker.toggle()
                        if showTimePicker {
                            showDatePicker = false
                        }
                    }
                    triggerHaptic()
                }) {
                    Text(formattedTime)
                        .font(.system(size: 15, weight: .medium))
                        .foregroundColor(
                            showTimePicker
                                ? accentColor
                                : (colorScheme == .dark ? .white.opacity(0.8) : Color(red: 0.2, green: 0.2, blue: 0.25))
                        )
                        .padding(.horizontal, 14)
                        .padding(.vertical, 8)
                        .background(
                            Capsule()
                                .fill(
                                    showTimePicker
                                        ? accentColor.opacity(0.15)
                                        : DesignSystem.Colors.cardInner
                                )
                        )
                }
                .buttonStyle(PlainButtonStyle())
            }
            
            // Expandable date picker
            if showDatePicker {
                datePickerView
                    .transition(.asymmetric(
                        insertion: .move(edge: .top).combined(with: .opacity),
                        removal: .move(edge: .top).combined(with: .opacity)
                    ))
            }
            
            // Expandable time picker
            if showTimePicker {
                timePickerView
                    .transition(.asymmetric(
                        insertion: .move(edge: .top).combined(with: .opacity),
                        removal: .move(edge: .top).combined(with: .opacity)
                    ))
            }
        }
    }
    
    // MARK: - Date Picker View
    
    private var datePickerView: some View {
        VStack(spacing: 0) {
            DatePicker(
                "Select Date",
                selection: $selectedDate,
                displayedComponents: [.date]
            )
            .datePickerStyle(.graphical)
            .tint(accentColor)
            .padding(16)
            .background(
                RoundedRectangle(cornerRadius: 16)
                    .fill(colorScheme == .dark ? Color.white.opacity(0.05) : Color.white)
                    .shadow(color: Color.black.opacity(0.08), radius: 12, x: 0, y: 4)
            )
        }
    }
    
    // MARK: - Time Picker View
    
    private var timePickerView: some View {
        VStack(spacing: 0) {
            DatePicker(
                "Select Time",
                selection: $selectedDate,
                displayedComponents: [.hourAndMinute]
            )
            .datePickerStyle(.wheel)
            .labelsHidden()
            .frame(height: 150)
            .padding(16)
            .background(
                RoundedRectangle(cornerRadius: 16)
                    .fill(colorScheme == .dark ? Color.white.opacity(0.05) : Color.white)
                    .shadow(color: Color.black.opacity(0.08), radius: 12, x: 0, y: 4)
            )
        }
    }
    
    private func triggerHaptic() {
        let generator = UIImpactFeedbackGenerator(style: .light)
        generator.impactOccurred()
    }
}

// MARK: - Preview

#Preview("Date Time Picker") {
    VStack(spacing: 40) {
        DateTimePicker(selectedDate: .constant(Date()))
    }
    .padding()
    .background(DesignSystem.Colors.appBackground)
}

#Preview("Dark Mode") {
    DateTimePicker(selectedDate: .constant(Date()))
        .padding()
        .background(DesignSystem.Colors.appBackground)
        .preferredColorScheme(.dark)
}

