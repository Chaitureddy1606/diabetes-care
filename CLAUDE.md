# CLAUDE.md - Diabetes Care iOS App

> **Project:** Diabetes Care 
> **Platform:** iOS 17.0+ Native SwiftUI  
> **Design Reference:** Bevel (Apple Design Award 2025 Finalist), Train Fitness  
> **Last Updated:** December 2024  
> **Target Quality:** App Store Featured / Apple Design Award Level

---

## 🚨 CRITICAL: READ BEFORE ANY CHANGES

### Known Project Issues (DO NOT PROPAGATE)

| Issue | Location | Impact |
|-------|----------|--------|
| Folder name has space | `diabete- care/` | Can cause build issues |
| Double underscore in app name | `diabete__careApp.swift` | Naming inconsistency |
| Hardcoded user name "Holo" | HomeView:23, MedicationHomeView:23 | Not configurable |
| Notification badge always "3" | HomeView:101 | Static, not dynamic |
| Glucose uses UserDefaults | GlucoseDataManager.swift | Inconsistent with SwiftData elsewhere |
| Empty Models/ folder | Root level | Models scattered in feature folders |
| Empty ViewModels/ folder | Medication/ | Should implement or remove |
| THREE design systems exist | See below | Must consolidate |

### Three Design Systems (CONSOLIDATION NEEDED)

```
DesignSystem.swift (644 lines)           ← PRIMARY - USE THIS
MedicationDesignSystem.swift (469 lines) ← Module-specific, references main
NutritionDesignSystem.swift (982 lines)  ← Has deprecation comment, AVOID
```

**Rule:** Always use `DesignSystem.*` tokens. Only use module-specific systems for components that ONLY exist in that module.

---

## 📁 PROJECT STRUCTURE

```
diabete- care/
├── diabete- care/                      # MAIN SOURCE
│   ├── diabete__careApp.swift          # @main entry point
│   ├── ContentView.swift               # TabView root (4 tabs)
│   ├── DesignSystem.swift              # ⭐ PRIMARY DESIGN SYSTEM
│   ├── Item.swift                      # Base SwiftData model
│   ├── Assets.xcassets/
│   │
│   ├── Views/
│   │   ├── HomeView.swift              # Home screen (840 lines)
│   │   ├── GlucoseView.swift           # Glucose screen (892 lines)
│   │   ├── FoodView.swift              # Food screen (636 lines)
│   │   ├── GlucoseDataManager.swift    # Glucose singleton
│   │   ├── HealthMetricsDetailView.swift
│   │   │
│   │   ├── Components/                 # 38 glucose components
│   │   │   ├── GlucoseAuroraHeroCard.swift      # ⭐ Signature card
│   │   │   ├── GlucoseWaveOrbCard.swift         # ⭐ Wave orb
│   │   │   ├── OneStepGlucoseLoggerView.swift   # Logging sheet
│   │   │   ├── TimeInRangeSummaryCard.swift
│   │   │   ├── HbA1cProjectionCard.swift
│   │   │   ├── GlucoseHeatMapCalendar.swift
│   │   │   ├── GlucoseRiskRadar.swift
│   │   │   ├── GlucoseAGPCard.swift
│   │   │   ├── GlucoseInsightsCard.swift
│   │   │   ├── GlucoseRollercoasterCard.swift
│   │   │   ├── PredictiveGlucoseTimelineCard.swift
│   │   │   └── ... (27 more)
│   │   │
│   │   ├── Medication/
│   │   │   ├── MedicationDesignSystem.swift
│   │   │   ├── Models/
│   │   │   │   └── MedicationModels.swift (625 lines)
│   │   │   ├── Screens/                # 17 screens
│   │   │   │   ├── MedicationHomeView.swift (675 lines)
│   │   │   │   ├── AddMedicationFormView.swift
│   │   │   │   ├── MedicationScheduleView.swift
│   │   │   │   ├── MedicationInsightsView.swift
│   │   │   │   └── ... (13 more)
│   │   │   └── Components/
│   │   │       └── MedicationComponents.swift
│   │   │
│   │   └── Nutrition/
│   │       ├── NutritionDesignSystem.swift (982 lines) ⚠️ DEPRECATED
│   │       ├── NutritionModels.swift (1348 lines)
│   │       ├── Screens/                # 10 screens
│   │       │   ├── NutritionMenuView.swift
│   │       │   ├── BreakfastView.swift (636 lines)
│   │       │   ├── SearchMenuView.swift
│   │       │   ├── SuggestionsMenuView.swift
│   │       │   └── ... (6 more)
│   │       └── Components/
│   │           └── NutritionComponents.swift
│   │
│   └── Models/                         # EMPTY - models in feature folders
```

---

## 🛠 TECH STACK

| Category | Technology | Notes |
|----------|------------|-------|
| Platform | iOS 17.0+ | Required for @Observable, SwiftData |
| Language | Swift 5.9+ | Modern concurrency |
| UI | SwiftUI 100% | No UIKit views (only appearance APIs) |
| Data | SwiftData | Medication, Nutrition models |
| Data | UserDefaults | Glucose readings (legacy - needs migration) |
| Charts | Custom | No Swift Charts imported |
| Dependencies | **NONE** | 100% native, zero packages |

### SwiftData Schema

```swift
// Registered in diabete__careApp.swift
Schema([
    Item.self,
    FoodItem.self,
    NutritionMealEntry.self,
    DailyNutritionGoal.self,
    Medication.self,
    MedicationLog.self,
    MedicationReminder.self,
])
```

---

## 🎨 PREMIUM DESIGN SYSTEM (Bevel-Inspired)

> **Design Philosophy from Bevel & Train Fitness:**
> - Clean but Colorful - Minimal chrome, rich data visualization
> - Data-Dense yet Breathable - Lots of info without feeling cramped  
> - Number-First Hierarchy - Lead with metrics, support with labels
> - Consistent Color Language - Same colors mean same things everywhere
> - Subtle Depth - Soft shadows (4% max), not heavy neumorphism

---

### 🎨 COLOR SYSTEM

```swift
// MARK: - App Background (Bevel-inspired warm gray - NOT pure white)
static let appBackground = Color(light: Color(red: 0.965, green: 0.965, blue: 0.973), // #F6F6F8
                                  dark: Color(red: 0.06, green: 0.06, blue: 0.08))    // #0F0F14
// Usage: DesignSystem.Colors.appBackground - Use for ALL main screen backgrounds

// MARK: - Brand Colors
DesignSystem.Colors.brandPrimary      // #14B8A6 (teal-500) / #56E8DF (dark)
DesignSystem.Colors.teal              // rgb(0.08, 0.72, 0.65)
DesignSystem.Colors.purple            // rgb(0.69, 0.32, 0.87) - AI features
DesignSystem.Colors.blue              // rgb(0.23, 0.51, 0.96) - Charts

// MARK: - Status Colors (Bevel-style semantic colors)
static let statusNormal = Color(red: 0.20, green: 0.78, blue: 0.45)      // #33C773 Green
static let statusFair = Color(red: 1.0, green: 0.60, blue: 0.20)         // #FF9933 Orange
static let statusWarning = Color(red: 1.0, green: 0.45, blue: 0.35)      // #FF7359 Coral
static let statusBelow = Color(red: 0.95, green: 0.35, blue: 0.35)       // #F25959 Red

// MARK: - Glucose Status Colors (Clinical Standards)
DesignSystem.Colors.glucoseInRange    // Green  - 70-180 mg/dL
DesignSystem.Colors.glucoseHigh       // Orange - 181-250 mg/dL  
DesignSystem.Colors.glucoseLow        // Red    - 54-69 mg/dL
DesignSystem.Colors.glucoseVeryLow    // Dark Red - <54 mg/dL
DesignSystem.Colors.glucoseVeryHigh   // Dark Red - >250 mg/dL

// MARK: - Macro Colors (CONSISTENT across all screens - Bevel style)
static let fatColor = Color(red: 0.35, green: 0.55, blue: 0.95)          // #5A8CF2 Blue
static let carbsColor = Color(red: 1.0, green: 0.65, blue: 0.25)         // #FFA640 Orange
static let proteinColor = Color(red: 0.95, green: 0.40, blue: 0.55)      // #F2668C Pink

// MARK: - Text Colors
DesignSystem.Colors.gray80            // Primary text - near black
DesignSystem.Colors.gray60            // Secondary text - medium gray
DesignSystem.Colors.gray40            // Tertiary text - light gray

// MARK: - Feature Colors
static let energyColor = Color(red: 1.0, green: 0.80, blue: 0.30)        // Yellow
static let sleepColor = Color(red: 0.55, green: 0.65, blue: 0.95)        // Soft blue
static let recoveryColor = Color(red: 0.75, green: 0.90, blue: 0.30)     // Lime
static let fitnessColor = Color(red: 0.40, green: 0.85, blue: 0.55)      // Fresh green
```

