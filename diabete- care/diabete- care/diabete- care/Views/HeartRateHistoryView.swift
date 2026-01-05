//
//  HeartRateHistoryView.swift
//  diabete- care
//
//  Full heart rate history list (See All)
//

import SwiftUI

// Shared model for history list
struct HeartRateHistoryItem: Identifiable {
    let id = UUID()
    let value: String
    let subtitle: String
    let time: String
}

struct HeartRateHistoryView: View {
    let items: [HeartRateHistoryItem]

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 16) {
                header

                VStack(spacing: 12) {
                    ForEach(items) { item in
                        card(for: item)
                    }
                }
            }
            .padding(.horizontal, 16)
            .padding(.vertical, 20)
        }
        .background(Color(.systemGroupedBackground))
        .navigationTitle("Heart Rate History")
        .navigationBarTitleDisplayMode(.inline)
    }

    private var header: some View {
        HStack {
            Text("Heart Rate History")
                .font(.system(size: 20, weight: .semibold))
                .foregroundColor(Color(red: 0.17, green: 0.19, blue: 0.26))
            Spacer()
        }
    }

    private func card(for item: HeartRateHistoryItem) -> some View {
        HStack {
            Image(systemName: "heart.fill")
                .foregroundColor(Color(red: 0.96, green: 0.24, blue: 0.36))
            VStack(alignment: .leading, spacing: 2) {
                Text(item.value)
                    .font(.system(size: 16, weight: .semibold))
                    .foregroundColor(Color(red: 0.17, green: 0.19, blue: 0.26))
                Text(item.subtitle)
                    .font(.system(size: 14))
                    .foregroundColor(Color(red: 0.37, green: 0.4, blue: 0.47))
            }
            Spacer()
            Text(item.time)
                .font(.system(size: 13, weight: .semibold))
                .foregroundColor(Color(red: 0.37, green: 0.4, blue: 0.47))
            Image(systemName: "chevron.right")
                .foregroundColor(Color(red: 0.74, green: 0.77, blue: 0.81))
        }
        .padding()
        .background(
            RoundedRectangle(cornerRadius: 14)
                .fill(Color.white)
        )
        .overlay(
            RoundedRectangle(cornerRadius: 14)
                .stroke(Color(red: 0.9, green: 0.92, blue: 0.95), lineWidth: 1)
        )
        .shadow(color: Color.black.opacity(0.04), radius: 4, x: 0, y: 2)
    }
}

#Preview {
    NavigationStack {
        HeartRateHistoryView(
            items: [
                .init(value: "128 bpm", subtitle: "Normal Range", time: "10:02AM"),
                .init(value: "100 bpm", subtitle: "Normal Range", time: "10:02AM"),
                .init(value: "96 bpm", subtitle: "Normal Range", time: "10:02AM")
            ]
        )
    }
}

