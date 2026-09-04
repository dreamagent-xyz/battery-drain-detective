//
//  NetworkMonitorService.swift
//  BatteryDrainDetective
//
//  Production-Grade iOS Battery Diagnostics App
//  Strictly uses Apple Public APIs only.
//

import Foundation
import Network
import Combine
import OSLog

/// Monitors current network interface type using public Network framework NWPathMonitor.
@MainActor
public final class NetworkMonitorService: ObservableObject {
    @Published public private(set) var currentInterfaceType: NetworkInterfaceType = .wifi
    @Published public private(set) var isConnected: Bool = true

    private let monitor: NWPathMonitor
    private let queue = DispatchQueue(label: "com.batterydetective.networkmonitor")

    public init() {
        self.monitor = NWPathMonitor()
        self.monitor.pathUpdateHandler = { [weak self] path in
            Task { @MainActor [weak self] in
                self?.handlePathUpdate(path)
            }
        }
        self.monitor.start(queue: queue)
    }

    deinit {
        monitor.cancel()
    }

    private func handlePathUpdate(_ path: NWPath) {
        self.isConnected = (path.status == .satisfied)

        if path.usesInterfaceType(.wifi) {
            self.currentInterfaceType = .wifi
        } else if path.usesInterfaceType(.cellular) {
            self.currentInterfaceType = .cellular
        } else if path.usesInterfaceType(.wiredEthernet) {
            self.currentInterfaceType = .wiredEthernet
        } else if path.usesInterfaceType(.other) {
            self.currentInterfaceType = .other
        } else {
            self.currentInterfaceType = .unavailable
        }
    }
}
