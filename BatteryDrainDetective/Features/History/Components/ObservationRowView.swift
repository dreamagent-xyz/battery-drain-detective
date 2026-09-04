//
//  ObservationRowView.swift
//  BatteryDrainDetective
//
//  Production-Grade iOS Battery Diagnostics App
//  Strictly uses Apple Public APIs only.
//

import SwiftUI

public struct ObservationRowView: View {
    public let observation: BatteryObservation

    public init(observation: BatteryObservation) {
        self.observation = observation
    }

    public var body: some View {
        HStack(spacing: 14) {
            // Battery Level Circle or Icon
            ZStack {
                Circle()
                    .fill(AppTheme.color(forLevel: observation.batteryLevel, isCharging: observation.isCharging).opacity(0.15))
                    .frame(width: 44, height: 44)

                if observation.isCharging {
                    Image(systemName: "bolt.fill")
                        .foregroundColor(AppTheme.batteryCharging)
                } else {
                    Text("\(observation.batteryPercentage)")
                        .font(.system(.subheadline, design: .rounded))
                        .fontWeight(.bold)
                        .foregroundColor(AppTheme.color(forLevel: observation.batteryLevel, isCharging: false))
                }
            }

            VStack(alignment: .leading, spacing: 3) {
                HStack(spacing: 6) {
                    Text(observation.formattedPercentage)
                        .font(.headline)
                        .foregroundColor(.primary)

                    Text("•")
                        .foregroundColor(.secondary)

                    Text(observation.batteryState.displayName)
                        .font(.caption)
                        .foregroundColor(.secondary)
                }

                HStack(spacing: 8) {
                    Label(observation.thermalState.displayName, systemImage: observation.thermalState.iconName)
                        .font(.caption2)
                        .foregroundColor(observation.thermalState.color)

                    if observation.isLowPowerMode {
                        Text("LPM")
                            .font(.caption2)
                            .fontWeight(.bold)
                            .padding(.horizontal, 4)
                            .background(Color.yellow.opacity(0.2))
                            .foregroundColor(.yellow)
                            .clipShape(RoundedRectangle(cornerRadius: 4))
                    }

                    Text("• \(observation.source.rawValue)")
                        .font(.caption2)
                        .foregroundColor(.secondary)
                }

                if let notes = observation.notes, !notes.isEmpty {
                    Text(notes)
                        .font(.caption2)
                        .foregroundColor(.secondary)
                        .lineLimit(1)
                }
            }

            Spacer()

            Text(AppFormatters.shortTimeFormatter.string(from: observation.timestamp))
                .font(.caption)
                .foregroundColor(.secondary)
        }
        .padding(.vertical, 4)
        .accessibilityElement(children: .combine)
        .accessibilityLabel("\(observation.formattedPercentage), \(observation.batteryState.displayName), \(observation.thermalState.displayName), at \(AppFormatters.shortTimeFormatter.string(from: observation.timestamp))")
    }
}
