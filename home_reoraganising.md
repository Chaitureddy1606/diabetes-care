# Premium Home Screen Cards Redesign Plan

 

## Problem Analysis

 

The current 5 cards (Medication, Meal Schedule, Ketone, Symptom, Foot Check) are visually dull and outdated compared to the premium Aurora and TodaysGlucoseSummary cards. They use:

- Basic static backgrounds

- Simple progress rings without animation

- Plain buttons with no visual interest

- No particle effects, glows, or breathing animations

- Generic design that doesn't match the Bevel aesthetic

 

## Design Reference: What Makes Premium Cards Engaging

 

From analyzing `GlucoseAuroraHeroCard.swift`:

 

### Key Visual Elements:

1. **Canvas API** - Custom tick marks, gauges, paths

2. **Particle Systems** - Floating dots that move based on status

3. **RadialGradient Glows** - Soft ambient glow behind elements

4. **Breathing Animations** - Subtle scale/opacity pulsing (2.5-3s duration)

5. **Glassmorphism** - Semi-transparent backgrounds with blur

6. **Status-Driven Colors** - Colors change dynamically based on state

7. **Concentric Elements** - Rings of dots/ticks for visual depth

 

### Animation Patterns:

- `.easeInOut(duration: 2.5).repeatForever(autoreverses: true)` for breathing

- Timer-based particle movement (0.05s intervals)

- `.spring(response: 0.5)` for interactive elements

- Number counting animations with `.contentTransition(.numericText())`

 

---

 

## Card Redesign Specifications

 

### 1. MedicationHomeCard - "Adherence Aurora"

 

**Visual Concept:** Circular gauge with orbiting medication pills, aurora glow based on adherence level

 

**Components:**

```

┌─────────────────────────────────────────────────────┐

│  ✨ Medications                              →      │

│                                                     │

│         ╭─────────────────────╮                     │

│        │    ◉ ◉ ◉ ◉ ◉ ◉     │  ← Orbiting pills   │

│       │   ╭───────────╮      │                     │

│       │  │   100%     │      │  ← Animated gauge   │

│       │  │  2 of 2    │      │     with glow       │

│       │   ╰───────────╯      │                     │

│        │    ◉ ◉ ◉ ◉ ◉ ◉     │                     │

│         ╰─────────────────────╯                     │

│                                                     │

│  ⚡ Next: Metformin 500mg          in 2h 15m       │

│                                                     │

│  ┌─────┐ ┌─────┐ ┌─────┐ ┌─────┐                  │

│  │ ✓  │ │ ●  │ │ ○  │ │ ○  │  ← Status pills    │

│  │8 AM │ │12PM│ │6 PM│ │9 PM│                     │

│  └─────┘ └─────┘ └─────┘ └─────┘                  │

│                                                     │

│  🔥 7 day streak              2/4 taken today      │

└─────────────────────────────────────────────────────┘

```

 

**Technical Implementation:**

- `Canvas` API for tick marks around gauge (60 ticks)

- `RadialGradient` glow behind gauge (green/orange/red based on adherence)

- Orbiting pill particles using `Timer` animation

- Breathing animation on center percentage

- Glass card background with border gradient

 

**Status Colors:**

- 100%: Green glow + particles

- 75-99%: Teal glow

- 50-74%: Orange glow

- <50%: Red glow with faster breathing

 

---

 

### 2. MealScheduleCard - "Nutrition Timeline"

 

**Visual Concept:** Horizontal timeline with meal nodes, connected by gradient progress line

 

**Components:**

```

┌─────────────────────────────────────────────────────┐

│  🍽️ Today's Meals                            →      │

│                                                     │

│     ╭──────────────────────────────────────╮       │

│     │  45g / 60g carbs                     │       │

│     │  ████████████████░░░░░░  75%         │       │

│     ╰──────────────────────────────────────╯       │

│                                                     │

│  ●════════●════════◐════════○════════○            │

│  ↑        ↑        ↑        ↑        ↑            │

│  8AM     12PM     NOW      6PM      9PM           │

│  ✓420    ✓380     ⏳       🍽️       🌙            │

│  kcal    kcal            Dinner   Snack          │

│                                                     │

│  ┌─────────────────────────────────────────┐       │

│  │ 🍳 Breakfast  ✓  │  420 kcal  │  15g C │       │

│  │ 🥗 Lunch      ✓  │  380 kcal  │  22g C │       │

│  │ 🍖 Dinner     ○  │  ---       │  20g   │       │

│  └─────────────────────────────────────────┘       │

│                                                     │

│  Total: 800 / 1,800 kcal         37g / 60g carbs  │

└─────────────────────────────────────────────────────┘

```

 

