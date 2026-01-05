//
//  MedicationDesignSystem.swift
//  diabete- care
//
//  Design System for Medication Management following Figma specifications
//

import SwiftUI

// MARK: - Medication Design System

enum MedicationDesignSystem {
    
    // MARK: - Colors (From Figma)
    
    enum Colors {
        // Brand Colors
        static let brand50 = Color(hex: "14B8A6")  // Primary teal
        static let brand20 = Color(hex: "99F6E4")  // Light teal
        static let brand5 = Color(hex: "F0FDFA")   // Very light teal background
        
        // Gray Scale
        static let gray80 = Color(hex: "1F2937")   // Dark gray (text primary)
        static let gray70 = Color(hex: "374151")   // Dark gray
        static let gray60 = Color(hex: "4B5563")   // Medium gray (text secondary)
        static let gray40 = Color(hex: "9CA3AF")   // Light gray
        static let gray30 = Color(hex: "D1D5DB")   // Border gray
        static let gray20 = Color(hex: "E5E7EB")   // Light border
        static let gray10 = Color(hex: "F3F4F6")   // Very light gray
        static let gray5 = Color(hex: "F9FAFB")    // Card background
        static let white = Color.white
        
        // Semantic Colors
        static let destructive = Color(hex: "F43F5E")  // Rose
        static let success = Color(hex: "10B981")      // Green
        static let warning = Color(hex: "F59E0B")      // Amber
        static let cyan = Color(hex: "06B6D4")         // Cyan
        static let purple = Color(hex: "A855F7")       // Purple
        static let indigo = Color(hex: "4F46E5")       // Indigo
        static let pink = Color(hex: "DB2777")         // Pink
        
        // Transparent
        static let blackTransparent16 = Color.black.opacity(0.16)
        
        // Adaptive Colors
        static let cardBackground = Color(light: gray5, dark: Color(hex: "1C1C1E"))
        static let cardBorder = Color(light: gray20, dark: Color(hex: "38383A"))
        static let textPrimary = Color(light: gray80, dark: .white)
        static let textSecondary = Color(light: gray60, dark: Color.white.opacity(0.7))
        static let headerBackground = Color(light: gray80, dark: Color(hex: "1C1C1E"))
        static let screenBackground = Color(light: Color(red: 0.965, green: 0.965, blue: 0.973), dark: Color(hex: "0F0F14")) // #F6F6F8
        static let inputBackground = Color(light: .white, dark: Color(hex: "2C2C2E"))
        static let secondaryButtonBackground = Color(light: gray5, dark: Color(hex: "2C2C2E"))
        static let secondaryButtonBorder = Color(light: gray20, dark: Color(hex: "48484A"))
    }
    
    // MARK: - Typography (From Figma - Manrope Font Family)
    
    enum Typography {
        // Headings
        static let headingSmBold = Font.system(size: 30, weight: .bold)          // 30px Bold
        static let headingXsBold = Font.system(size: 24, weight: .bold)          // 24px Bold
        static let headingXxsBold = Font.system(size: 20, weight: .bold)         // 20px Bold
        
        // Text Styles
        static let textXlSemiBold = Font.system(size: 20, weight: .semibold)     // 20px SemiBold
        static let textMdBold = Font.system(size: 16, weight: .bold)             // 16px Bold
        static let textMdSemiBold = Font.system(size: 16, weight: .semibold)     // 16px SemiBold
        static let textMdMedium = Font.system(size: 16, weight: .medium)         // 16px Medium
        static let textMdRegular = Font.system(size: 16, weight: .regular)       // 16px Regular
        static let textSmBold = Font.system(size: 14, weight: .bold)             // 14px Bold
        static let textSmSemiBold = Font.system(size: 14, weight: .semibold)     // 14px SemiBold
        static let textSmMedium = Font.system(size: 14, weight: .medium)         // 14px Medium
        static let textSmRegular = Font.system(size: 14, weight: .regular)       // 14px Regular
        static let textXsRegular = Font.system(size: 12, weight: .regular)       // 12px Regular
        static let textXsMedium = Font.system(size: 12, weight: .medium)         // 12px Medium
        
        // Paragraph Styles
        static let paragraphLg = Font.system(size: 18, weight: .regular)         // 18px Regular
        static let paragraphMd = Font.system(size: 16, weight: .regular)         // 16px Regular
        static let paragraphSm = Font.system(size: 14, weight: .regular)         // 14px Regular
    }
    
    // MARK: - Spacing
    
    enum Spacing {
        static let xs: CGFloat = 4
        static let sm: CGFloat = 6
        static let md: CGFloat = 8
        static let lg: CGFloat = 12
        static let xl: CGFloat = 16
        static let xxl: CGFloat = 20
        static let xxxl: CGFloat = 24
        static let section: CGFloat = 32
        static let page: CGFloat = 48
    }
    
    // MARK: - Corner Radius
    
