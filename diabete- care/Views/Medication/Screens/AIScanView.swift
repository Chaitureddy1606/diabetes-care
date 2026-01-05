//
//  AIScanView.swift
//  diabete- care
//
//  AI-powered Medication Scanner View
//

import SwiftUI
import AVFoundation

struct AIScanView: View {
    @Environment(\.dismiss) private var dismiss
    @State private var isScanning = false
    @State private var scanResult: ScanResult?
    @State private var showResult = false
    @State private var flashEnabled = false
    
    struct ScanResult: Identifiable {
        let id = UUID()
        let medicationName: String
        let dosage: String
        let confidence: Double
        let matchedDrug: DrugDatabaseItem?
    }
    
    var body: some View {
        ZStack {
            // Camera Preview (placeholder)
            CameraPreviewPlaceholder()
                .ignoresSafeArea()
            
            // Overlay
            VStack(spacing: 0) {
                // Top Bar
                topBar
                
                Spacer()
                
                // Scanning Frame
                scanningFrame
                
                Spacer()
                
                // Bottom Controls
                bottomControls
            }
            
            // Result Sheet
            if showResult, let result = scanResult {
                ScanResultSheet(result: result, onDismiss: {
                    showResult = false
                    scanResult = nil
                }, onAdd: { drug in
                    // Navigate to add medication
                })
            }
        }
        .navigationBarHidden(true)
    }
    
    // MARK: - Top Bar
    
    private var topBar: some View {
        HStack {
            Button(action: { dismiss() }) {
                Image(systemName: "xmark")
                    .font(.system(size: 18, weight: .semibold))
                    .foregroundColor(.white)
                    .frame(width: 44, height: 44)
                    .background(.ultraThinMaterial)
                    .clipShape(Circle())
            }
            
            Spacer()
            
            Text("Scan Medication")
                .font(MedicationDesignSystem.Typography.textMdSemiBold)
                .foregroundColor(.white)
            
            Spacer()
            
            Button(action: { flashEnabled.toggle() }) {
                Image(systemName: flashEnabled ? "bolt.fill" : "bolt.slash.fill")
                    .font(.system(size: 18, weight: .semibold))
                    .foregroundColor(flashEnabled ? .yellow : .white)
                    .frame(width: 44, height: 44)
                    .background(.ultraThinMaterial)
                    .clipShape(Circle())
            }
        }
        .padding(.horizontal, MedicationDesignSystem.Spacing.xl)
        .padding(.top, MedicationDesignSystem.Spacing.xxl)
    }
    
    // MARK: - Scanning Frame
    
    private var scanningFrame: some View {
        VStack(spacing: MedicationDesignSystem.Spacing.xl) {
            // Frame
            RoundedRectangle(cornerRadius: 20)
                .stroke(
                    isScanning ? MedicationDesignSystem.Colors.brand50 : .white,
                    lineWidth: 3
                )
                .frame(width: 280, height: 200)
                .overlay(
                    // Corner accents
                    ZStack {
                        // Top Left
                        CornerAccent()
                            .frame(width: 40, height: 40)
                            .position(x: 20, y: 20)
                        
                        // Top Right
                        CornerAccent()
                            .rotationEffect(.degrees(90))
                            .frame(width: 40, height: 40)
                            .position(x: 260, y: 20)
                        
                        // Bottom Left
                        CornerAccent()
                            .rotationEffect(.degrees(-90))
                            .frame(width: 40, height: 40)
                            .position(x: 20, y: 180)
                        
                        // Bottom Right
                        CornerAccent()
                            .rotationEffect(.degrees(180))
                            .frame(width: 40, height: 40)
                            .position(x: 260, y: 180)
                    }
                )
                .overlay(
                    // Scanning line animation
                    Group {
                        if isScanning {
                            ScanningLine()
                        }
                    }
                )
            
            // Instructions
            Text(isScanning ? "Scanning..." : "Position medication label in frame")
                .font(MedicationDesignSystem.Typography.textSmMedium)
                .foregroundColor(.white)
                .padding(.horizontal, 16)
                .padding(.vertical, 8)
                .background(.ultraThinMaterial)
                .clipShape(RoundedRectangle(cornerRadius: 20))
        }
    }
    
