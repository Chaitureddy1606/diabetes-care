# New Premium Home Screen Cards Plan

## Current State Analysis

### Existing Cards on Home Screen (All Tab)
1. **GlucoseAuroraHeroCard** - Primary glucose display with aurora effect ✅
2. **TodaysGlucoseSummaryCard** - TIR gauge + high/low/avg stats ✅
3. **MedicationHomeCard** - Adherence ring + next due + timeline ✅
4. **NutritionStyle3Card** - Macro ring + progress bars ✅
5. **KetoneMonitoringCard** - Safety zone gauge ✅
6. **SymptomCorrelationCard** - Pattern analysis ✅
7. **FootHealthCheckCard** - Wellness streak ✅
8. **Health Metrics Section** - Weight, BP, HR, Sleep, Hydration, Steps ✅

### Current Tab Structure
- **All** - Everything
- **Glucose** - Aurora + Summary
- **Nutrition** - Nutrition card only
- **Meds** - Medication + Ketone + Symptoms
- **Vitals** - Ketone + Symptoms + Foot + Health Metrics

---

## Issues & Improvements Needed

### 1. UX/UI Issues
| Issue | Current State | Improvement |
|-------|--------------|-------------|
| Tab content sparse | Nutrition tab has only 1 card | Add related cards to each tab |
| No personalization | Generic greeting | Add personalized health score |
| Missing quick actions | Must navigate to log | Add floating action bar |
| No daily summary | Scattered metrics | Add "Your Day" summary card |
| No motivation | Static display | Add achievements/gamification |
| Long scroll | 8+ cards in All tab | Add collapsible sections |

### 2. Missing Diabetes-Specific Features
- **Insulin Dosing** - No insulin tracking/suggestions
- **Activity Impact** - Exercise effect on glucose
- **Sleep Quality** - Sleep and glucose correlation
- **Stress Levels** - Cortisol proxy via HRV
- **Hydration** - Dehydration warning
- **Doctor Visit** - Upcoming appointments
- **Lab Results** - Recent A1C, lipids, kidney function

---

## New Premium Cards Specifications

### 1. Daily Diabetes Score Card - "Your Day"
**Purpose:** Single glanceable score combining all diabetes metrics

**Visual Concept:**
```
┌─────────────────────────────────────────────────────┐
│  ☀️ Good Morning, Chaitanya                    →    │
│                                                     │
│         ╭─────────────────────╮                     │
│        │    ╱‾‾‾‾‾‾‾‾‾╲      │                     │
│       │   │           │     │  ← Animated arc      │
│       │   │    87     │     │    with gradient     │
│       │   │   great   │     │                      │
│        │    ╲_________╱      │                     │
│         ╰─────────────────────╯                     │
│                                                     │
│  ┌──────┬──────┬──────┬──────┬──────┐             │
│  │ 🩸  │ 💊  │ 🍽️  │ 🏃  │ 😴  │             │
│  │ 92% │ 100%│ 85% │ 70% │ 88% │             │
│  │ TIR │ Meds│ Diet│ Move│Sleep│             │
│  └──────┴──────┴──────┴──────┴──────┘             │
│                                                     │
│  💡 "Your glucose was stable today. Keep it up!"   │
└─────────────────────────────────────────────────────┘
```

**Technical Implementation:**
- Semi-circular score dial (0-100) using Canvas
- 5 mini-metric pills at bottom
- AI-generated daily insight text
- Gradient changes based on score (green 80+, yellow 60-79, orange 40-59, red <40)
- Breathing animation on score number
- Personalized greeting based on time of day

**Score Calculation:**
```swift
dailyScore = (tirWeight * tirScore) +
             (medsWeight * medsAdherence) +
             (nutritionWeight * carbCompliance) +
             (activityWeight * moveScore) +
             (sleepWeight * sleepScore)
// Weights: TIR 30%, Meds 25%, Nutrition 20%, Activity 15%, Sleep 10%
```

---

### 2. Insulin Tracker Card - "Dose Guard"
**Purpose:** Track insulin doses, active insulin, and dosing patterns

