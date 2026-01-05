//
//  OneStepGlucoseLoggerView.swift
//  diabete- care
//
//  One-Step Glucose Logger - Clean Streamlined Interface
//  Voice and Scan open as full screen experiences
//
//  Features:
//  - Clean meal context selector (Fasting, Pre-meal, Post-meal, Bedtime)
//  - Date/Time picker with pills
//  - Voice input opens full screen
//  - Glucometer scan opens full screen
//  - Auto-appearing radial dial
//

import SwiftUI

// MARK: - One Step Glucose Logger View

struct OneStepGlucoseLoggerView: View {
    @Environment(\.dismiss) private var dismiss
    @Environment(\.colorScheme) var colorScheme
    
    // State
    @State private var glucoseValue: Int = 120
    @State private var mealType: CleanMealType = .fasting
    @State private var measurementTime: Date = Date()
    @State private var showSuccessAnimation = false
    @State private var dialAppeared = false
    @State private var showVoiceInput = false
    @State private var showGlucometerScan = false
    @State private var notes: String = ""
    @State private var showNotes = false
    
    // Callback
    var onLog: ((Int, CleanMealType, Date) -> Void)?
    
    private let accentColor = DesignSystem.Colors.blue
    
    var body: some View {
        NavigationStack {
            ZStack {
                // Background
                backgroundGradient
                
                // Content
                ScrollView(showsIndicators: false) {
                    VStack(spacing: 20) {
                        // Input method buttons (Voice / Scan)
                        inputMethodButtons
                        
                        // Glucose dial
                        dialSection
                        
                        // Meal context selector
                        MealContextSelector(selectedType: $mealType)
                        
                        // Date/Time picker
                        DateTimePicker(selectedDate: $measurementTime)
                        
                        // Add notes (optional)
                        notesSection
                        
                        // Log button
                        logButton
                    }
                    .padding(.horizontal, 20)
                    .padding(.bottom, 40)
                }
            }
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarLeading) {
                    Button("Cancel") {
                        dismiss()
                    }
                    .foregroundColor(DesignSystem.Colors.textSecondary)
                }
                
                ToolbarItem(placement: .principal) {
                    Text("Log Glucose")
                        .font(DesignSystem.Typography.body)
                        .foregroundColor(DesignSystem.Colors.textPrimary)
                }
            }
            .onAppear {
                // Auto-select meal type based on time
                mealType = CleanMealType.suggestedType()
                
                // Animate dial appearance
                DispatchQueue.main.asyncAfter(deadline: .now() + 0.2) {
                    withAnimation(.spring(response: 0.5, dampingFraction: 0.8)) {
                        dialAppeared = true
                    }
                }
            }
            .fullScreenCover(isPresented: $showVoiceInput) {
                VoiceInputScreen { value, type in
                    glucoseValue = value
                    mealType = type
                }
            }
            .fullScreenCover(isPresented: $showGlucometerScan) {
                GlucometerScanScreen { value in
                    glucoseValue = value
                }
            }
        }
        .overlay {
            if showSuccessAnimation {
                successOverlay
            }
        }
    }
    
    // MARK: - Background
    
    private var backgroundGradient: some View {
        DesignSystem.Colors.background
            .ignoresSafeArea()
    }
    
    // MARK: - Input Method Buttons
    
    private var inputMethodButtons: some View {
        HStack(spacing: 12) {
            // Voice button
            Button(action: {
                showVoiceInput = true
                triggerHaptic(.light)
            }) {
                VStack(spacing: 8) {
                    Image(systemName: "mic.fill")
                        .font(.system(size: 22, weight: .medium))
                        .foregroundColor(accentColor)
                    
                    Text("Voice")
                        .font(.system(size: 13, weight: .medium))
                        .foregroundColor(accentColor)
                }
                .frame(maxWidth: .infinity)
                .padding(.vertical, 16)
                .background(
                    RoundedRectangle(cornerRadius: 14)
                        .fill(accentColor.opacity(0.1))
                        .overlay(
                            RoundedRectangle(cornerRadius: 14)
                                .stroke(accentColor.opacity(0.3), lineWidth: 1)
                        )
                )
            }
            
            // Scan button
            Button(action: {
                showGlucometerScan = true
                triggerHaptic(.light)
            }) {
                VStack(spacing: 8) {
                    Image(systemName: "camera.viewfinder")
                        .font(.system(size: 22, weight: .medium))
                        .foregroundColor(colorScheme == .dark ? .white.opacity(0.7) : Color(red: 0.3, green: 0.3, blue: 0.35))
                    
                    Text("Scan Glucometer")
                        .font(.system(size: 13, weight: .medium))
                        .foregroundColor(colorScheme == .dark ? .white.opacity(0.7) : Color(red: 0.3, green: 0.3, blue: 0.35))
                }
                .frame(maxWidth: .infinity)
                .padding(.vertical, 16)
                .background(
                    RoundedRectangle(cornerRadius: 14)
                        .fill(colorScheme == .dark ? Color.white.opacity(0.08) : Color.white)
                        .overlay(
                            RoundedRectangle(cornerRadius: 14)
                                .stroke(
                                    colorScheme == .dark ? Color.white.opacity(0.1) : Color.black.opacity(0.06),
                                    lineWidth: 1
                                )
                        )
                )
            }
        }
        .padding(.top, 8)
    }
    
    // MARK: - Dial Section
    
    private var dialSection: some View {
        VStack(spacing: 12) {
            // Quick value buttons
            HStack(spacing: 10) {
                ForEach([80, 100, 120, 140, 180], id: \.self) { value in
                    QuickValuePill(
                        value: value,
                        isSelected: glucoseValue == value
                    ) {
                        withAnimation(.spring(response: 0.2)) {
                            glucoseValue = value
                        }
                        triggerHaptic(.light)
                    }
                }
            }
            
            // The dial
            GlucoseValueDial(glucoseValue: $glucoseValue)
                .frame(height: 300)
                .scaleEffect(dialAppeared ? 1 : 0.85)
                .opacity(dialAppeared ? 1 : 0)
        }
    }
    
    // MARK: - Notes Section
    
    private var notesSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            Button(action: {
                withAnimation(.spring(response: 0.3)) {
                    showNotes.toggle()
                }
            }) {
                HStack {
                    Image(systemName: "note.text")
                        .font(.system(size: 16))
                        .foregroundColor(colorScheme == .dark ? .white.opacity(0.4) : Color(red: 0.6, green: 0.6, blue: 0.65))
                    
                    Text("Add Notes")
                        .font(.system(size: 16, weight: .medium))
                        .foregroundColor(colorScheme == .dark ? .white.opacity(0.8) : Color(red: 0.2, green: 0.2, blue: 0.25))
                    
                    Spacer()
                    
                    Image(systemName: "chevron.right")
                        .font(.system(size: 14, weight: .medium))
                        .foregroundColor(colorScheme == .dark ? .white.opacity(0.3) : Color(red: 0.6, green: 0.6, blue: 0.65))
                        .rotationEffect(.degrees(showNotes ? 90 : 0))
                }
                .padding(.vertical, 4)
            }
            
            if showNotes {
                TextField("Add any notes about this reading...", text: $notes, axis: .vertical)
                    .font(.system(size: 15))
                    .foregroundColor(colorScheme == .dark ? .white.opacity(0.8) : Color(red: 0.2, green: 0.2, blue: 0.25))
                    .padding(12)
                    .background(
                        RoundedRectangle(cornerRadius: 12)
                            .fill(colorScheme == .dark ? Color.white.opacity(0.05) : Color.white)
                            .overlay(
                                RoundedRectangle(cornerRadius: 12)
                                    .stroke(
                                        colorScheme == .dark ? Color.white.opacity(0.1) : Color.black.opacity(0.05),
                                        lineWidth: 1
                                    )
                            )
                    )
                    .lineLimit(3...6)
                    .transition(.asymmetric(
                        insertion: .move(edge: .top).combined(with: .opacity),
                        removal: .move(edge: .top).combined(with: .opacity)
                    ))
            }
        }
    }
    
    // MARK: - Log Button
    
    private var logButton: some View {
        Button(action: performLog) {
            HStack(spacing: 12) {
                Image(systemName: "drop.fill")
                    .font(.system(size: 20, weight: .semibold))
                
                VStack(alignment: .leading, spacing: 2) {
                    Text("Log \(glucoseValue) mg/dL")
                        .font(.system(size: 17, weight: .semibold))
                    
                    Text("\(mealType.rawValue) • \(formattedTime)")
                        .font(.system(size: 13, weight: .regular))
                        .opacity(0.9)
                }
                
                Spacer()
                
                Image(systemName: "arrow.right.circle.fill")
                    .font(.system(size: 24))
            }
            .foregroundColor(.white)
            .padding(.horizontal, 20)
            .padding(.vertical, 16)
            .background(
                RoundedRectangle(cornerRadius: 16)
                    .fill(GlucoseRange.color(for: glucoseValue))
                    .shadow(color: GlucoseRange.color(for: glucoseValue).opacity(0.4), radius: 12, x: 0, y: 6)
            )
        }
        .padding(.top, 8)
    }
    
    private var formattedTime: String {
        let formatter = DateFormatter()
        formatter.dateFormat = "h:mm a"
        return formatter.string(from: measurementTime)
    }
    
    // MARK: - Success Overlay
    
    private var successOverlay: some View {
        ZStack {
            Color.black.opacity(0.5)
                .ignoresSafeArea()
            
            VStack(spacing: 24) {
                ZStack {
                    Circle()
                        .fill(Color(red: 0.20, green: 0.78, blue: 0.35))
                        .frame(width: 100, height: 100)
                    
                    Image(systemName: "checkmark")
                        .font(.system(size: 48, weight: .bold))
                        .foregroundColor(.white)
                }
                
                VStack(spacing: 8) {
                    Text("Logged Successfully!")
                        .font(.system(size: 22, weight: .bold))
                        .foregroundColor(.white)
                    
                    Text("\(glucoseValue) mg/dL • \(mealType.rawValue)")
                        .font(.system(size: 16, weight: .medium))
                        .foregroundColor(.white.opacity(0.8))
                }
            }
        }
        .transition(.opacity)
    }
    
    // MARK: - Actions
    
    private func performLog() {
        withAnimation(.spring(response: 0.3)) {
            showSuccessAnimation = true
        }
        
        let generator = UINotificationFeedbackGenerator()
        generator.notificationOccurred(.success)
        
        onLog?(glucoseValue, mealType, measurementTime)
        
        DispatchQueue.main.asyncAfter(deadline: .now() + 1.5) {
            dismiss()
        }
    }
    
    private func triggerHaptic(_ style: UIImpactFeedbackGenerator.FeedbackStyle) {
        let generator = UIImpactFeedbackGenerator(style: style)
        generator.impactOccurred()
    }
}

// MARK: - Quick Value Pill

struct QuickValuePill: View {
    let value: Int
    let isSelected: Bool
    let action: () -> Void
    
    @Environment(\.colorScheme) var colorScheme
    
    var body: some View {
        Button(action: action) {
            Text("\(value)")
                .font(.system(size: 14, weight: isSelected ? .bold : .medium))
                .foregroundColor(
                    isSelected
                        ? .white
                        : (colorScheme == .dark ? .white.opacity(0.6) : Color(red: 0.4, green: 0.4, blue: 0.45))
                )
                .frame(maxWidth: .infinity)
                .padding(.vertical, 10)
                .background(
                    RoundedRectangle(cornerRadius: 10)
                        .fill(
                            isSelected
                                ? GlucoseRange.color(for: value)
                                : (colorScheme == .dark ? Color.white.opacity(0.1) : Color(red: 0.92, green: 0.92, blue: 0.94))
                        )
                )
        }
        .buttonStyle(PlainButtonStyle())
    }
}

// MARK: - Preview

#Preview("One Step Logger") {
    OneStepGlucoseLoggerView()
}

#Preview("Dark Mode") {
    OneStepGlucoseLoggerView()
        .preferredColorScheme(.dark)
}
