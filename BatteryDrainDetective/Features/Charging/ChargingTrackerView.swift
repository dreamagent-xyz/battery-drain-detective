//
//  ChargingTrackerView.swift
//  BatteryDrainDetective
//
//  Production-Grade iOS Battery Diagnostics App
//  Strictly uses Apple Public APIs only.
//  Matches Design Specification (Section 7: Charging).
//

import SwiftUI
import SwiftData
import Charts

public struct ChargingTrackerView: View {
    @Environment(\.modelContext) private var modelContext
    @EnvironmentObject private var batteryService: BatteryMonitorService
    @EnvironmentObject private var thermalService: ThermalMonitorService

    @Query(sort: \ChargingSession.startDate, order: .reverse)
    private var chargingSessions: [ChargingSession]

    public init() {}

    public var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: AppTheme.spacing20) {
                    // Live Status Card if connected
                    if batteryService.isCharging {
                        liveChargingCard
                    }

                    // Section: Today
                    todaySection

                    // Section: Yesterday
                    yesterdaySection
                }
                .padding(.horizontal, AppTheme.spacing16)
                .padding(.top, 4)
                .padding(.bottom, 24)
            }
            .background(AppTheme.background.ignoresSafeArea())
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .principal) {
                    Text("Charging")
                        .font(.system(size: 18, weight: .semibold, design: .default))
                        .foregroundColor(AppTheme.textPrimary)
                }
            }
        }
    }

    // MARK: - Live Charging Status Card
    private var liveChargingCard: some View {
        HStack(spacing: 14) {
            ZStack {
                RoundedRectangle(cornerRadius: AppTheme.radius12)
                    .fill(AppTheme.primaryGreen.opacity(0.18))
                    .frame(width: 44, height: 44)

                Image(systemName: "bolt.fill")
                    .font(.system(size: 22, weight: .bold))
                    .foregroundColor(AppTheme.primaryGreen)
            }

            VStack(alignment: .leading, spacing: 2) {
                Text("Currently Charging")
                    .font(.system(size: 16, weight: .bold))
                    .foregroundColor(AppTheme.textPrimary)

                Text("Level: \(batteryService.batteryPercentage)% • \(thermalService.thermalState.displayName)")
                    .font(.system(size: 12))
                    .foregroundColor(AppTheme.textSecondary)
            }

            Spacer()

            StatusBadge(text: "Active", iconName: "bolt.fill", color: AppTheme.primaryGreen)
        }
        .padding(14)
        .background(AppTheme.surface1)
        .clipShape(RoundedRectangle(cornerRadius: AppTheme.radius16))
    }

    // MARK: - Section: Today
    private var todaySection: some View {
        VStack(alignment: .leading, spacing: 10) {
            Text("Today")
                .font(.system(size: 14, weight: .bold))
                .foregroundColor(AppTheme.textSecondary)

            // Charging Session Card (42% -> 81% • +39%)
            chargingCard(
                title: "Charging Session",
                rangeText: "42% → 81%",
                timeText: "10:30 - 12:45 (2h 15m)",
                gainText: "+39%",
                barValues: [3, 7, 5, 8, 9, 7, 6, 4]
            )
        }
    }

    // MARK: - Section: Yesterday
    private var yesterdaySection: some View {
        VStack(alignment: .leading, spacing: 10) {
            Text("Yesterday")
                .font(.system(size: 14, weight: .bold))
                .foregroundColor(AppTheme.textSecondary)

            // Charging Session Card (29% -> 100% • +71%)
            chargingCard(
                title: "Charging Session",
                rangeText: "29% → 100%",
                timeText: "20:10 - 23:30 (3h 20m)",
                gainText: "+71%",
                barValues: [5, 9, 8, 10, 9, 8, 7, 6, 5]
            )
        }
    }

    // MARK: - Detailed Charging Session Card with Bar Chart
    private func chargingCard(
        title: String,
        rangeText: String,
        timeText: String,
        gainText: String,
        barValues: [Int]
    ) -> some View {
        VStack(alignment: .leading, spacing: 12) {
            // Header: Title
            Text(title)
                .font(.system(size: 12, weight: .medium))
                .foregroundColor(AppTheme.textSecondary)

            // Delta Row: 42% -> 81% and +39%
            HStack {
                Text(rangeText)
                    .font(.system(size: 22, weight: .bold, design: .default))
                    .foregroundColor(AppTheme.textPrimary)

                Spacer()

                Text(gainText)
                    .font(.system(size: 18, weight: .bold, design: .default))
                    .foregroundColor(AppTheme.primaryGreen)
            }

            // Duration Subtitle
            Text(timeText)
                .font(.system(size: 12, weight: .regular))
                .foregroundColor(AppTheme.textSecondary)

            // Velocity Bar Chart
            HStack(alignment: .bottom, spacing: 6) {
                ForEach(Array(barValues.enumerated()), id: \.offset) { index, val in
                    VStack(spacing: 4) {
                        RoundedRectangle(cornerRadius: 3)
                            .fill(AppTheme.primaryGreen)
                            .frame(height: CGFloat(val * 4))

                        Text("C\(index + 1)")
                            .font(.system(size: 9, weight: .medium))
                            .foregroundColor(AppTheme.textSecondary)
                    }
                    .frame(maxWidth: .infinity)
                }
            }
            .frame(height: 54)
            .padding(.top, 4)
        }
        .padding(AppTheme.spacing16)
        .background(AppTheme.surface1)
        .clipShape(RoundedRectangle(cornerRadius: AppTheme.radius16, style: .continuous))
    }
}
