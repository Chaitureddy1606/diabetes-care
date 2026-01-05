//
//  NutritionDesignSystem.swift
//  diabete- care
//
//  Design System for Nutrition Module - Based on Nakafit Figma Design
//
//  NOTE: This design system is being migrated to the main DesignSystem.swift
//  For new implementations, prefer using DesignSystem.Colors, DesignSystem.Typography, etc.
//  NutritionDesign will be deprecated in a future release.
//

import SwiftUI

// MARK: - Nutrition Design System
// @available(*, deprecated, message: "Use DesignSystem instead for new implementations")

enum NutritionDesign {
    
    // MARK: - Colors (from Figma Nakafit Design)
    
    enum Colors {
        // Primary Purple Brand Colors
        static let primary = Color(red: 0.42, green: 0.31, blue: 0.94) // #6B4FF0 - Main purple
        static let primaryLight = Color(red: 0.56, green: 0.47, blue: 0.96) // Lighter purple
        static let primaryDark = Color(red: 0.33, green: 0.24, blue: 0.78) // Darker purple
        static let primary25 = Color(light: Color(red: 0.87, green: 0.80, blue: 1.0), dark: Color(red: 0.25, green: 0.20, blue: 0.35))
        static let primary10 = Color(light: Color(red: 0.95, green: 0.93, blue: 1.0), dark: Color(red: 0.18, green: 0.15, blue: 0.25))
        
        // Background Colors
        static let background = Color(light: Color(red: 0.965, green: 0.965, blue: 0.973), dark: Color(red: 0.06, green: 0.06, blue: 0.08)) // #F6F6F8
        static let cardBackground = Color(light: .white, dark: Color(red: 0.11, green: 0.11, blue: 0.12))
        static let sectionBackground = Color(light: Color(red: 0.96, green: 0.96, blue: 0.97), dark: Color(red: 0.07, green: 0.07, blue: 0.08))
        
        // Text Colors
        static let textPrimary = Color(light: Color(red: 0.12, green: 0.12, blue: 0.13), dark: .white)
        static let textSecondary = Color(light: Color(red: 0.44, green: 0.44, blue: 0.46), dark: Color(red: 0.64, green: 0.64, blue: 0.66))
        static let textTertiary = Color(light: Color(red: 0.56, green: 0.56, blue: 0.58), dark: Color(red: 0.56, green: 0.56, blue: 0.58))
        
        // Status Colors
        static let success = Color(red: 0.20, green: 0.78, blue: 0.35) // Green
        static let warning = Color(red: 1.0, green: 0.58, blue: 0.0) // Orange
        static let error = Color(red: 1.0, green: 0.27, blue: 0.23) // Red
        static let info = Color(red: 0.0, green: 0.48, blue: 1.0) // Blue
        
        // Nutrition-specific Colors
        static let calories = Color(red: 1.0, green: 0.58, blue: 0.0) // Orange #FF9400
        static let protein = Color(red: 0.42, green: 0.31, blue: 0.94) // Purple
        static let carbs = Color(red: 0.20, green: 0.78, blue: 0.35) // Green
        static let fat = Color(red: 1.0, green: 0.80, blue: 0.0) // Yellow
        static let fiber = Color(red: 0.35, green: 0.78, blue: 0.98) // Light Blue
        
        // Meal Type Colors
        static let breakfast = Color(red: 1.0, green: 0.85, blue: 0.35) // Warm yellow
        static let lunch = Color(red: 0.42, green: 0.31, blue: 0.94) // Purple
        static let dinner = Color(red: 0.98, green: 0.45, blue: 0.45) // Soft red
        static let snack = Color(red: 0.35, green: 0.78, blue: 0.98) // Light blue
        
        // Chip/Tag Colors
        static let chipBackground = Color(light: Color(red: 0.96, green: 0.96, blue: 0.97), dark: Color(red: 0.15, green: 0.15, blue: 0.17))
        static let chipSelectedBackground = Color(red: 0.42, green: 0.31, blue: 0.94)
        
        // Border Colors
        static let border = Color(light: Color(red: 0.90, green: 0.90, blue: 0.92), dark: Color(red: 0.22, green: 0.22, blue: 0.24))
        static let borderLight = Color(light: Color(red: 0.95, green: 0.95, blue: 0.96), dark: Color(red: 0.18, green: 0.18, blue: 0.20))
    }
    
    // MARK: - Typography
    
