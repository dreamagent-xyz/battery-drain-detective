//
//  QuickCheckEngine.swift
//  BatteryDrainDetective
//
//  Production-Grade iOS Battery Diagnostics App
//  Strictly uses Apple Public APIs only.
//

import Foundation

public struct QuickCheckAnswers {
    public var isPhoneHot: Bool = false
    public var isCellularHeavy: Bool = false
    public var hasDemandingGames: Bool = false
    public var isLongNavigation: Bool = false
    public var isPersonalHotspotActive: Bool = false
    public var hasDrainChangedRecently: Bool = false
    public var isLowPowerModeOn: Bool = false

    public init(
        isPhoneHot: Bool = false,
        isCellularHeavy: Bool = false,
        hasDemandingGames: Bool = false,
        isLongNavigation: Bool = false,
        isPersonalHotspotActive: Bool = false,
        hasDrainChangedRecently: Bool = false,
        isLowPowerModeOn: Bool = false
    ) {
        self.isPhoneHot = isPhoneHot
        self.isCellularHeavy = isCellularHeavy
        self.hasDemandingGames = hasDemandingGames
        self.isLongNavigation = isLongNavigation
        self.isPersonalHotspotActive = isPersonalHotspotActive
        self.hasDrainChangedRecently = hasDrainChangedRecently
        self.isLowPowerModeOn = isLowPowerModeOn
    }
}

public struct QuickCheckReport {
    public let possibleCause: String
    public let confidence: DiagnosticConfidence
    public let whyPoints: [String]
    public let recommendations: [String]
    public let estimatedImpactLevel: String // "Mild", "Moderate", "Significant"
}

public enum QuickCheckEngine {
    public static func evaluate(
        answers: QuickCheckAnswers,
        actualThermal: DeviceThermalState,
        actualLowPower: Bool,
        observedDrainRate: Double?,
        baselineRate: Double?
    ) -> QuickCheckReport {
        var causes: [String] = []
        var why: [String] = []
        var recs: [String] = []
        var impactPoints = 0

        // 1. Heat & Thermal
        if answers.isPhoneHot || actualThermal == .serious || actualThermal == .critical {
            impactPoints += 3
            causes.append("Thermal Load & Throttling")
            if actualThermal == .serious || actualThermal == .critical {
                why.append("The device hardware currently reports elevated thermal state (\(actualThermal.displayName)).")
            }
            if answers.isPhoneHot {
                why.append("You confirmed the phone feels noticeably warm or hot in hand.")
            }
            recs.append("Remove thick phone cases temporarily while charging or playing 3D games.")
            recs.append("Keep the device away from direct sunlight or car dashboards.")
        }

        // 2. High-Performance Gaming
        if answers.hasDemandingGames {
            impactPoints += 3
            causes.append("Demanding 3D Gaming Workload")
            why.append("Heavy 3D rendering and high display refresh rates demand high GPU/CPU power.")
            recs.append("Reduce graphics settings or enable 30/60 FPS limits inside game settings.")
        }

        // 3. Navigation / GPS
        if answers.isLongNavigation {
            impactPoints += 2
            causes.append("Prolonged GPS & Screen-On Navigation")
            why.append("Continuous high-accuracy location tracking and maximum screen brightness heavily impact battery.")
            recs.append("Connect your iPhone to a vehicle power source during long navigation sessions.")
        }

        // 4. Hotspot
        if answers.isPersonalHotspotActive {
            impactPoints += 3
            causes.append("Active Personal Hotspot")
            why.append("Personal Hotspot bridges cellular radio and Wi-Fi transmission continuously.")
            recs.append("Disable Personal Hotspot in Settings when not actively sharing internet.")
        }

        // 5. Cellular
        if answers.isCellularHeavy {
            impactPoints += 2
            causes.append("Heavy Cellular Data Transfer")
            why.append("Cellular modems consume noticeably more energy than local Wi-Fi networks, especially in fringe signal areas.")
            recs.append("Prefer strong Wi-Fi networks for large downloads, video streaming, or backups.")
        }

        // 6. Recent Change & Baseline
        if answers.hasDrainChangedRecently {
            impactPoints += 1
            why.append("You noticed a sudden change in battery depletion rate.")
            if let observed = observedDrainRate, let base = baselineRate, observed > (base * 1.3) {
                why.append(String(format: "Observed drain (%.1f%%/hr) is higher than your personal baseline (%.1f%%/hr).", observed, base))
            }
            recs.append("Check Apple's Battery Settings (Settings → Battery) to check if an iOS update or recently installed app is running background tasks.")
        }

        // 7. Low Power Mode
        if answers.isLowPowerModeOn || actualLowPower {
            why.append("Low Power Mode is active, helping mitigate further drain.")
        } else if impactPoints >= 3 {
            recs.append("Enable Low Power Mode in Control Center or Settings → Battery to conserve power.")
        }

        // Formulate Primary Cause
        let primaryCause: String
        if causes.isEmpty {
            primaryCause = "Typical Everyday Usage"
            why.append("No high-drain activities or thermal alerts were detected.")
            recs.append("Continue standard usage; no intervention needed.")
        } else {
            primaryCause = causes.joined(separator: " & ")
        }

        // Determine Confidence & Impact
        let confidence: DiagnosticConfidence
        if (answers.isPhoneHot && actualThermal != .nominal) || (answers.hasDemandingGames && impactPoints >= 4) {
            confidence = .high
        } else if impactPoints >= 2 {
            confidence = .medium
        } else {
            confidence = .low
        }

        let impact: String
        if impactPoints >= 5 {
            impact = "Significant"
        } else if impactPoints >= 2 {
            impact = "Moderate"
        } else {
            impact = "Mild"
        }

        return QuickCheckReport(
            possibleCause: primaryCause,
            confidence: confidence,
            whyPoints: why,
            recommendations: recs,
            estimatedImpactLevel: impact
        )
    }
}
