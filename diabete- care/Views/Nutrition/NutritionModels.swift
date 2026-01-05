//
//  NutritionModels.swift
//  diabete- care
//
//  SwiftData Models for Nutrition Module
//  Enhanced with Diabetes-Specific Features (GI, Net Carbs, etc.)
//

import SwiftUI
import SwiftData
import Foundation

// MARK: - Glycemic Index Category (For Diabetes Management)

enum GICategory: String, Codable, CaseIterable {
    case low = "Low"
    case medium = "Medium"
    case high = "High"
    case none = "None" // For foods with 0 carbs
    
    var color: Color {
        switch self {
        case .low: return Color(red: 0.2, green: 0.78, blue: 0.35) // Green
        case .medium: return Color(red: 1.0, green: 0.75, blue: 0.0) // Amber/Yellow
        case .high: return Color(red: 0.95, green: 0.35, blue: 0.35) // Red
        case .none: return Color(red: 0.5, green: 0.5, blue: 0.55) // Gray
        }
    }
    
    var icon: String {
        switch self {
        case .low: return "checkmark.circle.fill"
        case .medium: return "exclamationmark.circle.fill"
        case .high: return "exclamationmark.triangle.fill"
        case .none: return "circle.fill"
        }
    }
    
    var description: String {
        switch self {
        case .low: return "Good for blood sugar"
        case .medium: return "Moderate impact"
        case .high: return "Spikes blood sugar"
        case .none: return "No carbs"
        }
    }
    
    var rangeText: String {
        switch self {
        case .low: return "≤55"
        case .medium: return "56-69"
        case .high: return "≥70"
        case .none: return "0"
        }
    }
}

// MARK: - Diabetic Rating (How suitable for diabetics)

enum DiabeticRating: String, Codable {
    case excellent = "Excellent"
    case good = "Good"
    case moderate = "Moderate"
    case caution = "Caution"
    
    var color: Color {
        switch self {
        case .excellent: return Color(red: 0.2, green: 0.78, blue: 0.35)
        case .good: return Color(red: 0.35, green: 0.78, blue: 0.65)
        case .moderate: return Color(red: 1.0, green: 0.75, blue: 0.0)
        case .caution: return Color(red: 0.95, green: 0.35, blue: 0.35)
        }
    }
    
    var icon: String {
        switch self {
        case .excellent: return "star.fill"
        case .good: return "hand.thumbsup.fill"
        case .moderate: return "minus.circle.fill"
        case .caution: return "exclamationmark.triangle.fill"
        }
    }
    
    var badgeText: String {
        switch self {
        case .excellent: return "💚 Diabetic Friendly"
        case .good: return "✓ Good Choice"
        case .moderate: return "⚠️ Moderate"
        case .caution: return "⚠️ Limit This"
        }
    }
}

// MARK: - Nutrition Meal Type Enum

enum NutritionMealType: String, Codable, CaseIterable, Identifiable {
    case breakfast = "Breakfast"
    case lunch = "Lunch"
    case dinner = "Dinner"
    case snack = "Snack"
    
    var id: String { rawValue }
    
    var icon: String {
        switch self {
        case .breakfast: return "sun.horizon.fill"
        case .lunch: return "sun.max.fill"
        case .dinner: return "moon.fill"
        case .snack: return "sparkles"
        }
    }
    
    var color: Color {
        switch self {
        case .breakfast: return NutritionDesign.Colors.breakfast
        case .lunch: return NutritionDesign.Colors.lunch
        case .dinner: return NutritionDesign.Colors.dinner
        case .snack: return NutritionDesign.Colors.snack
        }
    }
    
    var timeRange: String {
        switch self {
        case .breakfast: return "07:00 am - 09:00 am"
        case .lunch: return "12:00 pm - 02:00 pm"
        case .dinner: return "06:00 pm - 08:00 pm"
        case .snack: return "Anytime"
        }
    }
    
    // Recommended carb allocation per meal for diabetics
    var recommendedCarbPercentage: Int {
        switch self {
        case .breakfast: return 25
        case .lunch: return 30
        case .dinner: return 30
        case .snack: return 15
        }
    }
}

// MARK: - Food Category Enum

enum FoodCategory: String, Codable, CaseIterable, Identifiable {
    case vegetables = "Vegetables"
    case fruits = "Fruits"
    case protein = "Protein"
    case grains = "Grains"
    case dairy = "Dairy"
    case beverages = "Beverages"
    case snacks = "Snacks"
    case desserts = "Desserts"
    
    var id: String { rawValue }
    
    var icon: String {
        switch self {
        case .vegetables: return "leaf.fill"
        case .fruits: return "apple.logo"
        case .protein: return "bolt.fill"
        case .grains: return "circle.grid.3x3.fill"
        case .dairy: return "drop.fill"
        case .beverages: return "cup.and.saucer.fill"
        case .snacks: return "sparkles"
        case .desserts: return "birthday.cake.fill"
        }
    }
}

// MARK: - Dietary Tag Enum

