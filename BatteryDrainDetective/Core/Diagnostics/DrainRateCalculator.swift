//
//  DrainRateCalculator.swift
//  BatteryDrainDetective
//
//  Production-Grade iOS Battery Diagnostics App
//  Strictly uses Apple Public APIs only.
//

import Foundation

public struct DrainCalculationResult: Equatable {
    public let drainRatePerHour: Double // % per hour (e.g. 5.2)
    public let sampledDurationHours: Double
    public let percentageDrop: Double
    public let observationCount: Int
    public let isValid: Bool

    public static let invalid = DrainCalculationResult(
        drainRatePerHour: 0.0,
        sampledDurationHours: 0.0,
        percentageDrop: 0.0,
        observationCount: 0,
        isValid: false
    )
}

/// Pure mathematical engine for computing battery drain and charging rates over observed time intervals.
public enum DrainRateCalculator {
    /// Minimum duration (in seconds) required between two points to form a reliable rate calculation (5 minutes).
    public static let minimumIntervalSeconds: TimeInterval = 300.0

    /// Calculates the observed drain rate (% drop per hour) across a chronological sequence of observations.
    /// Filters out charging intervals and handles discontinuities.
    public static func calculateObservedDrainRate(from observations: [BatteryObservation]) -> DrainCalculationResult {
        // Must be sorted chronologically
        let sorted = observations.sorted(by: { $0.timestamp < $1.timestamp })
        guard sorted.count >= 2 else { return .invalid }

        var totalDischargeDrop: Double = 0.0
        var totalDischargeSeconds: Double = 0.0
        var validDischargePairsCount = 0

        for i in 0..<(sorted.count - 1) {
            let start = sorted[i]
            let end = sorted[i + 1]

            // Only consider intervals where the device was discharging (unplugged) at both ends
            guard start.batteryState == .unplugged && end.batteryState == .unplugged else {
                continue
            }

            let dt = end.timestamp.timeIntervalSince(start.timestamp)
            // Skip invalid negative intervals or excessively long gaps (> 12 hours) where device was likely off
            guard dt >= 60.0 && dt <= (12 * 3600.0) else {
                continue
            }

            // Drop in percentage (e.g. 85% -> 80% is drop of 5.0)
            let drop = Double(start.batteryPercentage - end.batteryPercentage)

            // If battery increased while supposedly unplugged (rare sensor noise or recalibration), ignore that step
            if drop >= 0 {
                totalDischargeDrop += drop
                totalDischargeSeconds += dt
                validDischargePairsCount += 1
            }
        }

        guard totalDischargeSeconds >= minimumIntervalSeconds && validDischargePairsCount >= 1 else {
            return .invalid
        }

        let sampledHours = totalDischargeSeconds / 3600.0
        let ratePerHour = totalDischargeDrop / sampledHours

        return DrainCalculationResult(
            drainRatePerHour: max(0.0, ratePerHour),
            sampledDurationHours: sampledHours,
            percentageDrop: totalDischargeDrop,
            observationCount: validDischargePairsCount + 1,
            isValid: true
        )
    }

    /// Calculates the charging speed (% gain per hour) over charging observations.
    public static func calculateObservedChargingRate(from observations: [BatteryObservation]) -> Double? {
        let sorted = observations.sorted(by: { $0.timestamp < $1.timestamp })
        guard sorted.count >= 2 else { return nil }

        var totalGain: Double = 0.0
        var totalSeconds: Double = 0.0

        for i in 0..<(sorted.count - 1) {
            let start = sorted[i]
            let end = sorted[i + 1]

            guard start.isCharging && end.isCharging else { continue }
            let dt = end.timestamp.timeIntervalSince(start.timestamp)
            guard dt >= 60.0 && dt <= (6 * 3600.0) else { continue }

            let gain = Double(end.batteryPercentage - start.batteryPercentage)
            if gain >= 0 {
                totalGain += gain
                totalSeconds += dt
            }
        }

        guard totalSeconds >= 120.0 else { return nil }
        let hours = totalSeconds / 3600.0
        return totalGain / hours
    }
}