    // MARK: - Bottom Controls
    
    private var bottomControls: some View {
        VStack(spacing: MedicationDesignSystem.Spacing.xl) {
            // Tips
            HStack(spacing: MedicationDesignSystem.Spacing.lg) {
                TipBadge(icon: "lightbulb.fill", text: "Good lighting")
                TipBadge(icon: "hand.raised.fill", text: "Hold steady")
                TipBadge(icon: "viewfinder", text: "Focus on label")
            }
            
            // Capture Button
            Button(action: {
                withAnimation {
                    isScanning = true
                }
                
                // Simulate scan
                DispatchQueue.main.asyncAfter(deadline: .now() + 2) {
                    isScanning = false
                    scanResult = ScanResult(
                        medicationName: "Atorvastatin",
                        dosage: "20mg",
                        confidence: 0.95,
                        matchedDrug: DrugDatabaseItem.sampleDrugs.first
                    )
                    showResult = true
                }
            }) {
                ZStack {
                    Circle()
                        .fill(.white)
                        .frame(width: 70, height: 70)
                    
                    Circle()
                        .stroke(.white, lineWidth: 4)
                        .frame(width: 80, height: 80)
                    
                    if isScanning {
                        ProgressView()
                            .progressViewStyle(CircularProgressViewStyle(tint: MedicationDesignSystem.Colors.brand50))
                    } else {
                        Image(systemName: "camera.fill")
                            .font(.system(size: 28, weight: .medium))
                            .foregroundColor(MedicationDesignSystem.Colors.brand50)
                    }
                }
            }
            .disabled(isScanning)
            
            // Manual Entry
            Button(action: { dismiss() }) {
                Text("Enter manually instead")
                    .font(MedicationDesignSystem.Typography.textSmMedium)
                    .foregroundColor(.white.opacity(0.8))
            }
        }
        .padding(.bottom, MedicationDesignSystem.Spacing.page)
    }
}

// MARK: - Camera Preview Placeholder

struct CameraPreviewPlaceholder: View {
    var body: some View {
        ZStack {
            Color.black
            
            // Simulated camera view
            LinearGradient(
                colors: [
                    Color(hex: "1F2937"),
                    Color(hex: "374151"),
                    Color(hex: "1F2937")
                ],
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            )
        }
    }
}

// MARK: - Corner Accent

struct CornerAccent: View {
    var body: some View {
        Path { path in
            path.move(to: CGPoint(x: 0, y: 20))
            path.addLine(to: CGPoint(x: 0, y: 5))
            path.addQuadCurve(to: CGPoint(x: 5, y: 0), control: CGPoint(x: 0, y: 0))
            path.addLine(to: CGPoint(x: 20, y: 0))
        }
        .stroke(MedicationDesignSystem.Colors.brand50, lineWidth: 4)
    }
}

// MARK: - Scanning Line

struct ScanningLine: View {
    @State private var offset: CGFloat = -80
    
    var body: some View {
        Rectangle()
            .fill(
                LinearGradient(
                    colors: [
                        MedicationDesignSystem.Colors.brand50.opacity(0),
                        MedicationDesignSystem.Colors.brand50,
                        MedicationDesignSystem.Colors.brand50.opacity(0)
                    ],
                    startPoint: .leading,
                    endPoint: .trailing
                )
            )
            .frame(height: 2)
            .offset(y: offset)
            .onAppear {
                withAnimation(.linear(duration: 1.5).repeatForever(autoreverses: true)) {
                    offset = 80
                }
            }
    }
}

// MARK: - Tip Badge

struct TipBadge: View {
    let icon: String
    let text: String
    
    var body: some View {
        HStack(spacing: MedicationDesignSystem.Spacing.xs) {
            Image(systemName: icon)
                .font(.system(size: 10, weight: .medium))
            
            Text(text)
                .font(MedicationDesignSystem.Typography.textXsMedium)
        }
        .foregroundColor(.white.opacity(0.8))
        .padding(.horizontal, 8)
        .padding(.vertical, 4)
        .background(.ultraThinMaterial)
        .clipShape(RoundedRectangle(cornerRadius: 12))
    }
}

