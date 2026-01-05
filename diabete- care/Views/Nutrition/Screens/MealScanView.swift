//
//  MealScanView.swift
//  diabete- care
//
//  Meal Scanning Screen - Based on Nakafit Figma Design
//

import SwiftUI

struct MealScanView: View {
    @State private var isScanning = false
    @State private var scanProgress: Double = 0
    @State private var detectedItems: [String] = []
    
    let onScanComplete: ([String]) -> Void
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
                    
                    Text("Meal Scan")
                        .font(NutritionDesign.Typography.headline)
                        .foregroundColor(.white)
                    
                    Spacer()
                    
                    Button(action: {}) {
                        Image(systemName: "questionmark.circle")
                            .font(.system(size: 20))
                            .foregroundColor(.white)
                            .frame(width: 44, height: 44)
                    }
                }
                .padding(.horizontal, NutritionDesign.Spacing.md)
                .padding(.top, NutritionDesign.Spacing.md)
                
                Spacer()
                
                // Scan Frame
                ZStack {
                    // Frame corners
                    ScanFrameOverlay(size: 280)
                    
                    if isScanning {
                        // Scanning animation
                        VStack {
                            ScanLineView()
                        }
                        .frame(width: 260, height: 260)
                        .clipShape(RoundedRectangle(cornerRadius: NutritionDesign.Radius.md))
                    }
                    
                    // Food placeholder
                    if !isScanning {
                        VStack(spacing: NutritionDesign.Spacing.md) {
                            Image(systemName: "fork.knife.circle")
                                .font(.system(size: 64))
                                .foregroundColor(.white.opacity(0.3))
                            
                            Text("Position your meal in the frame")
                                .font(NutritionDesign.Typography.body)
                                .foregroundColor(.white.opacity(0.7))
                        }
                    }
                }
                .frame(width: 280, height: 280)
                
                // Instructions
                Text("Tap the button to identify items in your meal")
                    .font(NutritionDesign.Typography.caption1)
                    .foregroundColor(.white.opacity(0.7))
                    .multilineTextAlignment(.center)
                    .padding(.top, NutritionDesign.Spacing.xl)
                
                Spacer()
                
                // Detected Items
                if !detectedItems.isEmpty {
                    VStack(spacing: NutritionDesign.Spacing.sm) {
                        Text("Detected Items")
                            .font(NutritionDesign.Typography.footnoteBold)
                            .foregroundColor(.white)
                        
                        ScrollView(.horizontal, showsIndicators: false) {
                            HStack(spacing: NutritionDesign.Spacing.xs) {
                                ForEach(detectedItems, id: \.self) { item in
                                    Text(item)
                                        .font(NutritionDesign.Typography.caption1)
                                        .foregroundColor(.white)
                                        .padding(.horizontal, 12)
                                        .padding(.vertical, 6)
                                        .background(NutritionDesign.Colors.primary)
                                        .cornerRadius(NutritionDesign.Radius.full)
                                }
                            }
                            .padding(.horizontal, NutritionDesign.Spacing.md)
                        }
                    }
                    .padding(.bottom, NutritionDesign.Spacing.md)
                }
                
                // Bottom Controls
                VStack(spacing: NutritionDesign.Spacing.md) {
                    // Scan Progress
                    if isScanning {
                        VStack(spacing: NutritionDesign.Spacing.xs) {
                            ProgressView(value: scanProgress)
                                .progressViewStyle(LinearProgressViewStyle(tint: NutritionDesign.Colors.primary))
                            
                            Text("Analyzing... \(Int(scanProgress * 100))%")
                                .font(NutritionDesign.Typography.caption1)
                                .foregroundColor(.white.opacity(0.7))
                        }
                        .padding(.horizontal, NutritionDesign.Spacing.xl)
                    }
                    
                    // Capture Button
                    HStack(spacing: NutritionDesign.Spacing.xl) {
                        // Manual entry
                        Button(action: onManualEntry) {
                            VStack(spacing: 4) {
                                Image(systemName: "square.and.pencil")
                                    .font(.system(size: 24))
                                Text("Manual")
                                    .font(NutritionDesign.Typography.caption2)
                            }
                            .foregroundColor(.white)
                        }
                        
                        // Scan button
                        Button(action: startScan) {
                            ZStack {
                                Circle()
                                    .stroke(Color.white, lineWidth: 4)
                                    .frame(width: 80, height: 80)
                                
                                Circle()
                                    .fill(isScanning ? NutritionDesign.Colors.primary : Color.white)
                                    .frame(width: 64, height: 64)
                                
                                if isScanning {
                                    ProgressView()
                                        .progressViewStyle(CircularProgressViewStyle(tint: .white))
                                }
                            }
                        }
                        .disabled(isScanning)
                        
                        // Gallery
                        Button(action: {}) {
                            VStack(spacing: 4) {
                                Image(systemName: "photo.on.rectangle")
                                    .font(.system(size: 24))
                                Text("Gallery")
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
    
    private func startScan() {
        isScanning = true
        scanProgress = 0
        detectedItems = []
        
        // Simulate scanning progress
        Timer.scheduledTimer(withTimeInterval: 0.1, repeats: true) { timer in
            scanProgress += 0.05
            
            // Add detected items at various progress points
            if scanProgress > 0.3 && detectedItems.count == 0 {
                detectedItems.append("Grilled Chicken")
            }
            if scanProgress > 0.5 && detectedItems.count == 1 {
                detectedItems.append("Broccoli")
            }
            if scanProgress > 0.7 && detectedItems.count == 2 {
                detectedItems.append("Rice")
            }
            
            if scanProgress >= 1.0 {
                timer.invalidate()
                isScanning = false
                
                DispatchQueue.main.asyncAfter(deadline: .now() + 0.5) {
                    onScanComplete(detectedItems)
                }
            }
        }
    }
}

// MARK: - Scan Line View

struct ScanLineView: View {
    @State private var offset: CGFloat = -130
    
    var body: some View {
        Rectangle()
            .fill(
                LinearGradient(
                    colors: [
                        NutritionDesign.Colors.primary.opacity(0),
                        NutritionDesign.Colors.primary.opacity(0.8),
                        NutritionDesign.Colors.primary.opacity(0)
                    ],
                    startPoint: .leading,
                    endPoint: .trailing
                )
            )
            .frame(height: 2)
            .offset(y: offset)
            .onAppear {
                withAnimation(
                    Animation.easeInOut(duration: 2)
                        .repeatForever(autoreverses: true)
                ) {
                    offset = 130
                }
            }
    }
}

// MARK: - Meal Scan Result View

struct MealScanResultView: View {
    let detectedItems: [String]
    let onConfirm: () -> Void
    let onRetry: () -> Void
    let onAddMore: () -> Void
    
    @State private var selectedItems: Set<String>
    
    init(detectedItems: [String], onConfirm: @escaping () -> Void, onRetry: @escaping () -> Void, onAddMore: @escaping () -> Void) {
        self.detectedItems = detectedItems
        self.onConfirm = onConfirm
        self.onRetry = onRetry
        self.onAddMore = onAddMore
        self._selectedItems = State(initialValue: Set(detectedItems))
    }
    
    var body: some View {
        VStack(spacing: NutritionDesign.Spacing.lg) {
            // Header
            VStack(spacing: NutritionDesign.Spacing.sm) {
                Image(systemName: "checkmark.circle.fill")
                    .font(.system(size: 64))
                    .foregroundColor(NutritionDesign.Colors.success)
                
                Text("Meal Identified!")
                    .font(NutritionDesign.Typography.title2)
                    .foregroundColor(NutritionDesign.Colors.textPrimary)
                
                Text("We found \(detectedItems.count) items in your meal")
                    .font(NutritionDesign.Typography.body)
                    .foregroundColor(NutritionDesign.Colors.textSecondary)
            }
            .padding(.top, NutritionDesign.Spacing.xl)
            
            // Detected Items List
            VStack(spacing: NutritionDesign.Spacing.sm) {
                ForEach(detectedItems, id: \.self) { item in
                    DetectedItemRow(
                        name: item,
                        isSelected: selectedItems.contains(item)
                    ) {
                        if selectedItems.contains(item) {
                            selectedItems.remove(item)
                        } else {
                            selectedItems.insert(item)
                        }
                    }
                }
            }
            .padding(.horizontal, NutritionDesign.Spacing.md)
            
            // Add more button
            Button(action: onAddMore) {
                HStack {
                    Image(systemName: "plus.circle")
                    Text("Add More Items")
                }
                .font(NutritionDesign.Typography.bodyBold)
                .foregroundColor(NutritionDesign.Colors.primary)
            }
            
            Spacer()
            
            // Action Buttons
            VStack(spacing: NutritionDesign.Spacing.sm) {
                NutritionPrimaryButton("Confirm & Add to Meal") {
                    onConfirm()
                }
                
                NutritionSecondaryButton("Scan Again", icon: "camera") {
                    onRetry()
                }
            }
            .padding(.horizontal, NutritionDesign.Spacing.md)
            .padding(.bottom, NutritionDesign.Spacing.lg)
        }
        .background(NutritionDesign.Colors.background)
        .navigationTitle("Scan Result")
        .navigationBarTitleDisplayMode(.inline)
    }
}

// MARK: - Detected Item Row

struct DetectedItemRow: View {
    let name: String
    let isSelected: Bool
    let onToggle: () -> Void
    
    var body: some View {
        Button(action: onToggle) {
            HStack(spacing: NutritionDesign.Spacing.md) {
                FoodImagePlaceholder(size: 48, cornerRadius: NutritionDesign.Radius.sm)
                
                VStack(alignment: .leading, spacing: 4) {
                    Text(name)
                        .font(NutritionDesign.Typography.bodyBold)
                        .foregroundColor(NutritionDesign.Colors.textPrimary)
                    
                    Text("Estimated: 150 kCal")
                        .font(NutritionDesign.Typography.caption1)
                        .foregroundColor(NutritionDesign.Colors.textSecondary)
                }
                
                Spacer()
                
                Image(systemName: isSelected ? "checkmark.circle.fill" : "circle")
                    .font(.system(size: 24))
                    .foregroundColor(isSelected ? NutritionDesign.Colors.primary : NutritionDesign.Colors.border)
            }
            .padding(NutritionDesign.Spacing.md)
            .background(NutritionDesign.Colors.cardBackground)
            .cornerRadius(NutritionDesign.Radius.md)
            .overlay(
                RoundedRectangle(cornerRadius: NutritionDesign.Radius.md)
                    .stroke(isSelected ? NutritionDesign.Colors.primary : Color.clear, lineWidth: 2)
            )
        }
        .buttonStyle(.plain)
    }
}
