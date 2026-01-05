//
//  MedicationComponents.swift
//  diabete- care
//
//  Reusable UI Components for Medication Management
//

import SwiftUI

// MARK: - Pill Shape View

struct PillShapeView: View {
    let shape: PillShape
    let size: CGFloat
    let isSelected: Bool
    let color: MedicationColor
    
    init(shape: PillShape, size: CGFloat = 48, isSelected: Bool = false, color: MedicationColor = .teal) {
        self.shape = shape
        self.size = size
        self.isSelected = isSelected
        self.color = color
    }
    
    var body: some View {
        ZStack {
            Circle()
                .fill(isSelected ? MedicationDesignSystem.Colors.brand5 : MedicationDesignSystem.Colors.gray5)
                .frame(width: size, height: size)
                .overlay(
                    Circle()
                        .stroke(
                            isSelected ? MedicationDesignSystem.Colors.brand50 : MedicationDesignSystem.Colors.blackTransparent16,
                            lineWidth: isSelected ? 1 : 0.75
                        )
                )
            
            pillContent
        }
    }
    
    @ViewBuilder
    private var pillContent: some View {
        switch shape {
        case .capsule:
            CapsulePillShape(size: size * 0.8, color: color)
        case .oval:
            OvalPillShape(size: size * 0.8, color: color)
        case .round:
            RoundPillShape(size: size * 0.6, color: color)
        case .triangle:
            TrianglePillShape(size: size * 0.65, color: color)
        case .rectangle:
            RectanglePillShape(size: size * 0.6, color: color)
        case .diamond:
            DiamondPillShape(size: size * 0.5, color: color)
        }
    }
}

// MARK: - Individual Pill Shapes with Dynamic Colors

struct CapsulePillShape: View {
    let size: CGFloat
    let color: MedicationColor
    
    var body: some View {
        ZStack {
            // Full capsule - left half with lighter shade
            Capsule()
                .fill(color.color.opacity(0.3))
                .frame(width: size, height: size * 0.37)
                .overlay(
                    Capsule()
                        .stroke(color.color.opacity(0.5), lineWidth: 1)
                )
                .shadow(color: .black.opacity(0.05), radius: 6, y: 3)
            
            // Right half (full color)
            HStack(spacing: 0) {
                Spacer()
                    .frame(width: size / 2)
                
                UnevenRoundedRectangle(
                    topLeadingRadius: 0,
                    bottomLeadingRadius: 0,
                    bottomTrailingRadius: size * 0.185,
                    topTrailingRadius: size * 0.185
                )
                .fill(color.color)
                .frame(width: size / 2, height: size * 0.37)
            }
            .frame(width: size)
        }
    }
}

struct OvalPillShape: View {
    let size: CGFloat
    let color: MedicationColor
    
    var body: some View {
        ZStack {
            // Oval shape (rotated)
            Ellipse()
                .fill(color.color.opacity(0.3))
                .frame(width: size * 0.73, height: size)
                .rotationEffect(.degrees(90))
                .overlay(
                    Ellipse()
                        .stroke(color.color.opacity(0.5), lineWidth: 1)
                        .rotationEffect(.degrees(90))
                )
                .shadow(color: .black.opacity(0.05), radius: 6, y: 3)
            
            // Dividing line
            Rectangle()
                .fill(color.color.opacity(0.5))
                .frame(width: 1, height: size * 0.73)
            
            // Right half shading
            HStack(spacing: 0) {
                Color.clear
                    .frame(width: size * 0.5)
                
                Ellipse()
                    .fill(color.color)
                    .frame(width: size * 0.5, height: size * 0.73)
                    .rotationEffect(.degrees(90))
                    .mask(
                        Rectangle()
                            .frame(width: size * 0.5, height: size)
                            .offset(x: size * 0.25)
                    )
            }
            .frame(width: size)
        }
    }
}

struct RoundPillShape: View {
    let size: CGFloat
    let color: MedicationColor
    
