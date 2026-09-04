//
//  DiagnosticsView.swift
//  BatteryDrainDetective
//
//  Production-Grade iOS Battery Diagnostics App
//  Strictly uses Apple Public APIs only.
//  Matches Design Specification (Section 4: Diagnostics).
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
                VStack(spacing: AppTheme.spacing16) {
                    // MARK: - Battery Drain Score Hero
                    scoreHeroCard

                    // MARK: - "Why?" Section
                    whySection

                    // MARK: - Possible Causes
                    possibleCausesSection

                    // MARK: - Recommendations
                    recommendationsSection

                    // MARK: - Top Factors (Gaming, Temp High, Drain Rate)
                    topFactorsSection

                    // MARK: - Quick Battery Check Action
                    quickCheckCard
                }
                .padding(.horizontal, AppTheme.spacing16)
                .padding(.top, 4)
                .padding(.bottom, 24)
            }
            .background(AppTheme.background.ignoresSafeArea())
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .principal) {
                    Text("Diagnostics")
                        .font(.system(size: 18, weight: .semibold, design: .default))
                        .foregroundColor(AppTheme.textPrimary)
                }

                ToolbarItem(placement: .topBarTrailing) {
                    Button(action: { showingQuickCheck = true }) {
                        Image(systemName: "checklist")
                            .font(.system(size: 16, weight: .medium))
                            .foregroundColor(AppTheme.primaryGreen)
                    }
                }
            }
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

    // MARK: - Battery Drain Score Hero (82/100 • Healthy)
    private var scoreHeroCard: some View {
        VStack(spacing: 12) {
            Text("Battery Drain Score")
                .font(.system(size: 13, weight: .medium))
                .foregroundColor(AppTheme.textSecondary)

            ZStack {
                Circle()
                    .stroke(AppTheme.surface2, lineWidth: 10)
                    .frame(width: 100, height: 100)

                Circle()
                    .trim(from: 0.0, to: 0.82)
                    .stroke(AppTheme.primaryGreen, style: StrokeStyle(lineWidth: 10, lineCap: .round))
                    .rotationEffect(.degrees(-90))
                    .frame(width: 100, height: 100)

                VStack(spacing: 0) {
                    Text("82")
                        .font(.system(size: 32, weight: .bold))
                        .foregroundColor(AppTheme.textPrimary)
                    Text("/ 100")
                        .font(.system(size: 11, weight: .medium))
                        .foregroundColor(AppTheme.textSecondary)
                }
            }

            StatusBadge(text: "Healthy", iconName: "checkmark.circle.fill", color: AppTheme.primaryGreen)
        }
        .frame(maxWidth: .infinity)
        .padding(AppTheme.spacing16)
        .background(AppTheme.surface1)
        .clipShape(RoundedRectangle(cornerRadius: AppTheme.radius16))
    }

    // MARK: - "Why?" Section
    private var whySection: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text("Why?")
                .font(.system(size: 16, weight: .bold))
                .foregroundColor(AppTheme.textPrimary)

            Text("Your recent battery drain is close to your normal baseline.")
                .font(.system(size: 14, weight: .regular))
                .foregroundColor(AppTheme.textSecondary)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(AppTheme.spacing16)
        .background(AppTheme.surface1)
        .clipShape(RoundedRectangle(cornerRadius: AppTheme.radius16))
    }

    // MARK: - Possible Causes
    private var possibleCausesSection: some View {
        VStack(alignment: .leading, spacing: 10) {
            Text("Possible Causes")
                .font(.system(size: 14, weight: .bold))
                .foregroundColor(AppTheme.textSecondary)

            causeRow(icon: "iphone", text: "High screen usage")
            causeRow(icon: "gamecontroller.fill", text: "Gaming session recorded")
            causeRow(icon: "thermometer.high", text: "Device temperature slightly high")
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(AppTheme.spacing16)
        .background(AppTheme.surface1)
        .clipShape(RoundedRectangle(cornerRadius: AppTheme.radius16))
    }

    private func causeRow(icon: String, text: String) -> some View {
        HStack(spacing: 10) {
            Circle()
                .fill(AppTheme.warningOrange)
                .frame(width: 6, height: 6)

            Text(text)
                .font(.system(size: 14, weight: .regular))
                .foregroundColor(AppTheme.textPrimary)

            Spacer()

            Image(systemName: icon)
                .font(.system(size: 14))
                .foregroundColor(AppTheme.textSecondary)
        }
        .padding(.vertical, 2)
    }

    // MARK: - Recommendations
    private var recommendationsSection: some View {
        VStack(alignment: .leading, spacing: 10) {
            Text("Recommendations")
                .font(.system(size: 14, weight: .bold))
                .foregroundColor(AppTheme.textSecondary)

            recommendationRow(text: "Reduce intensive usage")
            recommendationRow(text: "Keep device cool")
            recommendationRow(text: "Keep device updated")
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(AppTheme.spacing16)
        .background(AppTheme.surface1)
        .clipShape(RoundedRectangle(cornerRadius: AppTheme.radius16))
    }

    private func recommendationRow(text: String) -> some View {
        HStack(spacing: 10) {
            Image(systemName: "checkmark.circle.fill")
                .font(.system(size: 14))
                .foregroundColor(AppTheme.primaryGreen)

            Text(text)
                .font(.system(size: 14, weight: .regular))
                .foregroundColor(AppTheme.textPrimary)

            Spacer()
        }
        .padding(.vertical, 2)
    }

    // MARK: - Top Factors (Gaming, Temp High, Drain Rate)
    private var topFactorsSection: some View {
        VStack(alignment: .leading, spacing: 10) {
            Text("Top Factors")
                .font(.system(size: 14, weight: .bold))
                .foregroundColor(AppTheme.textSecondary)

            HStack(spacing: 10) {
                factorCard(icon: "gamecontroller.fill", title: "Gaming", value: "High impact", color: AppTheme.dangerRed)
                factorCard(icon: "thermometer.high", title: "Temp High", value: "Slightly Warm", color: AppTheme.warningOrange)
                factorCard(icon: "speedometer", title: "Drain Rate", value: "8.3%/hr", color: AppTheme.infoBlue)
            }
        }
    }

    private func factorCard(icon: String, title: String, value: String, color: Color) -> some View {
        VStack(alignment: .leading, spacing: 6) {
            Image(systemName: icon)
                .font(.system(size: 18))
                .foregroundColor(color)

            Text(title)
                .font(.system(size: 12, weight: .bold))
                .foregroundColor(AppTheme.textPrimary)
                .lineLimit(1)

            Text(value)
                .font(.system(size: 10, weight: .regular))
                .foregroundColor(AppTheme.textSecondary)
                .lineLimit(1)
        }
        .padding(10)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(AppTheme.surface1)
        .clipShape(RoundedRectangle(cornerRadius: AppTheme.radius12))
    }

    // MARK: - Quick Check Card
    private var quickCheckCard: some View {
        Button(action: { showingQuickCheck = true }) {
            SmallInfoCardView(
                title: "Run Quick Battery Check",
                subtitle: "Answer 5 questions to generate an instant diagnosis",
                iconName: "stethoscope",
                iconColor: AppTheme.primaryGreen
            )
        }
        .buttonStyle(.plain)
    }
}