**Visual Concept:**
```
┌─────────────────────────────────────────────────────┐
│  💉 Insulin Tracker                            →    │
│                                                     │
│  Active Insulin (IOB)                               │
│  ╭─────────────────────────────────────────╮       │
│  │                                         │       │
│  │    ████████████████░░░░░░  2.4 units   │       │
│  │    ▼ Peaks in 45 min                    │       │
│  │                                         │       │
│  ╰─────────────────────────────────────────╯       │
│                                                     │
│  Today's Doses                                      │
│  ╭───────────────────────────────────────╮         │
│  │ 8:00 AM   Rapid   ✓  4u  │ Breakfast │         │
│  │ 12:30 PM  Rapid   ✓  6u  │ Lunch     │         │
│  │ 6:00 PM   Rapid   ○  --  │ Dinner    │         │
│  │ 10:00 PM  Basal   ○  --  │ Bedtime   │         │
│  ╰───────────────────────────────────────╯         │
│                                                     │
│  Total: 10u / 24u daily target                      │
│                                                     │
│  ┌─────────────────────────────────────────┐       │
│  │       ⊕ Log Insulin Dose               │       │
│  └─────────────────────────────────────────┘       │
└─────────────────────────────────────────────────────┘
```

**Technical Implementation:**
- IOB decay curve visualization using Canvas
- Timeline of doses with meal context
- Peak insulin prediction indicator
- Daily total vs target progress
- Quick log button with dose calculator
- Animated IOB bar that decreases over time

**Data Model:**
```swift
@Model class InsulinDose {
    var timestamp: Date
    var units: Double
    var insulinType: InsulinType // rapid, shortActing, intermediate, longActing
    var mealContext: MealContext? // breakfast, lunch, dinner, snack, correction
    var notes: String
}
```

---

### 3. Activity Impact Card - "Move & Glucose"
**Purpose:** Show how exercise affects glucose levels

**Visual Concept:**
```
┌─────────────────────────────────────────────────────┐
│  🏃 Activity Impact                            →    │
│                                                     │
│  ╭─────────────────────────────────────────╮       │
│  │     Glucose During Activity             │       │
│  │                                         │       │
│  │  200─┐      ╭─────╮                     │       │
│  │      │     ╱       ╲                    │       │
│  │  150─┤────╱─────────╲────────          │       │
│  │      │   ╱           ╲    ╲            │       │
│  │  100─┤  ╱    🏃       ╲────────        │       │
│  │      │ ╱   30 min      ╲               │       │
│  │   70─┴─────────────────────────         │       │
│  │      9AM    10AM    11AM   12PM         │       │
│  ╰─────────────────────────────────────────╯       │
│                                                     │
│  ╭──────────────────╮ ╭──────────────────╮         │
│  │  ↓ 45 mg/dL     │ │  30 min walk     │         │
│  │  Post-exercise  │ │  3,200 steps     │         │
│  ╰──────────────────╯ ╰──────────────────╯         │
│                                                     │
│  💡 Walking after meals lowered glucose by 28%     │
└─────────────────────────────────────────────────────┘
```

**Technical Implementation:**
- Overlay glucose chart with activity periods
- Activity icon markers on timeline
- Pre/Post glucose comparison stats
- AI insight about exercise patterns
- Integration with HealthKit workouts
- Animated glucose drop visualization

---

### 4. Sleep & Glucose Card - "Rest Impact"
**Purpose:** Correlate sleep quality with glucose patterns