    enum CornerRadius {
        static let small: CGFloat = 8
        static let medium: CGFloat = 12
        static let large: CGFloat = 14
        static let xLarge: CGFloat = 16
        static let xxLarge: CGFloat = 24
        static let pill: CGFloat = 1234
        static let full: CGFloat = 9999
    }
    
    // MARK: - Shadows
    
    enum Shadows {
        static let small = (color: Color.black.opacity(0.03), radius: CGFloat(6), x: CGFloat(0), y: CGFloat(4))
        static let medium = (color: Color.black.opacity(0.05), radius: CGFloat(8), x: CGFloat(0), y: CGFloat(8))
        static let large = (color: Color.black.opacity(0.08), radius: CGFloat(16), x: CGFloat(0), y: CGFloat(12))
    }
    
    // MARK: - Icons
    
    enum Icons {
        // Navigation
        static let back = "chevron.left"
        static let forward = "chevron.right"
        static let close = "xmark"
        static let more = "ellipsis"
        
        // Actions
        static let add = "plus"
        static let search = "magnifyingglass"
        static let scan = "camera.viewfinder"
        static let edit = "pencil"
        static let delete = "trash"
        static let share = "square.and.arrow.up"
        
        // Medication
        static let pill = "pills.fill"
        static let capsule = "capsule.fill"
        static let syringe = "syringe.fill"
        static let drop = "drop.fill"
        static let clock = "clock.fill"
        static let calendar = "calendar"
        static let bell = "bell.fill"
        static let bellSlash = "bell.slash.fill"
        static let checkmark = "checkmark"
        static let xmark = "xmark"
        
        // Features
        static let interaction = "arrow.triangle.2.circlepath"
        static let reminder = "bell"
        static let history = "clock.arrow.circlepath"
        static let database = "books.vertical.fill"
        static let ai = "sparkles"
        
        // Status
        static let taken = "checkmark.circle.fill"
        static let skipped = "xmark.circle.fill"
        static let missed = "exclamationmark.circle.fill"
        static let pending = "clock.fill"
    }
}

// NOTE: Adaptive Color Extension is defined in DesignSystem.swift

// MARK: - View Modifiers

struct MedicationCardModifier: ViewModifier {
    @Environment(\.colorScheme) private var colorScheme
    let cornerRadius: CGFloat
    let padding: CGFloat
    
    init(cornerRadius: CGFloat = 16, padding: CGFloat = 16) {
        self.cornerRadius = cornerRadius
        self.padding = padding
    }
    
    func body(content: Content) -> some View {
        content
            .padding(padding)
            .background(
                RoundedRectangle(cornerRadius: cornerRadius)
                    .fill(colorScheme == .dark ? Color(red: 0.11, green: 0.11, blue: 0.12) : Color.white)
            )
            .overlay(
                RoundedRectangle(cornerRadius: cornerRadius)
                    .stroke(colorScheme == .dark ? Color.white.opacity(0.08) : Color.clear, lineWidth: 1)
            )
            .shadow(color: colorScheme == .dark ? Color.clear : Color.black.opacity(0.04), radius: 8, x: 0, y: 2)
    }
}

struct MedicationButtonModifier: ViewModifier {
    let style: ButtonStyle
    
    enum ButtonStyle {
        case primary
        case secondary
        case outline
        case ghost
    }
    
    func body(content: Content) -> some View {
        switch style {
        case .primary:
            content
                .font(MedicationDesignSystem.Typography.textMdSemiBold)
                .foregroundColor(.white)
                .padding(.horizontal, 20)
                .padding(.vertical, 12)
                .background(MedicationDesignSystem.Colors.brand50)
                .clipShape(RoundedRectangle(cornerRadius: MedicationDesignSystem.CornerRadius.xLarge))
        case .secondary:
            content
                .font(MedicationDesignSystem.Typography.textSmSemiBold)
                .foregroundColor(MedicationDesignSystem.Colors.textSecondary)
                .padding(.horizontal, 12)
                .padding(.vertical, 6)
                .background(MedicationDesignSystem.Colors.secondaryButtonBackground)
                .clipShape(RoundedRectangle(cornerRadius: MedicationDesignSystem.CornerRadius.medium))
                .overlay(
                    RoundedRectangle(cornerRadius: MedicationDesignSystem.CornerRadius.medium)
                        .stroke(MedicationDesignSystem.Colors.secondaryButtonBorder, lineWidth: 1)
                )
        case .outline:
            content
                .font(MedicationDesignSystem.Typography.textSmSemiBold)
                .foregroundColor(MedicationDesignSystem.Colors.brand50)
                .padding(.horizontal, 12)
                .padding(.vertical, 6)
                .background(MedicationDesignSystem.Colors.brand5.opacity(0.5))
                .clipShape(RoundedRectangle(cornerRadius: MedicationDesignSystem.CornerRadius.medium))
                .overlay(
                    RoundedRectangle(cornerRadius: MedicationDesignSystem.CornerRadius.medium)
                        .stroke(MedicationDesignSystem.Colors.brand20, lineWidth: 1)
                )
        case .ghost:
            content
                .font(MedicationDesignSystem.Typography.textSmSemiBold)
                .foregroundColor(MedicationDesignSystem.Colors.brand50)
        }
    }
}

