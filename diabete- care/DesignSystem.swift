//
//  DesignSystem.swift
//  diabete- care
//
//  iOS 26 Liquid Glass Design System following Apple HIG
//  Unified Design System for Diabete-Care App
//

import SwiftUI

// MARK: - Design System Constants

enum DesignSystem {
    
    // MARK: - Icons
    
    enum Icons {
        static let home = "house.fill"
        static let food = "fork.knife"
        static let medication = "pills.fill"
        static let glucose = "drop.degreesign"
        static let vitals = "heart.fill"
    }
    
    // MARK: - Colors
    
    enum Colors {
        // Primary Colors
        static let accent = Color.accentColor
        static let primary = Color.primary
        static let secondary = Color.secondary
        
        // System Colors
        static let background = Color(.systemBackground)
        static let secondaryBackground = Color(.secondarySystemBackground)
        static let tertiaryBackground = Color(.tertiarySystemBackground)
        
        // MARK: - App Background (Bevel-inspired warm gray - NOT pure white)
        /// Primary app background color #F6F6F8 - used for all main screen backgrounds
        static let appBackground = Color(light: Color(red: 0.965, green: 0.965, blue: 0.973), // #F6F6F8
                                          dark: Color(red: 0.06, green: 0.06, blue: 0.08))    // #0F0F14
        
        // Liquid Glass Specific Colors - iOS 26 Optimized (Adaptive for Light/Dark)
        static let liquidGlassTint = Color(light: Color(.systemBlue).opacity(0.12),
                                           dark: Color(.systemBlue).opacity(0.08))
        static let liquidGlassAccent = Color(light: Color(.systemBlue).opacity(0.25),
                                             dark: Color(.systemBlue).opacity(0.18))
        static let liquidGlassHighlight = Color(light: Color(.systemBlue).opacity(0.06),
                                                dark: Color(.systemBlue).opacity(0.04))
        static let liquidGlassBorder = Color(light: Color(.systemBlue).opacity(0.35),
                                             dark: Color(.systemBlue).opacity(0.25))
        static let liquidGlassShadow = Color(light: Color.black.opacity(0.08),
                                             dark: Color.black.opacity(0.25))
        static let liquidGlassEdgeGlow = Color(light: Color(.systemBlue).opacity(0.15),
                                               dark: Color(.systemBlue).opacity(0.10))
        static let liquidGlassBackground = Color(light: Color(.systemBackground).opacity(0.8),
                                                  dark: Color(.systemBackground).opacity(0.6))
        
        // MARK: - Adaptive Colors (Light/Dark Mode Support)
        
        // Brand Colors
        static let brandPrimary = Color(light: Color(red: 0.08, green: 0.722, blue: 0.651), // #14B8A6 (teal-500)
                                        dark: Color(red: 0.34, green: 0.91, blue: 0.84)) // #56E8DF (teal-300)
        
        static let brandBackground = Color(light: Color(red: 0.016, green: 0.184, blue: 0.180), // Brand/95
                                           dark: Color(red: 0.02, green: 0.25, blue: 0.24)) // Darker brand
        
        // Gray Scale
        static let gray80 = Color(light: Color(red: 0.12, green: 0.16, blue: 0.22), // #1F2937
                                  dark: Color(red: 0.95, green: 0.95, blue: 0.97)) // Light gray for dark mode
        
        static let gray60 = Color(light: Color(red: 0.29, green: 0.33, blue: 0.39), // #4B5563
                                  dark: Color(red: 0.78, green: 0.78, blue: 0.80)) // #C7C7CC
        
        static let gray40 = Color(light: Color(red: 0.61, green: 0.64, blue: 0.69), // #9CA3AF
                                  dark: Color(red: 0.56, green: 0.56, blue: 0.58)) // #8E8E93
        
        static let gray30 = Color(light: Color(red: 0.82, green: 0.84, blue: 0.88), // #D1D5DB
                                  dark: Color(red: 0.38, green: 0.38, blue: 0.40)) // #616163
        
        static let gray20 = Color(light: Color(red: 0.89, green: 0.91, blue: 0.93), // #E5E7EB
                                  dark: Color(red: 0.28, green: 0.28, blue: 0.29)) // #48484A
        
        static let gray5 = Color(light: Color(red: 0.98, green: 0.98, blue: 0.98), // #F9FAFB
                                 dark: Color(red: 0.11, green: 0.11, blue: 0.12)) // #1C1C1E
        
        // Card Colors
        static let cardBackground = Color(light: Color(red: 0.98, green: 0.98, blue: 0.98), // #F9FAFB
                                          dark: Color(red: 0.11, green: 0.11, blue: 0.12)) // #1C1C1E
        
        static let cardBackgroundSecondary = Color(light: .white,
                                                    dark: Color(red: 0.17, green: 0.17, blue: 0.18)) // #2C2C2E
        
        static let cardBorder = Color(light: Color(red: 0.82, green: 0.84, blue: 0.88), // #D1D5DB
                                      dark: Color(red: 0.28, green: 0.28, blue: 0.29)) // #48484A
        