    var body: some View {
        ZStack {
            RoundedRectangle(cornerRadius: 3)
                .fill(color.color.opacity(0.3))
                .frame(width: size, height: size)
                .overlay(
                    RoundedRectangle(cornerRadius: 3)
                        .stroke(color.color.opacity(0.5), lineWidth: 1)
                )
                .shadow(color: .black.opacity(0.05), radius: 6, y: 3)
            
            // Dividing line
            Rectangle()
                .fill(color.color.opacity(0.5))
                .frame(width: 1, height: size)
            
            // Right half shading
            HStack(spacing: 0) {
                Color.clear
                    .frame(width: size / 2)
                
                UnevenRoundedRectangle(
                    topLeadingRadius: 0,
                    bottomLeadingRadius: 0,
                    bottomTrailingRadius: 3,
                    topTrailingRadius: 3
                )
                .fill(color.color)
                .frame(width: size / 2, height: size)
            }
            .frame(width: size)
        }
    }
}

struct TrianglePillShape: View {
    let size: CGFloat
    let color: MedicationColor
    
    var body: some View {
        ZStack {
            // Triangle shape
            MedicationTriangleShape()
                .fill(color.color.opacity(0.3))
                .frame(width: size, height: size * 0.87)
                .overlay(
                    MedicationTriangleShape()
                        .stroke(color.color.opacity(0.5), lineWidth: 1)
                )
                .shadow(color: .black.opacity(0.05), radius: 6, y: 3)
            
            // Dividing line (vertical center)
            Rectangle()
                .fill(color.color.opacity(0.5))
                .frame(width: 1, height: size * 0.7)
                .offset(y: size * 0.05)
            
            // Right half shading
            MedicationTriangleShape()
                .fill(color.color)
                .frame(width: size, height: size * 0.87)
                .mask(
                    Rectangle()
                        .frame(width: size / 2, height: size)
                        .offset(x: size / 4)
                )
        }
    }
}

struct RectanglePillShape: View {
    let size: CGFloat
    let color: MedicationColor
    
    var body: some View {
        ZStack {
            RoundedRectangle(cornerRadius: 1.5)
                .fill(color.color.opacity(0.3))
                .frame(width: size * 1.27, height: size * 0.37)
                .overlay(
                    RoundedRectangle(cornerRadius: 1.5)
                        .stroke(color.color.opacity(0.5), lineWidth: 1)
                )
                .shadow(color: .black.opacity(0.05), radius: 6, y: 3)
            
            // Dividing line
            Rectangle()
                .fill(color.color.opacity(0.5))
                .frame(width: 1, height: size * 0.37)
            
            // Right half shading
            HStack(spacing: 0) {
                Color.clear
                    .frame(width: size * 0.635)
                
                Rectangle()
                    .fill(color.color)
                    .frame(width: size * 0.635, height: size * 0.37)
            }
            .frame(width: size * 1.27)
        }
    }
}

struct DiamondPillShape: View {
    let size: CGFloat
    let color: MedicationColor
    
    var body: some View {
        ZStack {
            // Diamond shape (rotated square)
            MedicationDiamondShape()
                .fill(color.color.opacity(0.3))
                .frame(width: size, height: size * 1.5)
                .overlay(
                    MedicationDiamondShape()
                        .stroke(color.color.opacity(0.5), lineWidth: 1)
                )
                .shadow(color: .black.opacity(0.05), radius: 6, y: 3)
            
            // Dividing line
            Rectangle()
                .fill(color.color.opacity(0.5))
                .frame(width: 1, height: size * 1.5)
            
            // Right half shading
            MedicationDiamondShape()
                .fill(color.color)
                .frame(width: size, height: size * 1.5)
                .mask(
                    Rectangle()
                        .frame(width: size / 2, height: size * 1.5)
                        .offset(x: size / 4)
                )
        }
    }
}

// MARK: - Custom Shapes

