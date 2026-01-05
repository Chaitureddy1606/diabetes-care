# Wireframe Analysis - Diabetes Care App

## Wireframe 1: Core Screens Analysis

**Based on**: Ultrahuman M1 design principles + Advanced iOS UI/UX
**Status**: ✅ Analyzed - Ready for Implementation Planning

---

## 🎯 Design System Alignment

### Color Palette (Dark Mode Focus)
- **Background Primary**: `#1A1A24` (Dark card surface)
- **Text Primary**: White (100% opacity)
- **Text Secondary**: White 60% opacity
- **Accent Blue**: For next dose highlighting
- **Status Colors**: Green (in-range), Yellow (warning), Red (critical)

### Typography Hierarchy
- **Hero Numbers**: 56-72pt Bold (Glucose values)
- **Section Headers**: 20pt Semibold
- **Body Text**: 16pt Regular
- **Labels**: 14pt Medium
- **Small Text**: 12pt Regular

### Spacing System
- **Screen Margins**: 20px horizontal
- **Card Padding**: 16px internal
- **Vertical Gaps**: 16px between cards
- **Touch Targets**: Minimum 44x44pt (Apple HIG compliant)

---

## 📱 Screen-by-Screen Analysis

### Screen 1: HOME (Dashboard)

#### Key UI Patterns Identified:

1. **Personalized Greeting** (Time-aware)
   - "Good Morning, Rahul 👋"
   - Dynamic status line below
   - **Implementation**: SwiftUI `Text` with date formatter

2. **Hero Glucose Circle with Concentric Dots**
   - **Pattern Match**: Ultrahuman HRV visualization style
   - **Dots**: Color-coded (Green/Yellow/Red) showing last 6 hours
   - **Center**: Large value (142 mg/dL) + trend arrow
   - **Status Badge**: "● In Range" with timestamp
   - **Implementation**: 
     - Use `CircularMetricView` from UltrahumanInspiredComponents
     - Add dot ring layer with `ZStack` and `ForEach`
     - Custom `Path` for dot positioning

3. **24-Hour Mini Graph**
   - Line chart with target zone (shaded area 70-180)
   - White line for glucose values
   - Time labels: 6AM, 12PM, 6PM, Now
   - **Implementation**: 
     - Use SwiftUI `Charts` framework (iOS 16+)
     - Or custom `Path` with `GeometryReader`
     - Shaded area using `Rectangle` with opacity

4. **Quick Actions Row**
   - 3 buttons: Log Meal, Log Dose, Report
   - Icon + label pattern
   - **Implementation**: `HStack` with custom button style

5. **Upcoming Card**
   - Medication/meal reminder
   - Countdown timer
   - "Take Now" action button
   - **Implementation**: Card with accent border, `Timer` for countdown

#### SwiftUI Component Breakdown:
```swift
HomeDashboardView
├── HeaderView (greeting + status)
├── HeroGlucoseCircleView (dots + center value)
├── MiniGlucoseChartView (24-hour line graph)
├── QuickActionsRowView (3 action buttons)
└── UpcomingCardView (next medication/meal)
```

---

### Screen 2: GLUCOSE (Detailed Monitoring)

#### Key UI Patterns Identified:

1. **Expanded Hero Circle**
   - Larger version (280pt diameter)
   - More dot rings (6 rings = 3 hours history)
   - Rate of change text: "+12 mg/dL in last 30 min"
   - Trend word: "Rising", "Falling", "Stable"
   - **Implementation**: Enhanced `CircularMetricView` with additional rings

2. **Stats Row (3 Cards)**
   - Time in Range % (primary metric)
   - Average glucose
   - Lows/Highs minutes
   - **Implementation**: `HStack` with equal-width cards

3. **Time Filter Pills**
   - 3H, 6H, 12H, 24H, 7D options
   - Selected: White bg, black text
   - **Implementation**: `RangeSegmentedControl` from components

4. **Detailed Graph with Zones**
   - Color-coded zones (Red >250, Green 70-180, Red <54)
   - Grid lines at thresholds
   - Interactive: Tap for values, pinch to zoom
   - **Implementation**: 
     - Custom `ZStack` with zone rectangles
     - `GlucoseRangeIndicatorView` extended version
     - SwiftUI `Charts` with `ChartBackground` for zones

5. **Events Timeline**
   - Correlated events (meals, meds, exercise)
   - Impact indicators (↗ +38, ↘ -52)
   - Color-coded by type
   - **Implementation**: `List` with custom row design

#### SwiftUI Component Breakdown:
```swift
GlucoseDetailView
├── ExpandedHeroCircleView
├── StatsRowView (3 metric cards)
├── TimeFilterPillsView
├── DetailedGlucoseChartView (zones + line)
└── EventsTimelineView (meals/meds/exercise)
```

---

### Screen 3: MEALS (Food Logging)

#### Key UI Patterns Identified:

1. **Hero Log Meal Card**
   - Gradient background (Orange → Yellow)
   - Large camera capture area (120x120pt)
   - Meal type pills: Breakfast, Lunch, Dinner, Snack
   - **Implementation**: 
     - `FeaturePromoCard` variant with gradient
     - `CameraView` wrapper for capture
     - Custom meal type selector

2. **Quick Add Favorites**
   - Horizontal scrollable food cards
   - One-tap add to meal
   - **Implementation**: `ScrollView(.horizontal)` with `LazyHStack`

