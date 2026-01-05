//
//  TimeSelectionDial.swift
//  diabete- care
//
//  Time Selection Dial for Glucose Logging
//  Apple Watch-inspired clock face with draggable hour/minute hands
//
//  Features:
//  - Elegant clock face design
//  - Draggable hour and minute hands
//  - AM/PM toggle
//  - Haptic feedback on time changes
//  - Glassmorphism styling
//

import SwiftUI
import CoreHaptics

// MARK: - Time Selection Dial View

struct TimeSelectionDial: View {
    @Binding var selectedTime: Date
    
    @State private var hourAngle: Double = 0
    @State private var minuteAngle: Double = 0
    @State private var isDraggingHour = false
    @State private var isDraggingMinute = false
    @State private var isAM = true
    @State private var glowIntensity: Double = 0.3
    
    @Environment(\.colorScheme) var colorScheme
    
    private let dialSize: CGFloat = 180
    private let accentColor = DesignSystem.Colors.teal
    
    private var calendar: Calendar { Calendar.current }
    
    private var hour: Int {
        let h = calendar.component(.hour, from: selectedTime)
        return h > 12 ? h - 12 : (h == 0 ? 12 : h)
    }
    
    private var minute: Int {
        calendar.component(.minute, from: selectedTime)
    }
    
    private var hour24: Int {
        calendar.component(.hour, from: selectedTime)
    }
    
    var body: some View {
        VStack(spacing: 16) {
            // Section Title
            HStack {
                Text("Measurement Time")
                    .font(.system(size: 14, weight: .semibold))
                    .foregroundColor(colorScheme == .dark ? .white.opacity(0.6) : DesignSystem.Colors.gray60)
                
                Spacer()
                
                // Current time button
                Button(action: setToNow) {
                    HStack(spacing: 4) {
                        Image(systemName: "clock.arrow.circlepath")
                            .font(.system(size: 12, weight: .medium))
                        Text("Now")
                            .font(.system(size: 12, weight: .medium))
                    }
                    .foregroundColor(accentColor)
                }
            }
            .padding(.horizontal, 4)
            
            HStack(spacing: 24) {
                // Clock dial
                ZStack {
                    // Background glow
                    Circle()
                        .fill(
                            RadialGradient(
                                colors: [
                                    accentColor.opacity(glowIntensity * 0.4),
                                    accentColor.opacity(glowIntensity * 0.15),
                                    Color.clear
                                ],
                                center: .center,
                                startRadius: dialSize * 0.2,
                                endRadius: dialSize * 0.6
                            )
                        )
                        .frame(width: dialSize * 1.2, height: dialSize * 1.2)
                        .blur(radius: 15)
                    
                    // Clock face
                    clockFace
                    
                    // Hour hand
                    hourHand
                    
                    // Minute hand
                    minuteHand
                    
                    // Center dot
                    Circle()
                        .fill(accentColor)
                        .frame(width: 12, height: 12)
                        .shadow(color: accentColor.opacity(0.5), radius: 4, x: 0, y: 0)
                }
                .frame(width: dialSize, height: dialSize)
                .gesture(clockDragGesture)
                
                // Time display and AM/PM toggle
                VStack(spacing: 16) {
                    // Digital time display
                    digitalTimeDisplay
                    
                    // AM/PM toggle
                    amPmToggle
                    
                    // Quick time buttons
                    quickTimeButtons
                }
            }
            .onAppear {
                updateAnglesFromTime()
                startGlowAnimation()
            }
            .onChange(of: selectedTime) { _, _ in
                updateAnglesFromTime()
            }
        }
    }
    
    // MARK: - Clock Face
    
