//
//  TimelineRiverView.swift
//  diabete- care
//
//  Timeline River - Option E: Curved River Path (Most Premium)
//
//  Features:
//  - Curved organic river path using Bezier curves
//  - Animated water flow effect with TimelineView
//  - Event bubbles positioned along the curve
//  - Time-of-day gradient colors
//  - Current time indicator with glow
//  - 60fps animations using Canvas
//
//  Layout:
//  | Time | River Path | Bubble | Event Label |
//  | 6am  |    ●───    |   ●    | 98 mg/dL    |
//

import SwiftUI
import UIKit

// MARK: - Timeline River View

struct TimelineRiverView: View {
    let events: [TimelineEvent]
    let stability: CGFloat
    let onEventTap: (TimelineEvent) -> Void
    
    @Environment(\.colorScheme) var colorScheme
    @Environment(\.accessibilityReduceMotion) var reduceMotion
    
    @State private var glowIntensity: Double = 0.6
    
    private var riverWidth: CGFloat {
        let baseWidth: CGFloat = 16
        let widthRange: CGFloat = 6
        return baseWidth - (stability * widthRange * 2)
    }
    
    private var timeOfDay: TimeOfDay {
        TimeOfDay.current()
    }
    
    var body: some View {
        GeometryReader { geometry in
            let riverCenterX = geometry.size.width * 0.35
            let padding: CGFloat = 30
            let eventSpacing = (geometry.size.height - padding * 2) / CGFloat(max(events.count - 1, 1))
            
            ZStack(alignment: .topLeading) {
                // Layer 1: River path (curved line)
                RiverPathView(
                    events: events,
                    riverCenterX: riverCenterX,
                    padding: padding,
                    eventSpacing: eventSpacing,
                    riverWidth: riverWidth,
                    timeOfDay: timeOfDay,
                    glowIntensity: glowIntensity,
                    reduceMotion: reduceMotion
                )
                
                // Layer 2: Event rows
                ForEach(Array(events.enumerated()), id: \.element.id) { index, event in
                    let yPosition = padding + CGFloat(index) * eventSpacing
                    
                    TimelineEventRow(
                        event: event,
                        riverCenterX: riverCenterX,
                        yPosition: yPosition,
                        onTap: { onEventTap(event) }
                    )
                }
                
                // Layer 3: Current time indicator
                CurrentTimeIndicatorView(
                    events: events,
                    padding: padding,
                    eventSpacing: eventSpacing,
                    riverCenterX: riverCenterX
                )
            }
        }
        .onAppear {
            startAnimations()
        }
    }
    
    private func startAnimations() {
        guard !reduceMotion else { return }
        
        withAnimation(.easeInOut(duration: 2.0).repeatForever(autoreverses: true)) {
            glowIntensity = 1.0
        }
    }
}

// MARK: - River Path View

struct RiverPathView: View {
    let events: [TimelineEvent]
    let riverCenterX: CGFloat
    let padding: CGFloat
    let eventSpacing: CGFloat
    let riverWidth: CGFloat
    let timeOfDay: TimeOfDay
    let glowIntensity: Double
    let reduceMotion: Bool
    
    var body: some View {
        GeometryReader { geometry in
            let path = createRiverPath(in: geometry.size)
            
            ZStack {
                // Glow effect
                Canvas { context, size in
                    context.fill(
                        path.strokedPath(StrokeStyle(lineWidth: riverWidth + 12, lineCap: .round, lineJoin: .round)),
                        with: .color(timeOfDay.gradientColors.first?.opacity(0.15 * glowIntensity) ?? .blue.opacity(0.15))
                    )
                }
                .blur(radius: 8)
                
                // Animated river
                if reduceMotion {
                    Canvas { context, size in
                        let gradient = Gradient(colors: timeOfDay.gradientColors)
                        context.stroke(
                            path,
                            with: .linearGradient(gradient, startPoint: .init(x: 0, y: 0), endPoint: .init(x: 0, y: size.height)),
                            style: StrokeStyle(lineWidth: riverWidth, lineCap: .round, lineJoin: .round)
                        )
                    }
                } else {
                    TimelineView(.animation(minimumInterval: 1/60)) { timeline in
                        let time = timeline.date.timeIntervalSinceReferenceDate
                        
                        Canvas { context, size in
                            let shimmerOffset = CGFloat(fmod(time * 40, size.height + 100)) - 50
                            
                            // Main river gradient
                            let gradient = Gradient(colors: timeOfDay.gradientColors)
                            context.stroke(
                                path,
                                with: .linearGradient(gradient, startPoint: .init(x: 0, y: shimmerOffset), endPoint: .init(x: 0, y: shimmerOffset + size.height * 0.6)),
                                style: StrokeStyle(lineWidth: riverWidth, lineCap: .round, lineJoin: .round)
                            )
                            
                            // Shimmer overlay
                            let shimmerGradient = Gradient(colors: [
                                Color.white.opacity(0.0),
                                Color.white.opacity(0.2),
                                Color.white.opacity(0.0)
                            ])
                            context.stroke(
                                path,
                                with: .linearGradient(shimmerGradient, startPoint: .init(x: 0, y: shimmerOffset - 30), endPoint: .init(x: 0, y: shimmerOffset + 60)),
                                style: StrokeStyle(lineWidth: riverWidth - 4, lineCap: .round, lineJoin: .round)
                            )
                        }
                    }
                }
            }
        }
    }
    