        // Semantic Colors
        static let destructive = Color(light: Color(red: 0.953, green: 0.247, blue: 0.369), // #F43F5E (rose-500)
                                        dark: Color(red: 1.0, green: 0.27, blue: 0.23)) // #FF453A

        static let warning = Color(light: Color(red: 0.96, green: 0.79, blue: 0.22), // #F5BF24
                                   dark: Color(red: 1.0, green: 0.8, blue: 0.0)) // #FFCC00

        static let success = Color(light: Color(red: 0.11, green: 0.65, blue: 0.54), // #1CA69A
                                   dark: Color(red: 0.2, green: 0.78, blue: 0.35)) // #32C759

        // MARK: - Status Colors (Bevel Standard)

        /// Normal/Good status - Green checkmark
        static let statusNormal = Color(light: Color(red: 0.20, green: 0.78, blue: 0.45),
                                        dark: Color(red: 0.30, green: 0.85, blue: 0.52))

        /// Fair status - Orange dot
        static let statusFair = Color(light: Color(red: 1.0, green: 0.60, blue: 0.20),
                                      dark: Color(red: 1.0, green: 0.68, blue: 0.30))

        /// Warning status - Coral/Red
        static let statusWarning = Color(light: Color(red: 1.0, green: 0.45, blue: 0.35),
                                         dark: Color(red: 1.0, green: 0.55, blue: 0.45))

        /// Below/Critical status - Red
        static let statusBelow = Color(light: Color(red: 0.95, green: 0.35, blue: 0.35),
                                       dark: Color(red: 1.0, green: 0.45, blue: 0.42))

        // MARK: - Feature Colors (Bevel Standard)

        /// Energy - Yellow/Gold
        static let energyColor = Color(light: Color(red: 1.0, green: 0.80, blue: 0.30),
                                       dark: Color(red: 1.0, green: 0.85, blue: 0.40))

        /// Sleep - Soft Blue/Indigo
        static let sleepColor = Color(light: Color(red: 0.55, green: 0.65, blue: 0.95),
                                      dark: Color(red: 0.62, green: 0.72, blue: 0.98))

        /// Recovery - Lime Green
        static let recoveryColor = Color(light: Color(red: 0.75, green: 0.90, blue: 0.30),
                                         dark: Color(red: 0.80, green: 0.92, blue: 0.40))

        /// Fitness - Fresh Green
        static let fitnessColor = Color(light: Color(red: 0.40, green: 0.85, blue: 0.55),
                                        dark: Color(red: 0.48, green: 0.90, blue: 0.60))
        
        // Search Bar
        static let searchBackground = Color(light: .white,
                                            dark: Color(red: 0.17, green: 0.17, blue: 0.18)) // #2C2C2E
        
        static let searchBorder = Color(light: Color(red: 0.82, green: 0.84, blue: 0.88),
                                        dark: Color(red: 0.28, green: 0.28, blue: 0.29))
        
        // MARK: - Glucose Status Colors (Clinical Standards)
        
        /// In Range: 70-180 mg/dL - Green
        static let glucoseInRange = Color(light: Color(red: 0.20, green: 0.78, blue: 0.35),
                                          dark: Color(red: 0.30, green: 0.85, blue: 0.45))
        
        /// High: 181-250 mg/dL - Orange
        static let glucoseHigh = Color(light: Color(red: 1.0, green: 0.60, blue: 0.0),
                                       dark: Color(red: 1.0, green: 0.70, blue: 0.20))
        
        /// Low: 54-69 mg/dL - Red
        static let glucoseLow = Color(light: Color(red: 1.0, green: 0.23, blue: 0.19),
                                      dark: Color(red: 1.0, green: 0.40, blue: 0.35))
        
        /// Very Low: <54 mg/dL - Dark Red
        static let glucoseVeryLow = Color(light: Color(red: 0.80, green: 0.0, blue: 0.0),
                                          dark: Color(red: 0.95, green: 0.25, blue: 0.25))
        
        /// Very High: >250 mg/dL - Dark Red
        static let glucoseVeryHigh = Color(light: Color(red: 0.80, green: 0.0, blue: 0.0),
                                           dark: Color(red: 0.95, green: 0.25, blue: 0.25))
        
        // MARK: - Feature Accent Colors
        
        /// Teal - Primary brand accent for glucose features
        static let teal = Color(light: Color(red: 0.08, green: 0.72, blue: 0.65),
                                dark: Color(red: 0.20, green: 0.82, blue: 0.75))
        
        /// Purple - AI/Insights accent
        static let purple = Color(light: Color(red: 0.69, green: 0.32, blue: 0.87),
                                  dark: Color(red: 0.78, green: 0.45, blue: 0.92))
        
        /// Blue - Charts and data visualization
        static let blue = Color(light: Color(red: 0.23, green: 0.51, blue: 0.96),
                                dark: Color(red: 0.40, green: 0.62, blue: 0.98))
        
        /// Indigo - Night/Sleep features
        static let indigo = Color(light: Color(red: 0.40, green: 0.40, blue: 0.80),
                                  dark: Color(red: 0.55, green: 0.55, blue: 0.90))
        
