//
//  ExportService.swift
//  BatteryDrainDetective
//
//  Production-Grade iOS Battery Diagnostics App
//  Strictly uses Apple Public APIs only.
//

import Foundation
import SwiftData
import SwiftUI
import UIKit
import OSLog

public struct ShareActivityItem: Identifiable {
    public let id = UUID()
    public let url: URL

    public init(url: URL) {
        self.url = url
    }
}

public struct ShareSheet: UIViewControllerRepresentable {
    public let activityItems: [Any]

    public init(activityItems: [Any]) {
        self.activityItems = activityItems
    }

    public func makeUIViewController(context: Context) -> UIActivityViewController {
        UIActivityViewController(activityItems: activityItems, applicationActivities: nil)
    }

    public func updateUIViewController(_ uiViewController: UIActivityViewController, context: Context) {}
}

public struct ExportPayload: Codable {
    public let appName: String
    public let appVersion: String
    public let exportDate: Date
    public let disclaimer: String
    public let observations: [ExportObservation]
    public let activities: [ExportActivity]
    public let chargingSessions: [ExportCharging]

    public struct ExportObservation: Codable {
        public let id: String
        public let timestamp: Date
        public let batteryLevel: Float
        public let batteryPercentage: Int
        public let batteryState: String
        public let isLowPowerMode: Bool
        public let thermalState: String
        public let networkType: String
        public let source: String
        public let notes: String?
    }

    public struct ExportActivity: Codable {
        public let id: String
        public let activityType: String
        public let startDate: Date
        public let endDate: Date?
        public let startPercentage: Int
        public let endPercentage: Int?
        public let percentageDrop: Int?
        public let durationSeconds: Double
        public let drainRatePerHour: Double?
        public let startThermalState: String
        public let endThermalState: String?
        public let notes: String?
    }

    public struct ExportCharging: Codable {
        public let id: String
        public let startDate: Date
        public let endDate: Date?
        public let startPercentage: Int
        public let endPercentage: Int?
        public let percentageGained: Int?
        public let durationSeconds: Double
        public let chargingRatePerHour: Double?
        public let reachedFullCharge: Bool
    }
}

public enum ExportService {
    private static let disclaimerText = "Third-party device observations collected locally by Battery Drain Detective. Not Apple official battery analytics."

    // MARK: - JSON Export
    public static func generateJSON(
        observations: [BatteryObservation],
        activities: [ActivitySession],
        charging: [ChargingSession]
    ) throws -> URL {
        let exportObs = observations.map { obs in
            ExportPayload.ExportObservation(
                id: obs.id.uuidString,
                timestamp: obs.timestamp,
                batteryLevel: obs.batteryLevel,
                batteryPercentage: obs.batteryPercentage,
                batteryState: obs.batteryStateRaw,
                isLowPowerMode: obs.isLowPowerMode,
                thermalState: obs.thermalStateRaw,
                networkType: obs.networkTypeRaw,
                source: obs.sourceRaw,
                notes: obs.notes
            )
        }

        let exportAct = activities.map { act in
            ExportPayload.ExportActivity(
                id: act.id.uuidString,
                activityType: act.activityTypeRaw,
                startDate: act.startDate,
                endDate: act.endDate,
                startPercentage: act.startPercentage,
                endPercentage: act.endPercentage,
                percentageDrop: act.percentageDrop,
                durationSeconds: act.duration,
                drainRatePerHour: act.drainRatePerHour,
                startThermalState: act.startThermalStateRaw,
                endThermalState: act.endThermalStateRaw,
                notes: act.notes
            )
        }

        let exportCharge = charging.map { ch in
            ExportPayload.ExportCharging(
                id: ch.id.uuidString,
                startDate: ch.startDate,
                endDate: ch.endDate,
                startPercentage: ch.startPercentage,
                endPercentage: ch.endPercentage,
                percentageGained: ch.percentageGained,
                durationSeconds: ch.duration,
                chargingRatePerHour: ch.chargingRatePerHour,
                reachedFullCharge: ch.reachedFullCharge
            )
        }

        let payload = ExportPayload(
            appName: "Battery Drain Detective",
            appVersion: "1.0.0",
            exportDate: Date(),
            disclaimer: disclaimerText,
            observations: exportObs,
            activities: exportAct,
            chargingSessions: exportCharge
        )

        let encoder = JSONEncoder()
        encoder.outputFormatting = [.prettyPrinted, .sortedKeys]
        encoder.dateEncodingStrategy = .iso8601

        let data = try encoder.encode(payload)
        let tempURL = FileManager.default.temporaryDirectory.appendingPathComponent("BatteryDrainDetective_Export_\(Int(Date().timeIntervalSince1970)).json")
        try data.write(to: tempURL)
        return tempURL
    }