    private func createRiverPath(in size: CGSize) -> Path {
        var path = Path()
        guard events.count > 0 else { return path }
        
        let curveAmplitude: CGFloat = 25
        
        for i in 0..<events.count {
            let y = padding + CGFloat(i) * eventSpacing
            let curveOffset = sin(CGFloat(i) * 0.8) * curveAmplitude
            let x = riverCenterX + curveOffset
            
            if i == 0 {
                path.move(to: CGPoint(x: x, y: y))
            } else {
                let prevY = padding + CGFloat(i - 1) * eventSpacing
                let prevCurveOffset = sin(CGFloat(i - 1) * 0.8) * curveAmplitude
                let prevX = riverCenterX + prevCurveOffset
                
                let controlY1 = prevY + eventSpacing * 0.4
                let controlY2 = y - eventSpacing * 0.4
                
                path.addCurve(
                    to: CGPoint(x: x, y: y),
                    control1: CGPoint(x: prevX, y: controlY1),
                    control2: CGPoint(x: x, y: controlY2)
                )
            }
        }
        
        return path
    }
}

// MARK: - Timeline Event Row

struct TimelineEventRow: View {
    let event: TimelineEvent
    let riverCenterX: CGFloat
    let yPosition: CGFloat
    let onTap: () -> Void
    
    @Environment(\.colorScheme) var colorScheme
    @Environment(\.accessibilityReduceMotion) var reduceMotion
    
    @State private var rippleScale: CGFloat = 0.8
    @State private var rippleOpacity: Double = 0.5
    @State private var bubbleScale: CGFloat = 0.0
    @State private var isPressed: Bool = false
    
    private let bubbleSize: CGFloat = 32
    private let timeColumnWidth: CGFloat = 45
    
    private var eventColor: Color {
        event.type.color
    }
    
    var body: some View {
        HStack(alignment: .center, spacing: 0) {
            // Time label (fixed width column)
            Text(event.hourLabel)
                .font(.system(size: 12, weight: .medium, design: .rounded))
                .foregroundColor(colorScheme == .dark ? .white.opacity(0.5) : DesignSystem.Colors.gray60)
                .frame(width: timeColumnWidth, alignment: .trailing)
                .padding(.trailing, 8)
            
            // Spacer to push bubble to river position
            Spacer()
                .frame(width: riverCenterX - timeColumnWidth - bubbleSize/2 - 8)
            
            // Event bubble
            ZStack {
                // Ripple effect
                if !reduceMotion {
                    Circle()
                        .stroke(eventColor.opacity(rippleOpacity), lineWidth: 2)
                        .frame(width: bubbleSize * rippleScale, height: bubbleSize * rippleScale)
                }
                
                // Glow
                Circle()
                    .fill(eventColor.opacity(0.25))
                    .frame(width: bubbleSize + 6, height: bubbleSize + 6)
                    .blur(radius: 4)
                
                // Main bubble
                Circle()
                    .fill(
                        LinearGradient(
                            colors: [eventColor, eventColor.opacity(0.85)],
                            startPoint: .topLeading,
                            endPoint: .bottomTrailing
                        )
                    )
                    .frame(width: bubbleSize, height: bubbleSize)
                    .overlay(
                        Circle()
                            .stroke(Color.white.opacity(0.3), lineWidth: 1.5)
                    )
                    .shadow(color: eventColor.opacity(0.35), radius: 4, x: 0, y: 2)
                
                // Icon
                eventIcon
                    .font(.system(size: 13, weight: .semibold))
                    .foregroundColor(.white)
            }
            .frame(width: bubbleSize, height: bubbleSize)
            .scaleEffect(isPressed ? 0.9 : bubbleScale)
            .onTapGesture {
                triggerHaptic()
                onTap()
            }
            .simultaneousGesture(
                DragGesture(minimumDistance: 0)
                    .onChanged { _ in
                        withAnimation(.easeInOut(duration: 0.1)) { isPressed = true }
                    }
                    .onEnded { _ in
                        withAnimation(.easeInOut(duration: 0.1)) { isPressed = false }
                    }
            )
            
            // Event label (to the right of bubble)
            VStack(alignment: .leading, spacing: 2) {
                Text(eventLabelTitle)
                    .font(.system(size: 14, weight: .semibold, design: .rounded))
                    .foregroundColor(colorScheme == .dark ? .white : DesignSystem.Colors.gray80)
                
                if let subtitle = eventLabelSubtitle {
                    Text(subtitle)
                        .font(.system(size: 11, weight: .regular))
                        .foregroundColor(colorScheme == .dark ? .white.opacity(0.5) : DesignSystem.Colors.gray60)
                }
            }
            .padding(.leading, 12)
            
            Spacer()
        }
        .frame(height: bubbleSize + 16)
        .position(x: UIScreen.main.bounds.width / 2 - 16, y: yPosition)
        .onAppear {
            withAnimation(.spring(response: 0.5, dampingFraction: 0.7)) {
                bubbleScale = 1.0
            }
            
            guard !reduceMotion else { return }
            withAnimation(.easeInOut(duration: 1.5).repeatForever(autoreverses: true)) {
                rippleScale = 1.3
                rippleOpacity = 0.0
            }
        }
        .accessibilityElement(children: .combine)
        .accessibilityLabel(event.accessibilityDescription)
        .accessibilityHint("Double tap to view details")
        .accessibilityAddTraits(.isButton)
    }
    
