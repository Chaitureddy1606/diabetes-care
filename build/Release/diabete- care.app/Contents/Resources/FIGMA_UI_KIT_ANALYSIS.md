# SH-Nightingale UI Kit v2.0 - Complete Analysis

## Overview
This document provides a comprehensive analysis of the SH-Nightingale UI Kit v2.0 from Figma, designed for health and wellness applications. The kit contains 70-80+ mobile screens showcasing various health metrics tracking interfaces.

## Design System Tokens

### Color Palette

#### Brand Colors (Teal/Turquoise Primary)
- **Brand/50**: `#14B8A6` - Primary brand color (teal)
- **Brand/40**: `#2DD4BF` - Lighter variant
- **Brand/60**: `#0D9488` - Darker variant
- **Brand/30**: `#5EEAD4` - Light variant
- **Brand/20**: `#99F6E4` - Very light variant
- **Brand/10**: `#CCFBF1` - Lightest variant
- **Brand/5**: `#F0FDFA` - Background tint
- **Brand/95**: `#042F2E` - Darkest variant

#### Gray Scale
- **Gray/0 (White)**: `#FFFFFF`
- **Gray/5**: `#F9FAFB` - Lightest background
- **Gray/10**: `#F3F4F6` - Light background
- **Gray/20**: `#E5E7EB` - Borders, dividers
- **Gray/30**: `#D1D5DB` - Secondary borders
- **Gray/40**: `#9CA3AF` - Disabled text
- **Gray/50**: `#6B7280` - Secondary text
- **Gray/60**: `#4B5563` - Body text
- **Gray/70**: `#374151` - Dark text
- **Gray/80**: `#1F2937` - Primary text/headings

#### Semantic Colors
- **Success/50**: `#10B981` - Success states
- **Success/70**: `#047857` - Dark success
- **Success/20**: `#BBF7D0` - Light success
- **Success/10**: `#D1FAE5` - Lightest success

- **Destructive/50**: `#F43F5E` - Error/destructive actions
- **Destructive/60**: `#E11D48` - Dark destructive
- **Destructive/40**: `#FB7185` - Light destructive
- **Destructive/20**: `#FECDD3` - Light variant
- **Destructive/10**: `#FFE4E6` - Lightest variant
- **Destructive/5**: `#FFF1F2` - Background tint

- **Warning/50**: `#F59E0B` - Warning states
- **Warning/40**: `#FBBF24` - Light warning
- **Warning/20**: `#FDE68A` - Light variant
- **Warning/5**: `#FFFBEB` - Background tint

- **Violet/50**: `#8B5CF6` - Accent color
- **Violet/40**: `#A78BFA` - Light variant
- **Violet/30**: `#C4B5FD` - Lighter variant
- **Violet/20**: `#EDE9FE` - Light variant
- **Violet/10**: `#EDE9FE` - Lightest variant
- **Violet/5**: `#F5F3FF` - Background tint

- **Blue/50**: `#3B82F6` - Info/links
- **Blue/60**: `#2563EB` - Dark blue
- **Blue/70**: `#1D4ED8` - Darker blue
- **Blue/40**: `#60A5FA` - Light blue
- **Blue/30**: `#93C5FD` - Lighter blue
- **Blue/20**: `#BFDBFE` - Light variant
- **Blue/10**: `#DBEAFE` - Lightest variant
- **Blue/5**: `#EFF6FF` - Background tint

- **Purple/50**: `#A855F7` - Accent purple
- **Purple/30**: `#D8B4FE` - Light variant
- **Purple/10**: `#F3E8FF` - Lightest variant
- **Purple/5**: `#FAF5FF` - Background tint

- **Indigo/60**: `#4F46E5` - Accent indigo

#### Transparency
- **Transparent/White/32%**: `#FFFFFF` at 32% opacity
- **Transparent/Black/16%**: `#0F172A` at 16% opacity
- **Transparent/Black/32%**: `#0F172A` at 32% opacity

