//
//  QuickBatteryCheckView.swift
//  BatteryDrainDetective
//
//  Production-Grade iOS Battery Diagnostics App
//  Strictly uses Apple Public APIs only.
//  Matches Design Specification (Quick Check Screen Preview).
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
                VStack(spacing: AppTheme.spacing16) {
                    if let report = generatedReport {
                        reportView(report)
                    } else {
                        questionsView
                    }
                }
                .padding(.horizontal, AppTheme.spacing16)
                .padding(.top, 4)
                .padding(.bottom, 24)
            }
            .background(AppTheme.background.ignoresSafeArea())
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .principal) {
                    Text("Quick Check")
                        .font(.system(size: 18, weight: .semibold, design: .default))
                        .foregroundColor(AppTheme.textPrimary)
                }

                ToolbarItem(placement: .topBarLeading) {
                    Button("Cancel") { dismiss() }
                        .foregroundColor(AppTheme.textSecondary)
                }
            }
        }
    }

    private var questionsView: some View {
        VStack(spacing: AppTheme.spacing12) {
            questionRow(
                question: "Is your phone getting unusually warm?",
                binding: $answers.isPhoneHot
            )

            questionRow(
                question: "Using cellular more than usual?",
                binding: $answers.isCellularHeavy
            )

            questionRow(
                question: "Played demanding games recently?",
                binding: $answers.hasDemandingGames
            )

            questionRow(
                question: "Using Hotspot?",
                binding: $answers.isPersonalHotspotActive
            )

            questionRow(
                question: "Changed recently?",
                binding: $answers.hasDrainChangedRecently
            )

            // Generate Report Button
            Button(action: runEvaluation) {
                Text("Generate Report")
                    .font(.system(size: 17, weight: .semibold, design: .default))
                    .foregroundColor(AppTheme.background)
                    .frame(maxWidth: .infinity)
                    .frame(height: 56)
                    .background(AppTheme.primaryGreen)
                    .clipShape(RoundedRectangle(cornerRadius: AppTheme.radius16, style: .continuous))
            }
            .padding(.top, 8)
        }
    }

    private func questionRow(question: String, binding: Binding<Bool>) -> some View {
        VStack(alignment: .leading, spacing: 10) {
            Text(question)
                .font(.system(size: 15, weight: .semibold))
                .foregroundColor(AppTheme.textPrimary)

            HStack(spacing: 12) {
                Button(action: { binding.wrappedValue = true }) {
                    Text("Yes")
                        .font(.system(size: 14, weight: .semibold))
                        .foregroundColor(binding.wrappedValue ? AppTheme.background : AppTheme.textPrimary)
                        .frame(maxWidth: .infinity)
                        .frame(height: 38)
                        .background(binding.wrappedValue ? AppTheme.primaryGreen : AppTheme.surface2)
                        .clipShape(RoundedRectangle(cornerRadius: 10))
                }
                .buttonStyle(.plain)

                Button(action: { binding.wrappedValue = false }) {
                    Text("No")
                        .font(.system(size: 14, weight: .semibold))
                        .foregroundColor(!binding.wrappedValue ? AppTheme.background : AppTheme.textPrimary)
                        .frame(maxWidth: .infinity)
                        .frame(height: 38)
                        .background(!binding.wrappedValue ? AppTheme.surface2.opacity(0.8) : AppTheme.surface2)
                        .clipShape(RoundedRectangle(cornerRadius: 10))
                }
                .buttonStyle(.plain)
            }
        }
        .padding(14)
        .background(AppTheme.surface1)
        .clipShape(RoundedRectangle(cornerRadius: AppTheme.radius16))
    }

    private func reportView(_ report: QuickCheckReport) -> some View {
        VStack(alignment: .leading, spacing: 16) {
            VStack(alignment: .leading, spacing: 8) {
                StatusBadge(text: "\(report.estimatedImpactLevel) Impact", color: AppTheme.warningOrange)

                Text(report.possibleCause)
                    .font(.system(size: 20, weight: .bold))
                    .foregroundColor(AppTheme.textPrimary)
            }
            .padding(AppTheme.spacing16)
            .frame(maxWidth: .infinity, alignment: .leading)
            .background(AppTheme.surface1)
            .clipShape(RoundedRectangle(cornerRadius: AppTheme.radius16))

            // Why section
            VStack(alignment: .leading, spacing: 10) {
                Text("Why This Was Flagged")
                    .font(.system(size: 15, weight: .bold))
                    .foregroundColor(AppTheme.textPrimary)

                ForEach(report.whyPoints, id: \.self) { point in
                    HStack(alignment: .top, spacing: 8) {
                        Circle()
                            .fill(AppTheme.warningOrange)
                            .frame(width: 6, height: 6)
                            .padding(.top, 6)
                        Text(point)
                            .font(.system(size: 14))
                            .foregroundColor(AppTheme.textSecondary)
                    }
                }
            }
            .padding(AppTheme.spacing16)
            .frame(maxWidth: .infinity, alignment: .leading)
            .background(AppTheme.surface1)
            .clipShape(RoundedRectangle(cornerRadius: AppTheme.radius16))

            // Recommendations
            VStack(alignment: .leading, spacing: 10) {
                Text("Recommendations")
                    .font(.system(size: 15, weight: .bold))
                    .foregroundColor(AppTheme.textPrimary)

                ForEach(report.recommendations, id: \.self) { rec in
                    HStack(alignment: .top, spacing: 8) {
                        Image(systemName: "checkmark.circle.fill")
                            .font(.system(size: 14))
                            .foregroundColor(AppTheme.primaryGreen)
                            .padding(.top, 2)
                        Text(rec)
                            .font(.system(size: 14))
                            .foregroundColor(AppTheme.textSecondary)
                    }
                }
            }
            .padding(AppTheme.spacing16)
            .frame(maxWidth: .infinity, alignment: .leading)
            .background(AppTheme.surface1)
            .clipShape(RoundedRectangle(cornerRadius: AppTheme.radius16))

            Button(action: { generatedReport = nil }) {
                Text("Retake Quick Check")
                    .font(.system(size: 16, weight: .semibold))
                    .foregroundColor(AppTheme.textPrimary)
                    .frame(maxWidth: .infinity)
                    .frame(height: 50)
                    .background(AppTheme.surface2)
                    .clipShape(RoundedRectangle(cornerRadius: AppTheme.radius16))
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