**Visual Concept:**
```
┌─────────────────────────────────────────────────────┐
│  😴 Sleep & Glucose                            →    │
│                                                     │
│  Last Night                                         │
│  ╭─────────────────────────────────────────╮       │
│  │  ●━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━●   │       │
│  │  11PM                            6:30AM │       │
│  │                                         │       │
│  │  7h 30m  │  Deep: 1h 45m  │  REM: 2h   │       │
│  ╰─────────────────────────────────────────╯       │
│                                                     │
│  Overnight Glucose                                  │
│  ╭─────────────────────────────────────────╮       │
│  │    120─╮     ╭─╮                        │       │
│  │        ╰─────╯  ╰──────────────         │       │
│  │    100─                                 │       │
│  │     80─                                 │       │
│  │        12AM   2AM   4AM   6AM           │       │
│  ╰─────────────────────────────────────────╯       │
│                                                     │
│  ╭─────────────────────────────────────────╮       │
│  │  ✓ Stable overnight  │  Dawn: +12 mg/dL│       │
│  ╰─────────────────────────────────────────╯       │
│                                                     │
│  💡 Poor sleep correlates with +15% morning highs  │
└─────────────────────────────────────────────────────┘
```

**Technical Implementation:**
- Sleep stage timeline visualization
- Overnight glucose mini-chart
- Dawn phenomenon detection
- Sleep quality score correlation
- HealthKit sleep data integration
- Animated sleep/glucose overlay

---

### 5. Hydration Alert Card - "Water Balance"
**Purpose:** Track hydration and warn about dehydration risks

**Visual Concept:**
```
┌─────────────────────────────────────────────────────┐
│  💧 Hydration                                  →    │
│                                                     │
│           ╭───────────────╮                         │
│          │    ░░░░░░░░   │  ← Water glass fill    │
│          │    ░░░░░░░░   │                         │
│          │    ████████   │    1.2L / 2.5L         │
│          │    ████████   │    48%                  │
│          │    ████████   │                         │
│           ╰───────────────╯                         │
│                                                     │
│  ⚠️ High glucose increases dehydration risk        │
│                                                     │
│  Hourly intake:                                     │
│  ○ ○ ● ● ○ ● ○ ○ ○ ○ ○ ○                          │
│  6  7  8  9 10 11 12 1  2  3  4  5 PM              │
│                                                     │
│  ┌───────────┐  ┌───────────┐                      │
│  │  +250ml  │  │  Custom   │                      │
│  └───────────┘  └───────────┘                      │
└─────────────────────────────────────────────────────┘
```

**Technical Implementation:**
- Animated water glass fill using Canvas
- Hourly intake dots
- Smart alerts based on glucose + weather + activity
- Quick log buttons (+250ml, custom)
- Progress ring alternative view
- Integration with water reminder notifications

---

### 6. Doctor Connect Card - "Care Team"
**Purpose:** Show upcoming appointments, share data with doctor

**Visual Concept:**
```
┌─────────────────────────────────────────────────────┐
│  👨‍⚕️ Care Team                                  →    │
│                                                     │
│  Next Appointment                                   │
│  ╭─────────────────────────────────────────╮       │
│  │                                         │       │
│  │  Dr. Sarah Johnson                      │       │
│  │  Endocrinologist                        │       │
│  │                                         │       │
│  │  📅 Jan 15, 2025 at 10:30 AM           │       │
│  │  📍 City Medical Center                 │       │
│  │                                         │       │
│  │  ⏱️ in 16 days                          │       │
│  │                                         │       │
│  ╰─────────────────────────────────────────╯       │
│                                                     │
│  Report Ready to Share:                            │
│  ╭─────────────────────────────────────────╮       │
│  │  ● 30-day glucose summary               │       │
│  │  ● Medication adherence: 94%            │       │
│  │  ● Key patterns detected                │       │
│  ╰─────────────────────────────────────────╯       │
│                                                     │
│  ┌─────────────────────────────────────────┐       │
│  │       📤 Generate Report for Dr.       │       │
│  └─────────────────────────────────────────┘       │
└─────────────────────────────────────────────────────┘
```

**Technical Implementation:**
- Calendar integration for appointments
- Auto-generated health report PDF
- Share via email/AirDrop/Health Records
- Countdown to appointment
- Pre-visit checklist
- Doctor profile with contact info

---

### 7. Lab Results Card - "Health Labs"
**Purpose:** Display recent lab results with trends

