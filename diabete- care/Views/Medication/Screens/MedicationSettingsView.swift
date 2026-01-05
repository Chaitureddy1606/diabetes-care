//
//  MedicationSettingsView.swift
//  diabete- care
//
//  Medication Settings and Preferences
//

import SwiftUI

struct MedicationSettingsView: View {
    @Environment(\.dismiss) private var dismiss
    
    @AppStorage("medication_notifications_enabled") private var notificationsEnabled = true
    @AppStorage("medication_sound_enabled") private var soundEnabled = true
    @AppStorage("medication_vibration_enabled") private var vibrationEnabled = true
    @AppStorage("medication_snooze_duration") private var snoozeDuration = 5
    @AppStorage("medication_reminder_advance") private var reminderAdvance = 0
    
    var body: some View {
        VStack(spacing: 0) {
            // Top Navigation
            MedicationTopNav(
                title: "Settings",
                showBackButton: true,
                onBack: { dismiss() }
            )
            
            ScrollView {
                VStack(spacing: MedicationDesignSystem.Spacing.section) {
                    // Notifications Section
                    notificationsSection
                    
                    // Reminder Settings
                    reminderSettingsSection
                    
                    // Data Management
                    dataManagementSection
                    
                    // About
                    aboutSection
                }
                .padding(.horizontal, MedicationDesignSystem.Spacing.xl)
                .padding(.vertical, MedicationDesignSystem.Spacing.xxl)
            }
        }
        .background(MedicationDesignSystem.Colors.screenBackground)
        .navigationBarHidden(true)
    }
    
    // MARK: - Notifications Section
    
    private var notificationsSection: some View {
        VStack(alignment: .leading, spacing: MedicationDesignSystem.Spacing.lg) {
            Text("Notifications")
                .font(MedicationDesignSystem.Typography.textMdBold)
                .foregroundColor(MedicationDesignSystem.Colors.textPrimary)
            
            VStack(spacing: MedicationDesignSystem.Spacing.md) {
                SettingsToggleRow(
                    icon: "bell.fill",
                    title: "Push Notifications",
                    subtitle: "Receive medication reminders",
                    isOn: $notificationsEnabled
                )
                
                Divider().background(MedicationDesignSystem.Colors.gray20)
                
                SettingsToggleRow(
                    icon: "speaker.wave.2.fill",
                    title: "Sound",
                    subtitle: "Play sound with reminders",
                    isOn: $soundEnabled
                )
                
                Divider().background(MedicationDesignSystem.Colors.gray20)
                
                SettingsToggleRow(
                    icon: "iphone.radiowaves.left.and.right",
                    title: "Vibration",
                    subtitle: "Vibrate with reminders",
                    isOn: $vibrationEnabled
                )
            }
            .padding(MedicationDesignSystem.Spacing.xl)
            .medicationCard()
        }
    }
    
    // MARK: - Reminder Settings Section
    
    private var reminderSettingsSection: some View {
        VStack(alignment: .leading, spacing: MedicationDesignSystem.Spacing.lg) {
            Text("Reminder Settings")
                .font(MedicationDesignSystem.Typography.textMdBold)
                .foregroundColor(MedicationDesignSystem.Colors.textPrimary)
            
            VStack(spacing: MedicationDesignSystem.Spacing.md) {
                SettingsPickerRow(
                    icon: "clock.arrow.circlepath",
                    title: "Snooze Duration",
                    value: "\(snoozeDuration) minutes",
                    options: ["5 minutes", "10 minutes", "15 minutes", "30 minutes"],
                    onSelect: { selected in
                        if let minutes = Int(selected.components(separatedBy: " ").first ?? "5") {
                            snoozeDuration = minutes
                        }
                    }
                )
                
                Divider().background(MedicationDesignSystem.Colors.gray20)
                
                SettingsPickerRow(
                    icon: "clock.badge.exclamationmark",
                    title: "Remind Before",
                    value: reminderAdvance == 0 ? "At scheduled time" : "\(reminderAdvance) minutes before",
                    options: ["At scheduled time", "5 minutes before", "10 minutes before", "15 minutes before"],
                    onSelect: { selected in
                        if selected == "At scheduled time" {
                            reminderAdvance = 0
                        } else if let minutes = Int(selected.components(separatedBy: " ").first ?? "0") {
                            reminderAdvance = minutes
                        }
                    }
                )
            }
            .padding(MedicationDesignSystem.Spacing.xl)
            .medicationCard()
        }
    }
    
    // MARK: - Data Management Section
    
    private var dataManagementSection: some View {
        VStack(alignment: .leading, spacing: MedicationDesignSystem.Spacing.lg) {
            Text("Data Management")
                .font(MedicationDesignSystem.Typography.textMdBold)
                .foregroundColor(MedicationDesignSystem.Colors.textPrimary)
            
            VStack(spacing: MedicationDesignSystem.Spacing.md) {
                SettingsActionRow(
                    icon: "square.and.arrow.up",
                    title: "Export Data",
                    subtitle: "Export your medication data",
                    action: {}
                )
                
                Divider().background(MedicationDesignSystem.Colors.gray20)
                
                SettingsActionRow(
                    icon: "square.and.arrow.down",
                    title: "Import Data",
                    subtitle: "Import medication data from backup",
                    action: {}
                )
                
                Divider().background(MedicationDesignSystem.Colors.gray20)
                
                SettingsActionRow(
                    icon: "trash",
                    title: "Clear History",
                    subtitle: "Delete all medication history",
                    isDestructive: true,
                    action: {}
                )
            }
            .padding(MedicationDesignSystem.Spacing.xl)
            .medicationCard()
        }
    }
    
    // MARK: - About Section
    