struct MedicationTriangleShape: Shape {
    func path(in rect: CGRect) -> Path {
        var path = Path()
        path.move(to: CGPoint(x: rect.midX, y: rect.minY))
        path.addLine(to: CGPoint(x: rect.maxX, y: rect.maxY))
        path.addLine(to: CGPoint(x: rect.minX, y: rect.maxY))
        path.closeSubpath()
        return path
    }
}

struct MedicationDiamondShape: Shape {
    func path(in rect: CGRect) -> Path {
        var path = Path()
        path.move(to: CGPoint(x: rect.midX, y: rect.minY))
        path.addLine(to: CGPoint(x: rect.maxX, y: rect.midY))
        path.addLine(to: CGPoint(x: rect.midX, y: rect.maxY))
        path.addLine(to: CGPoint(x: rect.minX, y: rect.midY))
        path.closeSubpath()
        return path
    }
}

// MARK: - Medication Time of Day Enum

enum MedicationTimeOfDay: String, CaseIterable, Comparable {
    case morning = "Morning"
    case afternoon = "Afternoon"
    case evening = "Evening"
    case night = "Night"
    
    var icon: String {
        switch self {
        case .morning: return "sunrise.fill"
        case .afternoon: return "sun.max.fill"
        case .evening: return "sunset.fill"
        case .night: return "moon.fill"
        }
    }
    
    var color: Color {
        switch self {
        case .morning: return Color(hex: "F59E0B") // Amber
        case .afternoon: return Color(hex: "F97316") // Orange
        case .evening: return Color(hex: "8B5CF6") // Purple
        case .night: return Color(hex: "3B82F6") // Blue
        }
    }
    
    var timeRange: String {
        switch self {
        case .morning: return "6 AM - 12 PM"
        case .afternoon: return "12 PM - 5 PM"
        case .evening: return "5 PM - 9 PM"
        case .night: return "9 PM - 6 AM"
        }
    }
    
    var sortOrder: Int {
        switch self {
        case .morning: return 0
        case .afternoon: return 1
        case .evening: return 2
        case .night: return 3
        }
    }
    
    static func < (lhs: MedicationTimeOfDay, rhs: MedicationTimeOfDay) -> Bool {
        lhs.sortOrder < rhs.sortOrder
    }
    
    static func from(date: Date) -> MedicationTimeOfDay {
        let hour = Calendar.current.component(.hour, from: date)
        switch hour {
        case 6..<12: return .morning
        case 12..<17: return .afternoon
        case 17..<21: return .evening
        default: return .night
        }
    }
}

// MARK: - Medication Meal Context Enum

enum MedicationMealContext: String, CaseIterable {
    case beforeBreakfast = "Before Breakfast"
    case afterBreakfast = "After Breakfast"
    case beforeLunch = "Before Lunch"
    case afterLunch = "After Lunch"
    case beforeDinner = "Before Dinner"
    case afterDinner = "After Dinner"
    case withFood = "With Food"
    case emptyStomach = "Empty Stomach"
    case anytime = "Anytime"
    
    var shortName: String {
        switch self {
        case .beforeBreakfast: return "Before Breakfast"
        case .afterBreakfast: return "After Breakfast"
        case .beforeLunch: return "Before Lunch"
        case .afterLunch: return "After Lunch"
        case .beforeDinner: return "Before Dinner"
        case .afterDinner: return "After Dinner"
        case .withFood: return "With Food"
        case .emptyStomach: return "Empty Stomach"
        case .anytime: return "Anytime"
        }
    }
    
    var icon: String {
        switch self {
        case .beforeBreakfast, .afterBreakfast: return "cup.and.saucer.fill"
        case .beforeLunch, .afterLunch: return "fork.knife"
        case .beforeDinner, .afterDinner: return "moon.stars.fill"
        case .withFood: return "leaf.fill"
        case .emptyStomach: return "stomach"
        case .anytime: return "clock.fill"
        }
    }
}

// MARK: - Medication Card with Time Context

struct MedicationCard: View {
    let medication: Medication
    let onTaken: () -> Void
    let onSkipped: () -> Void
    
