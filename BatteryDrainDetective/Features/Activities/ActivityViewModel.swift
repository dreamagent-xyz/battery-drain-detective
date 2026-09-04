//
//  ActivityViewModel.swift
//  BatteryDrainDetective
//
//  Production-Grade iOS Battery Diagnostics App
//  Strictly uses Apple Public APIs only.
//

import Foundation
import SwiftData
import SwiftUI

@MainActor
public final class ActivityViewModel: ObservableObject {
    @Published public var activeSession: ActivitySession?
    @Published public var selectedTypeForNewSession: UserActivityType = .gaming
    @Published public var sessionNote: String = ""

    public init() {}

    public func checkForActiveSession(context: ModelContext) {
        let descriptor = FetchDescriptor<ActivitySession>(
            predicate: #Predicate { $0.endDate == nil },
            sortBy: [SortDescriptor(\.startDate, order: .reverse)]
        )
        self.activeSession = (try? context.fetch(descriptor))?.first
    }

    public func startSession(
        type: UserActivityType,
        context: ModelContext,
        batteryLevel: Float,
        thermalState: DeviceThermalState,
        note: String? = nil
    ) {
        guard activeSession == nil else { return }

        let session = ActivitySession(
            activityType: type,
            startDate: Date(),
            startBatteryLevel: batteryLevel,
            startThermalState: thermalState,
            notes: note
        )

        context.insert(session)
        try? context.save()
        self.activeSession = session
    }

    public func endCurrentSession(
        context: ModelContext,
        batteryLevel: Float,
        thermalState: DeviceThermalState
    ) {
        guard let session = activeSession else { return }

        session.endDate = Date()
        session.endBatteryLevel = batteryLevel
        session.endThermalStateRaw = thermalState.rawValue

        try? context.save()
        self.activeSession = nil
    }
}