enum DietaryTag: String, Codable, CaseIterable, Identifiable {
    case vegetarian = "Vegetarian"
    case vegan = "Vegan"
    case glutenFree = "Gluten-Free"
    case dairyFree = "Dairy-Free"
    case nutFree = "Nut-Free"
    case lowCarb = "Low Carb"
    case highProtein = "High Protein"
    case organic = "Organic"
    case keto = "Keto"
    case paleo = "Paleo"
    
    var id: String { rawValue }
}

// MARK: - Food Item Model (Enhanced for Diabetes)

/// SwiftData model for storing food items with diabetes-specific properties
@Model
final class FoodItem {
    @Attribute(.unique) var id: UUID
    var name: String
    var genericName: String?
    var brand: String?
    var barcode: String?
    var imageName: String?
    var imageURL: String? // For remote images
    var category: String // FoodCategory raw value
    var dietaryTags: [String] // DietaryTag raw values
    
    // Nutrition per serving
    var servingSize: Double
    var servingUnit: String
    var calories: Int
    var protein: Double
    var carbs: Double
    var fat: Double
    var fiber: Double
    var sugar: Double
    var addedSugar: Double // Added sugars (important for diabetics)
    var sodium: Double
    
    // DIABETES-SPECIFIC: Glycemic Index (0-100 scale)
    // Low: 0-55, Medium: 56-69, High: 70+
    var glycemicIndex: Int
    
    // Vitamins & Minerals (percentage of daily value)
    var vitaminA: Int
    var vitaminC: Int
    var vitaminD: Int
    var calcium: Int
    var iron: Int
    var potassium: Int
    
    // Timestamps
    var createdAt: Date
    var updatedAt: Date
    
    // Favorite/frequently used
    var isFavorite: Bool
    var useCount: Int
    
    init(
        id: UUID = UUID(),
        name: String,
        genericName: String? = nil,
        brand: String? = nil,
        barcode: String? = nil,
        imageName: String? = nil,
        imageURL: String? = nil,
        category: FoodCategory = .snacks,
        dietaryTags: [DietaryTag] = [],
        servingSize: Double = 100,
        servingUnit: String = "g",
        calories: Int = 0,
        protein: Double = 0,
        carbs: Double = 0,
        fat: Double = 0,
        fiber: Double = 0,
        sugar: Double = 0,
        addedSugar: Double = 0,
        sodium: Double = 0,
        glycemicIndex: Int = 0,
        vitaminA: Int = 0,
        vitaminC: Int = 0,
        vitaminD: Int = 0,
        calcium: Int = 0,
        iron: Int = 0,
        potassium: Int = 0,
        isFavorite: Bool = false,
        useCount: Int = 0
    ) {
        self.id = id
        self.name = name
        self.genericName = genericName
        self.brand = brand
        self.barcode = barcode
        self.imageName = imageName
        self.imageURL = imageURL
        self.category = category.rawValue
        self.dietaryTags = dietaryTags.map { $0.rawValue }
        self.servingSize = servingSize
        self.servingUnit = servingUnit
        self.calories = calories
        self.protein = protein
        self.carbs = carbs
        self.fat = fat
        self.fiber = fiber
        self.sugar = sugar
        self.addedSugar = addedSugar
        self.sodium = sodium
        self.glycemicIndex = glycemicIndex
        self.vitaminA = vitaminA
        self.vitaminC = vitaminC
        self.vitaminD = vitaminD
        self.calcium = calcium
        self.iron = iron
        self.potassium = potassium
        self.createdAt = Date()
        self.updatedAt = Date()
        self.isFavorite = isFavorite
        self.useCount = useCount
    }
    
    var foodCategory: FoodCategory {
        FoodCategory(rawValue: category) ?? .snacks
    }
    
    var tags: [DietaryTag] {
        dietaryTags.compactMap { DietaryTag(rawValue: $0) }
    }
    
    // MARK: - Diabetes-Specific Computed Properties
    
    /// Net Carbs = Total Carbs - Fiber (what actually affects blood sugar)
    var netCarbs: Double {
        max(0, carbs - fiber)
    }
    
    /// Natural sugars = Total sugar - Added sugar
    var naturalSugar: Double {
        max(0, sugar - addedSugar)
    }
    
    /// Glycemic Load = (GI × Net Carbs) / 100
    /// Low: <10, Medium: 10-19, High: >20
    var glycemicLoad: Double {
        guard glycemicIndex > 0, netCarbs > 0 else { return 0 }
        return (Double(glycemicIndex) * netCarbs) / 100.0
    }
    
    /// GI Category based on glycemic index value
    var giCategory: GICategory {
        if carbs == 0 || glycemicIndex == 0 {
            return .none
        }
        switch glycemicIndex {
        case 0...55: return .low
        case 56...69: return .medium
        default: return .high
        }
    }
    
