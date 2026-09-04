//
//  BatteryMonitorService.swift
//  BatteryDrainDetective
//
//  Production-Grade iOS Battery Diagnostics App
//  Strictly uses Apple Public APIs only.
//

import UIKit
import Combine
import OSLog

/// Manages live device battery monitoring using public UIDevice APIs.
@MainActor
public final class BatteryMonitorService: ObservableObject {
    @Published public private(set) var batteryLevel: Float = 1.0
    @Published public private(set) var batteryState: DeviceBatteryState = .unplugged
    @Published public private(set) var lastUpdated: Date = Date()

    private var cancellables = Set<AnyCancellable>()

    public init() {
        startMonitoring()
        refresh()
    }

    deinit {
        // UIDevice notifications are automatically cleaned up with Combine
    }

    public func startMonitoring() {
        UIDevice.current.isBatteryMonitoringEnabled = true

        NotificationCenter.default.publisher(for: UIDevice.batteryLevelDidChangeNotification)
            .receive(on: RunLoop.main)
            .sink { [weak self] _ in
                self?.refresh()
            }
            .store(in: &cancellables)

        NotificationCenter.default.publisher(for: UIDevice.batteryStateDidChangeNotification)
            .receive(on: RunLoop.main)
            .sink { [weak self] _ in
                self?.refresh()
            }
            .store(in: &cancellables)

        AppLogger.battery.info("UIDevice battery monitoring initialized.")
    }

    public func refresh() {
        let rawLevel = UIDevice.current.batteryLevel
        // UIDevice returns -1.0 if monitoring is disabled or on simulator
        if rawLevel >= 0.0 {
            self.batteryLevel = rawLevel
        } else {
            // Default to 1.0 or preserved level if negative
            self.batteryLevel = max(0.0, self.batteryLevel)
        }

        switch UIDevice.current.batteryState {
        case .unknown:
            self.batteryState = .unknown
        case .unplugged:
            self.batteryState = .unplugged
        case .charging:
            self.batteryState = .charging
        case .full:
            self.batteryState = .full
        @unknown default:
            self.batteryState = .unknown
        }

        self.lastUpdated = Date()
        AppLogger.battery.debug("Battery state updated: \(self.batteryPercentage)% - \(self.batteryState.rawValue)")
    }

    public var batteryPercentage: Int {
        Int((batteryLevel * 100).rounded())
    }

    public var isCharging: Bool {
        batteryState == .charging || batteryState == .full
    }

    public var isDischarging: Bool {
        batteryState == .unplugged
    }
}