    private var timeOfDay: MedicationTimeOfDay {
        MedicationTimeOfDay.from(date: medication.scheduledTime)
    }
    
    private var mealContext: MedicationMealContext {
        // Determine meal context based on time
        let hour = Calendar.current.component(.hour, from: medication.scheduledTime)
        switch hour {
        case 6..<8: return .beforeBreakfast
        case 8..<10: return .afterBreakfast
        case 11..<13: return .beforeLunch
        case 13..<15: return .afterLunch
        case 17..<19: return .beforeDinner
        case 19..<21: return .afterDinner
        default: return .anytime
        }
    }
    
    var body: some View {
        VStack(alignment: .leading, spacing: MedicationDesignSystem.Spacing.xl) {
            // Time of Day Header
            HStack(spacing: MedicationDesignSystem.Spacing.sm) {
                Image(systemName: timeOfDay.icon)
                    .font(.system(size: 12, weight: .medium))
                    .foregroundColor(timeOfDay.color)
                
                Text(timeOfDay.rawValue)
                    .font(MedicationDesignSystem.Typography.textXsMedium)
                    .foregroundColor(timeOfDay.color)
                
                Spacer()
                
                Text(medication.formattedSchedule)
                    .font(MedicationDesignSystem.Typography.textXsMedium)
                    .foregroundColor(MedicationDesignSystem.Colors.textSecondary)
            }
            .padding(.horizontal, MedicationDesignSystem.Spacing.md)
            .padding(.vertical, MedicationDesignSystem.Spacing.sm)
            .background(timeOfDay.color.opacity(0.1))
            .clipShape(RoundedRectangle(cornerRadius: MedicationDesignSystem.CornerRadius.small))
            
            HStack(alignment: .top, spacing: MedicationDesignSystem.Spacing.lg) {
                PillShapeView(shape: medication.shape, size: 48, color: medication.color)
                
                VStack(alignment: .leading, spacing: MedicationDesignSystem.Spacing.md) {
                    Text(medication.displayName)
                        .font(MedicationDesignSystem.Typography.textSmBold)
                        .foregroundColor(MedicationDesignSystem.Colors.textPrimary)
                    
                    Text(medication.subtitle)
                        .font(MedicationDesignSystem.Typography.textSmRegular)
                        .foregroundColor(MedicationDesignSystem.Colors.textSecondary)
                    
                    HStack(spacing: MedicationDesignSystem.Spacing.sm) {
                        Text("\(medication.amount) \(medication.dosageUnit.displayName.lowercased())")
                            .font(MedicationDesignSystem.Typography.textSmSemiBold)
                            .foregroundColor(MedicationDesignSystem.Colors.brand50)
                        
                        Image(systemName: MedicationDesignSystem.Icons.forward)
                            .font(.system(size: 10, weight: .semibold))
                            .foregroundColor(MedicationDesignSystem.Colors.brand50)
                    }
                    
                    // Meal Context
                    HStack(spacing: MedicationDesignSystem.Spacing.md) {
                        Text(medication.dosage)
                            .font(MedicationDesignSystem.Typography.textXsRegular)
                            .foregroundColor(MedicationDesignSystem.Colors.textSecondary)
                        
                        Circle()
                            .fill(MedicationDesignSystem.Colors.gray30)
                            .frame(width: 4, height: 4)
                        
                        HStack(spacing: MedicationDesignSystem.Spacing.xs) {
                            Image(systemName: mealContext.icon)
                                .font(.system(size: 10))
                            Text(mealContext.shortName)
                        }
                        .font(MedicationDesignSystem.Typography.textXsRegular)
                        .foregroundColor(MedicationDesignSystem.Colors.textSecondary)
                    }
                }
                
                Spacer()
            }
            
            HStack(spacing: MedicationDesignSystem.Spacing.lg) {
                Button(action: onSkipped) {
                    Text("Skipped")
                        .medicationButton(.secondary)
                }
                .frame(maxWidth: .infinity)
                
                Button(action: onTaken) {
                    Text("Taken")
                        .medicationButton(.outline)
                }
                .frame(maxWidth: .infinity)
            }
        }
    }
}

