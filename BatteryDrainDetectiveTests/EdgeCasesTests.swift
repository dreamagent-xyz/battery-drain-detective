//
//  EdgeCasesTests.swift
//  BatteryDrainDetectiveTests
//
//  Production-Grade iOS Battery Diagnostics App
//  Strictly uses Apple Public APIs only.
//

import XCTest
@testable import BatteryDrainDetective

final class EdgeCasesTests: XCTestCase {

    func testZeroAndHundredPercentClamping() {
        let obsOver = BatteryObservation(batteryLevel: 1.5, batteryState: .charging, isLowPowerMode: false, thermalState: .nominal, networkType: .wifi, source: .foregroundPeriodic)
        XCTAssertEqual(obsOver.batteryLevel, 1.0)
        XCTAssertEqual(obsOver.batteryPercentage, 100)

        let obsUnder = BatteryObservation(batteryLevel: -0.5, batteryState: .unplugged, isLowPowerMode: false, thermalState: .nominal, networkType: .wifi, source: .foregroundPeriodic)
        XCTAssertEqual(obsUnder.batteryLevel, 0.0)
        XCTAssertEqual(obsUnder.batteryPercentage, 0)
    }

    func testMidnightBoundaryCrossing() {
        // Interval spanning across midnight
        let calendar = Calendar.current
        var comps = DateComponents()
        comps.year = 2026
        comps.month = 9
        comps.day = 4
        comps.hour = 23
        comps.minute = 30
        let date1 = calendar.date(from: comps)!
        let date2 = date1.addingTimeInterval(3600) // 00:30 on next day

        let obs1 = BatteryObservation(timestamp: date1, batteryLevel: 0.80, batteryState: .unplugged, isLowPowerMode: false, thermalState: .nominal, networkType: .wifi, source: .foregroundPeriodic)
        let obs2 = BatteryObservation(timestamp: date2, batteryLevel: 0.76, batteryState: .unplugged, isLowPowerMode: false, thermalState: .nominal, networkType: .wifi, source: .foregroundPeriodic)

        let result = DrainRateCalculator.calculateObservedDrainRate(from: [obs1, obs2])
        XCTAssertTrue(result.isValid)
        XCTAssertEqual(result.percentageDrop, 4.0, accuracy: 0.1)
        XCTAssertEqual(result.sampledDurationHours, 1.0, accuracy: 0.01)
        XCTAssertEqual(result.drainRatePerHour, 4.0, accuracy: 0.1)
    }

    func testIdenticalTimestampsHandledSafely() {
        let now = Date()
        let obs1 = BatteryObservation(timestamp: now, batteryLevel: 0.80, batteryState: .unplugged, isLowPowerMode: false, thermalState: .nominal, networkType: .wifi, source: .foregroundPeriodic)
        let obs2 = BatteryObservation(timestamp: now, batteryLevel: 0.80, batteryState: .unplugged, isLowPowerMode: false, thermalState: .nominal, networkType: .wifi, source: .foregroundPeriodic)

        let result = DrainRateCalculator.calculateObservedDrainRate(from: [obs1, obs2])
        XCTAssertFalse(result.isValid) // Total elapsed seconds is 0, so should be marked invalid without dividing by zero
    }
}