        /// Yellow - Morning/Dawn features
        static let yellow = Color(light: Color(red: 1.0, green: 0.76, blue: 0.03),
                                  dark: Color(red: 1.0, green: 0.84, blue: 0.20))
        
        // MARK: - Nutrition Colors (Bevel Standard - CORRECT VALUES)

        /// Calories - Orange
        static let calories = Color(light: Color(red: 1.0, green: 0.58, blue: 0.0),
                                    dark: Color(red: 1.0, green: 0.68, blue: 0.20))

        /// Protein - Pink #F2668C (Bevel standard)
        static let protein = Color(light: Color(red: 0.95, green: 0.40, blue: 0.55),
                                   dark: Color(red: 0.98, green: 0.50, blue: 0.62))

        /// Carbs - Orange #FFA640 (Bevel standard)
        static let carbs = Color(light: Color(red: 1.0, green: 0.65, blue: 0.25),
                                 dark: Color(red: 1.0, green: 0.72, blue: 0.35))

        /// Fat - Blue #5A8CF2 (Bevel standard)
        static let fat = Color(light: Color(red: 0.35, green: 0.55, blue: 0.95),
                               dark: Color(red: 0.45, green: 0.62, blue: 0.98))

        /// Fiber - Green (complementary to macros)
        static let fiber = Color(light: Color(red: 0.20, green: 0.75, blue: 0.45),
                                 dark: Color(red: 0.30, green: 0.82, blue: 0.52))

        /// Sugar - Coral/Red (warning color for diabetics)
        static let sugar = Color(light: Color(red: 1.0, green: 0.45, blue: 0.35),
                                 dark: Color(red: 1.0, green: 0.55, blue: 0.45))
        
        // MARK: - Card Backgrounds (Glassmorphic)
        
        /// Standard card background for dark mode
        static let cardDark = Color(red: 0.08, green: 0.08, blue: 0.10)
        
        /// Standard card background for light mode
        static let cardLight = Color.white
        
        /// Adaptive card surface - automatically switches between light/dark
        static let cardSurface = Color(light: .white,
                                       dark: Color(red: 0.08, green: 0.08, blue: 0.10))
        
        /// Subtle inner card/section background
        static let cardInnerDark = Color.white.opacity(0.05)
        static let cardInnerLight = Color.black.opacity(0.03)
        
        /// Adaptive inner card background
        static let cardInner = Color(light: Color.black.opacity(0.03),
                                     dark: Color.white.opacity(0.05))
        
        // MARK: - Text Colors (Opacity-based for dark mode)
        
        /// Primary text - full opacity
        static let textPrimary = Color(light: Color(red: 0.12, green: 0.16, blue: 0.22),
                                       dark: Color.white)
        
        /// Secondary text - 70% opacity
        static let textSecondary = Color(light: Color(red: 0.29, green: 0.33, blue: 0.39),
                                         dark: Color.white.opacity(0.7))
        
        /// Tertiary text - 50% opacity
        static let textTertiary = Color(light: Color(red: 0.61, green: 0.64, blue: 0.69),
                                        dark: Color.white.opacity(0.5))
        
        /// Quaternary text - 40% opacity
        static let textQuaternary = Color(light: Color(red: 0.75, green: 0.77, blue: 0.80),
                                          dark: Color.white.opacity(0.4))
        
        // MARK: - Border Colors
        
        /// Card border for glassmorphic cards
        static let glassBorderTop = Color(light: Color.black.opacity(0.08),
                                          dark: Color.white.opacity(0.15))
        
        static let glassBorderBottom = Color(light: Color.black.opacity(0.02),
                                             dark: Color.white.opacity(0.05))
        
        // MARK: - Divider Colors
        
        static let divider = Color(light: Color.black.opacity(0.1),
                                   dark: Color.white.opacity(0.1))
        
        // MARK: - Shadow Colors
        
        /// Card shadow for light mode
        static let cardShadowLight = Color.black.opacity(0.08)
        
        /// Card shadow for dark mode
        static let cardShadowDark = Color.black.opacity(0.4)
        
        /// Adaptive card shadow
        static let cardShadow = Color(light: Color.black.opacity(0.08),
                                      dark: Color.black.opacity(0.4))
    }
    
    // MARK: - Corner Radius
    
    enum CornerRadius {
        static let small: CGFloat = 8
        static let medium: CGFloat = 12
        static let large: CGFloat = 16
        static let extraLarge: CGFloat = 20
        static let card: CGFloat = 24
        static let pill: CGFloat = 100
        
        // Semantic aliases
        static let badge: CGFloat = 10
        static let innerCard: CGFloat = 12
        static let button: CGFloat = 12
        static let chip: CGFloat = 8
    }
    
    // MARK: - Spacing

    enum Spacing {
        // Base scale
        static let xs: CGFloat = 4
        static let sm: CGFloat = 8
        static let md: CGFloat = 16
        static let lg: CGFloat = 24
        static let xl: CGFloat = 32
        static let xxl: CGFloat = 48