// MARK: - Upcoming Medication Card

struct UpcomingMedicationCard: View {
    let medications: [Medication]
    let onSeeAll: () -> Void
    let onTaken: (Medication) -> Void
    let onSkipped: (Medication) -> Void
    
    var body: some View {
        VStack(alignment: .leading, spacing: MedicationDesignSystem.Spacing.lg) {
            MedicationSectionHeader(title: "Upcoming Medication", showSeeAll: true, onSeeAll: onSeeAll)
            
            VStack(spacing: MedicationDesignSystem.Spacing.xxxl) {
                ForEach(Array(medications.prefix(2).enumerated()), id: \.element.id) { index, medication in
                    MedicationCard(
                        medication: medication,
                        onTaken: { onTaken(medication) },
                        onSkipped: { onSkipped(medication) }
                    )
                    
                    if index < min(medications.count, 2) - 1 {
                        Divider()
                            .background(MedicationDesignSystem.Colors.gray20)
                    }
                }
            }
            .padding(MedicationDesignSystem.Spacing.xl)
            .bevelCard()
        }
    }
}

// MARK: - Medication Reminder Row

struct MedicationReminderRow: View {
    let medication: Medication
    @Binding var isEnabled: Bool
    
    var body: some View {
        HStack(spacing: MedicationDesignSystem.Spacing.xl) {
            HStack(spacing: MedicationDesignSystem.Spacing.md) {
                PillShapeView(shape: medication.shape, size: 40, color: medication.color)
                
                VStack(alignment: .leading, spacing: MedicationDesignSystem.Spacing.xs) {
                    Text("\(medication.displayName) \(medication.dosage)")
                        .font(MedicationDesignSystem.Typography.textSmSemiBold)
                        .foregroundColor(MedicationDesignSystem.Colors.textPrimary)
                    
                    Text(medication.formattedDays + ", " + medication.formattedSchedule)
                        .font(MedicationDesignSystem.Typography.textXsRegular)
                        .foregroundColor(MedicationDesignSystem.Colors.textSecondary)
                }
            }
            
            Spacer()
            
            MedicationToggle(isOn: $isEnabled)
        }
    }
}

// MARK: - Drug Database Row

struct DrugDatabaseRow: View {
    let drug: DrugDatabaseItem
    let rank: Int?
    let onTap: () -> Void
    
    var body: some View {
        Button(action: onTap) {
            HStack(spacing: MedicationDesignSystem.Spacing.lg) {
                if let rank = rank {
                    ZStack {
                        PillShapeView(shape: drug.shape, size: 48)
                        
                        Circle()
                            .fill(MedicationDesignSystem.Colors.brand50)
                            .frame(width: 20, height: 20)
                            .offset(x: -20, y: -14)
                            .overlay(
                                Text("\(rank)")
                                    .font(MedicationDesignSystem.Typography.textXsMedium)
                                    .foregroundColor(.white)
                                    .offset(x: -20, y: -14)
                            )
                    }
                } else {
                    PillShapeView(shape: drug.shape, size: 48)
                }
                
                VStack(alignment: .leading, spacing: MedicationDesignSystem.Spacing.xs) {
                    Text(drug.name)
                        .font(MedicationDesignSystem.Typography.textMdBold)
                        .foregroundColor(MedicationDesignSystem.Colors.textPrimary)
                    
                    HStack(spacing: MedicationDesignSystem.Spacing.sm) {
                        Text(drug.brandName)
                            .font(MedicationDesignSystem.Typography.textSmMedium)
                            .foregroundColor(MedicationDesignSystem.Colors.textSecondary)
                        
                        Circle()
                            .fill(MedicationDesignSystem.Colors.gray30)
                            .frame(width: 4, height: 4)
                        
                        Text("Tablet")
                            .font(MedicationDesignSystem.Typography.textSmMedium)
                            .foregroundColor(MedicationDesignSystem.Colors.textSecondary)
                    }
                    
                    Text(drug.description)
                        .font(MedicationDesignSystem.Typography.textSmRegular)
                        .foregroundColor(MedicationDesignSystem.Colors.textSecondary)
                        .lineLimit(1)
                }
                
                Spacer()
                
                Image(systemName: MedicationDesignSystem.Icons.forward)
                    .font(.system(size: 16, weight: .medium))
                    .foregroundColor(MedicationDesignSystem.Colors.gray60)
            }
        }
        .buttonStyle(.plain)
    }
}