### Typography System

#### Font Family
**Manrope** - Used throughout the entire UI kit

#### Heading Styles
- **Display sm/Bold**: 96pt, Bold, Line Height: 104, Letter Spacing: -3
- **Heading 2xl/Bold**: 72pt, Bold, Line Height: 80, Letter Spacing: -2
- **Heading xl/Bold**: 60pt, Bold, Line Height: 68, Letter Spacing: -1.8
- **Heading lg/Bold**: 48pt, Bold, Line Height: 56, Letter Spacing: -1.6
- **Heading md/Bold**: 36pt, Bold, Line Height: 44, Letter Spacing: -1.4
- **Heading md/Regular**: 36pt, Regular, Line Height: 44, Letter Spacing: -1.4
- **Heading sm/Bold**: 30pt, Bold, Line Height: 38, Letter Spacing: -1.3
- **Heading sm/Regular**: 30pt, Regular, Line Height: 38, Letter Spacing: -1.3
- **Heading xs/Bold**: 24pt, Bold, Line Height: 32, Letter Spacing: -1.2
- **Heading xs/SemiBold**: 24pt, SemiBold, Line Height: 32, Letter Spacing: -1.2
- **Heading xs/Regular**: 24pt, Regular, Line Height: 32, Letter Spacing: -1.2

#### Text Styles
- **Text 2xl/Bold**: 24pt, Bold, Line Height: 32, Letter Spacing: -1.2
- **Text 2xl/Regular**: 24pt, Regular, Line Height: 32, Letter Spacing: -1.2
- **Text xl/Bold**: 20pt, Bold, Line Height: 28, Letter Spacing: -1
- **Text xl/SemiBold**: 20pt, SemiBold, Line Height: 28, Letter Spacing: -1
- **Text xl/Medium**: 20pt, Medium, Line Height: 28, Letter Spacing: -1
- **Text xl/Regular**: 20pt, Regular, Line Height: 28, Letter Spacing: -1
- **Text lg/Bold**: 18pt, Bold, Line Height: 24, Letter Spacing: -0.8
- **Text lg/SemiBold**: 18pt, SemiBold, Line Height: 24, Letter Spacing: -0.8
- **Text lg/Medium**: 18pt, Medium, Line Height: 24, Letter Spacing: -0.8
- **Text lg/Regular**: 18pt, Regular, Line Height: 24, Letter Spacing: -0.8
- **Text md/Bold**: 16pt, Bold, Line Height: 22, Letter Spacing: -0.7
- **Text md/SemiBold**: 16pt, SemiBold, Line Height: 22, Letter Spacing: -0.7
- **Text md/Medium**: 16pt, Medium, Line Height: 22, Letter Spacing: -0.7
- **Text md/Regular**: 16pt, Regular, Line Height: 22, Letter Spacing: -0.7
- **Text sm/Bold**: 14pt, Bold, Line Height: 20, Letter Spacing: -0.6
- **Text sm/SemiBold**: 14pt, SemiBold, Line Height: 20, Letter Spacing: -0.6
- **Text sm/Medium**: 14pt, Medium, Line Height: 20, Letter Spacing: -0.6
- **Text sm/Regular**: 14pt, Regular, Line Height: 20, Letter Spacing: -0.6
- **Text xs/SemiBold**: 12pt, SemiBold, Line Height: 16, Letter Spacing: -0.5
- **Text xs/Medium**: 12pt, Medium, Line Height: 16, Letter Spacing: -0.5
- **Text xs/Regular**: 12pt, Regular, Line Height: 16, Letter Spacing: -0.5
- **Text 2xs/SemiBold**: 10pt, SemiBold, Line Height: 14, Letter Spacing: -0.4
- **Text 2xs/Regular**: 10pt, Regular, Line Height: 14, Letter Spacing: -0.4

