//
//  NutritionComponents.swift
//  diabete- care
//
//  Reusable UI Components for Nutrition Module - Based on Nakafit Figma Design
//

import SwiftUI

// MARK: - Primary Button

struct NutritionPrimaryButton: View {
    let title: String
    let icon: String?
    let action: () -> Void
    
    init(_ title: String, icon: String? = nil, action: @escaping () -> Void) {
        self.title = title
        self.icon = icon
        self.action = action
    }
    
    var body: some View {
        Button(action: action) {
            HStack(spacing: NutritionDesign.Spacing.xs) {
                if let icon = icon {
                    Image(systemName: icon)
                        .font(.system(size: 16, weight: .semibold))
                }
                Text(title)
                    .font(NutritionDesign.Typography.bodyBold)
            }
            .foregroundColor(.white)
            .frame(maxWidth: .infinity)
            .frame(height: 52)
            .background(NutritionDesign.Colors.primary)
            .cornerRadius(NutritionDesign.Radius.md)
        }
        .buttonStyle(.plain)
    }
}

// MARK: - Secondary Button

struct NutritionSecondaryButton: View {
    let title: String
    let icon: String?
    let action: () -> Void
    
    init(_ title: String, icon: String? = nil, action: @escaping () -> Void) {
        self.title = title
        self.icon = icon
        self.action = action
    }
    
    var body: some View {
        Button(action: action) {
            HStack(spacing: NutritionDesign.Spacing.xs) {
                if let icon = icon {
                    Image(systemName: icon)
                        .font(.system(size: 16, weight: .semibold))
                }
                Text(title)
                    .font(NutritionDesign.Typography.bodyBold)
            }
            .foregroundColor(NutritionDesign.Colors.primary)
            .frame(maxWidth: .infinity)
            .frame(height: 52)
            .background(NutritionDesign.Colors.primary10)
            .cornerRadius(NutritionDesign.Radius.md)
        }
        .buttonStyle(.plain)
    }
}

// MARK: - Outline Button

struct NutritionOutlineButton: View {
    let title: String
    let icon: String?
    let action: () -> Void
    
    init(_ title: String, icon: String? = nil, action: @escaping () -> Void) {
        self.title = title
        self.icon = icon
        self.action = action
    }
    
    var body: some View {
        Button(action: action) {
            HStack(spacing: NutritionDesign.Spacing.xs) {
                if let icon = icon {
                    Image(systemName: icon)
                        .font(.system(size: 16, weight: .medium))
                }
                Text(title)
                    .font(NutritionDesign.Typography.subheadline)
            }
            .foregroundColor(NutritionDesign.Colors.textPrimary)
            .padding(.horizontal, NutritionDesign.Spacing.md)
            .frame(height: 44)
            .background(NutritionDesign.Colors.cardBackground)
            .overlay(
                RoundedRectangle(cornerRadius: NutritionDesign.Radius.md)
                    .stroke(NutritionDesign.Colors.border, lineWidth: 1)
            )
            .cornerRadius(NutritionDesign.Radius.md)
        }
        .buttonStyle(.plain)
    }
}

// MARK: - Icon Button

struct NutritionIconButton: View {
    let icon: String
    let size: CGFloat
    let action: () -> Void
    
    init(_ icon: String, size: CGFloat = 44, action: @escaping () -> Void) {
        self.icon = icon
        self.size = size
        self.action = action
    }
    
    var body: some View {
        Button(action: action) {
            Image(systemName: icon)
                .font(.system(size: size * 0.4, weight: .medium))
                .foregroundColor(NutritionDesign.Colors.textPrimary)
                .frame(width: size, height: size)
                .background(NutritionDesign.Colors.cardBackground)
                .clipShape(Circle())
                .shadow(color: Color.black.opacity(0.05), radius: 4, x: 0, y: 2)
        }
        .buttonStyle(.plain)
    }
}

// MARK: - Search Bar

struct NutritionSearchBar: View {
    @Binding var text: String
    let placeholder: String
    var onSubmit: (() -> Void)?
    
    var body: some View {
        HStack(spacing: NutritionDesign.Spacing.sm) {
            Image(systemName: NutritionDesign.Icons.search)
                .font(.system(size: 16))
                .foregroundColor(NutritionDesign.Colors.textTertiary)
            
            TextField(placeholder, text: $text)
                .font(NutritionDesign.Typography.body)
                .foregroundColor(NutritionDesign.Colors.textPrimary)
                .onSubmit {
                    onSubmit?()
                }
            
            if !text.isEmpty {
                Button(action: { text = "" }) {
                    Image(systemName: "xmark.circle.fill")
                        .font(.system(size: 16))
                        .foregroundColor(NutritionDesign.Colors.textTertiary)
                }
            }
        }
        .padding(.horizontal, NutritionDesign.Spacing.md)
        .frame(height: 48)
        .background(NutritionDesign.Colors.sectionBackground)
        .cornerRadius(NutritionDesign.Radius.md)
    }
}

// MARK: - Section Header

struct NutritionSectionHeader: View {
    let title: String
    var actionTitle: String? = nil
    var action: (() -> Void)? = nil
    
    var body: some View {
        HStack {
            Text(title)
                .font(NutritionDesign.Typography.headline)
                .foregroundColor(NutritionDesign.Colors.textPrimary)
            
            Spacer()
            
            if let actionTitle = actionTitle, let action = action {
                Button(action: action) {
                    Text(actionTitle)
                        .font(NutritionDesign.Typography.subheadline)
                        .foregroundColor(NutritionDesign.Colors.primary)
                }
            }
        }
    }
}

// MARK: - Meal Type Card

struct NutritionMealTypeCard: View {
    let mealType: NutritionMealType
    let calories: Int
    let isLogged: Bool
    let onTap: () -> Void
    let onAdd: () -> Void
    
    var body: some View {
        Button(action: onTap) {
            HStack(spacing: NutritionDesign.Spacing.md) {
                // Icon
                ZStack {
                    Circle()
                        .fill(mealType.color.opacity(0.15))
                        .frame(width: 48, height: 48)
                    
                    Image(systemName: mealType.icon)
                        .font(.system(size: 20))
                        .foregroundColor(mealType.color)
                }
                
                // Info
                VStack(alignment: .leading, spacing: 4) {
                    Text(mealType.rawValue)
                        .font(NutritionDesign.Typography.bodyBold)
                        .foregroundColor(NutritionDesign.Colors.textPrimary)
                    
                    Text(mealType.timeRange)
                        .font(NutritionDesign.Typography.caption1)
                        .foregroundColor(NutritionDesign.Colors.textSecondary)
                }
                
                Spacer()
                
                if isLogged {
                    VStack(alignment: .trailing, spacing: 4) {
                        Text("\(calories)")
                            .font(NutritionDesign.Typography.bodyBold)
                            .foregroundColor(NutritionDesign.Colors.textPrimary)
                        
                        Text("kCal")
                            .font(NutritionDesign.Typography.caption1)
                            .foregroundColor(NutritionDesign.Colors.textSecondary)
                    }
                } else {
                    Button(action: onAdd) {
                        Image(systemName: "plus")
                            .font(.system(size: 16, weight: .semibold))
                            .foregroundColor(NutritionDesign.Colors.textPrimary)
                            .frame(width: 40, height: 40)
                            .background(NutritionDesign.Colors.primary25)
                            .clipShape(Circle())
                    }
                    .buttonStyle(.plain)
                }
            }
            .bevelCard()
        }
        .buttonStyle(.plain)
    }
}