// MARK: - Quick Action Button

struct MedicationQuickActionButton: View {
    let icon: String
    let label: String
    let isActive: Bool
    let action: () -> Void
    
    var body: some View {
        Button(action: action) {
            VStack(spacing: MedicationDesignSystem.Spacing.sm) {
                Circle()
                    .fill(isActive ? MedicationDesignSystem.Colors.brand50 : MedicationDesignSystem.Colors.gray5)
                    .frame(width: 48, height: 48)
                    .overlay(
                        Circle()
                            .stroke(isActive ? Color.clear : MedicationDesignSystem.Colors.gray20, lineWidth: 1)
                    )
                    .overlay(
                        Image(systemName: icon)
                            .font(.system(size: 20, weight: .medium))
                            .foregroundColor(isActive ? .white : MedicationDesignSystem.Colors.textPrimary)
                    )
                
                Text(label)
                    .font(MedicationDesignSystem.Typography.textSmRegular)
                    .foregroundColor(MedicationDesignSystem.Colors.textSecondary)
            }
        }
        .buttonStyle(.plain)
    }
}

// MARK: - Medication Progress Dots

struct MedicationProgressDots: View {
    let total: Int
    let completed: Int
    
    var body: some View {
        LazyVGrid(columns: Array(repeating: GridItem(.fixed(12), spacing: 4), count: 4), spacing: 4) {
            ForEach(0..<total, id: \.self) { index in
                Circle()
                    .fill(index < completed ? MedicationDesignSystem.Colors.brand50 : MedicationDesignSystem.Colors.gray30)
                    .frame(width: 10, height: 10)
            }
        }
        .padding(8)
    }
}

// MARK: - Medication Stat Card

struct MedicationStatCard: View {
    let completed: Int
    let total: Int
    let medicationName: String
    
    var body: some View {
        HStack(spacing: MedicationDesignSystem.Spacing.lg) {
            MedicationProgressDots(total: total, completed: completed)
            
            VStack(alignment: .leading, spacing: MedicationDesignSystem.Spacing.sm) {
                Text("\(completed)/\(total)")
                    .font(MedicationDesignSystem.Typography.headingXsBold)
                    .foregroundColor(MedicationDesignSystem.Colors.textPrimary)
                
                Text(medicationName)
                    .font(MedicationDesignSystem.Typography.paragraphMd)
                    .foregroundColor(MedicationDesignSystem.Colors.textSecondary)
            }
        }
        .bevelCard()
    }
}

// MARK: - Day Selector

struct DaySelector: View {
    @Binding var selectedDays: [Weekday]
    
    var body: some View {
        HStack(spacing: 0) {
            ForEach(Weekday.allCases) { day in
                let isSelected = selectedDays.contains(day)
                
                Button(action: {
                    withAnimation(.spring(response: 0.3, dampingFraction: 0.7)) {
                        if isSelected {
                            selectedDays.removeAll { $0 == day }
                        } else {
                            selectedDays.append(day)
                        }
                    }
                }) {
                    Text(day.singleLetter)
                        .font(MedicationDesignSystem.Typography.textMdMedium)
                        .foregroundColor(MedicationDesignSystem.Colors.brand50)
                        .frame(width: 40, height: 40)
                        .background(MedicationDesignSystem.Colors.brand5)
                        .clipShape(Circle())
                        .overlay(
                            Circle()
                                .stroke(isSelected ? MedicationDesignSystem.Colors.brand50 : Color.clear, lineWidth: 1)
                        )
                }
                
                if day != .sunday {
                    Spacer()
                }
            }
        }
    }
}

