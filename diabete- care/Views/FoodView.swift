//
//  FoodView.swift
//  diabete- care
//
//  Food/Nutrition Tracking Tab View - Complete Implementation
//  Based on Nakafit Figma Design
//

import SwiftUI

// MARK: - Navigation Destinations

enum NutritionDestination: Hashable {
    case dashboard
    case dashboardScroll
    case suggestions
    case detailMenu(SuggestedMealWrapper)
    case breakfast
    case breakfastDaily
    case lunch
    case dinner
    case snack
    case mealScan
    case mealScanResult([String])
    case yourMealDetail(FoodItemWrapper)
    case barcodeScan
    case barcodeResult(String)
    case search
    case addMeal(NutritionMealType)
    case carbCalculator // NEW: Carb Calculator for diabetes
    
    func hash(into hasher: inout Hasher) {
        switch self {
        case .dashboard: hasher.combine("dashboard")
        case .dashboardScroll: hasher.combine("dashboardScroll")
        case .suggestions: hasher.combine("suggestions")
        case .detailMenu(let meal): hasher.combine("detailMenu"); hasher.combine(meal.id)
        case .breakfast: hasher.combine("breakfast")
        case .breakfastDaily: hasher.combine("breakfastDaily")
        case .lunch: hasher.combine("lunch")
        case .dinner: hasher.combine("dinner")
        case .snack: hasher.combine("snack")
        case .mealScan: hasher.combine("mealScan")
        case .mealScanResult(let items): hasher.combine("mealScanResult"); hasher.combine(items)
        case .yourMealDetail(let food): hasher.combine("yourMealDetail"); hasher.combine(food.id)
        case .barcodeScan: hasher.combine("barcodeScan")
        case .barcodeResult(let code): hasher.combine("barcodeResult"); hasher.combine(code)
        case .search: hasher.combine("search")
        case .addMeal(let type): hasher.combine("addMeal"); hasher.combine(type.rawValue)
        case .carbCalculator: hasher.combine("carbCalculator")
        }
    }
    
    static func == (lhs: NutritionDestination, rhs: NutritionDestination) -> Bool {
        switch (lhs, rhs) {
        case (.dashboard, .dashboard): return true
        case (.dashboardScroll, .dashboardScroll): return true
        case (.suggestions, .suggestions): return true
        case (.detailMenu(let l), .detailMenu(let r)): return l.id == r.id
        case (.breakfast, .breakfast): return true
        case (.breakfastDaily, .breakfastDaily): return true
        case (.lunch, .lunch): return true
        case (.dinner, .dinner): return true
        case (.snack, .snack): return true
        case (.mealScan, .mealScan): return true
        case (.mealScanResult(let l), .mealScanResult(let r)): return l == r
        case (.yourMealDetail(let l), .yourMealDetail(let r)): return l.id == r.id
        case (.barcodeScan, .barcodeScan): return true
        case (.barcodeResult(let l), .barcodeResult(let r)): return l == r
        case (.search, .search): return true
        case (.addMeal(let l), .addMeal(let r)): return l == r
        case (.carbCalculator, .carbCalculator): return true
        default: return false
        }
    }
}

// MARK: - Wrapper Types for Hashable Conformance

struct SuggestedMealWrapper: Hashable, Identifiable {
    let id: UUID
    let meal: SuggestedMeal
    
    init(_ meal: SuggestedMeal) {
        self.id = meal.id
        self.meal = meal
    }
    
    func hash(into hasher: inout Hasher) {
        hasher.combine(id)
    }
    
    static func == (lhs: SuggestedMealWrapper, rhs: SuggestedMealWrapper) -> Bool {
        lhs.id == rhs.id
    }
}

struct FoodItemWrapper: Hashable, Identifiable {
    let id: UUID
    let food: FoodItem
    
    init(_ food: FoodItem) {
        self.id = food.id
        self.food = food
    }
    
    func hash(into hasher: inout Hasher) {
        hasher.combine(id)
    }
    
    static func == (lhs: FoodItemWrapper, rhs: FoodItemWrapper) -> Bool {
        lhs.id == rhs.id
    }
}

// MARK: - Main Food View