    /// Overall diabetic rating based on GI and net carbs
    var diabeticRating: DiabeticRating {
        // Zero/very low carb foods are excellent
        if netCarbs <= 5 {
            return .excellent
        }
        
        // Low GI with moderate carbs is good
        if glycemicIndex <= 55 && netCarbs <= 25 {
            return glycemicIndex <= 40 ? .excellent : .good
        }
        
        // Medium GI or moderate carbs
        if glycemicIndex <= 69 && netCarbs <= 35 {
            return .moderate
        }
        
        // High GI or high carbs - use caution
        return .caution
    }
    
    /// Whether this food is considered diabetic-friendly
    var isDiabeticFriendly: Bool {
        diabeticRating == .excellent || diabeticRating == .good
    }
    
    /// Glycemic Load category
    var glCategory: String {
        switch glycemicLoad {
        case 0: return "None"
        case 0.1...10: return "Low"
        case 10.1...19: return "Medium"
        default: return "High"
        }
    }
}

// MARK: - Meal Entry Model (Enhanced for Diabetes)

/// SwiftData model for storing meal entries with food items
@Model
final class NutritionMealEntry {
    @Attribute(.unique) var id: UUID
    var mealType: String // NutritionMealType raw value
    var date: Date
    var foodItemsData: Data? // Encoded MealFoodItem array
    var notes: String?
    var photoData: Data?
    var createdAt: Date
    
    // Pre/Post meal glucose (for correlation)
    var preMealGlucose: Int?
    var postMealGlucose: Int?
    var glucoseResponseNotes: String?
    
    init(
        id: UUID = UUID(),
        mealType: NutritionMealType,
        date: Date = Date(),
        foodItems: [MealFoodItem] = [],
        notes: String? = nil,
        photoData: Data? = nil,
        preMealGlucose: Int? = nil,
        postMealGlucose: Int? = nil
    ) {
        self.id = id
        self.mealType = mealType.rawValue
        self.date = date
        self.foodItemsData = try? JSONEncoder().encode(foodItems)
        self.notes = notes
        self.photoData = photoData
        self.createdAt = Date()
        self.preMealGlucose = preMealGlucose
        self.postMealGlucose = postMealGlucose
    }
    
    // Decode food items from stored data
    var foodItems: [MealFoodItem] {
        get {
            guard let data = foodItemsData else { return [] }
            return (try? JSONDecoder().decode([MealFoodItem].self, from: data)) ?? []
        }
        set {
            foodItemsData = try? JSONEncoder().encode(newValue)
        }
    }
    
    var type: NutritionMealType {
        NutritionMealType(rawValue: mealType) ?? .snack
    }
    
    var totalCalories: Int {
        foodItems.reduce(0) { $0 + $1.totalCalories }
    }
    
    var totalProtein: Double {
        foodItems.reduce(0) { $0 + $1.totalProtein }
    }
    
    var totalCarbs: Double {
        foodItems.reduce(0) { $0 + $1.totalCarbs }
    }
    
    var totalFat: Double {
        foodItems.reduce(0) { $0 + $1.totalFat }
    }
    
    // MARK: - Diabetes-Specific Computed Properties
    
    var totalFiber: Double {
        foodItems.reduce(0) { $0 + $1.totalFiber }
    }
    
    /// Total Net Carbs for the meal (what affects blood sugar)
    var totalNetCarbs: Double {
        foodItems.reduce(0) { $0 + $1.totalNetCarbs }
    }
    
    /// Average GI of the meal (weighted by carb content)
    var averageGI: Int {
        let totalCarbs = foodItems.reduce(0.0) { $0 + $1.totalCarbs }
        guard totalCarbs > 0 else { return 0 }
        
        let weightedSum = foodItems.reduce(0.0) { sum, item in
            sum + (Double(item.glycemicIndex) * item.totalCarbs)
        }
        return Int(weightedSum / totalCarbs)
    }
    
    /// GI Category for the entire meal
    var mealGICategory: GICategory {
        let avgGI = averageGI
        if totalCarbs == 0 || avgGI == 0 {
            return .none
        }
        switch avgGI {
        case 0...55: return .low
        case 56...69: return .medium
        default: return .high
        }
    }
    
    /// Total Glycemic Load of the meal
    var totalGlycemicLoad: Double {
        foodItems.reduce(0.0) { sum, item in
            let gl = (Double(item.glycemicIndex) * item.totalNetCarbs) / 100.0
            return sum + gl
        }
    }
}

// MARK: - Meal Food Item (for portion tracking - Enhanced for Diabetes)

struct MealFoodItem: Codable, Identifiable {
    var id: UUID
    var foodItemId: UUID
    var foodName: String
    var servings: Double
    var servingSize: Double
    var servingUnit: String
    var caloriesPerServing: Int
    var proteinPerServing: Double
    var carbsPerServing: Double
    var fatPerServing: Double
    var fiberPerServing: Double // NEW: For net carbs calculation
    var glycemicIndex: Int // NEW: GI of the food
    