        // MARK: - Bevel Semantic Spacing

        /// Horizontal screen padding - 20pt (Bevel standard)
        static let screenPadding: CGFloat = 20

        /// Between major sections - 24pt
        static let sectionSpacing: CGFloat = 24

        /// Between cards in same row - 12pt
        static let cardGap: CGFloat = 12

        /// Inside cards - 16pt
        static let cardPadding: CGFloat = 16

        /// Bottom padding for tab bar clearance - 100pt
        static let tabBarClearance: CGFloat = 100

        // Legacy semantic aliases
        static let cardSpacing: CGFloat = 20
        static let listItemSpacing: CGFloat = 12
        static let iconTextSpacing: CGFloat = 8
        static let labelValueSpacing: CGFloat = 4
    }
    
    // MARK: - Typography

    enum Typography {
        // System semantic fonts
        static let largeTitle = Font.system(.largeTitle, design: .default, weight: .bold)
        static let title = Font.system(.title, design: .default, weight: .semibold)
        static let title2 = Font.system(.title2, design: .default, weight: .semibold)
        static let title3 = Font.system(.title3, design: .default, weight: .medium)
        static let headline = Font.system(.headline, design: .default, weight: .semibold)
        static let body = Font.system(.body, design: .default, weight: .regular)
        static let callout = Font.system(.callout, design: .default, weight: .regular)
        static let subheadline = Font.system(.subheadline, design: .default, weight: .regular)
        static let footnote = Font.system(.footnote, design: .default, weight: .regular)
        static let caption = Font.system(.caption, design: .default, weight: .regular)
        static let caption2 = Font.system(.caption2, design: .default, weight: .regular)

        // MARK: - Bevel Typography (Premium Design Standard)

        /// Screen title - 34pt bold (navigation large title)
        static let screenTitle = Font.system(size: 34, weight: .bold)

        /// Section title - 20pt bold (section headers)
        static let sectionTitle = Font.system(size: 20, weight: .bold)

        /// Card label - 13pt medium gray (small labels above values)
        static let cardLabel = Font.system(size: 13, weight: .medium)

        /// Primary value large - 48pt bold rounded (THE HERO - glucose, main metrics)
        static let valueLarge = Font.system(size: 48, weight: .bold, design: .rounded)

        /// Primary value medium - 32pt bold rounded (secondary metrics)
        static let valueMedium = Font.system(size: 32, weight: .bold, design: .rounded)

        /// Primary value small - 24pt bold rounded (tertiary metrics)
        static let valueSmall = Font.system(size: 24, weight: .bold, design: .rounded)

        /// Unit text - 16pt regular (units next to values: mg/dL, kcal, etc.)
        static let unitText = Font.system(size: 16, weight: .regular)

        /// Status text - 14pt semibold (status badges: "Normal range", "Fair", etc.)
        static let statusText = Font.system(size: 14, weight: .semibold)

        // MARK: - Card Typography (Fixed sizes for consistency)

        /// Card title - 18pt semibold
        static let cardTitle = Font.system(size: 18, weight: .semibold)

        /// Card subtitle - 12pt medium
        static let cardSubtitle = Font.system(size: 12, weight: .medium)

        /// Large stat value - 28pt bold rounded (legacy - prefer valueMedium)
        static let statValueLarge = Font.system(size: 28, weight: .bold, design: .rounded)

        /// Medium stat value - 24pt bold rounded (legacy - prefer valueSmall)
        static let statValueMedium = Font.system(size: 24, weight: .bold, design: .rounded)

        /// Small stat value - 18pt bold rounded
        static let statValueSmall = Font.system(size: 18, weight: .bold, design: .rounded)

        /// Stat label - 12pt medium
        static let statLabel = Font.system(size: 12, weight: .medium)

        /// Badge text - 11pt medium
        static let badgeText = Font.system(size: 11, weight: .medium)

        /// Chart axis label - 9pt medium
        static let chartLabel = Font.system(size: 9, weight: .medium)

        /// Small caption - 10pt medium
        static let smallCaption = Font.system(size: 10, weight: .medium)

        /// Legend text - 9pt medium
        static let legendText = Font.system(size: 9, weight: .medium)

        /// Section header - 14pt semibold (legacy - prefer sectionTitle for headers)
        static let sectionHeader = Font.system(size: 14, weight: .semibold)

        /// List item title - 13pt medium
        static let listItemTitle = Font.system(size: 13, weight: .medium)

        /// List item subtitle - 11pt regular
        static let listItemSubtitle = Font.system(size: 11, weight: .regular)

        /// Button text - 14pt semibold
        static let buttonText = Font.system(size: 14, weight: .semibold)

        /// Small button text - 12pt semibold
        static let buttonTextSmall = Font.system(size: 12, weight: .semibold)
    }
    
    // MARK: - Materials
    
    enum Materials {
        static let liquidGlass = Material.regularMaterial
        static let thin = Material.thinMaterial
        static let ultraThin = Material.ultraThinMaterial
        static let thick = Material.thickMaterial
        static let ultraThick = Material.ultraThickMaterial
    }
    