**Visual Concept:**
```
┌─────────────────────────────────────────────────────┐
│  🔬 Recent Labs                                →    │
│                                                     │
│  Last Updated: Dec 15, 2024                        │
│                                                     │
│  ╭─────────────────────────────────────────╮       │
│  │                                         │       │
│  │  HbA1c        6.8%   ↓ 0.3  ✓ In Range │       │
│  │  ━━━━━━━━━━●━━━━━━━━━                   │       │
│  │           5%   7%   9%                  │       │
│  │                                         │       │
│  │  eGFR         92    ↔ 0    ✓ Normal    │       │
│  │  ━━━━━━━━━━━━━━━━●━━                    │       │
│  │               60    90    120           │       │
│  │                                         │       │
│  │  Cholesterol  185   ↓ 12  ✓ Good       │       │
│  │  ━━━━━━━━━━━━●━━━━━━━━                  │       │
│  │            <200  <240                   │       │
│  │                                         │       │
│  ╰─────────────────────────────────────────╯       │
│                                                     │
│  💡 Your kidney function is healthy!               │
└─────────────────────────────────────────────────────┘
```

**Technical Implementation:**
- Range indicator bars with marker
- Trend arrows (up/down/stable)
- Color-coded status (green/yellow/red)
- Expandable for detailed view
- Manual entry or Health Records sync
- Historical comparison sparklines

---

### 8. Quick Actions Card - "Fast Log"
**Purpose:** One-tap logging for common actions

**Visual Concept:**
```
┌─────────────────────────────────────────────────────┐
│  ⚡ Quick Log                                       │
│                                                     │
│  ╭────────╮ ╭────────╮ ╭────────╮ ╭────────╮      │
│  │   🩸   │ │   💊   │ │   🍽️   │ │   💧   │      │
│  │Glucose │ │  Meds  │ │  Meal  │ │ Water  │      │
│  ╰────────╯ ╰────────╯ ╰────────╯ ╰────────╯      │
│                                                     │
│  ╭────────╮ ╭────────╮ ╭────────╮ ╭────────╮      │
│  │   💉   │ │   🏃   │ │   😴   │ │   📝   │      │
│  │Insulin │ │Activity│ │ Sleep  │ │ Notes  │      │
│  ╰────────╯ ╰────────╯ ╰────────╯ ╰────────╯      │
└─────────────────────────────────────────────────────┘
```

**Technical Implementation:**
- 4x2 grid of action buttons
- Haptic feedback on tap
- Sheet presentations for each action
- Recent/frequent actions prioritized
- Customizable button order
- Glow effect on buttons

---

### 9. Achievements Card - "Streaks & Goals"
**Purpose:** Gamification to motivate healthy behaviors

**Visual Concept:**
```
┌─────────────────────────────────────────────────────┐
│  🏆 Your Achievements                          →    │
│                                                     │
│  Current Streaks                                    │
│  ╭─────────────────────────────────────────╮       │
│  │                                         │       │
│  │  🔥 14 days  │  💊 21 days │  👣 7 days │       │
│  │  In-range   │  Meds taken │  Foot check│       │
│  │                                         │       │
│  ╰─────────────────────────────────────────╯       │
│                                                     │
│  Recent Badges                                      │
│  ╭─────────────────────────────────────────╮       │
│  │  🥇        🎯        🌟        🏃       │       │
│  │  Week      Perfect   Rising   10k      │       │
│  │  Warrior   TIR       Star     Steps    │       │
│  ╰─────────────────────────────────────────╯       │
│                                                     │
│  Weekly Goal: 85% TIR                              │
│  ████████████████████░░░░░  78% → 7% to go        │
│                                                     │
│  🎉 New badge unlocked! "Consistent Logger"        │
└─────────────────────────────────────────────────────┘
```

**Technical Implementation:**
- Animated streak counters with fire effect
- Badge collection with unlock animations
- Weekly goal progress bar
- Confetti celebration on achievements
- Social sharing capability
- Push notifications for milestones

---

### 10. Smart Alerts Card - "Attention Needed"
**Purpose:** Proactive health alerts and reminders

