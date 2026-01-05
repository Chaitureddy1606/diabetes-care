# Ultrahuman-Inspired UI/UX Implementation Guide

## Quick Start

This guide shows you how to integrate the Ultrahuman-inspired components into your diabetes care app.

---

## 📋 Components Available

### 1. **CircularMetricView** - Circular progress visualization
- Perfect for: Wellness scores, HRV, completion percentages
- Usage: Displays metrics in a circular format with animated progress

### 2. **GlucoseRangeIndicatorView** - Range indicator with value bubble
- Perfect for: Glucose levels, blood pressure, any metric with optimal ranges
- Usage: Shows current value positioned on a color-coded range bar

### 3. **ActivityTimeChartView** - Time-based bar chart
- Perfect for: Activity tracking, glucose readings over time, hourly data
- Usage: Horizontal bar chart with time labels on x-axis

### 4. **ExpandableCategoryCard** - Collapsible category sections
- Perfect for: Biomarker categories, health metric groups
- Usage: Header with count indicator, expandable content section

### 5. **MetricValueDisplay** - Large metric value with status
- Perfect for: Primary metrics, key indicators
- Usage: Bold number with unit and status indicator dot

### 6. **FeaturePromoCard** - Promotional/feature highlight card
- Perfect for: Feature announcements, upgrade prompts
- Usage: Gradient background card with title, description, and CTA button

### 7. **RangeSegmentedControl** - Filter control
- Perfect for: Filtering data (in range/out of range, all/pending/completed)
- Usage: Segmented control with animated underline indicator

---

## 🎯 Integration Examples

### Example 1: Glucose Detail View Enhancement

Replace your current glucose display with the range indicator:

```swift
import SwiftUI

struct EnhancedGlucoseDetailView: View {
    @State private var currentGlucose: Double = 95.0
    private let optimalRange: ClosedRange<Double> = 80...120
    private let minValue: Double = 70
    private let maxValue: Double = 140
    
    var body: some View {
        ScrollView {
            VStack(spacing: 32) {
                // Circular metric
                CircularMetricView(
                    value: currentGlucose,
                    maxValue: maxValue,
                    unit: "mg/dL",
                    label: "Glucose",
                    color: DesignSystem.Colors.success,
                    size: 220
                )
                .padding(.top, 24)
                
                // Range indicator
                GlucoseRangeIndicatorView(
                    currentValue: currentGlucose,
                    minValue: minValue,
                    maxValue: maxValue,
                    optimalRange: optimalRange,
                    unit: "mg/dL"
                )
                .padding(.horizontal)
                
                // Time-based chart
                ActivityTimeChartView(
                    dataPoints: glucoseReadings,
                    color: DesignSystem.Colors.success,
                    maxValue: maxValue
                )
                .padding(.horizontal)
            }
        }
        .background(DesignSystem.Colors.background)
    }
    
    private var glucoseReadings: [(time: String, value: Double)] {
        [
            ("6AM", 85),
            ("9AM", 95),
            ("12PM", 110),
            ("3PM", 98),
            ("6PM", 102),
            ("9PM", 92)
        ]
    }
}
```

### Example 2: Wellness Score Card

Use the circular metric for your wellness score:

```swift
struct WellnessScoreCardEnhanced: View {
    let score: Double = 88.0
    
    var body: some View {
        VStack(spacing: 16) {
            CircularMetricView(
                value: score,
                maxValue: 100,
                unit: "",
                label: "Wellness Score",
                color: DesignSystem.Colors.brandPrimary,
                size: 180
            )
            
            Text("Excellent health metrics today!")
                .font(.system(size: 16, weight: .medium))
                .foregroundColor(DesignSystem.Colors.gray60)
                .multilineTextAlignment(.center)
        }
        .padding(24)
        .background(DesignSystem.Colors.cardBackground)
        .cornerRadius(24)
        .overlay(
            RoundedRectangle(cornerRadius: 24)
                .stroke(DesignSystem.Colors.cardBorder, lineWidth: 1)
        )
    }
}
```

### Example 3: Biomarker Categories View

Use expandable cards for biomarker sections:

