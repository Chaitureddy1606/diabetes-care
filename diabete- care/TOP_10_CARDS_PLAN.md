# Top 10 Essential Diabetes & Wellness Cards

## Health Metrics Decision: REMOVE from Home Screen

**Recommendation:** Remove the current Health Metrics section from Home Screen.

**Reasons:**
1. Generic health metrics (weight, BP, HR) clutter the diabetes-focused experience
2. They duplicate Apple Health data without adding diabetes context
3. Better approach: Integrate relevant metrics INTO diabetes-specific cards (e.g., HR during activity, BP in lab results)

**Where to Move Health Metrics:**
- Create a separate "Health" tab in the main TabView (not home tabs)
- Or access via Settings > Health Connections

---

## Top 10 Essential Cards (Ranked by Diabetes Impact)

### 1. Insulin Tracker Card - "Active Insulin"
**Why Essential:** Insulin is the #1 treatment for diabetes. Tracking IOB prevents stacking and hypos.

**Visual Concept:**
```
┌─────────────────────────────────────────────────────┐
│  💉 Active Insulin                             →    │
│                                                     │
│  ╭─────────────────────────────────────────╮       │
│  │  IOB (Insulin on Board)                 │       │
│  │                                         │       │
│  │       2.4 units                         │       │
│  │       ━━━━━━━━━━━━━━━━━━●━━━━━━         │       │
│  │       ↓ decay curve                     │       │
│  │                                         │       │
│  │  ⏱️ Peaks in 45 min  │  🕐 Clear by 2PM │       │
│  ╰─────────────────────────────────────────╯       │
│                                                     │
│  Today's Log                                        │
│  ╭─────────────────────────────────────────╮       │
│  │  8:00   Rapid    4u   🍳 Breakfast  ✓  │       │
│  │  12:30  Rapid    6u   🥗 Lunch      ✓  │       │
│  │  ─────────────────────────────────────  │       │
│  │  10:00  Basal   12u   💤 Lantus     ○  │       │
│  ╰─────────────────────────────────────────╯       │
│                                                     │
│  Daily: 10u / 22u                    Basal pending │
│                                                     │
│  ┌─────────────────────────────────────────┐       │
│  │  💉 Log Dose  │  🧮 Dose Calculator    │       │
│  └─────────────────────────────────────────┘       │
└─────────────────────────────────────────────────────┘
```

**Key Features:**
- Real-time IOB with decay curve visualization
- Peak time prediction
- Dose history with meal context
- Built-in dose calculator
- Basal vs bolus separation
- Stacking warning alerts

**Data Model:**
```swift
@Model class InsulinDose {
    var id: UUID
    var timestamp: Date
    var units: Double
    var insulinType: InsulinType // rapid, short, intermediate, long
    var brand: String? // Humalog, Novolog, Lantus, etc.
    var mealContext: MealContext?
    var glucoseAtTime: Int?
    var notes: String
}

enum InsulinType: String, Codable {
    case rapid       // Peaks 1-2h, duration 3-4h
    case short       // Peaks 2-4h, duration 5-8h
    case intermediate // Peaks 4-12h, duration 12-18h
    case long        // No peak, duration 20-24h
}
```

---

### 2. Activity Impact Card - "Move & Glucose"
**Why Essential:** Exercise directly affects glucose. Understanding patterns prevents hypos during/after activity.

**Visual Concept:**
```
┌─────────────────────────────────────────────────────┐
│  🏃 Activity & Glucose                         →    │
│                                                     │
│  Today's Activity                                   │
│  ╭─────────────────────────────────────────╮       │
│  │      Glucose Response to Exercise       │       │
│  │                                         │       │
│  │  180┤        ╭──╮                       │       │
│  │     │       ╱    ╲                      │       │
│  │  140┤──────╱──────╲──────────          │       │
│  │     │     ╱  🏃    ╲     ╲             │       │
│  │  100┤    ╱  30min   ╲─────────         │       │
│  │     │                                   │       │
│  │   70┤                                   │       │
│  │     └────────────────────────────       │       │
│  │      9AM   10AM   11AM   12PM  1PM      │       │
│  ╰─────────────────────────────────────────╯       │
│                                                     │
│  ╭──────────────╮  ╭──────────────╮                │
│  │  ↓ 52 mg/dL │  │  🔥 180 cal  │                │
│  │  Drop after │  │  Burned      │                │
│  ╰──────────────╯  ╰──────────────╯                │
│                                                     │
│  ╭────────────╮ ╭────────────╮ ╭────────────╮     │
│  │ 🚶 3,200  │ │ ⏱️ 42min  │ │ ❤️ 118bpm │     │
│  │   steps   │ │  active   │ │  avg HR   │     │
│  ╰────────────╯ ╰────────────╯ ╰────────────╯     │
│                                                     │
│  💡 Walking after meals lowers glucose 28% more   │
│                                                     │
│  ┌─────────────────────────────────────────┐       │
│  │       🏃 Log Activity                   │       │
│  └─────────────────────────────────────────┘       │
└─────────────────────────────────────────────────────┘
```

