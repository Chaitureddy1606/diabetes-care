//
//  BevelCardPreview.swift
//  diabete- care
//
//  Preview file to demonstrate all card styles
//

import SwiftUI

struct BevelCardPreview: View {
    var body: some View {
        ScrollView {
            VStack(spacing: 24) {
                // Header
                Text("Card Styles")
                    .font(.system(size: 28, weight: .bold))
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .padding(.horizontal, 16)
                
                // MARK: - 1. Standard Bevel Card
                PreviewSectionHeader(title: "1. Standard Bevel Card", subtitle: "Clean white, subtle shadow")
                
                VStack(alignment: .leading, spacing: 8) {
                    Text("Standard Bevel Card")
                        .font(.system(size: 18, weight: .semibold))
                        .foregroundColor(DesignSystem.Colors.textPrimary)
                    
                    Text("16pt corner radius, 16pt padding")
                        .font(.system(size: 14))
                        .foregroundColor(DesignSystem.Colors.textSecondary)
                }
                .frame(maxWidth: .infinity, alignment: .leading)
                .bevelCard()
                .padding(.horizontal, 16)
                
                // Glucose-style Bevel Card
                VStack(alignment: .leading, spacing: 12) {
                    HStack {
                        Text("Current Glucose")
                            .font(.system(size: 14, weight: .medium))
                            .foregroundColor(DesignSystem.Colors.textSecondary)
                        Spacer()
                        Text("Just now")
                            .font(.system(size: 12))
                            .foregroundColor(DesignSystem.Colors.textTertiary)
                    }
                    
                    HStack(alignment: .firstTextBaseline, spacing: 4) {
                        Text("142")
                            .font(.system(size: 48, weight: .bold, design: .rounded))
                            .foregroundColor(DesignSystem.Colors.textPrimary)
                        Text("mg/dL")
                            .font(.system(size: 16, weight: .medium))
                            .foregroundColor(DesignSystem.Colors.textSecondary)
                    }
                    
                    HStack(spacing: 6) {
                        Image(systemName: "checkmark.circle.fill")
                            .foregroundColor(DesignSystem.Colors.glucoseInRange)
                        Text("Normal range")
                            .font(.system(size: 14, weight: .medium))
                            .foregroundColor(DesignSystem.Colors.glucoseInRange)
                    }
                }
                .frame(maxWidth: .infinity, alignment: .leading)
                .bevelCardLarge()
                .padding(.horizontal, 16)
                
                // Row of small metric cards
                HStack(spacing: 12) {
                    MetricCard(title: "Steps", value: "8,432", icon: "figure.walk", style: .bevel)
                    MetricCard(title: "Heart", value: "72", icon: "heart.fill", style: .bevel)
                    MetricCard(title: "Sleep", value: "7.5h", icon: "moon.fill", style: .bevel)
                }
                .padding(.horizontal, 16)
                
                Divider().padding(.horizontal, 16)
                
                // MARK: - 2. Frosted Glass Card
                PreviewSectionHeader(title: "2. Frosted Glass Card", subtitle: "85% white + gradient overlay + border glow")
                
                VStack(alignment: .leading, spacing: 8) {
                    Text("Frosted Glass Card")
                        .font(.system(size: 18, weight: .semibold))
                        .foregroundColor(DesignSystem.Colors.textPrimary)
                    
                    Text("Semi-transparent with purple/blue gradient")
                        .font(.system(size: 14))
                        .foregroundColor(DesignSystem.Colors.textSecondary)
                }
                .frame(maxWidth: .infinity, alignment: .leading)
                .frostedGlassCard()
                .padding(.horizontal, 16)
                
                // Frosted Glass Glucose Card
                VStack(alignment: .leading, spacing: 12) {
                    HStack {
                        Text("Blood Pressure")
                            .font(.system(size: 14, weight: .medium))
                            .foregroundColor(DesignSystem.Colors.textSecondary)
                        Spacer()
                        Text("2 min ago")
                            .font(.system(size: 12))
                            .foregroundColor(DesignSystem.Colors.textTertiary)
                    }
                    
                    HStack(alignment: .firstTextBaseline, spacing: 4) {
                        Text("120/80")
                            .font(.system(size: 42, weight: .bold, design: .rounded))
                            .foregroundColor(DesignSystem.Colors.textPrimary)
                        Text("mmHg")
                            .font(.system(size: 16, weight: .medium))
                            .foregroundColor(DesignSystem.Colors.textSecondary)
                    }
                    
                    HStack(spacing: 6) {
                        Image(systemName: "heart.fill")
                            .foregroundColor(.purple)
                        Text("Optimal")
                            .font(.system(size: 14, weight: .medium))
                            .foregroundColor(.purple)
                    }
                }
                .frame(maxWidth: .infinity, alignment: .leading)
                .frostedGlassCardLarge()
                .padding(.horizontal, 16)
                
                // Row of frosted metric cards
                HStack(spacing: 12) {
                    MetricCard(title: "Carbs", value: "45g", icon: "leaf.fill", style: .frosted)
                    MetricCard(title: "Insulin", value: "4u", icon: "syringe.fill", style: .frosted)
                    MetricCard(title: "Activity", value: "32m", icon: "flame.fill", style: .frosted)
                }
                .padding(.horizontal, 16)
                
                Divider().padding(.horizontal, 16)
                
                // MARK: - 3. Neumorphic Card
                PreviewSectionHeader(title: "3. Neumorphic Card", subtitle: "Soft UI with raised effect")
                
                VStack(alignment: .leading, spacing: 8) {
                    Text("Neumorphic Card")
                        .font(.system(size: 18, weight: .semibold))
                        .foregroundColor(DesignSystem.Colors.textPrimary)
                    
                    Text("Inner + outer shadows create depth")
                        .font(.system(size: 14))
                        .foregroundColor(DesignSystem.Colors.textSecondary)
                }
                .frame(maxWidth: .infinity, alignment: .leading)
                .neumorphicCard()
                .padding(.horizontal, 16)
                
                // Neumorphic Glucose Card
                VStack(alignment: .leading, spacing: 12) {
                    HStack {
                        Text("Weight")
                            .font(.system(size: 14, weight: .medium))
                            .foregroundColor(DesignSystem.Colors.textSecondary)
                        Spacer()
                        Text("Today")
                            .font(.system(size: 12))
                            .foregroundColor(DesignSystem.Colors.textTertiary)
                    }
                    
                    HStack(alignment: .firstTextBaseline, spacing: 4) {
                        Text("72.5")
                            .font(.system(size: 42, weight: .bold, design: .rounded))
                            .foregroundColor(DesignSystem.Colors.textPrimary)
                        Text("kg")
                            .font(.system(size: 16, weight: .medium))
                            .foregroundColor(DesignSystem.Colors.textSecondary)
                    }
                    
                    HStack(spacing: 6) {
                        Image(systemName: "arrow.down.right")
                            .foregroundColor(DesignSystem.Colors.glucoseInRange)
                        Text("-0.3 kg this week")
                            .font(.system(size: 14, weight: .medium))
                            .foregroundColor(DesignSystem.Colors.glucoseInRange)
                    }
                }
                .frame(maxWidth: .infinity, alignment: .leading)
                .neumorphicCardLarge()
                .padding(.horizontal, 16)
                
                // Row of neumorphic metric cards
                HStack(spacing: 12) {
                    MetricCard(title: "BMI", value: "22.4", icon: "scalemass.fill", style: .neumorphic)
                    MetricCard(title: "Water", value: "6", icon: "drop.fill", style: .neumorphic)
                    MetricCard(title: "Calories", value: "1.8k", icon: "bolt.fill", style: .neumorphic)
                }
                .padding(.horizontal, 16)
                
                Divider().padding(.horizontal, 16)
                
                // MARK: - 4. Gradient Border Card
                PreviewSectionHeader(title: "4. Gradient Border Card", subtitle: "2px purple→blue gradient border")
                
                VStack(alignment: .leading, spacing: 8) {
                    Text("Gradient Border Card")
                        .font(.system(size: 18, weight: .semibold))
                        .foregroundColor(DesignSystem.Colors.textPrimary)
                    
                    Text("White background with gradient stroke")
                        .font(.system(size: 14))
                        .foregroundColor(DesignSystem.Colors.textSecondary)
                }
                .frame(maxWidth: .infinity, alignment: .leading)
                .gradientBorderCard()
                .padding(.horizontal, 16)
                
                // Gradient Border Glucose Card
                VStack(alignment: .leading, spacing: 12) {
                    HStack {
                        Text("A1C Estimate")
                            .font(.system(size: 14, weight: .medium))
                            .foregroundColor(DesignSystem.Colors.textSecondary)
                        Spacer()
                        Text("Last 90 days")
                            .font(.system(size: 12))
                            .foregroundColor(DesignSystem.Colors.textTertiary)
                    }
                    
                    HStack(alignment: .firstTextBaseline, spacing: 4) {
                        Text("6.2")
                            .font(.system(size: 42, weight: .bold, design: .rounded))
                            .foregroundColor(DesignSystem.Colors.textPrimary)
                        Text("%")
                            .font(.system(size: 16, weight: .medium))
                            .foregroundColor(DesignSystem.Colors.textSecondary)
                    }
                    
                    HStack(spacing: 6) {
                        Image(systemName: "star.fill")
                            .foregroundColor(.purple)
                        Text("Excellent control")
                            .font(.system(size: 14, weight: .medium))
                            .foregroundColor(.purple)
                    }
                }
                .frame(maxWidth: .infinity, alignment: .leading)
                .gradientBorderCardLarge()
                .padding(.horizontal, 16)
                
                // Row of gradient border metric cards
                HStack(spacing: 12) {
                    MetricCard(title: "TIR", value: "85%", icon: "target", style: .gradientBorder)
                    MetricCard(title: "Avg", value: "128", icon: "chart.line.uptrend.xyaxis", style: .gradientBorder)
                    MetricCard(title: "SD", value: "24", icon: "waveform.path.ecg", style: .gradientBorder)
                }
                .padding(.horizontal, 16)
                
                Spacer(minLength: 40)
            }
            .padding(.top, 20)
        }
        .background(DesignSystem.Colors.appBackground.ignoresSafeArea())
    }
}

