//
//  DashboardView.swift
//  BatteryDrainDetective
//
//  Production-Grade iOS Battery Diagnostics App
//  Strictly uses Apple Public APIs only.
//

import SwiftUI
import SwiftData

public struct DashboardView: View {
    @Environment(\.modelContext) private var modelContext
    @EnvironmentObject private var batteryService: BatteryMonitorService
    @EnvironmentObject private var thermalService: ThermalMonitorService
    @EnvironmentObject private var powerModeService: LowPowerModeMonitorService
    @EnvironmentObject private var networkService: NetworkMonitorService

    @StateObject private var viewModel = DashboardViewModel()
    @State private var showingDiagnosticsSheet = false
    @State private var showingQuickCheckSheet = false
    @State private var showingManualLogConfirmation = false

    public init() {}

    public var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: 20) {
                    // MARK: - 1. Live Hero Battery Ring Card
                    heroCard

                    // MARK: - 2. Battery Drain Detective Score
                    if let eval = viewModel.diagnosticEvaluation {
                        ScoreCardView(
                            score: eval.score,
                            severity: eval.severity,
                            confidence: eval.confidence,
                            whySummary: eval.summary,
                            onWhyTapped: { showingDiagnosticsSheet = true }
                        )
                    }

                    // MARK: - 3. Key Metrics Grid
                    metricsGrid

                    // MARK: - 4. Observed Trend Chart
                    ObservedTrendChartView(observations: viewModel.recentObservations)

                    // MARK: - 5. Baseline Comparison Banner
                    baselineComparisonBanner

                    // MARK: - 6. Quick Actions
                    quickActionsSection

                    // MARK: - 7. API Limitations & Honesty Footer
                    apiDisclaimerFooter
                }
                .padding(.horizontal)
                .padding(.top, 12)
                .padding(.bottom, 32)
            }
            .background(AppTheme.screenBackground)
            .navigationTitle("Battery Drain Detective")
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button(action: {
                        viewModel.recordSnapshotIfNeeded(
                            context: modelContext,
                            batteryService: batteryService,
                            thermalService: thermalService,
                            powerModeService: powerModeService,
                            networkService: networkService,
                            force: true
                        )
                        showingManualLogConfirmation = true
                    }) {
                        Label("Record Snapshot", systemImage: "plus.circle.fill")
                    }
                }
            }
            .onAppear {
                viewModel.refresh(
                    context: modelContext,
                    batteryService: batteryService,
                    thermalService: thermalService,
                    powerModeService: powerModeService,
                    networkService: networkService
                )
            }
            .sheet(isPresented: $showingDiagnosticsSheet) {
                if let eval = viewModel.diagnosticEvaluation {
                    NavigationStack {
                        ScrollView {
                            VStack(spacing: 16) {
                                DiagnosticCardView(evaluation: eval)
                            }
                            .padding()
                        }
                        .background(AppTheme.screenBackground)
                        .navigationTitle("Diagnostic Report")
                        .navigationBarTitleDisplayMode(.inline)
                        .toolbar {
                            ToolbarItem(placement: .topBarTrailing) {
                                Button("Done") { showingDiagnosticsSheet = false }
                            }
                        }
                    }
                }
            }
            .sheet(isPresented: $showingQuickCheckSheet) {
                QuickBatteryCheckView(
                    actualThermal: thermalService.thermalState,
                    actualLowPower: powerModeService.isLowPowerModeEnabled,
                    observedDrainRate: viewModel.observedDrainRate,
                    baselineRate: viewModel.baselineComparison?.baselineRatePerHour
                )
            }
            .alert("Snapshot Recorded", isPresented: $showingManualLogConfirmation) {
                Button("OK", role: .cancel) {}
            } message: {
                Text("Current battery level (\(batteryService.batteryPercentage)%) and thermal state have been saved to your local timeline.")
            }
        }
    }

    // MARK: - Hero Card
    private var heroCard: some View {
        VStack(spacing: 16) {
            HStack {
                VStack(alignment: .leading, spacing: 4) {
                    Text("CURRENT STATUS")
                        .font(.caption2)
                        .fontWeight(.heavy)
                        .foregroundColor(.secondary)

                    Text(batteryService.batteryState.displayName)
                        .font(.title2)
                        .fontWeight(.bold)
                        .foregroundColor(.primary)
                }
                Spacer()

                StatusBadge(
                    text: thermalService.thermalState.displayName,
                    iconName: thermalService.thermalState.iconName,
                    color: thermalService.thermalState.color
                )
            }

            BatteryRingView(
                level: batteryService.batteryLevel,
                batteryState: batteryService.batteryState,
                isLowPowerMode: powerModeService.isLowPowerModeEnabled,
                ringSize: 180,
                strokeWidth: 18
            )
            .padding(.vertical, 8)

            HStack {
                Label("Observed Drain Rate", systemImage: "speedometer")
                    .font(.caption)
                    .foregroundColor(.secondary)
                Spacer()
                if let rate = viewModel.observedDrainRate {
                    Text(String(format: "%.1f%% / hour", rate))
                        .font(.caption)
                        .fontWeight(.bold)
                        .foregroundColor(.primary)
                } else {
                    Text("Calculating...")
                        .font(.caption)
                        .foregroundColor(.secondary)
                }
            }
        }
        .padding(AppTheme.cardPadding)
        .background(AppTheme.cardBackground)
        .clipShape(RoundedRectangle(cornerRadius: AppTheme.cornerRadius, style: .continuous))
    }

    // MARK: - Metrics Grid
    private var metricsGrid: some View {
        LazyVGrid(columns: [GridItem(.flexible()), GridItem(.flexible())], spacing: 12) {
            MetricCardView(
                title: "Thermal State",
                value: thermalService.thermalState.displayName,
                subtitle: thermalService.thermalState.shortDescription,
                iconName: thermalService.thermalState.iconName,
                iconColor: thermalService.thermalState.color
            )

            MetricCardView(
                title: "Low Power Mode",
                value: powerModeService.isLowPowerModeEnabled ? "Active" : "Disabled",
                subtitle: powerModeService.isLowPowerModeEnabled ? "Display & CPU throttled" : "Full performance",
                iconName: powerModeService.isLowPowerModeEnabled ? "bolt.fill" : "bolt.slash.fill",
                iconColor: powerModeService.isLowPowerModeEnabled ? .yellow : .gray
            )

            MetricCardView(
                title: "Network Interface",
                value: networkService.currentInterfaceType.rawValue,
                subtitle: networkService.currentInterfaceType == .cellular ? "Cellular radio active" : "Wi-Fi connected",
                iconName: networkService.currentInterfaceType.iconName,
                iconColor: networkService.currentInterfaceType == .cellular ? .orange : .blue
            )

            MetricCardView(
                title: "Observations",
                value: "\(viewModel.recentObservations.count)",
                subtitle: "Past 24 hours",
                iconName: "chart.dots.scatter",
                iconColor: .purple
            )
        }
    }

    // MARK: - Baseline Comparison Banner
    private var baselineComparisonBanner: some View {
        Group {
            if let comparison = viewModel.baselineComparison {
                HStack(spacing: 12) {
                    Image(systemName: comparison.isSignificantlyHigher ? "exclamationmark.triangle.fill" : "info.circle.fill")
                        .font(.title2)
                        .foregroundColor(comparison.isSignificantlyHigher ? .orange : .blue)

                    VStack(alignment: .leading, spacing: 2) {
                        Text("Personal Baseline Comparison")
                            .font(.caption)
                            .fontWeight(.bold)
                            .foregroundColor(.secondary)

                        Text(comparison.summaryText)
                            .font(.footnote)
                            .foregroundColor(.primary)
                    }
                    Spacer()
                }
                .padding(AppTheme.cardPadding)
                .background(AppTheme.cardBackground)
                .clipShape(RoundedRectangle(cornerRadius: AppTheme.cornerRadius, style: .continuous))
            }
        }
    }

    // MARK: - Quick Actions Section
    private var quickActionsSection: some View {
        VStack(spacing: 10) {
            Button(action: { showingQuickCheckSheet = true }) {
                HStack {
                    Image(systemName: "checklist")
                        .font(.title3)
                        .foregroundColor(.accentColor)
                    VStack(alignment: .leading, spacing: 2) {
                        Text("Quick Battery Check")
                            .font(.subheadline)
                            .fontWeight(.bold)
                            .foregroundColor(.primary)
                        Text("Answer 7 quick questions to evaluate current drain causes.")
                            .font(.caption2)
                            .foregroundColor(.secondary)
                    }
                    Spacer()
                    Image(systemName: "chevron.right")
                        .font(.caption)
                        .foregroundColor(.secondary)
                }
                .padding(14)
                .background(AppTheme.cardBackground)
                .clipShape(RoundedRectangle(cornerRadius: AppTheme.cornerRadius, style: .continuous))
            }

            Button(action: { AppleSettingsHelper.openSystemSettings() }) {
                HStack {
                    Image(systemName: "gear")
                        .font(.title3)
                        .foregroundColor(.gray)
                    VStack(alignment: .leading, spacing: 2) {
                        Text("Check Apple's Battery Settings")
                            .font(.subheadline)
                            .fontWeight(.bold)
                            .foregroundColor(.primary)
                        Text("Inspect Apple's official system energy report and per-app stats.")
                            .font(.caption2)
                            .foregroundColor(.secondary)
                    }
                    Spacer()
                    Image(systemName: "arrow.up.right")
                        .font(.caption)
                        .foregroundColor(.secondary)
                }
                .padding(14)
                .background(AppTheme.cardBackground)
                .clipShape(RoundedRectangle(cornerRadius: AppTheme.cornerRadius, style: .continuous))
            }
        }
    }

    // MARK: - API Honesty Footer
    private var apiDisclaimerFooter: some View {
        Text("Battery Drain Detective uses only public Apple APIs. Per-app power stats are private to iOS and cannot be accessed by third-party apps.")
            .font(.caption2)
            .foregroundColor(.secondary)
            .multilineTextAlignment(.center)
            .padding(.horizontal)
    }
}