**Technical Implementation:**

- `Canvas` for timeline with gradient stroke

- Pulsing "NOW" indicator with glow

- Animated progress bar for carbs

- Meal nodes with status-based colors

- Slide-up animation for meal rows

 

**Timeline Node States:**

- Completed: Solid green circle with checkmark

- Current: Pulsing orange circle with glow

- Upcoming: Hollow gray circle

- Overdue: Red pulsing circle

 

---

 

### 3. KetoneMonitoringCard - "Safety Zone Gauge"

 

**Visual Concept:** Semi-circular gauge with gradient zones, needle indicator, danger pulse

 

**Components:**

```

┌─────────────────────────────────────────────────────┐

│  🧪 Ketone Level                             →      │

│                                                     │

│              ╭─────────────────╮                    │

│           ╱     DANGER  3.0+    ╲                  │

│         ╱      HIGH   1.6-3.0     ╲                │

│        │     CAUTION  0.6-1.5      │               │

│        │    ╲ NORMAL  <0.6  ╱      │               │

│         ╲      ╲    ╱    ╱        ╱                │

│           ╲      ╲│╱    ╱       ╱                  │

│             ╲    ▲    ╱       ╱   ← Animated      │

│               ╲     ╱       ╱       needle        │

│                 ╲ ╱       ╱                        │

│                   ────────                          │

│                                                     │

│         ╭─────────────────────────╮                │

│         │    0.4 mmol/L           │                │

│         │    ✓ Normal Zone        │                │

│         ╰─────────────────────────╯                │

│                                                     │

│  💡 Check when glucose >250 or feeling ill         │

│                                                     │

│  ┌─────────────────────────────────────────┐       │

│  │       ⊕ Log Ketone Reading              │       │

│  └─────────────────────────────────────────┘       │

└─────────────────────────────────────────────────────┘

```

 

**Technical Implementation:**

- `Canvas` for semi-circular gauge with 4 gradient zones

- Animated needle with spring physics

- Glow effect behind current zone

- Pulsing danger animation when in high/danger zones

- Zone labels with tick marks

 

**Zone Colors:**

- Normal (<0.6): Green gradient

- Caution (0.6-1.5): Yellow/Orange gradient

- High (1.6-3.0): Orange/Red gradient

- Danger (>3.0): Red pulsing with alert animation

 

---

 

### 4. SymptomCorrelationCard - "Pattern Pulse"

 

**Visual Concept:** Horizontal bar visualization with correlation dots, insight bubbles

 

**Components:**

```

┌─────────────────────────────────────────────────────┐

│  📊 Symptom Patterns                         →      │

│                                                     │

│  This week's symptoms vs glucose:                   │

│                                                     │

│  ╭─────────────────────────────────────────╮       │

│  │                                         │       │

│  │  Fatigue      ●●●●○  ████████░░  High↑ │       │

│  │               4x     correlation        │       │

│  │                                         │       │

│  │  Headache     ●●○○○  ████░░░░░░  Low↓  │       │

│  │               2x     correlation        │       │

│  │                                         │       │

│  │  Thirst       ●●●○○  ██████░░░░  High↑ │       │

│  │               3x     correlation        │       │

│  │                                         │       │

│  ╰─────────────────────────────────────────╯       │

│                                                     │

│  ╭─────────────────────────────────────────╮       │

│  │  💡 Fatigue appeared 4x when glucose    │       │

│  │     was above 180 mg/dL                 │       │

│  ╰─────────────────────────────────────────╯       │

│                                                     │

│  ┌─────────────────────────────────────────┐       │

│  │       ⊕ Log Symptom Now                 │       │

│  └─────────────────────────────────────────┘       │

└─────────────────────────────────────────────────────┘

```

 

**Technical Implementation:**

- Animated horizontal bars with gradient fill

- Pulsing dot indicators (1-5 scale)

- Correlation strength shown as bar width

- Insight card with glow animation

- Color-coded correlation direction (High↑ orange, Low↓ blue)

 

**Bar Animation:**

- Staggered entrance (0.1s delay per bar)

- Width animates from 0 to value

- Dots fill sequentially

 

---

 

### 5. FootHealthCheckCard - "Wellness Streak"

 