#### Paragraph Styles
- **Paragraph/xl**: 20pt, Regular, Line Height: 1.6
- **Paragraph/lg**: 18pt, Regular, Line Height: 1.6
- **Paragraph/md**: 16pt, Regular, Line Height: 1.6
- **Paragraph/sm**: 14pt, Regular, Line Height: 1.6
- **Paragraph/xs**: 12pt, Regular, Line Height: 1.6

#### Label Styles
- **Label/sm**: 12pt, ExtraBold (800), Line Height: 16, Letter Spacing: 10
- **Label/xs**: 10pt, ExtraBold (800), Line Height: 14, Letter Spacing: 10

### Border Radius
- **radius-full**: 9999px (pill shape)
- **radius-lg**: 16px (large rounded corners)

### Shadows

#### Shadow/md (Medium)
- Drop Shadow 1: Color `#0F172A05`, Offset (0, 8), Radius: 16, Spread: 0
- Drop Shadow 2: Color `#0F172A08`, Offset (0, 4), Radius: 8, Spread: 0

#### Shadow/lg (Large)
- Drop Shadow 1: Color `#0F172A08`, Offset (0, 4), Radius: 6, Spread: -2
- Drop Shadow 2: Color `#0F172A14`, Offset (0, 12), Radius: 16, Spread: -4

#### Shadow/xl (Extra Large)
- Drop Shadow 1: Color `#0F172A08`, Offset (0, 8), Radius: 8, Spread: -4
- Drop Shadow 2: Color `#0F172A14`, Offset (0, 20), Radius: 24, Spread: -4

#### Focus Ring
- **Focus/ring-brand**: Drop Shadow, Color `#14B8A640`, Offset (0, 0), Radius: 0, Spread: 4

### Blur Effects
- **Blur/Background/md**: Background Blur, Radius: 16
- **Blur/Background/lg**: Background Blur, Radius: 32

### Gradients
- **Gradient/Brand/▼**: Brand gradient (downward)
- **Gradient/Brand/◄**: Brand gradient (leftward)
- **Gradient/Black/▼**: Black gradient (downward)
- **Gradient/Black/▲**: Black gradient (upward)
- **Gradient/White/▼**: White gradient (downward)
- **Gradient/Destructive/▼**: Destructive gradient (downward)
- **Gradient/Destructive/▲**: Destructive gradient (upward)
- **Gradient/Success/▼**: Success gradient (downward)
- **Gradient/Warning/▼**: Warning gradient (downward)

## Component Library Structure

### Core Components Identified

#### Navigation Components
1. **Top Nav** - Standard navigation bar with back button, title, and action icons
2. **Tab Bar** - Bottom navigation with 4-5 tabs (Home, Activity, Profile, Settings)
3. **Home Indicator** - iOS home indicator bar

#### Input Components
1. **Input Text** - Standard text input fields with labels
2. **Input Textarea** - Multi-line text input
3. **Input Text Scroller** - Scrollable input field
4. **Date Picker Alt** - Alternative date picker design
5. **Button** - Primary, secondary, and text buttons
6. **Button Icon** - Icon-only buttons
7. **Button Swipe Action** - Swipeable action buttons

#### Display Components
1. **Section Header** - Section titles with optional "See All" links
2. **List Simple** - Simple list items
3. **List + Icon** - List items with icons
4. **Card** - Various card layouts for content
5. **Badge Text** - Text badges with colored backgrounds
6. **Badge Icon** - Icon badges
7. **Avatar** - User avatar images
8. **Tooltip** - Contextual tooltips

#### Health-Specific Components
1. **Health Metric Widget** - Widget for displaying health metrics
2. **Health Metrics History** - Historical data display
3. **Upcoming Consultation** - Appointment cards
4. **Upcoming Medication** - Medication reminder cards
5. **Pharmacy Card** - Pharmacy information cards
6. **Symptom Result** - Symptom checker results
7. **Chat Bubble** - Chat interface bubbles
8. **Blog** - Blog/article cards

