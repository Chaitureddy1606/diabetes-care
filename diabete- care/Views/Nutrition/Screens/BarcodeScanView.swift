//
//  BarcodeScanView.swift
//  diabete- care
//
//  Barcode Scanning Screen - Based on Nakafit Figma Design
//

import SwiftUI

struct BarcodeScanView: View {
    @State private var isScanning = false
    @State private var flashEnabled = false
    @State private var detectedBarcode: String?
    @State private var showResult = false
    
    let onBarcodeDetected: (String) -> Void
    let onManualEntry: () -> Void
    @Environment(\.dismiss) private var dismiss
    
    var body: some View {
        ZStack {
            // Camera Preview Placeholder
            Color.black
                .ignoresSafeArea()
            
            VStack(spacing: 0) {
                // Top Bar
                HStack {
                    Button(action: { dismiss() }) {
                        Image(systemName: "xmark")
                            .font(.system(size: 20, weight: .medium))
                            .foregroundColor(.white)
                            .frame(width: 44, height: 44)
                    }
                    
                    Spacer()
                    
                    Text("Barcode Scan")
                        .font(NutritionDesign.Typography.headline)
                        .foregroundColor(.white)
                    
                    Spacer()
                    
                    Button(action: { flashEnabled.toggle() }) {
                        Image(systemName: flashEnabled ? "bolt.fill" : "bolt.slash")
                            .font(.system(size: 20))
                            .foregroundColor(flashEnabled ? .yellow : .white)
                            .frame(width: 44, height: 44)
                    }
                }
                .padding(.horizontal, NutritionDesign.Spacing.md)
                .padding(.top, NutritionDesign.Spacing.md)
                
                Spacer()
                
                // Scan Frame
                ZStack {
                    // Barcode frame
                    BarcodeScanFrame(width: 300, height: 120)
                    
                    if isScanning {
                        // Scanning line animation
                        BarcodeScanLine(width: 280)
                    }
                    
                    if !isScanning && detectedBarcode == nil {
                        Image(systemName: "barcode")
                            .font(.system(size: 48))
                            .foregroundColor(.white.opacity(0.3))
                    }
                }
                
                // Instructions
                VStack(spacing: NutritionDesign.Spacing.sm) {
                    Text("Position the barcode within the frame")
                        .font(NutritionDesign.Typography.body)
                        .foregroundColor(.white)
                    
                    Text("The barcode will be scanned automatically")
                        .font(NutritionDesign.Typography.caption1)
                        .foregroundColor(.white.opacity(0.7))
                }
                .multilineTextAlignment(.center)
                .padding(.top, NutritionDesign.Spacing.xl)
                
                Spacer()
                
                // Detected Barcode
                if let barcode = detectedBarcode {
                    VStack(spacing: NutritionDesign.Spacing.sm) {
                        HStack {
                            Image(systemName: "checkmark.circle.fill")
                                .font(.system(size: 20))
                                .foregroundColor(NutritionDesign.Colors.success)
                            
                            Text("Barcode Detected")
                                .font(NutritionDesign.Typography.bodyBold)
                                .foregroundColor(.white)
                        }
                        
                        Text(barcode)
                            .font(.system(size: 14, design: .monospaced))
                            .foregroundColor(.white.opacity(0.7))
                    }
                    .padding(NutritionDesign.Spacing.md)
                    .background(Color.white.opacity(0.1))
                    .cornerRadius(NutritionDesign.Radius.md)
                    .padding(.horizontal, NutritionDesign.Spacing.md)
                    .padding(.bottom, NutritionDesign.Spacing.md)
                }
                
                // Bottom Controls
                VStack(spacing: NutritionDesign.Spacing.md) {
                    // Recent Scans
                    HStack(spacing: NutritionDesign.Spacing.md) {
                        RecentScanButton(label: "Gelled", icon: "carrot") {
                            onBarcodeDetected("5901234123457")
                        }
                        
                        RecentScanButton(label: "Protein", icon: "bolt.fill") {
                            onBarcodeDetected("4006381333931")
                        }
                        
                        RecentScanButton(label: "Oatmeal", icon: "leaf.fill") {
                            onBarcodeDetected("8710398514831")
                        }
                    }
                    
                    // Action Buttons
                    HStack(spacing: NutritionDesign.Spacing.xl) {
                        // Manual entry
                        Button(action: onManualEntry) {
                            VStack(spacing: 4) {
                                Image(systemName: "keyboard")
                                    .font(.system(size: 24))
                                Text("Manual")
                                    .font(NutritionDesign.Typography.caption2)
                            }
                            .foregroundColor(.white)
                        }
                        
                        // Scan button
                        Button(action: simulateScan) {
                            ZStack {
                                Circle()
                                    .stroke(Color.white, lineWidth: 4)
                                    .frame(width: 80, height: 80)
                                
                                Circle()
                                    .fill(isScanning ? NutritionDesign.Colors.primary : Color.white)
                                    .frame(width: 64, height: 64)
                                
                                Image(systemName: "barcode.viewfinder")
                                    .font(.system(size: 28))
                                    .foregroundColor(isScanning ? .white : .black)
                            }
                        }
                        .disabled(isScanning)
                        
                        // History
                        Button(action: {}) {
                            VStack(spacing: 4) {
                                Image(systemName: "clock.arrow.circlepath")
                                    .font(.system(size: 24))
                                Text("History")
                                    .font(NutritionDesign.Typography.caption2)
                            }
                            .foregroundColor(.white)
                        }
                    }
                }
                .padding(.bottom, NutritionDesign.Spacing.xxl)
            }
        }
        .navigationBarHidden(true)
    }
    