    // MARK: - CSV Export
    public static func generateCSV(observations: [BatteryObservation]) throws -> URL {
        var csvText = "Timestamp,Battery Level %,Battery State,Low Power Mode,Thermal State,Network Type,Source,Notes\n"

        for obs in observations {
            let timeStr = AppFormatters.iso8601Formatter.string(from: obs.timestamp)
            let noteSafe = (obs.notes ?? "").replacingOccurrences(of: ",", with: ";")
            let row = "\(timeStr),\(obs.batteryPercentage),\(obs.batteryStateRaw),\(obs.isLowPowerMode),\(obs.thermalStateRaw),\(obs.networkTypeRaw),\(obs.sourceRaw),\"\(noteSafe)\"\n"
            csvText.append(row)
        }

        let tempURL = FileManager.default.temporaryDirectory.appendingPathComponent("BatteryDrainDetective_Observations_\(Int(Date().timeIntervalSince1970)).csv")
        try csvText.write(to: tempURL, atomically: true, encoding: .utf8)
        return tempURL
    }

    // MARK: - Markdown Diagnostic Report URL Export
    public static func generateMarkdownReport(
        observations: [BatteryObservation],
        activities: [ActivitySession]
    ) throws -> URL {
        let text = generateDiagnosticReport(
            observations: observations,
            activities: activities,
            baseline: nil,
            latestDiagnostic: nil
        )
        let tempURL = FileManager.default.temporaryDirectory.appendingPathComponent("BatteryDrainDetective_Report_\(Int(Date().timeIntervalSince1970)).md")
        try text.write(to: tempURL, atomically: true, encoding: .utf8)
        return tempURL
    }

    // MARK: - Formatted Diagnostic Report String
    public static func generateDiagnosticReport(
        observations: [BatteryObservation],
        activities: [ActivitySession],
        baseline: PersonalBaseline?,
        latestDiagnostic: DiagnosticResult?
    ) -> String {
        let dateStr = AppFormatters.mediumDateTimeFormatter.string(from: Date())
        var report = """
        # Battery Drain Detective Diagnostic Report
        Generated: \(dateStr)
        Notice: \(disclaimerText)

        ---

        ## Executive Summary
        """

        if let diag = latestDiagnostic {
            report += """

            - Battery Drain Score: \(diag.score) / 100 (\(diag.severity.rawValue))
            - Diagnostic Confidence: \(diag.confidence.rawValue)
            - Headline: \(diag.headline)
            - Summary: \(diag.summary)

            ### Primary Reasons Identified:
            """
            for reason in diag.reasonsData {
                report += "\n• \(reason)"
            }

            report += "\n\n### Actionable Recommendations:"
            for rec in diag.recommendationsData {
                report += "\n• \(rec)"
            }
        } else {
            report += "\nNo formal diagnostic evaluation conducted yet."
        }

        report += """


        ---

        ## Personal Baseline
        """
        if let base = baseline, base.isMature {
            report += """

            - Typical Observed Drain: \(base.formattedTypicalDrain)
            - Typical Observed Charging: \(base.formattedTypicalCharging)
            - Total Observations Sampled: \(base.totalObservationCount)
            - Discharging Hours Sampled: \(String(format: "%.1f hrs", base.totalDischargingHoursSampled))
            """
        } else {
            report += "\nBaseline is currently compiling (requires at least 12 observations & 3 hours of discharge)."
        }

        report += """


        ---

        ## Recent Activity Sessions
        """
        if activities.isEmpty {
            report += "\nNo manual activity sessions logged."
        } else {
            for act in activities.prefix(10) {
                let dropStr = act.percentageDrop.map { "-\($0)%" } ?? "Ongoing"
                let rateStr = act.drainRatePerHour.map { String(format: " (%.1f%%/hr)", $0) } ?? ""
                report += "\n• \(act.activityType.rawValue): \(act.formattedDuration), Battery Delta: \(dropStr)\(rateStr)"
            }
        }

        report += """


        ---

        ## Technical Integrity & Compliance Notice
        This report was generated using strictly public iOS APIs. iOS limits third-party access to per-app energy accounting. To inspect Apple's official system-level energy report, open Settings → Battery.
        """

        return report
    }
}
