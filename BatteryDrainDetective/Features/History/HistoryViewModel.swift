//
//  HistoryViewModel.swift
//  BatteryDrainDetective
//
//  Production-Grade iOS Battery Diagnostics App
//  Strictly uses Apple Public APIs only.
//

import Foundation
import SwiftData
import SwiftUI

public enum HistoryFilterRange: String, CaseIterable, Identifiable {
    case today = "Today"
    case pastWeek = "7 Days"
    case all = "All History"

    public var id: String { rawValue }
}

@MainActor
public final class HistoryViewModel: ObservableObject {
    @Published public var selectedFilter: HistoryFilterRange = .today
    @Published public var showingExportSheet: Bool = false
    @Published public var exportFileURL: URL?

    public init() {}

    public func filteredObservations(from all: [BatteryObservation]) -> [BatteryObservation] {
        let sorted = all.sorted(by: { $0.timestamp > $1.timestamp })
        let now = Date()

        switch selectedFilter {
        case .today:
            let startOfToday = Calendar.current.startOfDay(for: now)
            return sorted.filter { $0.timestamp >= startOfToday }
        case .pastWeek:
            let sevenDaysAgo = Calendar.current.date(byAdding: .day, value: -7, to: now) ?? now
            return sorted.filter { $0.timestamp >= sevenDaysAgo }
        case .all:
            return sorted
        }
    }

    public func deleteObservations(at offsets: IndexSet, in items: [BatteryObservation], context: ModelContext) {
        for index in offsets {
            let item = items[index]
            context.delete(item)
        }
        try? context.save()
    }
}
