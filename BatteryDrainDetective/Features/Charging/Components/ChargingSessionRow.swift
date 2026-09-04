//
//  ChargingSessionRow.swift
//  BatteryDrainDetective
//
//  Production-Grade iOS Battery Diagnostics App
//  Strictly uses Apple Public APIs only.
//

import SwiftUI

public struct ChargingSessionRow: View {
    public let session: ChargingSession

    public init(session: ChargingSession) {
        self.session = session
    }

    public var body: some View {
        VStack(alignment: .leading, spacing: 10) {
            HStack(spacing: 12) {
                Image(systemName: "bolt.batteryblock.fill")
                    .font(.title2)
                    .foregroundColor(AppTheme.batteryCharging)
                    .frame(width: 38, height: 38)
                    .background(AppTheme.batteryCharging.opacity(0.15))
                    .clipShape(Circle())

                VStack(alignment: .leading, spacing: 2) {
                    Text(session.isChargingNow ? "Currently Charging" : "Observed Charging Session")
                        .font(.headline)
                        .foregroundColor(.primary)

                    Text("\(AppFormatters.shortDateFormatter.string(from: session.startDate)) • \(session.formattedDuration)")
                        .font(.caption)
                        .foregroundColor(.secondary)
                }

                Spacer()

                if let gained = session.percentageGained {
                    VStack(alignment: .trailing, spacing: 2) {
                        Text("+\(gained)%")
                            .font(.headline)
                            .fontWeight(.bold)
                            .foregroundColor(AppTheme.batteryHealthy)

                        if let speed = session.chargingRatePerHour {
                            Text(String(format: "%.0f%%/hr", speed))
                                .font(.caption2)
                                .foregroundColor(.secondary)
                        }
                    }
                } else if session.isChargingNow {
                    StatusBadge(text: "Charging", iconName: "bolt.fill", color: AppTheme.batteryCharging)
                }
            }

            HStack(spacing: 12) {
                Text("\(session.startPercentage)%")
                    .font(.subheadline)
                    .fontWeight(.bold)
                    .foregroundColor(.secondary)

                Image(systemName: "arrow.right")
                    .font(.caption2)
                    .foregroundColor(.secondary)

                Text(session.endPercentage != nil ? "\(session.endPercentage!)%" : "Observing...")
                    .font(.subheadline)
                    .fontWeight(.bold)
                    .foregroundColor(AppTheme.batteryHealthy)

                Spacer()

                Label(session.highestThermalState.displayName, systemImage: session.highestThermalState.iconName)
                    .font(.caption2)
                    .foregroundColor(session.highestThermalState.color)
            }

            Text("Public APIs do not disclose charger wattage or physical voltage.")
                .font(.caption2)
                .italic()
                .foregroundColor(.secondary)
        }
        .padding(14)
        .background(AppTheme.cardBackground)
        .clipShape(RoundedRectangle(cornerRadius: AppTheme.cornerRadius))
        .accessibilityElement(children: .combine)
        .accessibilityLabel("Observed charging session: \(session.startPercentage)% to \(session.endPercentage.map { "\($0)%" } ?? "ongoing"), duration \(session.formattedDuration)")
    }
}