    enum Typography {
        // Headers
        static let largeTitle = Font.system(size: 34, weight: .bold, design: .default)
        static let title1 = Font.system(size: 28, weight: .bold, design: .default)
        static let title2 = Font.system(size: 22, weight: .bold, design: .default)
        static let title3 = Font.system(size: 20, weight: .semibold, design: .default)
        
        // Body
        static let headline = Font.system(size: 17, weight: .semibold, design: .default)
        static let body = Font.system(size: 17, weight: .regular, design: .default)
        static let bodyBold = Font.system(size: 17, weight: .semibold, design: .default)
        static let callout = Font.system(size: 16, weight: .regular, design: .default)
        static let subheadline = Font.system(size: 15, weight: .regular, design: .default)
        
        // Small Text
        static let footnote = Font.system(size: 13, weight: .regular, design: .default)
        static let footnoteBold = Font.system(size: 13, weight: .semibold, design: .default)
        static let caption1 = Font.system(size: 12, weight: .regular, design: .default)
        static let caption2 = Font.system(size: 11, weight: .regular, design: .default)
        
        // Special
        static let nutrientValue = Font.system(size: 24, weight: .bold, design: .rounded)
        static let calorieValue = Font.system(size: 32, weight: .bold, design: .rounded)
        static let percentValue = Font.system(size: 14, weight: .semibold, design: .rounded)
    }
    
    // MARK: - Spacing
    
    enum Spacing {
        static let xxxs: CGFloat = 2
        static let xxs: CGFloat = 4
        static let xs: CGFloat = 8
        static let sm: CGFloat = 12
        static let md: CGFloat = 16
        static let lg: CGFloat = 20
        static let xl: CGFloat = 24
        static let xxl: CGFloat = 32
        static let xxxl: CGFloat = 40
        static let huge: CGFloat = 48
    }
    
    // MARK: - Corner Radius
    
    enum Radius {
        static let xs: CGFloat = 4
        static let sm: CGFloat = 8
        static let md: CGFloat = 12
        static let lg: CGFloat = 16
        static let xl: CGFloat = 20
        static let xxl: CGFloat = 24
        static let full: CGFloat = 100
    }
    
    // MARK: - Shadows
    
    enum Shadows {
        static func card() -> some View {
            Color.black.opacity(0.04)
        }
        
        static let cardRadius: CGFloat = 8
        static let cardX: CGFloat = 0
        static let cardY: CGFloat = 2
        
        static let elevatedRadius: CGFloat = 16
        static let elevatedY: CGFloat = 8
    }
    
    // MARK: - Icons
    
    enum Icons {
        // Navigation
        static let back = "chevron.left"
        static let close = "xmark"
        static let menu = "line.3.horizontal"
        static let search = "magnifyingglass"
        static let filter = "line.3.horizontal.decrease"
        
        // Actions
        static let add = "plus"
        static let edit = "pencil"
        static let delete = "trash"
        static let share = "square.and.arrow.up"
        static let camera = "camera.fill"
        static let barcode = "barcode.viewfinder"
        static let scan = "viewfinder"
        
        // Nutrition
        static let calories = "flame.fill"
        static let protein = "bolt.fill"
        static let carbs = "leaf.fill"
        static let fat = "drop.fill"
        static let fiber = "circle.grid.3x3.fill"
        static let water = "drop.fill"
        static let scale = "scalemass.fill"
        
        // Meals
        static let breakfast = "sun.horizon.fill"
        static let lunch = "sun.max.fill"
        static let dinner = "moon.fill"
        static let snack = "sparkles"
        static let meal = "fork.knife"
        
        // Status
        static let check = "checkmark"
        static let checkCircle = "checkmark.circle.fill"
        static let info = "info.circle"
        static let warning = "exclamationmark.triangle"
        static let error = "xmark.circle"
        
        // Time
        static let clock = "clock"
        static let calendar = "calendar"
        static let timer = "timer"
    }
    
    // MARK: - Animation
    
    enum Animation {
        static let quick = SwiftUI.Animation.easeInOut(duration: 0.2)
        static let standard = SwiftUI.Animation.easeInOut(duration: 0.3)
        static let smooth = SwiftUI.Animation.easeInOut(duration: 0.4)
        static let spring = SwiftUI.Animation.spring(response: 0.4, dampingFraction: 0.7)
    }
}

// MARK: - Nutrient Progress Ring

struct NutrientProgressRing: View {
    let progress: Double
    let color: Color
    let lineWidth: CGFloat
    let size: CGFloat
    
