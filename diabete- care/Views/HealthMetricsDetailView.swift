//
//  HealthMetricsDetailView.swift
//  diabete- care
//
//  My Health Metrics Detail View - Complete List of All Metrics
//

import SwiftUI

struct HealthMetricsDetailView: View {
    var body: some View {
        ScrollView {
            VStack(spacing: DesignSystem.Spacing.xxl) {
                // Hero Insight Card
                HealthMetricsInsightCard()
                    .padding(.horizontal, DesignSystem.Spacing.md)
                    .padding(.top, DesignSystem.Spacing.md)
                
                // All Metrics Section
                VStack(spacing: DesignSystem.Spacing.md) {
                    // Section Header with List View Toggle
                    HStack {
                        Text("All Metrics")
                            .font(DesignSystem.Typography.body)
                            .fontWeight(.bold)
                            .foregroundColor(DesignSystem.Colors.primary)
                        
                        Spacer()
                        
                        NavigationLink {
                            ManageHealthMetricsView()
                        } label: {
                            HStack(spacing: 6) {
                                Image(systemName: "list.bullet")
                                    .font(.system(size: 12, weight: .medium))
                                    .foregroundColor(DesignSystem.Colors.brandPrimary) // Brand/50
                                
                                Text("List View")
                                    .font(.system(size: 14, weight: .medium))
                                    .foregroundColor(DesignSystem.Colors.gray80) // Gray/80
                                
                                Image(systemName: "square.grid.2x2")
                                    .font(.system(size: 12, weight: .medium))
                                    .foregroundColor(DesignSystem.Colors.gray60) // Gray/60
                            }
                        }
                    }
                    .padding(.horizontal, DesignSystem.Spacing.md)
                    
                    // Health Metrics Cards List
                    VStack(spacing: DesignSystem.Spacing.sm) {
                        // Weight Card (same as HomeView)
                        HealthMetricCard(
                            icon: "scalemass.fill",
                            title: "Weight",
                            value: "70.00",
                            unit: "kg",
                            status: "Stable weight",
                            trend: .stable,
                            showWeeklyBars: true
                        )
                        
                        // Blood Pressure Card
                        HealthMetricCard(
                            icon: "heart.fill",
                            title: "Blood Pressure",
                            value: "128/80",
                            unit: "mmHg",
                            status: "Stable Range",
                            trend: .stable,
                            showWeeklyBars: true,
                            barColor: .purple
                        )
                        
                        // Heart Rate Card
                        HealthMetricCard(
                            icon: "heart.circle.fill",
                            title: "Heart Rate",
                            value: "72",
                            unit: "bpm",
                            status: "Resting Rate",
                            trend: .positive,
                            showLineChart: true
                        )
                        
                        // Sleep Card
                        SleepMetricCard()
                        
                        // Nutrition Card
                        NutritionMetricCard()
                        
                        // Steps Card
                        NavigationLink {
                            StepsDetailView()
                        } label: {
                        StepsMetricCard()
                        }
                        .buttonStyle(.plain)
                        
                        // Hydration Card
                        HydrationMetricCard()
                    }
                    .padding(.horizontal, DesignSystem.Spacing.md)
                }
                
                // Privacy Notice
                VStack(spacing: DesignSystem.Spacing.md) {
                    Image(systemName: "lock.fill")
                        .font(.system(size: 20))
                        .foregroundColor(DesignSystem.Colors.gray40) // Gray/40
                    
                    Text("At nightingale health, your health metrics data is owned by you and only you. We never share these data with anyone.")
                        .font(.system(size: 14, weight: .regular))
                        .foregroundColor(DesignSystem.Colors.gray60) // Gray/60
                        .multilineTextAlignment(.center)
                        .lineSpacing(4)
                        .padding(.horizontal, DesignSystem.Spacing.md)
                }
                .padding(.bottom, DesignSystem.Spacing.xxl)
            }
        }
        .background(DesignSystem.Colors.appBackground)
        .navigationTitle("My Health Metrics")
        .navigationBarTitleDisplayMode(.large)
    }
}

// MARK: - Health Metrics Insight Card