// MARK: - Color Selector

struct ColorSelector: View {
    @Binding var selectedColor: MedicationColor
    
    var body: some View {
        HStack(spacing: MedicationDesignSystem.Spacing.sm) {
            ForEach(MedicationColor.allCases) { color in
                Button(action: {
                    withAnimation(.spring(response: 0.3, dampingFraction: 0.7)) {
                        selectedColor = color
                    }
                }) {
                    Circle()
                        .fill(color.color)
                        .frame(width: 28, height: 28)
                        .overlay(
                            Circle()
                                .stroke(
                                    selectedColor == color ? MedicationDesignSystem.Colors.brand50 : Color.clear,
                                    lineWidth: 2
                                )
                                .frame(width: 32, height: 32)
                        )
                }
            }
        }
    }
}

// MARK: - Shape Selector

struct ShapeSelector: View {
    @Binding var selectedShape: PillShape
    @Binding var selectedColor: MedicationColor
    
    var body: some View {
        HStack(spacing: MedicationDesignSystem.Spacing.lg) {
            ForEach(PillShape.allCases) { shape in
                Button(action: {
                    withAnimation(.spring(response: 0.3, dampingFraction: 0.7)) {
                        selectedShape = shape
                    }
                }) {
                    PillShapeView(shape: shape, size: 48, isSelected: selectedShape == shape, color: selectedColor)
                }
            }
        }
    }
}

// MARK: - Search Input

struct MedicationSearchInput: View {
    @Binding var text: String
    let placeholder: String
    var onSubmit: (() -> Void)? = nil
    
    var body: some View {
        HStack(spacing: MedicationDesignSystem.Spacing.md) {
            Image(systemName: MedicationDesignSystem.Icons.search)
                .font(.system(size: 16, weight: .medium))
                .foregroundColor(MedicationDesignSystem.Colors.gray60)
            
            TextField(placeholder, text: $text)
                .font(MedicationDesignSystem.Typography.textMdRegular)
                .foregroundColor(MedicationDesignSystem.Colors.textPrimary)
                .onSubmit { onSubmit?() }
            
            if !text.isEmpty {
                Button(action: { text = "" }) {
                    Image(systemName: "xmark.circle.fill")
                        .font(.system(size: 16))
                        .foregroundColor(MedicationDesignSystem.Colors.gray40)
                }
            }
        }
        .bevelCard()
    }
}

// MARK: - Badge

struct MedicationBadge: View {
    let text: String
    let style: BadgeStyle
    
    enum BadgeStyle {
        case outline
        case filled
    }
    
    var body: some View {
        HStack(spacing: MedicationDesignSystem.Spacing.xs) {
            Text(text)
                .font(MedicationDesignSystem.Typography.textXsMedium)
                .foregroundColor(style == .filled ? .white : MedicationDesignSystem.Colors.gray60)
            
            if style == .outline {
                Image(systemName: "xmark")
                    .font(.system(size: 8, weight: .medium))
                    .foregroundColor(MedicationDesignSystem.Colors.gray60)
            }
        }
        .padding(.horizontal, 8)
        .padding(.vertical, 4)
        .background(style == .filled ? MedicationDesignSystem.Colors.brand50 : Color.clear)
        .clipShape(RoundedRectangle(cornerRadius: 8))
        .overlay(
            RoundedRectangle(cornerRadius: 8)
                .stroke(style == .outline ? MedicationDesignSystem.Colors.gray30 : Color.clear, lineWidth: 1)
        )
    }
}

// MARK: - Category Filter Chip

struct CategoryFilterChip: View {
    let title: String
    let isSelected: Bool
    let action: () -> Void
    