    private var clockFace: some View {
        Canvas { context, size in
            let center = CGPoint(x: size.width / 2, y: size.height / 2)
            let radius = min(size.width, size.height) / 2 - 10
            
            // Outer circle
            let outerCircle = Path { path in
                path.addEllipse(in: CGRect(
                    x: center.x - radius,
                    y: center.y - radius,
                    width: radius * 2,
                    height: radius * 2
                ))
            }
            context.fill(
                outerCircle,
                with: .color(colorScheme == .dark ? Color(red: 0.1, green: 0.1, blue: 0.12) : Color.white)
            )
            context.stroke(
                outerCircle,
                with: .color(colorScheme == .dark ? Color.white.opacity(0.15) : Color.black.opacity(0.1)),
                lineWidth: 2
            )
            
            // Hour markers
            for hour in 1...12 {
                let angle = Double(hour) * 30 - 90 // 30 degrees per hour
                let angleRad = angle * .pi / 180
                
                let isMajor = hour % 3 == 0
                let innerRadius = radius - (isMajor ? 20 : 15)
                let outerRadius = radius - 8
                
                let innerPoint = CGPoint(
                    x: center.x + cos(angleRad) * innerRadius,
                    y: center.y + sin(angleRad) * innerRadius
                )
                let outerPoint = CGPoint(
                    x: center.x + cos(angleRad) * outerRadius,
                    y: center.y + sin(angleRad) * outerRadius
                )
                
                var tickPath = Path()
                tickPath.move(to: innerPoint)
                tickPath.addLine(to: outerPoint)
                
                context.stroke(
                    tickPath,
                    with: .color(colorScheme == .dark ? Color.white.opacity(isMajor ? 0.8 : 0.4) : Color.black.opacity(isMajor ? 0.6 : 0.3)),
                    lineWidth: isMajor ? 2 : 1
                )
                
                // Hour numbers for major markers
                if isMajor {
                    let labelRadius = radius - 32
                    let labelPoint = CGPoint(
                        x: center.x + cos(angleRad) * labelRadius,
                        y: center.y + sin(angleRad) * labelRadius
                    )
                    
                    let text = Text("\(hour)")
                        .font(.system(size: 14, weight: .semibold))
                        .foregroundColor(colorScheme == .dark ? Color.white.opacity(0.8) : Color.black.opacity(0.7))
                    
                    let resolvedText = context.resolve(text)
                    context.draw(resolvedText, at: labelPoint, anchor: .center)
                }
            }
            
            // Minute markers
            for minute in 0..<60 {
                if minute % 5 != 0 { // Skip hour positions
                    let angle = Double(minute) * 6 - 90 // 6 degrees per minute
                    let angleRad = angle * .pi / 180
                    
                    let dotRadius = radius - 10
                    let dotPoint = CGPoint(
                        x: center.x + cos(angleRad) * dotRadius,
                        y: center.y + sin(angleRad) * dotRadius
                    )
                    
                    let dotPath = Path { path in
                        path.addEllipse(in: CGRect(x: dotPoint.x - 1, y: dotPoint.y - 1, width: 2, height: 2))
                    }
                    
                    context.fill(
                        dotPath,
                        with: .color(colorScheme == .dark ? Color.white.opacity(0.2) : Color.black.opacity(0.15))
                    )
                }
            }
        }
        .frame(width: dialSize, height: dialSize)
    }
    
    // MARK: - Hour Hand
    
    private var hourHand: some View {
        let handLength = dialSize * 0.25
        
        return ZStack {
            // Shadow
            RoundedRectangle(cornerRadius: 3)
                .fill(Color.black.opacity(0.3))
                .frame(width: 6, height: handLength)
                .offset(y: -handLength / 2 + 2)
                .blur(radius: 2)
            
            // Hand
            RoundedRectangle(cornerRadius: 3)
                .fill(colorScheme == .dark ? Color.white : Color.black.opacity(0.8))
                .frame(width: 6, height: handLength)
                .offset(y: -handLength / 2)
        }
        .rotationEffect(.degrees(hourAngle))
    }
    
    // MARK: - Minute Hand
    