**Visual Concept:** Streak fire animation, foot diagram with check zones, daily progress ring

 

**Components:**

```

┌─────────────────────────────────────────────────────┐

│  👣 Daily Foot Check                         →      │

│                                                     │

│  ╭─────────────────────────────────────────╮       │

│  │                                         │       │

│  │      🔥 7 Day Streak!                   │       │

│  │         ╭───────╮                       │       │

│  │        │  ✓✓✓  │  ← Animated flames    │       │

│  │        │  ✓✓✓  │                        │       │

│  │        │   ✓   │                        │       │

│  │         ╰───────╯                       │       │

│  │      M  T  W  T  F  S  S               │       │

│  │                                         │       │

│  ╰─────────────────────────────────────────╯       │

│                                                     │

│  ╭──────────────────╮  ╭──────────────────╮        │

│  │                  │  │                  │        │

│  │  ✓ All Good     │  │  ⚠️ Found Issue  │        │

│  │                  │  │                  │        │

│  ╰──────────────────╯  ╰──────────────────╯        │

│                                                     │

│  Last check: Today at 8:15 AM                      │

└─────────────────────────────────────────────────────┘

```

 

**Technical Implementation:**

- Animated flame particles for streak

- Week calendar with checkmark animations

- Progress ring showing weekly completion

- Glowing action buttons

- Confetti animation on streak milestones (7, 14, 30 days)

 

**Streak Visuals:**

- 1-6 days: Small flame, green tint

- 7-13 days: Medium flame, orange glow

- 14-29 days: Large flame, bright orange

- 30+ days: Fire animation with particles

 

---

 

## Shared Premium Components

 

### 1. PremiumCardBackground

```swift

struct PremiumCardBackground: View {

    let accentColor: Color

    @Environment(\.colorScheme) var colorScheme

 

    var body: some View {

        RoundedRectangle(cornerRadius: 24)

            .fill(/* glassmorphism */)

            .overlay(/* gradient border */)

            .shadow(/* soft shadow */)

    }

}

```

 

### 2. GlowingButton

```swift

struct GlowingButton: View {

    let title: String

    let icon: String

    let color: Color

    let action: () -> Void

    @State private var isGlowing = false

    // Pulsing glow animation

}

```

 

### 3. AnimatedProgressRing

```swift

struct AnimatedProgressRing: View {

    let progress: Double

    let color: Color

    let lineWidth: CGFloat

    // Canvas-based with tick marks and glow

}

```

 

### 4. ParticleEmitter

```swift

struct ParticleEmitter: View {

    let color: Color

    let particleCount: Int

    let spread: CGFloat

    // Timer-based particle animation

}

```

 

---

 

## Implementation Order

 

1. **Phase 1: Shared Components** (Create reusable premium components)

   - PremiumCardBackground

   - AnimatedProgressRing with Canvas

   - GlowingButton

   - ParticleEmitter

 

2. **Phase 2: MedicationHomeCard** (Most complex, highest visibility)

   - Adherence gauge with orbiting pills

   - Status-driven glow

   - Medication timeline

 

3. **Phase 3: KetoneMonitoringCard** (Safety-critical, needs attention)

   - Zone gauge with needle

   - Danger animations

   - Action guidance

 

4. **Phase 4: MealScheduleCard** (Daily use)

   - Timeline visualization

   - Progress tracking

   - Meal nodes

 

5. **Phase 5: SymptomCorrelationCard** (Data visualization)

   - Animated bars

   - Correlation indicators

   - Insight bubbles

 

6. **Phase 6: FootHealthCheckCard** (Engagement focused)

   - Streak animation

   - Calendar view

   - Action buttons

 

---

 

## File Structure

 

```

Views/Components/

├── HomeScreenCards.swift          ← Main card implementations

├── HomeScreenCardsModels.swift    ← SwiftData models (existing)

├── PremiumCardComponents.swift    ← NEW: Shared premium components

│   ├── PremiumCardBackground

│   ├── AnimatedProgressRing

│   ├── GlowingButton

│   ├── ParticleEmitter

│   ├── BreathingModifier

│   └── GlowModifier

```

 

---

 

## Success Criteria

 

- [ ] All 5 cards use Canvas API for custom graphics

- [ ] Breathing animations on key elements

- [ ] Status-driven color changes

- [ ] Particle effects where appropriate

- [ ] Glassmorphism backgrounds

- [ ] Smooth 60fps animations

- [ ] Dark mode support

- [ ] Matches Aurora card quality level

 