    private func simulateScan() {
        isScanning = true
        detectedBarcode = nil
        
        // Simulate scanning delay
        DispatchQueue.main.asyncAfter(deadline: .now() + 2.0) {
            withAnimation {
                detectedBarcode = "5901234123457"
                isScanning = false
            }
            
            // Auto-navigate after detection
            DispatchQueue.main.asyncAfter(deadline: .now() + 1.0) {
                onBarcodeDetected(detectedBarcode ?? "")
            }
        }
    }
}

// MARK: - Barcode Scan Frame

struct BarcodeScanFrame: View {
    let width: CGFloat
    let height: CGFloat
    
    var body: some View {
        ZStack {
            // Corner brackets
            VStack {
                HStack {
                    BarcodeCorner(rotation: 0)
                    Spacer()
                    BarcodeCorner(rotation: 90)
                }
                Spacer()
                HStack {
                    BarcodeCorner(rotation: 270)
                    Spacer()
                    BarcodeCorner(rotation: 180)
                }
            }
        }
        .frame(width: width, height: height)
    }
}

struct BarcodeCorner: View {
    let rotation: Double
    
    var body: some View {
        Path { path in
            path.move(to: CGPoint(x: 0, y: 20))
            path.addLine(to: CGPoint(x: 0, y: 6))
            path.addQuadCurve(to: CGPoint(x: 6, y: 0), control: CGPoint(x: 0, y: 0))
            path.addLine(to: CGPoint(x: 40, y: 0))
        }
        .stroke(NutritionDesign.Colors.primary, style: StrokeStyle(lineWidth: 4, lineCap: .round))
        .frame(width: 40, height: 20)
        .rotationEffect(.degrees(rotation))
    }
}

// MARK: - Barcode Scan Line

struct BarcodeScanLine: View {
    let width: CGFloat
    @State private var offset: CGFloat = -50
    
    var body: some View {
        Rectangle()
            .fill(
                LinearGradient(
                    colors: [
                        NutritionDesign.Colors.primary.opacity(0),
                        NutritionDesign.Colors.primary,
                        NutritionDesign.Colors.primary.opacity(0)
                    ],
                    startPoint: .leading,
                    endPoint: .trailing
                )
            )
            .frame(width: width, height: 2)
            .offset(y: offset)
            .onAppear {
                withAnimation(
                    Animation.easeInOut(duration: 1.5)
                        .repeatForever(autoreverses: true)
                ) {
                    offset = 50
                }
            }
    }
}

// MARK: - Recent Scan Button

struct RecentScanButton: View {
    let label: String
    let icon: String
    let action: () -> Void
    
    var body: some View {
        Button(action: action) {
            VStack(spacing: NutritionDesign.Spacing.xs) {
                ZStack {
                    RoundedRectangle(cornerRadius: NutritionDesign.Radius.sm)
                        .fill(Color.white.opacity(0.1))
                        .frame(width: 56, height: 56)
                    
                    Image(systemName: icon)
                        .font(.system(size: 24))
                        .foregroundColor(.white.opacity(0.7))
                }
                
                Text(label)
                    .font(NutritionDesign.Typography.caption2)
                    .foregroundColor(.white.opacity(0.7))
            }
        }
        .buttonStyle(.plain)
    }
}

// MARK: - Barcode Result View

struct BarcodeResultView: View {
    let barcode: String
    let food: FoodItem?
    let onAddToMeal: () -> Void
    let onScanAgain: () -> Void
    let onManualEntry: () -> Void
    