    private var minuteHand: some View {
        let handLength = dialSize * 0.38
        
        return ZStack {
            // Shadow
            RoundedRectangle(cornerRadius: 2)
                .fill(Color.black.opacity(0.3))
                .frame(width: 4, height: handLength)
                .offset(y: -handLength / 2 + 2)
                .blur(radius: 2)
            
            // Hand
            RoundedRectangle(cornerRadius: 2)
                .fill(accentColor)
                .frame(width: 4, height: handLength)
                .offset(y: -handLength / 2)
        }
        .rotationEffect(.degrees(minuteAngle))
    }
    
    // MARK: - Digital Time Display
    
    private var digitalTimeDisplay: some View {
        HStack(spacing: 2) {
            Text(String(format: "%02d", hour))
                .font(.system(size: 32, weight: .bold, design: .rounded))
            
            Text(":")
                .font(.system(size: 32, weight: .bold, design: .rounded))
                .opacity(0.6)
            
            Text(String(format: "%02d", minute))
                .font(.system(size: 32, weight: .bold, design: .rounded))
        }
        .foregroundColor(colorScheme == .dark ? .white : DesignSystem.Colors.gray80)
        .contentTransition(.numericText())
        .animation(.spring(response: 0.3), value: selectedTime)
    }
    
    // MARK: - AM/PM Toggle
    
    private var amPmToggle: some View {
        HStack(spacing: 0) {
            Button(action: { setAMPM(isAM: true) }) {
                Text("AM")
                    .font(.system(size: 14, weight: .semibold))
                    .foregroundColor(isAM ? .white : (colorScheme == .dark ? .white.opacity(0.5) : DesignSystem.Colors.gray60))
                    .frame(width: 50, height: 36)
                    .background(
                        RoundedRectangle(cornerRadius: 8)
                            .fill(isAM ? accentColor : Color.clear)
                    )
            }
            
            Button(action: { setAMPM(isAM: false) }) {
                Text("PM")
                    .font(.system(size: 14, weight: .semibold))
                    .foregroundColor(!isAM ? .white : (colorScheme == .dark ? .white.opacity(0.5) : DesignSystem.Colors.gray60))
                    .frame(width: 50, height: 36)
                    .background(
                        RoundedRectangle(cornerRadius: 8)
                            .fill(!isAM ? accentColor : Color.clear)
                    )
            }
        }
        .background(
            RoundedRectangle(cornerRadius: 10)
                .fill(colorScheme == .dark ? Color.white.opacity(0.1) : Color.black.opacity(0.05))
        )
    }
    
    // MARK: - Quick Time Buttons
    
    private var quickTimeButtons: some View {
        VStack(spacing: 8) {
            HStack(spacing: 8) {
                quickTimeButton(hour: 7, minute: 0, label: "7:00")
                quickTimeButton(hour: 8, minute: 30, label: "8:30")
            }
            HStack(spacing: 8) {
                quickTimeButton(hour: 12, minute: 30, label: "12:30")
                quickTimeButton(hour: 19, minute: 0, label: "7:00")
            }
        }
    }
    
    private func quickTimeButton(hour: Int, minute: Int, label: String) -> some View {
        Button(action: {
            setTime(hour: hour, minute: minute)
            triggerHaptic(.light)
        }) {
            Text(label)
                .font(.system(size: 11, weight: .medium))
                .foregroundColor(colorScheme == .dark ? .white.opacity(0.7) : DesignSystem.Colors.gray60)
                .frame(width: 48, height: 28)
                .background(
                    RoundedRectangle(cornerRadius: 6)
                        .fill(colorScheme == .dark ? Color.white.opacity(0.05) : Color.black.opacity(0.03))
                )
        }
    }
    
    // MARK: - Clock Drag Gesture
    