```swift
struct BiomarkersView: View {
    @State private var selectedFilter: RangeSegmentedControl.RangeFilter = .inRange
    
    var body: some View {
        ScrollView {
            VStack(spacing: 16) {
                // Filter control
                RangeSegmentedControl(selectedFilter: $selectedFilter)
                    .padding(.vertical, 8)
                
                // Category cards
                ExpandableCategoryCard(
                    title: "Glucose Regulation",
                    count: 5,
                    total: 8
                ) {
                    VStack(alignment: .leading, spacing: 12) {
                        BiomarkerRow(name: "Fasting Glucose", value: "95", unit: "mg/dL", status: .optimal)
                        BiomarkerRow(name: "HbA1c", value: "5.8", unit: "%", status: .optimal)
                        BiomarkerRow(name: "Post-Meal", value: "120", unit: "mg/dL", status: .optimal)
                    }
                }
                
                ExpandableCategoryCard(
                    title: "Cardiovascular Health",
                    count: 3,
                    total: 6
                ) {
                    VStack(alignment: .leading, spacing: 12) {
                        BiomarkerRow(name: "Blood Pressure", value: "128/80", unit: "mmHg", status: .optimal)
                        BiomarkerRow(name: "Cholesterol", value: "180", unit: "mg/dL", status: .warning)
                    }
                }
            }
            .padding()
        }
        .background(DesignSystem.Colors.background)
    }
}

struct BiomarkerRow: View {
    let name: String
    let value: String
    let unit: String
    let status: MetricValueDisplay.MetricStatus
    
    var body: some View {
        HStack {
            VStack(alignment: .leading, spacing: 4) {
                Text(name)
                    .font(.system(size: 16, weight: .medium))
                    .foregroundColor(DesignSystem.Colors.gray80)
                
                Text("\(value) \(unit)")
                    .font(.system(size: 14))
                    .foregroundColor(DesignSystem.Colors.gray60)
            }
            
            Spacer()
            
            Circle()
                .fill(statusColor)
                .frame(width: 12, height: 12)
        }
    }
    
    private var statusColor: Color {
        switch status {
        case .optimal: return DesignSystem.Colors.success
        case .warning: return DesignSystem.Colors.warning
        case .critical: return DesignSystem.Colors.destructive
        case .neutral: return DesignSystem.Colors.gray40
        }
    }
}
```

### Example 4: Activity Tracking View

Use the activity chart for glucose readings throughout the day:

```swift
struct DailyGlucoseChartView: View {
    @State private var hourlyReadings: [(time: String, value: Double)] = []
    
    var body: some View {
        VStack(alignment: .leading, spacing: 16) {
            Text("Today's Glucose Levels")
                .font(.system(size: 20, weight: .semibold))
                .foregroundColor(DesignSystem.Colors.gray80)
            
            ActivityTimeChartView(
                dataPoints: hourlyReadings,
                color: DesignSystem.Colors.success,
                maxValue: 200
            )
            
            // Summary metrics
            HStack(spacing: 24) {
                MetricSummary(label: "Average", value: "98", unit: "mg/dL")
                MetricSummary(label: "Peak", value: "125", unit: "mg/dL")
                MetricSummary(label: "Low", value: "85", unit: "mg/dL")
            }
        }
        .padding()
        .background(DesignSystem.Colors.cardBackground)
        .cornerRadius(16)
        .onAppear {
            loadHourlyData()
        }
    }
    
    private func loadHourlyData() {
        // Load your glucose data here
        hourlyReadings = [
            ("6AM", 85), ("7AM", 88), ("8AM", 95),
            ("9AM", 105), ("10AM", 98), ("11AM", 102),
            ("12PM", 115), ("1PM", 120), ("2PM", 112),
            ("3PM", 108), ("4PM", 100), ("5PM", 95),
            ("6PM", 92), ("7PM", 88), ("8PM", 85)
        ]
    }
}

struct MetricSummary: View {
    let label: String
    let value: String
    let unit: String
    
    var body: some View {
        VStack(alignment: .leading, spacing: 4) {
            Text(label)
                .font(.system(size: 12))
                .foregroundColor(DesignSystem.Colors.gray60)
            
            HStack(alignment: .firstTextBaseline, spacing: 2) {
                Text(value)
                    .font(.system(size: 20, weight: .bold))
                    .foregroundColor(DesignSystem.Colors.gray80)
                
                Text(unit)
                    .font(.system(size: 12))
                    .foregroundColor(DesignSystem.Colors.gray60)
            }
        }
    }
}
```

