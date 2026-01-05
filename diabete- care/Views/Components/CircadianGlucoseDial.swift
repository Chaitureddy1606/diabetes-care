//
//  CircadianGlucoseDial.swift
//  diabete- care
//
//  Main Container for the Circadian Rhythm Glucose Logging System
//  Combines all three dials into a cohesive logging experience
//
//  Features:
//  - GlucoseValueDial (main dial for value selection)
//  - MealContextDial (meal type selection)
//  - TimeSelectionDial (time picker)
//  - LogGlucoseButton (action button)
//  - Smooth animations and transitions
//  - Glassmorphism cards
//

import SwiftUI

// MARK: - Circadian Glucose Dial Container

struct CircadianGlucoseDial: View {
    @Binding var glucoseValue: Int
    @Binding var mealContext: MealContext
    @Binding var measurementTime: Date
    
    let onLog: (Int, MealContext, Date) -> Void
    let onCancel: () -> Void
    
    @State private var currentStep: LoggingStep = .glucose
    @State private var showConfirmation = false
    
    @Environment(\.colorScheme) var colorScheme
    
    enum LoggingStep: Int, CaseIterable {
        case glucose = 0
        case mealType = 1
        case time = 2
        case confirm = 3
        
        var title: String {
            switch self {
            case .glucose: return "Set Glucose Value"
            case .mealType: return "Measurement Type"
            case .time: return "Measurement Time"
            case .confirm: return "Confirm & Log"
            }
        }
        
        var subtitle: String {
            switch self {
            case .glucose: return "Drag the dial to set your glucose reading"
            case .mealType: return "Select when you took this measurement"
            case .time: return "Set the time of measurement"
            case .confirm: return "Review and log your glucose reading"
            }
        }
    }
    
    var body: some View {
        VStack(spacing: 0) {
            // Header with progress
            headerSection
            
            // Main content area
            ScrollView(showsIndicators: false) {
                VStack(spacing: 24) {
                    // Step indicator
                    stepIndicator
                    
                    // Current step content
                    stepContent
                        .transition(.asymmetric(
                            insertion: .move(edge: .trailing).combined(with: .opacity),
                            removal: .move(edge: .leading).combined(with: .opacity)
                        ))
                        .animation(.spring(response: 0.4, dampingFraction: 0.8), value: currentStep)
                }
                .padding(.horizontal, 20)
                .padding(.bottom, 120) // Space for buttons
            }
            
            // Bottom action buttons
            bottomButtons
        }
        .background(
            colorScheme == .dark
                ? Color(red: 0.05, green: 0.05, blue: 0.07)
                : Color(red: 0.96, green: 0.96, blue: 0.98)
        )
    }
    
    // MARK: - Header Section
    
    private var headerSection: some View {
        VStack(spacing: DesignSystem.Spacing.sm) {
            // Title
            Text(currentStep.title)
                .font(DesignSystem.Typography.title2)
                .foregroundColor(DesignSystem.Colors.textPrimary)
            
            // Subtitle
            Text(currentStep.subtitle)
                .font(DesignSystem.Typography.subheadline)
                .foregroundColor(DesignSystem.Colors.textSecondary)
                .multilineTextAlignment(.center)
        }
        .padding(.top, DesignSystem.Spacing.lg)
        .padding(.bottom, DesignSystem.Spacing.md)
    }
    
    // MARK: - Step Indicator
    
    private var stepIndicator: some View {
        HStack(spacing: 8) {
            ForEach(LoggingStep.allCases, id: \.rawValue) { step in
                if step != .confirm {
                    StepDot(
                        isActive: currentStep.rawValue >= step.rawValue,
                        isCurrent: currentStep == step
                    )
                    
                    if step != .time {
                        StepConnector(isActive: currentStep.rawValue > step.rawValue)
                    }
                }
            }
        }
        .padding(.vertical, 8)
    }
    
    // MARK: - Step Content
    
    @ViewBuilder
    private var stepContent: some View {
        switch currentStep {
        case .glucose:
            glucoseStepContent
        case .mealType:
            mealTypeStepContent
        case .time:
            timeStepContent
        case .confirm:
            confirmStepContent
        }
    }
    
    // MARK: - Glucose Step
    
    private var glucoseStepContent: some View {
        VStack(spacing: 24) {
            GlucoseValueDial(glucoseValue: $glucoseValue)
            
            // Quick value buttons
            quickValueButtons
        }
    }
    