// MARK: - Food Item Card

struct FoodItemCard: View {
    let food: FoodItem
    let onTap: () -> Void
    
    var body: some View {
        Button(action: onTap) {
            HStack(spacing: NutritionDesign.Spacing.md) {
                // Food Image Placeholder
                FoodImagePlaceholder(size: 64, cornerRadius: NutritionDesign.Radius.sm)
                
                // Info
                VStack(alignment: .leading, spacing: 4) {
                    Text(food.name)
                        .font(NutritionDesign.Typography.bodyBold)
                        .foregroundColor(NutritionDesign.Colors.textPrimary)
                        .lineLimit(1)
                    
                    Text("\(food.calories) kCal • \(Int(food.servingSize))\(food.servingUnit)")
                        .font(NutritionDesign.Typography.caption1)
                        .foregroundColor(NutritionDesign.Colors.textSecondary)
                    
                    // Macro bar
                    MacroNutrientBar(
                        protein: food.protein,
                        carbs: food.carbs,
                        fat: food.fat,
                        height: 4
                    )
                    .frame(width: 100)
                }
                
                Spacer()
                
                Image(systemName: "chevron.right")
                    .font(.system(size: 14))
                    .foregroundColor(NutritionDesign.Colors.textTertiary)
            }
            .bevelCard()
        }
        .buttonStyle(.plain)
    }
}

// MARK: - Suggestion Card (Horizontal Scroll - NakaFit Style with Real Images)

struct SuggestionCard: View {
    let meal: SuggestedMeal
    let onTap: () -> Void
    
    private var mealImageName: String {
        let images = ["MealSalad", "MealShrimp", "MealChicken", "MealKeto"]
        return images[abs(meal.name.hashValue) % images.count]
    }
    
    var body: some View {
        Button(action: onTap) {
            VStack(alignment: .leading, spacing: 0) {
                // Real food image from assets
                ZStack(alignment: .topTrailing) {
                    Image(mealImageName)
                        .resizable()
                        .aspectRatio(contentMode: .fill)
                        .frame(width: 160, height: 120)
                        .clipped()
                    
                    // Calorie badge (purple gradient)
                    HStack(spacing: 4) {
                        Image(systemName: "flame.fill")
                            .font(.system(size: 10))
                        Text("\(meal.calories) kCal")
                            .font(.system(size: 11, weight: .semibold))
                    }
                    .foregroundColor(.white)
                    .padding(.horizontal, 10)
                    .padding(.vertical, 6)
                    .background(
                        LinearGradient(
                            colors: [NutritionDesign.Colors.primary, NutritionDesign.Colors.primaryLight],
                            startPoint: .leading,
                            endPoint: .trailing
                        )
                    )
                    .cornerRadius(16)
                    .padding(8)
                }
                
                // Info section
                VStack(alignment: .leading, spacing: 6) {
                    Text(meal.name)
                        .font(.system(size: 14, weight: .semibold))
                        .foregroundColor(NutritionDesign.Colors.textPrimary)
                        .lineLimit(2)
                        .multilineTextAlignment(.leading)
                    
                    HStack(spacing: 8) {
                        HStack(spacing: 4) {
                            Image(systemName: "clock")
                                .font(.system(size: 10))
                            Text("\(meal.prepTime) min")
                                .font(.system(size: 11))
                        }
                        .foregroundColor(NutritionDesign.Colors.textSecondary)
                        
                        if let firstTag = meal.tags.first {
                            Text(firstTag.rawValue)
                                .font(.system(size: 10, weight: .medium))
                                .foregroundColor(NutritionDesign.Colors.primary)
                                .padding(.horizontal, 8)
                                .padding(.vertical, 3)
                                .background(NutritionDesign.Colors.primary10)
                                .cornerRadius(8)
                        }
                    }
                }
                .padding(.horizontal, 10)
                .padding(.vertical, 10)
            }
            .frame(width: 160)
            .bevelCard()
        }
        .buttonStyle(.plain)
    }
}

// MARK: - Calorie Analysis Card (NakaFit Style with Fiber)

struct CalorieAnalysisCard: View {
    let consumed: Int
    let goal: Int
    let protein: Double
    let carbs: Double
    let fat: Double
    var fiber: Double = 0
    
    private var remaining: Int {
        max(0, goal - consumed)
    }
    
    private var progress: Double {
        guard goal > 0 else { return 0 }
        return min(Double(consumed) / Double(goal), 1.0)
    }
    
    var body: some View {
        VStack(spacing: NutritionDesign.Spacing.md) {
            // Header with icon
            HStack {
                HStack(spacing: 8) {
                    Image(systemName: "chart.pie.fill")
                        .font(.system(size: 16))
                        .foregroundColor(NutritionDesign.Colors.primary)
                    
                    Text("Calories Analysis")
                        .font(NutritionDesign.Typography.headline)
                        .foregroundColor(NutritionDesign.Colors.textPrimary)
                }
                Spacer()
                
                // Progress percentage badge
                Text("\(Int(progress * 100))%")
                    .font(NutritionDesign.Typography.caption1)
                    .foregroundColor(NutritionDesign.Colors.primary)
                    .padding(.horizontal, 10)
                    .padding(.vertical, 4)
                    .background(NutritionDesign.Colors.primary10)
                    .cornerRadius(NutritionDesign.Radius.full)
            }
            
            HStack(spacing: NutritionDesign.Spacing.lg) {
                // Enhanced Calorie ring
                ZStack {
                    // Background ring
                    Circle()
                        .stroke(NutritionDesign.Colors.border, lineWidth: 10)
                        .frame(width: 100, height: 100)
                    
                    // Progress ring with gradient
                    Circle()
                        .trim(from: 0, to: progress)
                        .stroke(
                            AngularGradient(
                                colors: [
                                    NutritionDesign.Colors.primary,
                                    NutritionDesign.Colors.primaryLight,
                                    NutritionDesign.Colors.primary
                                ],
                                center: .center
                            ),
                            style: StrokeStyle(lineWidth: 10, lineCap: .round)
                        )
                        .frame(width: 100, height: 100)
                        .rotationEffect(.degrees(-90))
                    
                    // Center content
                    VStack(spacing: 2) {
                        Text("\(consumed)")
                            .font(NutritionDesign.Typography.title3)
                            .foregroundColor(NutritionDesign.Colors.textPrimary)
                        
                        Text("kCal")
                            .font(NutritionDesign.Typography.caption2)
                            .foregroundColor(NutritionDesign.Colors.textSecondary)
                    }
                }
                
                // Macro breakdown with progress bars (including Fiber)
                VStack(alignment: .leading, spacing: 6) {
                    MacroProgressRow(name: "Protein", value: protein, goal: 50, unit: "g", color: NutritionDesign.Colors.protein)
                    MacroProgressRow(name: "Carbs", value: carbs, goal: 250, unit: "g", color: NutritionDesign.Colors.carbs)
                    MacroProgressRow(name: "Fat", value: fat, goal: 65, unit: "g", color: NutritionDesign.Colors.fat)
                    MacroProgressRow(name: "Fiber", value: fiber, goal: 25, unit: "g", color: NutritionDesign.Colors.fiber)
                }
                .frame(maxWidth: .infinity)
            }
            
            Divider()
                .background(NutritionDesign.Colors.border)
            
            // Remaining with visual indicator
            HStack {
                VStack(alignment: .leading, spacing: 2) {
                    Text("Remaining")
                        .font(NutritionDesign.Typography.caption1)
                        .foregroundColor(NutritionDesign.Colors.textSecondary)
                    
                    Text("of \(goal) kCal goal")
                        .font(NutritionDesign.Typography.caption2)
                        .foregroundColor(NutritionDesign.Colors.textTertiary)
                }
                
                Spacer()
                
                HStack(spacing: 4) {
                    Image(systemName: remaining > 0 ? "flame" : "checkmark.circle.fill")
                        .font(.system(size: 14))
                    Text("\(remaining) kCal")
                        .font(NutritionDesign.Typography.bodyBold)
                }
                .foregroundColor(remaining > 0 ? NutritionDesign.Colors.primary : NutritionDesign.Colors.success)
            }
        }
        .bevelCard()
    }
}

