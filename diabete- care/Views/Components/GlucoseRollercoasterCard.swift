//
//  GlucoseRollercoasterCard.swift
//  diabete- care
//
//  3D Glucose Rollercoaster Terrain Visualization
//  Transforms glucose data into an immersive 3D track experience
//
//  Features:
//  - 3D perspective rollercoaster track
//  - Color-coded segments (green/yellow/red)
//  - Interactive rotation and zoom
//  - Peak/valley detection and annotation
//  - Animated "ride" through the data
//  - Target zone platform visualization
//  - Glow effects on danger zones
//  - Glassmorphic card design
//
//  Technical Implementation:
//  - SwiftUI Canvas for track rendering
//  - rotation3DEffect for perspective
//  - Core Animation for smooth transitions
//  - Gesture recognizers for interaction
//

import SwiftUI
import CoreGraphics

// MARK: - Rollercoaster Data Point

struct RollercoasterPoint: Identifiable {
    let id = UUID()
    let time: Date
    let glucose: Int
    let normalizedX: CGFloat  // 0-1 position on track
    let normalizedY: CGFloat  // 0-1 height (inverted for visual)
    let isPeak: Bool
    let isValley: Bool
    let riskLevel: GlucoseRiskLevel
}

enum GlucoseRiskLevel {
    case veryLow    // <54
    case low        // 54-69
    case inRange    // 70-180
    case high       // 181-250
    case veryHigh   // >250
    
    var color: Color {
        switch self {
        case .veryLow: return DesignSystem.Colors.glucoseVeryLow
        case .low: return DesignSystem.Colors.glucoseLow
        case .inRange: return DesignSystem.Colors.glucoseInRange
        case .high: return DesignSystem.Colors.glucoseHigh
        case .veryHigh: return DesignSystem.Colors.glucoseVeryHigh
        }
    }
    
    var glowIntensity: Double {
        switch self {
        case .veryLow, .veryHigh: return 0.8
        case .low, .high: return 0.4
        case .inRange: return 0.0
        }
    }
    
    static func from(glucose: Int) -> GlucoseRiskLevel {
        switch glucose {
        case ..<54: return .veryLow
        case 54..<70: return .low
        case 70...180: return .inRange
        case 181...250: return .high
        default: return .veryHigh
        }
    }
}

// MARK: - Glucose Rollercoaster Card

struct GlucoseRollercoasterCard: View {
    let readings: [GlucoseReading]
    
    // View State
    @State private var rotationX: Double = 15  // Tilt angle
    @State private var rotationY: Double = 0   // Side rotation
    @State private var scale: CGFloat = 1.0
    @State private var showRide: Bool = false
    @State private var rideProgress: CGFloat = 0
    @State private var selectedPoint: RollercoasterPoint?
    @State private var animateTrack: Bool = false
    @State private var glowPhase: Double = 0
    @State private var showDetailSheet: Bool = false
    
    @Environment(\.colorScheme) var colorScheme
    
    // Processed data
    private var rollercoasterData: [RollercoasterPoint] {
        processReadings()
    }
    
    private var peakCount: Int {
        rollercoasterData.filter { $0.isPeak }.count
    }
    
    private var highestPeak: RollercoasterPoint? {
        rollercoasterData.filter { $0.isPeak }.max(by: { $0.glucose < $1.glucose })
    }
    
    private var lowestValley: RollercoasterPoint? {
        rollercoasterData.filter { $0.isValley }.min(by: { $0.glucose < $1.glucose })
    }
    
    var body: some View {
        VStack(spacing: 0) {
            // Header
            cardHeader
            
            // 3D Rollercoaster View
            rollercoasterView
            
            // Stats Summary
            statsSummary
            
            // Ride Button
            rideButton
        }
        .padding(16)
        .background(cardBackground)
        .onAppear {
            withAnimation(.easeOut(duration: 1.0)) {
                animateTrack = true
            }
            startGlowAnimation()
        }
        .sheet(isPresented: $showDetailSheet) {
            RollercoasterDetailSheet(
                data: rollercoasterData,
                highestPeak: highestPeak,
                lowestValley: lowestValley
            )
            .presentationDetents([.medium, .large])
            .presentationDragIndicator(.visible)
        }
    }
    
    // MARK: - Header
    
    private var cardHeader: some View {
        HStack {
            VStack(alignment: .leading, spacing: DesignSystem.Spacing.labelValueSpacing) {
                HStack(spacing: DesignSystem.Spacing.sm) {
                    Image(systemName: "figure.roller.coaster")
                        .font(.system(size: 18))
                        .foregroundColor(DesignSystem.Colors.purple)
                    
                    Text("Glucose Journey")
                        .font(DesignSystem.Typography.cardTitle)
                        .foregroundColor(DesignSystem.Colors.textPrimary)
                }
                
                Text("3D Rollercoaster View")
                    .font(DesignSystem.Typography.cardSubtitle)
                    .foregroundColor(DesignSystem.Colors.textSecondary)
            }
            
            Spacer()
            
            // 3D Badge
            Button(action: { showDetailSheet = true }) {
                HStack(spacing: DesignSystem.Spacing.xs) {
                    Image(systemName: "cube.fill")
                        .font(.system(size: 10))
                    
                    Text("3D")
                        .font(DesignSystem.Typography.badgeText)
                }
                .foregroundColor(DesignSystem.Colors.purple)
                .padding(.horizontal, 10)
                .padding(.vertical, 5)
                .background(
                    Capsule()
                        .fill(DesignSystem.Colors.purple.opacity(0.15))
                )
            }
        }
        .padding(.bottom, DesignSystem.Spacing.md)
    }
    