**Key Features:**
- Glucose overlay during activity periods
- Pre/post exercise glucose change
- Activity metrics (steps, duration, HR)
- Pattern-based insights
- HealthKit workout integration
- Exercise type impact comparison

---

### 3. Sleep & Glucose Card - "Night Patterns"
**Why Essential:** Poor sleep raises glucose. Dawn phenomenon affects morning readings.

**Visual Concept:**
```
┌─────────────────────────────────────────────────────┐
│  😴 Sleep & Glucose                            →    │
│                                                     │
│  Last Night: 7h 32m                                │
│  ╭─────────────────────────────────────────╮       │
│  │  ████ Deep  ░░░░ Light  ▓▓▓▓ REM       │       │
│  │  ████░░░░░░▓▓▓▓░░░░████░░░░▓▓▓▓░░░░   │       │
│  │  11PM                            6:30AM │       │
│  ╰─────────────────────────────────────────╯       │
│                                                     │
│  Overnight Glucose                                  │
│  ╭─────────────────────────────────────────╮       │
│  │  140─╮                          ╭───── │       │
│  │      ╰──────────────────────────╯      │       │
│  │  110─           stable                  │       │
│  │   80─                                   │       │
│  │      12AM   2AM    4AM    6AM   8AM    │       │
│  ╰─────────────────────────────────────────╯       │
│                                                     │
│  ╭──────────────╮  ╭──────────────╮                │
│  │  ✓ Stable   │  │  Dawn: +18  │                │
│  │  Overnight  │  │  mg/dL rise │                │
│  ╰──────────────╯  ╰──────────────╯                │
│                                                     │
│  Sleep Quality Impact This Week:                   │
│  ╭─────────────────────────────────────────╮       │
│  │  😴 Good sleep   →  TIR 82%  ✓         │       │
│  │  😫 Poor sleep   →  TIR 61%  ⚠️        │       │
│  ╰─────────────────────────────────────────╯       │
│                                                     │
│  💡 6+ hours sleep correlates with 21% better TIR │
└─────────────────────────────────────────────────────┘
```

**Key Features:**
- Sleep stage visualization
- Overnight glucose trend
- Dawn phenomenon detection & quantification
- Sleep quality → TIR correlation
- Weekly pattern analysis
- Bedtime glucose target reminder

---

### 4. Hydration Tracker Card - "Water Balance"
**Why Essential:** Dehydration concentrates blood glucose. High glucose increases urination.

**Visual Concept:**
```
┌─────────────────────────────────────────────────────┐
│  💧 Hydration                                  →    │
│                                                     │
│  ╭─────────────────────────────────────────╮       │
│  │                                         │       │
│  │         ╭───────╮                       │       │
│  │        │░░░░░░░│     1.2L / 2.5L       │       │
│  │        │░░░░░░░│                        │       │
│  │        │███████│     48%                │       │
│  │        │███████│     ⚠️ Behind target  │       │
│  │        │███████│                        │       │
│  │         ╰───────╯                       │       │
│  │                                         │       │
│  ╰─────────────────────────────────────────╯       │
│                                                     │
│  Hourly Intake                                      │
│  ╭─────────────────────────────────────────╮       │
│  │  ○ ○ ● ● ● ○ ● ○ ○ ○ ○ ○               │       │
│  │  6  7  8  9 10 11 12 1  2  3  4  5     │       │
│  │  AM                    PM               │       │
│  ╰─────────────────────────────────────────╯       │
│                                                     │
│  ⚠️ Glucose is 220 - drink extra water today      │
│                                                     │
│  ┌─────────┐ ┌─────────┐ ┌─────────┐ ┌────────┐   │
│  │ +250ml │ │ +500ml │ │ ☕ 150 │ │ Custom │   │
│  │  💧    │ │  💧💧  │ │  Tea   │ │   ✏️   │   │
│  └─────────┘ └─────────┘ └─────────┘ └────────┘   │
└─────────────────────────────────────────────────────┘
```

