//
//  BaselineEngineTests.swift
//  BatteryDrainDetectiveTests
//
//  Production-Grade iOS Battery Diagnostics App
//  Strictly uses Apple Public APIs only.
//

import XCTest
@testable import BatteryDrainDetective

final class BaselineEngineTests: XCTestCase {

    func testComputeBaselineEmptyObservations() {
        let baseline = BaselineEngine.computeBaseline(from: [])
        XCTAssertFalse(baseline.isMature)
        XCTAssertEqual(baseline.typicalDrainRatePerHour, 5.0, accuracy: 0.1)
        XCTAssertEqual(baseline.confidenceScore, 0.1, accuracy: 0.05)
    }

    func testComputeBaselineWithSamples() {
        let now = Date()
        var observations: [BatteryObservation] = []

        // Create 10 sequential 1-hour intervals, each dropping 4% (rate 4.0%/hr)
        for i in 0..<10 {
            let t = now.addingTimeInterval(-Double(10 - i) * 3600)
            let level = Float(1.0 - (Double(i) * 0.04))
            let obs = BatteryObservation(
                timestamp: t,
                batteryLevel: level,
                batteryState: .unplugged,
                isLowPowerMode: false,
                thermalState: .nominal,
                networkType: .wifi,
                source: .foregroundPeriodic
            )
            observations.append(obs)
        }

        let baseline = BaselineEngine.computeBaseline(from: observations)
        XCTAssertEqual(baseline.typicalDrainRatePerHour, 4.0, accuracy: 0.1)
        XCTAssertGreaterThan(baseline.normalDrainRateUpperBound, baseline.typicalDrainRatePerHour)
        XCTAssertLessThan(baseline.normalDrainRateLowerBound, baseline.typicalDrainRatePerHour)
    }

    func testCompareAgainstBaselineSignificantlyHigher() {
        let baseline = PersonalBaseline(typicalDrainRatePerHour: 4.0)
        // 9.0% / hr vs 4.0% / hr is +125%
        let comparison = BaselineEngine.compareAgainstBaseline(currentRate: 9.0, baseline: baseline)

        XCTAssertTrue(comparison.isSignificantlyHigher)
        XCTAssertFalse(comparison.isModeratelyHigher)
        XCTAssertFalse(comparison.isLower)
        XCTAssertEqual(comparison.percentageDifference, 125.0, accuracy: 1.0)
    }

    func testCompareAgainstBaselineNormal() {
        let baseline = PersonalBaseline(typicalDrainRatePerHour: 5.0)
        // 5.2% / hr vs 5.0% / hr (+4%)
        let comparison = BaselineEngine.compareAgainstBaseline(currentRate: 5.2, baseline: baseline)

        XCTAssertFalse(comparison.isSignificantlyHigher)
        XCTAssertFalse(comparison.isModeratelyHigher)
        XCTAssertFalse(comparison.isLower)
    }

    func testCompareAgainstBaselineLower() {
        let baseline = PersonalBaseline(typicalDrainRatePerHour: 6.0)
        // 3.0% / hr vs 6.0% / hr (-50%)
        let comparison = BaselineEngine.compareAgainstBaseline(currentRate: 3.0, baseline: baseline)

        XCTAssertFalse(comparison.isSignificantlyHigher)
        XCTAssertTrue(comparison.isLower)
    }
}