struct HealthMetricsInsightCard: View {
    var body: some View {
        HStack(spacing: DesignSystem.Spacing.md) {
            VStack(alignment: .leading, spacing: DesignSystem.Spacing.md) {
                Text("See your health metric insights")
                    .font(.system(size: 16, weight: .semibold))
                    .foregroundColor(DesignSystem.Colors.gray80) // Gray/80
                    .lineSpacing(2)
                
                HStack(spacing: 8) {
                    Text("See Insight")
                        .font(.system(size: 14, weight: .semibold))
                        .foregroundColor(DesignSystem.Colors.brandPrimary) // Brand/50
                    
                    Image(systemName: "arrow.right")
                        .font(.system(size: 10, weight: .semibold))
                        .foregroundColor(DesignSystem.Colors.brandPrimary) // Brand/50
                }
            }
            
            Spacer()
            
            // Pie Chart Illustration
            ZStack {
                // Yellow segment
                Circle()
                    .trim(from: 0, to: 0.25)
                    .stroke(DesignSystem.Colors.warning, lineWidth: 24)
                    .frame(width: 80, height: 80)
                    .rotationEffect(.degrees(-90))
                
                // Green segment
                Circle()
                    .trim(from: 0, to: 0.25)
                    .stroke(DesignSystem.Colors.glucoseInRange, lineWidth: 24)
                    .frame(width: 80, height: 80)
                    .rotationEffect(.degrees(0))
                
                // Pink segment
                Circle()
                    .trim(from: 0, to: 0.25)
                    .stroke(DesignSystem.Colors.destructive, lineWidth: 24)
                    .frame(width: 80, height: 80)
                    .rotationEffect(.degrees(90))
                
                // Blue segment
                Circle()
                    .trim(from: 0, to: 0.25)
                    .stroke(DesignSystem.Colors.blue, lineWidth: 24)
                    .frame(width: 80, height: 80)
                    .rotationEffect(.degrees(180))
            }
            .frame(width: 96, height: 96)
        }
        .padding(DesignSystem.Spacing.md)
        .background(Color(light: Color(red: 0.941, green: 0.992, blue: 0.984), dark: Color(red: 0.03, green: 0.2, blue: 0.18))) // Brand/5
        .overlay(
            RoundedRectangle(cornerRadius: 24)
                .stroke(DesignSystem.Colors.brandPrimary, lineWidth: 1) // Brand/50
        )
        .cornerRadius(24)
    }
}

// MARK: - Sleep Metric Card

struct SleepMetricCard: View {
    private let weeklyData = [
        (day: "M", status: true),
        (day: "T", status: false),
        (day: "W", status: true),
        (day: "T", status: true),
        (day: "F", status: false),
        (day: "S", status: false),
        (day: "S", status: true)
    ]
    
    var body: some View {
        VStack(alignment: .leading, spacing: DesignSystem.Spacing.lg) {
            // Header
            HStack {
                HStack(spacing: 6) {
                    Image(systemName: "moon.zzz.fill")
                        .font(.system(size: 16))
                        .foregroundColor(DesignSystem.Colors.indigo)
                    
                    Text("Sleep")
                        .font(.system(size: 16, weight: .semibold))
                        .foregroundColor(DesignSystem.Colors.gray80) // Gray/80
                }
                
                Spacer()
                
                HStack(spacing: 4) {
                    Text("Today")
                        .font(.system(size: 14, weight: .regular))
                        .foregroundColor(DesignSystem.Colors.gray60) // Gray/60
                    
                    Image(systemName: "chevron.right")
                        .font(.system(size: 14))
                        .foregroundColor(DesignSystem.Colors.gray60) // Gray/60
                }
            }
            
            // Value and Weekly Status
            HStack(spacing: DesignSystem.Spacing.md) {
                VStack(alignment: .leading, spacing: 4) {
                    HStack(alignment: .bottom, spacing: 2) {
                        Text("3.57")
                            .font(.system(size: 24, weight: .bold))
                            .foregroundColor(DesignSystem.Colors.gray80) // Gray/80
                        
                        Text("hr")
                            .font(.system(size: 16, weight: .medium))
                            .foregroundColor(DesignSystem.Colors.gray80) // Gray/80
                            .padding(.bottom, 2)
                    }
                    
                    Text("Insomniac")
                        .font(.system(size: 14, weight: .regular))
                        .foregroundColor(DesignSystem.Colors.gray60) // Gray/60
                }
                
                Spacer()
                
                // Weekly status indicators
                HStack(spacing: 12) {
                    ForEach(Array(weeklyData.enumerated()), id: \.offset) { index, data in
                        VStack(spacing: 4) {
                            ZStack {
                                Circle()
                                    .fill(data.status ? DesignSystem.Colors.success.opacity(0.2) : DesignSystem.Colors.destructive.opacity(0.2))
                                    .frame(width: 16, height: 16)
                                
                                Image(systemName: data.status ? "checkmark" : "xmark")
                                    .font(.system(size: 6, weight: .bold))
                                    .foregroundColor(data.status ? DesignSystem.Colors.success : DesignSystem.Colors.destructive)
                            }
                            
                            Text(data.day)
                                .font(.system(size: 10, weight: .regular))
                                .foregroundColor(DesignSystem.Colors.gray60) // Gray/60
                        }
                    }
                }
            }
        }
        .bevelCardLarge()
    }
}

// MARK: - Nutrition Metric Card

