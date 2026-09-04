//
//  DiagnosticResult.swift
//  BatteryDrainDetective
//
//  Production-Grade iOS Battery Diagnostics App
//  Strictly uses Apple Public APIs only.
//

import Foundation
import SwiftData

/// Persistent record of a diagnostic evaluation.
@Model
public final class DiagnosticResult: Identifiable {
    @Attribute(.unique) public var id: UUID
    public var timestamp: Date
    public var score: Int // 0 to 100
    public var severityRaw: String
    public var confidenceRaw: String
    public var headline: String
    public var summary: String
    public var reasonsData: [String]
    public var recommendationsData: [String]
    public var observedDrainRate: Double?
    public var baselineDrainRate: Double?
    public var observedThermalStateRaw: String

    public init(
        id: UUID = UUID(),
        timestamp: Date = Date(),
        score: Int,
        severity: DiagnosticSeverity,
        confidence: DiagnosticConfidence,
        headline: String,
        summary: String,
        reasons: [String],
        recommendations: [String],
        observedDrainRate: Double? = nil,
        baselineDrainRate: Double? = nil,
        observedThermalState: DeviceThermalState = .nominal
    ) {
        self.id = id
        self.timestamp = timestamp
        self.score = max(0, min(100, score))
        self.severityRaw = severity.rawValue
        self.confidenceRaw = confidence.rawValue
        self.headline = headline
        self.summary = summary
        self.reasonsData = reasons
        self.recommendationsData = recommendations
        self.observedDrainRate = observedDrainRate
        self.baselineDrainRate = baselineDrainRate
        self.observedThermalStateRaw = observedThermalState.rawValue
    }

    // MARK: - Computed Properties

    public var severity: DiagnosticSeverity {
        DiagnosticSeverity(rawValue: severityRaw) ?? .normal
    }

    public var confidence: DiagnosticConfidence {
        DiagnosticConfidence(rawValue: confidenceRaw) ?? .medium
    }

    public var observedThermalState: DeviceThermalState {
        DeviceThermalState(rawValue: observedThermalStateRaw) ?? .nominal
    }
}