struct FoodView: View {
    @State private var viewModel = NutritionViewModel()
    @State private var navigationPath = NavigationPath()
    @State private var showMealScanSheet = false
    @State private var showBarcodeScanSheet = false
    @State private var selectedNutritionMealType: NutritionMealType = .breakfast
    
    var body: some View {
        NavigationStack(path: $navigationPath) {
            NutritionMenuScrollView(
                viewModel: viewModel,
                onMealTap: { mealType in
                    navigateToNutritionMealType(mealType)
                },
                onAddMeal: { mealType in
                    selectedNutritionMealType = mealType
                    navigationPath.append(NutritionDestination.search)
                },
                onSeeDetails: {
                    navigationPath.append(NutritionDestination.suggestions)
                },
                onSuggestionTap: { meal in
                    navigationPath.append(NutritionDestination.detailMenu(SuggestedMealWrapper(meal)))
                },
                onStartTracking: {
                    navigationPath.append(NutritionDestination.search)
                },
                onCarbCalculator: {
                    navigationPath.append(NutritionDestination.carbCalculator)
                }
            )
            .navigationTitle("Nutritions")
            .navigationBarTitleDisplayMode(.large)
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Menu {
                        Button {
                            navigationPath.append(NutritionDestination.search)
                        } label: {
                            Label("Search Food", systemImage: "magnifyingglass")
                        }
                        
                        Button {
                            showMealScanSheet = true
                        } label: {
                            Label("Scan Meal", systemImage: "camera")
                        }
                        
                        Button {
                            showBarcodeScanSheet = true
                        } label: {
                            Label("Scan Barcode", systemImage: "barcode.viewfinder")
                        }
                        
                        Divider()
                        
                        Button {
                            navigationPath.append(NutritionDestination.carbCalculator)
                        } label: {
                            Label("Carb Calculator", systemImage: "function")
                        }
                        
                        Button {
                            navigationPath.append(NutritionDestination.suggestions)
                        } label: {
                            Label("Suggestions", systemImage: "lightbulb")
                        }
                    } label: {
                        Image(systemName: "plus.circle.fill")
                            .font(.system(size: 24))
                            .foregroundColor(NutritionDesign.Colors.primary)
                    }
                }
            }
            .navigationDestination(for: NutritionDestination.self) { destination in
                destinationView(for: destination)
            }
        }
        .onAppear {
            if viewModel.foodItems.isEmpty {
                viewModel.loadSampleData()
            }
        }
        .fullScreenCover(isPresented: $showMealScanSheet) {
            MealScanView(
                onScanComplete: { items in
                    showMealScanSheet = false
                    navigationPath.append(NutritionDestination.mealScanResult(items))
                },
                onManualEntry: {
                    showMealScanSheet = false
                    navigationPath.append(NutritionDestination.search)
                }
            )
        }
        .fullScreenCover(isPresented: $showBarcodeScanSheet) {
            BarcodeScanView(
                onBarcodeDetected: { barcode in
                    showBarcodeScanSheet = false
                    navigationPath.append(NutritionDestination.barcodeResult(barcode))
                },
                onManualEntry: {
                    showBarcodeScanSheet = false
                    navigationPath.append(NutritionDestination.search)
                }
            )
        }
    }
    
    private func navigateToNutritionMealType(_ type: NutritionMealType) {
        switch type {
        case .breakfast:
            navigationPath.append(NutritionDestination.breakfast)
        case .lunch:
            navigationPath.append(NutritionDestination.lunch)
        case .dinner:
            navigationPath.append(NutritionDestination.dinner)
        case .snack:
            navigationPath.append(NutritionDestination.snack)
        }
    }
    
    @ViewBuilder
    private func destinationView(for destination: NutritionDestination) -> some View {
        switch destination {
        case .dashboard:
            NutritionMenuView(
                viewModel: viewModel,
                onMealTap: { mealType in navigateToNutritionMealType(mealType) },
                onAddMeal: { mealType in
                    selectedNutritionMealType = mealType
                    navigationPath.append(NutritionDestination.search)
                },
                onSeeDetails: { navigationPath.append(NutritionDestination.suggestions) },
                onStartTracking: { navigationPath.append(NutritionDestination.search) }
            )
            
        case .dashboardScroll:
            NutritionMenuScrollView(
                viewModel: viewModel,
                onMealTap: { mealType in navigateToNutritionMealType(mealType) },
                onAddMeal: { mealType in
                    selectedNutritionMealType = mealType
                    navigationPath.append(NutritionDestination.search)
                },
                onSeeDetails: { navigationPath.append(NutritionDestination.suggestions) },
                onSuggestionTap: { meal in
                    navigationPath.append(NutritionDestination.detailMenu(SuggestedMealWrapper(meal)))
                },
                onStartTracking: { navigationPath.append(NutritionDestination.search) },
                onCarbCalculator: { navigationPath.append(NutritionDestination.carbCalculator) }
            )
            
        case .suggestions:
            SuggestionsMenuView(
                viewModel: viewModel,
                onMealTap: { meal in
                    navigationPath.append(NutritionDestination.detailMenu(SuggestedMealWrapper(meal)))
                },
                onAddMeal: { meal in
                    // Add meal directly
                }
            )
            
        case .detailMenu(let mealWrapper):
            DetailMenuView(
                meal: mealWrapper.meal,
                onAddToMeal: {
                    navigationPath.removeLast()
                }
            )
            
        case .breakfast:
            BreakfastView(
                viewModel: viewModel,
                onAddFood: {
                    selectedNutritionMealType = .breakfast
                    navigationPath.append(NutritionDestination.search)
                },
                onFoodTap: { item in
                    if let food = viewModel.foodItems.first(where: { $0.id == item.foodItemId }) {
                        navigationPath.append(NutritionDestination.yourMealDetail(FoodItemWrapper(food)))
                    }
                },
                onScanMeal: { showMealScanSheet = true },
                onScanBarcode: { showBarcodeScanSheet = true },
                onCarbCalculator: { navigationPath.append(NutritionDestination.carbCalculator) }
            )
            
        case .breakfastDaily:
            BreakfastDailyView(
                viewModel: viewModel,
                onDayTap: { _ in },
                onMealTap: { _ in }
            )
            
        case .lunch:
            NutritionMealTypeView(
                viewModel: viewModel,
                mealType: .lunch,
                onAddFood: {
                    selectedNutritionMealType = .lunch
                    navigationPath.append(NutritionDestination.search)
                },
                onScanMeal: { showMealScanSheet = true },
                onScanBarcode: { showBarcodeScanSheet = true },
                onCarbCalculator: { navigationPath.append(NutritionDestination.carbCalculator) }
            )
            
        case .dinner:
            NutritionMealTypeView(
                viewModel: viewModel,
                mealType: .dinner,
                onAddFood: {
                    selectedNutritionMealType = .dinner
                    navigationPath.append(NutritionDestination.search)
                },
                onScanMeal: { showMealScanSheet = true },
                onScanBarcode: { showBarcodeScanSheet = true },
                onCarbCalculator: { navigationPath.append(NutritionDestination.carbCalculator) }
            )
            
        case .snack:
            NutritionMealTypeView(
                viewModel: viewModel,
                mealType: .snack,
                onAddFood: {
                    selectedNutritionMealType = .snack
                    navigationPath.append(NutritionDestination.search)
                },
                onScanMeal: { showMealScanSheet = true },
                onScanBarcode: { showBarcodeScanSheet = true },
                onCarbCalculator: { navigationPath.append(NutritionDestination.carbCalculator) }
            )
            
        case .mealScan:
            MealScanView(
                onScanComplete: { items in
                    navigationPath.append(NutritionDestination.mealScanResult(items))
                },
                onManualEntry: {
                    navigationPath.append(NutritionDestination.search)
                }
            )
            
        case .mealScanResult(let items):
            MealScanResultView(
                detectedItems: items,
                onConfirm: {
                    navigationPath.removeLast(navigationPath.count)
                },
                onRetry: {
                    navigationPath.removeLast()
                    showMealScanSheet = true
                },
                onAddMore: {
                    navigationPath.append(NutritionDestination.search)
                }
            )
            
        case .yourMealDetail(let foodWrapper):
            YourMealDetailView(
                food: foodWrapper.food,
                onAddToMeal: { servings in
                    // Add to current meal
                    navigationPath.removeLast()
                }
            )
            
        case .barcodeScan:
            BarcodeScanView(
                onBarcodeDetected: { barcode in
                    navigationPath.append(NutritionDestination.barcodeResult(barcode))
                },
                onManualEntry: {
                    navigationPath.append(NutritionDestination.search)
                }
            )
            
        case .barcodeResult(let barcode):
            BarcodeResultView(
                barcode: barcode,
                food: viewModel.foodItems.first,
                onAddToMeal: {
                    navigationPath.removeLast(navigationPath.count)
                },
                onScanAgain: {
                    navigationPath.removeLast()
                    showBarcodeScanSheet = true
                },
                onManualEntry: {
                    navigationPath.append(NutritionDestination.search)
                }
            )
            
        case .search:
            SearchMenuView(
                viewModel: viewModel,
                onFoodTap: { food in
                    navigationPath.append(NutritionDestination.yourMealDetail(FoodItemWrapper(food)))
                },
                onScanMeal: { showMealScanSheet = true },
                onScanBarcode: { showBarcodeScanSheet = true }
            )
            
        case .addMeal(let type):
            SearchMenuView(
                viewModel: viewModel,
                onFoodTap: { food in
                    navigationPath.append(NutritionDestination.yourMealDetail(FoodItemWrapper(food)))
                },
                onScanMeal: { showMealScanSheet = true },
                onScanBarcode: { showBarcodeScanSheet = true }
            )
            .navigationTitle("Add \(type.rawValue)")
            
        case .carbCalculator:
            CarbCalculatorView(viewModel: viewModel)
        }
    }
}