    init(progress: Double, color: Color, lineWidth: CGFloat = 6, size: CGFloat = 60) {
        self.progress = progress
        self.color = color
        self.lineWidth = lineWidth
        self.size = size
    }
    
    var body: some View {
        ZStack {
            Circle()
                .stroke(color.opacity(0.2), lineWidth: lineWidth)
            
            Circle()
                .trim(from: 0, to: min(progress, 1.0))
                .stroke(
                    color,
                    style: StrokeStyle(lineWidth: lineWidth, lineCap: .round)
                )
                .rotationEffect(.degrees(-90))
                .animation(NutritionDesign.Animation.smooth, value: progress)
        }
        .frame(width: size, height: size)
    }
}

// MARK: - Calorie Arc View

struct CalorieArcView: View {
    let consumed: Int
    let goal: Int
    let size: CGFloat
    
    private var progress: Double {
        guard goal > 0 else { return 0 }
        return Double(consumed) / Double(goal)
    }
    
    var body: some View {
        ZStack {
            // Background arc
            Circle()
                .trim(from: 0.15, to: 0.85)
                .stroke(
                    NutritionDesign.Colors.border,
                    style: StrokeStyle(lineWidth: 12, lineCap: .round)
                )
                .rotationEffect(.degrees(90))
            
            // Progress arc
            Circle()
                .trim(from: 0.15, to: 0.15 + (0.7 * min(progress, 1.0)))
                .stroke(
                    LinearGradient(
                        colors: [NutritionDesign.Colors.primary, NutritionDesign.Colors.primaryLight],
                        startPoint: .leading,
                        endPoint: .trailing
                    ),
                    style: StrokeStyle(lineWidth: 12, lineCap: .round)
                )
                .rotationEffect(.degrees(90))
                .animation(NutritionDesign.Animation.smooth, value: progress)
            
            // Center text
            VStack(spacing: 4) {
                Text("\(consumed)")
                    .font(NutritionDesign.Typography.calorieValue)
                    .foregroundColor(NutritionDesign.Colors.textPrimary)
                
                Text("kCal")
                    .font(NutritionDesign.Typography.caption1)
                    .foregroundColor(NutritionDesign.Colors.textSecondary)
            }
        }
        .frame(width: size, height: size)
    }
}

// MARK: - Macro Nutrient Bar

struct MacroNutrientBar: View {
    let protein: Double
    let carbs: Double
    let fat: Double
    let height: CGFloat
    
    private var total: Double {
        protein + carbs + fat
    }
    
    var body: some View {
        GeometryReader { geometry in
            HStack(spacing: 2) {
                if total > 0 {
                    Rectangle()
                        .fill(NutritionDesign.Colors.protein)
                        .frame(width: geometry.size.width * (protein / total))
                    
                    Rectangle()
                        .fill(NutritionDesign.Colors.carbs)
                        .frame(width: geometry.size.width * (carbs / total))
                    
                    Rectangle()
                        .fill(NutritionDesign.Colors.fat)
                        .frame(width: geometry.size.width * (fat / total))
                }
            }
            .clipShape(Capsule())
        }
        .frame(height: height)
    }
}

// MARK: - Food Image Placeholder (Enhanced NakaFit Style)

struct FoodImagePlaceholder: View {
    let size: CGFloat
    let cornerRadius: CGFloat
    var foodType: FoodImageType
    
    init(size: CGFloat = 80, cornerRadius: CGFloat = 12, foodType: FoodImageType = .generic) {
        self.size = size
        self.cornerRadius = cornerRadius
        self.foodType = foodType
    }
    
    var body: some View {
        ZStack {
            // Gradient background matching NakaFit style
            RoundedRectangle(cornerRadius: cornerRadius)
                .fill(
                    LinearGradient(
                        colors: foodType.gradientColors,
                        startPoint: .topLeading,
                        endPoint: .bottomTrailing
                    )
                )
                .frame(width: size, height: size)
            
            // Food icon
            Image(systemName: foodType.icon)
                .font(.system(size: size * 0.4, weight: .medium))
                .foregroundStyle(
                    LinearGradient(
                        colors: [.white, .white.opacity(0.8)],
                        startPoint: .top,
                        endPoint: .bottom
                    )
                )
            
            // Subtle shine overlay
            RoundedRectangle(cornerRadius: cornerRadius)
                .fill(
                    LinearGradient(
                        colors: [
                            Color.white.opacity(0.3),
                            Color.white.opacity(0.1),
                            Color.clear
                        ],
                        startPoint: .topLeading,
                        endPoint: .center
                    )
                )
                .frame(width: size, height: size)
        }
    }
}