### Color Values Reference Table

| Token | Light Mode | Dark Mode |
|-------|------------|-----------|
| appBackground | #F6F6F8 | rgb(0.06, 0.06, 0.08) |
| brandPrimary | #14B8A6 | #56E8DF |
| statusNormal | #33C773 | #33C773 |
| statusFair | #FF9933 | #FF9933 |
| statusBelow | #F25959 | #F25959 |
| fatColor | #5A8CF2 | #5A8CF2 |
| carbsColor | #FFA640 | #FFA640 |
| proteinColor | #F2668C | #F2668C |

---

### 📝 TYPOGRAPHY SYSTEM

```swift
// MARK: - Bevel-Style Typography (SF Pro based)
struct BevelTypography {
    // Screen titles - Large navigation
    static let screenTitle = Font.system(size: 34, weight: .bold)
    
    // Section headers - "Nutrition", "Trends", etc.
    static let sectionTitle = Font.system(size: 20, weight: .bold)
    
    // Card titles - Small, gray, sometimes uppercase
    static let cardLabel = Font.system(size: 13, weight: .medium)
    
    // Primary values - Large numbers (THE HERO)
    static let valueLarge = Font.system(size: 48, weight: .bold, design: .rounded)
    static let valueMedium = Font.system(size: 32, weight: .bold, design: .rounded)
    static let valueSmall = Font.system(size: 24, weight: .bold, design: .rounded)
    
    // Units next to values
    static let unitText = Font.system(size: 16, weight: .regular)
    
    // Status text - "Normal range", "Fair", etc.
    static let statusText = Font.system(size: 14, weight: .semibold)
    
    // Body text
    static let body = Font.system(size: 16, weight: .regular)
    static let caption = Font.system(size: 13, weight: .regular)
    
    // Small labels
    static let tiny = Font.system(size: 11, weight: .medium)
}

// MARK: - Existing Design System Typography (continue using)
DesignSystem.Typography.cardTitle         // 18pt semibold
DesignSystem.Typography.cardSubtitle      // 12pt medium
DesignSystem.Typography.statValueLarge    // 28pt bold rounded
DesignSystem.Typography.statValueMedium   // 24pt bold rounded
DesignSystem.Typography.statLabel         // 12pt medium
DesignSystem.Typography.sectionHeader     // 14pt semibold
```

---

### 📐 SPACING & LAYOUT (Bevel uses generous spacing)

```swift
// MARK: - Spacing Scale
DesignSystem.Spacing.xs              // 4pt  - Minimal gaps
DesignSystem.Spacing.sm              // 8pt  - Small gaps
DesignSystem.Spacing.md              // 16pt - Standard padding
DesignSystem.Spacing.lg              // 24pt - Section spacing
DesignSystem.Spacing.xl              // 32pt - Large gaps
DesignSystem.Spacing.xxl             // 48pt - Extra large

// MARK: - Named Spacing (Bevel-style)
static let screenPadding: CGFloat = 20     // Horizontal screen padding
static let sectionSpacing: CGFloat = 24    // Between sections
static let cardGap: CGFloat = 12           // Between cards in same row
static let cardPadding: CGFloat = 16       // Inside cards
static let tabBarClearance: CGFloat = 100  // Bottom padding for tab bar

// MARK: - Corner Radius
DesignSystem.CornerRadius.small      // 8pt  - Buttons, chips
DesignSystem.CornerRadius.medium     // 12pt - Inner elements
DesignSystem.CornerRadius.large      // 16pt - Standard cards ⭐ USE THIS
DesignSystem.CornerRadius.extraLarge // 20pt - Feature cards
DesignSystem.CornerRadius.card       // 24pt - Hero cards
DesignSystem.CornerRadius.pill       // 100pt - Pills, capsules
```

---

### 🌫️ SHADOWS (Subtle - Bevel uses very light shadows)

```swift
// MARK: - Light Mode Shadows (4% opacity MAX)
static let cardShadow = Shadow(
    color: Color.black.opacity(0.04),  // Very subtle!
    radius: 8,
    x: 0,
    y: 2
)

// View modifier
extension View {
    func bevelCardShadow() -> some View {
        self.shadow(
            color: Color.black.opacity(0.04),
            radius: 8,
            x: 0,
            y: 2
        )
    }
}

// MARK: - Dark Mode - NO shadows, use borders instead
.overlay(
    RoundedRectangle(cornerRadius: 16)
        .stroke(Color.white.opacity(0.08), lineWidth: 1)
)
```

---

## 🧩 PREMIUM CARD PATTERNS (From Bevel Analysis)

### Pattern 1: Metric Card with Sparkline
```
┌─────────────────────────────────────────────┐
│  🩸 Average Glucose                     →   │
│                                             │
│  142 mg/dL         ~~~~~~~~∿~~~~○           │
│  ✓ Normal range                             │
└─────────────────────────────────────────────┘
```

```swift
struct MetricSparklineCard: View {
    let icon: String           // SF Symbol
    let title: String          // "Average Glucose"
    let value: String          // "142"
    let unit: String           // "mg/dL"
    let status: StatusLevel    // .normal, .fair, .below
    let statusText: String     // "Normal range"
    let sparklineData: [Double]
    
    var body: some View {
        HStack {
            VStack(alignment: .leading, spacing: 8) {
                // Title row with icon
                HStack(spacing: 6) {
                    Image(systemName: icon)
                        .font(.system(size: 14))
                        .foregroundColor(DesignSystem.Colors.gray60)
                    Text(title)
                        .font(.system(size: 13, weight: .medium))
                        .foregroundColor(DesignSystem.Colors.gray60)
                    Spacer()
                    Image(systemName: "chevron.right")
                        .font(.system(size: 12))
                        .foregroundColor(DesignSystem.Colors.gray40)
                }
                
                // Large value with unit
                HStack(alignment: .firstTextBaseline, spacing: 4) {
                    Text(value)
                        .font(.system(size: 32, weight: .bold, design: .rounded))
                    Text(unit)
                        .font(.system(size: 16, weight: .regular))
                        .foregroundColor(DesignSystem.Colors.gray60)
                }
                
                // Status badge
                StatusBadge(status: status, text: statusText)
            }
            
            Spacer()
            
            // Mini sparkline
            SparklineView(data: sparklineData, color: status.color)
                .frame(width: 100, height: 40)
        }
        .padding(16)
        .background(Color.white)
        .clipShape(RoundedRectangle(cornerRadius: 16))
        .bevelCardShadow()
    }
}
```