struct NutritionMetricCard: View {
    private let weeklyData = [
        [true, true, true],    // M
        [false, false, true],  // T
        [false, true, true],   // W
        [true, true, false],   // T
        [false, false, false], // F
        [true, false, false],  // S
        [true, true, false]    // S
    ]
    
    var body: some View {
        VStack(alignment: .leading, spacing: DesignSystem.Spacing.lg) {
            // Header
            HStack {
                HStack(spacing: 6) {
                    Image(systemName: "leaf.fill")
                        .font(.system(size: 16))
                        .foregroundColor(DesignSystem.Colors.success) // Success/50
                    
                    Text("Nutrition")
                        .font(.system(size: 16, weight: .semibold))
                        .foregroundColor(DesignSystem.Colors.gray80) // Gray/80
                }
                
                Spacer()
                
                HStack(spacing: 4) {
                    Text("Today")
                        .font(.system(size: 14, weight: .regular))
                        .foregroundColor(DesignSystem.Colors.gray60) // Gray/60
                    
                    Image(systemName: "chevron.right")
                        .font(.system(size: 14))
                        .foregroundColor(DesignSystem.Colors.gray60) // Gray/60
                }
            }
            
            // Value and Weekly Dots
            HStack(spacing: DesignSystem.Spacing.md) {
                VStack(alignment: .leading, spacing: 4) {
                    HStack(alignment: .bottom, spacing: 2) {
                        Text("998")
                            .font(.system(size: 24, weight: .bold))
                            .foregroundColor(DesignSystem.Colors.gray80) // Gray/80
                        
                        Text("kcal")
                            .font(.system(size: 16, weight: .medium))
                            .foregroundColor(DesignSystem.Colors.gray80) // Gray/80
                            .padding(.bottom, 2)
                    }
                    
                    Text("On Track")
                        .font(.system(size: 14, weight: .regular))
                        .foregroundColor(DesignSystem.Colors.gray60) // Gray/60
                }
                
                Spacer()
                
                // Weekly dots (3 levels)
                HStack(spacing: 12) {
                    ForEach(0..<7) { dayIndex in
                        VStack(spacing: 4) {
                            VStack(spacing: 8) {
                                ForEach(0..<3) { levelIndex in
                                    let isActive = weeklyData[dayIndex][levelIndex]
                                    let activeColor: Color = {
                                        if levelIndex == 0 {
                                            return Color(red: 0.74, green: 0.97, blue: 0.82) // Success/20
                                        } else if levelIndex == 1 {
                                            return DesignSystem.Colors.success // Success/50
                                        } else {
                                            return Color(red: 0.02, green: 0.47, blue: 0.34) // Success/70
                                        }
                                    }()
                                    let inactiveColor = DesignSystem.Colors.gray30 // Gray/30
                                    
                                    Circle()
                                        .fill(isActive ? activeColor : inactiveColor)
                                        .frame(width: 8, height: 8)
                                }
                            }
                            
                            Text(["M", "T", "W", "T", "F", "S", "S"][dayIndex])
                                .font(.system(size: 10, weight: .regular))
                                .foregroundColor(DesignSystem.Colors.gray60) // Gray/60
                        }
                    }
                }
            }
        }
        .bevelCardLarge()
    }
}

// MARK: - Steps Metric Card

struct StepsMetricCard: View {
    private var stepsProgress: [Double] {
        [0.5, 0.32, 0.75, 0.92, 0.4, 0.225, 0.4]
    }
    
    var body: some View {
        VStack(alignment: .leading, spacing: DesignSystem.Spacing.lg) {
            // Header
            HStack {
                HStack(spacing: 6) {
                    Image(systemName: "figure.walk")
                        .font(.system(size: 16))
                        .foregroundColor(DesignSystem.Colors.gray60) // Gray/60
                    
                    Text("Steps")
                        .font(.system(size: 16, weight: .semibold))
                        .foregroundColor(DesignSystem.Colors.gray80) // Gray/80
                }
                
                Spacer()
                
                HStack(spacing: 4) {
                    Text("Today")
                        .font(.system(size: 14, weight: .regular))
                        .foregroundColor(DesignSystem.Colors.gray60) // Gray/60
                    
                    Image(systemName: "chevron.right")
                        .font(.system(size: 14))
                        .foregroundColor(DesignSystem.Colors.gray60) // Gray/60
                }
            }
            
            // Value and Weekly Progress
            HStack(spacing: DesignSystem.Spacing.md) {
                VStack(alignment: .leading, spacing: 4) {
                    HStack(alignment: .bottom, spacing: 2) {
                        Text("2,158")
                            .font(.system(size: 24, weight: .bold))
                            .foregroundColor(DesignSystem.Colors.gray80) // Gray/80
                        
                        Text("steps")
                            .font(.system(size: 16, weight: .medium))
                            .foregroundColor(DesignSystem.Colors.gray80) // Gray/80
                            .padding(.bottom, 2)
                    }
                    
                    Text("On Track")
                        .font(.system(size: 14, weight: .regular))
                        .foregroundColor(DesignSystem.Colors.gray60) // Gray/60
                }
                
                Spacer()
                
                // Weekly progress bars
                HStack(spacing: 8) {
                    ForEach(Array(zip(["M", "T", "W", "T", "F", "S", "S"], 0..<7)), id: \.1) { day, index in
                        VStack(spacing: 4) {
                            GeometryReader { geometry in
                                ZStack(alignment: .leading) {
                                    RoundedRectangle(cornerRadius: 4)
                                        .fill(DesignSystem.Colors.gray20) // Gray/20
                                        .frame(height: 8)
                                    
                                    RoundedRectangle(cornerRadius: 4)
                                        .fill(Color(red: 0.38, green: 0.42, blue: 0.47)) // Gray/60
                                        .frame(width: geometry.size.width * stepsProgress[index], height: 8)
                                }
                            }
                            .frame(width: 40, height: 8)
                            .rotationEffect(.degrees(-90))
                            .frame(width: 8, height: 40)
                            
                            Text(day)
                                .font(.system(size: 10, weight: .regular))
                                .foregroundColor(DesignSystem.Colors.gray60) // Gray/60
                        }
                        .frame(width: 12)
                    }
                }
            }
        }
        .bevelCardLarge()
    }
}