    private var clockDragGesture: some Gesture {
        DragGesture(minimumDistance: 0)
            .onChanged { value in
                let center = CGPoint(x: dialSize / 2, y: dialSize / 2)
                let dx = value.location.x - center.x
                let dy = value.location.y - center.y
                var angle = atan2(dy, dx) * 180 / .pi + 90
                if angle < 0 { angle += 360 }
                
                // Determine if dragging hour or minute based on distance from center
                let distance = sqrt(dx * dx + dy * dy)
                let isHourZone = distance < dialSize * 0.25
                
                if isHourZone || isDraggingHour {
                    if !isDraggingHour {
                        isDraggingHour = true
                        triggerHaptic(.light)
                    }
                    
                    // Update hour
                    let newHour = Int(angle / 30) % 12
                    let actualHour = newHour == 0 ? 12 : newHour
                    let hour24 = isAM ? (actualHour == 12 ? 0 : actualHour) : (actualHour == 12 ? 12 : actualHour + 12)
                    
                    if hour24 != self.hour24 {
                        updateTime(hour: hour24, minute: minute)
                        triggerHaptic(.light)
                    }
                } else {
                    if !isDraggingMinute {
                        isDraggingMinute = true
                        triggerHaptic(.light)
                    }
                    
                    // Update minute
                    let newMinute = Int(angle / 6) % 60
                    
                    if newMinute != minute {
                        updateTime(hour: hour24, minute: newMinute)
                        if newMinute % 5 == 0 {
                            triggerHaptic(.medium)
                        }
                    }
                }
            }
            .onEnded { _ in
                isDraggingHour = false
                isDraggingMinute = false
                triggerHaptic(.light)
            }
    }
    
    // MARK: - Helper Functions
    
    private func updateAnglesFromTime() {
        let h = hour
        let m = minute
        
        // Hour angle: 30 degrees per hour + 0.5 degrees per minute
        hourAngle = Double(h % 12) * 30 + Double(m) * 0.5
        
        // Minute angle: 6 degrees per minute
        minuteAngle = Double(m) * 6
        
        // Update AM/PM
        isAM = hour24 < 12
    }
    
    private func updateTime(hour: Int, minute: Int) {
        var components = calendar.dateComponents([.year, .month, .day], from: selectedTime)
        components.hour = hour
        components.minute = minute
        components.second = 0
        
        if let newDate = calendar.date(from: components) {
            selectedTime = newDate
        }
    }
    
    private func setTime(hour: Int, minute: Int) {
        updateTime(hour: hour, minute: minute)
    }
    
    private func setToNow() {
        selectedTime = Date()
        triggerHaptic(.medium)
    }
    
    private func setAMPM(isAM: Bool) {
        var newHour = hour
        if isAM && hour24 >= 12 {
            newHour = hour24 - 12
        } else if !isAM && hour24 < 12 {
            newHour = hour24 + 12
        }
        updateTime(hour: newHour, minute: minute)
        self.isAM = isAM
        triggerHaptic(.light)
    }
    
    private func triggerHaptic(_ style: UIImpactFeedbackGenerator.FeedbackStyle) {
        let generator = UIImpactFeedbackGenerator(style: style)
        generator.impactOccurred()
    }
    
    private func startGlowAnimation() {
        withAnimation(
            Animation
                .easeInOut(duration: 2.0)
                .repeatForever(autoreverses: true)
        ) {
            glowIntensity = 0.5
        }
    }
}

// MARK: - Preview

#Preview("Time Selection Dial") {
    ZStack {
        Color(red: 0.05, green: 0.05, blue: 0.07)
            .ignoresSafeArea()
        
        TimeSelectionDial(selectedTime: .constant(Date()))
            .padding()
    }
}

#Preview("Light Mode") {
    ZStack {
        Color(red: 0.96, green: 0.96, blue: 0.98)
            .ignoresSafeArea()
        
        TimeSelectionDial(selectedTime: .constant(Date()))
            .padding()
    }
    .preferredColorScheme(.light)
}