struct MedicationInputModifier: ViewModifier {
    func body(content: Content) -> some View {
        content
            .font(MedicationDesignSystem.Typography.textMdRegular)
            .foregroundColor(MedicationDesignSystem.Colors.textPrimary)
            .padding(12)
            .background(MedicationDesignSystem.Colors.inputBackground)
            .clipShape(RoundedRectangle(cornerRadius: MedicationDesignSystem.CornerRadius.large))
            .overlay(
                RoundedRectangle(cornerRadius: MedicationDesignSystem.CornerRadius.large)
                    .stroke(MedicationDesignSystem.Colors.cardBorder, lineWidth: 1)
            )
    }
}

// MARK: - View Extensions

extension View {
    func medicationCard(cornerRadius: CGFloat = 16, padding: CGFloat = 16) -> some View {
        modifier(MedicationCardModifier(cornerRadius: cornerRadius, padding: padding))
    }
    
    func medicationButton(_ style: MedicationButtonModifier.ButtonStyle = .primary) -> some View {
        modifier(MedicationButtonModifier(style: style))
    }
    
    func medicationInput() -> some View {
        modifier(MedicationInputModifier())
    }
}

// MARK: - Section Header View

struct MedicationSectionHeader: View {
    let title: String
    var showSeeAll: Bool = false
    var onSeeAll: (() -> Void)? = nil
    
    var body: some View {
        HStack {
            Text(title)
                .font(MedicationDesignSystem.Typography.textMdBold)
                .foregroundColor(MedicationDesignSystem.Colors.textPrimary)
            
            Spacer()
            
            if showSeeAll {
                Button(action: { onSeeAll?() }) {
                    Text("See All")
                        .font(MedicationDesignSystem.Typography.textSmMedium)
                        .foregroundColor(MedicationDesignSystem.Colors.brand50)
                }
            }
        }
    }
}

// MARK: - Top Navigation View

struct MedicationTopNav: View {
    let title: String
    var showBackButton: Bool = true
    var showRightIcon: Bool = false
    var rightIcon: String = "questionmark"
    var onBack: (() -> Void)? = nil
    var onRightAction: (() -> Void)? = nil
    
    var body: some View {
        HStack(spacing: MedicationDesignSystem.Spacing.xl) {
            if showBackButton {
                Button(action: { onBack?() }) {
                    Image(systemName: MedicationDesignSystem.Icons.back)
                        .font(.system(size: 18, weight: .semibold))
                        .foregroundColor(MedicationDesignSystem.Colors.textPrimary)
                        .frame(width: 24, height: 24)
                }
            } else {
                Spacer()
                    .frame(width: 24)
            }
            
            Spacer()
            
            Text(title)
                .font(MedicationDesignSystem.Typography.textMdSemiBold)
                .foregroundColor(MedicationDesignSystem.Colors.textPrimary)
            
            Spacer()
            
            if showRightIcon {
                Button(action: { onRightAction?() }) {
                    Image(systemName: rightIcon)
                        .font(.system(size: 18, weight: .medium))
                        .foregroundColor(MedicationDesignSystem.Colors.textPrimary)
                        .frame(width: 24, height: 24)
                }
            } else {
                Spacer()
                    .frame(width: 24)
            }
        }
        .padding(.horizontal, MedicationDesignSystem.Spacing.xl)
        .padding(.vertical, MedicationDesignSystem.Spacing.md)
        .frame(height: 48)
    }
}

// MARK: - Toggle Switch

struct MedicationToggle: View {
    @Binding var isOn: Bool
    
    var body: some View {
        Toggle("", isOn: $isOn)
            .toggleStyle(MedicationToggleStyle())
            .labelsHidden()
    }
}

struct MedicationToggleStyle: ToggleStyle {
    func makeBody(configuration: Configuration) -> some View {
        HStack {
            RoundedRectangle(cornerRadius: 123)
                .fill(configuration.isOn ? MedicationDesignSystem.Colors.brand50 : MedicationDesignSystem.Colors.gray20)
                .frame(width: 52, height: 28)
                .overlay(
                    Circle()
                        .fill(.white)
                        .frame(width: 24, height: 24)
                        .shadow(color: .black.opacity(0.1), radius: 2, y: 1)
                        .offset(x: configuration.isOn ? 12 : -12)
                )
                .onTapGesture {
                    withAnimation(.spring(response: 0.3, dampingFraction: 0.7)) {
                        configuration.isOn.toggle()
                    }
                }
        }
    }
}