// MARK: - Hydration Metric Card

struct HydrationMetricCard: View {
    private let weeklyHeights: [CGFloat] = [40, 27, 21, 30, 35, 40, 24]
    
    var body: some View {
        VStack(alignment: .leading, spacing: DesignSystem.Spacing.lg) {
            // Header
            HStack {
                HStack(spacing: 6) {
                    Image(systemName: "drop.fill")
                        .font(.system(size: 16))
                        .foregroundColor(Color(red: 0.23, green: 0.51, blue: 0.96)) // Blue/50
                    
                    Text("Hydration")
                        .font(.system(size: 16, weight: .semibold))
                        .foregroundColor(DesignSystem.Colors.gray80) // Gray/80
                }
                
                Spacer()
                
                HStack(spacing: 4) {
                    Text("Today")
                        .font(.system(size: 14, weight: .regular))
                        .foregroundColor(DesignSystem.Colors.gray60) // Gray/60
                    
                    Image(systemName: "chevron.right")
                        .font(.system(size: 14))
                        .foregroundColor(DesignSystem.Colors.gray60) // Gray/60
                }
            }
            
            // Value and Weekly Stacked Bars
            HStack(spacing: DesignSystem.Spacing.md) {
                VStack(alignment: .leading, spacing: 4) {
                    HStack(alignment: .bottom, spacing: 2) {
                        Text("1,285")
                            .font(.system(size: 24, weight: .bold))
                            .foregroundColor(DesignSystem.Colors.gray80) // Gray/80
                        
                        Text("ml")
                            .font(.system(size: 16, weight: .medium))
                            .foregroundColor(DesignSystem.Colors.gray80) // Gray/80
                            .padding(.bottom, 2)
                    }
                    
                    Text("On Track")
                        .font(.system(size: 14, weight: .regular))
                        .foregroundColor(DesignSystem.Colors.gray60) // Gray/60
                }
                
                Spacer()
                
                // Weekly stacked bar charts
                HStack(spacing: 8) {
                    ForEach(Array(zip(["M", "T", "W", "T", "F", "S", "S"], 0..<7)), id: \.1) { day, index in
                        VStack(spacing: 4) {
                            VStack(alignment: .center, spacing: 0) {
                                // Top segment (light blue)
                                RoundedRectangle(cornerRadius: 4)
                                    .fill(Color(red: 0.86, green: 0.92, blue: 0.996)) // Blue/10
                                    .frame(width: 8, height: weeklyHeights[index] * 0.29)
                                
                                // Middle segment (medium blue)
                                RoundedRectangle(cornerRadius: 4)
                                    .fill(Color(red: 0.38, green: 0.65, blue: 0.98)) // Blue/40
                                    .frame(width: 8, height: weeklyHeights[index] * 0.33)
                                
                                // Bottom segment (dark blue)
                                RoundedRectangle(cornerRadius: 4)
                                    .fill(Color(red: 0.15, green: 0.39, blue: 0.93)) // Blue/60
                                    .frame(width: 8, height: weeklyHeights[index] * 0.38)
                            }
                            .frame(width: 8, height: 40, alignment: .bottom)
                            
                            Text(day)
                                .font(.system(size: 10, weight: .regular))
                                .foregroundColor(DesignSystem.Colors.gray60) // Gray/60
                        }
                    }
                }
            }
        }
        .bevelCardLarge()
    }
}

#Preview {
    NavigationStack {
        HealthMetricsDetailView()
    }
}
