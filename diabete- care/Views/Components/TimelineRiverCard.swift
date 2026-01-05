//
//  TimelineRiverCard.swift
//  diabete- care
//
//  Timeline River Card - Glassmorphism Wrapper
//
//  Features:
//  - Premium glassmorphism card styling
//  - "Today's Journey" header with live indicator
//  - Integrated TimelineRiverView
//  - Event detail sheet presentation
//  - Haptic feedback
//

import SwiftUI
import UIKit

// MARK: - Timeline River Card

struct TimelineRiverCard: View {
    @StateObject private var dataManager = TimelineDataManager()
    @State private var selectedEvent: TimelineEvent? = nil
    @State private var showEventDetail: Bool = false
    
    @Environment(\.colorScheme) var colorScheme
    
    private var cardHeight: CGFloat {
        // Dynamic height based on number of events
        let baseHeight: CGFloat = 120
        let eventHeight: CGFloat = 55
        let calculatedHeight = baseHeight + CGFloat(dataManager.todayEvents.count) * eventHeight
        return min(calculatedHeight, 520)
    }
    
    var body: some View {
        VStack(spacing: 0) {
            // Card Header
            cardHeader
                .padding(.horizontal, 16)
                .padding(.top, 16)
                .padding(.bottom, 8)
            
            // Timeline River
            TimelineRiverView(
                events: dataManager.todayEvents,
                stability: dataManager.calculateGlucoseStability(),
                onEventTap: { event in
                    triggerHaptic(.light)
                    selectedEvent = event
                    showEventDetail = true
                }
            )
            .frame(height: cardHeight - 60)
            .clipped()
        }
        .background(cardBackground)
        .clipShape(RoundedRectangle(cornerRadius: DesignSystem.CornerRadius.large))
        .shadow(
            color: colorScheme == .dark ? Color.black.opacity(0.3) : Color.black.opacity(0.08),
            radius: 12,
            x: 0,
            y: 4
        )
        .sheet(isPresented: $showEventDetail) {
            if let event = selectedEvent {
                EventDetailSheet(event: event)
                    .presentationDetents([.medium])
                    .presentationDragIndicator(.visible)
            }
        }
    }
    
    // MARK: - Card Header
    
    private var cardHeader: some View {
        HStack {
            VStack(alignment: .leading, spacing: 2) {
                Text("Today's Journey")
                    .font(.system(size: 18, weight: .bold, design: .rounded))
                    .foregroundColor(colorScheme == .dark ? .white : DesignSystem.Colors.gray80)
                
                Text("\(dataManager.todayEvents.count) events logged")
                    .font(.system(size: 12, weight: .medium))
                    .foregroundColor(colorScheme == .dark ? .white.opacity(0.5) : DesignSystem.Colors.gray60)
            }
            
            Spacer()
            
            // Live indicator badge
            RiverLiveIndicatorBadge()
        }
    }
    
    // MARK: - Card Background
    
    private var cardBackground: some View {
        ZStack {
            // Base layer
            RoundedRectangle(cornerRadius: DesignSystem.CornerRadius.large)
                .fill(DesignSystem.Colors.cardSurface.opacity(0.95))
            
            // Glassmorphism gradient overlay
            RoundedRectangle(cornerRadius: DesignSystem.CornerRadius.large)
                .fill(
                    LinearGradient(
                        colors: [
                            colorScheme == .dark
                                ? Color.white.opacity(0.05)
                                : Color.white.opacity(0.8),
                            colorScheme == .dark
                                ? Color.white.opacity(0.02)
                                : Color.white.opacity(0.4)
                        ],
                        startPoint: .topLeading,
                        endPoint: .bottomTrailing
                    )
                )
            
            // Subtle border
            RoundedRectangle(cornerRadius: DesignSystem.CornerRadius.large)
                .stroke(
                    LinearGradient(
                        colors: [
                            colorScheme == .dark
                                ? Color.white.opacity(0.15)
                                : Color.white.opacity(0.8),
                            colorScheme == .dark
                                ? Color.white.opacity(0.05)
                                : Color.black.opacity(0.05)
                        ],
                        startPoint: .topLeading,
                        endPoint: .bottomTrailing
                    ),
                    lineWidth: 1
                )
        }
    }
    
    // MARK: - Haptic Feedback
    
    private func triggerHaptic(_ style: UIImpactFeedbackGenerator.FeedbackStyle) {
        let generator = UIImpactFeedbackGenerator(style: style)
        generator.impactOccurred()
    }
}

// MARK: - River Live Indicator Badge

struct RiverLiveIndicatorBadge: View {
    @State private var isPulsing: Bool = false
    @Environment(\.colorScheme) var colorScheme
    @Environment(\.accessibilityReduceMotion) var reduceMotion
    
    var body: some View {
        HStack(spacing: 6) {
            // Pulsing dot
            ZStack {
                Circle()
                    .fill(DesignSystem.Colors.brandPrimary.opacity(0.3))
                    .frame(width: 12, height: 12)
                    .scaleEffect(isPulsing ? 1.5 : 1.0)
                    .opacity(isPulsing ? 0.0 : 0.5)
                
                Circle()
                    .fill(DesignSystem.Colors.brandPrimary)
                    .frame(width: 6, height: 6)
            }
            
            Text("LIVE")
                .font(.system(size: 10, weight: .bold, design: .rounded))
                .foregroundColor(DesignSystem.Colors.brandPrimary)
        }
        .padding(.horizontal, 10)
        .padding(.vertical, 5)
        .background(
            Capsule()
                .fill(DesignSystem.Colors.brandPrimary.opacity(0.1))
        )
        .overlay(
            Capsule()
                .stroke(DesignSystem.Colors.brandPrimary.opacity(0.2), lineWidth: 1)
        )
        .onAppear {
            guard !reduceMotion else { return }
            
            withAnimation(.easeInOut(duration: 1.0).repeatForever(autoreverses: false)) {
                isPulsing = true
            }
        }
        .accessibilityLabel("Live updates active")
    }
}

// MARK: - Preview

#Preview("Timeline River Card") {
    TimelineRiverCard()
        .padding()
        .background(DesignSystem.Colors.appBackground)
}