// MARK: - Food Image Types

enum FoodImageType {
    case generic
    case breakfast
    case lunch
    case dinner
    case snack
    case salad
    case protein
    case fruit
    case grain
    case dairy
    case beverage
    
    var icon: String {
        switch self {
        case .generic: return "fork.knife"
        case .breakfast: return "sun.horizon.fill"
        case .lunch: return "sun.max.fill"
        case .dinner: return "moon.stars.fill"
        case .snack: return "sparkles"
        case .salad: return "leaf.fill"
        case .protein: return "bolt.fill"
        case .fruit: return "apple.logo"
        case .grain: return "circle.grid.3x3.fill"
        case .dairy: return "drop.fill"
        case .beverage: return "cup.and.saucer.fill"
        }
    }
    
    var gradientColors: [Color] {
        switch self {
        case .generic:
            return [NutritionDesign.Colors.primary, NutritionDesign.Colors.primaryLight]
        case .breakfast:
            return [Color(red: 1.0, green: 0.75, blue: 0.3), Color(red: 1.0, green: 0.6, blue: 0.2)]
        case .lunch:
            return [NutritionDesign.Colors.primary, NutritionDesign.Colors.primaryDark]
        case .dinner:
            return [Color(red: 0.6, green: 0.4, blue: 0.9), Color(red: 0.4, green: 0.2, blue: 0.7)]
        case .snack:
            return [Color(red: 0.35, green: 0.78, blue: 0.98), Color(red: 0.2, green: 0.6, blue: 0.9)]
        case .salad:
            return [Color(red: 0.3, green: 0.8, blue: 0.4), Color(red: 0.2, green: 0.65, blue: 0.3)]
        case .protein:
            return [Color(red: 0.9, green: 0.4, blue: 0.4), Color(red: 0.75, green: 0.25, blue: 0.25)]
        case .fruit:
            return [Color(red: 1.0, green: 0.5, blue: 0.3), Color(red: 0.9, green: 0.35, blue: 0.2)]
        case .grain:
            return [Color(red: 0.85, green: 0.7, blue: 0.4), Color(red: 0.7, green: 0.55, blue: 0.3)]
        case .dairy:
            return [Color(red: 0.9, green: 0.9, blue: 0.95), Color(red: 0.75, green: 0.8, blue: 0.9)]
        case .beverage:
            return [Color(red: 0.4, green: 0.7, blue: 0.9), Color(red: 0.3, green: 0.55, blue: 0.8)]
        }
    }
}

// MARK: - Enhanced Food Card Image (NakaFit Style with Photo-like appearance)

struct FoodCardImage: View {
    let size: CGFloat
    let cornerRadius: CGFloat
    let foodType: FoodImageType
    let showOverlay: Bool
    
    init(size: CGFloat = 120, cornerRadius: CGFloat = 16, foodType: FoodImageType = .generic, showOverlay: Bool = true) {
        self.size = size
        self.cornerRadius = cornerRadius
        self.foodType = foodType
        self.showOverlay = showOverlay
    }
    
    var body: some View {
        ZStack {
            // Main gradient background
            RoundedRectangle(cornerRadius: cornerRadius)
                .fill(
                    LinearGradient(
                        colors: foodType.gradientColors + [foodType.gradientColors.last?.opacity(0.8) ?? .clear],
                        startPoint: .topLeading,
                        endPoint: .bottomTrailing
                    )
                )
            
            // Decorative circles (food-like appearance)
            GeometryReader { geo in
                Circle()
                    .fill(Color.white.opacity(0.15))
                    .frame(width: geo.size.width * 0.6)
                    .offset(x: -geo.size.width * 0.2, y: geo.size.height * 0.3)
                
                Circle()
                    .fill(Color.white.opacity(0.1))
                    .frame(width: geo.size.width * 0.4)
                    .offset(x: geo.size.width * 0.5, y: -geo.size.height * 0.1)
                
                Circle()
                    .fill(Color.white.opacity(0.08))
                    .frame(width: geo.size.width * 0.3)
                    .offset(x: geo.size.width * 0.6, y: geo.size.height * 0.6)
            }
            
            // Center icon
            VStack(spacing: 8) {
                Image(systemName: foodType.icon)
                    .font(.system(size: size * 0.3, weight: .semibold))
                    .foregroundColor(.white)
                    .shadow(color: .black.opacity(0.2), radius: 4, x: 0, y: 2)
            }
            
            // Top shine
            if showOverlay {
                VStack {
                    RoundedRectangle(cornerRadius: cornerRadius)
                        .fill(
                            LinearGradient(
                                colors: [
                                    Color.white.opacity(0.4),
                                    Color.white.opacity(0.1),
                                    Color.clear
                                ],
                                startPoint: .top,
                                endPoint: .center
                            )
                        )
                        .frame(height: size * 0.5)
                    Spacer()
                }
            }
        }
        .frame(width: size, height: size)
        .clipShape(RoundedRectangle(cornerRadius: cornerRadius))
    }
}