// MARK: - Preview Section Header

private struct PreviewSectionHeader: View {
    let title: String
    let subtitle: String
    
    var body: some View {
        VStack(alignment: .leading, spacing: 4) {
            Text(title)
                .font(.system(size: 16, weight: .bold))
                .foregroundColor(DesignSystem.Colors.textPrimary)
            Text(subtitle)
                .font(.system(size: 12))
                .foregroundColor(DesignSystem.Colors.textTertiary)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(.horizontal, 16)
    }
}

// MARK: - Metric Card Component

private struct MetricCard: View {
    enum CardStyle {
        case bevel
        case frosted
        case neumorphic
        case gradientBorder
    }
    
    let title: String
    let value: String
    let icon: String
    var style: CardStyle = .bevel
    
    var body: some View {
        VStack(spacing: 8) {
            Image(systemName: icon)
                .font(.system(size: 20))
                .foregroundColor(DesignSystem.Colors.brandPrimary)
            
            Text(value)
                .font(.system(size: 18, weight: .bold, design: .rounded))
                .foregroundColor(DesignSystem.Colors.textPrimary)
            
            Text(title)
                .font(.system(size: 11, weight: .medium))
                .foregroundColor(DesignSystem.Colors.textSecondary)
        }
        .frame(maxWidth: .infinity)
        .modifier(CardStyleModifier(style: style))
    }
}

// MARK: - Card Style Modifier

private struct CardStyleModifier: ViewModifier {
    let style: MetricCard.CardStyle
    
    func body(content: Content) -> some View {
        switch style {
        case .bevel:
            content.bevelCard()
        case .frosted:
            content.frostedGlassCard()
        case .neumorphic:
            content.neumorphicCard()
        case .gradientBorder:
            content.gradientBorderCard()
        }
    }
}

#Preview {
    BevelCardPreview()
}

#Preview("Dark Mode") {
    BevelCardPreview()
        .preferredColorScheme(.dark)
}
