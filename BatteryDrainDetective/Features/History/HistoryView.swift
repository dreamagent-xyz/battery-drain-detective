//
//  HistoryView.swift
//  BatteryDrainDetective
//
//  Production-Grade iOS Battery Diagnostics App
//  Strictly uses Apple Public APIs only.
//  Matches Design Specification (Section 6: History Timeline).
//

import SwiftUI
import SwiftData

public struct HistoryView: View {
    @Environment(\.modelContext) private var modelContext
    @EnvironmentObject private var appLockService: AppLockService

    @Query(sort: \BatteryObservation.timestamp, order: .reverse)
    private var allObservations: [BatteryObservation]

    @Query(sort: \ActivitySession.startDate, order: .reverse)
    private var allActivities: [ActivitySession]

    @Query(sort: \ChargingSession.startDate, order: .reverse)
    private var allCharging: [ChargingSession]

    @StateObject private var viewModel = HistoryViewModel()
    @State private var shareSheetItem: ShareActivityItem?

    public init() {}

    private var todayDateString: String {
        let formatter = DateFormatter()
        formatter.dateFormat = "EEEE, d MMM yyyy"
        return formatter.string(from: Date())
    }

    public var body: some View {
        NavigationStack {
            Group {
                if appLockService.isAppLockEnabled && !appLockService.isUnlocked {
                    lockedView
                } else {
                    contentView
                }
            }
            .background(AppTheme.background.ignoresSafeArea())
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .principal) {
                    VStack(spacing: 2) {
                        Text("History")
                            .font(.system(size: 18, weight: .semibold, design: .default))
                            .foregroundColor(AppTheme.textPrimary)
                    }
                }

                ToolbarItem(placement: .topBarTrailing) {
                    Menu {
                        Button(action: exportCSV) {
                            Label("Export as CSV", systemImage: "doc.text")
                        }
                        Button(action: exportJSON) {
                            Label("Export as JSON", systemImage: "curlybraces")
                        }
                    } label: {
                        Image(systemName: "square.and.arrow.up")
                            .font(.system(size: 16, weight: .medium))
                            .foregroundColor(AppTheme.primaryGreen)
                    }
                }
            }
            .sheet(item: $shareSheetItem) { item in
                ShareSheet(activityItems: [item.url])
            }
        }
    }

    private var lockedView: some View {
        VStack(spacing: 16) {
            Image(systemName: "lock.shield.fill")
                .font(.system(size: 60))
                .foregroundColor(AppTheme.primaryGreen)
            Text("History is Protected")
                .font(.title2)
                .fontWeight(.bold)
                .foregroundColor(AppTheme.textPrimary)
            Text("Authenticate to access stored battery observations.")
                .font(.subheadline)
                .foregroundColor(AppTheme.textSecondary)
                .multilineTextAlignment(.center)

            Button("Unlock History") {
                Task {
                    _ = await appLockService.authenticate()
                }
            }
            .padding(.horizontal, 24)
            .padding(.vertical, 12)
            .background(AppTheme.primaryGreen)
            .foregroundColor(AppTheme.background)
            .clipShape(RoundedRectangle(cornerRadius: AppTheme.radius16))
            .padding(.top, 8)
        }
        .padding()
        .frame(maxWidth: .infinity, maxHeight: .infinity)
    }

    private var contentView: some View {
        let filtered = viewModel.filteredObservations(from: allObservations)

        return ScrollView {
            VStack(spacing: AppTheme.spacing16) {
                // Date & Subtitle Header
                HStack {
                    VStack(alignment: .leading, spacing: 2) {
                        Text("Today, \(todayDateString)")
                            .font(.system(size: 14, weight: .semibold))
                            .foregroundColor(AppTheme.textSecondary)
                    }
                    Spacer()
                }
                .padding(.horizontal, AppTheme.spacing16)
                .padding(.top, 4)

                // Filter Pill Selector
                HStack(spacing: 8) {
                    ForEach(HistoryFilterRange.allCases) { range in
                        let isSelected = viewModel.selectedFilter == range
                        Button(action: { viewModel.selectedFilter = range }) {
                            Text(range.rawValue)
                                .font(.system(size: 13, weight: .semibold))
                                .foregroundColor(isSelected ? AppTheme.background : AppTheme.textSecondary)
                                .padding(.horizontal, 16)
                                .padding(.vertical, 8)
                                .background(isSelected ? AppTheme.primaryGreen : AppTheme.surface1)
                                .clipShape(Capsule())
                        }
                        .buttonStyle(.plain)
                    }
                    Spacer()
                }
                .padding(.horizontal, AppTheme.spacing16)

                // Embedded Trend Chart
                if !filtered.isEmpty {
                    ObservedTrendChartView(observations: filtered.reversed(), height: 160, showHeader: false)
                        .padding(.horizontal, AppTheme.spacing16)
                }

                // Vertical Timeline
                timelineList(observations: filtered)
                    .padding(.horizontal, AppTheme.spacing16)
                    .padding(.bottom, 24)
            }
        }
    }

    // MARK: - Vertical Connected Timeline
    private func timelineList(observations: [BatteryObservation]) -> some View {
        VStack(spacing: 0) {
            if observations.isEmpty {
                VStack(spacing: 12) {
                    Image(systemName: "clock.badge.questionmark")
                        .font(.system(size: 40))
                        .foregroundColor(AppTheme.textSecondary)
                    Text("No Observations for This Period")
                        .font(.system(size: 16, weight: .semibold))
                        .foregroundColor(AppTheme.textPrimary)
                    Text("Observations will appear automatically as background refresh runs.")
                        .font(.system(size: 13))
                        .foregroundColor(AppTheme.textSecondary)
                        .multilineTextAlignment(.center)
                }
                .padding(32)
                .frame(maxWidth: .infinity)
                .background(AppTheme.surface1)
                .clipShape(RoundedRectangle(cornerRadius: AppTheme.radius16))
            } else {
                ForEach(Array(observations.enumerated()), id: \.element.id) { index, obs in
                    let isLast = index == observations.count - 1
                    timelineRow(obs: obs, isLast: isLast)
                }
            }
        }
    }

    private func timelineRow(obs: BatteryObservation, isLast: Bool) -> some View {
        HStack(alignment: .top, spacing: 14) {
            // Left: Timestamp
            Text(AppFormatters.shortTimeFormatter.string(from: obs.timestamp))
                .font(.system(size: 12, weight: .medium, design: .monospaced))
                .foregroundColor(AppTheme.textSecondary)
                .frame(width: 50, alignment: .trailing)
                .padding(.top, 14)

            // Center: Vertical Line with Dot
            VStack(spacing: 0) {
                Circle()
                    .fill(nodeColor(for: obs))
                    .frame(width: 10, height: 10)
                    .padding(.top, 18)

                if !isLast {
                    Rectangle()
                        .fill(AppTheme.surface2)
                        .frame(width: 2)
                        .frame(minHeight: 52)
                }
            }

            // Right: Content Card
            HStack(spacing: 10) {
                VStack(alignment: .leading, spacing: 4) {
                    HStack(spacing: 6) {
                        Text("Battery \(obs.batteryPercentage)%")
                            .font(.system(size: 15, weight: .bold))
                            .foregroundColor(AppTheme.textPrimary)

                        Text("•")
                            .foregroundColor(AppTheme.textSecondary)

                        Text(statusText(for: obs))
                            .font(.system(size: 12, weight: .semibold))
                            .foregroundColor(nodeColor(for: obs))
                    }

                    HStack(spacing: 6) {
                        Text(obs.batteryState.displayName)
                            .font(.system(size: 11))
                            .foregroundColor(AppTheme.textSecondary)

                        if obs.isLowPowerMode {
                            Text("• Low Power")
                                .font(.system(size: 11))
                                .foregroundColor(AppTheme.warningOrange)
                        }

                        if obs.thermalState != .nominal {
                            Text("• \(obs.thermalState.displayName)")
                                .font(.system(size: 11))
                                .foregroundColor(obs.thermalState.color)
                        }
                    }
                }

                Spacer()

                if obs.isCharging {
                    Image(systemName: "bolt.fill")
                        .foregroundColor(AppTheme.primaryGreen)
                        .font(.system(size: 14))
                }
            }
            .padding(12)
            .background(AppTheme.surface1)
            .clipShape(RoundedRectangle(cornerRadius: AppTheme.radius12))
            .padding(.bottom, 8)
        }
    }

    private func nodeColor(for obs: BatteryObservation) -> Color {
        if obs.isCharging {
            return AppTheme.primaryGreen
        }
        if obs.batteryPercentage <= 20 {
            return AppTheme.dangerRed
        }
        if obs.thermalState == .serious || obs.thermalState == .critical {
            return AppTheme.dangerRed
        }
        if obs.thermalState == .fair {
            return AppTheme.warningOrange
        }
        return AppTheme.primaryGreen
    }

    private func statusText(for obs: BatteryObservation) -> String {
        if obs.isCharging {
            return "Charging"
        }
        if obs.thermalState == .serious || obs.thermalState == .critical {
            return "Higher drain"
        }
        if obs.batteryPercentage <= 20 {
            return "Low Battery"
        }
        return "Normal"
    }

    private func exportCSV() {
        if let url = try? ExportService.generateCSV(observations: allObservations) {
            self.shareSheetItem = ShareActivityItem(url: url)
        }
    }

    private func exportJSON() {
        if let url = try? ExportService.generateJSON(
            observations: allObservations,
            activities: allActivities,
            charging: allCharging
        ) {
            self.shareSheetItem = ShareActivityItem(url: url)
        }
    }
}