    init(
        id: UUID = UUID(),
        foodItemId: UUID,
        foodName: String,
        servings: Double = 1.0,
        servingSize: Double = 100,
        servingUnit: String = "g",
        caloriesPerServing: Int = 0,
        proteinPerServing: Double = 0,
        carbsPerServing: Double = 0,
        fatPerServing: Double = 0,
        fiberPerServing: Double = 0,
        glycemicIndex: Int = 0
    ) {
        self.id = id
        self.foodItemId = foodItemId
        self.foodName = foodName
        self.servings = servings
        self.servingSize = servingSize
        self.servingUnit = servingUnit
        self.caloriesPerServing = caloriesPerServing
        self.proteinPerServing = proteinPerServing
        self.carbsPerServing = carbsPerServing
        self.fatPerServing = fatPerServing
        self.fiberPerServing = fiberPerServing
        self.glycemicIndex = glycemicIndex
    }
    
    var totalCalories: Int {
        Int(Double(caloriesPerServing) * servings)
    }
    
    var totalProtein: Double {
        proteinPerServing * servings
    }
    
    var totalCarbs: Double {
        carbsPerServing * servings
    }
    
    var totalFat: Double {
        fatPerServing * servings
    }
    
    var totalFiber: Double {
        fiberPerServing * servings
    }
    
    /// Net carbs = Total carbs - Fiber
    var totalNetCarbs: Double {
        max(0, totalCarbs - totalFiber)
    }
    
    /// GI Category for this food item
    var giCategory: GICategory {
        if carbsPerServing == 0 || glycemicIndex == 0 {
            return .none
        }
        switch glycemicIndex {
        case 0...55: return .low
        case 56...69: return .medium
        default: return .high
        }
    }
}

// MARK: - Daily Nutrition Goal (Enhanced for Diabetes)

/// SwiftData model for storing user's daily nutrition goals
@Model
final class DailyNutritionGoal {
    @Attribute(.unique) var id: UUID
    var calorieGoal: Int
    var proteinGoal: Double
    var carbsGoal: Double // Total carbs
    var netCarbsGoal: Double // Net carbs goal (more important for diabetics)
    var fatGoal: Double
    var fiberGoal: Double
    var waterGoal: Double // in ml
    var weightGoal: Double // in kg
    
    // Diabetes-specific goals
    var targetGlucoseMin: Int // Target glucose range minimum (mg/dL)
    var targetGlucoseMax: Int // Target glucose range maximum (mg/dL)
    var carbsPerMealMax: Double // Maximum carbs per meal
    var insulinToCarbRatio: Double? // Units of insulin per gram of carbs
    
    var createdAt: Date
    var updatedAt: Date
    
    init(
        id: UUID = UUID(),
        calorieGoal: Int = 2000,
        proteinGoal: Double = 50,
        carbsGoal: Double = 250,
        netCarbsGoal: Double = 130, // Typical diabetic net carb goal
        fatGoal: Double = 65,
        fiberGoal: Double = 25,
        waterGoal: Double = 2500,
        weightGoal: Double = 70,
        targetGlucoseMin: Int = 70,
        targetGlucoseMax: Int = 140,
        carbsPerMealMax: Double = 45,
        insulinToCarbRatio: Double? = nil
    ) {
        self.id = id
        self.calorieGoal = calorieGoal
        self.proteinGoal = proteinGoal
        self.carbsGoal = carbsGoal
        self.netCarbsGoal = netCarbsGoal
        self.fatGoal = fatGoal
        self.fiberGoal = fiberGoal
        self.waterGoal = waterGoal
        self.weightGoal = weightGoal
        self.targetGlucoseMin = targetGlucoseMin
        self.targetGlucoseMax = targetGlucoseMax
        self.carbsPerMealMax = carbsPerMealMax
        self.insulinToCarbRatio = insulinToCarbRatio
        self.createdAt = Date()
        self.updatedAt = Date()
    }
}

// MARK: - Suggested Meal (Enhanced for Diabetes)

struct SuggestedMeal: Identifiable {
    let id = UUID()
    let name: String
    let description: String
    let imageName: String
    let imageURL: String? // For remote images
    let calories: Int
    let carbs: Double // Total carbs
    let fiber: Double
    let protein: Double
    let fat: Double
    let glycemicIndex: Int
    let prepTime: Int // minutes
    let ingredients: [String]
    let tags: [DietaryTag]
    let mealType: NutritionMealType
    
    init(
        name: String,
        description: String,
        imageName: String,
        imageURL: String? = nil,
        calories: Int,
        carbs: Double = 0,
        fiber: Double = 0,
        protein: Double = 0,
        fat: Double = 0,
        glycemicIndex: Int = 0,
        prepTime: Int,
        ingredients: [String],
        tags: [DietaryTag],
        mealType: NutritionMealType
    ) {
        self.name = name
        self.description = description
        self.imageName = imageName
        self.imageURL = imageURL
        self.calories = calories
        self.carbs = carbs
        self.fiber = fiber
        self.protein = protein
        self.fat = fat
        self.glycemicIndex = glycemicIndex
        self.prepTime = prepTime
        self.ingredients = ingredients
        self.tags = tags
        self.mealType = mealType
    }
    
