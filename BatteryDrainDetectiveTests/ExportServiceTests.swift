//
//  ExportServiceTests.swift
//  BatteryDrainDetectiveTests
//
//  Production-Grade iOS Battery Diagnostics App
//  Strictly uses Apple Public APIs only.
//

import XCTest
@testable import BatteryDrainDetective

final class ExportServiceTests: XCTestCase {

    func testCSVExportGeneratesValidFile() throws {
        let obs = BatteryObservation(
            timestamp: Date(),
            batteryLevel: 0.88,
            batteryState: .unplugged,
            isLowPowerMode: false,
            thermalState: .nominal,
            networkType: .wifi,
            source: .foregroundPeriodic,
            notes: "Test snapshot"
        )

        let fileURL = try ExportService.generateCSV(observations: [obs])
        XCTAssertTrue(FileManager.default.fileExists(atPath: fileURL.path))

        let content = try String(contentsOf: fileURL, encoding: .utf8)
        XCTAssertTrue(content.contains("Timestamp,Battery Level %,Battery State"))
        XCTAssertTrue(content.contains("88"))
        XCTAssertTrue(content.contains("Test snapshot"))
    }

    func testJSONExportGeneratesValidStructure() throws {
        let obs = BatteryObservation(
            timestamp: Date(),
            batteryLevel: 0.75,
            batteryState: .unplugged,
            isLowPowerMode: false,
            thermalState: .nominal,
            networkType: .wifi,
            source: .foregroundPeriodic
        )

        let act = ActivitySession(
            activityType: .gaming,
            startDate: Date().addingTimeInterval(-1800),
            endDate: Date(),
            startBatteryLevel: 0.85,
            endBatteryLevel: 0.75,
            startThermalState: .nominal,
            endThermalState: .serious
        )

        let fileURL = try ExportService.generateJSON(observations: [obs], activities: [act], charging: [])
        XCTAssertTrue(FileManager.default.fileExists(atPath: fileURL.path))

        let data = try Data(contentsOf: fileURL)
        let decoder = JSONDecoder()
        decoder.dateDecodingStrategy = .iso8601
        let payload = try decoder.decode(ExportPayload.self, from: data)

        XCTAssertEqual(payload.appName, "Battery Drain Detective")
        XCTAssertEqual(payload.observations.count, 1)
        XCTAssertEqual(payload.activities.count, 1)
        XCTAssertTrue(payload.disclaimer.contains("Third-party"))
    }
}