3. **Today's Meals List**
   - Meal sections with headers
   - Food items with photos
   - Glucose impact indicator (●●●○○)
   - Expandable sections
   - **Implementation**: 
     - `ExpandableCategoryCard` from components
     - Custom food row with photo thumbnail
     - Impact dots using `HStack` of circles

4. **Daily Summary Card**
   - Progress bar for carbs (120g / 180g)
   - Learning insight: "Avg glucose impact: +42 mg/dL"
   - **Implementation**: Progress bar + insight text

#### Food Recognition Flow:
- Camera capture → ML recognition → Confirm screen
- Shows detected foods with confidence
- Portion size selector
- Glucose prediction
- **Implementation**: Core ML + Vision framework

#### SwiftUI Component Breakdown:
```swift
MealsView
├── LogMealHeroCardView (camera + meal types)
├── QuickAddFavoritesView (scrollable)
├── TodaysMealsListView (expandable sections)
└── DailySummaryCardView (progress + insight)
```

---

### Screen 4: MEDS (Medication Management)

#### Key UI Patterns Identified:

1. **24-Hour Medication Dial** ⭐ **UNIQUE PATTERN**
   - Clock face with 12-hour markers
   - Dose markers around perimeter
   - Taken (●) vs Pending (○) states
   - Center: Next dose countdown
   - **Implementation**: 
     - Custom `ZStack` with `Circle` and `Path`
     - `ForEach` for dose markers
     - `GeometryReader` for positioning
     - Clock hand animation using `rotationEffect`

2. **Next Dose Card**
   - Accent left border (4pt blue)
   - Medication details
   - Countdown timer
   - Action buttons (Remind, Take Now)
   - **Implementation**: Card with `overlay` for accent border

3. **Today's Schedule List**
   - Chronological list
   - Completed: Green checkmark
   - Pending: Hollow circle
   - Actual vs scheduled time
   - **Implementation**: `List` with custom row styling

4. **Adherence Streak**
   - Gamification element
   - Progress bar
   - Percentage display
   - **Implementation**: Streak card with progress indicator

#### Dose Logging Flow:
- Bottom sheet modal
- Dose adjuster (stepper)
- Injection site selector
- Context info (current glucose, last meal)
- **Implementation**: `.sheet` modifier with custom content

#### SwiftUI Component Breakdown:
```swift
MedicationsView
├── MedicationDialView (24-hour clock)
├── NextDoseCardView (accent border)
├── TodaysScheduleListView (chronological)
└── AdherenceStreakCardView
```

---

## 🎨 Key Design Patterns Summary

### 1. **Circular Visualizations** (Ultrahuman-inspired)
- Hero glucose circles with concentric dots
- 24-hour medication dial (clock metaphor)
- Used for: Primary metrics, schedules

### 2. **Color-Coded Zones**
- Green (optimal), Yellow (warning), Red (critical)
- Applied to: Glucose ranges, graph zones, status indicators

### 3. **Impact Indicators**
- Dots (●●●○○) for glucose impact
- Arrows (↗ ↘) for trends
- Numbers (+38, -52) for quantified changes

### 4. **Expandable Sections**
- Meal categories
- Event timelines
- Progressive disclosure pattern

### 5. **Action-Oriented Cards**
- Quick actions
- Upcoming reminders
- Status cards with CTAs

### 6. **Gradient Heroes**
- Log meal card (Orange→Yellow)
- Food-associated warm colors
- Draws attention to primary actions

---

## 📐 Spacing & Layout System

### Grid System
- **Screen Width**: 375pt (iPhone standard)
- **Margins**: 20pt horizontal
- **Card Gap**: 16pt vertical
- **Internal Padding**: 16pt within cards

### Component Sizes
- **Hero Circle**: 200pt (home), 280pt (detail)
- **Quick Action Buttons**: 80x80pt
- **Food Cards**: 80x100pt
- **Photo Thumbnails**: 60x60pt
- **Stats Cards**: Equal width in row

### Corner Radius
- **Cards**: 16-20pt
- **Buttons**: 20-24pt (pill shape)
- **Thumbnails**: 8pt
- **Progress Bars**: 4pt

---

## 🔧 Technical Implementation Notes

### Required Frameworks
- **SwiftUI Charts**: For glucose graphs
- **Core ML**: Food recognition
- **Vision**: Image processing
- **Camera**: AVFoundation for capture
- **Timers**: For countdowns and updates

### Data Models Needed
- `GlucoseReading` (value, timestamp, type, notes)
- `Meal` (foods, portions, timestamp, photo)
- `Medication` (name, dose, schedule, type)
- `MealEvent`, `MedicationEvent`, `ExerciseEvent`

### State Management
- `@State` for UI state (selected filters, expanded sections)
- `@ObservableObject` for data models
- `@EnvironmentObject` for shared state (user profile, settings)

### Performance Considerations
- Lazy loading for meal lists
- Image caching for food photos
- Chart data aggregation (don't render all points)
- Background processing for ML recognition

---

## ✅ Ready for Wireframe 2

**Status**: Analysis complete, waiting for Wireframe 2

**What's Documented**:
- ✅ All 4 screens analyzed
- ✅ Component breakdown identified
- ✅ Design patterns mapped
- ✅ Implementation strategy outlined

**Waiting For**:
- ⏳ Wireframe 2 (additional screens/flows)

---

*Analysis based on Ultrahuman M1 patterns + iOS HIG best practices*

