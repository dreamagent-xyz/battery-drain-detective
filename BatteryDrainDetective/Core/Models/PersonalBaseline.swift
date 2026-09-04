//
//  PersonalBaseline.swift
//  BatteryDrainDetective
//
//  Production-Grade iOS Battery Diagnostics App
//  Strictly uses Apple Public APIs only.
//

import Foundation
import SwiftData

/// Represents the calculated statistical baseline of normal battery behavior for this specific device.
@Model
public final class PersonalBaseline: Identifiable {
    @Attribute(.unique) public var id: UUID
    public var lastUpdated: Date
    public var typicalDrainRatePerHour: Double // e.g. 4.5% per hour
    public var typicalChargingRatePerHour: Double // e.g. 45.0% per hour
    public var totalObservationCount: Int
    public var totalDischargingHoursSampled: Double
    public var normalDrainRateLowerBound: Double // e.g. 2.0%
    public var normalDrainRateUpperBound: Double // e.g. 7.5%
    public var confidenceScore: Double // 0.0 to 1.0 based on data maturity

    public init(
        id: UUID = UUID(),
        lastUpdated: Date = Date(),
        typicalDrainRatePerHour: Double = 5.0,
        typicalChargingRatePerHour: Double = 40.0,
        totalObservationCount: Int = 0,
        totalDischargingHoursSampled: Double = 0.0,
        normalDrainRateLowerBound: Double = 2.0,
        normalDrainRateUpperBound: Double = 8.0,
        confidenceScore: Double = 0.0
    ) {
        self.id = id
        self.lastUpdated = lastUpdated
        self.typicalDrainRatePerHour = typicalDrainRatePerHour
        self.typicalChargingRatePerHour = typicalChargingRatePerHour
        self.totalObservationCount = totalObservationCount
        self.totalDischargingHoursSampled = totalDischargingHoursSampled
        self.normalDrainRateLowerBound = normalDrainRateLowerBound
        self.normalDrainRateUpperBound = normalDrainRateUpperBound
        self.confidenceScore = confidenceScore
    }

    /// True if enough data has been collected to formulate a reliable baseline (>= 12 observations & >= 3 hours).
    public var isMature: Bool {
        totalObservationCount >= 12 && totalDischargingHoursSampled >= 3.0
    }

    /// Formatted baseline drain string (e.g. "4.8% / hour").
    public var formattedTypicalDrain: String {
        String(format: "%.1f%% / hour", typicalDrainRatePerHour)
    }

    /// Formatted baseline charging string (e.g. "42.0% / hour").
    public var formattedTypicalCharging: String {
        String(format: "%.1f%% / hour", typicalChargingRatePerHour)
    }
}