---

### Pattern 2: Score Dial Card (Hero Component)
```
              ╭─────────╮
         🍴   │   66    │   🔪
              │  fair   │
              ╰─────────╯
           0            100
```

```swift
struct ScoreDialCard: View {
    let score: Int              // 0-100
    let label: String           // "good", "fair", etc.
    let color: Color            // Status color
    let title: String?          // Optional title above
    let subtitle: String?       // Optional date below
    let showUtensils: Bool      // Fork/knife decorations
    
    var body: some View {
        VStack(spacing: 16) {
            if let title = title {
                Text(title)
                    .font(.system(size: 20, weight: .bold))
            }
            
            if let subtitle = subtitle {
                HStack {
                    Text(subtitle)
                        .font(.system(size: 15))
                        .foregroundColor(DesignSystem.Colors.gray60)
                    Image(systemName: "chevron.down")
                        .font(.system(size: 12))
                        .foregroundColor(DesignSystem.Colors.gray40)
                }
            }
            
            ZStack {
                // Optional utensil decorations
                if showUtensils {
                    HStack {
                        Image(systemName: "fork.knife")
                            .font(.system(size: 40))
                            .foregroundColor(Color.gray.opacity(0.2))
                        Spacer()
                        Image(systemName: "fork.knife")
                            .font(.system(size: 40))
                            .foregroundColor(Color.gray.opacity(0.2))
                            .scaleEffect(x: -1)
                    }
                    .frame(width: 240)
                }
                
                // Dial gauge
                ZStack {
                    // Background arc with tick marks
                    Circle()
                        .trim(from: 0.15, to: 0.85)
                        .stroke(Color.gray.opacity(0.15), lineWidth: 12)
                        .rotationEffect(.degrees(90))
                    
                    // Progress arc
                    Circle()
                        .trim(from: 0.15, to: 0.15 + (0.7 * Double(score) / 100))
                        .stroke(
                            color,
                            style: StrokeStyle(lineWidth: 12, lineCap: .round)
                        )
                        .rotationEffect(.degrees(90))
                    
                    // Center content
                    VStack(spacing: 4) {
                        Text("\(score)")
                            .font(.system(size: 48, weight: .bold, design: .rounded))
                        Text(label)
                            .font(.system(size: 16, weight: .medium))
                            .foregroundColor(color)
                    }
                    
                    // Scale labels
                    VStack {
                        Spacer()
                        HStack {
                            Text("0")
                            Spacer()
                            Text("100")
                        }
                        .font(.system(size: 11))
                        .foregroundColor(DesignSystem.Colors.gray40)
                        .padding(.horizontal, 20)
                    }
                }
                .frame(width: 180, height: 180)
            }
        }
        .padding(24)
        .background(Color.white)
        .clipShape(RoundedRectangle(cornerRadius: 20))
        .bevelCardShadow()
    }
}
```

---

### Pattern 3: Dot Matrix Macro Display (Bevel Signature)
```
┌─────────────────────────────────────────────┐
│  Nutritional Details           [g] [%]  →   │
│                                             │
│  ●●●●●●      ●●●●●●●●●●   ●●●●●            │
│  ●●●●●●      ●●●●●●●●●●   ●●●●●            │
│  ●●●●○○      ●●●●●●●●●●   ●●●○○            │
│  ○○○○○○      ●●●●●●●●○○   ○○○○○            │
│                                             │
│  6.3g        58.7g        9.6g              │
│  Fat         Carbs        Protein           │
└─────────────────────────────────────────────┘
```

```swift
struct DotMatrixMacroCard: View {
    let fat: Double
    let carbs: Double
    let protein: Double
    let totalGrams: Double
    @State private var showPercentage = false
    
    var body: some View {
        VStack(spacing: 16) {
            // Header with toggle
            HStack {
                Text("Nutritional Details")
                    .font(.system(size: 17, weight: .semibold))
                Spacer()
                
                // Unit toggle (g | %)
                HStack(spacing: 0) {
                    Text("g")
                        .font(.system(size: 13, weight: .medium))
                        .padding(.horizontal, 12)
                        .padding(.vertical, 6)
                        .background(!showPercentage ? Color.black.opacity(0.08) : Color.clear)
                        .onTapGesture { showPercentage = false }
                    
                    Text("%")
                        .font(.system(size: 13, weight: .medium))
                        .padding(.horizontal, 12)
                        .padding(.vertical, 6)
                        .background(showPercentage ? Color.black.opacity(0.08) : Color.clear)
                        .onTapGesture { showPercentage = true }
                }
                .background(Color.gray.opacity(0.1))
                .clipShape(Capsule())
                
                Image(systemName: "chevron.right")
                    .font(.system(size: 12))
                    .foregroundColor(DesignSystem.Colors.gray40)
            }
            
            // Dot matrices
            HStack(spacing: 32) {
                DotMatrixColumn(
                    value: fat,
                    maxValue: totalGrams,
                    color: Color(red: 0.35, green: 0.55, blue: 0.95),
                    displayValue: showPercentage ? "\(Int(fat/totalGrams*100))%" : String(format: "%.1fg", fat),
                    label: "Fat"
                )
                DotMatrixColumn(
                    value: carbs,
                    maxValue: totalGrams,
                    color: Color(red: 1.0, green: 0.65, blue: 0.25),
                    displayValue: showPercentage ? "\(Int(carbs/totalGrams*100))%" : String(format: "%.1fg", carbs),
                    label: "Carbs"
                )
                DotMatrixColumn(
                    value: protein,
                    maxValue: totalGrams,
                    color: Color(red: 0.95, green: 0.40, blue: 0.55),
                    displayValue: showPercentage ? "\(Int(protein/totalGrams*100))%" : String(format: "%.1fg", protein),
                    label: "Protein"
                )
            }
        }
        .padding(16)
        .background(Color.white)
        .clipShape(RoundedRectangle(cornerRadius: 16))
        .bevelCardShadow()
    }
}

struct DotMatrixColumn: View {
    let value: Double
    let maxValue: Double
    let color: Color
    let displayValue: String
    let label: String
    
    let columns = 6
    let rows = 8
    
    var body: some View {
        VStack(spacing: 8) {
            // Dot grid
            let totalDots = columns * rows
            let fillRatio = min(value / maxValue, 1.0)
            let filledDots = Int(Double(totalDots) * fillRatio)
            
            VStack(spacing: 3) {
                ForEach(0..<rows, id: \.self) { row in
                    HStack(spacing: 3) {
                        ForEach(0..<columns, id: \.self) { col in
                            let index = row * columns + col
                            Circle()
                                .fill(index < filledDots ? color : color.opacity(0.2))
                                .frame(width: 6, height: 6)
                        }
                    }
                }
            }
            
            // Value
            Text(displayValue)
                .font(.system(size: 18, weight: .bold, design: .rounded))
            
            // Label
            Text(label)
                .font(.system(size: 13, weight: .medium))
                .foregroundColor(color)
        }
    }
}
```

---

### Pattern 4: Energy Balance Bar
```
┌─────────────────────────────────────────────┐
│  260 kcal                    🔥73    🍎333  │
│  Net Energy                                 │
│                                             │
│  ▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓░░░░░░░░░░░░░░░░░░░░░░░  │
│  -500    -250     0      250     500        │
└─────────────────────────────────────────────┘
```