// MARK: - Generic Meal Type View (for Lunch, Dinner, Snack)

struct NutritionMealTypeView: View {
    @Bindable var viewModel: NutritionViewModel
    let mealType: NutritionMealType
    let onAddFood: () -> Void
    let onScanMeal: () -> Void
    let onScanBarcode: () -> Void
    var onCarbCalculator: (() -> Void)? = nil
    
    @State private var selectedDate: Date = Date()
    
    private var meals: [NutritionMealEntry] {
        viewModel.mealEntries.filter {
            $0.type == mealType &&
            Calendar.current.isDate($0.date, inSameDayAs: selectedDate)
        }
    }
    
    private var totalCalories: Int {
        meals.reduce(0) { $0 + $1.totalCalories }
    }
    
    var body: some View {
        ScrollView {
            VStack(spacing: NutritionDesign.Spacing.lg) {
                // Header
                NutritionMealTypeHeaderCard(
                    mealType: mealType,
                    totalCalories: totalCalories,
                    protein: meals.reduce(0) { $0 + $1.totalProtein },
                    carbs: meals.reduce(0) { $0 + $1.totalCarbs },
                    fat: meals.reduce(0) { $0 + $1.totalFat }
                )
                .padding(.horizontal, NutritionDesign.Spacing.md)
                
                // Day Selector
                NutritionDaySelector(selectedDate: $selectedDate)
                    .padding(.horizontal, NutritionDesign.Spacing.md)
                
                // Today's Meals Section
                VStack(spacing: NutritionDesign.Spacing.md) {
                    NutritionSectionHeader(
                        title: "Today's \(mealType.rawValue)",
                        actionTitle: meals.isEmpty ? nil : "Edit",
                        action: nil
                    )
                    .padding(.horizontal, NutritionDesign.Spacing.md)
                    
                    if meals.isEmpty {
                        VStack(spacing: NutritionDesign.Spacing.md) {
                            Image(systemName: mealType.icon)
                                .font(.system(size: 48))
                                .foregroundColor(mealType.color.opacity(0.5))
                            
                            Text("No \(mealType.rawValue.lowercased()) logged yet")
                                .font(NutritionDesign.Typography.headline)
                                .foregroundColor(NutritionDesign.Colors.textPrimary)
                            
                            Text("Tap the button below to add your meal")
                                .font(NutritionDesign.Typography.body)
                                .foregroundColor(NutritionDesign.Colors.textSecondary)
                        }
                        .padding(.vertical, NutritionDesign.Spacing.xxl)
                    } else {
                        VStack(spacing: NutritionDesign.Spacing.sm) {
                            ForEach(meals) { meal in
                                ForEach(meal.foodItems) { item in
                                    BreakfastFoodItemCard(item: item) {}
                                }
                            }
                        }
                        .padding(.horizontal, NutritionDesign.Spacing.md)
                    }
                }
                
                // Quick Actions with Carb Calculator
                VStack(spacing: NutritionDesign.Spacing.md) {
                    Text("Quick Actions")
                        .font(NutritionDesign.Typography.footnoteBold)
                        .foregroundColor(NutritionDesign.Colors.textSecondary)
                        .frame(maxWidth: .infinity, alignment: .leading)
                        .padding(.horizontal, NutritionDesign.Spacing.md)
                    
                    ScanActionButtons(
                        onScanMeal: onScanMeal,
                        onScanBarcode: onScanBarcode,
                        onCarbCalculator: onCarbCalculator
                    )
                    .padding(.horizontal, NutritionDesign.Spacing.md)
                }
                
                Spacer()
                    .frame(height: NutritionDesign.Spacing.huge)
            }
            .padding(.top, NutritionDesign.Spacing.md)
        }
        .background(NutritionDesign.Colors.background)
        .navigationTitle(mealType.rawValue)
        .navigationBarTitleDisplayMode(.large)
        .toolbar {
            ToolbarItem(placement: .topBarTrailing) {
                Button(action: onAddFood) {
                    Image(systemName: "plus")
                        .font(.system(size: 16, weight: .semibold))
                        .foregroundColor(NutritionDesign.Colors.primary)
                }
            }
        }
    }
}