#### Chart Components
1. **Line Chart** - Line graph visualizations
2. **Bar Chart** - Bar graph visualizations
3. **Progress Chart** - Circular progress indicators
4. **Line Chart Mini** - Compact line charts
5. **Progress Bar** - Linear progress bars
6. **Progress Bar Container** - Progress bar wrapper
7. **_ProgressBarAtom** - Progress bar atom component
8. **_XAxis** - Chart X-axis labels
9. **_AxisLine** - Chart axis lines
10. **_Dot** - Data point markers

#### Form Components
1. **Checkbox Only** - Standalone checkboxes
2. **Tab Group** - Tab navigation groups
3. **Tab Single** - Individual tab items
4. **Bottom Popup Drawer** - Bottom sheet modals

#### Status Components
1. **Step Base Item** - Step indicator items
2. **Step Item Vertical** - Vertical step items
3. **Step Group Vertical** - Vertical step groups
4. **Insight Item** - Insight display items

#### Icon Components
Extensive icon library including:
- Navigation icons (home, back, forward, search)
- Health icons (heart, pulse, steps, sleep, water, medication)
- Status icons (check, warning, error, info)
- Action icons (add, edit, delete, share, calendar, clock)
- Emotion icons (happy, sad, neutral, overjoyed, depressed)

## Screen Categories & Patterns

### 1. Onboarding & Welcome Screens
- Gender selection screens
- Initial setup flows
- Welcome/introduction screens

### 2. Home & Dashboard Screens
- Main dashboard with wellness score (88/100)
- Health metrics overview
- Quick access to various health categories
- Smart health metrics display
- Empty states with setup prompts

### 3. Health Metrics Detail Screens
- **Heart Rate**: Line charts, bar charts, grid heatmaps, insights
- **Steps**: Activity tracking, weekly/daily views, goal setting
- **Weight**: Weight tracking, BMI display, goal management
- **Blood Pressure**: Systolic/diastolic tracking, charts, insights
- **Sleep**: Sleep duration tracking, quality metrics
- **Mood**: Mood logging, calendar views, tag-based tracking
- **Water/Hydration**: Water intake tracking, daily goals
- **Glucose**: Blood glucose monitoring (implied from app name)

### 4. Data Visualization Patterns
- **Line Charts**: Time-series data (heart rate, steps, sleep)
- **Bar Charts**: Daily/weekly comparisons
- **Grid Heatmaps**: Calendar-style data visualization
- **Circular Progress**: Goal completion indicators
- **Progress Bars**: Linear progress tracking

### 5. Form & Input Screens
- Weight entry with keyboard
- Blood pressure measurement
- Mood logging with emotion selection
- Medication logging
- Goal setting interfaces
- Filter interfaces

### 6. Insight & Recommendation Screens
- AI-powered health recommendations
- Health insights with actionable items
- Score improvements suggestions
- Doctor recommendations
- Resource suggestions

### 7. History & List Screens
- Health metrics history
- Medication history
- Consultation history
- Activity logs

### 8. Detail & Information Screens
- Metric detail views
- Explanation screens ("What is nightingale score")
- Resource/article views
- Doctor profiles

## Key Design Patterns

### Layout Patterns
1. **Standard Mobile Layout**: 375px width (iPhone standard)
2. **Safe Area Handling**: Top status bar (44px) + content + bottom tab bar (90px)
3. **Card-Based Design**: Information grouped in rounded cards (24px radius)
4. **Sectioned Content**: Clear section headers with dividers
5. **Scrollable Lists**: Long-form content with proper spacing

