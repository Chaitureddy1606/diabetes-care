import SwiftUI
import UIKit
import SwiftData

struct ContentView: View {
    @State private var selectedTab = 0

    var body: some View {
        TabView(selection: $selectedTab) {
            HomeView()
                .tabItem {
                    Label("Home", systemImage: DesignSystem.Icons.home)
                }
                .tag(0)
            
            FoodView()
                .tabItem {
                    Label("Food", systemImage: DesignSystem.Icons.food)
                }
                .tag(1)
            
            GlucoseView()
                .tabItem {
                    Label("Glucose", systemImage: DesignSystem.Icons.glucose)
                }
                .tag(2)
            
            MedicationView()
                .tabItem {
                    Label("Meds", systemImage: "pills.fill")
                }
                .tag(3)
        }
        .tint(DesignSystem.Colors.accent)
        .onAppear {
            configureTabBarLiquidGlassAppearance()
        }
    }
// MARK: - iOS 26 Liquid Glass Tab Bar Configuration
    // Exact App Store implementation following Apple HIG for iOS 26
    // Liquid Glass design: translucent, floating tab bar with dynamic blur
    
    private func configureTabBarLiquidGlassAppearance() {
        // MARK: - Standard Appearance Configuration
        
        let standardAppearance = UITabBarAppearance()
        
        // Configure with transparent background for true liquid glass effect
        // This creates the floating, translucent appearance seen in App Store
        standardAppearance.configureWithTransparentBackground()
        
        // iOS 26 Liquid Glass Blur Effect
        // System ultra thin material provides the authentic liquid glass look
        // This dynamically reflects and refracts underlying content
        standardAppearance.backgroundEffect = UIBlurEffect(style: .systemUltraThinMaterial)
        
        // Clear background color for maximum translucency
        // Liquid glass should appear to float above content
        standardAppearance.backgroundColor = UIColor.clear
        
        // MARK: - Shadow Configuration (iOS 26 Enhanced)
        // Subtle shadow for depth and separation from content
        standardAppearance.shadowColor = UIColor.black.withAlphaComponent(0.1)
        standardAppearance.shadowImage = UIImage()
        
        // MARK: - Selected Item Styling (iOS 26 App Store Style)
        // Blue accent color with semibold weight for selected state
        
        standardAppearance.stackedLayoutAppearance.selected.iconColor = UIColor.systemBlue
        standardAppearance.stackedLayoutAppearance.selected.titleTextAttributes = [
            .foregroundColor: UIColor.systemBlue,
            .font: UIFont.systemFont(ofSize: 10, weight: .semibold)
        ]
        
        // MARK: - Normal Item Styling (iOS 26 App Store Style)
        // Secondary label with medium weight for unselected items
        
        standardAppearance.stackedLayoutAppearance.normal.iconColor = UIColor.secondaryLabel
        standardAppearance.stackedLayoutAppearance.normal.titleTextAttributes = [
            .foregroundColor: UIColor.secondaryLabel,
            .font: UIFont.systemFont(ofSize: 10, weight: .medium)
        ]
        
        // MARK: - Scroll Edge Appearance Configuration
        // Same configuration for when content scrolls behind tab bar
        
        let scrollEdgeAppearance = UITabBarAppearance()
        scrollEdgeAppearance.configureWithTransparentBackground()
        scrollEdgeAppearance.backgroundEffect = UIBlurEffect(style: .systemUltraThinMaterial)
        scrollEdgeAppearance.backgroundColor = UIColor.clear
        scrollEdgeAppearance.shadowColor = UIColor.black.withAlphaComponent(0.1)
        scrollEdgeAppearance.shadowImage = UIImage()
        
        scrollEdgeAppearance.stackedLayoutAppearance.selected.iconColor = UIColor.systemBlue
        scrollEdgeAppearance.stackedLayoutAppearance.selected.titleTextAttributes = [
            .foregroundColor: UIColor.systemBlue,
            .font: UIFont.systemFont(ofSize: 10, weight: .semibold)
        ]
        
        scrollEdgeAppearance.stackedLayoutAppearance.normal.iconColor = UIColor.secondaryLabel
        scrollEdgeAppearance.stackedLayoutAppearance.normal.titleTextAttributes = [
            .foregroundColor: UIColor.secondaryLabel,
            .font: UIFont.systemFont(ofSize: 10, weight: .medium)
        ]
        
        // MARK: - Apply Appearances (iOS 26 App Store Style)
        // Apply configurations to tab bar appearance proxy
        
        UITabBar.appearance().standardAppearance = standardAppearance
        UITabBar.appearance().scrollEdgeAppearance = scrollEdgeAppearance
        
        // MARK: - Additional iOS 26 Liquid Glass Enhancements
        // Ensure translucency and proper floating behavior
        
        UITabBar.appearance().isTranslucent = true
        
        // Remove any default styling that conflicts with liquid glass
        UITabBar.appearance().barTintColor = UIColor.clear
        UITabBar.appearance().shadowImage = UIImage()
        UITabBar.appearance().backgroundImage = UIImage()
        UITabBar.appearance().clipsToBounds = false
        
        // Ensure tab bar floats above content
        UITabBar.appearance().layer.masksToBounds = false
    }
}

#Preview {
    ContentView()
}
