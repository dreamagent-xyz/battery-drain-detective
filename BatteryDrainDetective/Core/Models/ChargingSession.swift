//
//  ChargingSession.swift
//  BatteryDrainDetective
//
//  Production-Grade iOS Battery Diagnostics App
//  Strictly uses Apple Public APIs only.
//

import Foundation
import SwiftData

/// Represents a period where the device was observed to be plugged in and charging.
@Model
public final class ChargingSession: Identifiable {
    @Attribute(.unique) public var id: UUID
    public var startDate: Date
    public var endDate: Date?
    public var startBatteryLevel: Float // 0.0 to 1.0
    public var endBatteryLevel: Float? // 0.0 to 1.0
    public var initialThermalStateRaw: String
    public var highestThermalStateRaw: String
    public var reachedFullCharge: Bool
    public var notes: String?

    public init(
        id: UUID = UUID(),
        startDate: Date = Date(),
        endDate: Date? = nil,
        startBatteryLevel: Float,
        endBatteryLevel: Float? = nil,
        initialThermalState: DeviceThermalState = .nominal,
        highestThermalState: DeviceThermalState = .nominal,
        reachedFullCharge: Bool = false,
        notes: String? = nil
    ) {
        self.id = id
        self.startDate = startDate
        self.endDate = endDate
        self.startBatteryLevel = max(0.0, min(1.0, startBatteryLevel))
        self.endBatteryLevel = endBatteryLevel.map { max(0.0, min(1.0, $0)) }
        self.initialThermalStateRaw = initialThermalState.rawValue
        self.highestThermalStateRaw = highestThermalState.rawValue
        self.reachedFullCharge = reachedFullCharge
        self.notes = notes
    }

    // MARK: - Computed Properties

    public var initialThermalState: DeviceThermalState {
        DeviceThermalState(rawValue: initialThermalStateRaw) ?? .nominal
    }

    public var highestThermalState: DeviceThermalState {
        DeviceThermalState(rawValue: highestThermalStateRaw) ?? .nominal
    }

    public var isChargingNow: Bool {
        endDate == nil
    }

    public var duration: TimeInterval {
        let end = endDate ?? Date()
        return max(0, end.timeIntervalSince(startDate))
    }

    public var startPercentage: Int {
        Int((startBatteryLevel * 100).rounded())
    }

    public var endPercentage: Int? {
        endBatteryLevel.map { Int(($0 * 100).rounded()) }
    }

    /// Estimated percentage points gained during the observed charging window.
    public var percentageGained: Int? {
        guard let end = endPercentage else { return nil }
        return max(0, end - startPercentage)
    }

    /// Estimated charging speed in percent gained per hour.
    public var chargingRatePerHour: Double? {
        guard let gained = percentageGained, duration >= 120 else { return nil }
        let hours = duration / 3600.0
        return Double(gained) / hours
    }

    public var formattedDuration: String {
        let seconds = Int(duration)
        let hours = seconds / 3600
        let minutes = (seconds % 3600) / 60
        if hours > 0 {
            return "\(hours)h \(minutes)m"
        } else {
            return "\(max(1, minutes))m"
        }
    }
}