```swift
struct EnergyBalanceCard: View {
    let netEnergy: Int       // Can be negative
    let burned: Int          // Fire icon
    let consumed: Int        // Apple icon
    
    var body: some View {
        VStack(spacing: 12) {
            // Header
            HStack(alignment: .firstTextBaseline) {
                VStack(alignment: .leading, spacing: 4) {
                    Text("\(netEnergy) kcal")
                        .font(.system(size: 24, weight: .bold, design: .rounded))
                    Text("Net Energy")
                        .font(.system(size: 14))
                        .foregroundColor(DesignSystem.Colors.gray60)
                }
                
                Spacer()
                
                // Burned & Consumed indicators
                HStack(spacing: 16) {
                    HStack(spacing: 4) {
                        Image(systemName: "flame.fill")
                            .foregroundColor(.orange)
                        Text("\(burned)")
                    }
                    HStack(spacing: 4) {
                        Image(systemName: "apple.logo")
                            .foregroundColor(.blue)
                        Text("\(consumed)")
                    }
                }
                .font(.system(size: 15, weight: .medium))
            }
            
            // Gradient balance bar
            EnergyBalanceBar(value: netEnergy, range: -500...500)
        }
        .padding(16)
        .background(Color.white)
        .clipShape(RoundedRectangle(cornerRadius: 16))
        .bevelCardShadow()
    }
}

struct EnergyBalanceBar: View {
    let value: Int
    let range: ClosedRange<Int>
    
    var body: some View {
        VStack(spacing: 4) {
            GeometryReader { geo in
                ZStack(alignment: .leading) {
                    // Gradient background
                    LinearGradient(
                        colors: [
                            Color.red,
                            Color.orange,
                            Color.yellow,
                            Color.blue.opacity(0.6),
                            Color.blue
                        ],
                        startPoint: .leading,
                        endPoint: .trailing
                    )
                    .frame(height: 8)
                    .clipShape(Capsule())
                    
                    // Position marker
                    let normalized = CGFloat(value - range.lowerBound) / CGFloat(range.upperBound - range.lowerBound)
                    let offset = normalized * (geo.size.width - 16)
                    
                    Circle()
                        .fill(Color.white)
                        .frame(width: 16, height: 16)
                        .shadow(color: .black.opacity(0.2), radius: 2, y: 1)
                        .overlay(
                            Text("0")
                                .font(.system(size: 8, weight: .bold))
                                .foregroundColor(.gray)
                        )
                        .offset(x: offset)
                }
            }
            .frame(height: 16)
            
            // Scale labels
            HStack {
                Text("-500")
                Spacer()
                Text("-250")
                Spacer()
                Text("0")
                Spacer()
                Text("250")
                Spacer()
                Text("500")
            }
            .font(.system(size: 11))
            .foregroundColor(DesignSystem.Colors.gray40)
        }
    }
}
```

---

### Pattern 5: Food Quality Contributors List
```
┌─────────────────────────────────────────────┐
│  🥜 Nuts/Legumes      ●━━━━━━○━━━━   +6 →   │
├─────────────────────────────────────────────┤
│  🧂 Excess sodium     ○━━━━━━│━━━━   -0 →   │
├─────────────────────────────────────────────┤
│  🥗 Vegetables        ○━━━━━━━━━━━   +0 →   │
├─────────────────────────────────────────────┤
│  🥩 Red meat          ○━━━━━━━━━━━   -0 →   │
└─────────────────────────────────────────────┘
```

```swift
struct FoodQualityContributorRow: View {
    let emoji: String
    let label: String
    let progress: Double     // 0-1
    let score: Int           // Can be + or -
    let threshold: Double?   // Optional threshold marker
    
    var isPositive: Bool { score >= 0 }
    
    var body: some View {
        HStack(spacing: 12) {
            // Emoji
            Text(emoji)
                .font(.system(size: 24))
            
            // Label
            Text(label)
                .font(.system(size: 15, weight: .medium))
            
            Spacer()
            
            // Progress bar with optional threshold
            ZStack(alignment: .leading) {
                // Track
                Capsule()
                    .fill(Color.gray.opacity(0.15))
                    .frame(width: 100, height: 4)
                
                // Progress
                Capsule()
                    .fill(isPositive ? Color.green : Color.gray)
                    .frame(width: 100 * progress, height: 4)
                
                // Threshold marker (if present)
                if let threshold = threshold {
                    Rectangle()
                        .fill(Color.gray.opacity(0.5))
                        .frame(width: 2, height: 12)
                        .offset(x: 100 * threshold - 1)
                }
                
                // Current position dot
                Circle()
                    .fill(isPositive ? Color.green : Color.gray.opacity(0.5))
                    .frame(width: 8, height: 8)
                    .offset(x: 100 * progress - 4)
            }
            .frame(width: 100)
            
            // Score
            Text(score >= 0 ? "+\(score)" : "\(score)")
                .font(.system(size: 14, weight: .medium))
                .foregroundColor(isPositive && score > 0 ? .green : DesignSystem.Colors.gray60)
                .frame(width: 30, alignment: .trailing)
            
            // Arrow
            Image(systemName: "chevron.right")
                .font(.system(size: 12))
                .foregroundColor(DesignSystem.Colors.gray40)
        }
        .padding(.vertical, 12)
        .padding(.horizontal, 16)
    }
}

struct FoodQualityContributorsCard: View {
    let contributors: [FoodContributor]
    
    var body: some View {
        VStack(spacing: 0) {
            // Header
            HStack {
                Text("Food Quality Contributors")
                    .font(.system(size: 17, weight: .semibold))
                Spacer()
                Button { } label: {
                    Image(systemName: "info.circle")
                        .foregroundColor(DesignSystem.Colors.gray40)
                }
            }
            .padding(16)
            
            Divider()
            
            // Rows
            ForEach(contributors) { contributor in
                FoodQualityContributorRow(
                    emoji: contributor.emoji,
                    label: contributor.name,
                    progress: contributor.progress,
                    score: contributor.score,
                    threshold: contributor.threshold
                )
                
                if contributor.id != contributors.last?.id {
                    Divider()
                        .padding(.leading, 52)
                }
            }
            
            // Collapse button
            Button {
                // Toggle expansion
            } label: {
                Image(systemName: "chevron.up")
                    .font(.system(size: 14))
                    .foregroundColor(DesignSystem.Colors.gray40)
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 12)
            }
        }
        .background(Color.white)
        .clipShape(RoundedRectangle(cornerRadius: 16))
        .bevelCardShadow()
    }
}
```

---

### Pattern 6: Horizontal Range Indicator (VO2 Max style)
```
┌─────────────────────────────────────────────┐
│  🏃 VO₂ Max                                 │
│                                             │
│  44.7                                       │
│  Fair                                       │
│                                             │
│  ┌──────┬──────┬──────┬──────┬──────┐      │
│  │▓▓▓▓▓▓│▓▓▓▓▓▓│●▓▓▓▓▓│░░░░░░│░░░░░░│      │
│  └──────┴──────┴──────┴──────┴──────┘      │
│   (yellow → orange → green zones)           │
└─────────────────────────────────────────────┘
```