// MARK: - Macro Progress Row

struct MacroProgressRow: View {
    let name: String
    let value: Double
    let goal: Double
    let unit: String
    let color: Color
    
    private var progress: Double {
        guard goal > 0 else { return 0 }
        return min(value / goal, 1.0)
    }
    
    var body: some View {
        VStack(alignment: .leading, spacing: 4) {
            HStack {
                HStack(spacing: 4) {
                    Circle()
                        .fill(color)
                        .frame(width: 8, height: 8)
                    
                    Text(name)
                        .font(NutritionDesign.Typography.caption1)
                        .foregroundColor(NutritionDesign.Colors.textSecondary)
                }
                
                Spacer()
                
                Text("\(Int(value))\(unit)")
                    .font(NutritionDesign.Typography.footnoteBold)
                    .foregroundColor(NutritionDesign.Colors.textPrimary)
            }
            
            // Progress bar
            GeometryReader { geo in
                ZStack(alignment: .leading) {
                    RoundedRectangle(cornerRadius: 2)
                        .fill(color.opacity(0.2))
                        .frame(height: 4)
                    
                    RoundedRectangle(cornerRadius: 2)
                        .fill(color)
                        .frame(width: geo.size.width * progress, height: 4)
                }
            }
            .frame(height: 4)
        }
    }
}

struct MacroRow: View {
    let name: String
    let value: Double
    let unit: String
    let color: Color
    
    var body: some View {
        HStack(spacing: NutritionDesign.Spacing.xs) {
            Circle()
                .fill(color)
                .frame(width: 8, height: 8)
            
            Text(name)
                .font(NutritionDesign.Typography.caption1)
                .foregroundColor(NutritionDesign.Colors.textSecondary)
            
            Spacer()
            
            Text("\(Int(value))\(unit)")
                .font(NutritionDesign.Typography.footnoteBold)
                .foregroundColor(NutritionDesign.Colors.textPrimary)
        }
    }
}

// MARK: - Nutrient Info Row

struct NutrientInfoRow: View {
    let name: String
    let value: String
    let dailyValue: String?
    
    var body: some View {
        HStack {
            Text(name)
                .font(NutritionDesign.Typography.body)
                .foregroundColor(NutritionDesign.Colors.textPrimary)
            
            Spacer()
            
            HStack(spacing: NutritionDesign.Spacing.md) {
                Text(value)
                    .font(NutritionDesign.Typography.body)
                    .foregroundColor(NutritionDesign.Colors.textPrimary)
                
                if let dailyValue = dailyValue {
                    Text(dailyValue)
                        .font(NutritionDesign.Typography.caption1)
                        .foregroundColor(NutritionDesign.Colors.textSecondary)
                        .frame(width: 50, alignment: .trailing)
                }
            }
        }
        .padding(.vertical, NutritionDesign.Spacing.xs)
    }
}

// MARK: - Meal Log Entry Card

struct MealLogEntryCard: View {
    let mealType: NutritionMealType
    let date: Date
    let foods: [String]
    let totalCalories: Int
    let imageName: String?
    let onTap: () -> Void
    
    private var timeString: String {
        let formatter = DateFormatter()
        formatter.dateFormat = "h:mm a"
        return formatter.string(from: date)
    }
    
    var body: some View {
        Button(action: onTap) {
            HStack(spacing: NutritionDesign.Spacing.md) {
                // Food Image
                FoodImagePlaceholder(size: 72, cornerRadius: NutritionDesign.Radius.md)
                
                // Info
                VStack(alignment: .leading, spacing: 4) {
                    Text(mealType.rawValue)
                        .font(NutritionDesign.Typography.bodyBold)
                        .foregroundColor(NutritionDesign.Colors.textPrimary)
                    
                    Text(foods.joined(separator: ", "))
                        .font(NutritionDesign.Typography.caption1)
                        .foregroundColor(NutritionDesign.Colors.textSecondary)
                        .lineLimit(1)
                    
                    Text(timeString)
                        .font(NutritionDesign.Typography.caption2)
                        .foregroundColor(NutritionDesign.Colors.textTertiary)
                }
                
                Spacer()
                
                VStack(alignment: .trailing, spacing: 4) {
                    Text("\(totalCalories)")
                        .font(NutritionDesign.Typography.headline)
                        .foregroundColor(NutritionDesign.Colors.textPrimary)
                    
                    Text("kCal")
                        .font(NutritionDesign.Typography.caption2)
                        .foregroundColor(NutritionDesign.Colors.textSecondary)
                }
            }
            .bevelCard()
        }
        .buttonStyle(.plain)
    }
}

// MARK: - Track Nutrition Banner (NakaFit Style with Real Image)

struct NutritionBanner: View {
    let onStartTap: () -> Void
    
    var body: some View {
        ZStack(alignment: .leading) {
            // Light purple/lavender background matching NakaFit
            RoundedRectangle(cornerRadius: NutritionDesign.Radius.xl)
                .fill(Color(red: 0.9, green: 0.85, blue: 0.98))
                .frame(height: 180)
            
            HStack(spacing: 0) {
                // Left side - Text and Button
                VStack(alignment: .leading, spacing: NutritionDesign.Spacing.sm) {
                    VStack(alignment: .leading, spacing: 4) {
                        Text("Track Your")
                            .font(.system(size: 24, weight: .bold))
                            .foregroundColor(NutritionDesign.Colors.textPrimary)
                        Text("Nutrition")
                            .font(.system(size: 24, weight: .bold))
                            .foregroundColor(NutritionDesign.Colors.textPrimary)
                    }
                    
                    Text("Monitor calories, macros,\nand vitamins.")
                        .font(NutritionDesign.Typography.caption1)
                        .foregroundColor(NutritionDesign.Colors.textSecondary)
                        .lineSpacing(2)
                    
                    Button(action: onStartTap) {
                        Text("Start Now")
                            .font(.system(size: 14, weight: .semibold))
                            .foregroundColor(.white)
                            .padding(.horizontal, 24)
                            .padding(.vertical, 12)
                            .background(Color.black)
                            .cornerRadius(24)
                    }
                    .buttonStyle(.plain)
                }
                .padding(.leading, NutritionDesign.Spacing.lg)
                .padding(.vertical, NutritionDesign.Spacing.md)
                .frame(maxWidth: .infinity, alignment: .leading)
                
                // Right side - Girl with vegetables image from assets
                Image("NutritionGirl")
                    .resizable()
                    .aspectRatio(contentMode: .fit)
                    .frame(height: 160)
                    .padding(.trailing, -10)
            }
        }
        .clipShape(RoundedRectangle(cornerRadius: NutritionDesign.Radius.xl))
    }
}

