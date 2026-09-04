//
//  DashboardViewModel.swift
//  BatteryDrainDetective
//
//  Production-Grade iOS Battery Diagnostics App
//  Strictly uses Apple Public APIs only.
//

import Foundation
import SwiftData
import SwiftUI
import Combine

@MainActor
public final class DashboardViewModel: ObservableObject {
    @Published public private(set) var observedDrainRate: Double?
    @Published public private(set) var baselineComparison: BaselineComparisonResult?
    @Published public private(set) var diagnosticEvaluation: DiagnosticEvaluation?
    @Published public private(set) var recentObservations: [BatteryObservation] = []
    @Published public var isRecordingManualObservation: Bool = false

    private var lastRecordedPercentage: Int?
    private var lastRecordedState: DeviceBatteryState?
    private var cancellables = Set<AnyCancellable>()

    public init() {}

    public func refresh(
        context: ModelContext,
        batteryService: BatteryMonitorService,
        thermalService: ThermalMonitorService,
        powerModeService: LowPowerModeMonitorService,
        networkService: NetworkMonitorService
    ) {
        // Fetch recent observations (last 24 hours)
        let cutoff = Date().addingTimeInterval(-24 * 3600)
        let descriptor = FetchDescriptor<BatteryObservation>(
            predicate: #Predicate { $0.timestamp >= cutoff },
            sortBy: [SortDescriptor(\.timestamp, order: .forward)]
        )

        let observations = (try? context.fetch(descriptor)) ?? []
        self.recentObservations = observations

        // Fetch Baseline
        let baselineDescriptor = FetchDescriptor<PersonalBaseline>()
        var baseline = (try? context.fetch(baselineDescriptor))?.first

        if baseline == nil {
            baseline = BaselineEngine.computeBaseline(from: observations)
            context.insert(baseline!)
            try? context.save()
        }

        // Fetch Recent Activities
        let actCutoff = Date().addingTimeInterval(-12 * 3600)
        let actDescriptor = FetchDescriptor<ActivitySession>(
            predicate: #Predicate { $0.startDate >= actCutoff },
            sortBy: [SortDescriptor(\.startDate, order: .reverse)]
        )
        let recentActivities = (try? context.fetch(actDescriptor)) ?? []

        // Compute Drain Rate
        let drainResult = DrainRateCalculator.calculateObservedDrainRate(from: observations)
        if drainResult.isValid {
            self.observedDrainRate = drainResult.drainRatePerHour
            if let base = baseline {
                let comparison = BaselineEngine.compareAgainstBaseline(currentRate: drainResult.drainRatePerHour, baseline: base)
                self.baselineComparison = comparison

                // Trigger unusual drain alert if enabled
                if comparison.isSignificantlyHigher {
                    NotificationService.shared.notifyUnusualDrain(currentRate: drainResult.drainRatePerHour, baselineRate: base.typicalDrainRatePerHour)
                }
            }
        } else {
            self.observedDrainRate = nil
            self.baselineComparison = nil
        }

        // Run Diagnostic Engine
        let evaluation = DiagnosticEngine.evaluate(
            recentObservations: observations,
            recentActivities: recentActivities,
            currentThermal: thermalService.thermalState,
            isLowPowerMode: powerModeService.isLowPowerModeEnabled,
            baseline: baseline
        )
        self.diagnosticEvaluation = evaluation

        // Automatically record observation if percentage changed or upon launch
        recordSnapshotIfNeeded(
            context: context,
            batteryService: batteryService,
            thermalService: thermalService,
            powerModeService: powerModeService,
            networkService: networkService
        )
    }

    public func recordSnapshotIfNeeded(
        context: ModelContext,
        batteryService: BatteryMonitorService,
        thermalService: ThermalMonitorService,
        powerModeService: LowPowerModeMonitorService,
        networkService: NetworkMonitorService,
        force: Bool = false
    ) {
        let currentLevel = batteryService.batteryLevel
        let currentState = batteryService.batteryState
        let currentPct = batteryService.batteryPercentage

        let shouldRecord = force
            || lastRecordedPercentage == nil
            || lastRecordedPercentage != currentPct
            || lastRecordedState != currentState

        guard shouldRecord else { return }

        let obs = BatteryObservation(
            batteryLevel: currentLevel,
            batteryState: currentState,
            isLowPowerMode: powerModeService.isLowPowerModeEnabled,
            thermalState: thermalService.thermalState,
            networkType: networkService.currentInterfaceType,
            source: force ? .userManual : .foregroundPeriodic,
            notes: force ? "Manual snapshot requested by user." : nil
        )

        context.insert(obs)
        try? context.save()

        self.lastRecordedPercentage = currentPct
        self.lastRecordedState = currentState
        self.recentObservations.append(obs)
    }
}