    // MARK: - 3D Rollercoaster View
    
    private var rollercoasterView: some View {
        GeometryReader { geometry in
            let width = geometry.size.width
            let height: CGFloat = 200
            
            ZStack {
                // Background gradient for depth
                RoundedRectangle(cornerRadius: DesignSystem.CornerRadius.large)
                    .fill(DesignSystem.Colors.cardInner)
                
                // Target Zone Platform
                targetZonePlatform(width: width, height: height)
                
                // Main Track
                Canvas { context, size in
                    drawRollercoasterTrack(context: context, size: size)
                }
                .frame(width: width, height: height)
                
                // Peak/Valley Markers
                peakValleyMarkers(width: width, height: height)
                
                // Ride Marker (animated)
                if showRide {
                    rideMarker(width: width, height: height)
                }
                
                // Interaction overlay
                interactionOverlay
            }
            .frame(height: height)
            .rotation3DEffect(
                .degrees(rotationX),
                axis: (x: 1, y: 0, z: 0),
                perspective: 0.5
            )
            .rotation3DEffect(
                .degrees(rotationY),
                axis: (x: 0, y: 1, z: 0),
                perspective: 0.5
            )
            .scaleEffect(scale)
            .gesture(dragGesture)
            .gesture(magnificationGesture)
            .animation(.spring(response: 0.4, dampingFraction: 0.7), value: rotationX)
            .animation(.spring(response: 0.4, dampingFraction: 0.7), value: rotationY)
            .animation(.spring(response: 0.3, dampingFraction: 0.8), value: scale)
        }
        .frame(height: 220)
        .padding(.bottom, 12)
    }
    
    // MARK: - Target Zone Platform
    
    private func targetZonePlatform(width: CGFloat, height: CGFloat) -> some View {
        let targetTop = height * 0.3  // 180 mg/dL position
        let targetBottom = height * 0.7  // 70 mg/dL position
        let platformHeight = targetBottom - targetTop
        
        return ZStack {
            // Platform base
            RoundedRectangle(cornerRadius: 4)
                .fill(
                    LinearGradient(
                        colors: [
                            DesignSystem.Colors.glucoseInRange.opacity(0.15),
                            DesignSystem.Colors.glucoseInRange.opacity(0.05)
                        ],
                        startPoint: .top,
                        endPoint: .bottom
                    )
                )
                .frame(width: width - 32, height: platformHeight)
                .position(x: width / 2, y: targetTop + platformHeight / 2)
            
            // Platform edges
            Rectangle()
                .fill(DesignSystem.Colors.glucoseInRange.opacity(0.3))
                .frame(width: width - 32, height: 2)
                .position(x: width / 2, y: targetTop)
            
            Rectangle()
                .fill(DesignSystem.Colors.glucoseInRange.opacity(0.3))
                .frame(width: width - 32, height: 2)
                .position(x: width / 2, y: targetBottom)
            
            // Target zone label
            Text("Target Zone")
                .font(DesignSystem.Typography.chartLabel)
                .foregroundColor(DesignSystem.Colors.glucoseInRange.opacity(0.6))
                .position(x: 50, y: targetTop + platformHeight / 2)
        }
    }
    
    // MARK: - Draw Rollercoaster Track
    
    private func drawRollercoasterTrack(context: GraphicsContext, size: CGSize) {
        guard rollercoasterData.count >= 2 else { return }
        
        let trackWidth: CGFloat = 8
        let padding: CGFloat = 16
        let drawWidth = size.width - padding * 2
        let drawHeight = size.height - padding * 2
        
        // Create smooth path through points
        var mainPath = Path()
        var leftRailPath = Path()
        var rightRailPath = Path()
        
        let points = rollercoasterData.map { point -> CGPoint in
            CGPoint(
                x: padding + point.normalizedX * drawWidth,
                y: padding + point.normalizedY * drawHeight
            )
        }
        
        // Draw main track with Catmull-Rom spline
        if let firstPoint = points.first {
            mainPath.move(to: firstPoint)
            
            for i in 0..<points.count {
                let p0 = points[max(0, i - 1)]
                let p1 = points[i]
                let p2 = points[min(points.count - 1, i + 1)]
                let p3 = points[min(points.count - 1, i + 2)]
                
                if i < points.count - 1 {
                    let controlPoint1 = CGPoint(
                        x: p1.x + (p2.x - p0.x) / 6,
                        y: p1.y + (p2.y - p0.y) / 6
                    )
                    let controlPoint2 = CGPoint(
                        x: p2.x - (p3.x - p1.x) / 6,
                        y: p2.y - (p3.y - p1.y) / 6
                    )
                    mainPath.addCurve(to: p2, control1: controlPoint1, control2: controlPoint2)
                }
            }
        }
        
        // Draw track shadow (3D depth effect)
        var shadowPath = mainPath
        let shadowTransform = CGAffineTransform(translationX: 3, y: 5)
        shadowPath = shadowPath.applying(shadowTransform)
        
        context.stroke(
            shadowPath,
            with: .color(Color.black.opacity(0.2)),
            style: StrokeStyle(lineWidth: trackWidth + 4, lineCap: .round, lineJoin: .round)
        )
        
        // Draw track base (dark underside)
        context.stroke(
            mainPath,
            with: .color(colorScheme == .dark ? Color(red: 0.15, green: 0.15, blue: 0.20) : Color(red: 0.7, green: 0.7, blue: 0.75)),
            style: StrokeStyle(lineWidth: trackWidth + 2, lineCap: .round, lineJoin: .round)
        )
        
        // Draw colored track segments
        drawColoredTrackSegments(context: context, points: points, trackWidth: trackWidth, padding: padding, drawWidth: drawWidth, drawHeight: drawHeight)
        
        // Draw support pillars
        drawSupportPillars(context: context, points: points, size: size, padding: padding)
        
        // Draw track rails
        drawTrackRails(context: context, points: points, trackWidth: trackWidth)
    }
    
