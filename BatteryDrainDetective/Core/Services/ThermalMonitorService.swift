//
//  ThermalMonitorService.swift
//  BatteryDrainDetective
//
//  Production-Grade iOS Battery Diagnostics App
//  Strictly uses Apple Public APIs only.
//

import Foundation
import Combine
import OSLog

/// Monitors device thermal state via public ProcessInfo.processInfo.thermalState.
@MainActor
public final class ThermalMonitorService: ObservableObject {
    @Published public private(set) var thermalState: DeviceThermalState = .nominal
    @Published public private(set) var lastStateChange: Date = Date()

    private var cancellables = Set<AnyCancellable>()

    public init() {
        refresh()
        NotificationCenter.default.publisher(for: ProcessInfo.thermalStateDidChangeNotification)
            .receive(on: RunLoop.main)
            .sink { [weak self] _ in
                self?.refresh()
            }
            .store(in: &cancellables)
    }

    public func refresh() {
        let raw = ProcessInfo.processInfo.thermalState
        let mappedState: DeviceThermalState
        switch raw {
        case .nominal:
            mappedState = .nominal
        case .fair:
            mappedState = .fair
        case .serious:
            mappedState = .serious
        case .critical:
            mappedState = .critical
        @unknown default:
            mappedState = .nominal
        }

        if mappedState != self.thermalState {
            self.lastStateChange = Date()
            AppLogger.thermal.notice("Thermal state transitioned from \(self.thermalState.rawValue) to \(mappedState.rawValue)")
        }
        self.thermalState = mappedState
    }

    public var isElevated: Bool {
        thermalState == .serious || thermalState == .critical
    }
}
