//
//  ActivitySession.swift
//  BatteryDrainDetective
//
//  Production-Grade iOS Battery Diagnostics App
//  Strictly uses Apple Public APIs only.
//

import Foundation
import SwiftData

/// Represents a user-initiated activity tracking session (e.g. Gaming, Navigation, Hotspot).
/// Captures battery and thermal state at the start and end of the session.
@Model
public final class ActivitySession: Identifiable {
    @Attribute(.unique) public var id: UUID
    public var activityTypeRaw: String
    public var startDate: Date
    public var endDate: Date?
    public var startBatteryLevel: Float // 0.0 to 1.0
    public var endBatteryLevel: Float? // 0.0 to 1.0
    public var startThermalStateRaw: String
    public var endThermalStateRaw: String?
    public var notes: String?
    public var wasPluggedInDuringSession: Bool

    public init(
        id: UUID = UUID(),
        activityType: UserActivityType,
        startDate: Date = Date(),
        endDate: Date? = nil,
        startBatteryLevel: Float,
        endBatteryLevel: Float? = nil,
        startThermalState: DeviceThermalState,
        endThermalState: DeviceThermalState? = nil,
        notes: String? = nil,
        wasPluggedInDuringSession: Bool = false
    ) {
        self.id = id
        self.activityTypeRaw = activityType.rawValue
        self.startDate = startDate
        self.endDate = endDate
        self.startBatteryLevel = max(0.0, min(1.0, startBatteryLevel))
        self.endBatteryLevel = endBatteryLevel.map { max(0.0, min(1.0, $0)) }
        self.startThermalStateRaw = startThermalState.rawValue
        self.endThermalStateRaw = endThermalState?.rawValue
        self.notes = notes
        self.wasPluggedInDuringSession = wasPluggedInDuringSession
    }

    // MARK: - Computed Properties

    public var activityType: UserActivityType {
        UserActivityType(rawValue: activityTypeRaw) ?? .other
    }

    public var startThermalState: DeviceThermalState {
        DeviceThermalState(rawValue: startThermalStateRaw) ?? .nominal
    }

    public var endThermalState: DeviceThermalState? {
        endThermalStateRaw.flatMap { DeviceThermalState(rawValue: $0) }
    }

    public var isActive: Bool {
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

    /// The observed percentage drop (positive value indicates drain).
    public var percentageDrop: Int? {
        guard let end = endPercentage else { return nil }
        return startPercentage - end
    }

    /// Calculated drain rate in percent per hour for this activity.
    public var drainRatePerHour: Double? {
        guard let drop = percentageDrop, duration >= 60 else { return nil }
        let hours = duration / 3600.0
        return Double(drop) / hours
    }

    /// Formatted duration string (e.g. "1h 42m" or "25m").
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