    /// Net carbs for the meal
    var netCarbs: Double {
        max(0, carbs - fiber)
    }
    
    /// Glycemic Load (GI × Net Carbs / 100)
    var glycemicLoad: Double? {
        guard glycemicIndex > 0, netCarbs > 0 else { return nil }
        return Double(glycemicIndex) * netCarbs / 100.0
    }
    
    /// GI Category
    var giCategory: GICategory {
        if carbs == 0 || glycemicIndex == 0 {
            return .low // Default to low for zero-carb foods
        }
        switch glycemicIndex {
        case 0...55: return .low
        case 56...69: return .medium
        default: return .high
        }
    }
    
    /// Diabetic rating
    var diabeticRating: DiabeticRating {
        if netCarbs <= 10 {
            return .excellent
        }
        if glycemicIndex <= 55 && netCarbs <= 30 {
            return glycemicIndex <= 40 ? .excellent : .good
        }
        if glycemicIndex <= 69 && netCarbs <= 40 {
            return .moderate
        }
        return .caution
    }
    
    /// Whether diabetic-friendly
    var isDiabeticFriendly: Bool {
        diabeticRating == .excellent || diabeticRating == .good
    }
}

// MARK: - Nutrition View Model (Enhanced for Diabetes)

@Observable
class NutritionViewModel {
    var foodItems: [FoodItem] = []
    var mealEntries: [NutritionMealEntry] = []
    var dailyGoal: DailyNutritionGoal = DailyNutritionGoal()
    var suggestedMeals: [SuggestedMeal] = []
    var recentSearches: [String] = []
    var selectedDate: Date = Date()
    var isLoading: Bool = false
    var searchQuery: String = ""
    var selectedGIFilter: GICategory? = nil // NEW: For filtering by GI
    
    // Computed properties
    var todaysMeals: [NutritionMealEntry] {
        mealEntries.filter { Calendar.current.isDate($0.date, inSameDayAs: selectedDate) }
    }
    
    var todaysCalories: Int {
        todaysMeals.reduce(0) { $0 + $1.totalCalories }
    }
    
    var todaysProtein: Double {
        todaysMeals.reduce(0) { $0 + $1.totalProtein }
    }
    
    var todaysCarbs: Double {
        todaysMeals.reduce(0) { $0 + $1.totalCarbs }
    }
    
    var todaysFat: Double {
        todaysMeals.reduce(0) { $0 + $1.totalFat }
    }
    
    var caloriesRemaining: Int {
        dailyGoal.calorieGoal - todaysCalories
    }
    
    var calorieProgress: Double {
        guard dailyGoal.calorieGoal > 0 else { return 0 }
        return Double(todaysCalories) / Double(dailyGoal.calorieGoal)
    }
    
    var proteinProgress: Double {
        guard dailyGoal.proteinGoal > 0 else { return 0 }
        return todaysProtein / dailyGoal.proteinGoal
    }
    
    var carbsProgress: Double {
        guard dailyGoal.carbsGoal > 0 else { return 0 }
        return todaysCarbs / dailyGoal.carbsGoal
    }
    
    var fatProgress: Double {
        guard dailyGoal.fatGoal > 0 else { return 0 }
        return todaysFat / dailyGoal.fatGoal
    }
    
    // MARK: - Diabetes-Specific Computed Properties
    
    /// Today's total fiber intake
    var todaysFiber: Double {
        todaysMeals.reduce(0) { $0 + $1.totalFiber }
    }
    
    /// Today's NET carbs (what affects blood sugar)
    var todaysNetCarbs: Double {
        todaysMeals.reduce(0) { $0 + $1.totalNetCarbs }
    }
    
    /// Remaining net carbs for the day
    var netCarbsRemaining: Double {
        dailyGoal.netCarbsGoal - todaysNetCarbs
    }
    
    /// Net carbs progress (0.0 to 1.0+)
    var netCarbsProgress: Double {
        guard dailyGoal.netCarbsGoal > 0 else { return 0 }
        return todaysNetCarbs / dailyGoal.netCarbsGoal
    }
    
    /// Today's average GI across all meals
    var todaysAverageGI: Int {
        let mealsWithCarbs = todaysMeals.filter { $0.totalCarbs > 0 }
        guard !mealsWithCarbs.isEmpty else { return 0 }
        
        let totalCarbs = mealsWithCarbs.reduce(0.0) { $0 + $1.totalCarbs }
        guard totalCarbs > 0 else { return 0 }
        
        let weightedSum = mealsWithCarbs.reduce(0.0) { sum, meal in
            sum + (Double(meal.averageGI) * meal.totalCarbs)
        }
        return Int(weightedSum / totalCarbs)
    }
    
    /// Today's overall GI category
    var todaysGICategory: GICategory {
        let avgGI = todaysAverageGI
        if todaysCarbs == 0 || avgGI == 0 {
            return .none
        }
        switch avgGI {
        case 0...55: return .low
        case 56...69: return .medium
        default: return .high
        }
    }
    