    // MARK: - Shadows
    
    struct Shadow {
        let color: Color
        let radius: CGFloat
        let x: CGFloat
        let y: CGFloat
    }
    
    enum Shadows {
        // Light mode shadows - subtle and soft
        static let small = Shadow(
            color: Color.black.opacity(0.05),
            radius: 4,
            x: 0,
            y: 2
        )
        
        static let medium = Shadow(
            color: Color.black.opacity(0.08),
            radius: 8,
            x: 0,
            y: 4
        )
        
        static let large = Shadow(
            color: Color.black.opacity(0.12),
            radius: 16,
            x: 0,
            y: 8
        )
        
        // Dark mode shadows - stronger for visibility on dark backgrounds
        static let smallDark = Shadow(
            color: Color.black.opacity(0.30),
            radius: 6,
            x: 0,
            y: 3
        )
        
        static let mediumDark = Shadow(
            color: Color.black.opacity(0.40),
            radius: 12,
            x: 0,
            y: 6
        )
        
        static let largeDark = Shadow(
            color: Color.black.opacity(0.50),
            radius: 20,
            x: 0,
            y: 10
        )
        
        /// Returns appropriate shadow based on color scheme
        static func adaptive(_ size: ShadowSize, for colorScheme: ColorScheme) -> Shadow {
            switch (size, colorScheme) {
            case (.small, .light): return small
            case (.small, .dark): return smallDark
            case (.medium, .light): return medium
            case (.medium, .dark): return mediumDark
            case (.large, .light): return large
            case (.large, .dark): return largeDark
            @unknown default: return medium
            }
        }
    }
    
    enum ShadowSize {
        case small, medium, large
    }
}

// MARK: - iOS 26 Liquid Glass Card Style

struct LiquidGlassCardModifier: ViewModifier {
    @Environment(\.colorScheme) private var colorScheme
    
    let cornerRadius: CGFloat
    let shadowSize: DesignSystem.ShadowSize
    let material: Material
    let liquidGlassEffect: Bool
    
    init(
        cornerRadius: CGFloat = DesignSystem.CornerRadius.large,
        shadowSize: DesignSystem.ShadowSize = .medium,
        material: Material = DesignSystem.Materials.liquidGlass,
        liquidGlassEffect: Bool = true
    ) {
        self.cornerRadius = cornerRadius
        self.shadowSize = shadowSize
        self.material = material
        self.liquidGlassEffect = liquidGlassEffect
    }
    
    private var adaptiveShadow: DesignSystem.Shadow {
        DesignSystem.Shadows.adaptive(shadowSize, for: colorScheme)
    }
    
    private var gradientOpacityMultiplier: Double {
        colorScheme == .dark ? 0.6 : 1.0
    }
    
    private var blendModeForScheme: BlendMode {
        colorScheme == .dark ? .softLight : .overlay
    }
    
    func body(content: Content) -> some View {
        content
            .background(
                ZStack {
                    // Liquid Glass Background with Enhanced Gradient
                    if liquidGlassEffect {
                        RoundedRectangle(cornerRadius: cornerRadius)
                            .fill(
                                LinearGradient(
                                    colors: [
                                        DesignSystem.Colors.liquidGlassTint.opacity(gradientOpacityMultiplier),
                                        DesignSystem.Colors.liquidGlassHighlight.opacity(gradientOpacityMultiplier),
                                        DesignSystem.Colors.liquidGlassTint.opacity(0.5 * gradientOpacityMultiplier)
                                    ],
                                    startPoint: .topLeading,
                                    endPoint: .bottomTrailing
                                )
                            )
                            .blendMode(blendModeForScheme)
                    }
                    
                    // Material Background
                    RoundedRectangle(cornerRadius: cornerRadius)
                        .fill(material)
                }
            )
            .overlay(
                // Enhanced Liquid Glass Edge Effect with Glow
                RoundedRectangle(cornerRadius: cornerRadius)
                    .stroke(
                        LinearGradient(
                            colors: colorScheme == .dark ? [
                                // Dark mode: subtle white highlight on top edge
                                DesignSystem.Colors.glassBorderTop,
                                DesignSystem.Colors.liquidGlassAccent.opacity(0.1),
                                DesignSystem.Colors.glassBorderBottom
                            ] : [
                                // Light mode: blue tinted borders
                                DesignSystem.Colors.liquidGlassBorder,
                                DesignSystem.Colors.liquidGlassAccent.opacity(0.2),
                                DesignSystem.Colors.liquidGlassBorder.opacity(0.5)
                            ],
                            startPoint: .topLeading,
                            endPoint: .bottomTrailing
                        ),
                        lineWidth: colorScheme == .dark ? 0.5 : 0.8
                    )
            )
            .shadow(
                color: adaptiveShadow.color,
                radius: adaptiveShadow.radius,
                x: adaptiveShadow.x,
                y: adaptiveShadow.y
            )
            .shadow(
                color: DesignSystem.Colors.liquidGlassEdgeGlow,
                radius: colorScheme == .dark ? 2 : 4,
                x: 0,
                y: colorScheme == .dark ? 1 : 2
            )
    }
}

