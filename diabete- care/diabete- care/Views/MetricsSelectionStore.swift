//
//  MetricsSelectionStore.swift
//  diabete- care
//
//  Shared store for managing which health metrics are shown and their order.
//

import SwiftUI
import Combine

final class MetricsSelectionStore: ObservableObject {
    static let shared = MetricsSelectionStore()

    @Published var items: [MetricItem] {
        didSet { persist() }
    }

    private let storageKey = "metrics_selection_v1"

    private init() {
        if let data = UserDefaults.standard.data(forKey: storageKey),
           let decoded = try? JSONDecoder().decode([MetricItem].self, from: data) {
            items = decoded
        } else {
            items = MetricItem.defaults
            persist()
        }
    }

    func move(from source: IndexSet, to destination: Int) {
        items.move(fromOffsets: source, toOffset: destination)
    }

    func toggle(_ item: MetricItem) {
        guard let idx = items.firstIndex(of: item) else { return }
        items[idx].isEnabled.toggle()
    }

    func persist() {
        if let data = try? JSONEncoder().encode(items) {
            UserDefaults.standard.set(data, forKey: storageKey)
        }
    }

    var enabledItems: [MetricItem] {
        items.filter { $0.isEnabled }
    }
}

// MARK: - Model

struct MetricItem: Identifiable, Codable, Equatable {
    let id: UUID
    var title: String
    var icon: String
    var isEnabled: Bool

    init(id: UUID = UUID(), title: String, icon: String, isEnabled: Bool = true) {
        self.id = id
        self.title = title
        self.icon = icon
        self.isEnabled = isEnabled
    }

    static let defaults: [MetricItem] = [
        .init(title: "Weight", icon: "rectangle.and.pencil.and.ellipsis"),
        .init(title: "Blood Pressure", icon: "drop.degreesign"),
        .init(title: "Heart Rate", icon: "heart.fill"),
        .init(title: "Sleep", icon: "moon.zzz.fill"),
        .init(title: "Nutrition", icon: "leaf"),
        .init(title: "Hydration", icon: "cup.and.saucer.fill"),
        .init(title: "Respiration Rate", icon: "lungs.fill", isEnabled: false)
    ]
}