**Key Features:**
- Visual water glass fill animation
- Hourly intake timeline
- Smart target based on glucose + activity + weather
- High glucose hydration alert
- Quick log buttons (250ml, 500ml, custom)
- Beverage type tracking (water, tea, coffee)

---

### 5. Carb Counting Card - "Smart Carbs"
**Why Essential:** Carbs directly spike glucose. Accurate counting = better control.

**Visual Concept:**
```
┌─────────────────────────────────────────────────────┐
│  🍞 Carb Tracker                               →    │
│                                                     │
│  Today's Carbs                                      │
│  ╭─────────────────────────────────────────╮       │
│  │                                         │       │
│  │         45g / 120g daily budget        │       │
│  │                                         │       │
│  │  ████████████████░░░░░░░░░░░░░░  38%   │       │
│  │                                         │       │
│  │  ╭─────╮ ╭─────╮ ╭─────╮ ╭─────╮      │       │
│  │  │ 🌅 │ │ ☀️ │ │ 🌙 │ │ 🍪 │      │       │
│  │  │ 15g │ │ 22g │ │ --  │ │ 8g  │      │       │
│  │  │ ✓  │ │ ✓  │ │ ○  │ │ ✓  │      │       │
│  │  ╰─────╯ ╰─────╯ ╰─────╯ ╰─────╯      │       │
│  │  Brkfst  Lunch  Dinner  Snack         │       │
│  ╰─────────────────────────────────────────╯       │
│                                                     │
│  Remaining Budget                                   │
│  ╭─────────────────────────────────────────╮       │
│  │  🍽️ Dinner: 35g  │  🍪 Snacks: 12g    │       │
│  ╰─────────────────────────────────────────╯       │
│                                                     │
│  Recent Impact                                      │
│  ╭─────────────────────────────────────────╮       │
│  │  🍞 Sandwich (30g) → +62 mg/dL in 2h   │       │
│  │  🍎 Apple (15g)    → +28 mg/dL in 1h   │       │
│  ╰─────────────────────────────────────────╯       │
│                                                     │
│  ┌─────────────────────────────────────────┐       │
│  │  📷 Scan Food  │  ✏️ Manual Entry     │       │
│  └─────────────────────────────────────────┘       │
└─────────────────────────────────────────────────────┘
```

**Key Features:**
- Daily carb budget with meal allocation
- Per-meal carb tracking
- Remaining budget calculator
- Food → glucose impact history
- Photo-based carb estimation
- Glycemic index indicators

---

### 6. Blood Pressure Card - "Heart Health"
**Why Essential:** Diabetes doubles heart disease risk. BP monitoring is critical.

**Visual Concept:**
```
┌─────────────────────────────────────────────────────┐
│  ❤️ Blood Pressure                             →    │
│                                                     │
│  Latest Reading: Today 8:15 AM                     │
│  ╭─────────────────────────────────────────╮       │
│  │                                         │       │
│  │         128 / 82 mmHg                  │       │
│  │         ━━━━━━━━━━━━━━━━━              │       │
│  │                                         │       │
│  │    ❤️ 72 bpm     ✓ Elevated (Stage 1) │       │
│  │                                         │       │
│  ╰─────────────────────────────────────────╯       │
│                                                     │
│  7-Day Trend                                        │
│  ╭─────────────────────────────────────────╮       │
│  │  140─┬─────────────────────────────     │       │
│  │      │  ●     ●           ●             │       │
│  │  120─┼──●─────●───●───●───●─────●──    │       │
│  │      │                                  │       │
│  │   80─┼──○─────○───○───○───○─────○──    │       │
│  │      │  M   T   W   T   F   S   S      │       │
│  │   60─┴─────────────────────────────     │       │
│  ╰─────────────────────────────────────────╯       │
│                                                     │
│  ╭──────────────╮  ╭──────────────╮                │
│  │  Avg: 125/80 │  │  Range:     │                │
│  │  This week   │  │  118-132    │                │
│  ╰──────────────╯  ╰──────────────╯                │
│                                                     │
│  💡 Morning readings slightly elevated             │
│                                                     │
│  ┌─────────────────────────────────────────┐       │
│  │       ⊕ Log Blood Pressure             │       │
│  └─────────────────────────────────────────┘       │
└─────────────────────────────────────────────────────┘
```

**Key Features:**
- Systolic/Diastolic with classification
- Heart rate display
- 7-day trend chart (dual line)
- Average and range stats
- Time-of-day patterns
- Medication correlation

