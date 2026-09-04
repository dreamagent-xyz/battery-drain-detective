//
//  ActivitySessionCard.swift
//  BatteryDrainDetective
//
//  Production-Grade iOS Battery Diagnostics App
//  Strictly uses Apple Public APIs only.
//

import SwiftUI

public struct ActivitySessionCard: View {
    public let session: ActivitySession

    public init(session: ActivitySession) {
        self.session = session
    }

    public var body: some View {
        VStack(alignment: .leading, spacing: 10) {
            HStack(spacing: 12) {
                Image(systemName: session.activityType.iconName)
                    .font(.title3)
                    .foregroundColor(session.activityType.color)
                    .frame(width: 38, height: 38)
                    .background(session.activityType.color.opacity(0.15))
                    .clipShape(Circle())

                VStack(alignment: .leading, spacing: 2) {
                    Text(session.activityType.rawValue)
                        .font(.headline)
                        .foregroundColor(.primary)

                    Text(session.isActive ? "In Progress..." : "\(AppFormatters.shortDateFormatter.string(from: session.startDate)) • \(session.formattedDuration)")
                        .font(.caption)
                        .foregroundColor(.secondary)
                }

                Spacer()

                if let drop = session.percentageDrop {
                    VStack(alignment: .trailing, spacing: 2) {
                        Text("-\(drop)%")
                            .font(.headline)
                            .fontWeight(.bold)
                            .foregroundColor(drop > 10 ? .red : .orange)

                        if let rate = session.drainRatePerHour {
                            Text(String(format: "%.1f%%/hr", rate))
                                .font(.caption2)
                                .foregroundColor(.secondary)
                        }
                    }
                } else if session.isActive {
                    StatusBadge(text: "Active", iconName: "circle.fill", color: .green)
                }
            }

            HStack(spacing: 12) {
                Label("Start: \(session.startPercentage)%", systemImage: "battery.100")
                    .font(.caption2)
                    .foregroundColor(.secondary)

                if let end = session.endPercentage {
                    Label("End: \(end)%", systemImage: "battery.25")
                        .font(.caption2)
                        .foregroundColor(.secondary)
                }

                Label(session.startThermalState.displayName, systemImage: session.startThermalState.iconName)
                    .font(.caption2)
                    .foregroundColor(session.startThermalState.color)

                Spacer()
            }

            if let notes = session.notes, !notes.isEmpty {
                Text(notes)
                    .font(.caption)
                    .foregroundColor(.secondary)
            }

            Text("Observed during your recorded session")
                .font(.caption2)
                .italic()
                .foregroundColor(.secondary)
        }
        .padding(14)
        .background(AppTheme.cardBackground)
        .clipShape(RoundedRectangle(cornerRadius: AppTheme.cornerRadius))
        .accessibilityElement(children: .combine)
        .accessibilityLabel("\(session.activityType.rawValue) session, duration \(session.formattedDuration), battery drop \(session.percentageDrop.map { "\($0) percent" } ?? "ongoing")")
    }
}