// MARK: - View Extensions

extension View {
    /// Applies iOS 26 Liquid Glass card styling with environment-aware shadows
    @available(*, deprecated, message: "Use .bevelCard() instead for consistent styling")
    func liquidGlassCard(
        cornerRadius: CGFloat = DesignSystem.CornerRadius.large,
        shadowSize: DesignSystem.ShadowSize = .medium,
        material: Material = DesignSystem.Materials.liquidGlass,
        liquidGlassEffect: Bool = true
    ) -> some View {
        self.modifier(
            LiquidGlassCardModifier(
                cornerRadius: cornerRadius,
                shadowSize: shadowSize,
                material: material,
                liquidGlassEffect: liquidGlassEffect
            )
        )
    }
    
    /// Convenience modifier for quick liquid glass card application
    @available(*, deprecated, message: "Use .bevelCard() instead for consistent styling")
    func liquidGlassCard() -> some View {
        self.liquidGlassCard(
            material: DesignSystem.Materials.liquidGlass,
            liquidGlassEffect: true
        )
    }
}

// MARK: - Standard Glassmorphic Card Modifier

struct GlassmorphicCardModifier: ViewModifier {
    @Environment(\.colorScheme) private var colorScheme
    let cornerRadius: CGFloat
    
    init(cornerRadius: CGFloat = DesignSystem.CornerRadius.card) {
        self.cornerRadius = cornerRadius
    }
    
    func body(content: Content) -> some View {
        content
            .background(cardBackground)
    }
    
    private var cardBackground: some View {
        RoundedRectangle(cornerRadius: cornerRadius)
            .fill(DesignSystem.Colors.cardSurface)
            .overlay(
                RoundedRectangle(cornerRadius: cornerRadius)
                    .stroke(
                        LinearGradient(
                            colors: [
                                DesignSystem.Colors.glassBorderTop,
                                DesignSystem.Colors.glassBorderBottom
                            ],
                            startPoint: .topLeading,
                            endPoint: .bottomTrailing
                        ),
                        lineWidth: 1
                    )
            )
            .shadow(
                color: DesignSystem.Colors.cardShadow,
                radius: DesignSystem.Shadows.large.radius,
                x: 0,
                y: DesignSystem.Shadows.large.y
            )
    }
}

extension View {
    /// Applies standard glassmorphic card styling used across glucose cards
    @available(*, deprecated, message: "Use .bevelCard() instead for consistent styling")
    func glassmorphicCard(cornerRadius: CGFloat = DesignSystem.CornerRadius.card) -> some View {
        self.modifier(GlassmorphicCardModifier(cornerRadius: cornerRadius))
    }
}

// MARK: - Bevel Card Modifier (Clean, Minimal Design)

/// Bevel-inspired card style: clean white background, subtle shadows in light mode,
/// subtle border in dark mode. Following Bevel app design patterns.
struct BevelCardModifier: ViewModifier {
    @Environment(\.colorScheme) private var colorScheme
    
    let cornerRadius: CGFloat
    let padding: CGFloat
    
    init(
        cornerRadius: CGFloat = 16,
        padding: CGFloat = 16
    ) {
        self.cornerRadius = cornerRadius
        self.padding = padding
    }
    
    func body(content: Content) -> some View {
        content
            .padding(padding)
            .background(
                RoundedRectangle(cornerRadius: cornerRadius)
                    .fill(colorScheme == .dark 
                        ? Color(red: 0.11, green: 0.11, blue: 0.12) // #1C1C1E
                        : Color.white)
            )
            .overlay(
                // Dark mode: 1px white 8% border
                RoundedRectangle(cornerRadius: cornerRadius)
                    .stroke(
                        colorScheme == .dark 
                            ? Color.white.opacity(0.08) 
                            : Color.clear,
                        lineWidth: 1
                    )
            )
            .shadow(
                // Light mode: 4% black shadow, Dark mode: no shadow
                color: colorScheme == .dark 
                    ? Color.clear 
                    : Color.black.opacity(0.04),
                radius: 8,
                x: 0,
                y: 2
            )
    }
}

// MARK: - Bevel Card View Extensions

extension View {
    /// Standard Bevel card: 16pt corner radius, 16pt padding
    func bevelCard() -> some View {
        self.modifier(BevelCardModifier(cornerRadius: 16, padding: 16))
    }
    
    /// Large Bevel card: 24pt corner radius, 20pt padding
    func bevelCardLarge() -> some View {
        self.modifier(BevelCardModifier(cornerRadius: 24, padding: 20))
    }
    
    /// Small Bevel card: 12pt corner radius, 12pt padding
    func bevelCardSmall() -> some View {
        self.modifier(BevelCardModifier(cornerRadius: 12, padding: 12))
    }
    
    /// Custom Bevel card with configurable corner radius and padding
    func bevelCard(cornerRadius: CGFloat, padding: CGFloat = 16) -> some View {
        self.modifier(BevelCardModifier(cornerRadius: cornerRadius, padding: padding))
    }
}

