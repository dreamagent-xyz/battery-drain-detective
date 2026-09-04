//
//  BaselineEngine.swift
//  BatteryDrainDetective
//
//  Production-Grade iOS Battery Diagnostics App
//  Strictly uses Apple Public APIs only.
//

import Foundation

public struct BaselineComparisonResult: Equatable {
    public let baselineRatePerHour: Double
    public let currentRatePerHour: Double
    public let percentageDifference: Double // e.g. +85.0%
    public let isSignificantlyHigher: Bool // >= +35%
    public let isModeratelyHigher: Bool // >= +15%
    public let isLower: Bool
    public let summaryText: String
}

public enum BaselineEngine {
    /// Minimum number of discharge samples required before declaring baseline ready.
    public static let minimumObservationsForBaseline = 8

    /// Evaluates all historical observations to compute or refresh the PersonalBaseline.
    public static func computeBaseline(from historicalObservations: [BatteryObservation]) -> PersonalBaseline {
        let defaultDrainRate = 5.0
        let defaultChargingRate = 40.0

        let sorted = historicalObservations.sorted(by: { $0.timestamp < $1.timestamp })
        guard sorted.count >= 2 else {
            return PersonalBaseline(
                typicalDrainRatePerHour: defaultDrainRate,
                typicalChargingRatePerHour: defaultChargingRate,
                totalObservationCount: sorted.count,
                totalDischargingHoursSampled: 0.0,
                normalDrainRateLowerBound: 2.0,
                normalDrainRateUpperBound: 8.0,
                confidenceScore: 0.1
            )
        }

        var rates: [Double] = []
        var totalHours: Double = 0.0

        // Chunk observations into 30m - 2h windows
        for i in 0..<(sorted.count - 1) {
            let a = sorted[i]
            let b = sorted[i + 1]

            guard a.batteryState == .unplugged && b.batteryState == .unplugged else { continue }
            let dt = b.timestamp.timeIntervalSince(a.timestamp)
            guard dt >= 300.0 && dt <= (4 * 3600.0) else { continue }

            let drop = Double(a.batteryPercentage - b.batteryPercentage)
            if drop >= 0 {
                let hours = dt / 3600.0
                rates.append(drop / hours)
                totalHours += hours
            }
        }

        // Default standard baseline if insufficient data: 5.0% / hr
        let defaultDrainRate = 5.0
        let defaultChargingRate = 40.0

        guard !rates.isEmpty else {
            return PersonalBaseline(
                typicalDrainRatePerHour: defaultDrainRate,
                typicalChargingRatePerHour: defaultChargingRate,
                totalObservationCount: sorted.count,
                totalDischargingHoursSampled: 0.0,
                normalDrainRateLowerBound: 2.0,
                normalDrainRateUpperBound: 8.0,
                confidenceScore: 0.1
            )
        }

        let meanRate = rates.reduce(0, +) / Double(rates.count)

        // Calculate variance / standard deviation
        let variance = rates.map { pow($0 - meanRate, 2.0) }.reduce(0, +) / Double(rates.count)
        let standardDeviation = sqrt(variance)

        let lowerBound = max(0.5, meanRate - (1.5 * standardDeviation))
        let upperBound = meanRate + (1.5 * standardDeviation)

        let confidence = min(1.0, Double(rates.count) / 20.0)

        return PersonalBaseline(
            lastUpdated: Date(),
            typicalDrainRatePerHour: meanRate,
            typicalChargingRatePerHour: defaultChargingRate,
            totalObservationCount: sorted.count,
            totalDischargingHoursSampled: totalHours,
            normalDrainRateLowerBound: lowerBound,
            normalDrainRateUpperBound: upperBound,
            confidenceScore: confidence
        )
    }

    /// Compares a newly observed drain rate against the baseline.
    public static func compareAgainstBaseline(
        currentRate: Double,
        baseline: PersonalBaseline
    ) -> BaselineComparisonResult {
        let base = max(0.5, baseline.typicalDrainRatePerHour)
        let diff = ((currentRate - base) / base) * 100.0

        let significantlyHigher = diff >= 35.0
        let moderatelyHigher = diff >= 15.0 && !significantlyHigher
        let lower = diff < -10.0

        let summary: String
        if significantlyHigher {
            summary = String(format: "Your recent observed drain (%.1f%%/hr) is significantly higher (+%.0f%%) than your personal baseline (%.1f%%/hr).", currentRate, diff, base)
        } else if moderatelyHigher {
            summary = String(format: "Your recent observed drain (%.1f%%/hr) is slightly above (+%.0f%%) your personal baseline (%.1f%%/hr).", currentRate, diff, base)
        } else if lower {
            summary = String(format: "Your recent observed drain (%.1f%%/hr) is lower than your personal baseline (%.1f%%/hr). Good battery retention.", currentRate, base)
        } else {
            summary = String(format: "Your recent observed drain (%.1f%%/hr) is in line with your personal baseline (%.1f%%/hr).", currentRate, base)
        }

        return BaselineComparisonResult(
            baselineRatePerHour: base,
            currentRatePerHour: currentRate,
            percentageDifference: diff,
            isSignificantlyHigher: significantlyHigher,
            isModeratelyHigher: moderatelyHigher,
            isLower: lower,
            summaryText: summary
        )
    }
}