// MARK: - Meal Type Header Card

struct NutritionMealTypeHeaderCard: View {
    let mealType: NutritionMealType
    let totalCalories: Int
    let protein: Double
    let carbs: Double
    let fat: Double
    
    var body: some View {
        VStack(spacing: NutritionDesign.Spacing.md) {
            // Banner
            ZStack {
                RoundedRectangle(cornerRadius: NutritionDesign.Radius.lg)
                    .fill(
                        LinearGradient(
                            colors: [mealType.color.opacity(0.3), NutritionDesign.Colors.primary25],
                            startPoint: .topLeading,
                            endPoint: .bottomTrailing
                        )
                    )
                    .frame(height: 120)
                
                HStack {
                    VStack(alignment: .leading, spacing: NutritionDesign.Spacing.xs) {
                        Text("Track Your")
                            .font(NutritionDesign.Typography.title3)
                            .foregroundColor(NutritionDesign.Colors.textPrimary)
                        Text(mealType.rawValue)
                            .font(NutritionDesign.Typography.title2)
                            .foregroundColor(NutritionDesign.Colors.textPrimary)
                    }
                    
                    Spacer()
                    
                    ZStack {
                        Circle()
                            .fill(NutritionDesign.Colors.cardBackground)
                            .frame(width: 64, height: 64)
                        
                        Image(systemName: mealType.icon)
                            .font(.system(size: 28))
                            .foregroundColor(mealType.color)
                    }
                }
                .padding(NutritionDesign.Spacing.lg)
            }
            
            // Stats
            HStack {
                VStack(alignment: .leading, spacing: 4) {
                    Text("Calorie Intake")
                        .font(NutritionDesign.Typography.caption1)
                        .foregroundColor(NutritionDesign.Colors.textSecondary)
                    
                    HStack(alignment: .bottom, spacing: 4) {
                        Text("\(totalCalories)")
                            .font(NutritionDesign.Typography.title3)
                            .foregroundColor(NutritionDesign.Colors.textPrimary)
                        
                        Text("kCal")
                            .font(NutritionDesign.Typography.caption1)
                            .foregroundColor(NutritionDesign.Colors.textSecondary)
                    }
                }
                
                Spacer()
                
                HStack(spacing: NutritionDesign.Spacing.sm) {
                    MacroPill(name: "P", value: Int(protein), color: NutritionDesign.Colors.protein)
                    MacroPill(name: "C", value: Int(carbs), color: NutritionDesign.Colors.carbs)
                    MacroPill(name: "F", value: Int(fat), color: NutritionDesign.Colors.fat)
                }
            }
            .bevelCard()
        }
    }
}

#Preview {
    FoodView()
}