// MARK: - Woman Illustration (NakaFit Banner Style)

struct WomanIllustration: View {
    let size: CGFloat
    
    init(size: CGFloat = 120) {
        self.size = size
    }
    
    var body: some View {
        ZStack {
            // Woman figure illustration
            VStack(spacing: 0) {
                // Head
                ZStack {
                    // Hair
                    Ellipse()
                        .fill(Color(red: 0.4, green: 0.25, blue: 0.15))
                        .frame(width: size * 0.35, height: size * 0.28)
                        .offset(y: size * 0.02)
                    
                    // Face
                    Ellipse()
                        .fill(Color(red: 0.96, green: 0.87, blue: 0.78))
                        .frame(width: size * 0.25, height: size * 0.22)
                    
                    // Hair bangs
                    Path { path in
                        path.move(to: CGPoint(x: size * 0.12, y: 0))
                        path.addQuadCurve(
                            to: CGPoint(x: size * 0.23, y: 0),
                            control: CGPoint(x: size * 0.175, y: size * 0.05)
                        )
                    }
                    .fill(Color(red: 0.4, green: 0.25, blue: 0.15))
                    .offset(x: -size * 0.05, y: -size * 0.08)
                }
                .frame(height: size * 0.28)
                
                // Body - Purple workout top
                ZStack {
                    // Torso
                    Path { path in
                        path.move(to: CGPoint(x: size * 0.35, y: 0))
                        path.addLine(to: CGPoint(x: size * 0.65, y: 0))
                        path.addLine(to: CGPoint(x: size * 0.6, y: size * 0.35))
                        path.addLine(to: CGPoint(x: size * 0.4, y: size * 0.35))
                        path.closeSubpath()
                    }
                    .fill(
                        LinearGradient(
                            colors: [
                                NutritionDesign.Colors.primary,
                                NutritionDesign.Colors.primaryLight
                            ],
                            startPoint: .top,
                            endPoint: .bottom
                        )
                    )
                    
                    // Arms
                    // Left arm (raised)
                    Path { path in
                        path.move(to: CGPoint(x: size * 0.35, y: size * 0.05))
                        path.addQuadCurve(
                            to: CGPoint(x: size * 0.15, y: -size * 0.1),
                            control: CGPoint(x: size * 0.2, y: size * 0.02)
                        )
                    }
                    .stroke(Color(red: 0.96, green: 0.87, blue: 0.78), style: StrokeStyle(lineWidth: size * 0.06, lineCap: .round))
                    
                    // Right arm
                    Path { path in
                        path.move(to: CGPoint(x: size * 0.65, y: size * 0.05))
                        path.addQuadCurve(
                            to: CGPoint(x: size * 0.85, y: size * 0.15),
                            control: CGPoint(x: size * 0.78, y: size * 0.05)
                        )
                    }
                    .stroke(Color(red: 0.96, green: 0.87, blue: 0.78), style: StrokeStyle(lineWidth: size * 0.06, lineCap: .round))
                }
                .frame(height: size * 0.35)
                
                // Legs - Pink/coral pants
                HStack(spacing: size * 0.02) {
                    // Left leg
                    RoundedRectangle(cornerRadius: size * 0.03)
                        .fill(
                            LinearGradient(
                                colors: [
                                    Color(red: 1.0, green: 0.6, blue: 0.5),
                                    Color(red: 0.95, green: 0.5, blue: 0.45)
                                ],
                                startPoint: .top,
                                endPoint: .bottom
                            )
                        )
                        .frame(width: size * 0.12, height: size * 0.35)
                    
                    // Right leg
                    RoundedRectangle(cornerRadius: size * 0.03)
                        .fill(
                            LinearGradient(
                                colors: [
                                    Color(red: 1.0, green: 0.6, blue: 0.5),
                                    Color(red: 0.95, green: 0.5, blue: 0.45)
                                ],
                                startPoint: .top,
                                endPoint: .bottom
                            )
                        )
                        .frame(width: size * 0.12, height: size * 0.35)
                }
                .frame(height: size * 0.35)
            }
        }
        .frame(width: size, height: size)
    }
}

