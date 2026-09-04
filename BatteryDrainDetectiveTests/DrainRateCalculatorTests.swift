//
//  DrainRateCalculatorTests.swift
//  BatteryDrainDetectiveTests
//
//  Production-Grade iOS Battery Diagnostics App
//  Strictly uses Apple Public APIs only.
//

import XCTest
@testable import BatteryDrainDetective

final class DrainRateCalculatorTests: XCTestCase {

    func testDrainRateNormalDischarge() {
        let now = Date()
        // 2 hours interval with a 10% drop (100% -> 90%)
        let obs1 = BatteryObservation(
            timestamp: now.addingTimeInterval(-7200),
            batteryLevel: 1.0,
            batteryState: .unplugged,
            isLowPowerMode: false,
            thermalState: .nominal,
            networkType: .wifi,
            source: .foregroundPeriodic
        )
        let obs2 = BatteryObservation(
            timestamp: now,
            batteryLevel: 0.90,
            batteryState: .unplugged,
            isLowPowerMode: false,
            thermalState: .nominal,
            networkType: .wifi,
            source: .foregroundPeriodic
        )

        let result = DrainRateCalculator.calculateObservedDrainRate(from: [obs1, obs2])
        XCTAssertTrue(result.isValid)
        XCTAssertEqual(result.percentageDrop, 10.0, accuracy: 0.01)
        XCTAssertEqual(result.sampledDurationHours, 2.0, accuracy: 0.01)
        // 10% / 2 hours = 5.0% per hour
        XCTAssertEqual(result.drainRatePerHour, 5.0, accuracy: 0.01)
    }

    func testDrainRateExcludesChargingIntervals() {
        let now = Date()
        // Sequence: Unplugged (100%) -> Charging (80%) -> Unplugged (70%)
        let obs1 = BatteryObservation(
            timestamp: now.addingTimeInterval(-7200),
            batteryLevel: 1.0,
            batteryState: .unplugged,
            isLowPowerMode: false,
            thermalState: .nominal,
            networkType: .wifi,
            source: .foregroundPeriodic
        )
        let obs2 = BatteryObservation(
            timestamp: now.addingTimeInterval(-3600),
            batteryLevel: 0.80,
            batteryState: .charging, // Plugged in here
            isLowPowerMode: false,
            thermalState: .nominal,
            networkType: .wifi,
            source: .foregroundPeriodic
        )
        let obs3 = BatteryObservation(
            timestamp: now,
            batteryLevel: 0.70,
            batteryState: .unplugged,
            isLowPowerMode: false,
            thermalState: .nominal,
            networkType: .wifi,
            source: .foregroundPeriodic
        )

        // The calculator must skip intervals involving charging
        let result = DrainRateCalculator.calculateObservedDrainRate(from: [obs1, obs2, obs3])
        XCTAssertFalse(result.isValid) // No direct unplugged -> unplugged pairs of sufficient length
    }

    func testDrainRateShortIntervalRejected() {
        let now = Date()
        // 2 minutes interval (120 seconds < minimum 300 seconds)
        let obs1 = BatteryObservation(
            timestamp: now.addingTimeInterval(-120),
            batteryLevel: 0.80,
            batteryState: .unplugged,
            isLowPowerMode: false,
            thermalState: .nominal,
            networkType: .wifi,
            source: .foregroundPeriodic
        )
        let obs2 = BatteryObservation(
            timestamp: now,
            batteryLevel: 0.79,
            batteryState: .unplugged,
            isLowPowerMode: false,
            thermalState: .nominal,
            networkType: .wifi,
            source: .foregroundPeriodic
        )

        let result = DrainRateCalculator.calculateObservedDrainRate(from: [obs1, obs2])
        XCTAssertFalse(result.isValid)
    }

    func testChargingRateCalculation() {
        let now = Date()
        // 1 hour charging: 40% -> 80% (gain 40%)
        let obs1 = BatteryObservation(
            timestamp: now.addingTimeInterval(-3600),
            batteryLevel: 0.40,
            batteryState: .charging,
            isLowPowerMode: false,
            thermalState: .nominal,
            networkType: .wifi,
            source: .foregroundPeriodic
        )
        let obs2 = BatteryObservation(
            timestamp: now,
            batteryLevel: 0.80,
            batteryState: .charging,
            isLowPowerMode: false,
            thermalState: .nominal,
            networkType: .wifi,
            source: .foregroundPeriodic
        )

        let rate = DrainRateCalculator.calculateObservedChargingRate(from: [obs1, obs2])
        XCTAssertNotNil(rate)
        XCTAssertEqual(rate!, 40.0, accuracy: 0.5)
    }
}
