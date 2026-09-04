//
//  DiagnosticsView.swift
//  BatteryDrainDetective
//
//  Production-Grade iOS Battery Diagnostics App
//  Strictly uses Apple Public APIs only.
//

import SwiftUI
import SwiftData

public struct DiagnosticsView: View {
    @Environment(\.modelContext) private var modelContext
    @EnvironmentObject private var batteryService: BatteryMonitorService
    @EnvironmentObject private var thermalService: ThermalMonitorService
    @EnvironmentObject private var powerModeService: LowPowerModeMonitorService

    @Query(sort: \DiagnosticResult.timestamp, order: .reverse)
    private var pastDiagnostics: [DiagnosticResult]

    @State private var showingQuickCheck = false

    public init() {}

    public var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: 20) {
                    // Quick Check Banner
                    quickCheckBanner

                    // Latest Result if available
                    if let latest = pastDiagnostics.first {
                        VStack(alignment: .leading, spacing: 10) {
                            Text("LATEST DIAGNOSTIC RESULT")
                                .font(.caption)
                                .fontWeight(.bold)
                                .foregroundColor(.secondary)

                            DiagnosticCardView(evaluation: DiagnosticEvaluation(
                                score: latest.score,
                                severity: latest.severity,
                                confidence: latest.confidence,
                                headline: latest.headline,
                                summary: latest.summary,
                                reasons: latest.reasonsData,
                                recommendations: latest.recommendationsData,
                                observedDrainRate: latest.observedDrainRate,
                                baselineDrainRate: latest.baselineDrainRate,
                                isDataSufficient: true
                            ))
                        }
                    } else {
                        emptyDiagnosticsCard
                    }

                    // Educational Knowledge Cards
                    educationalRulesSection

                    // Apple Settings Link
                    appleSettingsCard
                }
                .padding()
            }
            .background(AppTheme.screenBackground)
            .navigationTitle("Diagnostics")
            .sheet(isPresented: $showingQuickCheck) {
                QuickBatteryCheckView(
                    actualThermal: thermalService.thermalState,
                    actualLowPower: powerModeService.isLowPowerModeEnabled,
                    observedDrainRate: nil,
                    baselineRate: nil
                )
            }
        }
    }

    private var quickCheckBanner: some View {
        Button(action: { showingQuickCheck = true }) {
            HStack(spacing: 16) {
                Image(systemName: "stethoscope")
                    .font(.system(size: 28))
                    .foregroundColor(.white)
                    .padding(12)
                    .background(Color.accentColor)
                    .clipShape(Circle())

                VStack(alignment: .leading, spacing: 3) {
                    Text("Run Quick Battery Check")
                        .font(.headline)
                        .foregroundColor(.primary)
                    Text("Interactive self-diagnostic to pinpoint sudden battery changes.")
                        .font(.caption)
                        .foregroundColor(.secondary)
                }

                Spacer()

                Image(systemName: "chevron.right")
                    .font(.caption)
                    .foregroundColor(.secondary)
            }
            .padding(AppTheme.cardPadding)
            .background(AppTheme.cardBackground)
            .clipShape(RoundedRectangle(cornerRadius: AppTheme.cornerRadius))
        }
    }

    private var emptyDiagnosticsCard: some View {
        VStack(spacing: 12) {
            Image(systemName: "magnifyingglass.circle")
                .font(.system(size: 44))
                .foregroundColor(.secondary)
            Text("No Diagnostics Generated Yet")
                .font(.headline)
            Text("Use your phone normally or run a Quick Battery Check above to generate an initial diagnostic assessment.")
                .font(.caption)
                .foregroundColor(.secondary)
                .multilineTextAlignment(.center)
        }
        .padding(24)
        .frame(maxWidth: .infinity)
        .background(AppTheme.cardBackground)
        .clipShape(RoundedRectangle(cornerRadius: AppTheme.cornerRadius))
    }

    private var educationalRulesSection: some View {
        VStack(alignment: .leading, spacing: 14) {
            Text("HOW DIAGNOSTICS WORK")
                .font(.caption)
                .fontWeight(.bold)
                .foregroundColor(.secondary)

            diagnosticRuleRow(
                icon: "thermometer.high",
                color: .orange,
                title: "Thermal State Impact",
                explanation: "When device components reach high temperatures, internal battery resistance rises and thermal throttling limits performance."
            )

            diagnosticRuleRow(
                icon: "chart.line.uptrend.xyaxis",
                color: .blue,
                title: "Observed Drain vs Baseline",
                explanation: "We contrast your current rate against your personal baseline rather than generic internet figures."
            )

            diagnosticRuleRow(
                icon: "gamecontroller.fill",
                color: .purple,
                title: "User-Recorded Sessions",
                explanation: "Gaming, navigation, and hotspot sessions you manually record are correlated with observed drops in battery percentage."
            )
        }
    }

    private func diagnosticRuleRow(icon: String, color: Color, title: String, explanation: String) -> some View {
        HStack(alignment: .top, spacing: 12) {
            Image(systemName: icon)
                .font(.title3)
                .foregroundColor(color)
                .frame(width: 28)
                .padding(.top, 2)

            VStack(alignment: .leading, spacing: 3) {
                Text(title)
                    .font(.subheadline)
                    .fontWeight(.semibold)
                    .foregroundColor(.primary)
                Text(explanation)
                    .font(.caption)
                    .foregroundColor(.secondary)
            }
        }
        .padding(12)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(AppTheme.cardBackground)
        .clipShape(RoundedRectangle(cornerRadius: 12))
    }

    private var appleSettingsCard: some View {
        VStack(alignment: .leading, spacing: 10) {
            Label("Official Apple Battery Report", systemImage: "apple.logo")
                .font(.subheadline)
                .fontWeight(.bold)
            Text("Apple maintains system-level energy logs that third-party apps cannot access. Open Settings → Battery to view individual per-app energy attribution.")
                .font(.caption)
                .foregroundColor(.secondary)

            Button(action: { AppleSettingsHelper.openSystemSettings() }) {
                HStack {
                    Spacer()
                    Text("Open Settings")
                        .font(.footnote)
                        .fontWeight(.bold)
                    Spacer()
                }
                .padding(10)
                .background(Color(UIColor.tertiarySystemGroupedBackground))
                .clipShape(RoundedRectangle(cornerRadius: 10))
            }
        }
        .padding(AppTheme.cardPadding)
        .background(AppTheme.cardBackground)
        .clipShape(RoundedRectangle(cornerRadius: AppTheme.cornerRadius))
    }
}