    private func drawColoredTrackSegments(context: GraphicsContext, points: [CGPoint], trackWidth: CGFloat, padding: CGFloat, drawWidth: CGFloat, drawHeight: CGFloat) {
        guard points.count >= 2 else { return }
        
        for i in 0..<points.count - 1 {
            let startPoint = points[i]
            let endPoint = points[i + 1]
            let dataPoint = rollercoasterData[i]
            
            var segmentPath = Path()
            segmentPath.move(to: startPoint)
            
            // Smooth curve to next point
            let midPoint = CGPoint(
                x: (startPoint.x + endPoint.x) / 2,
                y: (startPoint.y + endPoint.y) / 2
            )
            segmentPath.addQuadCurve(to: endPoint, control: midPoint)
            
            // Base color
            let baseColor = dataPoint.riskLevel.color
            
            // Draw segment with glow for danger zones
            if dataPoint.riskLevel.glowIntensity > 0 {
                // Glow effect
                let glowOpacity = dataPoint.riskLevel.glowIntensity * (0.5 + 0.5 * sin(glowPhase))
                context.stroke(
                    segmentPath,
                    with: .color(baseColor.opacity(glowOpacity)),
                    style: StrokeStyle(lineWidth: trackWidth + 8, lineCap: .round, lineJoin: .round)
                )
            }
            
            // Main track color
            context.stroke(
                segmentPath,
                with: .color(baseColor),
                style: StrokeStyle(lineWidth: trackWidth, lineCap: .round, lineJoin: .round)
            )
            
            // Track highlight (3D shine)
            context.stroke(
                segmentPath,
                with: .color(Color.white.opacity(0.3)),
                style: StrokeStyle(lineWidth: 2, lineCap: .round, lineJoin: .round)
            )
        }
    }
    
    private func drawSupportPillars(context: GraphicsContext, points: [CGPoint], size: CGSize, padding: CGFloat) {
        let pillarInterval = max(1, points.count / 8)
        let groundY = size.height - padding
        
        for i in stride(from: 0, to: points.count, by: pillarInterval) {
            let point = points[i]
            
            // Pillar shadow
            var shadowPath = Path()
            shadowPath.move(to: CGPoint(x: point.x + 2, y: point.y + 5))
            shadowPath.addLine(to: CGPoint(x: point.x + 2, y: groundY))
            
            context.stroke(
                shadowPath,
                with: .color(Color.black.opacity(0.15)),
                style: StrokeStyle(lineWidth: 6, lineCap: .round)
            )
            
            // Main pillar
            var pillarPath = Path()
            pillarPath.move(to: point)
            pillarPath.addLine(to: CGPoint(x: point.x, y: groundY))
            
            context.stroke(
                pillarPath,
                with: .linearGradient(
                    Gradient(colors: [
                        colorScheme == .dark ? Color(red: 0.3, green: 0.3, blue: 0.35) : Color(red: 0.6, green: 0.6, blue: 0.65),
                        colorScheme == .dark ? Color(red: 0.2, green: 0.2, blue: 0.25) : Color(red: 0.5, green: 0.5, blue: 0.55)
                    ]),
                    startPoint: point,
                    endPoint: CGPoint(x: point.x, y: groundY)
                ),
                style: StrokeStyle(lineWidth: 4, lineCap: .round)
            )
            
            // Pillar highlight
            context.stroke(
                pillarPath,
                with: .color(Color.white.opacity(0.2)),
                style: StrokeStyle(lineWidth: 1, lineCap: .round)
            )
        }
    }
    
