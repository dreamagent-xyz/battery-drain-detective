//
//  SampleDataGenerator.swift
//  BatteryDrainDetective
//
//  Production-Grade iOS Battery Diagnostics App
//  Strictly uses Apple Public APIs only.
//

import Foundation
import SwiftData

public enum SampleDataGenerator {
    @MainActor
    public static func seedPreviewData(context: ModelContext) {
        let now = Date()

        // 1. Observations over past 12 hours
        let points: [(hoursAgo: Double, level: Float, state: DeviceBatteryState, thermal: DeviceThermalState, note: String?)] = [
            (10.0, 1.00, .unplugged, .nominal, "Morning unplugged"),
            (8.5, 0.95, .unplugged, .nominal, nil),
            (7.0, 0.91, .unplugged, .nominal, nil),
            (5.5, 0.84, .unplugged, .fair, nil),
            (4.0, 0.78, .unplugged, .nominal, "Pre-gaming snapshot"),
            (2.5, 0.64, .unplugged, .serious, "Post-gaming high thermal"),
            (1.5, 0.60, .unplugged, .fair, nil),
            (0.5, 0.56, .unplugged, .nominal, "Recent observation"),
            (0.0, 0.54, .unplugged, .nominal, "Current snapshot")
        ]

        for p in points {
            let obs = BatteryObservation(
                timestamp: now.addingTimeInterval(-p.hoursAgo * 3600),
                batteryLevel: p.level,
                batteryState: p.state,
                isLowPowerMode: false,
                thermalState: p.thermal,
                networkType: .wifi,
                source: .foregroundPeriodic,
                notes: p.note
            )
            context.insert(obs)
        }

        // 2. Activity Session (Gaming)
        let gamingSession = ActivitySession(
            activityType: .gaming,
            startDate: now.addingTimeInterval(-4.0 * 3600),
            endDate: now.addingTimeInterval(-2.5 * 3600),
            startBatteryLevel: 0.78,
            endBatteryLevel: 0.64,
            startThermalState: .nominal,
            endThermalState: .serious,
            notes: "Intensive 3D action RPG session"
        )
        context.insert(gamingSession)

        // 3. Charging Session (Yesterday)
        let yesterdayCharging = ChargingSession(
            startDate: now.addingTimeInterval(-24 * 3600),
            endDate: now.addingTimeInterval(-22.5 * 3600),
            startBatteryLevel: 0.32,
            endBatteryLevel: 0.95,
            initialThermalState: .nominal,
            highestThermalState: .fair,
            reachedFullCharge: false,
            notes: "Evening MagSafe charging"
        )
        context.insert(yesterdayCharging)

        // 4. Personal Baseline
        let baseline = PersonalBaseline(
            lastUpdated: now,
            typicalDrainRatePerHour: 4.8,
            typicalChargingRatePerHour: 42.0,
            totalObservationCount: 48,
            totalDischargingHoursSampled: 28.5,
            normalDrainRateLowerBound: 2.2,
            normalDrainRateUpperBound: 7.5,
            confidenceScore: 0.85
        )
        context.insert(baseline)

        // 5. Diagnostic Result
        let diagnostic = DiagnosticResult(
            timestamp: now,
            score: 74,
            severity: .elevatedDrain,
            confidence: .high,
            headline: "Elevated Drain During Gaming Session",
            summary: "Observed drain rate rose to 9.3%/hr during your recorded 1h 30m gaming session, accompanied by serious device thermals.",
            reasons: [
                "Observed drain (9.3%/hr) was +93% higher than your personal baseline (4.8%/hr).",
                "Thermal state escalated to Serious during the session.",
                "Gaming workload engaged high GPU and display refresh rates."
            ],
            recommendations: [
                "Reduce in-game graphics fidelity or frame rate cap.",
                "Allow the device to cool down before resuming intensive tasks.",
                "Check Apple's Battery Settings (Settings → Battery) for background power contributors."
            ],
            observedDrainRate: 9.3,
            baselineDrainRate: 4.8,
            observedThermalState: .serious
        )
        context.insert(diagnostic)

        try? context.save()
    }
}