    private var quickValueButtons: some View {
        VStack(spacing: 12) {
            Text("Quick Select")
                .font(.system(size: 12, weight: .semibold))
                .foregroundColor(colorScheme == .dark ? .white.opacity(0.5) : DesignSystem.Colors.gray60)
            
            HStack(spacing: 12) {
                ForEach([80, 100, 120, 140, 180], id: \.self) { value in
                    LegacyQuickValueButton(value: value, isSelected: glucoseValue == value) {
                        withAnimation(.spring(response: 0.3)) {
                            glucoseValue = value
                        }
                        triggerHaptic(.light)
                    }
                }
            }
        }
    }
    
    // MARK: - Meal Type Step
    
    private var mealTypeStepContent: some View {
        VStack(spacing: 24) {
            MealContextDial(selectedContext: $mealContext)
        }
    }
    
    // MARK: - Time Step
    
    private var timeStepContent: some View {
        VStack(spacing: 24) {
            TimeSelectionDial(selectedTime: $measurementTime)
        }
    }
    
    // MARK: - Confirm Step
    
    private var confirmStepContent: some View {
        VStack(spacing: 20) {
            // Summary card
            confirmationCard
            
            // Log button
            LogGlucoseButton(glucoseValue: glucoseValue) {
                onLog(glucoseValue, mealContext, measurementTime)
            }
        }
    }
    
    private var confirmationCard: some View {
        VStack(spacing: 16) {
            // Glucose value
            HStack {
                VStack(alignment: .leading, spacing: 4) {
                    Text("Glucose")
                        .font(.system(size: 14, weight: .medium))
                        .foregroundColor(colorScheme == .dark ? .white.opacity(0.6) : DesignSystem.Colors.gray60)
                    
                    HStack(alignment: .firstTextBaseline, spacing: 4) {
                        Text("\(glucoseValue)")
                            .font(.system(size: 36, weight: .bold, design: .rounded))
                            .foregroundColor(GlucoseRange.color(for: glucoseValue))
                        
                        Text("mg/dL")
                            .font(.system(size: 14, weight: .medium))
                            .foregroundColor(colorScheme == .dark ? .white.opacity(0.6) : DesignSystem.Colors.gray60)
                    }
                    
                    Text(GlucoseRange.label(for: glucoseValue))
                        .font(.system(size: 12, weight: .semibold))
                        .foregroundColor(GlucoseRange.color(for: glucoseValue))
                }
                
                Spacer()
                
                // Status icon
                ZStack {
                    Circle()
                        .fill(GlucoseRange.color(for: glucoseValue).opacity(0.2))
                        .frame(width: 60, height: 60)
                    
                    Image(systemName: "drop.fill")
                        .font(.system(size: 28))
                        .foregroundColor(GlucoseRange.color(for: glucoseValue))
                }
            }
            
            Divider()
                .background(colorScheme == .dark ? Color.white.opacity(0.1) : Color.black.opacity(0.1))
            
            // Meal context
            HStack {
                Image(systemName: mealContext.icon)
                    .font(.system(size: 18))
                    .foregroundColor(mealContext.color)
                    .frame(width: 32)
                
                VStack(alignment: .leading, spacing: 2) {
                    Text("Measurement Type")
                        .font(.system(size: 12, weight: .medium))
                        .foregroundColor(colorScheme == .dark ? .white.opacity(0.5) : DesignSystem.Colors.gray60)
                    
                    Text(mealContext.rawValue)
                        .font(.system(size: 16, weight: .semibold))
                        .foregroundColor(colorScheme == .dark ? .white : DesignSystem.Colors.gray80)
                }
                
                Spacer()
                
                Button(action: { currentStep = .mealType }) {
                    Text("Edit")
                        .font(.system(size: 14, weight: .medium))
                        .foregroundColor(Color(red: 0.08, green: 0.72, blue: 0.65))
                }
            }
            
            Divider()
                .background(colorScheme == .dark ? Color.white.opacity(0.1) : Color.black.opacity(0.1))
            
            // Time
            HStack {
                Image(systemName: "clock")
                    .font(.system(size: 18))
                    .foregroundColor(Color(red: 0.08, green: 0.72, blue: 0.65))
                    .frame(width: 32)
                
                VStack(alignment: .leading, spacing: 2) {
                    Text("Time")
                        .font(.system(size: 12, weight: .medium))
                        .foregroundColor(colorScheme == .dark ? .white.opacity(0.5) : DesignSystem.Colors.gray60)
                    
                    Text(formattedTime)
                        .font(.system(size: 16, weight: .semibold))
                        .foregroundColor(colorScheme == .dark ? .white : DesignSystem.Colors.gray80)
                }
                
                Spacer()
                
                Button(action: { currentStep = .time }) {
                    Text("Edit")
                        .font(.system(size: 14, weight: .medium))
                        .foregroundColor(Color(red: 0.08, green: 0.72, blue: 0.65))
                }
            }
        }
        .padding(20)
        .background(
            RoundedRectangle(cornerRadius: 20)
                .fill(colorScheme == .dark ? Color.white.opacity(0.05) : Color.white)
                .overlay(
                    RoundedRectangle(cornerRadius: 20)
                        .stroke(
                            colorScheme == .dark ? Color.white.opacity(0.1) : Color.black.opacity(0.05),
                            lineWidth: 1
                        )
                )
        )
        .shadow(color: Color.black.opacity(0.05), radius: 10, x: 0, y: 4)
    }
    