// MARK: - Realistic Food Bowl Image

struct FoodBowlImage: View {
    let size: CGFloat
    let cornerRadius: CGFloat
    let bowlType: FoodBowlType
    
    init(size: CGFloat = 160, cornerRadius: CGFloat = 16, bowlType: FoodBowlType = .salad) {
        self.size = size
        self.cornerRadius = cornerRadius
        self.bowlType = bowlType
    }
    
    var body: some View {
        ZStack {
            // Background
            RoundedRectangle(cornerRadius: cornerRadius)
                .fill(bowlType.backgroundColor)
            
            // Bowl
            ZStack {
                // Bowl shadow
                Ellipse()
                    .fill(Color.black.opacity(0.1))
                    .frame(width: size * 0.7, height: size * 0.25)
                    .offset(y: size * 0.15)
                
                // Bowl base
                Ellipse()
                    .fill(
                        LinearGradient(
                            colors: [Color.white, Color(white: 0.95)],
                            startPoint: .top,
                            endPoint: .bottom
                        )
                    )
                    .frame(width: size * 0.65, height: size * 0.35)
                    .offset(y: size * 0.05)
                
                // Food contents
                ZStack {
                    // Base layer (rice/grains)
                    Ellipse()
                        .fill(bowlType.baseColor)
                        .frame(width: size * 0.55, height: size * 0.25)
                    
                    // Food items on top
                    ForEach(0..<bowlType.toppingCount, id: \.self) { index in
                        let angle = Double(index) * (360.0 / Double(bowlType.toppingCount))
                        let radius = size * 0.15
                        let xOffset = cos(angle * .pi / 180) * radius
                        let yOffset = sin(angle * .pi / 180) * radius * 0.5
                        
                        Circle()
                            .fill(bowlType.toppingColors[index % bowlType.toppingColors.count])
                            .frame(width: size * 0.12, height: size * 0.08)
                            .offset(x: xOffset, y: yOffset - size * 0.02)
                    }
                    
                    // Center topping (protein)
                    if bowlType.hasProtein {
                        RoundedRectangle(cornerRadius: 4)
                            .fill(bowlType.proteinColor)
                            .frame(width: size * 0.2, height: size * 0.12)
                            .rotationEffect(.degrees(-15))
                            .offset(y: -size * 0.02)
                    }
                }
                .offset(y: -size * 0.02)
            }
            
            // Shine overlay
            VStack {
                RoundedRectangle(cornerRadius: cornerRadius)
                    .fill(
                        LinearGradient(
                            colors: [
                                Color.white.opacity(0.3),
                                Color.clear
                            ],
                            startPoint: .top,
                            endPoint: .center
                        )
                    )
                    .frame(height: size * 0.4)
                Spacer()
            }
        }
        .frame(width: size, height: size)
        .clipShape(RoundedRectangle(cornerRadius: cornerRadius))
    }
}

enum FoodBowlType {
    case salad
    case chicken
    case poke
    case breakfast
    case fruit
    
    var backgroundColor: LinearGradient {
        switch self {
        case .salad:
            return LinearGradient(colors: [Color(red: 0.95, green: 0.98, blue: 0.95), Color(red: 0.9, green: 0.95, blue: 0.9)], startPoint: .topLeading, endPoint: .bottomTrailing)
        case .chicken:
            return LinearGradient(colors: [Color(red: 0.98, green: 0.96, blue: 0.92), Color(red: 0.95, green: 0.92, blue: 0.88)], startPoint: .topLeading, endPoint: .bottomTrailing)
        case .poke:
            return LinearGradient(colors: [Color(red: 0.95, green: 0.95, blue: 0.98), Color(red: 0.92, green: 0.92, blue: 0.96)], startPoint: .topLeading, endPoint: .bottomTrailing)
        case .breakfast:
            return LinearGradient(colors: [Color(red: 1.0, green: 0.98, blue: 0.94), Color(red: 0.98, green: 0.95, blue: 0.9)], startPoint: .topLeading, endPoint: .bottomTrailing)
        case .fruit:
            return LinearGradient(colors: [Color(red: 1.0, green: 0.96, blue: 0.94), Color(red: 0.98, green: 0.92, blue: 0.9)], startPoint: .topLeading, endPoint: .bottomTrailing)
        }
    }
    