---

## 🎨 Customization Tips

### Color Theming

All components use `DesignSystem.Colors`, so they automatically adapt to light/dark mode. To customize:

```swift
// For glucose-specific colors
CircularMetricView(
    value: glucose,
    maxValue: 200,
    unit: "mg/dL",
    label: "Glucose",
    color: DesignSystem.Colors.success, // or custom Color
    size: 200
)
```

### Animation Timing

Components use SwiftUI's spring animations. Adjust if needed:

```swift
// In CircularMetricView, modify:
.animation(.spring(response: 0.6, dampingFraction: 0.8), value: progress)

// Faster animation:
.animation(.spring(response: 0.4, dampingFraction: 0.7), value: progress)
```

### Size Adjustments

All components accept size parameters:

```swift
// Small circular metric (for cards)
CircularMetricView(size: 120, ...)

// Large circular metric (for detail views)
CircularMetricView(size: 280, ...)
```

---

## 🔄 Migration Path

### Step 1: Test Components
1. Open `UltrahumanInspiredComponents.swift`
2. Use SwiftUI Previews to test each component
3. Verify appearance in both light and dark mode

### Step 2: Integrate One View at a Time
1. Start with the simplest component (MetricValueDisplay)
2. Replace existing displays gradually
3. Test each integration before moving to next

### Step 3: Update Detail Views
1. Enhance `StepsDetailView` with ActivityTimeChartView
2. Update glucose views with GlucoseRangeIndicatorView
3. Add CircularMetricView to wellness score

### Step 4: Polish & Refine
1. Adjust colors to match your brand
2. Fine-tune animations
3. Add haptic feedback where appropriate
4. Test accessibility (VoiceOver, Dynamic Type)

---

## 📱 Accessibility

All components support:
- ✅ VoiceOver (add labels as needed)
- ✅ Dynamic Type (uses system fonts)
- ✅ Dark Mode (automatic via DesignSystem)
- ✅ Color Contrast (meets WCAG standards)

### Adding VoiceOver Labels

```swift
CircularMetricView(...)
    .accessibilityLabel("Wellness Score: \(value) out of \(maxValue)")
    .accessibilityValue("\(value) percent")
```

---

## 🚀 Performance Tips

1. **Lazy Loading**: Use `LazyVStack` for lists of expandable cards
2. **Image Caching**: If adding images to promo cards, cache them
3. **Animation Performance**: Limit simultaneous animations on screen
4. **Data Updates**: Use `@Published` properties for reactive updates

---

## 🎯 Next Steps

1. **Review the Analysis Document**: Read `ULTRAHUMAN_UI_UX_ANALYSIS.md` for design patterns
2. **Test Components**: Use SwiftUI Previews to see each component
3. **Plan Integration**: Decide which views to enhance first
4. **Iterate**: Start small, test, and gradually expand

---

## 💡 Pro Tips

1. **Consistent Spacing**: Use `DesignSystem.Spacing` for margins/padding
2. **Color Consistency**: Always use `DesignSystem.Colors` (never hardcode)
3. **Typography**: Use `DesignSystem.Typography` for text styles
4. **Animations**: Keep them subtle and purposeful
5. **Feedback**: Add haptics for important interactions

---

## 🐛 Troubleshooting

### Component not appearing
- Check that you're importing SwiftUI
- Verify background color is set
- Ensure parent view has proper frame

### Animations not working
- Make sure `@State` properties trigger updates
- Check animation is applied to the right view
- Verify animation modifiers aren't conflicting

### Dark mode issues
- Ensure using `DesignSystem.Colors` (not hardcoded colors)
- Check color extensions are properly defined
- Test in both light and dark mode

---

## 📚 Additional Resources

- **DesignSystem.swift**: Your app's design tokens
- **ULTRAHUMAN_UI_UX_ANALYSIS.md**: Complete design analysis
- **Apple HIG**: https://developer.apple.com/design/human-interface-guidelines/
- **SwiftUI Documentation**: https://developer.apple.com/documentation/swiftui/

---

Happy coding! 🎉