### Interaction Patterns
1. **Primary Actions**: Full-width teal buttons (#14B8A6)
2. **Secondary Actions**: Outlined or text-only buttons
3. **Navigation**: Back arrows, tab navigation, drawer menus
4. **Filtering**: Tab groups for filtering content
5. **Empty States**: Helpful prompts with setup buttons

### Visual Hierarchy
1. **Typography Scale**: Clear hierarchy from 10pt to 96pt
2. **Color Usage**: Teal for primary actions, gray for text hierarchy
3. **Spacing**: Consistent 16px, 24px, 32px spacing
4. **Shadows**: Subtle shadows for depth (md, lg, xl variants)
5. **Borders**: Light gray borders (#E5E7EB) for separation

### Health-Specific Patterns
1. **Metric Cards**: Large numbers with units and trend indicators
2. **Chart Integration**: Charts embedded in cards with context
3. **Goal Tracking**: Visual progress indicators
4. **Insights**: AI-generated insights with actionable recommendations
5. **Historical Data**: Time-based views (daily, weekly, monthly)

## Component Specifications

### Button Styles
- **Primary**: Teal background (#14B8A6), white text, 48px height, 16px corner radius
- **Secondary**: White background, teal border, teal text
- **Text**: Text-only buttons with teal color
- **Icon**: Circular icon buttons (48px)

### Card Styles
- **Standard Card**: White background, rounded corners (24px), subtle shadow
- **Metric Card**: Larger cards with prominent numbers
- **List Card**: Cards with list items inside
- **Image Card**: Cards with images (blog, resources)

### Input Styles
- **Text Input**: White background, gray border (#D1D5DB), 48px height, 14px corner radius
- **Textarea**: Multi-line with same styling
- **Date Picker**: Custom calendar-style picker

### Chart Styles
- **Line Charts**: Teal/blue lines with data points
- **Bar Charts**: Teal bars with grid lines
- **Axis Labels**: Small gray text (12-14pt)
- **Grid Lines**: Light gray (#E5E7EB)

## Accessibility Considerations

Based on the design tokens:
- **Color Contrast**: Gray/80 (#1F2937) on white provides good contrast
- **Text Sizes**: Minimum 10pt for labels, 12pt for body text
- **Touch Targets**: Buttons are 48px height (meets 44px minimum)
- **Icon Sizes**: Icons range from 16px to 48px
- **Spacing**: Generous spacing between interactive elements

## Implementation Notes for SwiftUI

### Color System Mapping
```swift
// Brand Colors
static let brand50 = Color(hex: "#14B8A6")
static let brand40 = Color(hex: "#2DD4BF")
static let brand60 = Color(hex: "#0D9488")

// Gray Scale
static let gray0 = Color.white
static let gray5 = Color(hex: "#F9FAFB")
static let gray20 = Color(hex: "#E5E7EB")
static let gray60 = Color(hex: "#4B5563")
static let gray80 = Color(hex: "#1F2937")
```

### Typography Mapping
```swift
// Map Manrope font weights to SwiftUI
// Bold (700) -> .bold
// SemiBold (600) -> .semibold
// Medium (500) -> .medium
// Regular (400) -> .regular
```

### Component Patterns
- Use SwiftUI's native components where possible
- Charts: Use Swift Charts framework
- Cards: Use RoundedRectangle with shadow modifiers
- Lists: Use SwiftUI List with custom row styles
- Navigation: Use NavigationStack with custom styling

## Summary

The SH-Nightingale UI Kit v2.0 is a comprehensive design system for health and wellness applications featuring:

1. **Consistent Design Language**: Teal-based brand colors with extensive gray scale
2. **Comprehensive Component Library**: 50+ reusable components
3. **Rich Data Visualization**: Multiple chart types for health metrics
4. **Health-Specific Patterns**: Specialized components for health tracking
5. **Modern iOS Design**: Follows iOS design principles with custom enhancements
6. **Accessibility Ready**: Proper contrast ratios and touch target sizes
7. **Scalable Typography**: Complete type scale from 10pt to 96pt
8. **Flexible Layout System**: Card-based layouts with consistent spacing

This UI kit provides a solid foundation for building a health metrics tracking application with a modern, professional appearance.