**Visual Concept:**
```
┌─────────────────────────────────────────────────────┐
│  ⚠️ Attention Needed                           →    │
│                                                     │
│  ╭─────────────────────────────────────────╮       │
│  │  🔴 High Alert                          │       │
│  │                                         │       │
│  │  Glucose elevated for 2+ hours          │       │
│  │  Consider checking ketones              │       │
│  │                                         │       │
│  │  ┌─────────┐  ┌─────────────────┐      │       │
│  │  │ Dismiss │  │ Check Ketones  │      │       │
│  │  └─────────┘  └─────────────────┘      │       │
│  ╰─────────────────────────────────────────╯       │
│                                                     │
│  ╭─────────────────────────────────────────╮       │
│  │  🟡 Reminder                            │       │
│  │                                         │       │
│  │  Metformin due in 30 minutes            │       │
│  │                                         │       │
│  │  ┌─────────────────────────────┐       │       │
│  │  │     ✓ Mark as Taken        │       │       │
│  │  └─────────────────────────────┘       │       │
│  ╰─────────────────────────────────────────╯       │
└─────────────────────────────────────────────────────┘
```

**Technical Implementation:**
- Priority-sorted alert stack
- Color-coded severity (red/yellow/blue)
- Actionable buttons within card
- Dismiss with swipe
- Smart alert logic engine
- Do Not Disturb respect

---

## Implementation Priority

### Phase 1: Core Value (Week 1)
1. **Daily Diabetes Score Card** - Immediate value, personalization
2. **Quick Actions Card** - Reduces friction
3. **Smart Alerts Card** - Safety critical

### Phase 2: Depth Features (Week 2)
4. **Insulin Tracker Card** - Essential for insulin users
5. **Hydration Alert Card** - Simple but valuable
6. **Achievements Card** - Engagement boost

### Phase 3: Advanced (Week 3)
7. **Activity Impact Card** - HealthKit integration
8. **Sleep & Glucose Card** - Sleep data correlation
9. **Lab Results Card** - Manual entry first

### Phase 4: Care Coordination (Week 4)
10. **Doctor Connect Card** - Appointment/report features

---

## Tab Reorganization Proposal

### New Tab Structure
```
| All | Score | Glucose | Food | Meds | Health |
```

**Score Tab (NEW):**
- Daily Diabetes Score Card (hero)
- Achievements Card
- Smart Alerts Card

**Glucose Tab:**
- GlucoseAuroraHeroCard
- TodaysGlucoseSummaryCard
- Activity Impact Card
- Sleep & Glucose Card

**Food Tab (renamed from Nutrition):**
- NutritionStyle3Card
- MealScheduleCard
- Hydration Alert Card

**Meds Tab:**
- MedicationHomeCard
- Insulin Tracker Card
- Ketone Monitoring Card

**Health Tab (renamed from Vitals):**
- Lab Results Card
- Doctor Connect Card
- Symptom Correlation Card
- Foot Health Check Card
- Health Metrics Section

---

## File Structure

```
Views/Components/
├── HomeScreenCards.swift         ← Existing (Medication, Foot, Symptom, Ketone, Meal)
├── HomeScreenCardsModels.swift   ← Existing models
├── PremiumCardComponents.swift   ← Shared components
│
├── NewHomeCards/                 ← NEW FOLDER
│   ├── DailyScoreCard.swift
│   ├── InsulinTrackerCard.swift
│   ├── ActivityImpactCard.swift
│   ├── SleepGlucoseCard.swift
│   ├── HydrationCard.swift
│   ├── DoctorConnectCard.swift
│   ├── LabResultsCard.swift
│   ├── QuickActionsCard.swift
│   ├── AchievementsCard.swift
│   ├── SmartAlertsCard.swift
│   └── NewCardsModels.swift
```

---

## Success Metrics

- [ ] All 10 new cards implemented with premium animations
- [ ] Canvas API used for custom visualizations
- [ ] Dark mode fully supported
- [ ] HealthKit integration where applicable
- [ ] Smooth 60fps animations
- [ ] Accessibility labels on all elements
- [ ] Tab reorganization complete
- [ ] User engagement metrics added

---

*This plan provides a roadmap for transforming the diabetes care app into a comprehensive, premium health management platform.*