**BP Classifications:**
- Normal: <120/<80
- Elevated: 120-129/<80
- Stage 1: 130-139/80-89
- Stage 2: ≥140/≥90

---

### 7. Weight Tracker Card - "Body Metrics"
**Why Essential:** Weight affects insulin sensitivity. Even 5% loss improves glucose.

**Visual Concept:**
```
┌─────────────────────────────────────────────────────┐
│  ⚖️ Weight & Body                              →    │
│                                                     │
│  Current Weight                                     │
│  ╭─────────────────────────────────────────╮       │
│  │                                         │       │
│  │         72.4 kg                         │       │
│  │         ↓ 0.3 kg from yesterday        │       │
│  │                                         │       │
│  │  Goal: 68 kg  │  To go: 4.4 kg         │       │
│  │  ████████████████████░░░░░░░░  71%     │       │
│  │                                         │       │
│  ╰─────────────────────────────────────────╯       │
│                                                     │
│  30-Day Trend                                       │
│  ╭─────────────────────────────────────────╮       │
│  │  76─╮                                   │       │
│  │     ╰──╮                                │       │
│  │  74─   ╰───╮                            │       │
│  │            ╰───╮                        │       │
│  │  72─           ╰───────●                │       │
│  │     Dec 1              Dec 30           │       │
│  ╰─────────────────────────────────────────╯       │
│                                                     │
│  ╭────────────╮ ╭────────────╮ ╭────────────╮     │
│  │  -3.2 kg  │ │ BMI: 24.1 │ │ 🎯 On     │     │
│  │  30 days  │ │  Normal   │ │   Track   │     │
│  ╰────────────╯ ╰────────────╯ ╰────────────╯     │
│                                                     │
│  💡 -5% weight = 15% better insulin sensitivity   │
│                                                     │
│  ┌─────────────────────────────────────────┐       │
│  │       ⊕ Log Weight                     │       │
│  └─────────────────────────────────────────┘       │
└─────────────────────────────────────────────────────┘
```

**Key Features:**
- Current weight with daily change
- Goal progress bar
- 30-day trend line
- BMI calculation and classification
- Insulin sensitivity correlation insight
- Waist circumference tracking (optional)

---

### 8. Stress & HRV Card - "Mind-Body"
**Why Essential:** Stress releases cortisol → raises glucose. HRV indicates stress level.

**Visual Concept:**
```
┌─────────────────────────────────────────────────────┐
│  🧘 Stress & Recovery                          →    │
│                                                     │
│  Current State                                      │
│  ╭─────────────────────────────────────────╮       │
│  │                                         │       │
│  │      ╭─────────────────────╮            │       │
│  │     ╱   ╲     HRV: 42ms   ╱ ╲           │       │
│  │    ╱     ╲    ─────────  ╱   ╲          │       │
│  │   ╱ 😌   ╲              ╱  😰 ╲         │       │
│  │  ╱  Calm   ╲ ──────●── ╱ Stress╲        │       │
│  │              ╲       ╱                  │       │
│  │               ╲     ╱                   │       │
│  │                ╲   ╱                    │       │
│  │                 ╲ ╱                     │       │
│  │                                         │       │
│  │         Moderate Stress                 │       │
│  ╰─────────────────────────────────────────╯       │
│                                                     │
│  Today's Pattern                                    │
│  ╭─────────────────────────────────────────╮       │
│  │  HRV │  ●──●  ●──────●                  │       │
│  │      │     ╲╱        ╲────●             │       │
│  │      └────────────────────────          │       │
│  │      6AM   9AM   12PM  3PM  6PM         │       │
│  ╰─────────────────────────────────────────╯       │
│                                                     │
│  Stress → Glucose Impact                           │
│  ╭─────────────────────────────────────────╮       │
│  │  High stress days: Avg glucose +22 mg/dL│       │
│  ╰─────────────────────────────────────────╯       │
│                                                     │
│  ┌───────────────┐  ┌───────────────┐             │
│  │  🧘 Breathe  │  │  📝 Log Mood │             │
│  └───────────────┘  └───────────────┘             │
└─────────────────────────────────────────────────────┘
```

**Key Features:**
- HRV-based stress gauge
- Real-time stress state indicator
- Daily HRV trend chart
- Stress → glucose correlation
- Breathing exercise launcher
- Mood logging

---

### 9. Fasting Tracker Card - "Time-Restricted Eating"
**Why Essential:** Intermittent fasting improves insulin sensitivity. Many diabetics use it.