// MARK: - Frosted Glass Card Modifier

/// Frosted Glass card style: white background with subtle frost effect,
/// light border, soft shadow - clean and minimal
struct FrostedGlassCardModifier: ViewModifier {
    @Environment(\.colorScheme) private var colorScheme
    
    let cornerRadius: CGFloat
    let padding: CGFloat
    
    init(
        cornerRadius: CGFloat = 16,
        padding: CGFloat = 16
    ) {
        self.cornerRadius = cornerRadius
        self.padding = padding
    }
    
    func body(content: Content) -> some View {
        content
            .padding(padding)
            .background(
                RoundedRectangle(cornerRadius: cornerRadius)
                    .fill(colorScheme == .dark
                        ? Color(red: 0.14, green: 0.14, blue: 0.16)
                        : Color.white.opacity(0.95))
            )
            .overlay(
                // Subtle white/light border for frost effect
                RoundedRectangle(cornerRadius: cornerRadius)
                    .stroke(
                        colorScheme == .dark
                            ? Color.white.opacity(0.12)
                            : Color.white.opacity(0.8),
                        lineWidth: 1
                    )
            )
            .shadow(
                color: colorScheme == .dark
                    ? Color.black.opacity(0.3)
                    : Color.black.opacity(0.08),
                radius: 10,
                x: 0,
                y: 4
            )
    }
}

// MARK: - Neumorphic Card Modifier

/// Neumorphic (Soft UI) card style: soft background,
/// dual shadows create "raised" 3D effect - very visible
struct NeumorphicCardModifier: ViewModifier {
    @Environment(\.colorScheme) private var colorScheme
    
    let cornerRadius: CGFloat
    let padding: CGFloat
    
    init(
        cornerRadius: CGFloat = 16,
        padding: CGFloat = 16
    ) {
        self.cornerRadius = cornerRadius
        self.padding = padding
    }
    
    private var backgroundColor: Color {
        colorScheme == .dark
            ? Color(red: 0.18, green: 0.18, blue: 0.20)
            : Color(red: 0.92, green: 0.92, blue: 0.94)
    }
    
    private var lightShadowColor: Color {
        colorScheme == .dark
            ? Color.white.opacity(0.08)
            : Color.white
    }
    
    private var darkShadowColor: Color {
        colorScheme == .dark
            ? Color.black.opacity(0.5)
            : Color.black.opacity(0.18)
    }
    
    func body(content: Content) -> some View {
        content
            .padding(padding)
            .background(
                RoundedRectangle(cornerRadius: cornerRadius)
                    .fill(backgroundColor)
            )
            .shadow(color: lightShadowColor, radius: 8, x: -6, y: -6)
            .shadow(color: darkShadowColor, radius: 10, x: 6, y: 6)
    }
}

// MARK: - Gradient Border Card Modifier

/// Gradient Border card style: solid white background,
/// 2.5px purple-to-blue gradient border - very visible
struct GradientBorderCardModifier: ViewModifier {
    @Environment(\.colorScheme) private var colorScheme
    
    let cornerRadius: CGFloat
    let padding: CGFloat
    let borderWidth: CGFloat
    let gradientColors: [Color]
    
    init(
        cornerRadius: CGFloat = 16,
        padding: CGFloat = 16,
        borderWidth: CGFloat = 2.5,
        gradientColors: [Color] = [Color.purple, Color.blue]
    ) {
        self.cornerRadius = cornerRadius
        self.padding = padding
        self.borderWidth = borderWidth
        self.gradientColors = gradientColors
    }
    
    func body(content: Content) -> some View {
        content
            .padding(padding)
            .background(
                RoundedRectangle(cornerRadius: cornerRadius)
                    .fill(colorScheme == .dark
                        ? Color(red: 0.11, green: 0.11, blue: 0.12)
                        : Color.white)
            )
            .overlay(
                // 2.5px gradient border - clearly visible
                RoundedRectangle(cornerRadius: cornerRadius)
                    .stroke(
                        LinearGradient(
                            colors: gradientColors,
                            startPoint: .topLeading,
                            endPoint: .bottomTrailing
                        ),
                        lineWidth: borderWidth
                    )
            )
            .shadow(
                color: Color.purple.opacity(0.12),
                radius: 12,
                x: 0,
                y: 4
            )
    }
}

// MARK: - Additional Card Style Extensions

extension View {
    /// Frosted Glass card: white with subtle frost effect
    func frostedGlassCard() -> some View {
        self.modifier(FrostedGlassCardModifier())
    }
    
    /// Large Frosted Glass card: 24pt corner radius
    func frostedGlassCardLarge() -> some View {
        self.modifier(FrostedGlassCardModifier(cornerRadius: 24, padding: 20))
    }
    
    /// Small Frosted Glass card: 12pt corner radius
    func frostedGlassCardSmall() -> some View {
        self.modifier(FrostedGlassCardModifier(cornerRadius: 12, padding: 12))
    }
    
