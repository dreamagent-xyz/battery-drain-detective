//
//  QuickBatteryCheckView.swift
//  BatteryDrainDetective
//
//  Production-Grade iOS Battery Diagnostics App
//  Strictly uses Apple Public APIs only.
//

import SwiftUI
import SwiftData

public struct QuickBatteryCheckView: View {
    @Environment(\.dismiss) private var dismiss
    @Environment(\.modelContext) private var modelContext

    public let actualThermal: DeviceThermalState
    public let actualLowPower: Bool
    public let observedDrainRate: Double?
    public let baselineRate: Double?

    @State private var answers = QuickCheckAnswers()
    @State private var generatedReport: QuickCheckReport?

    public init(
        actualThermal: DeviceThermalState,
        actualLowPower: Bool,
        observedDrainRate: Double?,
        baselineRate: Double?
    ) {
        self.actualThermal = actualThermal
        self.actualLowPower = actualLowPower
        self.observedDrainRate = observedDrainRate
        self.baselineRate = baselineRate
    }

    public var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: 20) {
                    if let report = generatedReport {
                        reportView(report)
                    } else {
                        questionnaireView
                    }
                }
                .padding()
            }
            .background(AppTheme.screenBackground)
            .navigationTitle("Quick Battery Check")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .topBarLeading) {
                    Button("Close") { dismiss() }
                }
            }
        }
    }

    private var questionnaireView: some View {
        VStack(alignment: .leading, spacing: 18) {
            VStack(alignment: .leading, spacing: 6) {
                Text("User-Assisted Diagnostic")
                    .font(.caption)
                    .fontWeight(.bold)
                    .foregroundColor(.secondary)
                Text("Answer a few quick questions to help the diagnostic engine isolate likely factors.")
                    .font(.subheadline)
                    .foregroundColor(.secondary)
            }

            VStack(spacing: 12) {
                toggleRow(
                    title: "Is your phone feeling unusually warm or hot?",
                    subtitle: "Thermal buildup increases internal battery resistance.",
                    icon: "thermometer.high",
                    isOn: $answers.isPhoneHot
                )

                toggleRow(
                    title: "Are you using cellular data more than usual?",
                    subtitle: "Cellular modems consume more power than Wi-Fi.",
                    icon: "antenna.radiowaves.left.and.right",
                    isOn: $answers.isCellularHeavy
                )

                toggleRow(
                    title: "Have you recently played demanding games?",
                    subtitle: "Heavy 3D graphics utilize high GPU and refresh rates.",
                    icon: "gamecontroller.fill",
                    isOn: $answers.hasDemandingGames
                )

                toggleRow(
                    title: "Are you using turn-by-turn navigation?",
                    subtitle: "GPS polling and sustained screen-on time accelerate drain.",
                    icon: "location.north.line.fill",
                    isOn: $answers.isLongNavigation
                )

                toggleRow(
                    title: "Is Personal Hotspot currently sharing data?",
                    subtitle: "Simultaneous cellular and Wi-Fi transmission is energy intensive.",
                    icon: "personalhotspot",
                    isOn: $answers.isPersonalHotspotActive
                )

                toggleRow(
                    title: "Has the battery drain changed suddenly recently?",
                    subtitle: "Sudden deviations often correlate with software updates or new apps.",
                    icon: "arrow.up.right.circle.fill",
                    isOn: $answers.hasDrainChangedRecently
                )

                toggleRow(
                    title: "Is Low Power Mode enabled?",
                    subtitle: "Helps conserve remaining battery life.",
                    icon: "bolt.badge.automatic.fill",
                    isOn: $answers.isLowPowerModeOn
                )
            }

            Button(action: runEvaluation) {
                HStack {
                    Spacer()
                    Label("Evaluate Battery Behavior", systemImage: "sparkles")
                        .font(.headline)
                    Spacer()
                }
                .padding()
                .background(Color.accentColor)
                .foregroundColor(.white)
                .clipShape(RoundedRectangle(cornerRadius: AppTheme.cornerRadius))
            }
            .padding(.top, 8)
        }
    }

    private func toggleRow(title: String, subtitle: String, icon: String, isOn: Binding<Bool>) -> some View {
        HStack(spacing: 12) {
            Image(systemName: icon)
                .font(.title3)
                .foregroundColor(.accentColor)
                .frame(width: 32)

            VStack(alignment: .leading, spacing: 2) {
                Text(title)
                    .font(.subheadline)
                    .fontWeight(.semibold)
                    .foregroundColor(.primary)
                Text(subtitle)
                    .font(.caption2)
                    .foregroundColor(.secondary)
            }

            Spacer()

            Toggle("", isOn: isOn)
                .labelsHidden()
        }
        .padding(14)
        .background(AppTheme.cardBackground)
        .clipShape(RoundedRectangle(cornerRadius: 14))
    }

    private func reportView(_ report: QuickCheckReport) -> some View {
        VStack(alignment: .leading, spacing: 18) {
            // Summary Header
            VStack(alignment: .leading, spacing: 8) {
                HStack {
                    StatusBadge(
                        text: "\(report.confidence.rawValue) Confidence",
                        iconName: "checkmark.seal.fill",
                        color: report.confidence.color
                    )
                    StatusBadge(
                        text: "\(report.estimatedImpactLevel) Impact",
                        iconName: "bolt.fill",
                        color: .orange
                    )
                }

                Text("Identified Factor")
                    .font(.caption)
                    .fontWeight(.bold)
                    .foregroundColor(.secondary)

                Text(report.possibleCause)
                    .font(.title2)
                    .fontWeight(.bold)
                    .foregroundColor(.primary)
            }
            .padding(AppTheme.cardPadding)
            .frame(maxWidth: .infinity, alignment: .leading)
            .background(AppTheme.cardBackground)
            .clipShape(RoundedRectangle(cornerRadius: AppTheme.cornerRadius))

            // Why section
            VStack(alignment: .leading, spacing: 10) {
                Label("Why This Was Flagged", systemImage: "questionmark.circle.fill")
                    .font(.headline)
                    .foregroundColor(.primary)

                ForEach(report.whyPoints, id: \.self) { point in
                    HStack(alignment: .top, spacing: 8) {
                        Image(systemName: "circle.fill")
                            .font(.system(size: 6))
                            .foregroundColor(.orange)
                            .padding(.top, 6)
                        Text(point)
                            .font(.subheadline)
                            .foregroundColor(.primary)
                    }
                }
            }
            .padding(AppTheme.cardPadding)
            .frame(maxWidth: .infinity, alignment: .leading)
            .background(AppTheme.cardBackground)
            .clipShape(RoundedRectangle(cornerRadius: AppTheme.cornerRadius))

            // Recommendations
            VStack(alignment: .leading, spacing: 10) {
                Label("Recommendations", systemImage: "lightbulb.fill")
                    .font(.headline)
                    .foregroundColor(.primary)

                ForEach(report.recommendations, id: \.self) { rec in
                    HStack(alignment: .top, spacing: 8) {
                        Image(systemName: "checkmark.circle.fill")
                            .font(.subheadline)
                            .foregroundColor(.green)
                            .padding(.top, 2)
                        Text(rec)
                            .font(.subheadline)
                            .foregroundColor(.primary)
                    }
                }
            }
            .padding(AppTheme.cardPadding)
            .frame(maxWidth: .infinity, alignment: .leading)
            .background(AppTheme.cardBackground)
            .clipShape(RoundedRectangle(cornerRadius: AppTheme.cornerRadius))

            Button(action: { generatedReport = nil }) {
                HStack {
                    Spacer()
                    Text("Retake Quick Check")
                        .font(.subheadline)
                        .fontWeight(.semibold)
                    Spacer()
                }
                .padding(14)
                .background(Color(UIColor.tertiarySystemGroupedBackground))
                .clipShape(RoundedRectangle(cornerRadius: AppTheme.cornerRadius))
            }
        }
    }

    private func runEvaluation() {
        let report = QuickCheckEngine.evaluate(
            answers: answers,
            actualThermal: actualThermal,
            actualLowPower: actualLowPower,
            observedDrainRate: observedDrainRate,
            baselineRate: baselineRate
        )
        self.generatedReport = report
    }
}
