//
//  BackgroundObservationService.swift
//  BatteryDrainDetective
//
//  Production-Grade iOS Battery Diagnostics App
//  Strictly uses Apple Public APIs only.
//

import Foundation
import BackgroundTasks
import UIKit
import SwiftData
import OSLog

/// Manages opportunistic background battery sampling via Apple's BackgroundTasks framework.
/// iOS determines exact schedule and execution frequency based on battery, usage, and charging state.
public final class BackgroundObservationService {
    public static let shared = BackgroundObservationService()
    public static let refreshTaskIdentifier = "com.batterydetective.refresh"

    private init() {}

    /// Registers the background refresh task with the system. Must be called in application:didFinishLaunchingWithOptions.
    public func registerBackgroundTask(with modelContainer: ModelContainer) {
        BGTaskScheduler.shared.register(
            forTaskWithIdentifier: Self.refreshTaskIdentifier,
            using: nil
        ) { task in
            guard let appRefreshTask = task as? BGAppRefreshTask else { return }
            self.handleAppRefresh(task: appRefreshTask, modelContainer: modelContainer)
        }
        AppLogger.background.info("Background task registered: \(Self.refreshTaskIdentifier)")
    }

    /// Schedules the next opportunistic background refresh.
    public func scheduleNextRefresh() {
        let request = BGAppRefreshTaskRequest(identifier: Self.refreshTaskIdentifier)
        // Request execution no earlier than 30 minutes from now (Apple minimum typically 15-30m)
        request.earliestBeginDate = Date(timeIntervalSinceNow: 30 * 60)

        do {
            try BGTaskScheduler.shared.submit(request)
            AppLogger.background.debug("Submitted BGAppRefreshTaskRequest successfully.")
        } catch {
            AppLogger.background.error("Failed to submit background task request: \(error.localizedDescription)")
        }
    }

    private func handleAppRefresh(task: BGAppRefreshTask, modelContainer: ModelContainer) {
        // Schedule next request immediately
        scheduleNextRefresh()

        task.expirationHandler = {
            AppLogger.background.warning("Background task expired before completion.")
            task.setTaskCompleted(success: false)
        }

        // Perform snapshot on background thread
        Task { @MainActor in
            let rawLevel = UIDevice.current.batteryLevel
            let level = rawLevel >= 0 ? rawLevel : 1.0

            let state: DeviceBatteryState
            switch UIDevice.current.batteryState {
            case .charging: state = .charging
            case .full: state = .full
            case .unplugged: state = .unplugged
            default: state = .unknown
            }

            let thermal: DeviceThermalState
            switch ProcessInfo.processInfo.thermalState {
            case .nominal: thermal = .nominal
            case .fair: thermal = .fair
            case .serious: thermal = .serious
            case .critical: thermal = .critical
            @unknown default: thermal = .nominal
            }

            let isLowPower = ProcessInfo.processInfo.isLowPowerModeEnabled

            let observation = BatteryObservation(
                batteryLevel: level,
                batteryState: state,
                isLowPowerMode: isLowPower,
                thermalState: thermal,
                networkType: .unavailable, // Network framework path may not be available immediately in BG
                source: .backgroundRefresh,
                notes: "Captured during iOS scheduled background refresh."
            )

            let context = modelContainer.mainContext
            context.insert(observation)
            do {
                try context.save()
                AppLogger.background.info("Background battery snapshot saved successfully.")
                task.setTaskCompleted(success: true)
            } catch {
                AppLogger.background.error("Failed to persist background observation: \(error.localizedDescription)")
                task.setTaskCompleted(success: false)
            }
        }
    }
}