    private var formattedTime: String {
        let formatter = DateFormatter()
        formatter.dateFormat = "h:mm a"
        return formatter.string(from: measurementTime)
    }
    
    // MARK: - Bottom Buttons
    
    private var bottomButtons: some View {
        VStack(spacing: 0) {
            Divider()
                .background(colorScheme == .dark ? Color.white.opacity(0.1) : Color.black.opacity(0.05))
            
            HStack(spacing: 16) {
                // Back/Cancel button
                Button(action: {
                    if currentStep == .glucose {
                        onCancel()
                    } else {
                        withAnimation(.spring(response: 0.3)) {
                            currentStep = LoggingStep(rawValue: currentStep.rawValue - 1) ?? .glucose
                        }
                    }
                    triggerHaptic(.light)
                }) {
                    Text(currentStep == .glucose ? "Cancel" : "Back")
                        .font(.system(size: 16, weight: .medium))
                        .foregroundColor(colorScheme == .dark ? .white.opacity(0.7) : DesignSystem.Colors.gray60)
                        .frame(maxWidth: .infinity)
                        .frame(height: 50)
                        .background(
                            RoundedRectangle(cornerRadius: 12)
                                .fill(colorScheme == .dark ? Color.white.opacity(0.1) : Color.black.opacity(0.05))
                        )
                }
                
                // Next/Confirm button
                if currentStep != .confirm {
                    Button(action: {
                        withAnimation(.spring(response: 0.3)) {
                            currentStep = LoggingStep(rawValue: currentStep.rawValue + 1) ?? .confirm
                        }
                        triggerHaptic(.medium)
                    }) {
                        HStack(spacing: 8) {
                            Text("Next")
                                .font(.system(size: 16, weight: .semibold))
                            
                            Image(systemName: "arrow.right")
                                .font(.system(size: 14, weight: .semibold))
                        }
                        .foregroundColor(.white)
                        .frame(maxWidth: .infinity)
                        .frame(height: 50)
                        .background(
                            RoundedRectangle(cornerRadius: 12)
                                .fill(Color(red: 0.08, green: 0.72, blue: 0.65))
                        )
                    }
                }
            }
            .padding(.horizontal, 20)
            .padding(.vertical, 16)
            .background(
                colorScheme == .dark
                    ? Color(red: 0.08, green: 0.08, blue: 0.10)
                    : Color.white
            )
        }
    }
    
    // MARK: - Haptic Feedback
    
    private func triggerHaptic(_ style: UIImpactFeedbackGenerator.FeedbackStyle) {
        let generator = UIImpactFeedbackGenerator(style: style)
        generator.impactOccurred()
    }
}

// MARK: - Step Dot

struct StepDot: View {
    let isActive: Bool
    let isCurrent: Bool
    
    @Environment(\.colorScheme) var colorScheme
    
    private let accentColor = Color(red: 0.08, green: 0.72, blue: 0.65)
    
