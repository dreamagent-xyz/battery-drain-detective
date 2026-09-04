//
//  QuickCheckEngineTests.swift
//  BatteryDrainDetectiveTests
//
//  Production-Grade iOS Battery Diagnostics App
//  Strictly uses Apple Public APIs only.
//

import XCTest
@testable import BatteryDrainDetective

final class QuickCheckEngineTests: XCTestCase {

    func testQuickCheckTypicalUsage() {
        let answers = QuickCheckAnswers(
            isPhoneHot: false,
            isCellularHeavy: false,
            hasDemandingGames: false,
            isLongNavigation: false,
            isPersonalHotspotActive: false,
            hasDrainChangedRecently: false,
            isLowPowerModeOn: false
        )

        let report = QuickCheckEngine.evaluate(
            answers: answers,
            actualThermal: .nominal,
            actualLowPower: false,
            observedDrainRate: 4.5,
            baselineRate: 4.5
        )

        XCTAssertEqual(report.possibleCause, "Typical Everyday Usage")
        XCTAssertEqual(report.estimatedImpactLevel, "Mild")
    }

    func testQuickCheckHotspotAndCellular() {
        let answers = QuickCheckAnswers(
            isPhoneHot: true,
            isCellularHeavy: true,
            hasDemandingGames: false,
            isLongNavigation: false,
            isPersonalHotspotActive: true,
            hasDrainChangedRecently: true,
            isLowPowerModeOn: false
        )

        let report = QuickCheckEngine.evaluate(
            answers: answers,
            actualThermal: .serious,
            actualLowPower: false,
            observedDrainRate: 11.2,
            baselineRate: 4.5
        )

        XCTAssertEqual(report.estimatedImpactLevel, "Significant")
        XCTAssertTrue(report.possibleCause.contains("Hotspot"))
        XCTAssertTrue(report.possibleCause.contains("Thermal"))
        XCTAssertEqual(report.confidence, .high)
    }
}