    var baseColor: Color {
        switch self {
        case .salad: return Color(red: 0.6, green: 0.8, blue: 0.5)
        case .chicken: return Color(red: 0.95, green: 0.9, blue: 0.8)
        case .poke: return Color(red: 0.95, green: 0.95, blue: 0.95)
        case .breakfast: return Color(red: 0.95, green: 0.85, blue: 0.6)
        case .fruit: return Color(red: 1.0, green: 0.9, blue: 0.85)
        }
    }
    
    var toppingColors: [Color] {
        switch self {
        case .salad:
            return [Color(red: 0.2, green: 0.6, blue: 0.3), Color(red: 0.9, green: 0.3, blue: 0.2), Color(red: 1.0, green: 0.8, blue: 0.2), Color(red: 0.5, green: 0.7, blue: 0.4)]
        case .chicken:
            return [Color(red: 0.3, green: 0.6, blue: 0.3), Color(red: 0.85, green: 0.75, blue: 0.5), Color(red: 0.6, green: 0.5, blue: 0.3)]
        case .poke:
            return [Color(red: 0.9, green: 0.4, blue: 0.3), Color(red: 0.3, green: 0.7, blue: 0.4), Color(red: 1.0, green: 0.6, blue: 0.3)]
        case .breakfast:
            return [Color(red: 1.0, green: 0.85, blue: 0.4), Color(red: 0.9, green: 0.3, blue: 0.2), Color(red: 0.4, green: 0.7, blue: 0.3)]
        case .fruit:
            return [Color(red: 1.0, green: 0.5, blue: 0.3), Color(red: 0.9, green: 0.2, blue: 0.3), Color(red: 1.0, green: 0.8, blue: 0.2), Color(red: 0.6, green: 0.3, blue: 0.6)]
        }
    }
    
    var toppingCount: Int {
        switch self {
        case .salad: return 6
        case .chicken: return 5
        case .poke: return 6
        case .breakfast: return 4
        case .fruit: return 5
        }
    }
    
    var hasProtein: Bool {
        switch self {
        case .salad, .chicken, .poke: return true
        case .breakfast, .fruit: return false
        }
    }
    
    var proteinColor: Color {
        switch self {
        case .salad, .chicken: return Color(red: 0.85, green: 0.7, blue: 0.5)
        case .poke: return Color(red: 0.9, green: 0.4, blue: 0.35)
        default: return .clear
        }
    }
}

// MARK: - Fruit Image (Orange, Apple, etc.)

struct FruitImage: View {
    let size: CGFloat
    let fruitType: FruitType
    
    var body: some View {
        ZStack {
            // Background
            Circle()
                .fill(fruitType.backgroundColor)
                .frame(width: size, height: size)
            
            // Fruit
            ZStack {
                // Main fruit body
                Circle()
                    .fill(
                        RadialGradient(
                            colors: fruitType.colors,
                            center: .center,
                            startRadius: 0,
                            endRadius: size * 0.4
                        )
                    )
                    .frame(width: size * 0.7, height: size * 0.7)
                
                // Highlight
                Circle()
                    .fill(Color.white.opacity(0.4))
                    .frame(width: size * 0.15, height: size * 0.1)
                    .offset(x: -size * 0.15, y: -size * 0.15)
                
                // Stem/leaf for applicable fruits
                if fruitType.hasStem {
                    VStack(spacing: 0) {
                        // Stem
                        RoundedRectangle(cornerRadius: 2)
                            .fill(Color(red: 0.4, green: 0.3, blue: 0.2))
                            .frame(width: size * 0.04, height: size * 0.08)
                        
                        // Leaf
                        Ellipse()
                            .fill(Color(red: 0.3, green: 0.6, blue: 0.2))
                            .frame(width: size * 0.12, height: size * 0.06)
                            .rotationEffect(.degrees(30))
                            .offset(x: size * 0.04)
                    }
                    .offset(y: -size * 0.35)
                }
            }
        }
        .frame(width: size, height: size)
    }
}