    var body: some View {
        ZStack {
            Circle()
                .fill(isActive ? accentColor : (colorScheme == .dark ? Color.white.opacity(0.2) : Color.black.opacity(0.1)))
                .frame(width: isCurrent ? 14 : 10, height: isCurrent ? 14 : 10)
            
            if isCurrent {
                Circle()
                    .stroke(accentColor.opacity(0.3), lineWidth: 3)
                    .frame(width: 22, height: 22)
            }
        }
        .animation(.spring(response: 0.3), value: isActive)
        .animation(.spring(response: 0.3), value: isCurrent)
    }
}

// MARK: - Step Connector

struct StepConnector: View {
    let isActive: Bool
    
    @Environment(\.colorScheme) var colorScheme
    
    private let accentColor = Color(red: 0.08, green: 0.72, blue: 0.65)
    
    var body: some View {
        Rectangle()
            .fill(isActive ? accentColor : (colorScheme == .dark ? Color.white.opacity(0.2) : Color.black.opacity(0.1)))
            .frame(width: 40, height: 2)
            .animation(.spring(response: 0.3), value: isActive)
    }
}

// MARK: - Quick Value Button (Legacy - for CircadianGlucoseDial)

struct LegacyQuickValueButton: View {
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
                        : (colorScheme == .dark ? .white.opacity(0.7) : DesignSystem.Colors.gray60)
                )
                .frame(width: 52, height: 36)
                .background(
                    RoundedRectangle(cornerRadius: 10)
                        .fill(
                            isSelected
                                ? GlucoseRange.color(for: value)
                                : (colorScheme == .dark ? Color.white.opacity(0.1) : Color.black.opacity(0.05))
                        )
                )
        }
    }
}

// MARK: - Single Page Dial View (Alternative Layout)

struct SinglePageGlucoseDial: View {
    @Binding var glucoseValue: Int
    @Binding var mealContext: MealContext
    @Binding var measurementTime: Date
    
    let onLog: (Int, MealContext, Date) -> Void
    let onCancel: () -> Void
    
    @Environment(\.colorScheme) var colorScheme
    
    var body: some View {
        ScrollView(showsIndicators: false) {
            VStack(spacing: 32) {
                // Main glucose dial
                VStack(spacing: 8) {
                    Text("Glucose Value")
                        .font(.system(size: 14, weight: .semibold))
                        .foregroundColor(colorScheme == .dark ? .white.opacity(0.6) : DesignSystem.Colors.gray60)
                    
                    GlucoseValueDial(glucoseValue: $glucoseValue)
                }
                
                // Meal context dial
                MealContextDial(selectedContext: $mealContext)
                
                // Time dial
                TimeSelectionDial(selectedTime: $measurementTime)
                
                // Action buttons
                VStack(spacing: 12) {
                    LogGlucoseButton(glucoseValue: glucoseValue) {
                        onLog(glucoseValue, mealContext, measurementTime)
                    }
                    
                    Button(action: onCancel) {
                        Text("Cancel")
                            .font(.system(size: 16, weight: .medium))
                            .foregroundColor(colorScheme == .dark ? .white.opacity(0.6) : DesignSystem.Colors.gray60)
                    }
                }
                .padding(.top, 8)
            }
            .padding(.horizontal, 20)
            .padding(.vertical, 24)
        }
        .background(
            colorScheme == .dark
                ? Color(red: 0.05, green: 0.05, blue: 0.07)
                : Color(red: 0.96, green: 0.96, blue: 0.98)
        )
    }
}

// MARK: - Preview

#Preview("Circadian Glucose Dial - Step Flow") {
    CircadianGlucoseDial(
        glucoseValue: .constant(120),
        mealContext: .constant(.fasting),
        measurementTime: .constant(Date()),
        onLog: { value, context, time in
            print("Logged: \(value) mg/dL, \(context.rawValue), \(time)")
        },
        onCancel: {
            print("Cancelled")
        }
    )
}

#Preview("Single Page Dial") {
    SinglePageGlucoseDial(
        glucoseValue: .constant(142),
        mealContext: .constant(.postBreakfast),
        measurementTime: .constant(Date()),
        onLog: { value, context, time in
            print("Logged: \(value) mg/dL, \(context.rawValue), \(time)")
        },
        onCancel: {
            print("Cancelled")
        }
    )
}

#Preview("Light Mode") {
    CircadianGlucoseDial(
        glucoseValue: .constant(95),
        mealContext: .constant(.preLunch),
        measurementTime: .constant(Date()),
        onLog: { _, _, _ in },
        onCancel: {}
    )
    .preferredColorScheme(.light)
}