    private func drawTrackRails(context: GraphicsContext, points: [CGPoint], trackWidth: CGFloat) {
        guard points.count >= 2 else { return }
        
        let railOffset: CGFloat = trackWidth / 2 - 1
        
        // Calculate offset points for rails
        for offset in [-railOffset, railOffset] {
            var railPath = Path()
            
            for i in 0..<points.count {
                let point = points[i]
                
                // Calculate perpendicular offset
                var normal: CGPoint
                if i == 0 {
                    let next = points[i + 1]
                    let dx = next.x - point.x
                    let dy = next.y - point.y
                    let length = sqrt(dx * dx + dy * dy)
                    normal = CGPoint(x: -dy / length * offset, y: dx / length * offset)
                } else if i == points.count - 1 {
                    let prev = points[i - 1]
                    let dx = point.x - prev.x
                    let dy = point.y - prev.y
                    let length = sqrt(dx * dx + dy * dy)
                    normal = CGPoint(x: -dy / length * offset, y: dx / length * offset)
                } else {
                    let prev = points[i - 1]
                    let next = points[i + 1]
                    let dx = next.x - prev.x
                    let dy = next.y - prev.y
                    let length = sqrt(dx * dx + dy * dy)
                    normal = CGPoint(x: -dy / length * offset, y: dx / length * offset)
                }
                
                let offsetPoint = CGPoint(x: point.x + normal.x, y: point.y + normal.y)
                
                if i == 0 {
                    railPath.move(to: offsetPoint)
                } else {
                    railPath.addLine(to: offsetPoint)
                }
            }
            
            context.stroke(
                railPath,
                with: .color(colorScheme == .dark ? Color(red: 0.4, green: 0.4, blue: 0.45) : Color(red: 0.5, green: 0.5, blue: 0.55)),
                style: StrokeStyle(lineWidth: 2, lineCap: .round, lineJoin: .round)
            )
        }
    }
    
    // MARK: - Peak/Valley Markers
    
    private func peakValleyMarkers(width: CGFloat, height: CGFloat) -> some View {
        let padding: CGFloat = 16
        let drawWidth = width - padding * 2
        let drawHeight = height - padding * 2
        
        return ZStack {
            ForEach(rollercoasterData.filter { $0.isPeak || $0.isValley }) { point in
                let x = padding + point.normalizedX * drawWidth
                let y = padding + point.normalizedY * drawHeight
                
                Button(action: {
                    selectedPoint = point
                    HapticManager.triggerLightImpact()
                }) {
                    VStack(spacing: 2) {
                        // Marker icon
                        ZStack {
                            Circle()
                                .fill(point.riskLevel.color)
                                .frame(width: 24, height: 24)
                                .shadow(color: point.riskLevel.color.opacity(0.5), radius: 4)
                            
                            Image(systemName: point.isPeak ? "arrow.up" : "arrow.down")
                                .font(.system(size: 10, weight: .bold))
                                .foregroundColor(.white)
                        }
                        
                        // Value label
                        Text("\(point.glucose)")
                            .font(.system(size: 9, weight: .bold))
                            .foregroundColor(colorScheme == .dark ? .white : DesignSystem.Colors.gray80)
                            .padding(.horizontal, 4)
                            .padding(.vertical, 2)
                            .background(
                                Capsule()
                                    .fill(colorScheme == .dark ? Color.black.opacity(0.6) : Color.white.opacity(0.9))
                            )
                    }
                }
                .position(x: x, y: y - 20)
            }
        }
    }
    
    // MARK: - Ride Marker
    
    private func rideMarker(width: CGFloat, height: CGFloat) -> some View {
        let padding: CGFloat = 16
        let drawWidth = width - padding * 2
        let drawHeight = height - padding * 2
        
        // Interpolate position along the track based on progress
        let (x, y, rotation) = interpolateTrackPosition(
            progress: rideProgress,
            padding: padding,
            drawWidth: drawWidth,
            drawHeight: drawHeight
        )
        
        return ZStack {
            // Glow trail
            Circle()
                .fill(
                    RadialGradient(
                        colors: [Color.white.opacity(0.8), Color.clear],
                        center: .center,
                        startRadius: 0,
                        endRadius: 20
                    )
                )
                .frame(width: 40, height: 40)
            
            // Cart icon - rotates based on track slope
            Image(systemName: "tram.fill")
                .font(.system(size: 20))
                .foregroundColor(Color(red: 0.69, green: 0.32, blue: 0.87))
                .shadow(color: Color(red: 0.69, green: 0.32, blue: 0.87).opacity(0.5), radius: 4)
                .rotationEffect(.degrees(rotation))
        }
        .position(x: x, y: y)
    }
    
    /// Interpolate position along the track with smooth curve following
    private func interpolateTrackPosition(progress: CGFloat, padding: CGFloat, drawWidth: CGFloat, drawHeight: CGFloat) -> (x: CGFloat, y: CGFloat, rotation: Double) {
        guard rollercoasterData.count >= 2 else {
            return (padding, padding + drawHeight / 2, 0)
        }
        
        // Calculate exact position between data points
        let totalSegments = CGFloat(rollercoasterData.count - 1)
        let exactIndex = progress * totalSegments
        let lowerIndex = Int(floor(exactIndex))
        let upperIndex = min(lowerIndex + 1, rollercoasterData.count - 1)
        let segmentProgress = exactIndex - CGFloat(lowerIndex)
        
        let point1 = rollercoasterData[max(0, lowerIndex)]
        let point2 = rollercoasterData[upperIndex]
        
        // Interpolate X and Y positions
        let x1 = padding + point1.normalizedX * drawWidth
        let y1 = padding + point1.normalizedY * drawHeight
        let x2 = padding + point2.normalizedX * drawWidth
        let y2 = padding + point2.normalizedY * drawHeight
        
        // Smooth interpolation using ease function
        let smoothProgress = smoothStep(segmentProgress)
        let x = x1 + (x2 - x1) * smoothProgress
        let y = y1 + (y2 - y1) * smoothProgress
        
        // Calculate rotation based on track slope
        let dx = x2 - x1
        let dy = y2 - y1
        let rotation = atan2(dy, dx) * 180 / .pi
        
        return (x, y, rotation)
    }
    