    // MARK: - Event Icon
    
    @ViewBuilder
    private var eventIcon: some View {
        switch event.type {
        case .glucose(let value, _):
            if value < 70 {
                Image(systemName: "arrow.down.circle.fill")
            } else if value > 180 {
                Image(systemName: "arrow.up.circle.fill")
            } else {
                Image(systemName: "checkmark.circle.fill")
            }
        case .meal(_, let type):
            Image(systemName: type.icon)
        case .medication:
            Image(systemName: "pills.fill")
        case .exercise:
            Image(systemName: "figure.run")
        }
    }
    
    private var eventLabelTitle: String {
        switch event.type {
        case .glucose(let value, _):
            return "\(value) mg/dL"
        case .meal(let name, _):
            return name
        case .medication(let name, _, _):
            return name
        case .exercise(let type, _):
            return type
        }
    }
    
    private var eventLabelSubtitle: String? {
        switch event.type {
        case .glucose(let value, let context):
            return "\(context.shortLabel) • \(GlucoseRange.label(for: value))"
        case .meal(_, let type):
            return type.rawValue
        case .medication(_, let dosage, let unit):
            return "\(dosage) \(unit)"
        case .exercise(_, let duration):
            return "\(duration) min"
        }
    }
    
    private func triggerHaptic() {
        if event.type.isCritical {
            let generator = UINotificationFeedbackGenerator()
            generator.notificationOccurred(.warning)
        } else {
            let generator = UIImpactFeedbackGenerator(style: .light)
            generator.impactOccurred()
        }
    }
}

// MARK: - Current Time Indicator View

struct CurrentTimeIndicatorView: View {
    let events: [TimelineEvent]
    let padding: CGFloat
    let eventSpacing: CGFloat
    let riverCenterX: CGFloat
    
    @Environment(\.colorScheme) var colorScheme
    @Environment(\.accessibilityReduceMotion) var reduceMotion
    
    @State private var glowOpacity: Double = 0.6
    @State private var pulseScale: CGFloat = 1.0
    
    var body: some View {
        let yPosition = calculateYPosition()
        
        HStack(spacing: 6) {
            Text("Now")
                .font(.system(size: 11, weight: .bold, design: .rounded))
                .foregroundColor(colorScheme == .dark ? .white.opacity(0.7) : DesignSystem.Colors.gray80)
            
            Image(systemName: "arrow.right")
                .font(.system(size: 9, weight: .bold))
                .foregroundColor(DesignSystem.Colors.brandPrimary)
            
            ZStack {
                Circle()
                    .fill(DesignSystem.Colors.brandPrimary.opacity(glowOpacity * 0.3))
                    .frame(width: 20, height: 20)
                    .scaleEffect(pulseScale)
                
                Circle()
                    .fill(DesignSystem.Colors.brandPrimary)
                    .frame(width: 10, height: 10)
                    .shadow(color: DesignSystem.Colors.brandPrimary.opacity(glowOpacity), radius: 5)
            }
        }
        .position(x: riverCenterX - 20, y: yPosition)
        .onAppear {
            guard !reduceMotion else { return }
            withAnimation(.easeInOut(duration: 1.5).repeatForever(autoreverses: true)) {
                glowOpacity = 1.0
                pulseScale = 1.4
            }
        }
        .accessibilityLabel("Current time indicator")
    }
    
    private func calculateYPosition() -> CGFloat {
        guard let lastEvent = events.last else {
            return padding + CGFloat(events.count) * eventSpacing
        }
        
        let lastEventY = padding + CGFloat(events.count - 1) * eventSpacing
        return lastEventY + eventSpacing * 0.6
    }
}

// MARK: - Preview

#Preview {
    let manager = TimelineDataManager()
    
    return TimelineRiverView(
        events: manager.todayEvents,
        stability: 0.1,
        onEventTap: { event in
            print("Tapped: \(event.type.label)")
        }
    )
    .frame(height: 550)
    .padding()
    .background(DesignSystem.Colors.appBackground)
}
