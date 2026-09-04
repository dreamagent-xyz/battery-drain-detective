//
//  LowPowerModeMonitorService.swift
//  BatteryDrainDetective
//
//  Production-Grade iOS Battery Diagnostics App
//  Strictly uses Apple Public APIs only.
//

import Foundation
import Combine
import OSLog

/// Monitors Low Power Mode changes via public ProcessInfo API.
@MainActor
public final class LowPowerModeMonitorService: ObservableObject {
    @Published public private(set) var isLowPowerModeEnabled: Bool = false

    private var cancellables = Set<AnyCancellable>()

    public init() {
        refresh()
        NotificationCenter.default.publisher(for: .NSProcessInfoPowerStateDidChange)
            .receive(on: RunLoop.main)
            .sink { [weak self] _ in
                self?.refresh()
            }
            .store(in: &cancellables)
    }

    public func refresh() {
        self.isLowPowerModeEnabled = ProcessInfo.processInfo.isLowPowerModeEnabled
        AppLogger.battery.debug("Low Power Mode status: \(self.isLowPowerModeEnabled ? "Active" : "Inactive")")
    }
}