    /// Today's total glycemic load
    var todaysGlycemicLoad: Double {
        todaysMeals.reduce(0) { $0 + $1.totalGlycemicLoad }
    }
    
    /// Diabetic-friendly foods from the database
    var diabeticFriendlyFoods: [FoodItem] {
        foodItems.filter { $0.isDiabeticFriendly }
    }
    
    /// Low GI foods
    var lowGIFoods: [FoodItem] {
        foodItems.filter { $0.giCategory == .low || $0.giCategory == .none }
    }
    
    /// Diabetic-friendly suggested meals
    var diabeticFriendlySuggestions: [SuggestedMeal] {
        suggestedMeals.filter { $0.isDiabeticFriendly }
    }
    
    // Sample data loader with realistic GI values for diabetes management
    func loadSampleData() {
        // Sample food items with GI data (based on real glycemic index values)
        let sampleFoods = [
            // DIABETIC FRIENDLY - Low GI, Low Carb
            FoodItem(
                name: "Grilled Salmon",
                category: .protein,
                dietaryTags: [.glutenFree, .highProtein, .lowCarb],
                calories: 367,
                protein: 34,
                carbs: 0,
                fat: 22,
                fiber: 0,
                glycemicIndex: 0 // No carbs = no GI
            ),
            FoodItem(
                name: "Scrambled Eggs",
                category: .protein,
                dietaryTags: [.glutenFree, .highProtein, .lowCarb, .keto],
                servingSize: 100,
                calories: 147,
                protein: 10,
                carbs: 1,
                fat: 11,
                fiber: 0,
                glycemicIndex: 0
            ),
            FoodItem(
                name: "Grilled Chicken Breast",
                category: .protein,
                dietaryTags: [.glutenFree, .highProtein, .lowCarb],
                servingSize: 150,
                calories: 165,
                protein: 31,
                carbs: 0,
                fat: 3.6,
                fiber: 0,
                glycemicIndex: 0
            ),
            FoodItem(
                name: "Avocado",
                category: .fruits,
                dietaryTags: [.vegan, .glutenFree, .lowCarb, .keto],
                servingSize: 100,
                calories: 160,
                protein: 2,
                carbs: 9,
                fat: 15,
                fiber: 7,
                glycemicIndex: 15
            ),
            FoodItem(
                name: "Spinach Salad",
                category: .vegetables,
                dietaryTags: [.vegan, .glutenFree, .lowCarb],
                servingSize: 100,
                calories: 23,
                protein: 2.9,
                carbs: 3.6,
                fat: 0.4,
                fiber: 2.2,
                glycemicIndex: 15
            ),
            FoodItem(
                name: "Broccoli Chicken Nut Medley",
                category: .protein,
                dietaryTags: [.glutenFree, .highProtein, .lowCarb],
                calories: 380,
                protein: 28,
                carbs: 12,
                fat: 18,
                fiber: 4,
                glycemicIndex: 25
            ),
            
            // MODERATE - Medium GI
            FoodItem(
                name: "Quinoa Breakfast Bowl",
                category: .grains,
                dietaryTags: [.vegetarian, .highProtein],
                calories: 340,
                protein: 14,
                carbs: 52,
                fat: 8,
                fiber: 8,
                glycemicIndex: 53 // Quinoa has low-medium GI
            ),
            FoodItem(
                name: "Orange",
                category: .fruits,
                dietaryTags: [.vegan, .glutenFree],
                servingSize: 150,
                calories: 62,
                protein: 1.2,
                carbs: 15.4,
                fat: 0.2,
                fiber: 3.1,
                sugar: 12,
                glycemicIndex: 43,
                vitaminC: 85
            ),
            FoodItem(
                name: "Greek Yogurt Parfait",
                category: .dairy,
                dietaryTags: [.vegetarian, .highProtein],
                calories: 220,
                protein: 18,
                carbs: 22,
                fat: 4,
                fiber: 2,
                sugar: 14,
                addedSugar: 6,
                glycemicIndex: 35
            ),
            FoodItem(
                name: "Caesar Salad",
                category: .vegetables,
                calories: 180,
                protein: 6,
                carbs: 12,
                fat: 14,
                fiber: 3,
                glycemicIndex: 35
            ),
            FoodItem(
                name: "Lentil Soup",
                category: .protein,
                dietaryTags: [.vegan, .highProtein],
                servingSize: 200,
                calories: 180,
                protein: 12,
                carbs: 28,
                fat: 2,
                fiber: 10,
                glycemicIndex: 32
            ),
            
            // USE WITH CAUTION - Higher GI
            FoodItem(
                name: "White Rice",
                category: .grains,
                servingSize: 150,
                calories: 206,
                protein: 4.3,
                carbs: 45,
                fat: 0.4,
                fiber: 0.6,
                glycemicIndex: 73 // High GI
            ),
            FoodItem(
                name: "Vegan Gnocchi",
                category: .grains,
                dietaryTags: [.vegan],
                calories: 290,
                protein: 8,
                carbs: 48,
                fat: 6,
                fiber: 2,
                glycemicIndex: 68
            ),
            FoodItem(
                name: "Banana",
                category: .fruits,
                dietaryTags: [.vegan, .glutenFree],
                servingSize: 120,
                calories: 105,
                protein: 1.3,
                carbs: 27,
                fat: 0.4,
                fiber: 3.1,
                sugar: 14,
                glycemicIndex: 51
            ),
            FoodItem(
                name: "Whole Wheat Bread",
                category: .grains,
                dietaryTags: [.vegetarian],
                servingSize: 30,
                calories: 69,
                protein: 3.6,
                carbs: 12,
                fat: 1.1,
                fiber: 1.9,
                glycemicIndex: 69
            )
        ]
        
        foodItems = sampleFoods
        
        // Sample meal entries for today with fiber and GI data
        let breakfastEntry = NutritionMealEntry(
            mealType: .breakfast,
            foodItems: [
                MealFoodItem(
                    foodItemId: sampleFoods[6].id, // Quinoa Bowl
                    foodName: "Quinoa Breakfast Bowl",
                    servings: 1,
                    caloriesPerServing: 340,
                    proteinPerServing: 14,
                    carbsPerServing: 52,
                    fatPerServing: 8,
                    fiberPerServing: 8,
                    glycemicIndex: 53
                )
            ]
        )
        
        let lunchEntry = NutritionMealEntry(
            mealType: .lunch,
            foodItems: [
                MealFoodItem(
                    foodItemId: sampleFoods[5].id, // Broccoli Chicken
                    foodName: "Broccoli Chicken Nut Medley",
                    servings: 1,
                    caloriesPerServing: 380,
                    proteinPerServing: 28,
                    carbsPerServing: 12,
                    fatPerServing: 18,
                    fiberPerServing: 4,
                    glycemicIndex: 25
                ),
                MealFoodItem(
                    foodItemId: sampleFoods[9].id, // Caesar Salad
                    foodName: "Caesar Salad",
                    servings: 0.5,
                    caloriesPerServing: 180,
                    proteinPerServing: 6,
                    carbsPerServing: 12,
                    fatPerServing: 14,
                    fiberPerServing: 3,
                    glycemicIndex: 35
                )
            ]
        )
        
        mealEntries = [breakfastEntry, lunchEntry]
        
        // Sample suggested meals with GI data (diabetic-friendly first)
        suggestedMeals = [
            // DIABETIC FRIENDLY SUGGESTIONS
            SuggestedMeal(
                name: "Grilled Salmon & Vegetables",
                description: "Omega-3 rich salmon with roasted low-carb vegetables",
                imageName: "MealSalad",
                calories: 420,
                carbs: 12,
                fiber: 5,
                protein: 38,
                fat: 24,
                glycemicIndex: 20,
                prepTime: 25,
                ingredients: ["Salmon fillet", "Broccoli", "Asparagus", "Olive oil", "Lemon"],
                tags: [.glutenFree, .highProtein, .lowCarb],
                mealType: .dinner
            ),
            SuggestedMeal(
                name: "Egg & Avocado Bowl",
                description: "Protein-packed breakfast with healthy fats",
                imageName: "MealKeto",
                calories: 380,
                carbs: 10,
                fiber: 7,
                protein: 18,
                fat: 32,
                glycemicIndex: 15,
                prepTime: 10,
                ingredients: ["Eggs", "Avocado", "Cherry tomatoes", "Spinach"],
                tags: [.glutenFree, .highProtein, .lowCarb, .keto],
                mealType: .breakfast
            ),
            SuggestedMeal(
                name: "Chicken Caesar Salad",
                description: "Classic salad with grilled chicken breast",
                imageName: "MealChicken",
                calories: 350,
                carbs: 14,
                fiber: 4,
                protein: 32,
                fat: 18,
                glycemicIndex: 30,
                prepTime: 15,
                ingredients: ["Chicken breast", "Romaine lettuce", "Parmesan", "Caesar dressing"],
                tags: [.glutenFree, .highProtein],
                mealType: .lunch
            ),
            SuggestedMeal(
                name: "Lentil Vegetable Soup",
                description: "Hearty, fiber-rich soup with low glycemic impact",
                imageName: "MealSalad",
                calories: 280,
                carbs: 38,
                fiber: 14,
                protein: 16,
                fat: 4,
                glycemicIndex: 32,
                prepTime: 35,
                ingredients: ["Lentils", "Carrots", "Celery", "Onion", "Herbs"],
                tags: [.vegan, .highProtein],
                mealType: .lunch
            ),
            
            // MODERATE OPTIONS
            SuggestedMeal(
                name: "Quinoa Power Bowl",
                description: "Nutrient-dense grain bowl with vegetables",
                imageName: "MealSalad",
                calories: 420,
                carbs: 52,
                fiber: 10,
                protein: 18,
                fat: 14,
                glycemicIndex: 53,
                prepTime: 20,
                ingredients: ["Quinoa", "Chickpeas", "Cucumber", "Tomatoes", "Feta"],
                tags: [.vegetarian, .highProtein],
                mealType: .lunch
            ),
            SuggestedMeal(
                name: "Greek Yogurt Parfait",
                description: "Creamy yogurt with berries and nuts",
                imageName: "MealKeto",
                calories: 280,
                carbs: 28,
                fiber: 4,
                protein: 20,
                fat: 10,
                glycemicIndex: 35,
                prepTime: 5,
                ingredients: ["Greek yogurt", "Mixed berries", "Almonds", "Honey drizzle"],
                tags: [.vegetarian, .highProtein],
                mealType: .breakfast
            )
        ]
        
        // Recent searches (food-focused)
        recentSearches = ["Salmon", "Eggs", "Avocado", "Chicken", "Salad"]
    }
    
