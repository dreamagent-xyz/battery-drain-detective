//
//  DiagnosticEngine.swift
//  BatteryDrainDetective
//
//  Production-Grade iOS Battery Diagnostics App
//  Strictly uses Apple Public APIs only.
//

import Foundation

public struct DiagnosticEvaluation {
    public let score: Int // 0 - 100
    public let severity: DiagnosticSeverity
    public let confidence: DiagnosticConfidence
    public let headline: String
    public let summary: String
    public let reasons: [String]
    public let recommendations: [String]
    public let observedDrainRate: Double?
    public let baselineDrainRate: Double?
    public let isDataSufficient: Bool
}

public enum DiagnosticEngine {
    /// Evaluates device state, recent observations, baseline, and activity logs to produce a diagnostic report.
    public static func evaluate(
        recentObservations: [BatteryObservation],
        recentActivities: [ActivitySession],
        currentThermal: DeviceThermalState,
        isLowPowerMode: Bool,
        baseline: PersonalBaseline?
    ) -> DiagnosticEvaluation {
        // Handle Insufficient Data
        guard recentObservations.count >= 2 else {
            return DiagnosticEvaluation(
                score: 85,
                severity: .normal,
                confidence: .low,
                headline: "Not Enough Data Yet",
                summary: "Battery Drain Detective needs more observations before it can identify a meaningful pattern. Keep using your device normally.",
                reasons: [
                    "Only \(recentObservations.count) battery observation(s) recorded so far.",
                    "Personal baseline is still compiling."
                ],
                recommendations: [
                    "Leave the app installed and allow occasional background refreshes.",
                    "Use the Activity Logger to track high-drain sessions like gaming or navigation."
                ],
                observedDrainRate: nil,
                baselineDrainRate: baseline?.typicalDrainRatePerHour,
                isDataSufficient: false
            )
        }

        let drainCalc = DrainRateCalculator.calculateObservedDrainRate(from: recentObservations)
        var reasons: [String] = []
        var recommendations: [String] = []

        var score = 100
        var confidence: DiagnosticConfidence = .medium

        // 1. Evaluate Drain Rate vs Baseline
        let baseRate = baseline?.typicalDrainRatePerHour ?? 5.0
        let currentRate = drainCalc.isValid ? drainCalc.drainRatePerHour : nil

        if let current = currentRate {
            let diff = ((current - baseRate) / baseRate) * 100.0

            if diff > 75.0 {
                // Severe drain
                score -= 35
                reasons.append(String(format: "Observed drain rate (%.1f%%/hr) is drastically higher (+%.0f%%) than your personal baseline (%.1f%%/hr).", current, diff, baseRate))
                recommendations.append("Inspect Apple's Battery settings (Settings → Battery) to see if a specific app consumed unexpected energy in the background.")
                recommendations.append("Consider restarting the iPhone if a background system process is stuck.")
            } else if diff > 30.0 {
                // Elevated drain
                score -= 20
                reasons.append(String(format: "Observed drain rate (%.1f%%/hr) is moderately higher (+%.0f%%) than your normal baseline.", current, diff))
                recommendations.append("Check recently active apps or reduce screen brightness.")
            } else if diff < -15.0 {
                // Better than baseline
                score += 0
                reasons.append(String(format: "Observed drain rate (%.1f%%/hr) is well below your baseline (%.1f%%/hr). Excellent energy efficiency.", current, baseRate))
            } else {
                reasons.append(String(format: "Observed drain rate (%.1f%%/hr) matches your typical personal baseline.", current))
            }
        } else {
            reasons.append("Recent observations occurred while charging or within too short an interval to compute an active drain rate.")
        }

        // 2. Evaluate Thermal State
        switch currentThermal {
        case .critical:
            score -= 30
            confidence = .high
            reasons.append("Device temperature is critically high. Thermal throttling is active, causing high internal resistance and accelerated battery consumption.")
            recommendations.append("Immediately discontinue heavy workloads and let the iPhone cool down away from direct sunlight.")
            recommendations.append("Avoid fast charging while the device is hot.")
        case .serious:
            score -= 18
            reasons.append("Device is running noticeably warm (serious thermal state). Elevated temperatures temporarily increase power draw.")
            recommendations.append("Pause demanding 3D games, camera recording, or personal hotspot usage.")
        case .fair:
            score -= 5
            reasons.append("Device is slightly warm, which is typical during moderate gaming, GPS, or charging.")
        case .nominal:
            reasons.append("Device operating temperature is cool and nominal.")
        }

        // 3. Correlate with User-Recorded Activities
        let activeOrRecent = recentActivities.filter { $0.duration > 0 || $0.isActive }
        for activity in activeOrRecent.prefix(3) {
            if activity.activityType == .gaming {
                score -= 5
                reasons.append("A Gaming session was recorded. Heavy 3D GPU rendering and high refresh rates naturally increase power draw.")
                recommendations.append("Cap frame rates or lower in-game graphics settings if extended battery endurance is needed.")
            } else if activity.activityType == .navigation {
                score -= 5
                reasons.append("Navigation / GPS usage recorded. Continuous GPS chip polling and screen-on display are major energy consumers.")
                recommendations.append("Plug into a car charger when using turn-by-turn navigation on long road trips.")
            } else if activity.activityType == .hotspot {
                score -= 8
                reasons.append("Personal Hotspot usage recorded. Cellular radio and Wi-Fi transmission broadcasting simultaneously drain battery rapidly.")
                recommendations.append("Turn off Personal Hotspot as soon as client devices are disconnected.")
            } else if activity.activityType == .cellularHeavy {
                score -= 5
                reasons.append("Cellular-heavy activity recorded. Weak cellular coverage forces the cellular modem to transmit at maximum power.")
                recommendations.append("Switch to Wi-Fi where accessible to save battery.")
            }
        }

        // 4. Low Power Mode Check
        if isLowPowerMode {
            reasons.append("Low Power Mode is currently active (reduces display refresh rate, pauses iCloud sync, lowers CPU frequencies).")
        }

        // Clamp score between 0 and 100
        let finalScore = max(0, min(100, score))

        // Determine severity
        let severity: DiagnosticSeverity
        let headline: String
        let summary: String

        if finalScore >= 80 {
            severity = .healthy
            headline = "Battery Operating Normally"
            summary = "Your device's observed energy consumption and thermal metrics are within healthy limits."
        } else if finalScore >= 60 {
            severity = .elevatedDrain
            headline = "Elevated Battery Consumption"
            summary = "Battery drain was observed to be higher than your normal baseline, likely influenced by recent workloads or warm conditions."
        } else if finalScore >= 40 {
            severity = .rapidDrain
            headline = "Rapid Drain Detected"
            summary = "Your iPhone is losing charge significantly faster than typical. Review the recommendations below to identify potential causes."
        } else {
            severity = .critical
            headline = "Critical Drain Condition"
            summary = "Severe battery drain combined with elevated temperature detected. Immediate action recommended."
        }

        // Confidence calculation
        if baseline?.isMature == true && recentObservations.count >= 6 {
            confidence = .high
        } else if recentObservations.count >= 3 {
            confidence = .medium
        } else {
            confidence = .low
        }

        if recommendations.isEmpty {
            recommendations.append("No immediate action required. Continue normal usage.")
        }

        return DiagnosticEvaluation(
            score: finalScore,
            severity: severity,
            confidence: confidence,
            headline: headline,
            summary: summary,
            reasons: reasons,
            recommendations: recommendations,
            observedDrainRate: currentRate,
            baselineDrainRate: baseRate,
            isDataSufficient: true
        )
    }
}
