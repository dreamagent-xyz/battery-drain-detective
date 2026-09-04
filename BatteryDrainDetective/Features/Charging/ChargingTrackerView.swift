//
//  ChargingTrackerView.swift
//  BatteryDrainDetective
//
//  Production-Grade iOS Battery Diagnostics App
//  Strictly uses Apple Public APIs only.
//

import SwiftUI
import SwiftData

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
                VStack(spacing: 20) {
                    // Current Charging Status Card
                    currentStatusCard

                    // Charging History List
                    historySection
                }
                .padding()
            }
            .background(AppTheme.screenBackground)
            .navigationTitle("Charging Tracker")
        }
    }

    private var currentStatusCard: some View {
        VStack(alignment: .leading, spacing: 14) {
            HStack {
                VStack(alignment: .leading, spacing: 4) {
                    Text("LIVE CHARGING STATE")
                        .font(.caption2)
                        .fontWeight(.heavy)
                        .foregroundColor(.secondary)

                    Text(batteryService.isCharging ? "Connected to Power" : "Not Charging")
                        .font(.title2)
                        .fontWeight(.bold)
                        .foregroundColor(batteryService.isCharging ? AppTheme.batteryCharging : .primary)
                }

                Spacer()

                Image(systemName: batteryService.isCharging ? "bolt.circle.fill" : "battery.100")
                    .font(.system(size: 38))
                    .foregroundColor(batteryService.isCharging ? AppTheme.batteryCharging : .gray)
            }

            if batteryService.isCharging {
                HStack {
                    Label("Current Level: \(batteryService.batteryPercentage)%", systemImage: "battery.100.bolt")
                        .font(.caption)
                    Spacer()
                    Label(thermalService.thermalState.displayName, systemImage: thermalService.thermalState.iconName)
                        .font(.caption)
                        .foregroundColor(thermalService.thermalState.color)
                }
            } else {
                Text("Plug in your device while the app is active or in background refresh to track charging velocity.")
                    .font(.caption)
                    .foregroundColor(.secondary)
            }
        }
        .padding(AppTheme.cardPadding)
        .background(AppTheme.cardBackground)
        .clipShape(RoundedRectangle(cornerRadius: AppTheme.cornerRadius))
    }

    private var historySection: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack {
                Text("OBSERVED CHARGING SESSIONS")
                    .font(.caption2)
                    .fontWeight(.heavy)
                    .foregroundColor(.secondary)
                Spacer()
                Text("\(chargingSessions.count) sessions")
                    .font(.caption2)
                    .foregroundColor(.secondary)
            }

            if chargingSessions.isEmpty {
                VStack(spacing: 8) {
                    Image(systemName: "bolt.slash")
                        .font(.largeTitle)
                        .foregroundColor(.secondary)
                    Text("No Charging Sessions Logged")
                        .font(.subheadline)
                        .foregroundColor(.secondary)
                }
                .frame(maxWidth: .infinity)
                .padding(32)
                .background(AppTheme.cardBackground)
                .clipShape(RoundedRectangle(cornerRadius: AppTheme.cornerRadius))
            } else {
                ForEach(chargingSessions) { session in
                    ChargingSessionRow(session: session)
                }
            }
        }
    }
}