    /// Smooth step function for natural movement
    private func smoothStep(_ t: CGFloat) -> CGFloat {
        return t * t * (3 - 2 * t)
    }
    
    // MARK: - Interaction Overlay
    
    private var interactionOverlay: some View {
        Color.clear
            .contentShape(Rectangle())
            .onTapGesture { location in
                // Find nearest point
                if let nearest = findNearestPoint(at: location) {
                    selectedPoint = nearest
                    HapticManager.triggerLightImpact()
                }
            }
            .overlay(
                // Selected point popup
                Group {
                    if let point = selectedPoint {
                        selectedPointPopup(point: point)
                    }
                }
            )
    }
    
    private func selectedPointPopup(point: RollercoasterPoint) -> some View {
        VStack(spacing: 6) {
            HStack(spacing: 4) {
                Image(systemName: point.isPeak ? "arrow.up.circle.fill" : (point.isValley ? "arrow.down.circle.fill" : "circle.fill"))
                    .foregroundColor(point.riskLevel.color)
                
                Text("\(point.glucose) mg/dL")
                    .font(.system(size: 14, weight: .bold))
                    .foregroundColor(colorScheme == .dark ? .white : DesignSystem.Colors.gray80)
            }
            
            Text(formatTime(point.time))
                .font(.system(size: 11, weight: .medium))
                .foregroundColor(colorScheme == .dark ? .white.opacity(0.6) : DesignSystem.Colors.gray40)
            
            Button("Dismiss") {
                selectedPoint = nil
            }
            .font(.system(size: 10, weight: .semibold))
            .foregroundColor(Color(red: 0.08, green: 0.72, blue: 0.65))
        }
        .padding(12)
        .background(
            RoundedRectangle(cornerRadius: 12)
                .fill(colorScheme == .dark ? Color(red: 0.15, green: 0.15, blue: 0.18) : Color.white)
                .shadow(color: Color.black.opacity(0.2), radius: 8)
        )
        .transition(.scale.combined(with: .opacity))
    }
    
    // MARK: - Stats Summary
    
    private var statsSummary: some View {
        VStack(spacing: 8) {
            HStack(spacing: 16) {
                // Peak count
                statItem(
                    icon: "mountain.2.fill",
                    label: "Peaks",
                    value: "\(peakCount)",
                    color: Color(red: 1.0, green: 0.60, blue: 0.0)
                )
                
                Divider()
                    .frame(height: 30)
                
                // Highest peak
                if let peak = highestPeak {
                    statItem(
                        icon: "arrow.up.circle.fill",
                        label: "Highest",
                        value: "\(peak.glucose)",
                        color: peak.riskLevel.color
                    )
                }
                
                Divider()
                    .frame(height: 30)
                
                // Lowest valley
                if let valley = lowestValley {
                    statItem(
                        icon: "arrow.down.circle.fill",
                        label: "Lowest",
                        value: "\(valley.glucose)",
                        color: valley.riskLevel.color
                    )
                }
            }
            .padding(.horizontal, 12)
            .padding(.vertical, 10)
            .background(
                RoundedRectangle(cornerRadius: 12)
                    .fill(colorScheme == .dark ? Color.white.opacity(0.05) : Color.black.opacity(0.03))
            )
        }
        .padding(.bottom, 12)
    }
    
    private func statItem(icon: String, label: String, value: String, color: Color) -> some View {
        HStack(spacing: 8) {
            Image(systemName: icon)
                .font(.system(size: 14))
                .foregroundColor(color)
            
            VStack(alignment: .leading, spacing: 1) {
                Text(value)
                    .font(.system(size: 14, weight: .bold, design: .rounded))
                    .foregroundColor(colorScheme == .dark ? .white : DesignSystem.Colors.gray80)
                
                Text(label)
                    .font(.system(size: 9, weight: .medium))
                    .foregroundColor(colorScheme == .dark ? .white.opacity(0.5) : DesignSystem.Colors.gray40)
            }
        }
        .frame(maxWidth: .infinity)
    }
    
    // MARK: - Ride Button
    
    private var rideButton: some View {
        Button(action: startRide) {
            HStack(spacing: 8) {
                Image(systemName: showRide ? "stop.fill" : "play.fill")
                    .font(.system(size: 14))
                
                Text(showRide ? "Stop Ride" : "Ride the Coaster")
                    .font(.system(size: 14, weight: .semibold))
            }
            .foregroundColor(.white)
            .frame(maxWidth: .infinity)
            .padding(.vertical, 12)
            .background(
                RoundedRectangle(cornerRadius: 12)
                    .fill(
                        LinearGradient(
                            colors: [
                                Color(red: 0.69, green: 0.32, blue: 0.87),
                                Color(red: 0.55, green: 0.25, blue: 0.75)
                            ],
                            startPoint: .leading,
                            endPoint: .trailing
                        )
                    )
            )
        }
    }
    
    // MARK: - Gestures
    