// MARK: - Overview Stats Card

struct OverviewStatsCard: View {
    let title: String
    let value: String
    let unit: String
    let icon: String
    let iconColor: Color
    
    var body: some View {
        VStack(alignment: .leading, spacing: NutritionDesign.Spacing.sm) {
            HStack {
                Text(title)
                    .font(NutritionDesign.Typography.caption1)
                    .foregroundColor(NutritionDesign.Colors.textSecondary)
                
                Spacer()
                
                Image(systemName: icon)
                    .font(.system(size: 14))
                    .foregroundColor(iconColor)
            }
            
            HStack(alignment: .bottom, spacing: 4) {
                Text(value)
                    .font(NutritionDesign.Typography.title2)
                    .foregroundColor(NutritionDesign.Colors.textPrimary)
                
                Text(unit)
                    .font(NutritionDesign.Typography.caption1)
                    .foregroundColor(NutritionDesign.Colors.textSecondary)
                    .padding(.bottom, 2)
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .bevelCard()
    }
}

// MARK: - Day Selector

struct NutritionDaySelector: View {
    @Binding var selectedDate: Date
    
    private let calendar = Calendar.current
    private let dateFormatter: DateFormatter = {
        let formatter = DateFormatter()
        formatter.dateFormat = "E"
        return formatter
    }()
    
    private var weekDays: [Date] {
        let today = Date()
        return (-3...3).compactMap { calendar.date(byAdding: .day, value: $0, to: today) }
    }
    
    var body: some View {
        HStack(spacing: NutritionDesign.Spacing.sm) {
            ForEach(weekDays, id: \.self) { date in
                let isSelected = calendar.isDate(date, inSameDayAs: selectedDate)
                let isToday = calendar.isDateInToday(date)
                
                VStack(spacing: 4) {
                    Text(dateFormatter.string(from: date))
                        .font(NutritionDesign.Typography.caption2)
                        .foregroundColor(isSelected ? .white : NutritionDesign.Colors.textSecondary)
                    
                    Text("\(calendar.component(.day, from: date))")
                        .font(NutritionDesign.Typography.footnoteBold)
                        .foregroundColor(isSelected ? .white : NutritionDesign.Colors.textPrimary)
                }
                .frame(width: 44, height: 60)
                .background(
                    RoundedRectangle(cornerRadius: NutritionDesign.Radius.md)
                        .fill(isSelected ? NutritionDesign.Colors.primary : Color.clear)
                )
                .overlay(
                    RoundedRectangle(cornerRadius: NutritionDesign.Radius.md)
                        .stroke(isToday && !isSelected ? NutritionDesign.Colors.primary : Color.clear, lineWidth: 1)
                )
                .onTapGesture {
                    withAnimation(NutritionDesign.Animation.quick) {
                        selectedDate = date
                    }
                }
            }
        }
    }
}

// MARK: - Dietary Tag Pills

struct DietaryTagPills: View {
    let tags: [DietaryTag]
    @Binding var selectedTags: Set<DietaryTag>
    
    var body: some View {
        ScrollView(.horizontal, showsIndicators: false) {
            HStack(spacing: NutritionDesign.Spacing.xs) {
                ForEach(tags) { tag in
                    let isSelected = selectedTags.contains(tag)
                    
                    Button {
                        withAnimation(NutritionDesign.Animation.quick) {
                            if isSelected {
                                selectedTags.remove(tag)
                            } else {
                                selectedTags.insert(tag)
                            }
                        }
                    } label: {
                        HStack(spacing: 4) {
                            if isSelected {
                                Image(systemName: "xmark")
                                    .font(.system(size: 10, weight: .bold))
                            }
                            Text(tag.rawValue)
                                .font(NutritionDesign.Typography.caption1)
                        }
                        .foregroundColor(isSelected ? .white : NutritionDesign.Colors.textPrimary)
                        .padding(.horizontal, NutritionDesign.Spacing.sm)
                        .padding(.vertical, NutritionDesign.Spacing.xs)
                        .background(
                            Capsule()
                                .fill(isSelected ? NutritionDesign.Colors.primary : NutritionDesign.Colors.chipBackground)
                        )
                    }
                    .buttonStyle(.plain)
                }
            }
            .padding(.horizontal, NutritionDesign.Spacing.md)
        }
    }
}

// MARK: - Scan Action Buttons

struct ScanActionButtons: View {
    let onScanMeal: () -> Void
    let onScanBarcode: () -> Void
    var onCarbCalculator: (() -> Void)? = nil
    
    var body: some View {
        VStack(spacing: NutritionDesign.Spacing.sm) {
            // First row: Scan buttons
            HStack(spacing: NutritionDesign.Spacing.md) {
                Button(action: onScanMeal) {
                    HStack(spacing: NutritionDesign.Spacing.xs) {
                        Image(systemName: "camera.fill")
                            .font(.system(size: 14))
                        Text("Scan Meal")
                            .font(NutritionDesign.Typography.footnoteBold)
                    }
                    .foregroundColor(NutritionDesign.Colors.primary)
                    .padding(.horizontal, NutritionDesign.Spacing.md)
                    .frame(height: 40)
                    .frame(maxWidth: .infinity)
                    .background(
                        RoundedRectangle(cornerRadius: NutritionDesign.Radius.md)
                            .stroke(NutritionDesign.Colors.primary, lineWidth: 1)
                    )
                }
                .buttonStyle(.plain)
                
                Button(action: onScanBarcode) {
                    HStack(spacing: NutritionDesign.Spacing.xs) {
                        Image(systemName: "barcode.viewfinder")
                            .font(.system(size: 14))
                        Text("Barcode")
                            .font(NutritionDesign.Typography.footnoteBold)
                    }
                    .foregroundColor(NutritionDesign.Colors.primary)
                    .padding(.horizontal, NutritionDesign.Spacing.md)
                    .frame(height: 40)
                    .frame(maxWidth: .infinity)
                    .background(
                        RoundedRectangle(cornerRadius: NutritionDesign.Radius.md)
                            .stroke(NutritionDesign.Colors.primary, lineWidth: 1)
                    )
                }
                .buttonStyle(.plain)
            }
            
            // Second row: Carb Calculator button (if provided)
            if let onCarbCalculator = onCarbCalculator {
                Button(action: onCarbCalculator) {
                    HStack(spacing: NutritionDesign.Spacing.xs) {
                        Image(systemName: "function")
                            .font(.system(size: 14, weight: .semibold))
                        Text("Carb Calculator")
                            .font(NutritionDesign.Typography.footnoteBold)
                    }
                    .foregroundColor(.white)
                    .padding(.horizontal, NutritionDesign.Spacing.md)
                    .frame(height: 44)
                    .frame(maxWidth: .infinity)
                    .background(
                        RoundedRectangle(cornerRadius: NutritionDesign.Radius.md)
                            .fill(NutritionDesign.Colors.carbs)
                    )
                }
                .buttonStyle(.plain)
            }
        }
    }
}

// MARK: - Recent Search Item

struct RecentSearchItem: View {
    let query: String
    let onTap: () -> Void
    let onRemove: () -> Void
    
    var body: some View {
        HStack {
            Button(action: onTap) {
                HStack(spacing: NutritionDesign.Spacing.sm) {
                    Image(systemName: "clock.arrow.circlepath")
                        .font(.system(size: 14))
                        .foregroundColor(NutritionDesign.Colors.textTertiary)
                    
                    Text(query)
                        .font(NutritionDesign.Typography.body)
                        .foregroundColor(NutritionDesign.Colors.textPrimary)
                }
            }
            .buttonStyle(.plain)
            
            Spacer()
            
            Button(action: onRemove) {
                Image(systemName: "xmark")
                    .font(.system(size: 12))
                    .foregroundColor(NutritionDesign.Colors.textTertiary)
            }
            .buttonStyle(.plain)
        }
        .padding(.vertical, NutritionDesign.Spacing.xs)
    }
}

// MARK: - Category Quick Select

struct CategoryQuickSelect: View {
    let categories: [FoodCategory]
    @Binding var selectedCategory: FoodCategory?
    
    var body: some View {
        ScrollView(.horizontal, showsIndicators: false) {
            HStack(spacing: NutritionDesign.Spacing.md) {
                ForEach(categories) { category in
                    let isSelected = selectedCategory == category
                    
                    Button {
                        withAnimation(NutritionDesign.Animation.quick) {
                            selectedCategory = isSelected ? nil : category
                        }
                    } label: {
                        VStack(spacing: NutritionDesign.Spacing.xs) {
                            ZStack {
                                Circle()
                                    .fill(isSelected ? NutritionDesign.Colors.primary : NutritionDesign.Colors.sectionBackground)
                                    .frame(width: 56, height: 56)
                                
                                Image(systemName: category.icon)
                                    .font(.system(size: 22))
                                    .foregroundColor(isSelected ? .white : NutritionDesign.Colors.textPrimary)
                            }
                            
                            Text(category.rawValue)
                                .font(NutritionDesign.Typography.caption2)
                                .foregroundColor(isSelected ? NutritionDesign.Colors.primary : NutritionDesign.Colors.textSecondary)
                        }
                    }
                    .buttonStyle(.plain)
                }
            }
            .padding(.horizontal, NutritionDesign.Spacing.md)
        }
    }
}

// MARK: - ═══════════════════════════════════════════════════════════════════
// MARK: - DIABETES-SPECIFIC COMPONENTS
// MARK: - ═══════════════════════════════════════════════════════════════════

// MARK: - Glycemic Index Badge (Compact)

/// A compact badge showing the GI category with color coding
struct GIBadge: View {
    let giCategory: GICategory
    let showValue: Bool
    let giValue: Int
    let size: GIBadgeSize
    
    enum GIBadgeSize {
        case small, medium, large
        
        var fontSize: CGFloat {
            switch self {
            case .small: return 9
            case .medium: return 11
            case .large: return 13
            }
        }
        
        var iconSize: CGFloat {
            switch self {
            case .small: return 8
            case .medium: return 10
            case .large: return 12
            }
        }
        
        var paddingH: CGFloat {
            switch self {
            case .small: return 7
            case .medium: return 10
            case .large: return 12
            }
        }
        
        var paddingV: CGFloat {
            switch self {
            case .small: return 4
            case .medium: return 5
            case .large: return 6
            }
        }
    }
    
    init(giCategory: GICategory, giValue: Int = 0, showValue: Bool = false, size: GIBadgeSize = .medium) {
        self.giCategory = giCategory
        self.giValue = giValue
        self.showValue = showValue
        self.size = size
    }
    
    private var displayIcon: String {
        switch giCategory {
        case .low: return "leaf.fill"
        case .medium: return "exclamationmark.triangle.fill"
        case .high: return "flame.fill"
        case .none: return "circle.fill"
        }
    }
    
    var body: some View {
        HStack(spacing: 3) {
            Image(systemName: displayIcon)
                .font(.system(size: size.iconSize, weight: .bold))
            
            if showValue && giValue > 0 {
                Text("GI \(giValue)")
                    .font(.system(size: size.fontSize, weight: .bold))
            } else {
                Text(giCategory == .none ? "No Carbs" : "\(giCategory.rawValue) GI")
                    .font(.system(size: size.fontSize, weight: .bold))
            }
        }
        .foregroundColor(.white)
        .padding(.horizontal, size.paddingH)
        .padding(.vertical, size.paddingV)
        .background(
            Capsule()
                .fill(giCategory.color)
                .shadow(color: Color.black.opacity(0.2), radius: 2, x: 0, y: 1)
        )
    }
}

// MARK: - GI Badge with Full Info

/// A larger badge with icon, value and description
struct GIBadgeFull: View {
    let giCategory: GICategory
    let giValue: Int
    
    var body: some View {
        HStack(spacing: 10) {
            // Icon circle
            ZStack {
                Circle()
                    .fill(giCategory.color.opacity(0.15))
                    .frame(width: 40, height: 40)
                
                Image(systemName: giCategory.icon)
                    .font(.system(size: 18, weight: .semibold))
                    .foregroundColor(giCategory.color)
            }
            
            VStack(alignment: .leading, spacing: 2) {
                HStack(spacing: 6) {
                    Text(giCategory == .none ? "No Carbs" : "\(giCategory.rawValue) GI")
                        .font(.system(size: 14, weight: .bold))
                        .foregroundColor(giCategory.color)
                    
                    if giValue > 0 {
                        Text("(\(giValue))")
                            .font(.system(size: 12, weight: .medium))
                            .foregroundColor(NutritionDesign.Colors.textSecondary)
                    }
                }
                
                Text(giCategory.description)
                    .font(.system(size: 11))
                    .foregroundColor(NutritionDesign.Colors.textSecondary)
            }
            
            Spacer()
        }
        .padding(12)
        .background(giCategory.color.opacity(0.08))
        .cornerRadius(12)
    }
}

// MARK: - Net Carbs Display

/// Shows net carbs calculation: Total Carbs - Fiber = Net Carbs
struct NetCarbsDisplay: View {
    let totalCarbs: Double
    let fiber: Double
    let style: NetCarbsStyle
    
    enum NetCarbsStyle {
        case compact
        case detailed
        case card
    }
    
    var netCarbs: Double {
        max(0, totalCarbs - fiber)
    }
    
    init(totalCarbs: Double, fiber: Double, style: NetCarbsStyle = .compact) {
        self.totalCarbs = totalCarbs
        self.fiber = fiber
        self.style = style
    }
    
    var body: some View {
        switch style {
        case .compact:
            compactView
        case .detailed:
            detailedView
        case .card:
            cardView
        }
    }
    
    private var compactView: some View {
        HStack(spacing: 4) {
            Text("\(Int(netCarbs))g")
                .font(.system(size: 14, weight: .bold))
                .foregroundColor(NutritionDesign.Colors.carbs)
            
            Text("net carbs")
                .font(.system(size: 12))
                .foregroundColor(NutritionDesign.Colors.textSecondary)
        }
    }
    
    private var detailedView: some View {
        VStack(alignment: .leading, spacing: 4) {
            HStack {
                Text("Total Carbs")
                    .font(.system(size: 13))
                    .foregroundColor(NutritionDesign.Colors.textSecondary)
                Spacer()
                Text("\(Int(totalCarbs))g")
                    .font(.system(size: 13, weight: .medium))
                    .foregroundColor(NutritionDesign.Colors.textPrimary)
            }
            
            HStack {
                Text("− Fiber")
                    .font(.system(size: 13))
                    .foregroundColor(NutritionDesign.Colors.textSecondary)
                Spacer()
                Text("\(Int(fiber))g")
                    .font(.system(size: 13, weight: .medium))
                    .foregroundColor(NutritionDesign.Colors.fiber)
            }
            
            Divider()
            
            HStack {
                HStack(spacing: 4) {
                    Image(systemName: "equal.circle.fill")
                        .font(.system(size: 14))
                        .foregroundColor(NutritionDesign.Colors.carbs)
                    Text("NET CARBS")
                        .font(.system(size: 13, weight: .bold))
                        .foregroundColor(NutritionDesign.Colors.textPrimary)
                }
                Spacer()
                Text("\(Int(netCarbs))g")
                    .font(.system(size: 15, weight: .bold))
                    .foregroundColor(NutritionDesign.Colors.carbs)
            }
        }
    }
    
    private var cardView: some View {
        VStack(spacing: 12) {
            HStack {
                Image(systemName: "leaf.circle.fill")
                    .font(.system(size: 20))
                    .foregroundColor(NutritionDesign.Colors.carbs)
                
                Text("Carb Analysis")
                    .font(.system(size: 15, weight: .semibold))
                    .foregroundColor(NutritionDesign.Colors.textPrimary)
                
                Spacer()
            }
            
            detailedView
        }
        .bevelCard(cornerRadius: 14, padding: 14)
    }
}

// MARK: - Diabetic Friendly Badge

/// Badge showing if food is diabetic-friendly
struct DiabeticFriendlyBadge: View {
    let rating: DiabeticRating
    let style: BadgeStyle
    
    enum BadgeStyle {
        case compact
        case full
        case pill
    }
    
    init(rating: DiabeticRating, style: BadgeStyle = .compact) {
        self.rating = rating
        self.style = style
    }
    
    var body: some View {
        switch style {
        case .compact:
            compactView
        case .full:
            fullView
        case .pill:
            pillView
        }
    }
    
    private var compactView: some View {
        HStack(spacing: 4) {
            Image(systemName: rating.icon)
                .font(.system(size: 12))
            Text(rating.rawValue)
                .font(.system(size: 11, weight: .semibold))
        }
        .foregroundColor(rating.color)
        .padding(.horizontal, 8)
        .padding(.vertical, 4)
        .background(rating.color.opacity(0.12))
        .cornerRadius(12)
    }
    
    private var fullView: some View {
        HStack(spacing: 8) {
            ZStack {
                Circle()
                    .fill(rating.color.opacity(0.15))
                    .frame(width: 32, height: 32)
                
                Image(systemName: rating.icon)
                    .font(.system(size: 14, weight: .semibold))
                    .foregroundColor(rating.color)
            }
            
            VStack(alignment: .leading, spacing: 1) {
                Text(rating.rawValue)
                    .font(.system(size: 13, weight: .bold))
                    .foregroundColor(rating.color)
                
                Text(rating == .excellent || rating == .good ? "for diabetics" : "for blood sugar")
                    .font(.system(size: 10))
                    .foregroundColor(NutritionDesign.Colors.textSecondary)
            }
        }
        .padding(.horizontal, 12)
        .padding(.vertical, 8)
        .background(rating.color.opacity(0.08))
        .cornerRadius(12)
    }
    
    private var pillView: some View {
        Text(rating.badgeText)
            .font(.system(size: 12, weight: .semibold))
            .foregroundColor(rating.color)
            .padding(.horizontal, 12)
            .padding(.vertical, 6)
            .background(rating.color.opacity(0.12))
            .cornerRadius(16)
    }
}

// MARK: - Net Carbs Stat Card (For Dashboard)

/// A stat card specifically for showing net carbs on dashboard
struct NetCarbsStatCard: View {
    let consumed: Double
    let goal: Double
    
    private var remaining: Double {
        max(0, goal - consumed)
    }
    
    private var progress: Double {
        guard goal > 0 else { return 0 }
        return min(consumed / goal, 1.5)
    }
    
    private var progressColor: Color {
        if progress <= 0.75 {
            return NutritionDesign.Colors.carbs
        } else if progress <= 1.0 {
            return Color(red: 1.0, green: 0.75, blue: 0.0)
        } else {
            return Color(red: 0.95, green: 0.35, blue: 0.35)
        }
    }
    
    var body: some View {
        VStack(alignment: .leading, spacing: NutritionDesign.Spacing.sm) {
            HStack {
                HStack(spacing: 6) {
                    Image(systemName: "leaf.fill")
                        .font(.system(size: 14))
                        .foregroundColor(NutritionDesign.Colors.carbs)
                    
                    Text("Net Carbs")
                        .font(NutritionDesign.Typography.caption1)
                        .foregroundColor(NutritionDesign.Colors.textSecondary)
                }
                
                Spacer()
                
                // Progress indicator
                Text("\(Int(progress * 100))%")
                    .font(.system(size: 11, weight: .semibold))
                    .foregroundColor(progressColor)
                    .padding(.horizontal, 6)
                    .padding(.vertical, 2)
                    .background(progressColor.opacity(0.12))
                    .cornerRadius(8)
            }
            
            HStack(alignment: .bottom, spacing: 4) {
                Text("\(Int(consumed))")
                    .font(.system(size: 26, weight: .bold))
                    .foregroundColor(NutritionDesign.Colors.textPrimary)
                
                Text("/ \(Int(goal))g")
                    .font(NutritionDesign.Typography.caption1)
                    .foregroundColor(NutritionDesign.Colors.textSecondary)
                    .padding(.bottom, 4)
            }
            
            // Progress bar
            GeometryReader { geo in
                ZStack(alignment: .leading) {
                    RoundedRectangle(cornerRadius: 4)
                        .fill(progressColor.opacity(0.2))
                        .frame(height: 6)
                    
                    RoundedRectangle(cornerRadius: 4)
                        .fill(progressColor)
                        .frame(width: min(geo.size.width * progress, geo.size.width), height: 6)
                }
            }
            .frame(height: 6)
            
            // Remaining
            HStack {
                Text("\(Int(remaining))g remaining")
                    .font(.system(size: 11))
                    .foregroundColor(NutritionDesign.Colors.textTertiary)
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .bevelCard()
    }
}

// MARK: - GI Filter Chips

/// Horizontal filter chips for GI categories
struct GIFilterChips: View {
    @Binding var selectedFilter: GICategory?
    let showAll: Bool
    
    init(selectedFilter: Binding<GICategory?>, showAll: Bool = true) {
        self._selectedFilter = selectedFilter
        self.showAll = showAll
    }
    
    var body: some View {
        ScrollView(.horizontal, showsIndicators: false) {
            HStack(spacing: 10) {
                if showAll {
                    GIFilterChip(
                        title: "All",
                        icon: "square.grid.2x2",
                        color: NutritionDesign.Colors.primary,
                        isSelected: selectedFilter == nil
                    ) {
                        withAnimation(.easeInOut(duration: 0.2)) {
                            selectedFilter = nil
                        }
                    }
                }
                
                GIFilterChip(
                    title: "Low GI",
                    icon: "checkmark.circle.fill",
                    color: GICategory.low.color,
                    isSelected: selectedFilter == .low
                ) {
                    withAnimation(.easeInOut(duration: 0.2)) {
                        selectedFilter = selectedFilter == .low ? nil : .low
                    }
                }
                
                GIFilterChip(
                    title: "Medium GI",
                    icon: "exclamationmark.circle.fill",
                    color: GICategory.medium.color,
                    isSelected: selectedFilter == .medium
                ) {
                    withAnimation(.easeInOut(duration: 0.2)) {
                        selectedFilter = selectedFilter == .medium ? nil : .medium
                    }
                }
                
                GIFilterChip(
                    title: "High GI",
                    icon: "exclamationmark.triangle.fill",
                    color: GICategory.high.color,
                    isSelected: selectedFilter == .high
                ) {
                    withAnimation(.easeInOut(duration: 0.2)) {
                        selectedFilter = selectedFilter == .high ? nil : .high
                    }
                }
            }
            .padding(.horizontal, NutritionDesign.Spacing.md)
        }
    }
}

private struct GIFilterChip: View {
    let title: String
    let icon: String
    let color: Color
    let isSelected: Bool
    let action: () -> Void
    
    var body: some View {
        Button(action: action) {
            HStack(spacing: 6) {
                Image(systemName: icon)
                    .font(.system(size: 12))
                
                Text(title)
                    .font(.system(size: 13, weight: .medium))
            }
            .foregroundColor(isSelected ? .white : color)
            .padding(.horizontal, 14)
            .padding(.vertical, 8)
            .background(
                Capsule()
                    .fill(isSelected ? color : color.opacity(0.12))
            )
        }
        .buttonStyle(.plain)
    }
}

// MARK: - Meal Card with GI Info

/// Enhanced meal card showing GI and net carbs
struct MealCardWithGI: View {
    let mealType: NutritionMealType
    let calories: Int
    let netCarbs: Double
    let giCategory: GICategory
    let isLogged: Bool
    let onTap: () -> Void
    let onAdd: () -> Void
    
    var body: some View {
        Button(action: onTap) {
            HStack(spacing: NutritionDesign.Spacing.md) {
                // Icon
                ZStack {
                    Circle()
                        .fill(mealType.color.opacity(0.15))
                        .frame(width: 48, height: 48)
                    
                    Image(systemName: mealType.icon)
                        .font(.system(size: 20))
                        .foregroundColor(mealType.color)
                }
                
                // Info
                VStack(alignment: .leading, spacing: 4) {
                    Text(mealType.rawValue)
                        .font(NutritionDesign.Typography.bodyBold)
                        .foregroundColor(NutritionDesign.Colors.textPrimary)
                    
                    if isLogged {
                        HStack(spacing: 8) {
                            Text("\(Int(netCarbs))g carbs")
                                .font(.system(size: 12))
                                .foregroundColor(NutritionDesign.Colors.carbs)
                            
                            GIBadge(giCategory: giCategory, size: .small)
                        }
                    } else {
                        Text(mealType.timeRange)
                            .font(NutritionDesign.Typography.caption1)
                            .foregroundColor(NutritionDesign.Colors.textSecondary)
                    }
                }
                
                Spacer()
                
                if isLogged {
                    VStack(alignment: .trailing, spacing: 4) {
                        Text("\(calories)")
                            .font(NutritionDesign.Typography.bodyBold)
                            .foregroundColor(NutritionDesign.Colors.textPrimary)
                        
                        Text("kCal")
                            .font(NutritionDesign.Typography.caption1)
                            .foregroundColor(NutritionDesign.Colors.textSecondary)
                    }
                } else {
                    Button(action: onAdd) {
                        Image(systemName: "plus")
                            .font(.system(size: 16, weight: .semibold))
                            .foregroundColor(NutritionDesign.Colors.textPrimary)
                            .frame(width: 40, height: 40)
                            .background(NutritionDesign.Colors.primary25)
                            .clipShape(Circle())
                    }
                    .buttonStyle(.plain)
                }
            }
            .bevelCard()
        }
        .buttonStyle(.plain)
    }
}

// MARK: - Diabetic Friendly Food Card

/// Food card with diabetic-specific info for suggestions
struct DiabeticFoodCard: View {
    let name: String
    let calories: Int
    let netCarbs: Double
    let giCategory: GICategory
    let giValue: Int
    let diabeticRating: DiabeticRating
    let imageName: String?
    let onTap: () -> Void
    
    // Get appropriate image from assets based on food name
    private var mealImageName: String {
        if let imageName = imageName, !imageName.isEmpty {
            return imageName
        }
        // Map food names to appropriate images
        let images = ["MealSalad", "MealShrimp", "MealChicken", "MealKeto"]
        return images[abs(name.hashValue) % images.count]
    }
    
    var body: some View {
        Button(action: onTap) {
            VStack(alignment: .leading, spacing: 0) {
                // Image section with real food images
                ZStack(alignment: .topLeading) {
                    // Food image from assets
                    Image(mealImageName)
                        .resizable()
                        .aspectRatio(contentMode: .fill)
                        .frame(width: 140, height: 100)
                        .clipped()
                    
                    // GI Badge overlay - positioned top left for visibility
                    GIBadge(giCategory: giCategory, giValue: giValue, showValue: true, size: .small)
                        .padding(6)
                }
                
                // Info section
                VStack(alignment: .leading, spacing: 6) {
                    Text(name)
                        .font(.system(size: 13, weight: .semibold))
                        .foregroundColor(NutritionDesign.Colors.textPrimary)
                        .lineLimit(2)
                    
                    HStack(spacing: 6) {
                        Text("\(calories) kCal")
                            .font(.system(size: 11))
                            .foregroundColor(NutritionDesign.Colors.textSecondary)
                        
                        Text("•")
                            .foregroundColor(NutritionDesign.Colors.textTertiary)
                        
                        Text("\(Int(netCarbs))g carbs")
                            .font(.system(size: 11, weight: .medium))
                            .foregroundColor(NutritionDesign.Colors.carbs)
                    }
                    
                    // Diabetic rating
                    if diabeticRating == .excellent || diabeticRating == .good {
                        HStack(spacing: 4) {
                            Image(systemName: "heart.fill")
                                .font(.system(size: 10))
                            Text("Diabetic Friendly")
                                .font(.system(size: 10, weight: .medium))
                        }
                        .foregroundColor(diabeticRating.color)
                    }
                }
                .padding(.horizontal, 10)
                .padding(.vertical, 10)
            }
            .frame(width: 140)
            .bevelCard(cornerRadius: 14, padding: 0)
        }
        .buttonStyle(.plain)
    }
}

// MARK: - Today's GI Summary Card

/// Shows today's average GI and glycemic load
struct TodaysGISummaryCard: View {
    let averageGI: Int
    let giCategory: GICategory
    let totalGlycemicLoad: Double
    let totalNetCarbs: Double
    
    var body: some View {
        VStack(spacing: 14) {
            // Header
            HStack {
                HStack(spacing: 8) {
                    Image(systemName: "chart.line.uptrend.xyaxis")
                        .font(.system(size: 16))
                        .foregroundColor(NutritionDesign.Colors.primary)
                    
                    Text("Today's GI Summary")
                        .font(.system(size: 15, weight: .semibold))
                        .foregroundColor(NutritionDesign.Colors.textPrimary)
                }
                
                Spacer()
                
                GIBadge(giCategory: giCategory, giValue: averageGI, showValue: true, size: .medium)
            }
            
            Divider()
            
            // Stats row
            HStack(spacing: 0) {
                // Average GI
                VStack(spacing: 4) {
                    Text("\(averageGI)")
                        .font(.system(size: 24, weight: .bold))
                        .foregroundColor(giCategory.color)
                    
                    Text("Avg GI")
                        .font(.system(size: 11))
                        .foregroundColor(NutritionDesign.Colors.textSecondary)
                }
                .frame(maxWidth: .infinity)
                
                // Divider
                Rectangle()
                    .fill(NutritionDesign.Colors.border)
                    .frame(width: 1, height: 40)
                
                // Glycemic Load
                VStack(spacing: 4) {
                    Text("\(Int(totalGlycemicLoad))")
                        .font(.system(size: 24, weight: .bold))
                        .foregroundColor(NutritionDesign.Colors.primary)
                    
                    Text("GL Total")
                        .font(.system(size: 11))
                        .foregroundColor(NutritionDesign.Colors.textSecondary)
                }
                .frame(maxWidth: .infinity)
                
                // Divider
                Rectangle()
                    .fill(NutritionDesign.Colors.border)
                    .frame(width: 1, height: 40)
                
                // Net Carbs
                VStack(spacing: 4) {
                    Text("\(Int(totalNetCarbs))g")
                        .font(.system(size: 24, weight: .bold))
                        .foregroundColor(NutritionDesign.Colors.carbs)
                    
                    Text("Net Carbs")
                        .font(.system(size: 11))
                        .foregroundColor(NutritionDesign.Colors.textSecondary)
                }
                .frame(maxWidth: .infinity)
            }
            
            // Tip
            HStack(spacing: 8) {
                Image(systemName: "lightbulb.fill")
                    .font(.system(size: 12))
                    .foregroundColor(Color(red: 1.0, green: 0.75, blue: 0.0))
                
                Text(giCategory == .low ? "Great job! Low GI meals help maintain stable blood sugar." :
                     giCategory == .medium ? "Moderate GI today. Consider more low-GI foods." :
                     "High GI detected. Try adding more fiber and protein.")
                    .font(.system(size: 11))
                    .foregroundColor(NutritionDesign.Colors.textSecondary)
                    .lineLimit(2)
            }
            .padding(10)
            .background(Color(red: 1.0, green: 0.98, blue: 0.92))
            .cornerRadius(8)
        }
        .bevelCard()
    }
}

// MARK: - Carb Distribution Card

/// Shows carb distribution across meals
struct CarbDistributionCard: View {
    let breakfastCarbs: Double
    let lunchCarbs: Double
    let dinnerCarbs: Double
    let snackCarbs: Double
    let dailyGoal: Double
    
    private var totalCarbs: Double {
        breakfastCarbs + lunchCarbs + dinnerCarbs + snackCarbs
    }
    
    var body: some View {
        VStack(spacing: 14) {
            // Header
            HStack {
                HStack(spacing: 8) {
                    Image(systemName: "chart.pie.fill")
                        .font(.system(size: 16))
                        .foregroundColor(NutritionDesign.Colors.carbs)
                    
                    Text("Carb Distribution")
                        .font(.system(size: 15, weight: .semibold))
                        .foregroundColor(NutritionDesign.Colors.textPrimary)
                }
                
                Spacer()
                
                Text("\(Int(totalCarbs))/\(Int(dailyGoal))g")
                    .font(.system(size: 13, weight: .medium))
                    .foregroundColor(NutritionDesign.Colors.textSecondary)
            }
            
            // Distribution bars
            VStack(spacing: 10) {
                CarbDistributionRow(
                    mealType: .breakfast,
                    carbs: breakfastCarbs,
                    goal: dailyGoal * 0.25
                )
                CarbDistributionRow(
                    mealType: .lunch,
                    carbs: lunchCarbs,
                    goal: dailyGoal * 0.30
                )
                CarbDistributionRow(
                    mealType: .dinner,
                    carbs: dinnerCarbs,
                    goal: dailyGoal * 0.30
                )
                CarbDistributionRow(
                    mealType: .snack,
                    carbs: snackCarbs,
                    goal: dailyGoal * 0.15
                )
            }
        }
        .bevelCard()
    }
}

private struct CarbDistributionRow: View {
    let mealType: NutritionMealType
    let carbs: Double
    let goal: Double
    
    private var progress: Double {
        guard goal > 0 else { return 0 }
        return min(carbs / goal, 1.5)
    }
    
    var body: some View {
        HStack(spacing: 10) {
            // Icon
            Image(systemName: mealType.icon)
                .font(.system(size: 14))
                .foregroundColor(mealType.color)
                .frame(width: 20)
            
            // Label
            Text(mealType.rawValue)
                .font(.system(size: 12))
                .foregroundColor(NutritionDesign.Colors.textSecondary)
                .frame(width: 60, alignment: .leading)
            
            // Progress bar
            GeometryReader { geo in
                ZStack(alignment: .leading) {
                    RoundedRectangle(cornerRadius: 3)
                        .fill(mealType.color.opacity(0.15))
                        .frame(height: 8)
                    
                    RoundedRectangle(cornerRadius: 3)
                        .fill(mealType.color)
                        .frame(width: min(geo.size.width * progress, geo.size.width), height: 8)
                }
            }
            .frame(height: 8)
            
            // Value
            Text(carbs > 0 ? "\(Int(carbs))g" : "--")
                .font(.system(size: 12, weight: .medium))
                .foregroundColor(carbs > 0 ? NutritionDesign.Colors.textPrimary : NutritionDesign.Colors.textTertiary)
                .frame(width: 35, alignment: .trailing)
        }
    }
}