    private var aboutSection: some View {
        VStack(alignment: .leading, spacing: MedicationDesignSystem.Spacing.lg) {
            Text("About")
                .font(MedicationDesignSystem.Typography.textMdBold)
                .foregroundColor(MedicationDesignSystem.Colors.textPrimary)
            
            VStack(spacing: MedicationDesignSystem.Spacing.md) {
                SettingsInfoRow(
                    icon: "info.circle",
                    title: "Version",
                    value: "1.0.0"
                )
                
                Divider().background(MedicationDesignSystem.Colors.gray20)
                
                SettingsActionRow(
                    icon: "questionmark.circle",
                    title: "Help & Support",
                    subtitle: "Get help with the app",
                    action: {}
                )
                
                Divider().background(MedicationDesignSystem.Colors.gray20)
                
                SettingsActionRow(
                    icon: "doc.text",
                    title: "Privacy Policy",
                    subtitle: "Read our privacy policy",
                    action: {}
                )
            }
            .padding(MedicationDesignSystem.Spacing.xl)
            .medicationCard()
        }
    }
}

// MARK: - Settings Toggle Row

struct SettingsToggleRow: View {
    let icon: String
    let title: String
    let subtitle: String
    @Binding var isOn: Bool
    
    var body: some View {
        HStack(spacing: MedicationDesignSystem.Spacing.lg) {
            Image(systemName: icon)
                .font(.system(size: 18, weight: .medium))
                .foregroundColor(MedicationDesignSystem.Colors.brand50)
                .frame(width: 24)
            
            VStack(alignment: .leading, spacing: MedicationDesignSystem.Spacing.xs) {
                Text(title)
                    .font(MedicationDesignSystem.Typography.textSmSemiBold)
                    .foregroundColor(MedicationDesignSystem.Colors.textPrimary)
                
                Text(subtitle)
                    .font(MedicationDesignSystem.Typography.textXsRegular)
                    .foregroundColor(MedicationDesignSystem.Colors.textSecondary)
            }
            
            Spacer()
            
            MedicationToggle(isOn: $isOn)
        }
    }
}

// MARK: - Settings Picker Row

struct SettingsPickerRow: View {
    let icon: String
    let title: String
    let value: String
    let options: [String]
    let onSelect: (String) -> Void
    
    @State private var showPicker = false
    
    var body: some View {
        Button(action: { showPicker = true }) {
            HStack(spacing: MedicationDesignSystem.Spacing.lg) {
                Image(systemName: icon)
                    .font(.system(size: 18, weight: .medium))
                    .foregroundColor(MedicationDesignSystem.Colors.brand50)
                    .frame(width: 24)
                
                Text(title)
                    .font(MedicationDesignSystem.Typography.textSmSemiBold)
                    .foregroundColor(MedicationDesignSystem.Colors.textPrimary)
                
                Spacer()
                
                Text(value)
                    .font(MedicationDesignSystem.Typography.textSmRegular)
                    .foregroundColor(MedicationDesignSystem.Colors.textSecondary)
                
                Image(systemName: "chevron.right")
                    .font(.system(size: 12, weight: .medium))
                    .foregroundColor(MedicationDesignSystem.Colors.gray40)
            }
        }
        .buttonStyle(.plain)
        .sheet(isPresented: $showPicker) {
            PickerSheet(
                title: title,
                options: options,
                selected: value,
                onSelect: { selected in
                    onSelect(selected)
                    showPicker = false
                }
            )
            .presentationDetents([.medium])
        }
    }
}

// MARK: - Settings Action Row

struct SettingsActionRow: View {
    let icon: String
    let title: String
    let subtitle: String
    var isDestructive: Bool = false
    let action: () -> Void
    
    var body: some View {
        Button(action: action) {
            HStack(spacing: MedicationDesignSystem.Spacing.lg) {
                Image(systemName: icon)
                    .font(.system(size: 18, weight: .medium))
                    .foregroundColor(isDestructive ? MedicationDesignSystem.Colors.destructive : MedicationDesignSystem.Colors.brand50)
                    .frame(width: 24)
                
                VStack(alignment: .leading, spacing: MedicationDesignSystem.Spacing.xs) {
                    Text(title)
                        .font(MedicationDesignSystem.Typography.textSmSemiBold)
                        .foregroundColor(isDestructive ? MedicationDesignSystem.Colors.destructive : MedicationDesignSystem.Colors.textPrimary)
                    
                    Text(subtitle)
                        .font(MedicationDesignSystem.Typography.textXsRegular)
                        .foregroundColor(MedicationDesignSystem.Colors.textSecondary)
                }
                
                Spacer()
                
                Image(systemName: "chevron.right")
                    .font(.system(size: 12, weight: .medium))
                    .foregroundColor(MedicationDesignSystem.Colors.gray40)
            }
        }
        .buttonStyle(.plain)
    }
}

// MARK: - Settings Info Row

struct SettingsInfoRow: View {
    let icon: String
    let title: String
    let value: String
    
    var body: some View {
        HStack(spacing: MedicationDesignSystem.Spacing.lg) {
            Image(systemName: icon)
                .font(.system(size: 18, weight: .medium))
                .foregroundColor(MedicationDesignSystem.Colors.brand50)
                .frame(width: 24)
            
            Text(title)
                .font(MedicationDesignSystem.Typography.textSmSemiBold)
                .foregroundColor(MedicationDesignSystem.Colors.textPrimary)
            
            Spacer()
            
            Text(value)
                .font(MedicationDesignSystem.Typography.textSmRegular)
                .foregroundColor(MedicationDesignSystem.Colors.textSecondary)
        }
    }
}

// MARK: - Preview

#Preview {
    MedicationSettingsView()
}