**Visual Concept:**
```
┌─────────────────────────────────────────────────────┐
│  🕐 Fasting Window                             →    │
│                                                     │
│  Current Status: EATING WINDOW                     │
│  ╭─────────────────────────────────────────╮       │
│  │                                         │       │
│  │              ╭───────╮                  │       │
│  │          ╱‾‾‾│ 16:8  │‾‾‾╲              │       │
│  │         │    │       │    │             │       │
│  │        │     │ 12:34 │     │            │       │
│  │       ●──────│ left  │──────○           │       │
│  │      8PM     ╰───────╯     12PM         │       │
│  │      Start              End             │       │
│  │                                         │       │
│  │     ████████████████░░░░░░░░            │       │
│  │     Fasted: 3h 26m  │  Eating: 4h 34m  │       │
│  ╰─────────────────────────────────────────╯       │
│                                                     │
│  This Week                                          │
│  ╭─────────────────────────────────────────╮       │
│  │  M   T   W   T   F   S   S              │       │
│  │  ✓   ✓   ✓   ✓   ○   ○   ○              │       │
│  │  16h 17h 16h 15h                        │       │
│  ╰─────────────────────────────────────────╯       │
│                                                     │
│  ╭──────────────╮  ╭──────────────╮                │
│  │  🔥 4 day   │  │  Avg: 16.2h │                │
│  │    streak   │  │  fast time  │                │
│  ╰──────────────╯  ╰──────────────╯                │
│                                                     │
│  ┌─────────────────────────────────────────┐       │
│  │  🍽️ Start Eating  │  ⏸️ End Eating    │       │
│  └─────────────────────────────────────────┘       │
└─────────────────────────────────────────────────────┘
```

**Key Features:**
- Circular fasting timer
- Eating/fasting window toggle
- Weekly completion calendar
- Streak tracking
- Average fasting duration
- Customizable schedules (16:8, 18:6, 20:4, OMAD)

---

### 10. Glucose Patterns Card - "Weekly Insights"
**Why Essential:** Pattern recognition prevents recurring issues. AI-driven insights.

**Visual Concept:**
```
┌─────────────────────────────────────────────────────┐
│  📊 This Week's Patterns                       →    │
│                                                     │
│  Pattern Alert                                      │
│  ╭─────────────────────────────────────────╮       │
│  │  🔴 Post-Lunch Highs (4 of 7 days)     │       │
│  │                                         │       │
│  │  Your glucose rises >180 after lunch   │       │
│  │  Average spike: +68 mg/dL              │       │
│  │                                         │       │
│  │  📈 Pattern visualization:              │       │
│  │     12PM    1PM    2PM    3PM          │       │
│  │      ●───────●                          │       │
│  │             ╱ ╲                         │       │
│  │            ╱   ╲───────●               │       │
│  │                                         │       │
│  │  💡 Try: Walking 10min after lunch     │       │
│  ╰─────────────────────────────────────────╯       │
│                                                     │
│  Other Patterns Detected                           │
│  ╭─────────────────────────────────────────╮       │
│  │  🟡 Dawn phenomenon on 3 days          │       │
│  │  🟢 Evening TIR improved to 85%        │       │
│  │  🟡 Weekend control differs from week  │       │
│  ╰─────────────────────────────────────────╯       │
│                                                     │
│  Weekly Summary                                     │
│  ╭────────────╮ ╭────────────╮ ╭────────────╮     │
│  │  TIR: 72% │ │ Avg: 142  │ │ Lows: 2   │     │
│  │  ↑ 5%     │ │ mg/dL     │ │ events    │     │
│  ╰────────────╯ ╰────────────╯ ╰────────────╯     │
└─────────────────────────────────────────────────────┘
```

**Key Features:**
- AI pattern detection
- Pattern visualization with timeline
- Actionable recommendations
- Priority-sorted pattern alerts
- Weekly summary stats
- Trend comparison (vs last week)

---

## Card Placement in Tabs

### Recommended Tab Structure
```
| All | Glucose | Food | Meds | Wellness |
```