enum FruitType {
    case orange
    case apple
    case banana
    case strawberry
    
    var colors: [Color] {
        switch self {
        case .orange: return [Color(red: 1.0, green: 0.7, blue: 0.2), Color(red: 1.0, green: 0.5, blue: 0.1)]
        case .apple: return [Color(red: 0.9, green: 0.2, blue: 0.2), Color(red: 0.7, green: 0.1, blue: 0.1)]
        case .banana: return [Color(red: 1.0, green: 0.9, blue: 0.4), Color(red: 0.95, green: 0.8, blue: 0.2)]
        case .strawberry: return [Color(red: 0.95, green: 0.2, blue: 0.3), Color(red: 0.8, green: 0.1, blue: 0.2)]
        }
    }
    
    var backgroundColor: LinearGradient {
        switch self {
        case .orange: return LinearGradient(colors: [Color(red: 1.0, green: 0.95, blue: 0.9), Color(red: 1.0, green: 0.9, blue: 0.85)], startPoint: .top, endPoint: .bottom)
        case .apple: return LinearGradient(colors: [Color(red: 1.0, green: 0.95, blue: 0.95), Color(red: 0.98, green: 0.9, blue: 0.9)], startPoint: .top, endPoint: .bottom)
        case .banana: return LinearGradient(colors: [Color(red: 1.0, green: 0.98, blue: 0.9), Color(red: 0.98, green: 0.95, blue: 0.85)], startPoint: .top, endPoint: .bottom)
        case .strawberry: return LinearGradient(colors: [Color(red: 1.0, green: 0.95, blue: 0.95), Color(red: 0.98, green: 0.9, blue: 0.9)], startPoint: .top, endPoint: .bottom)
        }
    }
    
    var hasStem: Bool {
        switch self {
        case .orange, .apple, .strawberry: return true
        case .banana: return false
        }
    }
}

// MARK: - Scan Frame Overlay

struct ScanFrameOverlay: View {
    let size: CGFloat
    
    var body: some View {
        ZStack {
            // Corner brackets
            VStack {
                HStack {
                    ScanCorner(rotation: 0)
                    Spacer()
                    ScanCorner(rotation: 90)
                }
                Spacer()
                HStack {
                    ScanCorner(rotation: 270)
                    Spacer()
                    ScanCorner(rotation: 180)
                }
            }
        }
        .frame(width: size, height: size)
    }
}

struct ScanCorner: View {
    let rotation: Double
    
    var body: some View {
        Path { path in
            path.move(to: CGPoint(x: 0, y: 30))
            path.addLine(to: CGPoint(x: 0, y: 8))
            path.addQuadCurve(to: CGPoint(x: 8, y: 0), control: CGPoint(x: 0, y: 0))
            path.addLine(to: CGPoint(x: 30, y: 0))
        }
        .stroke(NutritionDesign.Colors.primary, style: StrokeStyle(lineWidth: 4, lineCap: .round))
        .frame(width: 30, height: 30)
        .rotationEffect(.degrees(rotation))
    }
}

// MARK: - Nutrition Tag Chip

struct NutritionTagChip: View {
    let title: String
    let isSelected: Bool
    let action: () -> Void
    
    var body: some View {
        Button(action: action) {
            Text(title)
                .font(NutritionDesign.Typography.footnote)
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

// MARK: - Daily Value Indicator

struct DailyValueIndicator: View {
    let nutrient: String
    let value: String
    let percentage: Int
    let color: Color
    
    var body: some View {
        VStack(spacing: NutritionDesign.Spacing.xs) {
            ZStack {
                Circle()
                    .stroke(color.opacity(0.2), lineWidth: 4)
                    .frame(width: 44, height: 44)
                
                Circle()
                    .trim(from: 0, to: Double(percentage) / 100.0)
                    .stroke(color, style: StrokeStyle(lineWidth: 4, lineCap: .round))
                    .frame(width: 44, height: 44)
                    .rotationEffect(.degrees(-90))
                
                Text("\(percentage)%")
                    .font(NutritionDesign.Typography.caption2)
                    .foregroundColor(NutritionDesign.Colors.textPrimary)
            }
            
            Text(value)
                .font(NutritionDesign.Typography.footnoteBold)
                .foregroundColor(NutritionDesign.Colors.textPrimary)
            
            Text(nutrient)
                .font(NutritionDesign.Typography.caption2)
                .foregroundColor(NutritionDesign.Colors.textSecondary)
        }
    }
}