    var body: some View {
        VStack(spacing: NutritionDesign.Spacing.lg) {
            if let food = food {
                // Found product
                VStack(spacing: NutritionDesign.Spacing.md) {
                    Image(systemName: "checkmark.circle.fill")
                        .font(.system(size: 64))
                        .foregroundColor(NutritionDesign.Colors.success)
                    
                    Text("Product Found!")
                        .font(NutritionDesign.Typography.title2)
                        .foregroundColor(NutritionDesign.Colors.textPrimary)
                }
                .padding(.top, NutritionDesign.Spacing.xl)
                
                // Product Card
                VStack(spacing: NutritionDesign.Spacing.md) {
                    FoodImagePlaceholder(size: 120, cornerRadius: NutritionDesign.Radius.lg)
                    
                    Text(food.name)
                        .font(NutritionDesign.Typography.headline)
                        .foregroundColor(NutritionDesign.Colors.textPrimary)
                    
                    if let brand = food.brand {
                        Text(brand)
                            .font(NutritionDesign.Typography.body)
                            .foregroundColor(NutritionDesign.Colors.textSecondary)
                    }
                    
                    HStack(spacing: NutritionDesign.Spacing.xl) {
                        VStack {
                            Text("\(food.calories)")
                                .font(NutritionDesign.Typography.title3)
                                .foregroundColor(NutritionDesign.Colors.calories)
                            Text("kCal")
                                .font(NutritionDesign.Typography.caption2)
                                .foregroundColor(NutritionDesign.Colors.textSecondary)
                        }
                        
                        VStack {
                            Text("\(Int(food.protein))g")
                                .font(NutritionDesign.Typography.title3)
                                .foregroundColor(NutritionDesign.Colors.protein)
                            Text("Protein")
                                .font(NutritionDesign.Typography.caption2)
                                .foregroundColor(NutritionDesign.Colors.textSecondary)
                        }
                        
                        VStack {
                            Text("\(Int(food.carbs))g")
                                .font(NutritionDesign.Typography.title3)
                                .foregroundColor(NutritionDesign.Colors.carbs)
                            Text("Carbs")
                                .font(NutritionDesign.Typography.caption2)
                                .foregroundColor(NutritionDesign.Colors.textSecondary)
                        }
                        
                        VStack {
                            Text("\(Int(food.fat))g")
                                .font(NutritionDesign.Typography.title3)
                                .foregroundColor(NutritionDesign.Colors.fat)
                            Text("Fat")
                                .font(NutritionDesign.Typography.caption2)
                                .foregroundColor(NutritionDesign.Colors.textSecondary)
                        }
                    }
                }
                .bevelCardLarge()
                .padding(.horizontal, NutritionDesign.Spacing.md)
                
                Spacer()
                
                // Action buttons
                VStack(spacing: NutritionDesign.Spacing.sm) {
                    NutritionPrimaryButton("Add to Meal", icon: "plus") {
                        onAddToMeal()
                    }
                    
                    NutritionSecondaryButton("Scan Another", icon: "barcode.viewfinder") {
                        onScanAgain()
                    }
                }
                .padding(.horizontal, NutritionDesign.Spacing.md)
                .padding(.bottom, NutritionDesign.Spacing.lg)
                
            } else {
                // Product not found
                VStack(spacing: NutritionDesign.Spacing.md) {
                    Image(systemName: "questionmark.circle")
                        .font(.system(size: 64))
                        .foregroundColor(NutritionDesign.Colors.warning)
                    
                    Text("Product Not Found")
                        .font(NutritionDesign.Typography.title2)
                        .foregroundColor(NutritionDesign.Colors.textPrimary)
                    
                    Text("We couldn't find this product in our database")
                        .font(NutritionDesign.Typography.body)
                        .foregroundColor(NutritionDesign.Colors.textSecondary)
                        .multilineTextAlignment(.center)
                    
                    Text("Barcode: \(barcode)")
                        .font(.system(size: 12, design: .monospaced))
                        .foregroundColor(NutritionDesign.Colors.textTertiary)
                }
                .padding(.top, NutritionDesign.Spacing.xxl)
                
                Spacer()
                
                // Action buttons
                VStack(spacing: NutritionDesign.Spacing.sm) {
                    NutritionPrimaryButton("Add Manually", icon: "square.and.pencil") {
                        onManualEntry()
                    }
                    
                    NutritionSecondaryButton("Scan Again", icon: "barcode.viewfinder") {
                        onScanAgain()
                    }
                }
                .padding(.horizontal, NutritionDesign.Spacing.md)
                .padding(.bottom, NutritionDesign.Spacing.lg)
            }
        }
        .background(NutritionDesign.Colors.background)
        .navigationTitle("Scan Result")
        .navigationBarTitleDisplayMode(.inline)
    }
}
