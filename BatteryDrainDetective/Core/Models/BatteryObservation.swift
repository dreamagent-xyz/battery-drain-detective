//
//  BatteryObservation.swift
//  BatteryDrainDetective
//
//  Production-Grade iOS Battery Diagnostics App
//  Strictly uses Apple Public APIs only.
//

import Foundation
import SwiftData

/// Represents a discrete point-in-time battery snapshot recorded by the app.
/// Gaps during background suspension are explicitly preserved (no synthetic interpolation).
@Model
public final class BatteryObservation: Identifiable {
    @Attribute(.unique) public var id: UUID
    public var timestamp: Date
    public var batteryLevel: Float // 0.0 to 1.0 (-1.0 if unknown)
    public var batteryStateRaw: String
    public var isLowPowerMode: Bool
    public var thermalStateRaw: String
    public var networkTypeRaw: String
    public var sourceRaw: String
    public var notes: String?

    public init(
        id: UUID = UUID(),
        timestamp: Date = Date(),
        batteryLevel: Float,
        batteryState: DeviceBatteryState,
        isLowPowerMode: Bool,
        thermalState: DeviceThermalState,
        networkType: NetworkInterfaceType,
        source: ObservationSource,
        notes: String? = nil
    ) {
        self.id = id
        self.timestamp = timestamp
        self.batteryLevel = max(0.0, min(1.0, batteryLevel))
        self.batteryStateRaw = batteryState.rawValue
        self.isLowPowerMode = isLowPowerMode
        self.thermalStateRaw = thermalState.rawValue
        self.networkTypeRaw = networkType.rawValue
        self.sourceRaw = source.rawValue
        self.notes = notes
    }

    // MARK: - Computed Properties

    public var batteryState: DeviceBatteryState {
        DeviceBatteryState(rawValue: batteryStateRaw) ?? .unknown
    }

    public var thermalState: DeviceThermalState {
        DeviceThermalState(rawValue: thermalStateRaw) ?? .nominal
    }

    public var networkType: NetworkInterfaceType {
        NetworkInterfaceType(rawValue: networkTypeRaw) ?? .unavailable
    }

    public var source: ObservationSource {
        ObservationSource(rawValue: sourceRaw) ?? .foregroundPeriodic
    }

    /// Battery percentage as an integer (0 - 100).
    public var batteryPercentage: Int {
        Int((batteryLevel * 100).rounded())
    }

    /// Formatted percentage string (e.g. "78%").
    public var formattedPercentage: String {
        "\(batteryPercentage)%"
    }

    /// Whether this observation occurred while discharging.
    public var isDischarging: Bool {
        batteryState == .unplugged
    }

    /// Whether this observation occurred while charging.
    public var isCharging: Bool {
        batteryState == .charging || batteryState == .full
    }
}
