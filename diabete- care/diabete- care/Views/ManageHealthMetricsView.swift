//
//  ManageHealthMetricsView.swift
//  diabete- care
//
//  Manage Health Metrics screen (reorder/remove + save)
//

import SwiftUI

struct ManageHealthMetricsView: View {
    @StateObject private var store = MetricsSelectionStore.shared
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        VStack(spacing: DesignSystem.Spacing.lg) {
            // Header
            VStack(alignment: .leading, spacing: DesignSystem.Spacing.xs) {
                Text("Manage Health Metrics")
                    .font(.system(size: 32, weight: .bold))
                    .foregroundColor(Color(red: 0.12, green: 0.16, blue: 0.22)) // Gray/80

                Text("See details about your health metrics.")
                    .font(.system(size: 20, weight: .regular))
                    .foregroundColor(Color(red: 0.29, green: 0.33, blue: 0.39)) // Gray/60
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            .padding(.horizontal, DesignSystem.Spacing.md)
            .padding(.top, DesignSystem.Spacing.md)

            // Reorderable & togglable list (single minus/drag per side)
            List {
                ForEach(store.items) { item in
                    HStack(spacing: DesignSystem.Spacing.md) {
                        Button {
                            store.toggle(item)
                        } label: {
                            Image(systemName: item.isEnabled ? "minus.circle.fill" : "plus.circle.fill")
                                .foregroundColor(item.isEnabled ?
                                    Color(red: 0.96, green: 0.26, blue: 0.37) : // Destructive/50
                                    Color(red: 0.38, green: 0.42, blue: 0.47)) // Gray/60 when off
                                .font(.system(size: 20))
                        }

                        Image(systemName: item.icon)
                            .foregroundColor(Color(red: 0.29, green: 0.33, blue: 0.39)) // Gray/60
                            .font(.system(size: 20, weight: .semibold))

                        Text(item.title)
                            .font(.system(size: 22, weight: .semibold))
                            .foregroundColor(Color(red: 0.12, green: 0.16, blue: 0.22)) // Gray/80

                        Spacer()

                        Image(systemName: "line.3.horizontal")
                            .foregroundColor(Color(red: 0.38, green: 0.42, blue: 0.47)) // Gray/60
                            .font(.system(size: 18, weight: .semibold))
                            .opacity(item.isEnabled ? 1 : 0.4)
                    }
                    .padding(.vertical, 10)
                    .listRowInsets(EdgeInsets(top: 8, leading: 16, bottom: 8, trailing: 16))
                    .background(Color.clear)
                }
                .onMove { indices, newOffset in
                    store.move(from: indices, to: newOffset)
                }
            }
            .environment(\.editMode, .constant(.active)) // drag handles only once
            .listStyle(.insetGrouped)

            // Save CTA
            Button {
                dismiss()
            } label: {
                HStack {
                    Spacer()
                    Text("Save settings")
                        .font(.system(size: 20, weight: .semibold))
                    Image(systemName: "checkmark")
                        .font(.system(size: 18, weight: .semibold))
                    Spacer()
                }
                .padding(.vertical, 14)
                .background(Color(red: 0.08, green: 0.722, blue: 0.651)) // Brand/50
                .foregroundColor(.white)
                .cornerRadius(16)
            }
            .padding(.horizontal, DesignSystem.Spacing.md)
            .padding(.bottom, DesignSystem.Spacing.md)
        }
        .background(DesignSystem.Colors.appBackground)
        .navigationBarTitleDisplayMode(.inline)
    }
}

#Preview {
    NavigationStack {
        ManageHealthMetricsView()
    }
}