    private var dragGesture: some Gesture {
        DragGesture()
            .onChanged { value in
                let sensitivity: Double = 0.3
                rotationY = Double(value.translation.width) * sensitivity
                rotationX = 15 + Double(value.translation.height) * sensitivity
                
                // Clamp values
                rotationX = min(max(rotationX, -30), 45)
                rotationY = min(max(rotationY, -30), 30)
            }
            .onEnded { _ in
                withAnimation(.spring(response: 0.5, dampingFraction: 0.7)) {
                    rotationX = 15
                    rotationY = 0
                }
            }
    }
    
    private var magnificationGesture: some Gesture {
        MagnificationGesture()
            .onChanged { value in
                scale = min(max(value, 0.5), 2.0)
            }
            .onEnded { _ in
                withAnimation(.spring(response: 0.3, dampingFraction: 0.8)) {
                    scale = 1.0
                }
            }
    }
    
    // MARK: - Background
    
    private var cardBackground: some View {
        RoundedRectangle(cornerRadius: 24)
            .fill(
                colorScheme == .dark
                    ? Color(red: 0.08, green: 0.08, blue: 0.10)
                    : Color.white
            )
            .overlay(
                RoundedRectangle(cornerRadius: 24)
                    .stroke(
                        LinearGradient(
                            colors: [
                                colorScheme == .dark ? Color.white.opacity(0.15) : Color.black.opacity(0.08),
                                colorScheme == .dark ? Color.white.opacity(0.05) : Color.black.opacity(0.02)
                            ],
                            startPoint: .topLeading,
                            endPoint: .bottomTrailing
                        ),
                        lineWidth: 1
                    )
            )
            .shadow(
                color: colorScheme == .dark ? Color.black.opacity(0.4) : Color.black.opacity(0.08),
                radius: 16,
                x: 0,
                y: 8
            )
    }
    
    // MARK: - Helper Functions
    
    private func processReadings() -> [RollercoasterPoint] {
        var sortedReadings = readings.isEmpty ? generateSampleReadings() : readings.sorted { $0.timestamp < $1.timestamp }
        
        guard !sortedReadings.isEmpty else { return [] }
        
        // Limit to last 24 readings to reduce clutter
        let maxPoints = 24
        if sortedReadings.count > maxPoints {
            // Downsample: keep first, last, and evenly spaced points in between
            sortedReadings = downsampleReadings(sortedReadings, to: maxPoints)
        }
        
        let minTime = sortedReadings.first!.timestamp.timeIntervalSince1970
        let maxTime = sortedReadings.last!.timestamp.timeIntervalSince1970
        let timeRange = max(maxTime - minTime, 1)
        
        let minGlucose = 40.0
        let maxGlucose = 300.0
        let glucoseRange = maxGlucose - minGlucose
        
        // Detect peaks and valleys
        var points: [RollercoasterPoint] = []
        
        for i in 0..<sortedReadings.count {
            let reading = sortedReadings[i]
            let normalizedX = CGFloat((reading.timestamp.timeIntervalSince1970 - minTime) / timeRange)
            let normalizedY = CGFloat((Double(reading.value) - minGlucose) / glucoseRange)
            let invertedY = 1 - normalizedY  // Invert for visual (higher glucose = higher on screen)
            
            var isPeak = false
            var isValley = false
            
            if i > 0 && i < sortedReadings.count - 1 {
                let prev = sortedReadings[i - 1].value
                let curr = reading.value
                let next = sortedReadings[i + 1].value
                
                isPeak = curr > prev && curr > next && curr > 150
                isValley = curr < prev && curr < next && curr < 100
            }
            
            points.append(RollercoasterPoint(
                time: reading.timestamp,
                glucose: reading.value,
                normalizedX: normalizedX,
                normalizedY: invertedY,
                isPeak: isPeak,
                isValley: isValley,
                riskLevel: GlucoseRiskLevel.from(glucose: reading.value)
            ))
        }
        
        return points
    }
    
    /// Downsample readings while preserving peaks and valleys
    private func downsampleReadings(_ readings: [GlucoseReading], to targetCount: Int) -> [GlucoseReading] {
        guard readings.count > targetCount else { return readings }
        
        var result: [GlucoseReading] = []
        
        // Always keep first reading
        result.append(readings.first!)
        
        // Find peaks and valleys to preserve
        var importantIndices = Set<Int>([0, readings.count - 1])
        for i in 1..<readings.count - 1 {
            let prev = readings[i - 1].value
            let curr = readings[i].value
            let next = readings[i + 1].value
            
            // Mark peaks and valleys as important
            if (curr > prev && curr > next) || (curr < prev && curr < next) {
                importantIndices.insert(i)
            }
        }
        
        // Calculate step size for remaining points
        let remainingSlots = targetCount - importantIndices.count
        let step = max(1, readings.count / max(1, remainingSlots))
        
        for i in stride(from: 0, to: readings.count, by: step) {
            if !importantIndices.contains(i) && result.count < targetCount - 1 {
                result.append(readings[i])
            }
        }
        
        // Add important points
        for i in importantIndices.sorted() where i != 0 && i != readings.count - 1 {
            if result.count < targetCount - 1 {
                result.append(readings[i])
            }
        }
        
        // Always keep last reading
        result.append(readings.last!)
        
        // Sort by timestamp
        return result.sorted { $0.timestamp < $1.timestamp }
    }
    