### All Tab (Home - Default)
1. GlucoseAuroraHeroCard (existing)
2. TodaysGlucoseSummaryCard (existing)
3. **Glucose Patterns Card** (NEW #10)
4. MedicationHomeCard (existing)
5. **Insulin Tracker Card** (NEW #1)
6. NutritionStyle3Card (existing)
7. **Carb Counting Card** (NEW #5)

### Glucose Tab
1. GlucoseAuroraHeroCard
2. TodaysGlucoseSummaryCard
3. **Glucose Patterns Card** (NEW #10)
4. **Activity Impact Card** (NEW #2)
5. **Sleep & Glucose Card** (NEW #3)

### Food Tab
1. NutritionStyle3Card (existing)
2. **Carb Counting Card** (NEW #5)
3. **Hydration Tracker Card** (NEW #4)
4. **Fasting Tracker Card** (NEW #9)
5. MealScheduleCard (existing)

### Meds Tab
1. MedicationHomeCard (existing)
2. **Insulin Tracker Card** (NEW #1)
3. KetoneMonitoringCard (existing)
4. SymptomCorrelationCard (existing)

### Wellness Tab (NEW - replaces Vitals)
1. **Weight Tracker Card** (NEW #7)
2. **Blood Pressure Card** (NEW #6)
3. **Stress & HRV Card** (NEW #8)
4. **Activity Impact Card** (NEW #2)
5. **Sleep & Glucose Card** (NEW #3)
6. FootHealthCheckCard (existing)

---

## Implementation Priority

### Phase 1: Core Diabetes (Week 1)
1. **Insulin Tracker Card** - Critical for insulin users
2. **Carb Counting Card** - Fundamental diabetes skill
3. **Glucose Patterns Card** - Immediate insights

### Phase 2: Lifestyle Factors (Week 2)
4. **Activity Impact Card** - Exercise correlation
5. **Sleep & Glucose Card** - Night patterns
6. **Hydration Tracker Card** - Simple but valuable

### Phase 3: Health Metrics (Week 3)
7. **Blood Pressure Card** - Cardiovascular health
8. **Weight Tracker Card** - Metabolic health
9. **Stress & HRV Card** - Mind-body connection

### Phase 4: Advanced (Week 4)
10. **Fasting Tracker Card** - Lifestyle tool

---

## Data Models Required

```swift
// NEW_CARDS_MODELS.swift

// 1. Insulin Tracking
@Model class InsulinDose { ... }

// 2. Activity Tracking (uses HealthKit + glucose overlay)
@Model class ActivitySession {
    var id: UUID
    var startTime: Date
    var endTime: Date
    var activityType: ActivityType
    var steps: Int
    var caloriesBurned: Int
    var averageHeartRate: Int?
    var glucoseStart: Int?
    var glucoseEnd: Int?
    var glucoseChange: Int?
}

// 3. Sleep Tracking (HealthKit integration)
struct SleepSession {
    var bedtime: Date
    var wakeTime: Date
    var duration: TimeInterval
    var deepSleepMinutes: Int
    var remSleepMinutes: Int
    var overnightGlucoseData: [GlucoseReading]
    var dawnRise: Int?
}

// 4. Hydration
@Model class HydrationLog {
    var id: UUID
    var timestamp: Date
    var amount: Int // in ml
    var beverageType: BeverageType
}

// 5. Carb Budget
@Model class DailyCarbBudget { ... } // Already exists

// 6. Blood Pressure
@Model class BloodPressureReading {
    var id: UUID
    var timestamp: Date
    var systolic: Int
    var diastolic: Int
    var heartRate: Int?
    var notes: String
}

// 7. Weight
@Model class WeightLog {
    var id: UUID
    var timestamp: Date
    var weight: Double // kg
    var bodyFat: Double? // percentage
    var notes: String
}

// 8. Stress/Mood
@Model class MoodLog {
    var id: UUID
    var timestamp: Date
    var stressLevel: Int // 1-5
    var mood: MoodType
    var hrvValue: Int?
    var notes: String
}

// 9. Fasting
@Model class FastingSession {
    var id: UUID
    var startTime: Date
    var endTime: Date?
    var targetDuration: TimeInterval
    var completed: Bool
}

// 10. Glucose Patterns (computed, not stored)
struct GlucosePattern {
    var patternType: PatternType
    var severity: PatternSeverity
    var occurrences: Int
    var averageImpact: Int
    var timeOfDay: TimeOfDay?
    var recommendation: String
}
```

---

## Success Metrics

- [ ] All 10 cards implemented with premium animations
- [ ] Health Metrics section removed from Home
- [ ] New Wellness tab created
- [ ] HealthKit integration for Activity, Sleep, Weight, BP
- [ ] Insulin IOB calculation working
- [ ] Pattern detection algorithm implemented
- [ ] Dark mode fully supported
- [ ] 60fps smooth animations
- [ ] Accessibility labels complete

---

*These 10 cards represent the essential diabetes management and wellness features that provide real value to users.*