    var body: some View {
        Button(action: action) {
            Text(title)
                .font(MedicationDesignSystem.Typography.textSmMedium)
                .foregroundColor(isSelected ? .white : MedicationDesignSystem.Colors.textSecondary)
                .padding(.horizontal, 16)
                .padding(.vertical, 8)
                .background(isSelected ? MedicationDesignSystem.Colors.brand50 : MedicationDesignSystem.Colors.gray5)
                .clipShape(RoundedRectangle(cornerRadius: MedicationDesignSystem.CornerRadius.pill))
                .overlay(
                    RoundedRectangle(cornerRadius: MedicationDesignSystem.CornerRadius.pill)
                        .stroke(isSelected ? Color.clear : MedicationDesignSystem.Colors.gray20, lineWidth: 1)
                )
        }
    }
}

// MARK: - List Item with Icon

struct MedicationListItem: View {
    let icon: String
    let iconBackground: Color
    let title: String
    var subtitle: String? = nil
    var showChevron: Bool = true
    var action: () -> Void
    
    var body: some View {
        Button(action: action) {
            HStack(spacing: MedicationDesignSystem.Spacing.lg) {
                Circle()
                    .fill(iconBackground)
                    .frame(width: 48, height: 48)
                    .overlay(
                        Circle()
                            .stroke(MedicationDesignSystem.Colors.brand20, lineWidth: 1)
                    )
                    .overlay(
                        Image(systemName: icon)
                            .font(.system(size: 20, weight: .medium))
                            .foregroundColor(MedicationDesignSystem.Colors.brand50)
                    )
                
                VStack(alignment: .leading, spacing: MedicationDesignSystem.Spacing.xs) {
                    Text(title)
                        .font(MedicationDesignSystem.Typography.textMdSemiBold)
                        .foregroundColor(MedicationDesignSystem.Colors.textPrimary)
                    
                    if let subtitle = subtitle {
                        Text(subtitle)
                            .font(MedicationDesignSystem.Typography.textSmRegular)
                            .foregroundColor(MedicationDesignSystem.Colors.textSecondary)
                    }
                }
                
                Spacer()
                
                if showChevron {
                    Image(systemName: MedicationDesignSystem.Icons.forward)
                        .font(.system(size: 16, weight: .medium))
                        .foregroundColor(MedicationDesignSystem.Colors.gray60)
                }
            }
            .padding(MedicationDesignSystem.Spacing.xl)
            .background(MedicationDesignSystem.Colors.gray5)
            .clipShape(RoundedRectangle(cornerRadius: MedicationDesignSystem.CornerRadius.xLarge))
            .overlay(
                RoundedRectangle(cornerRadius: MedicationDesignSystem.CornerRadius.xLarge)
                    .stroke(MedicationDesignSystem.Colors.gray20, lineWidth: 1)
            )
        }
        .buttonStyle(.plain)
    }
}

// MARK: - Preview

#Preview {
    ScrollView {
        VStack(spacing: 20) {
            // Pill Shapes with colors
            HStack(spacing: 12) {
                ForEach(PillShape.allCases) { shape in
                    PillShapeView(shape: shape, size: 48, color: .teal)
                }
            }
            
            // Colored shapes
            HStack(spacing: 12) {
                PillShapeView(shape: .capsule, size: 48, color: .rose)
                PillShapeView(shape: .oval, size: 48, color: .purple)
                PillShapeView(shape: .round, size: 48, color: .cyan)
                PillShapeView(shape: .triangle, size: 48, color: .amber)
            }
            
            // Search Input
            MedicationSearchInput(text: .constant(""), placeholder: "Search for a medication...")
            
            // Badges
            HStack {
                MedicationBadge(text: "Amoxicilin", style: .outline)
                MedicationBadge(text: "Active", style: .filled)
            }
            
            // Day Selector
            DaySelector(selectedDays: .constant([.monday, .wednesday, .friday]))
            
            // Color Selector
            ColorSelector(selectedColor: .constant(.teal))
            
            // List Item
            MedicationListItem(
                icon: "camera.viewfinder",
                iconBackground: MedicationDesignSystem.Colors.brand5,
                title: "Or scan with AI",
                action: {}
            )
        }
        .padding()
    }
}
