//
//  DiagnosticEngineTests.swift
//  BatteryDrainDetectiveTests
//
//  Production-Grade iOS Battery Diagnostics App
//  Strictly uses Apple Public APIs only.
//

import XCTest
@testable import BatteryDrainDetective

final class DiagnosticEngineTests: XCTestCase {

    func testInsufficientDataReturnsHonestNotEnoughData() {
        let obs = [
            BatteryObservation(
                batteryLevel: 0.95,
                batteryState: .unplugged,
                isLowPowerMode: false,
                thermalState: .nominal,
                networkType: .wifi,
                source: .foregroundPeriodic
            )
        ]

        let eval = DiagnosticEngine.evaluate(
            recentObservations: obs,
            recentActivities: [],
            currentThermal: .nominal,
            isLowPowerMode: false,
            baseline: nil
        )

        XCTAssertFalse(eval.isDataSufficient)
        XCTAssertEqual(eval.headline, "Not Enough Data Yet")
        XCTAssertEqual(eval.confidence, .low)
    }

    func testCriticalThermalPenalizesScore() {
        let now = Date()
        let obs = [
            BatteryObservation(timestamp: now.addingTimeInterval(-3600), batteryLevel: 0.90, batteryState: .unplugged, isLowPowerMode: false, thermalState: .nominal, networkType: .wifi, source: .foregroundPeriodic),
            BatteryObservation(timestamp: now, batteryLevel: 0.85, batteryState: .unplugged, isLowPowerMode: false, thermalState: .critical, networkType: .wifi, source: .foregroundPeriodic)
        ]

        let eval = DiagnosticEngine.evaluate(
            recentObservations: obs,
            recentActivities: [],
            currentThermal: .critical,
            isLowPowerMode: false,
            baseline: PersonalBaseline(typicalDrainRatePerHour: 5.0)
        )

        XCTAssertTrue(eval.isDataSufficient)
        // Score should be deducted heavily due to critical thermal state (-30 points)
        XCTAssertLessThanOrEqual(eval.score, 70)
        XCTAssertTrue(eval.reasons.contains(where: { $0.contains("critically high") }))
    }

    func testGamingActivityCorrelation() {
        let now = Date()
        let obs = [
            BatteryObservation(timestamp: now.addingTimeInterval(-3600), batteryLevel: 0.95, batteryState: .unplugged, isLowPowerMode: false, thermalState: .nominal, networkType: .wifi, source: .foregroundPeriodic),
            BatteryObservation(timestamp: now, batteryLevel: 0.80, batteryState: .unplugged, isLowPowerMode: false, thermalState: .serious, networkType: .wifi, source: .foregroundPeriodic)
        ]

        let gaming = ActivitySession(
            activityType: .gaming,
            startDate: now.addingTimeInterval(-3600),
            endDate: now,
            startBatteryLevel: 0.95,
            endBatteryLevel: 0.80,
            startThermalState: .nominal,
            endThermalState: .serious
        )

        let eval = DiagnosticEngine.evaluate(
            recentObservations: obs,
            recentActivities: [gaming],
            currentThermal: .serious,
            isLowPowerMode: false,
            baseline: PersonalBaseline(typicalDrainRatePerHour: 5.0)
        )

        XCTAssertTrue(eval.reasons.contains(where: { $0.contains("Gaming session") }))
        XCTAssertTrue(eval.recommendations.contains(where: { $0.contains("graphics") || $0.contains("frame rates") }))
    }
}