// MARK: - Scan Result Sheet

struct ScanResultSheet: View {
    let result: AIScanView.ScanResult
    let onDismiss: () -> Void
    let onAdd: (DrugDatabaseItem) -> Void
    
    var body: some View {
        VStack(spacing: 0) {
            Spacer()
            
            VStack(spacing: MedicationDesignSystem.Spacing.xl) {
                // Handle
                RoundedRectangle(cornerRadius: 2)
                    .fill(MedicationDesignSystem.Colors.gray30)
                    .frame(width: 40, height: 4)
                
                // Result Content
                VStack(spacing: MedicationDesignSystem.Spacing.xl) {
                    // Success Icon
                    ZStack {
                        Circle()
                            .fill(MedicationDesignSystem.Colors.success.opacity(0.1))
                            .frame(width: 64, height: 64)
                        
                        Image(systemName: "checkmark.circle.fill")
                            .font(.system(size: 32, weight: .medium))
                            .foregroundColor(MedicationDesignSystem.Colors.success)
                    }
                    
                    // Medication Info
                    VStack(spacing: MedicationDesignSystem.Spacing.md) {
                        Text("Medication Found")
                            .font(MedicationDesignSystem.Typography.textMdSemiBold)
                            .foregroundColor(MedicationDesignSystem.Colors.textPrimary)
                        
                        Text(result.medicationName)
                            .font(MedicationDesignSystem.Typography.headingXsBold)
                            .foregroundColor(MedicationDesignSystem.Colors.textPrimary)
                        
                        Text(result.dosage)
                            .font(MedicationDesignSystem.Typography.textMdRegular)
                            .foregroundColor(MedicationDesignSystem.Colors.textSecondary)
                        
                        // Confidence
                        HStack(spacing: MedicationDesignSystem.Spacing.xs) {
                            Image(systemName: "sparkles")
                                .font(.system(size: 12, weight: .medium))
                            
                            Text("\(Int(result.confidence * 100))% confidence")
                                .font(MedicationDesignSystem.Typography.textXsMedium)
                        }
                        .foregroundColor(MedicationDesignSystem.Colors.brand50)
                    }
                    
                    // Actions
                    VStack(spacing: MedicationDesignSystem.Spacing.md) {
                        if let drug = result.matchedDrug {
                            Button(action: { onAdd(drug) }) {
                                Text("Add This Medication")
                                    .font(MedicationDesignSystem.Typography.textMdSemiBold)
                                    .foregroundColor(.white)
                                    .frame(maxWidth: .infinity)
                                    .padding(.vertical, 14)
                                    .background(MedicationDesignSystem.Colors.brand50)
                                    .clipShape(RoundedRectangle(cornerRadius: MedicationDesignSystem.CornerRadius.xLarge))
                            }
                        }
                        
                        Button(action: onDismiss) {
                            Text("Scan Again")
                                .font(MedicationDesignSystem.Typography.textMdSemiBold)
                                .foregroundColor(MedicationDesignSystem.Colors.brand50)
                                .frame(maxWidth: .infinity)
                                .padding(.vertical, 14)
                                .background(MedicationDesignSystem.Colors.brand5)
                                .clipShape(RoundedRectangle(cornerRadius: MedicationDesignSystem.CornerRadius.xLarge))
                        }
                    }
                }
                .padding(.horizontal, MedicationDesignSystem.Spacing.xl)
                .padding(.bottom, MedicationDesignSystem.Spacing.section)
            }
            .padding(.top, MedicationDesignSystem.Spacing.lg)
            .background(MedicationDesignSystem.Colors.screenBackground)
            .clipShape(
                UnevenRoundedRectangle(
                    topLeadingRadius: 24,
                    bottomLeadingRadius: 0,
                    bottomTrailingRadius: 0,
                    topTrailingRadius: 24
                )
            )
        }
        .background(Color.black.opacity(0.4))
        .ignoresSafeArea()
    }
}

// MARK: - Preview

#Preview {
    AIScanView()
}

