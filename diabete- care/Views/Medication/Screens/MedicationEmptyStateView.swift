//
//  MedicationEmptyStateView.swift
//  diabete- care
//
//  Empty State View for Medication Management
//

import SwiftUI

struct MedicationEmptyStateView: View {
    @State private var showAddMedication = false
    
    var body: some View {
        VStack(spacing: 0) {
            Spacer()
            
            // Illustration
            MedicationEmptyIllustration()
                .frame(height: 200)
            
            Spacer()
                .frame(height: MedicationDesignSystem.Spacing.xxxl)
            
            // Content
            VStack(spacing: MedicationDesignSystem.Spacing.xl) {
                Text("Track medications\nthat matter.")
                    .font(MedicationDesignSystem.Typography.headingSmBold)
                    .foregroundColor(MedicationDesignSystem.Colors.textPrimary)
                    .multilineTextAlignment(.center)
                
                Text("You have no medications setup. Kindly setup a new one!")
                    .font(MedicationDesignSystem.Typography.paragraphLg)
                    .foregroundColor(MedicationDesignSystem.Colors.textSecondary)
                    .multilineTextAlignment(.center)
            }
            .padding(.horizontal, MedicationDesignSystem.Spacing.xl)
            
            Spacer()
            
            // Get Started Button
            Button(action: { showAddMedication = true }) {
                HStack(spacing: MedicationDesignSystem.Spacing.md) {
                    Text("Get Started")
                        .font(MedicationDesignSystem.Typography.textMdSemiBold)
                    
                    Image(systemName: "arrow.right")
                        .font(.system(size: 14, weight: .semibold))
                }
                .foregroundColor(.white)
                .frame(maxWidth: .infinity)
                .padding(.vertical, 16)
                .background(MedicationDesignSystem.Colors.brand50)
                .clipShape(RoundedRectangle(cornerRadius: MedicationDesignSystem.CornerRadius.xLarge))
            }
            .padding(.horizontal, MedicationDesignSystem.Spacing.xl)
            .padding(.bottom, MedicationDesignSystem.Spacing.section)
        }
        .background(MedicationDesignSystem.Colors.screenBackground)
        .sheet(isPresented: $showAddMedication) {
            NavigationStack {
                AddMedicationSearchView(
                    onSelectMedication: { _ in },
                    onScanWithAI: {}
                )
            }
        }
    }
}

// MARK: - Empty State Illustration

struct MedicationEmptyIllustration: View {
    var body: some View {
        ZStack {
            // Background gradient circle
            Circle()
                .fill(
                    RadialGradient(
                        colors: [
                            MedicationDesignSystem.Colors.brand5,
                            Color.white.opacity(0)
                        ],
                        center: .center,
                        startRadius: 0,
                        endRadius: 150
                    )
                )
                .frame(width: 300, height: 300)
            
            // Pills arrangement
            ZStack {
                // Large pill bottle
                VStack(spacing: 0) {
                    // Cap
                    RoundedRectangle(cornerRadius: 4)
                        .fill(MedicationDesignSystem.Colors.brand50)
                        .frame(width: 50, height: 15)
                    
                    // Body
                    RoundedRectangle(cornerRadius: 10)
                        .fill(
                            LinearGradient(
                                colors: [.white, Color(hex: "F3F4F6")],
                                startPoint: .leading,
                                endPoint: .trailing
                            )
                        )
                        .frame(width: 80, height: 120)
                        .overlay(
                            RoundedRectangle(cornerRadius: 10)
                                .stroke(Color(hex: "E5E7EB"), lineWidth: 1)
                        )
                        .overlay(
                            // Label
                            VStack(spacing: 4) {
                                RoundedRectangle(cornerRadius: 2)
                                    .fill(MedicationDesignSystem.Colors.brand5)
                                    .frame(width: 50, height: 30)
                                    .overlay(
                                        VStack(spacing: 2) {
                                            RoundedRectangle(cornerRadius: 1)
                                                .fill(MedicationDesignSystem.Colors.brand20)
                                                .frame(width: 30, height: 3)
                                            RoundedRectangle(cornerRadius: 1)
                                                .fill(MedicationDesignSystem.Colors.brand20)
                                                .frame(width: 40, height: 3)
                                            RoundedRectangle(cornerRadius: 1)
                                                .fill(MedicationDesignSystem.Colors.brand20)
                                                .frame(width: 35, height: 3)
                                        }
                                    )
                            }
                        )
                }
                .shadow(color: .black.opacity(0.1), radius: 8, y: 4)
                
                // Floating pills
                Capsule()
                    .fill(
                        LinearGradient(
                            colors: [Color(hex: "67E8F9"), Color(hex: "06B6D4")],
                            startPoint: .top,
                            endPoint: .bottom
                        )
                    )
                    .frame(width: 25, height: 50)
                    .rotationEffect(.degrees(-20))
                    .offset(x: -60, y: -30)
                    .shadow(color: .black.opacity(0.1), radius: 4, y: 2)
                
                Capsule()
                    .fill(
                        LinearGradient(
                            colors: [Color(hex: "FDE68A"), Color(hex: "F59E0B")],
                            startPoint: .top,
                            endPoint: .bottom
                        )
                    )
                    .frame(width: 20, height: 40)
                    .rotationEffect(.degrees(30))
                    .offset(x: 70, y: -20)
                    .shadow(color: .black.opacity(0.1), radius: 4, y: 2)
                
                Circle()
                    .fill(
                        LinearGradient(
                            colors: [Color(hex: "FCA5A5"), Color(hex: "EF4444")],
                            startPoint: .top,
                            endPoint: .bottom
                        )
                    )
                    .frame(width: 25, height: 25)
                    .offset(x: 50, y: 50)
                    .shadow(color: .black.opacity(0.1), radius: 4, y: 2)
                
                // Small pill
                Capsule()
                    .fill(
                        LinearGradient(
                            colors: [Color(hex: "C4B5FD"), Color(hex: "A855F7")],
                            startPoint: .top,
                            endPoint: .bottom
                        )
                    )
                    .frame(width: 18, height: 35)
                    .rotationEffect(.degrees(-45))
                    .offset(x: -50, y: 40)
                    .shadow(color: .black.opacity(0.1), radius: 4, y: 2)
            }
        }
    }
}

// MARK: - Preview

#Preview {
    MedicationEmptyStateView()
}
