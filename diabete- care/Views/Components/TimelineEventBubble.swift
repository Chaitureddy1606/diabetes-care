//
//  TimelineEventBubble.swift
//  diabete- care
//
//  Timeline River - Event Detail Sheet Component
//
//  Features:
//  - Event detail sheet for viewing full information
//  - Accessibility support
//

import SwiftUI
import UIKit

// MARK: - Event Detail Sheet

struct EventDetailSheet: View {
    let event: TimelineEvent
    @Environment(\.dismiss) var dismiss
    @Environment(\.colorScheme) var colorScheme
    
    var body: some View {
        NavigationStack {
            VStack(spacing: 24) {
                // Event icon
                ZStack {
                    Circle()
                        .fill(event.type.color.opacity(0.15))
                        .frame(width: 80, height: 80)
                    
                    Image(systemName: event.type.icon)
                        .font(.system(size: 32, weight: .semibold))
                        .foregroundColor(event.type.color)
                }
                .padding(.top, 20)
                
                // Event details
                VStack(spacing: 8) {
                    Text(event.type.label)
                        .font(.system(size: 24, weight: .bold, design: .rounded))
                        .foregroundColor(colorScheme == .dark ? .white : DesignSystem.Colors.gray80)
                    
                    Text(event.timeString)
                        .font(.system(size: 16, weight: .medium))
                        .foregroundColor(colorScheme == .dark ? .white.opacity(0.6) : DesignSystem.Colors.gray60)
                }
                
                // Additional info based on event type
                eventSpecificInfo
                
                Spacer()
            }
            .padding()
            .navigationTitle("Event Details")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button("Done") {
                        dismiss()
                    }
                }
            }
        }
    }
    
    @ViewBuilder
    private var eventSpecificInfo: some View {
        switch event.type {
        case .glucose(let value, let context):
            VStack(spacing: 16) {
                HStack {
                    Text("Context")
                        .foregroundColor(colorScheme == .dark ? .white.opacity(0.6) : DesignSystem.Colors.gray60)
                    Spacer()
                    Text(context.rawValue)
                        .fontWeight(.medium)
                }
                
                HStack {
                    Text("Status")
                        .foregroundColor(colorScheme == .dark ? .white.opacity(0.6) : DesignSystem.Colors.gray60)
                    Spacer()
                    Text(GlucoseRange.label(for: value))
                        .fontWeight(.medium)
                        .foregroundColor(GlucoseRange.color(for: value))
                }
            }
            .padding()
            .background(
                RoundedRectangle(cornerRadius: 12)
                    .fill(colorScheme == .dark ? Color.white.opacity(0.05) : Color.black.opacity(0.03))
            )
            
        case .meal(_, let type):
            HStack {
                Text("Meal Type")
                    .foregroundColor(colorScheme == .dark ? .white.opacity(0.6) : DesignSystem.Colors.gray60)
                Spacer()
                Text(type.rawValue)
                    .fontWeight(.medium)
            }
            .padding()
            .background(
                RoundedRectangle(cornerRadius: 12)
                    .fill(colorScheme == .dark ? Color.white.opacity(0.05) : Color.black.opacity(0.03))
            )
            
        case .medication(_, let dosage, let unit):
            HStack {
                Text("Dosage")
                    .foregroundColor(colorScheme == .dark ? .white.opacity(0.6) : DesignSystem.Colors.gray60)
                Spacer()
                Text("\(dosage) \(unit)")
                    .fontWeight(.medium)
            }
            .padding()
            .background(
                RoundedRectangle(cornerRadius: 12)
                    .fill(colorScheme == .dark ? Color.white.opacity(0.05) : Color.black.opacity(0.03))
            )
            
        case .exercise(_, let duration):
            HStack {
                Text("Duration")
                    .foregroundColor(colorScheme == .dark ? .white.opacity(0.6) : DesignSystem.Colors.gray60)
                Spacer()
                Text("\(duration) minutes")
                    .fontWeight(.medium)
            }
            .padding()
            .background(
                RoundedRectangle(cornerRadius: 12)
                    .fill(colorScheme == .dark ? Color.white.opacity(0.05) : Color.black.opacity(0.03))
            )
        }
    }
}

// MARK: - Glucose Status Indicator

struct GlucoseStatusIndicator: View {
    let value: Int
    
    private var statusColor: Color {
        GlucoseRange.color(for: value)
    }
    
    private var statusIcon: String {
        if value < 70 {
            return "arrow.down"
        } else if value > 180 {
            return "arrow.up"
        } else {
            return "checkmark"
        }
    }
    
    var body: some View {
        Image(systemName: statusIcon)
            .font(.system(size: 10, weight: .bold))
            .foregroundColor(statusColor)
    }
}

// MARK: - Preview

#Preview {
    let sampleEvent = TimelineEvent(
        timestamp: Date(),
        type: .glucose(value: 142, context: .postBreakfast)
    )
    
    return EventDetailSheet(event: sampleEvent)
}