    // MARK: - Search with GI Filter
    
    func searchFoodsWithGIFilter(query: String, giFilter: GICategory?) -> [FoodItem] {
        var results = foodItems
        
        // Apply text search
        if !query.isEmpty {
            results = results.filter { $0.name.localizedCaseInsensitiveContains(query) }
        }
        
        // Apply GI filter
        if let filter = giFilter {
            results = results.filter { $0.giCategory == filter }
        }
        
        return results
    }
    
    func searchFoods(query: String) -> [FoodItem] {
        guard !query.isEmpty else { return foodItems }
        return foodItems.filter { $0.name.localizedCaseInsensitiveContains(query) }
    }
    
    func addNutritionMealEntry(_ entry: NutritionMealEntry) {
        mealEntries.append(entry)
    }
    
    func getMealsForType(_ type: NutritionMealType) -> [NutritionMealEntry] {
        todaysMeals.filter { $0.type == type }
    }
    
    // Get carbs consumed for a specific meal type
    func getCarbsForMealType(_ type: NutritionMealType) -> Double {
        getMealsForType(type).reduce(0) { $0 + $1.totalNetCarbs }
    }
}

// MARK: - Sample Data Extension

extension FoodItem {
    static var sampleOrange: FoodItem {
        FoodItem(
            name: "Orange",
            category: .fruits,
            dietaryTags: [.vegan, .glutenFree],
            servingSize: 150,
            servingUnit: "g",
            calories: 100,
            protein: 1,
            carbs: 14,
            fat: 0,
            fiber: 2.4,
            sugar: 12,
            sodium: 0,
            glycemicIndex: 43,
            vitaminA: 6,
            vitaminC: 85,
            vitaminD: 0,
            calcium: 4,
            iron: 2,
            potassium: 8
        )
    }
    