```swift
struct HorizontalRangeCard: View {
    let icon: String
    let title: String
    let value: Double
    let unit: String
    let status: String
    let statusColor: Color
    let zones: [RangeZone]
    let markerPosition: Double  // 0-1
    
    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            // Icon + Title
            HStack(spacing: 6) {
                Image(systemName: icon)
                    .font(.system(size: 14))
                    .foregroundColor(DesignSystem.Colors.gray60)
                Text(title)
                    .font(.system(size: 13, weight: .medium))
                    .foregroundColor(DesignSystem.Colors.gray60)
            }
            
            HStack {
                // Value and status
                VStack(alignment: .leading, spacing: 4) {
                    Text(String(format: "%.1f", value))
                        .font(.system(size: 32, weight: .bold, design: .rounded))
                    Text(status)
                        .font(.system(size: 14, weight: .semibold))
                        .foregroundColor(statusColor)
                }
                
                Spacer()
                
                // Range bar
                GeometryReader { geo in
                    ZStack(alignment: .leading) {
                        // Zone segments
                        HStack(spacing: 2) {
                            ForEach(zones) { zone in
                                Rectangle()
                                    .fill(zone.color)
                                    .frame(width: geo.size.width * zone.width)
                            }
                        }
                        .frame(height: 20)
                        .clipShape(RoundedRectangle(cornerRadius: 4))
                        
                        // Marker dot
                        Circle()
                            .fill(Color.white)
                            .frame(width: 14, height: 14)
                            .shadow(color: .black.opacity(0.2), radius: 2)
                            .offset(x: geo.size.width * markerPosition - 7)
                    }
                }
                .frame(width: 150, height: 20)
            }
        }
        .padding(16)
        .background(Color.white)
        .clipShape(RoundedRectangle(cornerRadius: 16))
        .bevelCardShadow()
    }
}

struct RangeZone: Identifiable {
    let id = UUID()
    let color: Color
    let width: CGFloat  // 0-1, should sum to 1
}
```

---

### Pattern 7: Side-by-Side Metric Cards
```
┌─────────────────────┐ ┌─────────────────────┐
│ ⚡ HRV Baselines    │ │ ♥️ RHR Baselines    │
│                     │ │                     │
│ ╲___________○      │ │    ╱‾‾‾○‾‾‾╲       │
│ 49.5 ms            │ │ 59.3 bpm            │
│ → Stabilizing      │ │ Fair                │
└─────────────────────┘ └─────────────────────┘
```

```swift
struct DualMetricRow: View {
    let leftCard: MetricCardData
    let rightCard: MetricCardData
    
    var body: some View {
        HStack(spacing: 12) {
            CompactMetricCard(data: leftCard)
            CompactMetricCard(data: rightCard)
        }
    }
}

struct CompactMetricCard: View {
    let data: MetricCardData
    
    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            // Icon + Title
            HStack(spacing: 6) {
                Image(systemName: data.icon)
                    .font(.system(size: 12))
                    .foregroundColor(DesignSystem.Colors.gray60)
                Text(data.title)
                    .font(.system(size: 13, weight: .medium))
                    .foregroundColor(DesignSystem.Colors.gray60)
            }
            
            Spacer()
            
            // Mini visualization (sparkline or gauge)
            if let sparkline = data.sparklineData {
                SparklineView(data: sparkline, color: data.statusColor)
                    .frame(height: 30)
            } else if let gaugeValue = data.gaugeValue {
                MiniGaugeView(value: gaugeValue, color: data.statusColor)
                    .frame(height: 30)
            }
            
            // Value
            HStack(alignment: .firstTextBaseline, spacing: 4) {
                Text(data.value)
                    .font(.system(size: 24, weight: .bold, design: .rounded))
                Text(data.unit)
                    .font(.system(size: 14))
                    .foregroundColor(DesignSystem.Colors.gray60)
            }
            
            // Status
            StatusBadge(status: data.status, text: data.statusText)
        }
        .padding(16)
        .frame(maxWidth: .infinity, minHeight: 140, alignment: .leading)
        .background(Color.white)
        .clipShape(RoundedRectangle(cornerRadius: 16))
        .bevelCardShadow()
    }
}
```

---

### Pattern 8: Trends Detail Chart Modal
```
┌─────────────────────────────────────────────┐
│  ✕         Strain Score                     │
├─────────────────────────────────────────────┤
│  2%                         Normal range    │
│  28 Dec 2025                    0 - 20%     │
├─────────────────────────────────────────────┤
│  [Strain Score] [Exercise Duration] [HR]    │
├─────────────────────────────────────────────┤
│                      64                     │
│           ○                                 │
│          /│\          Avg. 10%             │
│  ○──○───○─┘ └○──○──○──○──○──○──○───○       │
│                      0                      │
│  28 Nov    5 Dec    13 Dec   20 Dec  28 Dec│
├─────────────────────────────────────────────┤
│  < [1M] | 3M | 6M | 1Y | 📅 | >            │
├─────────────────────────────────────────────┤
│  Strain Breakdown                           │
│  ▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓░░           │
│  ● Low <34.0%                               │
│  ● Normal 34.0% - 67.0%                     │
│  ● High >67.0%                              │
├─────────────────────────────────────────────┤
│  Trends Analysis                            │
│  Last data point on 28 Dec 2025             │
│  ┌─────────┬─────────┬─────────┐           │
│  │ Period  │ Change  │ Trend   │           │
│  │ 3-day   │ ↓ -1%   │ ╲____   │           │
│  │ 7-day   │ ↓ -2%   │ ╲____   │           │
│  │ 14-day  │ ↓ -11%  │ ╲___    │           │
│  │ 30-day  │ ↓ -4%   │ ∿∿∿∿    │           │
│  └─────────┴─────────┴─────────┘           │
└─────────────────────────────────────────────┘
```

```swift
struct TrendDetailSheet: View {
    let metric: TrendMetric
    @State private var selectedPeriod: TimePeriod = .oneMonth
    @State private var selectedTab: Int = 0
    
    var body: some View {
        ScrollView {
            VStack(spacing: 24) {
                // Header with value
                VStack(alignment: .leading, spacing: 8) {
                    HStack {
                        VStack(alignment: .leading) {
                            Text(metric.currentValue)
                                .font(.system(size: 40, weight: .bold, design: .rounded))
                            Text(metric.date)
                                .font(.system(size: 14))
                                .foregroundColor(DesignSystem.Colors.gray60)
                        }
                        
                        Spacer()
                        
                        VStack(alignment: .trailing) {
                            Text(metric.statusText)
                                .font(.system(size: 14, weight: .semibold))
                                .foregroundColor(metric.statusColor)
                            Text(metric.rangeText)
                                .font(.system(size: 13))
                                .foregroundColor(DesignSystem.Colors.gray60)
                        }
                    }
                    
                    // Tab selector
                    HStack(spacing: 8) {
                        ForEach(metric.tabs.indices, id: \.self) { index in
                            Button {
                                selectedTab = index
                            } label: {
                                Text(metric.tabs[index])
                                    .font(.system(size: 13, weight: .medium))
                                    .padding(.horizontal, 16)
                                    .padding(.vertical, 8)
                                    .background(selectedTab == index ? Color.black : Color.clear)
                                    .foregroundColor(selectedTab == index ? .white : .primary)
                                    .clipShape(Capsule())
                            }
                        }
                    }
                }
                
                // Chart
                ChartView(data: metric.chartData, average: metric.average)
                    .frame(height: 200)
                
                // Time period selector
                TimePeriodSelector(selected: $selectedPeriod)
                
                // Breakdown section
                BreakdownCard(breakdown: metric.breakdown)
                
                // Trends analysis table
                TrendsAnalysisCard(trends: metric.trendAnalysis)
            }
            .padding(20)
        }
        .background(Color(red: 0.965, green: 0.965, blue: 0.970))
    }
}
```