    /// Neumorphic card: soft UI raised effect
    func neumorphicCard() -> some View {
        self.modifier(NeumorphicCardModifier())
    }
    
    /// Large Neumorphic card: 24pt corner radius
    func neumorphicCardLarge() -> some View {
        self.modifier(NeumorphicCardModifier(cornerRadius: 24, padding: 20))
    }
    
    /// Small Neumorphic card: 12pt corner radius
    func neumorphicCardSmall() -> some View {
        self.modifier(NeumorphicCardModifier(cornerRadius: 12, padding: 12))
    }
    
    /// Gradient Border card: purple-to-blue gradient border
    func gradientBorderCard() -> some View {
        self.modifier(GradientBorderCardModifier())
    }
    
    /// Gradient Border card with custom colors
    func gradientBorderCard(colors: [Color]) -> some View {
        self.modifier(GradientBorderCardModifier(gradientColors: colors))
    }
    
    /// Large Gradient Border card: 24pt corner radius
    func gradientBorderCardLarge() -> some View {
        self.modifier(GradientBorderCardModifier(cornerRadius: 24, padding: 20))
    }
    
    /// Small Gradient Border card: 12pt corner radius
    func gradientBorderCardSmall() -> some View {
        self.modifier(GradientBorderCardModifier(cornerRadius: 12, padding: 12))
    }
    
    /// Glassmorphic Blur card: blur effect with gradient overlay
    func glassmorphicBlurCard() -> some View {
        self.modifier(GlassmorphicBlurCardModifier())
    }
    
    /// Large Glassmorphic Blur card: 24pt corner radius
    func glassmorphicBlurCardLarge() -> some View {
        self.modifier(GlassmorphicBlurCardModifier(cornerRadius: 24, padding: 20))
    }
    
    /// Small Glassmorphic Blur card: 12pt corner radius
    func glassmorphicBlurCardSmall() -> some View {
        self.modifier(GlassmorphicBlurCardModifier(cornerRadius: 12, padding: 12))
    }
}

// MARK: - Glassmorphic Blur Card Modifier

/// Glassmorphic Blur card style: blur material background with gradient overlay,
/// subtle border glow, and shadow - iOS glass effect
struct GlassmorphicBlurCardModifier: ViewModifier {
    @Environment(\.colorScheme) private var colorScheme
    
    let cornerRadius: CGFloat
    let padding: CGFloat
    
    init(
        cornerRadius: CGFloat = 16,
        padding: CGFloat = 16
    ) {
        self.cornerRadius = cornerRadius
        self.padding = padding
    }
    
    func body(content: Content) -> some View {
        content
            .padding(padding)
            .background(
                ZStack {
                    // Blur material background
                    RoundedRectangle(cornerRadius: cornerRadius)
                        .fill(.ultraThinMaterial)
                    
                    // Gradient overlay for glass tint
                    RoundedRectangle(cornerRadius: cornerRadius)
                        .fill(
                            LinearGradient(
                                colors: [
                                    Color.purple.opacity(0.08),
                                    Color.blue.opacity(0.05),
                                    Color.cyan.opacity(0.03)
                                ],
                                startPoint: .topLeading,
                                endPoint: .bottomTrailing
                            )
                        )
                }
            )
            .overlay(
                // Gradient border glow
                RoundedRectangle(cornerRadius: cornerRadius)
                    .stroke(
                        LinearGradient(
                            colors: [
                                Color.white.opacity(0.6),
                                Color.purple.opacity(0.3),
                                Color.blue.opacity(0.2)
                            ],
                            startPoint: .topLeading,
                            endPoint: .bottomTrailing
                        ),
                        lineWidth: 1
                    )
            )
            .shadow(
                color: Color.purple.opacity(0.1),
                radius: 16,
                x: 0,
                y: 6
            )
            .shadow(
                color: Color.black.opacity(0.05),
                radius: 8,
                x: 0,
                y: 2
            )
    }
}

// MARK: - Glucose Color Helper

extension DesignSystem.Colors {
    /// Returns the appropriate color for a glucose value based on clinical ranges
    static func glucoseColor(for value: Int) -> Color {
        switch value {
        case ..<54:
            return glucoseVeryLow
        case 54..<70:
            return glucoseLow
        case 70...180:
            return glucoseInRange
        case 181...250:
            return glucoseHigh
        default:
            return glucoseVeryHigh
        }
    }
    
    /// Returns the appropriate color for a glucose trend
    static func glucoseTrendColor(isRising: Bool, isInRange: Bool) -> Color {
        if isInRange {
            return glucoseInRange
        }
        return isRising ? glucoseHigh : glucoseLow
    }
}

// MARK: - Color Extension for Light/Dark Mode

extension Color {
    init(light: Color, dark: Color) {
        self.init(uiColor: UIColor(light: UIColor(light), dark: UIColor(dark)))
    }
}

extension UIColor {
    convenience init(light: UIColor, dark: UIColor) {
        self.init { traitCollection in
            traitCollection.userInterfaceStyle == .dark ? dark : light
        }
    }
}