    private func generateSampleReadings() -> [GlucoseReading] {
        let calendar = Calendar.current
        let now = Date()
        var readings: [GlucoseReading] = []
        
        // Generate 24 hours of data with realistic patterns
        for hour in 0..<24 {
            let baseGlucose: Int
            let variability: Int
            
            switch hour {
            case 0...5:   // Night
                baseGlucose = 100
                variability = 15
            case 6...8:   // Dawn phenomenon
                baseGlucose = 140
                variability = 25
            case 9...11:  // Post-breakfast spike
                baseGlucose = 180
                variability = 40
            case 12...14: // Post-lunch
                baseGlucose = 160
                variability = 35
            case 15...17: // Afternoon dip
                baseGlucose = 90
                variability = 20
            case 18...20: // Post-dinner spike
                baseGlucose = 200
                variability = 45
            default:      // Evening
                baseGlucose = 130
                variability = 25
            }
            
            let timestamp = calendar.date(byAdding: .hour, value: -24 + hour, to: now)!
            let value = baseGlucose + Int.random(in: -variability...variability)
            
            readings.append(GlucoseReading(
                value: max(40, min(300, value)),
                mealContext: .fasting,
                timestamp: timestamp,
                notes: nil
            ))
        }
        
        return readings
    }
    
    private func findNearestPoint(at location: CGPoint) -> RollercoasterPoint? {
        // Simplified hit testing
        return nil
    }
    
    private func formatTime(_ date: Date) -> String {
        let formatter = DateFormatter()
        formatter.dateFormat = "h:mm a"
        return formatter.string(from: date)
    }
    
    private func startRide() {
        if showRide {
            showRide = false
            rideProgress = 0
        } else {
            showRide = true
            rideProgress = 0
            
            // Use easeInOut for more natural rollercoaster feel
            let duration = max(3.0, Double(rollercoasterData.count) * 0.3)
            withAnimation(.easeInOut(duration: duration)) {
                rideProgress = 1.0
            }
            
            DispatchQueue.main.asyncAfter(deadline: .now() + duration) {
                showRide = false
                rideProgress = 0
            }
        }
    }
    
    private func startGlowAnimation() {
        withAnimation(.easeInOut(duration: 1.5).repeatForever(autoreverses: true)) {
            glowPhase = .pi * 2
        }
    }
}

// MARK: - Rollercoaster Detail Sheet

struct RollercoasterDetailSheet: View {
    let data: [RollercoasterPoint]
    let highestPeak: RollercoasterPoint?
    let lowestValley: RollercoasterPoint?
    
    @Environment(\.colorScheme) var colorScheme
    @Environment(\.dismiss) var dismiss
    