---

### Pattern 9: Ingredient/Food Detail Sheet
```
┌─────────────────────────────────────────────┐
│  Cancel          Edit Ingredient        Add │
├─────────────────────────────────────────────┤
│  Search                           My Foods  │
├─────────────────────────────────────────────┤
│         ┌─────────────────────────┐         │
│         │    ←                ☆   │         │
│         │  (food image)   ✓       │         │
│         │                         │         │
│         │  Chicken Biriyani       │         │
│         │  Common                 │         │
│         │                         │         │
│         │  Nutrition Facts ⓘ      │         │
│         │                         │         │
│         │  Fat    Carbs  Protein  │   404   │
│         │  20g    29g    21g      │   kcal  │
│         │  29%    41%    30%      │  ╭───╮  │
│         │                         │  │   │  │
│         │  Amount                 │  ╰───╯  │
│         │  [1 serving      ▼] - + │         │
│         │                         │         │
│         │  [    Customize     ]   │         │
│         │  [   Add ingredient  ]  │         │
│         └─────────────────────────┘         │
└─────────────────────────────────────────────┘
```

```swift
struct FoodDetailSheet: View {
    let food: FoodItem
    @State private var servings: Double = 1
    
    var body: some View {
        VStack(spacing: 0) {
            // Grab handle
            Capsule()
                .fill(Color.gray.opacity(0.3))
                .frame(width: 36, height: 5)
                .padding(.top, 8)
            
            // Navigation
            HStack {
                Button("Cancel") { }
                    .foregroundColor(DesignSystem.Colors.gray60)
                Spacer()
                Text("Edit Ingredient")
                    .font(.system(size: 17, weight: .semibold))
                Spacer()
                Button("Add") { }
                    .fontWeight(.semibold)
            }
            .padding()
            
            // Tab bar
            HStack {
                Text("Search")
                    .padding(.bottom, 8)
                    .overlay(
                        Rectangle()
                            .frame(height: 2)
                            .offset(y: 4),
                        alignment: .bottom
                    )
                Spacer()
                Text("My Foods")
                    .foregroundColor(DesignSystem.Colors.gray60)
            }
            .padding(.horizontal)
            
            ScrollView {
                VStack(spacing: 20) {
                    // Food card
                    VStack(spacing: 16) {
                        // Header with back and favorite
                        HStack {
                            Button { } label: {
                                Image(systemName: "chevron.left")
                            }
                            Spacer()
                            Button { } label: {
                                Image(systemName: "star")
                            }
                        }
                        .foregroundColor(DesignSystem.Colors.gray40)
                        
                        // Food image placeholder with checkmark
                        ZStack {
                            RoundedRectangle(cornerRadius: 12)
                                .fill(Color.gray.opacity(0.1))
                                .frame(width: 80, height: 80)
                            
                            Circle()
                                .fill(Color.blue)
                                .frame(width: 20, height: 20)
                                .overlay(
                                    Image(systemName: "checkmark")
                                        .font(.system(size: 10, weight: .bold))
                                        .foregroundColor(.white)
                                )
                                .offset(x: 35, y: 35)
                        }
                        
                        // Name
                        Text(food.name)
                            .font(.system(size: 22, weight: .bold))
                        Text("Common")
                            .font(.system(size: 14))
                            .foregroundColor(DesignSystem.Colors.gray60)
                        
                        // Nutrition facts header
                        HStack {
                            Text("Nutrition Facts")
                                .font(.system(size: 15, weight: .semibold))
                            Button { } label: {
                                Image(systemName: "info.circle")
                                    .foregroundColor(DesignSystem.Colors.gray40)
                            }
                            Spacer()
                        }
                        
                        // Macros + Calories
                        HStack(alignment: .top) {
                            // Macros
                            VStack(alignment: .leading, spacing: 8) {
                                MacroRow(label: "Fat", value: "20g", percent: "29%", color: Color(red: 0.35, green: 0.55, blue: 0.95))
                                MacroRow(label: "Carbs", value: "29g", percent: "41%", color: Color(red: 1.0, green: 0.65, blue: 0.25))
                                MacroRow(label: "Protein", value: "21g", percent: "30%", color: Color(red: 0.95, green: 0.40, blue: 0.55))
                            }
                            
                            Spacer()
                            
                            // Calories ring
                            ZStack {
                                Circle()
                                    .stroke(Color.gray.opacity(0.2), lineWidth: 8)
                                
                                // Macro segments
                                Circle()
                                    .trim(from: 0, to: 0.29)
                                    .stroke(Color(red: 0.35, green: 0.55, blue: 0.95), lineWidth: 8)
                                    .rotationEffect(.degrees(-90))
                                
                                Circle()
                                    .trim(from: 0.29, to: 0.70)
                                    .stroke(Color(red: 1.0, green: 0.65, blue: 0.25), lineWidth: 8)
                                    .rotationEffect(.degrees(-90))
                                
                                Circle()
                                    .trim(from: 0.70, to: 1.0)
                                    .stroke(Color(red: 0.95, green: 0.40, blue: 0.55), lineWidth: 8)
                                    .rotationEffect(.degrees(-90))
                                
                                VStack(spacing: 0) {
                                    Text("404")
                                        .font(.system(size: 24, weight: .bold, design: .rounded))
                                    Text("kcal")
                                        .font(.system(size: 12))
                                        .foregroundColor(DesignSystem.Colors.gray60)
                                }
                            }
                            .frame(width: 80, height: 80)
                        }
                        
                        Divider()
                        
                        // Amount selector
                        VStack(alignment: .leading, spacing: 8) {
                            Text("Amount")
                                .font(.system(size: 15, weight: .semibold))
                            
                            HStack {
                                // Dropdown
                                HStack {
                                    Text("1 serving")
                                    Spacer()
                                    Image(systemName: "chevron.right")
                                        .font(.system(size: 12))
                                }
                                .padding()
                                .background(Color.gray.opacity(0.1))
                                .clipShape(RoundedRectangle(cornerRadius: 12))
                                
                                // Stepper
                                HStack(spacing: 0) {
                                    Button { } label: {
                                        Image(systemName: "minus")
                                            .frame(width: 44, height: 44)
                                    }
                                    Divider().frame(height: 24)
                                    Button { } label: {
                                        Image(systemName: "plus")
                                            .frame(width: 44, height: 44)
                                    }
                                }
                                .background(Color.gray.opacity(0.1))
                                .clipShape(RoundedRectangle(cornerRadius: 12))
                            }
                        }
                        
                        // Action buttons
                        VStack(spacing: 12) {
                            Button { } label: {
                                Text("Customize")
                                    .font(.system(size: 17, weight: .semibold))
                                    .foregroundColor(.primary)
                                    .frame(maxWidth: .infinity)
                                    .padding()
                                    .background(Color.gray.opacity(0.15))
                                    .clipShape(RoundedRectangle(cornerRadius: 12))
                            }
                            
                            Button { } label: {
                                Text("Add ingredient")
                                    .font(.system(size: 17, weight: .semibold))
                                    .foregroundColor(.white)
                                    .frame(maxWidth: .infinity)
                                    .padding()
                                    .background(Color.black)
                                    .clipShape(RoundedRectangle(cornerRadius: 12))
                            }
                        }
                        
                        // Report link
                        HStack {
                            Text("Is this information incorrect?")
                                .font(.system(size: 13))
                                .foregroundColor(DesignSystem.Colors.gray60)
                            Button("Report issue") { }
                                .font(.system(size: 13, weight: .medium))
                        }
                    }
                    .padding(20)
                    .background(Color.white)
                    .clipShape(RoundedRectangle(cornerRadius: 20))
                }
                .padding()
            }
        }
        .background(Color.gray.opacity(0.15))
    }
}
```