    static var sampleChicken: FoodItem {
        FoodItem(
            name: "Grilled Chicken Breast",
            category: .protein,
            dietaryTags: [.glutenFree, .highProtein, .lowCarb],
            servingSize: 150,
            servingUnit: "g",
            calories: 165,
            protein: 31,
            carbs: 0,
            fat: 3.6,
            fiber: 0,
            sugar: 0,
            sodium: 74,
            glycemicIndex: 0,
            vitaminA: 1,
            vitaminC: 0,
            vitaminD: 1,
            calcium: 1,
            iron: 5,
            potassium: 8
        )
    }
    
    // Additional diabetic-friendly samples
    static var sampleSalmon: FoodItem {
        FoodItem(
            name: "Grilled Salmon",
            category: .protein,
            dietaryTags: [.glutenFree, .highProtein, .lowCarb],
            servingSize: 150,
            servingUnit: "g",
            calories: 367,
            protein: 34,
            carbs: 0,
            fat: 22,
            fiber: 0,
            sugar: 0,
            sodium: 60,
            glycemicIndex: 0,
            vitaminA: 2,
            vitaminC: 0,
            vitaminD: 15,
            calcium: 1,
            iron: 4,
            potassium: 12
        )
    }
    
    static var sampleAvocado: FoodItem {
        FoodItem(
            name: "Avocado",
            category: .fruits,
            dietaryTags: [.vegan, .glutenFree, .lowCarb, .keto],
            servingSize: 100,
            servingUnit: "g",
            calories: 160,
            protein: 2,
            carbs: 9,
            fat: 15,
            fiber: 7,
            sugar: 0.7,
            sodium: 7,
            glycemicIndex: 15,
            vitaminA: 3,
            vitaminC: 17,
            vitaminD: 0,
            calcium: 1,
            iron: 3,
            potassium: 14
        )
    }
    
    static var sampleEggs: FoodItem {
        FoodItem(
            name: "Scrambled Eggs",
            category: .protein,
            dietaryTags: [.glutenFree, .highProtein, .lowCarb, .keto],
            servingSize: 100,
            servingUnit: "g",
            calories: 147,
            protein: 10,
            carbs: 1,
            fat: 11,
            fiber: 0,
            sugar: 1,
            sodium: 145,
            glycemicIndex: 0,
            vitaminA: 16,
            vitaminC: 0,
            vitaminD: 10,
            calcium: 5,
            iron: 8,
            potassium: 4
        )
    }
}