    var body: some View {
        NavigationStack {
            ScrollView(showsIndicators: false) {
                VStack(spacing: 20) {
                    // Journey Summary
                    journeySummary
                    
                    // All Peaks
                    peaksSection
                    
                    // All Valleys
                    valleysSection
                    
                    // Tips
                    tipsSection
                }
                .padding(16)
            }
            .background(
                colorScheme == .dark
                    ? Color(red: 0.05, green: 0.05, blue: 0.07)
                    : Color(red: 0.96, green: 0.96, blue: 0.98)
            )
            .navigationTitle("Journey Details")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button("Done") { dismiss() }
                        .font(.system(size: 16, weight: .semibold))
                        .foregroundColor(Color(red: 0.08, green: 0.72, blue: 0.65))
                }
            }
        }
    }
    
    private var journeySummary: some View {
        VStack(spacing: 12) {
            HStack {
                Image(systemName: "figure.roller.coaster")
                    .font(.system(size: 24))
                    .foregroundColor(Color(red: 0.69, green: 0.32, blue: 0.87))
                
                VStack(alignment: .leading, spacing: 2) {
                    Text("Your Glucose Journey")
                        .font(.system(size: 16, weight: .semibold))
                        .foregroundColor(colorScheme == .dark ? .white : DesignSystem.Colors.gray80)
                    
                    Text("Last 24 Hours")
                        .font(.system(size: 12, weight: .medium))
                        .foregroundColor(colorScheme == .dark ? .white.opacity(0.6) : DesignSystem.Colors.gray40)
                }
                
                Spacer()
            }
            
            HStack(spacing: 16) {
                summaryItem(label: "Readings", value: "\(data.count)", icon: "chart.dots.scatter")
                summaryItem(label: "Peaks", value: "\(data.filter { $0.isPeak }.count)", icon: "arrow.up.circle")
                summaryItem(label: "Valleys", value: "\(data.filter { $0.isValley }.count)", icon: "arrow.down.circle")
            }
        }
        .padding(16)
        .background(
            RoundedRectangle(cornerRadius: 16)
                .fill(colorScheme == .dark ? Color.white.opacity(0.05) : Color.white)
        )
    }
    
    private func summaryItem(label: String, value: String, icon: String) -> some View {
        VStack(spacing: 4) {
            Image(systemName: icon)
                .font(.system(size: 16))
                .foregroundColor(Color(red: 0.69, green: 0.32, blue: 0.87))
            
            Text(value)
                .font(.system(size: 18, weight: .bold, design: .rounded))
                .foregroundColor(colorScheme == .dark ? .white : DesignSystem.Colors.gray80)
            
            Text(label)
                .font(.system(size: 10, weight: .medium))
                .foregroundColor(colorScheme == .dark ? .white.opacity(0.5) : DesignSystem.Colors.gray40)
        }
        .frame(maxWidth: .infinity)
    }
    
    private var peaksSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack {
                Image(systemName: "arrow.up.circle.fill")
                    .foregroundColor(Color(red: 1.0, green: 0.60, blue: 0.0))
                
                Text("Peaks (Highs)")
                    .font(.system(size: 14, weight: .semibold))
                    .foregroundColor(colorScheme == .dark ? .white : DesignSystem.Colors.gray80)
            }
            
            ForEach(data.filter { $0.isPeak }) { point in
                peakValleyRow(point: point, isPeak: true)
            }
            
            if data.filter({ $0.isPeak }).isEmpty {
                Text("No significant peaks detected")
                    .font(.system(size: 12, weight: .regular))
                    .foregroundColor(colorScheme == .dark ? .white.opacity(0.5) : DesignSystem.Colors.gray40)
            }
        }
        .padding(16)
        .background(
            RoundedRectangle(cornerRadius: 16)
                .fill(colorScheme == .dark ? Color.white.opacity(0.05) : Color.white)
        )
    }
    
    private var valleysSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack {
                Image(systemName: "arrow.down.circle.fill")
                    .foregroundColor(Color(red: 1.0, green: 0.23, blue: 0.19))
                
                Text("Valleys (Lows)")
                    .font(.system(size: 14, weight: .semibold))
                    .foregroundColor(colorScheme == .dark ? .white : DesignSystem.Colors.gray80)
            }
            
            ForEach(data.filter { $0.isValley }) { point in
                peakValleyRow(point: point, isPeak: false)
            }
            
            if data.filter({ $0.isValley }).isEmpty {
                Text("No significant valleys detected")
                    .font(.system(size: 12, weight: .regular))
                    .foregroundColor(colorScheme == .dark ? .white.opacity(0.5) : DesignSystem.Colors.gray40)
            }
        }
        .padding(16)
        .background(
            RoundedRectangle(cornerRadius: 16)
                .fill(colorScheme == .dark ? Color.white.opacity(0.05) : Color.white)
        )
    }
    
    private func peakValleyRow(point: RollercoasterPoint, isPeak: Bool) -> some View {
        HStack {
            Circle()
                .fill(point.riskLevel.color)
                .frame(width: 10, height: 10)
            
            Text("\(point.glucose) mg/dL")
                .font(.system(size: 13, weight: .semibold))
                .foregroundColor(colorScheme == .dark ? .white : DesignSystem.Colors.gray80)
            
            Spacer()
            
            Text(formatTime(point.time))
                .font(.system(size: 12, weight: .medium))
                .foregroundColor(colorScheme == .dark ? .white.opacity(0.5) : DesignSystem.Colors.gray40)
        }
        .padding(10)
        .background(
            RoundedRectangle(cornerRadius: 8)
                .fill(colorScheme == .dark ? Color.white.opacity(0.03) : Color.black.opacity(0.02))
        )
    }
    
    private func formatTime(_ date: Date) -> String {
        let formatter = DateFormatter()
        formatter.dateFormat = "h:mm a"
        return formatter.string(from: date)
    }
    
    private var tipsSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack {
                Image(systemName: "lightbulb.fill")
                    .foregroundColor(Color(red: 1.0, green: 0.80, blue: 0.0))
                
                Text("Smooth Your Ride")
                    .font(.system(size: 14, weight: .semibold))
                    .foregroundColor(colorScheme == .dark ? .white : DesignSystem.Colors.gray80)
            }
            
            VStack(alignment: .leading, spacing: 8) {
                tipRow("Pre-bolus 15-20 min before meals to reduce peaks")
                tipRow("Add protein/fiber to slow carb absorption")
                tipRow("Take a 10-min walk after meals")
                tipRow("Keep bedtime snack low-carb to avoid overnight spikes")
            }
        }
        .padding(16)
        .background(
            RoundedRectangle(cornerRadius: 16)
                .fill(Color(red: 1.0, green: 0.80, blue: 0.0).opacity(0.08))
        )
    }
    
    private func tipRow(_ text: String) -> some View {
        HStack(alignment: .top, spacing: 8) {
            Circle()
                .fill(Color(red: 0.08, green: 0.72, blue: 0.65))
                .frame(width: 6, height: 6)
                .padding(.top, 5)
            
            Text(text)
                .font(.system(size: 12, weight: .regular))
                .foregroundColor(colorScheme == .dark ? .white.opacity(0.7) : DesignSystem.Colors.gray60)
                .lineSpacing(4)
        }
    }
}

// MARK: - Previews

#Preview("Rollercoaster - Dark") {
    ScrollView {
        GlucoseRollercoasterCard(readings: [])
            .padding(16)
    }
    .background(Color(red: 0.05, green: 0.05, blue: 0.07))
    .preferredColorScheme(.dark)
}

#Preview("Rollercoaster - Light") {
    ScrollView {
        GlucoseRollercoasterCard(readings: [])
            .padding(16)
    }
    .background(Color(red: 0.96, green: 0.96, blue: 0.98))
    .preferredColorScheme(.light)
}