---

### Pattern 10: Status Badge Component
```swift
struct StatusBadge: View {
    let status: StatusLevel
    let text: String
    
    var body: some View {
        HStack(spacing: 6) {
            Image(systemName: status.icon)
                .font(.system(size: 12, weight: .semibold))
            Text(text)
                .font(.system(size: 14, weight: .semibold))
        }
        .foregroundColor(status.color)
    }
}

enum StatusLevel {
    case normal      // Green checkmark - "Normal range", "Above normal"
    case fair        // Orange dot - "Fair"
    case below       // Red down arrow - "Below normal"
    case stabilizing // Gray arrow - "Stabilizing"
    case noData      // Gray X - "No data", "No trends available"
    
    var color: Color {
        switch self {
        case .normal: return Color(red: 0.20, green: 0.78, blue: 0.45)
        case .fair: return Color(red: 1.0, green: 0.60, blue: 0.20)
        case .below: return Color(red: 0.95, green: 0.35, blue: 0.35)
        case .stabilizing: return Color.gray
        case .noData: return Color.gray
        }
    }
    
    var icon: String {
        switch self {
        case .normal: return "checkmark.circle.fill"
        case .fair: return "circle.fill"
        case .below: return "arrow.down.circle.fill"
        case .stabilizing: return "arrow.right.circle"
        case .noData: return "xmark.circle"
        }
    }
}
```

---

## 📱 SCREEN LAYOUT TEMPLATES

### Home Screen Layout
```swift
struct BevelHomeView: View {
    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: 24) {
                    // Section: Stress & Energy
                    sectionHeader("Stress & Energy")
                    StressCard()
                    EnergyBar()
                    
                    // Section: Nutrition
                    sectionHeader("Nutrition")
                    NutritionSummaryCard()
                    
                    // Section: Health Monitor
                    sectionHeader("Health Monitor")
                    HStack(spacing: 12) {
                        CompactMetricCard(data: rrData)
                        CompactMetricCard(data: rhrData)
                    }
                }
                .padding(.horizontal, 20)
                .padding(.bottom, 100)  // Tab bar clearance
            }
            .background(Color(red: 0.965, green: 0.965, blue: 0.970).ignoresSafeArea())
            .navigationTitle("Today")
            .toolbar {
                ToolbarItem(placement: .topBarLeading) {
                    Button { } label: {
                        Image(systemName: "calendar")
                            .padding(10)
                            .background(Color.white)
                            .clipShape(RoundedRectangle(cornerRadius: 10))
                    }
                }
                ToolbarItem(placement: .topBarTrailing) {
                    Circle()
                        .fill(Color.blue.opacity(0.2))
                        .frame(width: 36, height: 36)
                        .overlay(Text("MC").font(.system(size: 12, weight: .semibold)))
                }
            }
        }
    }
    
    func sectionHeader(_ title: String) -> some View {
        Text(title)
            .font(.system(size: 20, weight: .bold))
            .frame(maxWidth: .infinity, alignment: .leading)
    }
}
```

### Detail Screen Layout (Nutrition)
```swift
struct NutritionDetailView: View {
    var body: some View {
        ScrollView {
            VStack(spacing: 24) {
                // Hero dial
                ScoreDialCard(
                    score: 66,
                    label: "fair",
                    color: .orange,
                    title: "Nutrition",
                    subtitle: "Today, 28 December",
                    showUtensils: true
                )
                
                // Quick stats row
                HStack(spacing: 12) {
                    QuickStatCard(title: "Food Quality", value: "66", status: .fair)
                    QuickStatCard(title: "Glucose Impact", value: "-", status: .noData)
                }
                
                // My Foods link card
                LinkCard(
                    title: "My Foods",
                    subtitle: "0 favorites • 1 recipe • 0 foods"
                )
                
                // Goals card
                GoalsPromptCard()
                
                // Nutritional Details
                DotMatrixMacroCard(fat: 6.3, carbs: 58.7, protein: 9.6, totalGrams: 74.6)
                
                // Energy balance
                EnergyBalanceCard(netEnergy: 260, burned: 73, consumed: 333)
                
                // Food quality contributors
                FoodQualityContributorsCard(contributors: foodContributors)
            }
            .padding(.horizontal, 20)
            .padding(.bottom, 100)
        }
        .background(Color(red: 0.965, green: 0.965, blue: 0.970).ignoresSafeArea())
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            ToolbarItem(placement: .topBarLeading) {
                BackButton()
            }
            ToolbarItem(placement: .principal) {
                Text("Nutrition")
                    .font(.system(size: 17, weight: .semibold))
            }
            ToolbarItem(placement: .topBarTrailing) {
                NavBarPills()
            }
        }
    }
}
```

### Trends List Screen
```swift
struct TrendsListView: View {
    var body: some View {
        ScrollView {
            VStack(spacing: 12) {
                sectionHeader("Trends")
                
                // Full-width metric cards with sparklines
                ForEach(trendMetrics) { metric in
                    MetricSparklineCard(
                        icon: metric.icon,
                        title: metric.title,
                        value: metric.value,
                        unit: metric.unit,
                        status: metric.status,
                        statusText: metric.statusText,
                        sparklineData: metric.sparklineData
                    )
                }
            }
            .padding(.horizontal, 20)
            .padding(.bottom, 100)
        }
        .background(Color(red: 0.965, green: 0.965, blue: 0.970).ignoresSafeArea())
    }
}
```

---

## 🔘 NAVIGATION ELEMENTS

### Back Button (Circle style)
```swift
struct BackButton: View {
    @Environment(\.dismiss) var dismiss
    
    var body: some View {
        Button { dismiss() } label: {
            Image(systemName: "chevron.left")
                .font(.system(size: 14, weight: .semibold))
                .foregroundColor(.primary)
                .frame(width: 40, height: 40)
                .background(Color.white)
                .clipShape(Circle())
                .shadow(color: .black.opacity(0.06), radius: 4, y: 2)
        }
    }
}
```

### Nav Bar Pills (Info + More)
```swift
struct NavBarPills: View {
    var body: some View {
        HStack(spacing: 0) {
            Button { } label: {
                Image(systemName: "info.circle")
                    .frame(width: 40, height: 36)
            }
            
            Divider()
                .frame(height: 20)
            
            Button { } label: {
                Image(systemName: "ellipsis")
                    .frame(width: 40, height: 36)
            }
        }
        .font(.system(size: 14))
        .foregroundColor(.primary)
        .background(Color.white)
        .clipShape(Capsule())
        .shadow(color: .black.opacity(0.06), radius: 4, y: 2)
    }
}
```

### Tab Bar with FAB
```swift
struct BevelTabBar: View {
    @Binding var selectedTab: Int
    let tabs: [(icon: String, label: String)] = [
        ("house.fill", "Home"),
        ("doc.text", "Journal"),
        ("figure.run", "Fitness"),
        ("heart.fill", "Biology")
    ]
    
    var body: some View {
        HStack {
            // Tab items
            ForEach(tabs.indices, id: \.self) { index in
                Button {
                    selectedTab = index
                } label: {
                    VStack(spacing: 4) {
                        Image(systemName: tabs[index].icon)
                            .font(.system(size: 20))
                        Text(tabs[index].label)
                            .font(.system(size: 10))
                    }
                    .foregroundColor(selectedTab == index ? .primary : .gray)
                    .frame(maxWidth: .infinity)
                }
            }
            
            // FAB
            Button { } label: {
                Image(systemName: "plus")
                    .font(.system(size: 20, weight: .semibold))
                    .foregroundColor(.primary)
                    .frame(width: 56, height: 56)
                    .background(Color.white)
                    .clipShape(Circle())
                    .shadow(color: .black.opacity(0.1), radius: 8, y: 4)
            }
        }
        .padding(.horizontal, 20)
        .padding(.vertical, 8)
        .background(.ultraThinMaterial)
    }
}
```

### Time Period Selector
```swift
struct TimePeriodSelector: View {
    @Binding var selected: TimePeriod
    
    var body: some View {
        HStack(spacing: 0) {
            // Previous button
            Button { } label: {
                Image(systemName: "chevron.left")
                    .frame(width: 36, height: 36)
            }
            
            // Period buttons
            ForEach(TimePeriod.allCases, id: \.self) { period in
                Button {
                    selected = period
                } label: {
                    Text(period.rawValue)
                        .font(.system(size: 13, weight: .medium))
                        .padding(.horizontal, 12)
                        .padding(.vertical, 8)
                        .background(selected == period ? Color.white : Color.clear)
                        .clipShape(Capsule())
                }
            }
            
            // Calendar button
            Button { } label: {
                Image(systemName: "calendar")
                    .frame(width: 36, height: 36)
            }
            
            // Next button
            Button { } label: {
                Image(systemName: "chevron.right")
                    .frame(width: 36, height: 36)
            }
        }
        .foregroundColor(.primary)
        .background(Color.gray.opacity(0.1))
        .clipShape(Capsule())
    }
}

enum TimePeriod: String, CaseIterable {
    case oneMonth = "1M"
    case threeMonths = "3M"
    case sixMonths = "6M"
    case oneYear = "1Y"
}
```

---

## ✨ VIEW MODIFIERS

```swift
extension View {
    // Bevel-style subtle shadow
    func bevelCardShadow() -> some View {
        self.shadow(
            color: Color.black.opacity(0.04),
            radius: 8,
            x: 0,
            y: 2
        )
    }
    
    // Complete premium card styling
    func premiumCard() -> some View {
        self
            .background(Color.white)
            .clipShape(RoundedRectangle(cornerRadius: 16))
            .bevelCardShadow()
    }
    
    // Standard horizontal padding
    func screenPadding() -> some View {
        self.padding(.horizontal, 20)
    }
    
    // Existing modifiers (continue using)
    func liquidGlassCard() -> some View { ... }
    func glassmorphicCard() -> some View { ... }
}
```

---

## 🎭 ANIMATIONS

```swift
// Card press effect
struct CardPressStyle: ButtonStyle {
    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .scaleEffect(configuration.isPressed ? 0.98 : 1.0)
            .animation(.spring(response: 0.3, dampingFraction: 0.7), value: configuration.isPressed)
    }
}

// Number counting animation
struct AnimatedNumber: View {
    let value: Int
    @State private var displayValue: Int = 0
    
    var body: some View {
        Text("\(displayValue)")
            .contentTransition(.numericText())
            .onAppear {
                withAnimation(.easeOut(duration: 0.8)) {
                    displayValue = value
                }
            }
    }
}

// Gauge fill animation
struct AnimatedGauge: View {
    let targetProgress: Double
    @State private var progress: Double = 0
    
    var body: some View {
        // Gauge implementation
        .onAppear {
            withAnimation(.easeOut(duration: 1.0).delay(0.3)) {
                progress = targetProgress
            }
        }
    }
}
```

---

## 📋 UI IMPLEMENTATION CHECKLIST

When building any screen, verify:

### Colors & Backgrounds
- [ ] Background is appBackground (#F6F6F8), NOT pure white
- [ ] Cards are white with subtle 4% opacity shadow
- [ ] Status colors are consistent (green/orange/red)
- [ ] Macro colors are consistent (blue=fat, orange=carbs, pink=protein)
- [ ] Dark mode uses borders instead of shadows

### Typography
- [ ] Screen title: 34pt bold
- [ ] Section headers: 20pt bold
- [ ] Card labels: 13pt medium gray
- [ ] Primary values: 32-48pt bold rounded
- [ ] Units: 14-16pt regular gray
- [ ] Status text: 14pt semibold, colored

### Spacing
- [ ] Screen horizontal padding: 20pt
- [ ] Section spacing: 24pt
- [ ] Card gap (same row): 12pt
- [ ] Card internal padding: 16pt
- [ ] Card corner radius: 16pt
- [ ] Bottom padding for tab bar: 100pt

### Components
- [ ] Cards have → chevron if tappable
- [ ] Status badges use correct icons (✓/●/↓/✕)
- [ ] Sparklines in metric cards show trends
- [ ] Navigation uses pill buttons (info + more)
- [ ] FAB (floating action button) in tab bar
- [ ] Back button is circular with shadow

### Data Visualization
- [ ] Dot matrices for macro breakdowns
- [ ] Score dials for quality scores (0-100)
- [ ] Energy balance bars with gradient
- [ ] Horizontal range indicators for health metrics
- [ ] Progress bars with threshold markers

### Quality
- [ ] No heavy shadows (max 4% opacity)
- [ ] No cramped layouts (generous spacing)
- [ ] Large, readable numbers (hero metrics)
- [ ] Smooth animations on interactions
- [ ] Consistent design language throughout

---

## 🚀 IMPLEMENTATION PRIORITY

### Phase 1: Design System Updates
1. Add `appBackground` color (#F6F6F8)
2. Add status colors (statusNormal, statusFair, statusBelow)
3. Add consistent macro colors
4. Create `bevelCardShadow()` modifier
5. Update spacing constants

### Phase 2: Core Components
1. `StatusBadge` - Status indicators
2. `MetricSparklineCard` - Trends display
3. `ScoreDialCard` - Hero scores
4. `DotMatrixMacroCard` - Macro visualization
5. `EnergyBalanceBar` - Net energy display

### Phase 3: Navigation Components
1. `BackButton` - Circular back
2. `NavBarPills` - Info + more buttons
3. `BevelTabBar` - Tab bar with FAB
4. `TimePeriodSelector` - Chart time filters

### Phase 4: Screen Rebuilds
1. Nutrition screens (highest visual impact)
2. Home screen (hero glucose + sections)
3. Glucose detail screens (trends + metrics)
4. Medication screens (consistency)

---

## 📚 QUICK REFERENCE

### Glucose Ranges (Clinical)
| Range | mg/dL | Color |
|-------|-------|-------|
| Very Low | <54 | Dark Red |
| Low | 54-69 | Red |
| In Range | 70-180 | Green |
| High | 181-250 | Orange |
| Very High | >250 | Dark Red |

### Status Mappings
| Status | Color | Icon | Text Examples |
|--------|-------|------|---------------|
| Normal | Green | ✓ | "Normal range", "Above normal" |
| Fair | Orange | ● | "Fair" |
| Below | Red | ↓ | "Below normal" |
| Stabilizing | Gray | → | "Stabilizing" |
| No Data | Gray | ✕ | "No data", "No trends available" |

### Macro Colors (ALWAYS use these)
| Macro | Color | Hex |
|-------|-------|-----|
| Fat | Blue | #5A8CF2 |
| Carbs | Orange | #FFA640 |
| Protein | Pink | #F2668C |

---

*This document combines project structure with Bevel-inspired premium UI patterns. Update when making structural changes or adding new design patterns.*